# dotfiles

Personal macOS development environment configuration.

This repository contains my dotfiles used to configure my terminal, editor, and
system environment. The goal is to make it easy to reproduce my setup on a new
machine.

Dotfiles are managed using **GNU Stow**, which creates symlinks from this
repository into the appropriate locations in `$HOME`.

---

## Tools & Applications

Main tools configured in this repository:

- **Window Manager:** Aerospace + JankyBorders (tiling WM & rounded gradient
  borders)
- **Status Bar:** SketchyBar (SbarLua vertical left floating pills on landscape
  displays + `sketchybar_top` horizontal top bar on portrait displays, Sora /
  Catppuccin Mocha)
- **Terminal:** Ghostty (Sora / Catppuccin Mocha live toggle)
- **Shell:** Zsh + Oh My Zsh
- **Prompt:** Starship (Sora / Catppuccin Mocha palettes)
- **Editor:** Neovim (lazy.nvim, blink.cmp, conform.nvim, Sora / Mocha + dynamic
  D2 diagrams)
- **Multiplexer:** tmux (TPM + Sora / Catppuccin Mocha)
- **System Monitors:** btop / htop
- **CLI Tools:** fzf, bat, eza, lazygit, yazi, typy, git, ripgrep, etc.
- **Languages & SDKs:** Flutter/Dart, Rust, Swift, Python, Java

---

## Repository Structure

Each folder represents a package managed by **GNU Stow**:

```
dotfiles
├── aerospace/      # Aerospace source config template (synced to ~/.config/aerospace/aerospace.toml)
├── config/         # XDG ~/.config directory
│   ├── bat/        # bat syntax themes (Sora .tmTheme)
│   ├── borders/    # JankyBorders gradient config (bordersrc)
│   ├── btop/       # btop system monitor & themes
│   ├── ghostty/    # Ghostty terminal config & Sora theme
│   ├── lazygit/    # lazygit Sora / Mocha themes
│   ├── nvim/       # Neovim configuration & D2 diagram theming
│   ├── sketchybar/ # SketchyBar left bar (landscape) & shared helpers/themes
│   ├── sketchybar_top/ # SketchyBar top bar (portrait external displays)
│   ├── starship.toml # Starship base prompt configuration
│   ├── theme/      # Shared shell theme snippets (fzf, eza, zsh)
│   ├── tmux/       # Sora tmux theme config
│   ├── typy/       # typy typing test config & Sora / Mocha themes
│   ├── yazi/       # yazi Sora / Mocha themes
│   └── ...
├── fzf/            # fzf shell integration (~/.fzf.zsh)
├── git/            # Git configuration (~/.gitconfig)
├── script/         # Custom helper scripts (set-theme, toggle-theme, rotate-display, sync-bars, update_ios_simulators.sh)
├── tmux/           # tmux configuration (~/.tmux.conf)
├── zsh/            # Zsh configuration (~/.zshrc)
└── Brewfile        # Homebrew bundle snapshot (packages, casks, fonts)
```

Inside each directory the structure mirrors `$HOME`.

Example:

```
config/.config/nvim  -->  ~/.config/nvim
zsh/.zshrc          -->  ~/.zshrc
```

---

## Requirements

Before installing on a fresh macOS machine:

- macOS
- Command Line Tools: `xcode-select --install`
- Homebrew:
  `/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"`
- GNU Stow: `brew install stow`

---

## Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/AritraSanyal/dotfiles.git ~/dotfiles
   cd ~/dotfiles
   ```

2. Restore all Homebrew packages and applications:

   ```bash
   brew bundle --file=~/dotfiles/Brewfile
   ```

3. Create symlinks with **stow**:

   ```bash
   stow config fzf git tmux zsh
   ```

   > **Note:** Do not stow `aerospace` into `~/.aerospace.toml`;
   > `script/sync-bars` generates `~/.config/aerospace/aerospace.toml` from
   > `aerospace/.aerospace.toml` so outer gaps adapt automatically to
   > portrait/landscape orientation.

4. Run the one-time theme setup:

   ```bash
   # Build bat theme cache so the custom Sora theme is recognized
   bat cache --build

   # Point macOS lazygit's default config path to ~/.config/lazygit/config.yml
   mkdir -p "$HOME/Library/Application Support/lazygit"
   ln -sfn "$HOME/.config/lazygit/config.yml" "$HOME/Library/Application Support/lazygit/config.yml"

   # SketchyBar SbarLua module & fonts
   brew install --cask font-sf-pro sf-symbols
   curl -fsSL https://github.com/kvndrsslr/sketchybar-app-font/releases/download/v2.0.30/sketchybar-app-font.ttf \
     -o "$HOME/Library/Fonts/sketchybar-app-font.ttf"
   git clone --depth=1 https://github.com/FelixKratz/SbarLua.git /tmp/SbarLua
   (cd /tmp/SbarLua && make install) && rm -rf /tmp/SbarLua

   # Second SketchyBar binary alias for portrait top bar
   mkdir -p "$HOME/.local/bin"
   ln -sfn /opt/homebrew/bin/sketchybar "$HOME/.local/bin/sketchybar_top"

   # Generate initial runtime theme files, symlinks, and display/bar state
   ~/dotfiles/script/set-theme sora
   ~/dotfiles/script/sync-bars
   ```

   > **Note:** On the first run of `set-theme` while Ghostty is open, macOS may
   > ask for Automation permission so `osascript` can invoke Ghostty's native
   > `reload_config` action. No System Events / Accessibility access is
   > required. If permission is denied, press `Cmd+Shift+,` in Ghostty.

---

## Theme Switching (Sora / Catppuccin Mocha)

A single command toggles the entire environment between **Sora** and
**Catppuccin Mocha** (`mocha`):

```bash
theme-toggle   # flip between sora and mocha
theme-sora     # switch to Sora
theme-mocha    # switch to Catppuccin Mocha
```

Direct script paths (if aliases aren't loaded yet):

```bash
~/dotfiles/script/toggle-theme
~/dotfiles/script/set-theme sora
~/dotfiles/script/set-theme mocha
```

### What Switches

![theme-flow](./diagrams/README-theme-flow.svg)

<details>
<summary>D2 source</summary>

```d2 name=theme-flow
direction: right

trigger: "theme-toggle\n(set-theme sora|mocha)"

state: "Generated Files" {
  current: "~/.config/theme/current"
  env: "env.zsh\n(bat, fzf, eza, zsh)"
  ghostty: "ghostty.conf"
  starship: "starship.toml"
}

links: "Symlink Swaps" {
  btop: "btop/themes/active.theme"
  typy: "typy/theme.toml"
  yazi: "yazi/theme.toml"
  lazygit: "lazygit/config.yml"
}

reload: "Live Reloads" {
  g: "Ghostty (osascript)"
  n: "Neovim (server sockets)"
  t: "tmux (source-file)"
  b: "JankyBorders (bordersrc)"
  s: "SketchyBar + sketchybar_top"
}

trigger -> state
trigger -> links
trigger -> reload
```

</details>

| Tool                | Mechanism                               | Notes                                                                                                                                                                                             |
| :------------------ | :-------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Ghostty**         | `~/.config/theme/ghostty.conf`          | Optional `config-file` include; live-reloaded via Ghostty's native AppleScript `reload_config`.                                                                                                   |
| **Neovim**          | Reads `~/.config/theme/current`         | Live-updates open instances via server sockets; syncs `NotifyBackground` and re-renders active D2 diagrams (`diagram.nvim`).                                                                      |
| **D2 diagrams**     | `code_to_diagram.lua` wrapper           | Prepends Sora `theme-overrides` under Sora (native theme `200` Dark Mauve = Mocha) with separate per-theme PNG caches.                                                                            |
| **Starship**        | `~/.config/theme/starship.toml`         | Generated from `config/.config/starship.toml`; exported as `STARSHIP_CONFIG`.                                                                                                                     |
| **btop**            | `btop/themes/active.theme` symlink      | `btop.conf` stays `color_theme = "active"` with `save_config_on_exit = false`.                                                                                                                    |
| **typy**            | `typy/theme.toml` symlink               | `config.toml` stays `theme = "Active"`; both theme files define `[active]`.                                                                                                                       |
| **SketchyBar**      | `colors.lua` reads `current`            | SbarLua floating double-bordered pills (`sketchybar` left bar on landscape, `sketchybar_top` top bar on portrait; Apple, AeroSpace app-icon workspaces, front app, Battery, Volume, Date, Clock). |
| **JankyBorders**    | `bordersrc` + live CLI update           | Rounded `4.0` gradient border (`#80c8e0 → #5ca8c8` for Sora, `#cba6f7 → #89b4fa` for Mocha). Alternates are commented in `bordersrc`.                                                             |
| **bat**             | `BAT_THEME` in `env.zsh`                | Uses `sora` (lowercase) or built-in `Catppuccin Mocha`.                                                                                                                                           |
| **fzf / eza / zsh** | Sourced from `env.zsh`                  | `precmd` hook auto-refreshes open shells on the next prompt when `current` changes.                                                                                                               |
| **lazygit**         | `config.yml` symlink + `LG_CONFIG_FILE` | Borders/selection come from `gui.theme`; background & diff ANSI colors follow Ghostty.                                                                                                            |
| **yazi**            | `yazi/theme.toml` symlink               | Swaps between `themes/sora.toml` and `themes/mocha.toml`.                                                                                                                                         |
| **tmux**            | `tmux/.tmux.conf` conditional           | Applied after `tpm` so Sora overrides `catppuccin/tmux`; reloaded if a tmux server is running.                                                                                                    |

