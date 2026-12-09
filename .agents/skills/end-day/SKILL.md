---
name: end-day
description: >-
  Closes out a German study session in ~2 minutes: prompts for completed work and 3-6 original German sentences, corrects sentences with exam-vs-natural phrasing, updates logs, syllabus, mistakes, chunks, and state, and exports a color-coded Anki TSV file. Use when the student runs /end-day or finishes studying for the day.
---

# End-Day Procedure

## Step 1: Verify Date & Prompt for Quick Wrap-Up
1. Run terminal date check (`Get-Date -Format "yyyy-MM-dd (dddd)"` or `date`).
2. If the student has NOT yet provided today's wrap-up details, ask concisely for all 4 items in one short message and **WAIT** for their reply:
   - **Anki:** Due reviews cleared + how many new words added today?
   - **Videos & *Nicos Weg*:** Which `@LearnGermanOriginal` lesson(s) & DW *Nicos Weg* lesson(s) finished?
   - **Shadowing & Self-Talk:** How many minutes of active shadowing / passive podcast audio + 60-second solo *Selbstgespräch* completed?
   - **Daily German Production (Mandatory!):** Write **3–6 original German sentences** (or a mini daily diary) using today's grammar/chunks! *(Tip: speak them out loud first in your 60s *Selbstgespräch*, then type them! On `MAINTENANCE_MODE` days, ask for 2–3 quick sentences if energy permits, or confirm reviews + passive audio done.)*

## Step 2: Thoroughly Grade & Correct Daily German Sentences
Once the student submits their 3–6 German sentences:
1. For EVERY sentence provide:
   - **Grammar Fix:** Corrected clean Goethe/Standard German (mark exact edits).
   - **Natural Native Version (*Alltagsdeutsch*):** How a real German speaker in Berlin/Munich/Hamburg would naturally say it.
   - **Noun Rule Check:** Ensure every noun mentioned includes `🔵 der / 🔴 die / 🟢 das` + plural.
2. **Update [MISTAKE_LEDGER.md](../../../MISTAKE_LEDGER.md):**
   - Log every new error under its strict tag (`[ARTICLE]`, `[PLURAL]`, `[WORD_ORDER_V2]`, `[WORD_ORDER_END]`, `[CASE_AKK]`, `[CASE_DAT]`, `[VERB_CONJ]`, `[PERFEKT]`, `[PREP]`, `[NUMBERS_TIME]`, `[LITERAL_EN]`, `[SPELLING_UMLAUT]`).
   - Check previously `[OPEN]` / `[CRITICAL]` entries: if the student used that exact pattern accurately unprompted in today's sentences/lessons, increment `Streak (0/3)` by `+1` (only once per calendar date; mark `[RESOLVED]` when `3/3` is reached!).
   - Update `Tag Counter Summary` and check for any new 3-Strike triggers.

## Step 3: Update Core Workspace Files
1. **`daily_logs/YYYY-MM-DD.md`:** Append/update today's completed resources, Anki counts, shadowing minutes, test/drill scores, corrected daily German sentences, and mistakes logged.
2. **[SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md):** Check off `[x]` all lessons/chapters/skills genuinely completed today.
3. **[CHUNK_BANK.md](../../../CHUNK_BANK.md):** Add 2–6 high-utility chunks learned or corrected today (always with `🔵 der / 🔴 die / 🟢 das` + plural).
4. **[STATE.md](../../../STATE.md):**
   - Increment `study_streak_days` (if active study or maintenance minimum met today).
   - Update `last_verified_date`, `playlist_a1_progress`, `nicos_weg_a1_progress`, `nicos_weg_a2_progress`, `anki_a1_words`, `anki_a2_words`, `active_3_strike_alerts`, and `pace_status`.
   - If completed output exceeded or fell behind [ROADMAP.md](../../../ROADMAP.md) significantly, run [reschedule](../reschedule/SKILL.md) to keep projections accurate.
5. **Sync Shadowing Studio (`studio/data/`):**
   - Check `studio/data/progress.json` to see how many spoken `5/5` cards and watched videos the student completed today, and log that count in `daily_logs/YYYY-MM-DD.md`.
   - Whenever new lessons or A2 units unlock, append a matching level-scoped prompt into `selbstgespraech` inside `studio/data/curriculum.json` so tomorrow's Studio solo-talk tab stays matched to today's completed grammar! *(Note: `CHUNK_BANK.md` and `SYLLABUS_A1_A2.md` sync automatically into the Studio via `/api/today`.)*

## Step 4: Export Color-Coded Anki Deck (`.tsv`)
Generate `anki/anki_import_YYYY-MM-DD.tsv` (UTF-8, **tab-separated**: `Front\tBack\tTags`, **strictly one card per line** — use `<br>` instead of raw newlines inside fields!).
- Include today's newly learned chunks + mistake-reversal cards (from today's errors or `drills/`).
- Use exact HTML color spans for every noun:
  - Masculine: `<span style="color:#1E88E5">der ...</span>`
  - Feminine: `<span style="color:#E53935">die ...</span>`
  - Neuter: `<span style="color:#43A047">das ...</span>`
- Example single-line row:
  `I have an appointment at 10 o'clock.<br><small>(Goethe + Everyday)</small>	Ich habe <span style="color:#1E88E5">einen Termin (der Termin, die Termine)</span> um zehn Uhr.	A1::Chunks::Daily`
- Note clearly if no new cards were generated (e.g., Maintenance Mode day with 0 new cards -> skip creating an empty `.tsv` or note `0 new cards today`).
- Remind student when `.tsv` is created: *Anki -> File -> Import -> Tab-separated -> check "Allow HTML in fields".*

## Step 5: 1-Line Tomorrow Preview
Close with a motivating sign-off and a crisp **1-line preview of tomorrow's exact mission**.
