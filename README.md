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
| `ghostty/config.ghostty` | Ghostty's config | SF Mono 11, Dracula, Liquid Glass |
| `starship/`, `bat/`, `nvim/` | `~/.config/` | Prompt, `cat`, LazyVim with claudecode.nvim |
| `bin/dobby`, `skills/dobby` | `~/.local/bin/dobby` | Dobby: weekly Orca automation that applies safe updates, verifies, and opens a PR; daily 18:00 health check |
| `Brewfile`, `claude/settings.json`, `claude/plugins.txt`, `mcp/*.template.json` | (snapshots) | Copies of files apps rewrite; refreshed by `upkeep` |
| `mcp/README.md` | | The data servers and how each launches |

## Dobby

Sundays at 10:00 the Orca automation **dobby** runs `dobby gather` as its precheck (skips when there is nothing
to do), then Claude follows `skills/dobby/SKILL.md`: apply safe updates, `dobby verify`, and open a PR on
`dobby/<date>`. You review and merge. Risky updates (major versions, Orca, toolchains) are listed, never applied.
Daily at 18:00, launchd runs `dobby daily`: silent when healthy, else a notification and a Dobby fix run in Orca.

```sh
dobby check            # health only          (old: upkeep --check)
dobby update           # update everything now (old: upkeep)
orca automations run --id <dobby id>   # run the weekly Dobby now
```

Created with:
`orca automations create --name dobby --provider claude --repo path:~/code/ai-setup --trigger weekly --day 0 --time 10:00 --precheck "~/.local/bin/dobby gather" --precheck-timeout 600 --prompt "Dobby, weekly"`

## New Mac

```sh
git clone git@github.com:nishadw/ai-setup.git ~/code/ai-setup && ~/code/ai-setup/install.sh
```

It finishes by listing what stays manual: sign-ins, secrets in `~/.zprofile` and `~/.zshrc.local`, and app settings.

## Never in this repo

API keys, `~/.zprofile`, `~/.zshrc.local` (name and email for SEC and Norman), `~/.claude.json`, and Orca's or
Claude Desktop's own settings. The snapshot blanks every MCP `env` value.

## License

MIT, see `LICENSE`. `skills/stop-slop` and `nvim` (LazyVim starter) keep their own licenses.
