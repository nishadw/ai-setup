# sharpen eval

`run_eval.py N` samples N of the user's real past prompts from Claude Code transcripts (a third of them
followed by a correction like "no i meant"), rewrites each with `bin/sharpen` (Haiku), and has Sonnet judge
each pair. Prompts and results stay in `~/.local/var/sharpen-eval/`, never in git.
`SHARPEN_EVAL_SEED` picks the sample; tune on one seed, report on another.

Ship gate: intent kept ≥ 95%, unrequested additions + invented details ≤ 5%, clearer more often than worse.

## Results, 2026-12-20

| Version | Set | Intent kept | Added | Invented | Better / same / worse | Gate |
|---|---|---|---|---|---|---|
| Kiro rules as-is | tuning | 92% | 16% | 4% | 7 / 17 / 1 | fail |
| no "preserve behavior" line, content guard 85% | tuning | 92% | 0% | 0% | 7 / 17 / 1 | fail |
| + question rule, judge ignores correction, guard 90% | tuning | 100% | 0% | 0% | 5 / 13 / 0 | pass |
| same | **held-out** | 95% | 5% | 10% | 4 / 17 / 0 | **fail** |

Findings:
- Kiro's "Preserve existing behavior" line reads as an unrequested addition on almost every edit; removed.
- Long, many-part prompts are where the rewrite helps (numbered asks) and where it drifts (a dropped item,
  "bio" widened to "biotech"). The content-word guard discards rewrites that lose >10% of the draft's words.
- 0 of 10 corrections would have been prevented: the user's corrections add new facts ("it's 10 min not 15"),
  which no rewriter can supply. Not a gate criterion.
- Held-out still fails on invented detail, so sharpen is never applied silently: `/optimize` and the crew
  brief always show the rewrite and wait for approval.

## Round 2, long prompts only (40+ words), 2026-12-20

Sample now drops machine-written prompts (chat naming, branch names, test commands, automations), anything
pasted back from an assistant reply, and duplicates; the user's own hand-picked prompts are added from
`~/.local/var/sharpen-eval/extra.txt`. Run with `SHARPEN_EVAL_MIN_WORDS=40`.

| Version | Intent kept | Added | Invented | Better / same / worse | Discarded | Gate |
|---|---|---|---|---|---|---|
| round-1 rewriter | 88% | 6% | 0% | 8 / 6 / 2 | 4 | fail |
| + keep/delete rule, paste rule, 90% coverage | 100% | 0% | 0% | 8 / 3 / 0 | 9 of 20 | pass (too many discards) |
| + 80% coverage, path-regex fix | 95% | 0% | 0% | 14 / 8 / 0 | 3 | pass (one double negative flipped) |
| + meaning check: Haiku x1 + Sonnet x2, reason-first | **95%** | **0%** | **5%** | **15 / 5 / 0** | 4 | **pass** |

Meaning check, measured on the two known reversals: Sonnet catches the keep/delete swap 3/4 and the double
negative 0/4; Haiku the reverse (0/4, 4/4); both pass faithful rewrites 4/4. All three run in parallel and
any objection discards the rewrite. It adds 5-15 s, only on drafts with keep/delete/negation words.

Remaining risk: small interpretive additions ("idk" read as "I don't know which matters more"). That is
why every rewrite is still shown for approval.

Re-run after any change to `bin/sharpen`, on a fresh seed.
