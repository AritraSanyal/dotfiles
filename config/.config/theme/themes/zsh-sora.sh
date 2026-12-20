# Sora colors for zsh-autosuggestions and zsh-syntax-highlighting

export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#586478"

if (( ${+ZSH_HIGHLIGHT_STYLES} )); then
  ZSH_HIGHLIGHT_STYLES[default]='fg=#c8d0e0'
  ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#c46c78,bold'
  ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#b0a0d8'
  ZSH_HIGHLIGHT_STYLES[alias]='fg=#80c8e0'
  ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg=#80c8e0'
  ZSH_HIGHLIGHT_STYLES[global-alias]='fg=#80c8e0'
  ZSH_HIGHLIGHT_STYLES[precommand]='fg=#90c8a0'
  ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#8898b8'
  ZSH_HIGHLIGHT_STYLES[autodirectory]='fg=#80c8e0,underline'
  ZSH_HIGHLIGHT_STYLES[path]='fg=#9aa4b8,underline'
  ZSH_HIGHLIGHT_STYLES[path_pathseparator]='fg=#586478'
  ZSH_HIGHLIGHT_STYLES[globbing]='fg=#d4b878'
  ZSH_HIGHLIGHT_STYLES[history-expansion]='fg=#d4b878'
  ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#d0a888'
  ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#d0a888'
  ZSH_HIGHLIGHT_STYLES[back-quoted-argument]='fg=#78b8b0'
  ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#90c8a0'
  ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#90c8a0'
  ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#90c8a0'
  ZSH_HIGHLIGHT_STYLES[redirection]='fg=#78b8b0'
  ZSH_HIGHLIGHT_STYLES[comment]='fg=#586478,italic'
  ZSH_HIGHLIGHT_STYLES[arg0]='fg=#80c8e0'
  ZSH_HIGHLIGHT_STYLES[bracket-error]='fg=#c46c78,bold'
  ZSH_HIGHLIGHT_STYLES[bracket-level-1]='fg=#80c8e0'
  ZSH_HIGHLIGHT_STYLES[bracket-level-2]='fg=#b0a0d8'
  ZSH_HIGHLIGHT_STYLES[bracket-level-3]='fg=#d4b878'
  ZSH_HIGHLIGHT_STYLES[cursor-matchingbracket]='fg=#d4b878,bold'
fi
