# Working agreement

## Align before building
- Start with `/grill-me` — or `/grill-with-docs` inside a repo — and reach
  agreement on the goal before writing code.

## Build in small verified steps
- Small, verified steps. Each one leaves the tree working.
- Use `/tdd` for features and for bugs: failing test first, then the fix.
- Before a big job (several files, several steps, or more than about an hour of
  work), offer in one line to run it phase by phase. Use the `phase-gate` skill
  only if he says go. Never phase-gate without that go.

## Prove it before saying done
- Run the tests and the type checks before claiming anything works.
- Show the evidence — the command and its output, not a summary of it.

## Repo instructions
- `AGENTS.md` is the source of truth in each repo. `CLAUDE.md` is a symlink
  to it. Edit `AGENTS.md`, never the symlink.

## Python
- Use the repo's own environment. Never the base interpreter.

## Git
- Never push to `main`, force-push, or delete a branch without asking. Exception: Dobby merges its own
  `dobby/*` PRs into ai-setup when its checks pass (standing instruction, 2026-12-03). Exception: the
  norman-fixer bot (`tools/desk-fix` in stock-forecasting) merges its own `norman-fix/*` PRs into
  stock-forecasting when CI passes and no file is in its protected list (standing instruction, 2026-12-09).

## Worktrees
- Orca owns every worktree. Never create one with `claude --worktree`,
  `git worktree add` or treehouse. firstmate runs on Orca's backend
  (`~/code/firstmate/config/backend` = `orca`), so its tasks get Orca worktrees too.

## Browsers
- Every automated browser runs headless; the user never wants to see automation windows or tabs.
  Playwright launches with `--headless` (set in `mcp/servers.toml`). Never set
  `CHROME_DEVTOOLS_AXI_HEADED=1` or `--headed`.
- Claude in Chrome drives his real, visible Chrome: use it only when he explicitly asks for it.
- A site that needs his login (Canvas, Miro, a brokerage) is a blocker to report, not a reason to
  open a visible window. Ask him how he wants to provide access.

## MCP servers
- Launch every server by absolute path, never `npx`. `npx -y` re-resolves the
  package on each launch and blows the connect timeout. That is what made FRED
  look broken for weeks. Never "simplify" a server back to `npx`.
- Node servers run as `/Users/nishad/.local/bin/node <abs entrypoint>`. That
  node links to `~/.local/node` (v22). Every node server depends on it, so
  never delete `~/.local/node`. Packages live in `~/.local/lib/node_modules`.
- Other launchers: `edgartools` on the framework Python 3.11, `arxiv` at
  `~/.local/bin/arxiv-mcp-server`, `norman` at `~/.local/bin/norman-mcp`.
- `~/code/ai-setup/mcp/servers.toml` is the one list of servers and where each
  loads. Change servers there and run `mcp-sync`, never `claude mcp add` by hand.
  Finance servers and the claude.ai connectors load only in the finance paths
  it names; coding repos stay lean. Claude Desktop has no local servers.
- Before calling a server broken, run `~/.local/bin/mcp-check`.