### Keeping `git status` Clean

Real config files stay tracked in git and are **never modified** when toggling.
Only generated runtime files and active symlinks are ignored in `.gitignore`:

- `config/.config/theme/current`
- `config/.config/theme/env.zsh`
- `config/.config/theme/ghostty.conf`
- `config/.config/theme/starship.toml`
- `config/.config/aerospace/aerospace.toml`
- `config/.config/btop/themes/active.theme`
- `config/.config/typy/theme.toml`
- `config/.config/yazi/theme.toml`
- `config/.config/lazygit/config.yml`

### Tips & Gotchas

- **After editing `config/.config/starship.toml`:** re-run `theme-sora` or
  `theme-mocha` so `~/.config/theme/starship.toml` is regenerated.
- **In already-open shells:** run `src` after pulling new aliases/hooks; once
  loaded, theme env vars (`fzf`, `eza`, `bat`, `STARSHIP_CONFIG`, zsh
  highlighting) refresh automatically on the next prompt.
- **btop custom edits:** `save_config_on_exit = false` prevents btop from
  overwriting `color_theme = "active"` on exit.
- **D2 cache reset:** use the `rmd` alias (`~/.cache/nvim/diagram-cache/d2/*`)
  if you ever want to clear cached diagram PNGs.
- **Reloading SketchyBar / AeroSpace:** `skre` and `aerore`.
- **After editing `aerospace/.aerospace.toml`:** run
  `~/dotfiles/script/sync-bars` to regenerate
  `~/.config/aerospace/aerospace.toml` and reload AeroSpace.

---

## Display Orientation (Landscape / Portrait)

When using an external display that switches between landscape and portrait:

```bash
m0     # Rotate external display to 0° (landscape) and use left bar on all displays
m90    # Rotate external display to 90° (portrait) and switch external display to sketchybar_top
m270   # Rotate external display to 270° (portrait) and switch external display to sketchybar_top
```

- **`script/rotate-display`**: Reads the current mode from `displayplacer list`,
  swaps resolution dimensions when crossing orientation boundaries, waits for
  macOS to report the updated frame, and invokes `script/sync-bars`.
- **`script/sync-bars`**:
  - Queries `sketchybar --query displays` for portrait (`h > w`) vs landscape
    (`w >= h`) arrangement IDs.
  - Writes `~/.cache/sketchybar/displays` so both bars boot straight onto their
    assigned display(s) without flashing.
  - Keeps main `sketchybar` (left) on landscape displays and starts/stops
    `sketchybar_top` (horizontal top) on portrait displays.
  - Generates `~/.config/aerospace/aerospace.toml` from
    `aerospace/.aerospace.toml` with portrait-aware gaps
    (`outer.left = [{ monitor.'Built-in' = 56 }, 7]`,
    `outer.top = [{ monitor.'Built-in' = 7 }, 50]`).

![display-sync](./diagrams/README-display-sync.svg)

<details>
<summary>D2 source</summary>

