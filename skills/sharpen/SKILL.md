---
name: sharpen
description: Rewrite a draft prompt so the agent receiving it gets the same ask stated plainly (typos fixed, shorthand expanded, multi-part asks numbered). Use when the user types /sharpen <draft>, or asks to sharpen, clean up or clarify a prompt or brief before it is sent. Also used by the crew skill before a firstmate run. Never applied silently.
---

# Sharpen

Run the rewriter, show the result, and use it only after the user approves.

1. `sharpen --json "<the draft, verbatim>"` (add `--context <file>` only if recent conversation is needed to resolve "it"/"that").
2. Show the user, briefly:
   - the rewrite, in a quote block,
   - `changed: false` means the draft was already clear or a guard discarded the rewrite (say which, from `reason`).
3. Ask one line: **send it / edit / keep mine**. Wait for the answer.
4. Use exactly the version the user chose. If invoked as `/sharpen <draft>`, then carry out that approved version as the task.

Never act on a rewrite the user has not approved: the measured failure mode is subtle drift in long prompts (a "maybe" dropped, "bio" widened to "biotech"), which only the user can catch.

Measured 2026-12-20 on 30 held-out real prompts: intent kept 95%, invented detail 10%, clearer 4/21 and never worse; the gains are on long multi-part asks. Details: `~/code/ai-setup/evals/sharpen/README.md`.
