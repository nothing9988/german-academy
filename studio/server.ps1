param(
    [int]$Port = 8765
)

$ErrorActionPreference = "Stop"
$studioRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$workspaceRoot = Split-Path -Parent $studioRoot
$mediaRoot = Join-Path $env:APPDATA "Anki2\User 1\collection.media"
$progressFile = Join-Path $studioRoot "data\progress.json"

$listener = New-Object System.Net.HttpListener
$prefix = "http://127.0.0.1:$Port/"
$listener.Prefixes.Add($prefix)
$listener.Start()
Write-Host "German Speaking & Shadowing Studio running at $prefix"

$mimeMap = @{
    ".html" = "text/html; charset=utf-8"
    ".json" = "application/json; charset=utf-8"
    ".js"   = "application/javascript; charset=utf-8"
    ".css"  = "text/css; charset=utf-8"
    ".mp3"  = "audio/mpeg"
    ".wav"  = "audio/wav"
    ".jpg"  = "image/jpeg"
    ".jpeg" = "image/jpeg"
    ".png"  = "image/png"
    ".svg"  = "image/svg+xml"
}

$allowedUrlPrefixes = @(
    "https://www.youtube.com/",
    "https://youtu.be/",
    "https://learngerman.dw.com/",
    "https://youglish.com/",
    "https://www.dict.cc/",
    "https://www.leo.org/",
    "https://www.goethe.de/",
    "https://vhs-lernportal.de/",
    "https://feeds.buzzsprout.com/",
    "http://127.0.0.1:8765/"
)

function Find-ChromePath {
    $candidates = @(
        "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
        "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
        "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
    )
    foreach ($c in $candidates) {
        if ($c -and (Test-Path $c)) { return $c }
    }
    return $null
}

function Send-Bytes($response, [byte[]]$bytes, [string]$contentType, [int]$statusCode = 200) {
    $response.StatusCode = $statusCode
    $response.ContentType = $contentType
    $response.ContentLength64 = $bytes.Length
    $response.Headers.Add("Cache-Control", "no-store")
    $response.OutputStream.Write($bytes, 0, $bytes.Length)
    $response.OutputStream.Close()
}

function Send-Json($response, $obj, [int]$statusCode = 200) {
    $json = $obj | ConvertTo-Json -Depth 8
    Send-Bytes $response ([System.Text.Encoding]::UTF8.GetBytes($json)) "application/json; charset=utf-8" $statusCode
}

function Read-BodyText($request) {
    $reader = New-Object System.IO.StreamReader($request.InputStream, [System.Text.Encoding]::UTF8)
    try { return $reader.ReadToEnd() } finally { $reader.Close() }
}

function Toggle-SyllabusLesson([int]$lessonNum, [bool]$done) {
    $sylPath = Join-Path $workspaceRoot "SYLLABUS_A1_A2.md"
    $statePath = Join-Path $workspaceRoot "STATE.md"
    if (-not (Test-Path $sylPath)) { return @{ ok = $false; error = "SYLLABUS_A1_A2.md missing" } }

    $lines = [System.IO.File]::ReadAllLines($sylPath, [System.Text.Encoding]::UTF8)
    $targetTag = "**L{0:D2}:**" -f $lessonNum
    $found = $false
    $doneCount1To65 = 0
    $nextLessonTitle = "All A1 Playlist Lessons Completed!"

    for ($i = 0; $i -lt $lines.Length; $i++) {
        if ($lines[$i] -match '^\-\s+\[(x| )\]\s+\*\*L(\d+)(?:\s*\([^)]*\))?:\*\*\s+(.*)$') {
            $num = [int]$matches[2]
            if ($num -eq $lessonNum) {
                $mark = if ($done) { "x" } else { " " }
                $lines[$i] = $lines[$i] -replace '^\-\s+\[(x| )\]', "- [$mark]"
                $found = $true
            }
            $isCheckedNow = ($lines[$i] -match '^\-\s+\[x\]')
            if ($num -ge 1 -and $num -le 65) {
                if ($isCheckedNow) { $doneCount1To65++ }
                elseif ($nextLessonTitle -eq "All A1 Playlist Lessons Completed!") {
                    $rest = $matches[3]
                    if ($rest -match '^\[([^\]]+)\]') { $nextLessonTitle = "Lesson $num`: $($matches[1])" }
                    else { $nextLessonTitle = "Lesson $num`: $rest" }
                }
            }
        }
    }

    if ($found) {
        [System.IO.File]::WriteAllLines($sylPath, $lines, [System.Text.UTF8Encoding]::new($false))
        if (Test-Path $statePath) {
            $stLines = [System.IO.File]::ReadAllLines($statePath, [System.Text.Encoding]::UTF8)
            for ($j = 0; $j -lt $stLines.Length; $j++) {
                if ($stLines[$j] -match '^\-\s+\*\*playlist_a1_progress:\*\*') {
                    $stLines[$j] = "- **playlist_a1_progress:** ``$doneCount1To65 / 65``"
                } elseif ($stLines[$j] -match '^\-\s+\*\*Next Scheduled Playlist Lesson:\*\*') {
                    $stLines[$j] = "- **Next Scheduled Playlist Lesson:** ``$nextLessonTitle``"
                }
            }
            [System.IO.File]::WriteAllLines($statePath, $stLines, [System.Text.UTF8Encoding]::new($false))
        }
    }
    return @{ ok = $found; lesson = $lessonNum; done = $done; progress = "$doneCount1To65 / 65" }
}

