# MCP servers

Every server launches by absolute path, never `npx` (it re-resolves on each launch and times out).
Node servers run on `~/.local/bin/node` (links to `~/.local/node`, v22). Keys live only on the machine.

| Server | Launch | Needs |
|---|---|---|
| fred | `~/.local/bin/node ~/.local/lib/node_modules/fred-mcp-server/build/index.js` | `FRED_API_KEY` |
| openinsider | `~/.local/bin/node ~/.local/lib/node_modules/openinsider-mcp/dist/index.js` | |
| playwright | `~/.local/bin/node ~/.local/lib/node_modules/@playwright/mcp/cli.js` | |
| obsidian-vault | `~/.local/bin/node ~/.local/lib/node_modules/@modelcontextprotocol/server-filesystem/dist/index.js ~/SecondBrain` | |
| edgartools | `/Library/Frameworks/Python.framework/Versions/3.11/bin/python3 -m edgar.ai` | `EDGAR_IDENTITY` (name and email) |
| arxiv | `~/.local/bin/arxiv-mcp-server` (a `uv tool`) | |
| norman | `~/.local/bin/norman-mcp` (from the stock-forecasting repo) | `ANTHROPIC_API_KEY` for the judge |
| github | `https://api.githubcopilot.com/mcp/` (HTTP) | GitHub sign-in |

The claude.ai connectors (SnapTrade, FMP, Twelve Data, Alpha Vantage, Firecrawl, Gmail, Google Drive/Docs/Slides,
Claude Docs, Posthog, Miro) come from the Claude account and need no local setup. Context7 comes from its plugin.

## Two configs, kept in step

- Claude Code: `~/.claude.json` (user scope). Add with `claude mcp add -s user <name> -- <launch command>`.
- Claude Desktop: `~/Library/Application Support/Claude/claude_desktop_config.json`.
  `claude_desktop_config.template.json` here is that file with every value under `env` blanked.
  Desktop reads it once, at launch: quit and reopen after editing.

Check both with `~/.local/bin/mcp-check` before calling anything broken.
