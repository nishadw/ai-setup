# MCP servers

`servers.toml` is the one list: each server, how it launches, and where it loads.
`mcp-sync` makes Claude Code and Claude Desktop match it; `mcp-check` verifies they still do.

```sh
mcp-sync --dry-run          # preview
mcp-sync                    # apply (idempotent)
mcp-sync --capture-secrets  # copy current env values into ~/.config/ai-setup/mcp.env
mcp-check                   # verify
```

## Where things load (2026-11-30)

| Where | Servers | claude.ai connectors |
|---|---|---|
| Finance paths: `~`, stock-forecasting, the nightly Norman clone, portfolio-notifier, SecondBrain | fred, edgartools, openinsider, norman, obsidian-vault, plus the user-scope ones | on |
| Every other repo in `~/code` | playwright, arxiv, github, context7 | off (`disableClaudeAiConnectors` in `.claude/settings.local.json`, git-excluded) |
| Claude Desktop | none | its own account connectors |

Measured: a coding-repo session starts at 47.5k tokens instead of 75.4k.

## Rules

- Launch every server by absolute path, never `npx`: it re-resolves on each launch and times out.
- Node servers run on `~/.local/bin/node` (links to `~/.local/node`, v22).
- Secrets live only in `~/.config/ai-setup/mcp.env` (mode 600): `FRED_API_KEY`, `EDGAR_IDENTITY`, `STOCKS_PASSWORD`.
- A new repo under `~/code` gets connectors switched off the next time `mcp-sync` runs.
- Claude Desktop reads its config once, at launch: quit and reopen after a sync changes it.
