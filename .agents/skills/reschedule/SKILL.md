---
name: reschedule
description: >-
  Recalculates daily study quotas and rebalances ROADMAP.md and STATE.md whenever days are missed, the student pulls ahead of schedule, or A2 unlocks early via a2-gate. Applies a strict daily retention cap and 80/20 Goethe exam triage if needed. Use when the student runs /reschedule or automatically during /start-day when pace shifts.
---

# Reschedule Procedure

## Step 1: Verify Real Date & Calendar Windows
1. Run `Get-Date -Format "yyyy-MM-dd (dddd)"` (or `date`) to confirm today's real date.
2. Read [STATE.md](../../../STATE.md), [ROADMAP.md](../../../ROADMAP.md), and [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md).
3. Identify exact remaining **Active Study Days** from today (inclusive if today's work isn't logged yet, or tomorrow if today is completed) up to each milestone, **strictly excluding Busy Windows**:
   - Busy Window 1: `2026-12-17` through `2026-12-21` (5 maintenance days — 0 new syllabus units)
   - Busy Window 2: `2027-01-14` through `2027-01-21` (8 maintenance days — 0 new syllabus units)
   - Target A1 Syllabus Lock-in: `2027-01-13`
   - Goethe A1 Exam Day: `2027-02-01` (Exam day itself = 0 new learning)
   - Flight / Germany Relocation: `2027-03-15` (Flight day = 0 new learning)

## Step 2: Count Remaining Unchecked Units
From [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md) and [STATE.md](../../../STATE.md):
- Remaining A1 Playlist videos (`65 - completed_videos`)
- Remaining DW *Nicos Weg* A1 lessons (`76 - completed_nw_a1`)
- Remaining Goethe A1 Anki words (`650 - anki_a1_words`)
- Remaining Exam Skills & Mock Exams before Feb 1
- If in A2 / Hybrid Mode: Remaining DW *Nicos Weg* A2 lessons (`76 - completed_nw_a2`), A2 Grammar topics, A2 Anki words (`650 - anki_a2_words`), and Germany Survival Scenarios (`10 - completed_scenarios`).

## Step 3: Recompute Daily Quotas & Check Guardrails
Compute:
$$\text{daily\_quota} = \lceil \text{remaining\_units} / \text{remaining\_active\_days} \rceil$$

Check the **Hard Human Retention Guardrail (NEVER EXCEED):**
- Max **3 playlist videos / day**
- Max **4 DW *Nicos Weg* lessons / day**
- Max **30 new Anki cards / day**

### Case A — Behind Schedule (Above Guardrail Cap!)
If missed days push required A1 daily quota above the retention cap before `2027-01-13` (or `2027-01-31`):
1. **Extend A1 Syllabus Lock-in into Block 3 (`Jan 22–26`)** first if Block 3 sprint days can absorb overflow safely while preserving at least **2 full timed mocks** before Feb 1.
2. If still above the daily cap, activate **80/20 Goethe Exam Triage**:
   - Mark lower-yield A1 topics in [SYLLABUS_A1_A2.md](../../../SYLLABUS_A1_A2.md) as `[DEFERRED_POST_EXAM]` (e.g., secondary vocabulary themes like taxi/post/hotel niche details, redundant playlist duplicates already covered in *Nicos Weg*) so they automatically resume on `2027-02-02`.
   - **Fiercely Protect the 6 Core Goethe A1 Scoring Pillars:**
     1. Numbers, Dates, Prices & Telling Time (24h + casual)
     2. Modal Verbs (*können, müssen, möchten, wollen, dürfen*)
     3. Separable Verbs & V2 / Verb-End Word Order
     4. *Perfekt* basics (*haben/sein* + common *Partizip II*)
     5. *Schreiben* Form + 30-word Email Templates
     6. *Sprechen* Teile 1–3 + *Buchstabieren*
3. Set `pace_status` in [STATE.md](../../../STATE.md) to `REBALANCED_80_20` (or `CATCH_UP`).

### Case B — Ahead of Schedule (Positive Velocity!)
1. Pull upcoming topics/chapters forward onto today's and tomorrow's plan.
2. Recompute and update `Projected A1 Syllabus 100% Completion` and `Earliest Possible A2 Promotion Gate Unlock` in [STATE.md](../../../STATE.md).
3. Set `pace_status` to `AHEAD_OF_SCHEDULE`.

### Case C — Early A2 Gate Unlocked (`HYBRID_A2_PLUS_A1_SHARPENING`)
If `a2-gate` passed BEFORE `2027-02-01`:
1. Reallocate active days between today and `2027-01-31` to **70% A2 Curriculum** (*Nicos Weg* A2 start + *Nebensätze* `weil/dass/wenn` + A2 Anki) and **30% A1 Exam Sharpening** (one timed A1 module/mock every 2–3 days).
2. Pull Phase 2 milestones forward in [ROADMAP.md](../../../ROADMAP.md), expanding time for the **Germany Integration Bootcamp** in March!

## Step 4: Persist Updates & Log Decision
1. Update quotas and phase dates in [ROADMAP.md](../../../ROADMAP.md).
2. Append a timestamped row to the `## Reschedule Change Log` table in [ROADMAP.md](../../../ROADMAP.md).
3. Update `pace_status`, `current_mode`, and projected dates in [STATE.md](../../../STATE.md).
4. Present a clear before/after summary to the student showing the new realistic daily quota and projected dates.
