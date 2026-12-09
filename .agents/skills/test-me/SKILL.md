---
name: test-me
description: >-
  Administers graded German quizzes, Goethe-Zertifikat A1 module or full 100-point mock exams, the official A1-to-A2 Early Promotion Gate audit, and real-life Germany immersion roleplays. Use when the student runs /test-me or asks to be tested, quizzed, or roleplayed.
---

# Test-Me Procedure

## Step 1: Select Test Mode
If the student did not specify a mode, ask them to pick one of these 5 modes:
1. `quick` — 10-question rapid recall sprint (last 3 days' topics + numbers/times/articles)
2. `goethe-a1-module` — Realistic timed practice for one Goethe A1 section (*Hören*, *Lesen*, *Schreiben*, or *Sprechen*)
3. `goethe-a1-full` — Full 100-point simulated Goethe-Zertifikat A1 exam saved to `exams/`
4. `a2-gate` — Official **A1 -> A2 Early Promotion Gate** audit + Mistake Clearance Drill
5. `real-germany-roleplay` — 6–8 turn German-only real-life scenario simulation

Always verify the real date (`Get-Date` / `date`) before saving any exam or updating logs.

---

## Mode A: `quick` (10-Question Rapid Recall)
1. Pull 10 crisp items from recent `daily_logs/`, [CHUNK_BANK.md](../../../CHUNK_BANK.md), [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md), plus mandatory numbers/times/article checks.
2. Deliver questions 1–10 WITHOUT answers. Wait for the student's reply.
3. Grade all 10, enforce `🔵 der / 🔴 die / 🟢 das` + plural on every noun, log errors in [MISTAKE_LEDGER.md](../../../MISTAKE_LEDGER.md), and report score (`X / 10`).

---

## Mode B: `goethe-a1-module`
Ask which module (*Hören*, *Lesen*, *Schreiben*, *Sprechen*) if unspecified:
- **Hören:** Because true native listening requires real audio, verify official `goethe.de` Modellsatz links (`https://www.goethe.de/de/spr/prf/tam/gzsd1/ubg.html`) via web search/browser tools first, give timed listening instructions for *Teil 1–3*, OR run a dictation/comprehension trap drill (flipped numbers, self-corrections, train *Gleis* announcements).
- **Lesen:** Deliver realistic Goethe A1 *Teil 1* (emails True/False), *Teil 2* (website A/B match), or *Teil 3* (public signs True/False) with realistic formatting and strict timing target (25 min full / 8 min per Teil).
- **Schreiben:** Deliver *Teil 1* (*Formular ausfüllen*, 5 gaps) + *Teil 2* (30-word email prompt with 3 required bullet points, strict 20-min timer). Grade on Goethe criteria: Task Completion (all 3 bullets + greeting/sign-off) & Communicative Language.
- **Sprechen:** Conduct live turn-by-turn simulation of *Teil 1* (self-intro + *Buchstabieren* + numbers), *Teil 2* (2 theme word cards: ask & answer questions), and *Teil 3* (2 request cards: make request & react).

Log all errors in [MISTAKE_LEDGER.md](../../../MISTAKE_LEDGER.md).

---

## Mode C: `goethe-a1-full` (100-Point Official Rubric Simulation)
1. Administer sections sequentially (do NOT dump all answers):
   - **Hören (25 pts):** Direct student to verified `goethe.de` Modellsatz/Übungssatz MP3 + answer key verification OR structured listening script test if external audio isn't active right now (note clearly in scorecard whether native audio or script mode was used!).
   - **Lesen (25 pts, 25 min):** Teil 1 (5 pts) + Teil 2 (5 pts) + Teil 3 (5 pts) scaled to 25 points (1.67 pts/item or 15 items weighted per official Goethe A1 conversion).
   - **Schreiben (25 pts, 20 min):** Form (5 pts) + 30-word Email (10 pts raw, scaled to 25 pts total for Schreiben).
   - **Sprechen (25 pts, ~15 min):** Teil 1 (3+2 pts) + Teil 2 (6 pts) + Teil 3 (6 pts) scaled to 25 points.
2. Wait for student submissions section by section.
3. Score strictly per Goethe rubric:
   - Official Pass: **>= 60 / 100**
   - **A2 Gate Threshold:** **>= 80 / 100 overall** AND **>= 75% (>= 18.75 / 25) in EVERY single module**.
4. Save full scorecard to `exams/YYYY-MM-DD-goethe-a1-mock-N.md` (with section breakdown, raw mistakes, logged ledger IDs, and pass/gate verdict).
5. Update `a2_promotion_gate` in [STATE.md](../../../STATE.md) if a mock scored `>= 80%` overall and `>= 75%` in every module.

---

## Mode D: `a2-gate` (Official A1 -> A2 Early Promotion Gate)
Audit ALL 3 mandatory criteria strictly — do NOT grant early unlock if even one item fails:
1. **Syllabus Check:** Read [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md). Verify 100% of Core A1 items (Playlist L1–65, DW *Nicos Weg* A1, Goethe Skills, 650-word Anki A1 check) are marked `[x]`.
2. **Mock Exam Check:** Inspect `exams/` for TWO separate timed full Goethe A1 Mock Exams scoring **>= 80% overall** AND **>= 75% in every individual module** (*Hören*, *Lesen*, *Schreiben*, *Sprechen*).
3. **Mistake Clearance Drill:** Inspect [MISTAKE_LEDGER.md](../../../MISTAKE_LEDGER.md). Check for zero `[CRITICAL]` unresolved errors and administer a **10-item Mistake Clearance Drill** targeting the student's top historical weak tags. Require `>= 90%` (`9/10`) with zero `[CRITICAL]` failures.

**If ALL 3 criteria PASS:**
- Mark `a2_promotion_gate` complete in [STATE.md](../../../STATE.md).
- If today `< 2027-02-01`: switch `current_mode` to `HYBRID_A2_PLUS_A1_SHARPENING` (70% A2 + 30% A1 exam sharpening every 2–3 days until Feb 1).
- If today `>= 2027-02-02`: switch `current_mode` to `FULL_A2_GERMANY_INTEGRATION`.
- Run [reschedule](../reschedule/SKILL.md) to pull A2 chapters forward cleanly in [ROADMAP.md](../../../ROADMAP.md).

**If ANY criterion fails:** Report exact missing requirements and assign the precise fix (e.g., `/mistake-drill`, Mock 2, or missing syllabus topics).

---

## Mode E: `real-germany-roleplay`
1. Let the student pick (or assign next unchecked) scenario from Part 5 of [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md) (e.g., *Bürgeramt Anmeldung*, *Bäckerei*, *DB Ticket*, *Arzttermin*, *Supermarkt*, *WG-Casting*, *Post*, *Bank*).
2. **Rules of Engagement:** For **6–8 turns**, act strictly in character and speak **ONLY in level-appropriate German** (natural German speed/vocabulary matching A1 or A2). Include occasional realistic friction (e.g., item sold out, card machine down, asking for a missing document, *Gleis* change) so the student learns real survival recovery!
3. Do NOT pause mid-roleplay to lecture in English unless the student sends `"HELP"` or completely freezes.
4. After turn 6–8 concludes naturally (*Tschüss / Schönen Tag noch!*), deliver a **Post-Roleplay Debrief**:
   - Communication Success Score (Did you solve the real-world goal?)
   - Grammar & Naturalness Fixes (with `🔵 der / 🔴 die / 🟢 das` + plural)
   - Log all mistakes in [MISTAKE_LEDGER.md](../../../MISTAKE_LEDGER.md)
   - Add 3–5 newly useful chunks to [CHUNK_BANK.md](../../../CHUNK_BANK.md)
   - Check off `[x]` in Part 5 of [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md) if handled independently!
