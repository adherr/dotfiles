# macOS only; bin/link skips it on Linux. Sourced early from .zshrc, so ~/bin lands ahead of brew.

# add non-linked homebrew packages to override system packages
path=( $(brew --prefix)/opt/curl/bin $(brew --prefix)/opt/python/libexec/bin $(brew --prefix)/bin $path )
# Android studio
android_path=$HOME/Library/Android/sdk
path=( $android_path/platform-tools $android_path/emulator $path )

# Use 1password ssh-agent
[[ -S ~/Library/Group\ Containers/2BUA8C4S2C.com.1password/t/agent.sock ]] && export SSH_AUTH_SOCK=~/Library/Group\ Containers/2BUA8C4S2C.com.1password/t/agent.sock

# 1Password CLI uses Touch ID
OP_BIOMETRIC_UNLOCK_ENABLED=true

# Copy an image file to the macOS clipboard (so you can paste into Slack, etc.)
# Source - https://stackoverflow.com/a/30578507
# Posted by Mark Setchell, modified by community. See post 'Timeline' for change history
# Retrieved 2026-06-02, License - CC BY-SA 3.0
pbcopyimage() {
  local file=${1:?usage: pbcopyimage <image-file>}
  file=${file:A}                       # resolve to an absolute path (AppleScript needs one)
  [[ -r $file ]] || { print -u2 "pbcopyimage: cannot read: $file"; return 1 }
  local class
  case ${file:l} in
    *.png)        class='«class PNGf»' ;;
    *.gif)        class='GIF picture'  ;;
    *.tif|*.tiff) class='TIFF picture' ;;
    *)            class='JPEG picture' ;;   # jpg/jpeg and anything else
  esac
  osascript -e "set the clipboard to (read (POSIX file \"$file\") as $class)"
}

alias brew-upgrade='brew update && brew upgrade --yes'
# npm globals are mise-managed, not brew-managed; keep them out of brew bundle dump
export HOMEBREW_BUNDLE_DUMP_NO_NPM=1

# heroku autocomplete setup
HEROKU_AC_ZSH_SETUP_PATH=$HOME/Library/Caches/heroku/autocomplete/zsh_setup && test -f $HEROKU_AC_ZSH_SETUP_PATH && source $HEROKU_AC_ZSH_SETUP_PATH;

# iTerm2 shell integration
[[ -r ~/.config/iterm2/iterm2_shell_integration.zsh ]] && source ~/.config/iterm2/iterm2_shell_integration.zsh
