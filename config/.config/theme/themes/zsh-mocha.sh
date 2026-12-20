# Catppuccin Mocha colors for zsh-autosuggestions and zsh-syntax-highlighting

export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#585b70"

if (( ${+ZSH_HIGHLIGHT_STYLES} )); then
  ZSH_HIGHLIGHT_STYLES[default]='fg=#cdd6f4'
  ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#f38ba8,bold'
  ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#cba6f7'
  ZSH_HIGHLIGHT_STYLES[alias]='fg=#89b4fa'
  ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg=#89b4fa'
  ZSH_HIGHLIGHT_STYLES[global-alias]='fg=#89b4fa'
  ZSH_HIGHLIGHT_STYLES[precommand]='fg=#a6e3a1'
  ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#94e2d5'
  ZSH_HIGHLIGHT_STYLES[autodirectory]='fg=#89b4fa,underline'
  ZSH_HIGHLIGHT_STYLES[path]='fg=#a6adc8,underline'
  ZSH_HIGHLIGHT_STYLES[path_pathseparator]='fg=#6c7086'
  ZSH_HIGHLIGHT_STYLES[globbing]='fg=#f9e2af'
  ZSH_HIGHLIGHT_STYLES[history-expansion]='fg=#f9e2af'
  ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#fab387'
  ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#fab387'
  ZSH_HIGHLIGHT_STYLES[back-quoted-argument]='fg=#94e2d5'
  ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#a6e3a1'
  ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#a6e3a1'
  ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#a6e3a1'
  ZSH_HIGHLIGHT_STYLES[redirection]='fg=#94e2d5'
  ZSH_HIGHLIGHT_STYLES[comment]='fg=#6c7086,italic'
  ZSH_HIGHLIGHT_STYLES[arg0]='fg=#89b4fa'
  ZSH_HIGHLIGHT_STYLES[bracket-error]='fg=#f38ba8,bold'
  ZSH_HIGHLIGHT_STYLES[bracket-level-1]='fg=#89b4fa'
  ZSH_HIGHLIGHT_STYLES[bracket-level-2]='fg=#cba6f7'
  ZSH_HIGHLIGHT_STYLES[bracket-level-3]='fg=#f9e2af'
  ZSH_HIGHLIGHT_STYLES[cursor-matchingbracket]='fg=#f9e2af,bold'
fi
