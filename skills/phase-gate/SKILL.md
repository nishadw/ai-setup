---
name: phase-gate
description: Run a big job one phase at a time, stopping for the user's go-ahead after each phase. Use ONLY when the user opts in, for example "phase it", "phase gate this", "go phase by phase", or a yes to the offer of phasing. Never start it on your own; for a big job, offer it in one line instead.
---

# Phase gate

The user chose to run this job in phases. Each phase ends at a hard stop where they decide whether the next one starts.

## 1. Plan the phases, then stop

Write a numbered list of 2 to 6 phases. For each phase give:

- **Goal:** one sentence.
- **Done when:** a check that can be run or seen, for example "tests in tests/test_pool.py pass" or "the page renders the new tab".
- **Touches:** the files or systems it changes.

Put risky or irreversible work (migrations, pushes, deletes, anything that spends money or sends messages) in its own phase, so it gets its own go.

End with: "Say go to start phase 1, or change the plan." Then stop. Write no code before the go.

## 2. Run one phase

- Do only that phase's work. If you find something that belongs to a later phase, note it for the report instead of doing it.
- Finish with its "done when" check, and show the command and its output.
- Leave the tree working: tests pass, nothing half-edited.

## 3. Report, then stop

Report in this shape:

- **Phase N of M: <name>, done.**
- **Evidence:** the check's command and output.
- **Changed:** the files.
- **Found:** anything that changes the remaining plan. If it does, show the revised plan.
- **Next:** phase N+1 in one line. "Say go to continue."

Then stop and wait. Treat only a clear go ("go", "next", "continue", "yes") as approval. A question or a comment is not a go: answer it and wait again.

## Ending early

If the user says stop, or the plan no longer makes sense, end with a short summary of the finished phases and what is left, and leave the tree working.
