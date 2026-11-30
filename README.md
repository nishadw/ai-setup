# ai-setup

My Mac's AI workspace as one repo: Claude Code, Orca, Ghostty, the shell, LazyVim, my skills and the rules every
Claude session follows. The live files are symlinks into this repo, so editing them edits the repo.

How to use it day to day: [docs/playbook.html](docs/playbook.html).

## What's here

| Path | Lives at | What |
|---|---|---|
| `claude/CLAUDE.md` | `~/.claude/CLAUDE.md` | Rules for every Claude session |
| `skills/crew`, `skills/phase-gate` | `~/.agents/skills/` | My own skills: start firstmate; work in approved phases |
| `home/zshrc` | `~/.zshrc` | Shell: PATH, starship, zoxide, fzf, eza, bat, suggestions, highlighting |
| `ghostty/config.ghostty` | Ghostty's config | SF Mono 11, Catppuccin Mocha, Liquid Glass |
| `starship/`, `bat/`, `nvim/` | `~/.config/` | Prompt, `cat`, LazyVim with claudecode.nvim |
| `bin/upkeep` | `~/.local/bin/upkeep` | Weekly: update everything, check health, refresh snapshots |
| `Brewfile`, `claude/settings.json`, `claude/plugins.txt`, `mcp/*.template.json` | (snapshots) | Copies of files apps rewrite; refreshed by `upkeep` |
| `mcp/README.md` | | The data servers and how each launches |

## Weekly

```sh
upkeep           # update Homebrew, plugins, LazyVim, no-mistakes, firstmate; check health; refresh snapshots
upkeep --check   # health only
cd ~/code/ai-setup && git add -A && git commit -m "snapshot" && git push
```

## New Mac

```sh
git clone git@github.com:nishadw/ai-setup.git ~/code/ai-setup && ~/code/ai-setup/install.sh
```

It finishes by listing what stays manual: sign-ins, secrets in `~/.zprofile` and `~/.zshrc.local`, and app settings.

## Never in this repo

API keys, `~/.zprofile`, `~/.zshrc.local` (name and email for SEC and Norman), `~/.claude.json`, and Orca's or
Claude Desktop's own settings. The snapshot blanks every MCP `env` value.
