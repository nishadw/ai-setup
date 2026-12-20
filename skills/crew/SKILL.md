---
name: crew
description: Hand a multi-part or long-running software goal to firstmate, which runs a crew of parallel agents in Orca worktrees and reports back. Use when the user asks to run work in parallel, spin up agents or a crew, "have agents do X", work while they are away or AFK, fan a goal out across repos or tasks, or names firstmate. Not for a single small change you can do in this session.
---

# Crew (firstmate)

firstmate lives at `/Users/nishad/code/firstmate`. It only works as its own Claude Code session started inside that folder, where its `AGENTS.md` takes over. Never try to act as firstmate from this session. Start it, then step back.

It is configured with the Orca backend (`config/backend` = `orca`): Orca creates every crew worktree and terminal. Do not create worktrees yourself.

## Steps

1. Restate the goal in one or two sentences, naming the repos it touches (all live under `~/code`). If the goal is vague, ask one clarifying question first.
1b. Sharpen the brief: run `sharpen --json "<the user's goal, verbatim>"` and show the user the brief that firstmate will receive (the rewrite if `changed`, else their own words). Ask one line, **launch / edit**, and wait. A crew run is expensive, so firstmate never starts on an unapproved brief. Use the approved brief as the launch prompt below.
2. Check Orca is up: `orca status --json` must show `"reachable": true` and `"state": "ready"`. If not, run `orca open` and check again.
3. Launch firstmate with the goal as its first message:

   ```
   orca agent launch --agent claude --surface terminal --focus \
     --worktree path:/Users/nishad/code/firstmate \
     --prompt "<the approved brief>"
   ```

4. Tell the user, in one line, that firstmate is open in Orca's firstmate tab and that they talk to it there from now on. Stop. Do not keep working on the goal in this session.

## If the launch fails

- Run `cd /Users/nishad/code/firstmate && bash bin/fm-bootstrap.sh`. Silent output means firstmate is healthy; otherwise report its lines verbatim.
- Fallback for the user: `cd ~/code/firstmate && claude`, then paste the goal.
