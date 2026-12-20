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
- Held-out still fails on invented detail, so sharpen is never applied silently: `/sharpen` and the crew
  brief always show the rewrite and wait for approval.

Re-run after any change to `bin/sharpen`, on a fresh seed.
