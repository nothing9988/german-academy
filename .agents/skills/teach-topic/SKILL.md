---
name: teach-topic
description: >-
  Teaches one German grammar rule or real-life communication topic using strict interactive micro-loops, color-coded noun articles and plurals, exam-vs-street comparisons, error logging, and note creation. Use when the student runs /teach-topic or asks to learn a specific lesson or grammar point.
---

# Teach-Topic Procedure (Interactive Micro-Loop)

## Step 1: Pre-Flight Gate & Topic Selection
1. Verify today's real date if not already verified in this conversation (`Get-Date` / `date`).
2. Check [STATE.md](../../../STATE.md) and [MISTAKE_LEDGER.md](../../../MISTAKE_LEDGER.md):
   - If `current_mode` is `MAINTENANCE_MODE`, remind the student no new heavy syllabus load is scheduled today (offer a 5-min quick review only if they insist).
   - If any tag in [MISTAKE_LEDGER.md](../../../MISTAKE_LEDGER.md) has **3+ unresolved strikes**, STOP and require clearing it first with [mistake-drill](../mistake-drill/SKILL.md) before teaching new grammar.
3. Identify the topic: either the one named by the student, or the next unchecked topic in `daily_logs/YYYY-MM-DD.md` / [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md).
4. **Audio-First & Syllabus-Boundary Pre-Flight Gate (CRITICAL):**
   - If the topic is a brand-new lesson (`L16+`) and the student has NOT yet watched its verified video or shadowed its audio in the **Shadowing Studio** (`http://127.0.0.1:8765`), STOP before running written drills! Give them the exact verified video link from [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md) + Studio tab first, and ask them to reply once they've watched & shadowed it.
   - Keep ALL examples and prompts strictly inside vocabulary/grammar from **completed lessons** (`[x]` in [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md)) plus the single new topic being taught — NEVER spring untaught words or grammar on a beginner!

## Step 2: Deliver the Micro-Loop (NO Walls of Text!)
Present ONLY Stages 1–4 first, then **STOP and WAIT** for the student's reply. NEVER reveal solutions prematurely.

1. **Why It Matters (1–2 lines):**
   - Explain clearly how this unlocks points in the Goethe exam AND solves a real situation in Germany.
2. **Core Pattern (max 5–6 lines + clean table/formula):**
   - Give the exact mechanical rule in concise visual form.
   - Call out the #1 English-speaker trap (e.g., *V2 inversion*, *hat vs ist*, *literal English phrasing*).
3. **5 High-Frequency Chunks:**
   - Every German noun MUST include color-coded article + plural: e.g., `🔵 der Termin (die Termine)`, `🔴 die Fahrkarte (die Fahrkarten)`, `🟢 das Formular (die Formulare)`.
   - Show both **Goethe Exam German** and **Real Everyday Street German (*Alltagsdeutsch*)** where they differ.
4. **Guided Active Practice (3–5 Prompts):**
   - Mix prompt types: English -> German chunk translation, fill-in-the-blank article/case/verb, spot-the-error sentence, or 2-line mini-roleplay.
   - End with: *"Your turn! Reply with your answers 1–<N> (guess if unsure — no looking up!)."*

## Step 3: Grade, Explain & Log (After Student Replies)
1. **Grade every single answer** (`✅` or `❌`) clearly.
2. Explain *why* each mistake happened in 1–2 crisp lines, enforcing `🔵 der / 🔴 die / 🟢 das` + plural on every noun mentioned.
3. For every error made:
   - Log it immediately in [MISTAKE_LEDGER.md](../../../MISTAKE_LEDGER.md) with the exact tag (`[ARTICLE]`, `[PLURAL]`, `[WORD_ORDER_V2]`, `[WORD_ORDER_END]`, `[CASE_AKK]`, `[CASE_DAT]`, `[VERB_CONJ]`, `[PERFEKT]`, `[PREP]`, `[NUMBERS_TIME]`, `[LITERAL_EN]`, `[SPELLING_UMLAUT]`) and update the `Tag Counter Summary`.
   - If a previously logged error pattern is produced **correctly**, increment its `Streak (0/3)` if it hasn't been credited yet today (only mark `[RESOLVED]` at `3/3` across 3 separate calendar days).
   - If any tag hits `3` active occurrences, trigger the 3-Strike Alert immediately!
4. **Save & Sync Knowledge:**
   - Add 2–5 high-value chunks from the lesson to [CHUNK_BANK.md](../../../CHUNK_BANK.md).
   - Write a crisp cheat sheet to `notes/<topic-slug>.md` (rule summary + table + 5 chunks + common traps).
   - If the student scored `>=80%` on active practice (or corrected mistakes cleanly in a follow-up prompt), check off `[x]` in [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md) and update progress counters in [STATE.md](../../../STATE.md).
5. Ask whether to run a second active round (`+3 harder prompts`), continue to the next topic, or run `/find-shadowing` for native ear training on this lesson.