function Get-TodayPayload {
    $statePath = Join-Path $workspaceRoot "STATE.md"
    $sylPath = Join-Path $workspaceRoot "SYLLABUS_A1_A2.md"
    $chunkPath = Join-Path $workspaceRoot "CHUNK_BANK.md"
    $logsDir = Join-Path $workspaceRoot "daily_logs"

    $state = @{}
    if (Test-Path $statePath) {
        $lines = Get-Content $statePath -Encoding UTF8
        foreach ($line in $lines) {
            if ($line -match '^\-\s+\*\*([a-zA-Z0-9_]+):\*\*\s+`([^`]*)`') {
                $state[$matches[1]] = $matches[2]
            }
        }
    }

    $latestLogName = ""
    $dayNum = 1
    if (Test-Path $logsDir) {
        $latest = Get-ChildItem $logsDir -Filter "*.md" | Sort-Object Name -Descending | Select-Object -First 1
        if ($latest) {
            $latestLogName = $latest.Name
            $latestLogText = Get-Content $latest.FullName -Raw -Encoding UTF8
            if ($latestLogText -match 'Day #(\d+)') { $dayNum = [int]$matches[1] }
        }
    }

    $checkedLessons = @()
    $uncheckedLessons = @()
    if (Test-Path $sylPath) {
        $sylLines = Get-Content $sylPath -Encoding UTF8
        foreach ($sl in $sylLines) {
            if ($sl -match '^\-\s+\[(x| )\]\s+\*\*L(\d+)(?:\s*\([^)]*\))?:\*\*\s+(.*)$') {
                $isDone = ($matches[1] -eq 'x')
                $num = [int]$matches[2]
                $rest = $matches[3]
                $title = $rest
                $url = ""
                if ($rest -match '^\[([^\]]+)\]\((https?://[^)]+)\)') {
                    $title = $matches[1]
                    $url = $matches[2]
                }
                if ($isDone) { $checkedLessons += $num }
                else { $uncheckedLessons += @{ num = $num; title = $title; url = $url } }
            }
        }
    }

    $chunks = @()
    if (Test-Path $chunkPath) {
        $cLines = Get-Content $chunkPath -Encoding UTF8
        $section = ""
        foreach ($cl in $cLines) {
            if ($cl -match '^##\s+\d+\.\s+(.+)$') {
                $section = $matches[1]
            } elseif ($cl -match '^\|\s+\*\*([^*]+)\*\*(?:\s*/\s*\*\*([^*]+)\*\*)?\s*\|\s*([^|]+)\|\s*([^|]+)\|$') {
                $de = $matches[1].Trim()
                if ($matches[2]) { $de += " / " + $matches[2].Trim() }
                $en = $matches[3].Trim()
                $note = $matches[4].Trim()
                if ($de -ne "German Chunk (Everyday / Standard)" -and $de -ne "German Chunk (Goethe Standard)") {
                    $chunks += @{ section = $section; german = $de; english = $en; note = $note }
                }
            }
        }
    }

    return @{
        server_date = (Get-Date -Format "yyyy-MM-dd")
        day_num = $dayNum
        latest_log = $latestLogName
        state = $state
        checked_lessons = $checkedLessons
        next_lessons = @($uncheckedLessons | Select-Object -First 3)
        chunks = $chunks
        media_available = (Test-Path $mediaRoot)
    }
}

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $req = $context.Request
        $res = $context.Response
        try {
            $rawPath = [System.Uri]::UnescapeDataString($req.Url.AbsolutePath)
            if ($rawPath -eq "/") { $rawPath = "/index.html" }

            if ($rawPath -eq "/api/today" -and $req.HttpMethod -eq "GET") {
                Send-Json $res (Get-TodayPayload)
                continue
            }

            if ($rawPath -eq "/api/toggle-lesson" -and $req.HttpMethod -eq "POST") {
                $body = Read-BodyText $req
                $payload = $body | ConvertFrom-Json
                $resObj = Toggle-SyllabusLesson ([int]$payload.lesson) ([bool]$payload.done)
                Send-Json $res $resObj
                continue
            }

            if ($rawPath -eq "/api/progress") {
                if ($req.HttpMethod -eq "GET") {
                    if (Test-Path $progressFile) {
                        $txt = Get-Content $progressFile -Raw -Encoding UTF8
                        Send-Bytes $res ([System.Text.Encoding]::UTF8.GetBytes($txt)) "application/json; charset=utf-8"
                    } else {
                        Send-Json $res @{ reps = @{}; videos_watched = @{}; dictation_correct = 0; daily_checklist = @{}; updated_at = (Get-Date -Format "yyyy-MM-dd") }
                    }
                    continue
                }
                if ($req.HttpMethod -eq "POST") {
                    $body = Read-BodyText $req
                    $parsed = $body | ConvertFrom-Json
                    $parsed | Add-Member -NotePropertyName "updated_at" -NotePropertyValue (Get-Date -Format "yyyy-MM-ddTHH:mm:ss") -Force
                    $outJson = $parsed | ConvertTo-Json -Depth 8
                    [System.IO.File]::WriteAllText($progressFile, $outJson, [System.Text.UTF8Encoding]::new($false))
                    Send-Json $res @{ ok = $true; updated_at = $parsed.updated_at }
                    continue
                }
            }

            if ($rawPath -eq "/api/open-chrome" -and $req.HttpMethod -eq "POST") {
                $body = Read-BodyText $req
                $payload = $body | ConvertFrom-Json
                $targetUrl = [string]$payload.url
                $allowed = $false
                foreach ($p in $allowedUrlPrefixes) {
                    if ($targetUrl.StartsWith($p)) { $allowed = $true; break }
                }
                if (-not $allowed) {
                    Send-Json $res @{ ok = $false; error = "URL not in study allowlist" } 400
                    continue
                }
                $chrome = Find-ChromePath
                try {
                    $wsh = New-Object -ComObject WScript.Shell
                    if ($chrome) {
                        $null = $wsh.Run("`"$chrome`" `"$targetUrl`"", 1, $false)
                        Send-Json $res @{ ok = $true; browser = "chrome" }
                    } else {
                        $null = $wsh.Run("cmd /c start `"`" `"$targetUrl`"", 0, $false)
                        Send-Json $res @{ ok = $true; browser = "default" }
                    }
                } catch {
                    Send-Json $res @{ ok = $false; error = $_.Exception.Message } 500
                }
                continue
            }

            if ($rawPath.StartsWith("/media/")) {
                $fname = [System.IO.Path]::GetFileName($rawPath.Substring(7))
                $fpath = Join-Path $mediaRoot $fname
                if ($fname -and (Test-Path $fpath)) {
                    $ext = [System.IO.Path]::GetExtension($fpath).ToLowerInvariant()
                    $mime = if ($mimeMap.ContainsKey($ext)) { $mimeMap[$ext] } else { "application/octet-stream" }
                    $bytes = [System.IO.File]::ReadAllBytes($fpath)
                    Send-Bytes $res $bytes $mime
                } else {
                    Send-Bytes $res ([System.Text.Encoding]::UTF8.GetBytes("Media not found")) "text/plain; charset=utf-8" 404
                }
                continue
            }

            $rel = $rawPath.TrimStart("/").Replace("/", "\")
            $full = [System.IO.Path]::GetFullPath((Join-Path $studioRoot $rel))
            $rootFull = [System.IO.Path]::GetFullPath($studioRoot)
            if ($full.StartsWith($rootFull) -and (Test-Path $full -PathType Leaf)) {
                $ext = [System.IO.Path]::GetExtension($full).ToLowerInvariant()
                $mime = if ($mimeMap.ContainsKey($ext)) { $mimeMap[$ext] } else { "application/octet-stream" }
                $bytes = [System.IO.File]::ReadAllBytes($full)
                Send-Bytes $res $bytes $mime
            } else {
                Send-Bytes $res ([System.Text.Encoding]::UTF8.GetBytes("Not found")) "text/plain; charset=utf-8" 404
            }
        } catch {
            try {
                $res.StatusCode = 500
                $res.OutputStream.Close()
            } catch {}
        }
    }
} finally {
    $listener.Stop()
}
