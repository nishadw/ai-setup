#!/bin/zsh
# install.sh: set this AI workspace up on a Mac. Safe to re-run.
# Anything already in a target spot is moved aside to <name>.pre-ai-setup first.
set -eu
REPO="${0:A:h}"
say() { printf '\n\033[1;35m== %s\033[0m\n' "$1"; }

link() {  # link <repo path> <live path>
  local src="$REPO/$1" dst="$2"
  mkdir -p "${dst:h}"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then echo "ok      $dst"; return; fi
  [[ -e "$dst" || -L "$dst" ]] && mv "$dst" "$dst.pre-ai-setup" && echo "backup  $dst.pre-ai-setup"
  ln -s "$src" "$dst" && echo "linked  $dst"
}

say "Homebrew packages (Brewfile)"
command -v brew >/dev/null || { echo "Install Homebrew first: https://brew.sh"; exit 1; }
brew bundle --file="$REPO/Brewfile"

say "Config links"
link home/zshrc                 "$HOME/.zshrc"
link ghostty/config.ghostty     "$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty"
link starship/starship.toml     "$HOME/.config/starship.toml"
link bat/config                 "$HOME/.config/bat/config"
link nvim                       "$HOME/.config/nvim"
link claude/CLAUDE.md           "$HOME/.claude/CLAUDE.md"
link skills/crew                "$HOME/.agents/skills/crew"
link skills/phase-gate          "$HOME/.agents/skills/phase-gate"
link skills/concise             "$HOME/.agents/skills/concise"
link skills/stop-slop           "$HOME/.agents/skills/stop-slop"
link skills/dobby               "$HOME/.agents/skills/dobby"
link skills/optimize            "$HOME/.agents/skills/optimize"
link bin/sharpen                "$HOME/.local/bin/sharpen"
link bin/dobby                  "$HOME/.local/bin/dobby"
link bin/upkeep                 "$HOME/.local/bin/upkeep"
link bin/mcp-check              "$HOME/.local/bin/mcp-check"
link bin/mcp-sync               "$HOME/.local/bin/mcp-sync"
[[ -e "$HOME/.claude/skills" ]] || { ln -s "$HOME/.agents/skills" "$HOME/.claude/skills"; echo "linked  ~/.claude/skills"; }
# Norman's nightly run and atlas-run call Claude at this fixed path; the wrapper adds the Keychain token headless.
link bin/claude-wrapper         "$HOME/.local/bin/claude"

say "Fonts: SF Mono (from Terminal.app) and the Nerd Font symbols"
mkdir -p "$HOME/Library/Fonts"
cp -n /System/Applications/Utilities/Terminal.app/Contents/Resources/Fonts/SF-Mono-*.otf "$HOME/Library/Fonts/" 2>/dev/null || true
swift "$REPO/scripts/register-fonts.swift" 2>/dev/null | tail -1

say "This repo: secret scan before every commit, daily health check"
git -C "$REPO" config core.hooksPath .githooks
cp "$REPO/launchd/page.nishad.upkeep-check.plist" "$HOME/Library/LaunchAgents/"
launchctl bootstrap "gui/$(id -u)" "$HOME/Library/LaunchAgents/page.nishad.upkeep-check.plist" 2>/dev/null || true

say "Git: delta for diffs, clearer conflicts"
git config --global core.pager delta
git config --global interactive.diffFilter "delta --color-only"
git config --global delta.navigate true
git config --global delta.side-by-side true
git config --global delta.line-numbers true
git config --global delta.syntax-theme "Catppuccin Mocha"
git config --global merge.conflictStyle zdiff3

say "Claude Code settings and plugins"
[[ -e "$HOME/.claude/settings.json" ]] || { cp "$REPO/claude/settings.json" "$HOME/.claude/settings.json"; echo "copied  ~/.claude/settings.json"; }
claude plugin marketplace add anthropics/claude-plugins-official 2>/dev/null || true
while read -r p; do [[ -n "$p" ]] && env -u ANTHROPIC_API_KEY claude plugin install "$p" 2>/dev/null | tail -1; done < "$REPO/claude/plugins.txt"

say "firstmate (on Orca's backend) and its tools"
[[ -d "$HOME/code/firstmate" ]] || git clone -q https://github.com/kunchenguid/firstmate "$HOME/code/firstmate"
mkdir -p "$HOME/code/firstmate/config" && printf 'orca\n' > "$HOME/code/firstmate/config/backend"
npm install -g --prefix "$HOME/.local" gh-axi chrome-devtools-axi tasks-axi quota-axi lavish-axi >/dev/null
for t in gh-axi chrome-devtools-axi lavish-axi; do "$t" setup hooks >/dev/null || true; done
command -v treehouse   >/dev/null || echo "TODO: install treehouse  (curl -fsSL https://kunchenguid.github.io/treehouse/install.sh, read it, then run it)"
command -v no-mistakes >/dev/null || echo "TODO: install no-mistakes (curl -fsSL https://raw.githubusercontent.com/kunchenguid/no-mistakes/main/docs/install.sh, read it, then run it)"

say "Left for you (secrets and app settings never live in this repo)"
cat <<'EOF'
  1. claude            sign in with the Max account, then:  claude auth status  -> "claude.ai"
                       for scheduled jobs:  claude setup-token, then
                       security add-generic-password -U -a "$USER" -s claude-code-oauth-token -w
  2. ~/.zprofile       PATH lines + ANTHROPIC_API_KEY (for Norman's judge only)
  3. ~/.zshrc.local    SEC_USER_AGENT and NORMAN_EMAIL
  4. MCP servers       put FRED_API_KEY, EDGAR_IDENTITY, STOCKS_PASSWORD in ~/.config/ai-setup/mcp.env, then: mcp-sync
  5. Orca              Settings > Appearance: Orca dark theme, terminal theme Dracula, font SF Mono 11
  6. Restart Ghostty, Orca and every Claude session.  Then run:  dobby check
  7. Weekly Dobby: see README (orca automations create ... --name dobby)
EOF