```d2 name=display-sync
direction: right

cmd: "m0 / m90 / m270"
rot: "script/rotate-display\n(displayplacer list + swap WxH)"
disp: "displayplacer"
sync: "script/sync-bars\n(lock + portrait check)"

outputs: "Synced Targets" {
  cache: "~/.cache/sketchybar/displays"
  left_bar: "sketchybar (left)\nlandscape displays"
  top_bar: "sketchybar_top (top)\nportrait displays"
  aero: "~/.config/aerospace/aerospace.toml\n-> aerospace reload-config"
}

cmd -> rot -> disp -> sync
sync -> outputs.cache
sync -> outputs.left_bar
sync -> outputs.top_bar
sync -> outputs.aero
```

</details>

---

## Homebrew Packages (`Brewfile`)

This repository includes a `Brewfile` capturing all installed command-line
formulae, GUI casks, taps, and fonts.

### Install / Restore:

```bash
brew bundle --file=~/dotfiles/Brewfile
```

### Update `Brewfile`:

Whenever you install new tools or casks and want to update the snapshot:

```bash
brew bundle dump --force --describe --file=~/dotfiles/Brewfile
```

---

## Neovim Setup

![terminal-stack](./diagrams/README-terminal-stack.svg)

<details>
<summary>D2 source</summary>

```d2 name=terminal-stack
direction: down

ghostty: "Ghostty\n(font, opacity, ghostty.conf)" {
  tmux: "tmux + TPM\n(Sora override after catppuccin/tmux)" {
    nvim: "Neovim + lazy.nvim\n(LSP, blink.cmp, conform.nvim, diagram.nvim)"
  }
}

reloader: "set-theme"
reloader -> ghostty: "osascript reload_config"
reloader -> ghostty.tmux: "tmux source-file"
reloader -> ghostty.tmux.nvim: "--remote-send colorscheme"
```

</details>

Plugins and tools are managed automatically:

- **Plugin Manager:** [lazy.nvim](https://github.com/folke/lazy.nvim)
- **Completion:** [blink.cmp](https://github.com/Saghen/blink.cmp) (Rust-powered
  fuzzy autocompletion)
- **Formatting:** [conform.nvim](https://github.com/stevearc/conform.nvim)
  (unified formatting on save for Lua, Dart, Rust, Swift)
- **LSP & Tools:** [mason.nvim](https://github.com/williamboman/mason.nvim)

On first launch, plugins will install automatically. To sync plugins manually:

```vim
:Lazy sync
```

To check active formatters on any file:

```vim
:ConformInfo
```

---

## Helper Scripts

Custom helper scripts live in [`script/`](script/):

- **`script/render-d2-md`**: Extracts inline ` ```d2 ` blocks from Markdown,
  compiles them to dark-themed SVGs in `diagrams/`, and folds the D2 source
  under `<details>` for GitHub.

![d2-pipeline](./diagrams/README-d2-pipeline.svg)

<details>
<summary>D2 source</summary>

```d2 name=d2-pipeline
direction: right

edit: "Write fenced d2 block\n(diagram.nvim preview)"
commit: "git commit"
hook: ".git/hooks/pre-commit"
py: "script/render-d2-md\n(d2 --sketch --theme 200)"
out: "diagrams/<md>-<name|hash>.svg\n+ <details> wrapper"
gh: "GitHub renders SVG"

edit -> commit -> hook -> py -> out -> gh
```

</details>

- **`script/set-theme` / `script/toggle-theme`**: Switch all configured apps
  between `sora` and `mocha`. See
  [Theme Switching](#theme-switching-sora--catppuccin-mocha) above.
- **`script/rotate-display` / `script/sync-bars`**: Rotate the external display
  via `displayplacer`, sync `sketchybar` / `sketchybar_top` per orientation, and
  regenerate `~/.config/aerospace/aerospace.toml`. See
  [Display Orientation](#display-orientation-landscape--portrait) above.
- **`script/update_ios_simulators.sh`**: Interactive CLI tool to clean up old
  runtime caches, remove unavailable virtual devices, and download the latest
  iOS platforms. Run via alias:
  ```bash
  sims
  ```

---

## Updating Dotfiles

To pull updates, restow, and refresh generated theme files:

```bash
cd ~/dotfiles
git pull
stow config fzf git tmux zsh
~/dotfiles/script/set-theme "$(cat ~/.config/theme/current 2>/dev/null || echo sora)"
~/dotfiles/script/sync-bars
```

---

## Notes

- Sensitive files such as SSH keys and `.env` credentials are **never tracked**.
- Caches and local runtime states are ignored via `.gitignore`.

---

## [License](./LICENSE)

Licensed under the [WTFPL](LICENSE):
