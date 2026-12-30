---
name: optimize
description: Rewrite a draft prompt so the agent receiving it gets the same ask stated plainly (typos fixed, shorthand expanded, multi-part asks numbered). Use when the user types /optimize <draft>, or asks to optimize, sharpen, clean up or clarify a prompt or brief before it is sent. Also used by the crew skill before a firstmate run. Never applied silently.
---

# Optimize

Run the rewriter, show the result, and use it only after the user approves.

1. `sharpen --json "<the draft, verbatim>"` (add `--context <file>` only if recent conversation is needed to resolve "it"/"that").
2. Show the user, briefly:
   - the rewrite, in a quote block,
   - `changed: false` with no `candidate` means the draft was already clear: say so and show the draft.
   - `changed: false` with a `candidate` means a guard flagged the rewrite. Still show the `candidate` in a
     quote block, with the `reason` as a one-line warning above it. The user always gets a rewrite to judge;
     never answer that there is nothing to approve.
3. Ask one line: **send it / edit / keep mine**. Wait for the answer.
4. Use exactly the version the user chose. If invoked as `/optimize <draft>`, then carry out that approved version as the task.

Never act on a rewrite the user has not approved: the measured failure mode is subtle drift in long prompts (a "maybe" dropped, "bio" widened to "biotech"), which only the user can catch.

Measured 2026-12-20 on 30 held-out real prompts: intent kept 95%, invented detail 10%, clearer 4/21 and never worse; the gains are on long multi-part asks. Details: `~/code/ai-setup/evals/sharpen/README.md`.
