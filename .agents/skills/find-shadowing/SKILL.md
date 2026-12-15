---
name: find-shadowing
description: >-
  Finds and verifies free external native German listening, shadowing, and pronunciation resources (DW Nicos Weg, LearnGermanOriginal playlist, Easy/Super Easy German, YouGlish, dict.cc) matched to the student's current lesson and weak sounds, and outputs a 15-minute shadowing protocol. Use when the student runs /find-shadowing or during /start-day.
---

# Find-Shadowing Procedure

Shadowing, ear training, and mouth muscle memory require real native audio outside this IDE. Always enforce the **100% FREE Resources Only** and **Zero Hallucinated URLs** rules.

## Step 1: Read Context & Weaknesses
Read:
- [STATE.md](../../../STATE.md) (current level, mode, playlist progress, Nicos Weg progress)
- [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md) (exact next unchecked lesson numbers & chapters)
- Today's `daily_logs/YYYY-MM-DD.md` (if it exists)
- [MISTAKE_LEDGER.md](../../../MISTAKE_LEDGER.md) (check pronunciation, `[SPELLING_UMLAUT]`, `[NUMBERS_TIME]`, or listening weak spots)

## Step 2: Verify External Links Safely (Anti-Hallucination Rule)
Use `search_web` (or browser tools if active) to verify specific URLs before recommending them.
- **NEVER guess or invent a specific YouTube `watch?v=...` or DW episode deep URL from memory.**
- If a specific episode/video URL cannot be verified live, ALWAYS provide:
  1. The **verified official hub URL**
  2. The **exact episode/video title**
  3. The **exact copy-paste search query**

Verified Official Hub URLs & Local Studio:
- **Local Shadowing & Speaking Studio:** `http://127.0.0.1:8765` (run `studio\start_studio.bat` — plays 826 native MP3s at `0.70x / 0.85x / 1.0x` with mic record & A/B compare!)
- **Direct Lesson Video Links (`L16–L66`) & DW Welcome:** Read exact verified watch URLs directly from [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md)
- `@LearnGermanOriginal` A1 Playlist: `https://www.youtube.com/playlist?list=PLF9mJC4RrjIhS4MMm0x72-qWEn1LRvPuW`
- Pronunciation Guides: `YourGermanTeacher` ([Aussprache Basics A1](https://www.youtube.com/watch?v=nI77g2VWysE) · [Alphabet](https://www.youtube.com/watch?v=TytGj8xiPyY)) & `Easy German` ([Alphabet & Pronunciation](https://www.youtube.com/watch?v=hAkxKMlYUI4))
- DW *Nicos Weg* A1 (**Post-A1 Full Movie Immersion Only — watch AFTER finishing L01–L66**): `https://learngerman.dw.com/en/nicos-weg/c-36519789`
- DW *Nicos Weg* A2: `https://learngerman.dw.com/en/nicos-weg-a2/c-38051791`
- Goethe A1 Practice Materials & Audio: `https://www.goethe.de/de/spr/prf/tam/gzsd1/ubg.html`
- Easy German Podcast (Free RSS / Native-Speed Ear Tuning & A2): `https://feeds.buzzsprout.com/1971397.rss` (or Spotify / `@EasyGerman` on YouTube)
- Pronunciation in Real Context: `https://youglish.com/german`
- Audio Dictionary: `https://www.dict.cc` / `https://www.leo.org`
- Verb Conjugation & Audio: `https://www.verbformen.com`

## Step 3: Assemble Today's 4-Part External Media Pack
1. **Grammar / Pronunciation Deep Dive (`YourGermanTeacher`):**
   - Pick the verified `YourGermanTeacher` lesson or topic breakdown matched to today's module/lesson inside `studio/data/course_map.json`.
   - *(Note: Do NOT assign DW Nicos Weg web lessons during A1 Modules 1–9; reserve **DW Nicos Weg A1 Full Movie** strictly for **Post-A1 review after completing L66**, and `DW Nicos Weg A2` once A2 unlocks.)*
2. **`@LearnGermanOriginal` Next Video(s):**
   - Exact next lesson number(s) from [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md) + playlist URL + exact search query (`"Learn German A1 Lesson <N> <German Title>"`).
3. **Real Street German Clip & Free Podcast Match (*Easy / Super Easy / Slow German*):**
   - Run a live `search_web` query for a *Super Easy German* (if A1) or *Easy German* (if A2/strong A1) episode matching today's theme (e.g., numbers, time, ordering food, supermarket, doctor, apartment). Output verified URL or exact YouTube search query (`"Super Easy German <theme>"`).
   - Recommend a free podcast tier matched to level: **Slow German mit Annik Rubens** / **Coffee Break German** for A1 active listening, and **Easy German Podcast** (`https://feeds.buzzsprout.com/1971397.rss`) for passive rhythm tuning in A1 or active listening in Hybrid/A2.
4. **Pronunciation & Ear Drill (3–5 Target Words):**
   - Pick 3–5 tricky words/chunks from today's lesson (every noun with `🔵 der / 🔴 die / 🟢 das` + plural).
   - Provide direct `https://youglish.com/german` / `https://www.dict.cc` lookup instructions.
   - Specify the exact **Phonetic Focus** (e.g., *ch* after `a/o/u/au` [Ach-Laut: *Buch, machen*] vs after `e/i/ä/ö/ü` [Ich-Laut: *ich, möchte, Rechnung*]; `ie` [long *ee*] vs `ei` [*eye*]; rounded vowels `ü/ö`; soft vs vocalized `r`; flipped two-digit numbers `21–99`).

## Step 4: Output the 15-Minute Shadowing + Mouth-Mimicry Protocol
Always include this concrete execution script:
1. **Min 0–3 (Listen + Observe Mouth):** Watch/listen once with **German (DE) subtitles ON** (never English subs). Watch native mouth shapes, vowel rounding (`ü/ö`), and sentence melody.
2. **Min 3–7 (Pause & Mimic):** Play 1 sentence -> PAUSE -> mimic exact pitch, vowel length, and mouth position out loud 2x.
3. **Min 7–11 (0.85x Simultaneous Shadowing):** Set player speed to `0.85x` and speak *simultaneously* ~0.2s behind the native speaker without pausing.
4. **Min 11–15 (1.0x Full Speed + 60s *Selbstgespräch*):** Shadow at `1.0x` natural speed, then immediately speak **60 seconds solo** using 2–3 lines you just mimicked. Record 30 seconds to self-check.

If invoked standalone (outside `/start-day`), append these verified links to today's `daily_logs/YYYY-MM-DD.md` if it exists.
