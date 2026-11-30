# ai-setup

The user's Mac AI workspace. Most files here are LIVE: `~/.zshrc`, `~/.claude/CLAUDE.md`, the Ghostty, starship,
bat and nvim configs, and `~/.agents/skills/{crew,phase-gate}` are symlinks into this repo. An edit here changes the
running setup immediately.

## Rules

- Never commit a secret or personal detail: API keys, tokens, emails, `~/.zprofile`, `~/.zshrc.local`,
  `~/.claude.json`. Personal shell lines go in `~/.zshrc.local`, which `home/zshrc` sources.
- `Brewfile`, `claude/settings.json`, `claude/plugins.txt` and `mcp/claude_desktop_config.template.json` are
  snapshots of files apps rewrite. Regenerate them with `bin/snapshot`; don't hand-edit them.
- After editing `home/zshrc`, check a fresh shell starts clean: `zsh -lic exit`.
- After editing `ghostty/config.ghostty`: `/Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config`.
- Scripts are zsh. Check syntax with `zsh -n <file>` before committing.
- `install.sh` must stay safe to re-run: it backs up anything it would replace.
- Commit and push only when the user asks.
