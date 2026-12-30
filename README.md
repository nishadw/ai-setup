# ai-setup

My Mac's AI workspace in one repo: Claude Code, Orca, Ghostty, the shell, LazyVim, my own skills, and the rules
each Claude session follows.

The live files on my Mac are symlinks into this repo. I edit a file here and the running setup changes with it,
so the repo can't drift from the machine.

I built this for my own Mac. Read it for ideas and copy what helps; `install.sh` assumes my paths and tools.

## What it does

- **Keeps itself updated.** [Dobby](#dobby) applies safe updates each Sunday, verifies them, and opens a pull
  request. It upgrades Claude Code each evening.
- **Gives Claude standing rules.** [`claude/CLAUDE.md`](claude/CLAUDE.md) loads into each session: agree on the
  goal first, work in small verified steps, show the test output before saying "done".
- **Adds six skills.** They cover parallel agent crews, phased work, prompt cleanup and writing style. See
  [Skills](#skills).
- **Scopes MCP servers by folder.** Finance servers load only in finance repos. A coding session starts at
  47.5k tokens, down from 75.4k. See [`mcp/README.md`](mcp/README.md).
- **Rebuilds a Mac with one command.** See [New Mac](#new-mac).

## Skills

| Skill | Call it with | What it does |
|---|---|---|
| [`crew`](skills/crew/SKILL.md) | "run a crew on…" | Hands a large goal to [firstmate](https://github.com/kunchenguid/firstmate), which runs parallel agents in Orca worktrees |
| [`phase-gate`](skills/phase-gate/SKILL.md) | "phase it" | Runs a big job one phase at a time and waits for a go-ahead after each |
| [`optimize`](skills/optimize/SKILL.md) | `/optimize <draft>` | Rewrites a rough prompt into a clear one, then waits for approval. Code-side checks keep paths, numbers and quoted text word for word |
| [`dobby`](skills/dobby/SKILL.md) | "Dobby, …" | The update and repair routine described below |
| [`concise`](skills/concise/SKILL.md) | loads on its own | Reply style: answer first, short, plain |
| [`stop-slop`](skills/stop-slop) | "make this sound less like AI" | Strips AI writing patterns from prose meant for other people |

I measured `optimize` on my own past prompts before trusting it. The method and the numbers are in
[`evals/sharpen/README.md`](evals/sharpen/README.md).

## Layout

| Path | Lives at | What it is |
|---|---|---|
| `claude/CLAUDE.md` | `~/.claude/CLAUDE.md` | Rules for each Claude session |
| `skills/` | `~/.agents/skills/` | The six skills above |
| `bin/` | `~/.local/bin/` | `dobby`, `sharpen`, `mcp-sync`, `mcp-check`, `snapshot`, and a `claude` wrapper for scheduled jobs |
| `mcp/servers.toml` | read by `mcp-sync` | The one list of MCP servers and the folders each loads in |
| `home/zshrc` | `~/.zshrc` | Shell: PATH, starship, zoxide, fzf, eza, bat, suggestions, highlighting |
| `ghostty/config.ghostty` | Ghostty's config | SF Mono 11, Dracula, Liquid Glass |
| `starship/`, `bat/`, `nvim/` | `~/.config/` | Prompt, `cat`, and LazyVim with claudecode.nvim |
| `launchd/` | `~/Library/LaunchAgents/` | The daily 18:00 job |
| `Brewfile`, `claude/settings.json`, `claude/plugins.txt`, `mcp/*.template.json` | snapshots | Copies of files that apps rewrite. `bin/snapshot` refreshes them with secrets blanked |
| `docs/playbook.html` | open it in a browser | My day-to-day guide: which tool to pick and how to use each |

## Dobby

Dobby is a zsh script, [`bin/dobby`](bin/dobby), plus a skill that tells Claude how to use it.

**Weekly.** On Sundays at 10:00 an Orca automation runs `dobby gather`. If nothing needs doing, it stops there.
Otherwise Claude follows [`skills/dobby/SKILL.md`](skills/dobby/SKILL.md): it applies the safe updates, runs
`dobby verify`, and opens a pull request on `dobby/<date>`. It lists risky updates (major versions, Orca,
toolchains) and leaves them for me.

**Daily.** At 18:00 launchd runs `dobby daily`. It upgrades Claude Code if a newer release exists and checks the
setup's health. A healthy run stays silent. A failed check sends a notification and starts a Dobby fix run in Orca.

```sh
dobby check                # health only
dobby update               # update everything now
dobby rollback nvim        # or: firstmate. Homebrew updates have no rollback
```

The weekly automation was created with:

```sh
orca automations create --name dobby --provider claude --repo path:~/code/ai-setup \
  --trigger weekly --day 0 --time 10:00 \
  --precheck "~/.local/bin/dobby gather" --precheck-timeout 600 --prompt "Dobby, weekly"
```

## New Mac

```sh
git clone git@github.com:nishadw/ai-setup.git ~/code/ai-setup && ~/code/ai-setup/install.sh
```

`install.sh` is safe to re-run. It moves any file it would replace to `<name>.pre-ai-setup` first. It ends by
listing the steps that stay manual: sign-ins, secrets, and app settings.

## Secrets

No secret lives in this repo. A pre-commit hook scans each commit for leaks.

- API keys and tokens stay in `~/.zprofile`, `~/.zshrc.local`, `~/.config/ai-setup/mcp.env` and the macOS Keychain.
- `~/.claude.json` and the settings files of Orca and Claude Desktop stay out.
- `bin/snapshot` blanks each MCP `env` value before it copies a config in.

## License

MIT, see [`LICENSE`](LICENSE). `skills/stop-slop` and `nvim` (the LazyVim starter) keep their own licenses.
