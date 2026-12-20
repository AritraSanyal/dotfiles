#!/usr/bin/env bash

export PLUGIN_DIR="$HOME/.config/sketchybar/plugins"

# Theme persistence file (shared with script/set-theme)
THEME_FILE="$HOME/.config/theme/current"

# Default theme if none exists
if [[ -f "$THEME_FILE" ]]; then
  export OX_THEME="$(tr -d '[:space:]' < "$THEME_FILE")"
else
  export OX_THEME="sora"
fi

# -----------------------------
# Sora theme
# -----------------------------
export OX_BG_SORA="0xff0e1018"
export OX_FG_SORA="0xffc8d0e0"
export OX_DIM_SORA="0xff586478"
export OX_MG_SORA="0xff80c8e0"
export OX_ORG_SORA="0xffb0a0d8"
export OX_BORDER_SORA="0xff364050"

# -----------------------------
# Catppuccin Mocha theme
# -----------------------------
export OX_BG_MOCHA="0xff1e1e2e"
export OX_FG_MOCHA="0xffcdd6f4"
export OX_DIM_MOCHA="0xff7f849c"
export OX_MG_MOCHA="0xffcba6f7"
export OX_ORG_MOCHA="0xff74c7ec"
export OX_BORDER_MOCHA="0xff45475a"

# -----------------------------
# Apply selected theme
# -----------------------------
if [[ "$OX_THEME" == "mocha" ]]; then
  export OX_BG="$OX_BG_MOCHA"
  export OX_FG="$OX_FG_MOCHA"
  export OX_DIM="$OX_DIM_MOCHA"
  export OX_MG="$OX_MG_MOCHA"
  export OX_ORG="$OX_ORG_MOCHA"
  export OX_BORDER="$OX_BORDER_MOCHA"
else
  export OX_THEME="sora"
  export OX_BG="$OX_BG_SORA"
  export OX_FG="$OX_FG_SORA"
  export OX_DIM="$OX_DIM_SORA"
  export OX_MG="$OX_MG_SORA"
  export OX_ORG="$OX_ORG_SORA"
  export OX_BORDER="$OX_BORDER_SORA"
fi

# -----------------------------
# Bar configuration
# -----------------------------
export SB_BAR=(
  position=left
  height=40
  sticky=on
  topmost=off
  shadow=off
  y_offset=10
  margin=10
  padding_left=16
  padding_right=16
  color="$OX_BG"
  border_color="$OX_BORDER"
  border_width=1
  corner_radius=12
  font_smoothing=on
  blur_radius=30
)

# -----------------------------
# Default item styling
# -----------------------------
export SB_DEFAULT=(
  icon.font.family="Hack Nerd Font Mono"
  icon.font.style="Regular"
  icon.font.size=13
  icon.color="$OX_DIM"

  label.font.family="Source Code Pro"
  label.font.style="Regular"
  label.font.size=13
  label.color="$OX_MG"

  padding_left=10
  padding_right=10
  icon.padding_right=4
  icon.highlight_color="$OX_MG"
)
