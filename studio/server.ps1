param(
    [int]$Port = 8765
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$studioRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$workspaceRoot = Split-Path -Parent $studioRoot
$mediaRoot = Join-Path $env:APPDATA "Anki2\User 1\collection.media"
$ttsCacheDir = Join-Path $studioRoot "audio_cache"
if (-not (Test-Path $ttsCacheDir)) { $null = New-Item -ItemType Directory -Force -Path $ttsCacheDir }
$translateCache = @{}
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

function Save-SnapshotAndSyncState($progressObj) {
    $snapshotPath = Join-Path $studioRoot "data\today_snapshot.json"
    $statePath = Join-Path $workspaceRoot "STATE.md"
    $todayPayload = Get-TodayPayload
    try {
        $snapJson = $todayPayload | ConvertTo-Json -Depth 8
        [System.IO.File]::WriteAllText($snapshotPath, $snapJson, [System.Text.UTF8Encoding]::new($false))
    } catch {}

    if ($progressObj -and (Test-Path $statePath)) {
        $spoken5 = 0
        if ($progressObj.reps) {
            foreach ($prop in $progressObj.reps.PSObject.Properties) {
                if ([int]$prop.Value -ge 5) { $spoken5++ }
            }
        }
        $dictSolved = if ($null -ne $progressObj.dictation_correct) { [int]$progressObj.dictation_correct } else { 0 }
        $pracDone = 0
        $pracEx = 0
        if ($progressObj.lesson_practices) {
            foreach ($prop in $progressObj.lesson_practices.PSObject.Properties) {
                $val = $prop.Value
                if ($val -and $val.completed -eq $true) { $pracDone++ }
                if ($val -and $val.solved) {
                    $pracEx += @($val.solved.PSObject.Properties).Count
                }
            }
        }
        $stLines = [System.IO.File]::ReadAllLines($statePath, [System.Text.Encoding]::UTF8)
        for ($j = 0; $j -lt $stLines.Length; $j++) {
            if ($stLines[$j] -match '^\-\s+\*\*studio_practice_progress:\*\*') {
                $stLines[$j] = "- **studio_practice_progress:** ``Spoken 5/5: $spoken5 cards | Dictations solved: $dictSolved | Micro-practices: $pracDone/66 lessons ($pracEx exercises)``"
            }
        }
        [System.IO.File]::WriteAllLines($statePath, $stLines, [System.Text.UTF8Encoding]::new($false))
    }
}

function Toggle-SyllabusLessons([int[]]$lessonNums, [bool]$done) {
    $sylPath = Join-Path $workspaceRoot "SYLLABUS_A1_A2.md"
    $statePath = Join-Path $workspaceRoot "STATE.md"
    if (-not (Test-Path $sylPath)) { return @{ ok = $false; error = "SYLLABUS_A1_A2.md missing" } }

    $targetSet = New-Object System.Collections.Generic.HashSet[int]
    foreach ($ln in $lessonNums) { [void]$targetSet.Add($ln) }

    $lines = [System.IO.File]::ReadAllLines($sylPath, [System.Text.Encoding]::UTF8)
    $updatedCount = 0
    $doneCount1To65 = 0
    $checkedAll = @()
    $nextLessonTitle = "All A1 Playlist Lessons Completed!"

    for ($i = 0; $i -lt $lines.Length; $i++) {
        if ($lines[$i] -match '^\-\s+\[(x| )\]\s+\*\*L(\d+)(?:\s*\([^)]*\))?:\*\*\s+(.*)$') {
            $num = [int]$matches[2]
            if ($targetSet.Contains($num)) {
                $mark = if ($done) { "x" } else { " " }
                $lines[$i] = $lines[$i] -replace '^\-\s+\[(x| )\]', "- [$mark]"
                $updatedCount++
            }
            $isCheckedNow = ($lines[$i] -match '^\-\s+\[x\]')
            if ($isCheckedNow) { $checkedAll += $num }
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

    if ($updatedCount -gt 0) {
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
        $progObj = $null
        if (Test-Path $progressFile) {
            try { $progObj = Get-Content $progressFile -Raw -Encoding UTF8 | ConvertFrom-Json } catch {}
        }
        if (-not $progObj) { $progObj = [PSCustomObject]@{ reps = @{}; videos_watched = @{}; dictation_correct = 0; daily_checklist = @{} } }
        $progObj | Add-Member -NotePropertyName "checked_lessons" -NotePropertyValue @($checkedAll) -Force
        $progObj | Add-Member -NotePropertyName "updated_at" -NotePropertyValue (Get-Date -Format "yyyy-MM-ddTHH:mm:ss") -Force
        [System.IO.File]::WriteAllText($progressFile, ($progObj | ConvertTo-Json -Depth 8), [System.Text.UTF8Encoding]::new($false))
        Save-SnapshotAndSyncState $progObj
    }
    return @{ ok = ($updatedCount -gt 0); lessons = $lessonNums; done = $done; progress = "$doneCount1To65 / 65" }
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
                $resObj = Toggle-SyllabusLessons @([int]$payload.lesson) ([bool]$payload.done)
                Send-Json $res $resObj
                continue
            }

            if ($rawPath -eq "/api/toggle-lessons" -and $req.HttpMethod -eq "POST") {
                $body = Read-BodyText $req
                $payload = $body | ConvertFrom-Json
                $nums = @($payload.lessons | ForEach-Object { [int]$_ })
                $resObj = Toggle-SyllabusLessons $nums ([bool]$payload.done)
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
                    Save-SnapshotAndSyncState $parsed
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

            if ($rawPath -eq "/api/tts" -and $req.HttpMethod -eq "GET") {
                $qText = ""
                $isSlow = "0"
                $rawQ = ($req.Url.Query -replace '^\?', '')
                foreach ($pair in ($rawQ -split '&')) {
                    if (-not $pair) { continue }
                    $kv = $pair -split '=', 2
                    $k = [System.Uri]::UnescapeDataString(($kv[0] -replace '\+', ' '))
                    $v = if ($kv.Length -gt 1) { [System.Uri]::UnescapeDataString(($kv[1] -replace '\+', ' ')) } else { "" }
                    if ($k -eq "q") { $qText = $v.Trim() }
                    elseif ($k -eq "slow" -and $v -eq "1") { $isSlow = "1" }
                }
                if (-not $qText -or $qText.Length -gt 350) {
                    Send-Json $res @{ ok = $false; error = "Provide 1-350 chars in ?q=" } 400
                    continue
                }
                $keyRaw = ($qText.ToLowerInvariant() + "|" + $isSlow)
                $sha1 = [System.Security.Cryptography.SHA1]::Create()
                $hBytes = $sha1.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($keyRaw))
                $hex = ([System.BitConverter]::ToString($hBytes) -replace '-', '').ToLowerInvariant().Substring(0, 14)
                $cachePath = Join-Path $ttsCacheDir "$hex.mp3"
                if ((Test-Path $cachePath) -and (Get-Item $cachePath).Length -gt 400) {
                    Send-Bytes $res ([System.IO.File]::ReadAllBytes($cachePath)) "audio/mpeg"
                    continue
                }
                try {
                    $speedArg = if ($isSlow -eq "1") { "&ttsspeed=0.35" } else { "" }
                    $ttsUrl = "https://translate.googleapis.com/translate_tts?client=gtx&ie=UTF-8&tl=de" + $speedArg + "&q=" + [System.Uri]::EscapeDataString($qText)
                    $wc = New-Object System.Net.WebClient
                    $wc.Headers.Add("User-Agent", "Mozilla/5.0")
                    $mp3Bytes = $wc.DownloadData($ttsUrl)
                    if ($mp3Bytes.Length -gt 400) {
                        [System.IO.File]::WriteAllBytes($cachePath, $mp3Bytes)
                        Send-Bytes $res $mp3Bytes "audio/mpeg"
                    } else {
                        Send-Json $res @{ ok = $false; error = "Empty TTS audio" } 502
                    }
                } catch {
                    Send-Json $res @{ ok = $false; error = $_.Exception.Message } 502
                }
                continue
            }

            if ($rawPath -eq "/api/translate" -and $req.HttpMethod -eq "GET") {
                $qText = ""
                $rawQ = ($req.Url.Query -replace '^\?', '')
                foreach ($pair in ($rawQ -split '&')) {
                    if (-not $pair) { continue }
                    $kv = $pair -split '=', 2
                    $k = [System.Uri]::UnescapeDataString(($kv[0] -replace '\+', ' '))
                    $v = if ($kv.Length -gt 1) { [System.Uri]::UnescapeDataString(($kv[1] -replace '\+', ' ')) } else { "" }
                    if ($k -eq "q") { $qText = ($v -replace '\s+', ' ').Trim() }
                }
                if (-not $qText -or $qText.Length -gt 500) {
                    Send-Json $res @{ ok = $false; error = "Provide 1-500 chars in ?q=" } 400
                    continue
                }
                $cKey = $qText.ToLowerInvariant()
                if ($translateCache.ContainsKey($cKey)) {
                    Send-Json $res @{ ok = $true; text = $translateCache[$cKey]; provider = "cache" }
                    continue
                }
                $translated = ""
                $provider = ""
                try {
                    $wc = New-Object System.Net.WebClient
                    $wc.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131.0.0.0 Safari/537.36")
                    $c5Url = "https://clients5.google.com/translate_a/t?client=dict-chrome-ex&sl=de&tl=en&q=" + [System.Uri]::EscapeDataString($qText)
                    $rawJson = [System.Text.Encoding]::UTF8.GetString($wc.DownloadData($c5Url))
                    $parsed = $rawJson | ConvertFrom-Json
                    if ($parsed -is [System.Array] -and $parsed.Count -gt 0) {
                        if ($parsed[0] -is [string]) {
                            $translated = [string]$parsed[0]
                        } elseif ($parsed[0] -is [System.Array] -and $parsed[0].Count -gt 0 -and ($parsed[0][0] -is [string])) {
                            $translated = [string]$parsed[0][0]
                        }
                    } elseif ($parsed.sentences) {
                        $translated = (($parsed.sentences | ForEach-Object { $_.trans }) -join "")
                    }
                    if ($translated) { $provider = "google-c5" }
                } catch {}

                if (-not $translated) {
                    try {
                        $wc2 = New-Object System.Net.WebClient
                        $wc2.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131.0.0.0 Safari/537.36")
                        $gtxUrl = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=de&tl=en&dt=t&q=" + [System.Uri]::EscapeDataString($qText)
                        $rawJson2 = [System.Text.Encoding]::UTF8.GetString($wc2.DownloadData($gtxUrl))
                        $parsed2 = $rawJson2 | ConvertFrom-Json
                        if ($parsed2 -is [System.Array] -and $parsed2[0] -is [System.Array]) {
                            $translated = (($parsed2[0] | ForEach-Object { $_[0] }) -join "")
                        }
                        if ($translated) { $provider = "google-gtx" }
                    } catch {}
                }

                $translated = ($translated -replace '\s+', ' ').Trim()
                if ($translated) {
                    if ($translateCache.Count -gt 800) { $translateCache.Clear() }
                    $translateCache[$cKey] = $translated
                    Send-Json $res @{ ok = $true; text = $translated; provider = $provider }
                } else {
                    Send-Json $res @{ ok = $false; error = "Translation unavailable" } 502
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
