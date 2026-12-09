---
name: mistake-drill
description: >-
  Generates and administers targeted 12-15 item remediation drills from MISTAKE_LEDGER.md to break 3-strike grammar locks, track multi-day resolution streaks, and prepare Anki mistake-reversal flashcards. Use when the student runs /mistake-drill or whenever any error tag reaches 3 unresolved strikes.
---

# Mistake-Drill Procedure

## Step 1: Audit Mistake Ledger
1. Verify today's real date (`Get-Date` / `date`).
2. Read [MISTAKE_LEDGER.md](../../../MISTAKE_LEDGER.md) and [STATE.md](../../../STATE.md).
3. Prioritize target categories in this strict order:
   - First: Any tag with `>= 3` active unresolved errors (`3-Strike Alert = YES`)
   - Second: Any `[CRITICAL]` unresolved entry
   - Third: Highest-count `[OPEN]` tags

If `MISTAKE_LEDGER.md` has 0 unresolved errors, run a **Preventive Trap Drill** (top A1/A2 traps: `der/die/das`, V2 inversion, *Akkusativ vs Dativ*, flipped numbers) OR report clean status.

## Step 2: Build the 12–15 Item Drill File
Create `drills/YYYY-MM-DD-<category-slug>-drill.md` containing **12–15 targeted items** structured across 3 drill types (save questions cleanly; keep the answer key separated or collapsed at the bottom of the file, and NEVER paste answers in chat before the student responds!):
1. **Part A — Spot & Fix the Error (4–5 items):** Built directly from the student's actual past `My Wrong German` sentences (slightly varied so they must apply the rule, not memorize one sentence).
2. **Part B — English -> German Chunk Transformation (4–5 items):** Force active German production under the exact weak structure (showing Goethe + Street options where relevant).
3. **Part C — Rapid Article / Case / Word-Order Sprint (4–5 items):** Fast-fire gap fills or scrambled-word builds (`🔵 der / 🔴 die / 🟢 das` + plural checked).

## Step 3: Administer Interactively in Batches
1. Present **Part A** first (4–5 items ONLY) in chat and WAIT for student answers. Never give answers early.
2. Grade Part A line-by-line, explain the exact underlying rule concisely, then present **Part B**, wait, grade, then **Part C**.
3. Log any brand-new errors in [MISTAKE_LEDGER.md](../../../MISTAKE_LEDGER.md).

## Step 4: Update Streaks, Clear 3-Strike Locks & Stage Anki Cards
1. **Score Evaluation:**
   - If student scores **>= 85%** on the drill: clear the `[3-STRIKE_LOCKED]` pause for that tag so new grammar lessons may resume!
   - If `< 85%`: keep the 3-strike freeze active and schedule a shorter follow-up mini-round on the remaining missed items.
2. **3-Day Resolution Rule Check:**
   - For each previously logged error that the student answered cleanly today, increment `Streak (0/3)` by `+1` **only if today is a new calendar date** compared to when the streak was last incremented.
   - Change `Status` to `[RESOLVED]` ONLY when `Streak` reaches `3/3` across 3 separate days!
3. Update `Tag Counter Summary` in [MISTAKE_LEDGER.md](../../../MISTAKE_LEDGER.md) and sync `active_3_strike_alerts` in [STATE.md](../../../STATE.md).
4. Append a `## Suggested Anki Reversal Cards` section at the bottom of `drills/YYYY-MM-DD-<category-slug>-drill.md` formatted for `/end-day` export (with `#1E88E5` `der`, `#E53935` `die`, `#43A047` `das` HTML spans).
