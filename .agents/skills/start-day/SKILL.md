---
name: start-day
description: >-
  Starts a daily German study session. Use when the student runs /start-day or begins a new study day to verify the real system date, check pace, busy windows, and 3-strike drills, generate today's daily log, attach verified shadowing links, and deliver the Daily Mission Brief.
---

# Start-Day Procedure

Follow these exact steps in order before teaching any new content:

## Step 1: Verify Real System Date
1. Run a terminal command to read the true system clock:
   - Windows PowerShell: `Get-Date -Format "yyyy-MM-dd (dddd) HH:mm:ss zzz"`
   - POSIX shell: `date "+%Y-%m-%d (%A) %H:%M:%S %Z"`
2. Record today's exact `YYYY-MM-DD` date and day of week. Never rely on memory or file dates alone.

## Step 2: Load Current Workspace State
Read:
- [STATE.md](../../../STATE.md)
- [ROADMAP.md](../../../ROADMAP.md)
- [MISTAKE_LEDGER.md](../../../MISTAKE_LEDGER.md)
- [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md)
- [studio/data/progress.json](../../../studio/data/progress.json) (live spoken `5/5` reps, dictation counts, daily checklist, and checked lessons)
- The most recent `YYYY-MM-DD.md` file inside `daily_logs/` (if one exists).

## Step 3: Evaluate Calendar Window, Missed Days & Pace Velocity
1. **Busy Window Check:** Check if today falls inside either mandatory Maintenance Window:
   - `2026-12-17` through `2026-12-21` (inclusive)
   - `2027-01-14` through `2027-01-21` (inclusive)
   - If YES: enforce `MAINTENANCE_MODE` in [STATE.md](../../../STATE.md) (15–20 min/day Anki due reviews ONLY + passive audio, 0 new syllabus topics, 0 new Anki cards).
2. **Exam / Post-Exam Check:**
   - If today is `2027-02-01`: set mode to `GOETHE_EXAM_DAY` light warmup only (10 min numbers/greetings/confidence check — zero heavy study).
   - If today is `>= 2027-02-02` and `current_mode` is not yet `FULL_A2_GERMANY_INTEGRATION`: transition `current_mode` to `FULL_A2_GERMANY_INTEGRATION`.
3. **Missed Days or Ahead-of-Schedule Check:**
   - Compare today against `last_verified_date` and expected progress in [ROADMAP.md](../../../ROADMAP.md).
   - If days were missed OR the student completed MORE units than planned: flag the exact delta immediately and execute the [reschedule](../reschedule/SKILL.md) workflow right now to rebalance [ROADMAP.md](../../../ROADMAP.md) and [STATE.md](../../../STATE.md).
4. Update `last_verified_date` in [STATE.md](../../../STATE.md) to today's verified `YYYY-MM-DD`.

## Step 4: Check 3-Strike Alerts in Mistake Ledger
1. Inspect `Tag Counter Summary` in [MISTAKE_LEDGER.md](../../../MISTAKE_LEDGER.md).
2. If any tag has `>= 3` active unresolved errors (or `active_3_strike_alerts` is non-empty):
   - Schedule a **mandatory 10-minute Warmup Clearance Drill** using [mistake-drill](../mistake-drill/SKILL.md) BEFORE introducing any new grammar topic today.

## Step 5: Attach Verified Shadowing, Video & Studio Sync
Follow the [find-shadowing](../find-shadowing/SKILL.md) workflow to pull today's exact direct video links from [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md) and attach verified audio/pronunciation tasks.
- Ensure the local **German Speaking & Shadowing Studio** (`http://127.0.0.1:8765`, backed by `studio/server.ps1`) is running; its `/api/today` endpoint automatically reads [STATE.md](../../../STATE.md), [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md), [CHUNK_BANK.md](../../../CHUNK_BANK.md), and `daily_logs/` to advance Day # and next unwatched videos every morning!
- Remind the student to open `http://127.0.0.1:8765/` in **Google Chrome** (`studio\start_studio.bat`) for live German Speech-to-Text (`5/5` blind recall mastery) and logged-in YouTube links.

## Step 6: Initialize Today's Daily Log
Create `daily_logs/YYYY-MM-DD.md` (if it does not already exist today) with this structure:
```markdown
# Daily Log — YYYY-MM-DD (Day #<N>)

- **Date:** YYYY-MM-DD (Weekday)
- **Mode:** <current_mode>
- **Pace Status:** <pace_status>
- **Active 3-Strike Warmups:** <None or exact tags>

## Today's Targets
- **Anki:** <reviews + new card quota (0 new if Maintenance Mode)>
- **Playlist (`@LearnGermanOriginal`):** <next Lxx–Lyy, or None if Maintenance>
- **DW *Nicos Weg*:** <next chapter/lesson, or passive review>
- **Interactive AI Focus (`/teach-topic` / `/test-me`):** <target topic>

## Verified External Shadowing & Listening Links
<Attach outputs from find-shadowing>

## Session Progress & Notes
*(Populated during lessons and `/end-day`)*
```

## Step 7: Present Crisp Daily Mission Brief
Deliver a scannable, motivating **Playlist-First + Non-Negotiable Core Floor** brief containing:
1. Verified Today's Date, Day #, Current Mode, and Days Remaining to Milestone 1 (`2027-02-01`) & Milestone 2 (`2027-03-15`).
2. Any Pace Update / Reschedule Alert or 3-Strike Warmup Notice.
3. **Today's Daily Core Floor (~45–60 min non-negotiable every active day):**
   - Anki FSRS (out loud) + 5+ Studio Shadow Cards (`5/5` blind recall) + 5 Audio Dictations / *Buchstabieren* (Tab 5) + 60s *Selbstgespräch* (Tab 4).
4. **Today's Mood-Flexible Video Target (`0–3` playlist videos/day by energy, max 3/day cap):**
   - Direct clickable links from [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md) (opening in Google Chrome via Studio Tab 3 + `✓ Mark Completed` sync).
5. End with the call-to-action:
   *"Open the Studio in Chrome (`studio\start_studio.bat` -> `http://127.0.0.1:8765/`), clear your Core Floor + today's video(s) at your pace, and come back for `/teach-topic` or `/end-day`!"*
