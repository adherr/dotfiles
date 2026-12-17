# macOS only; bin/link skips it on Linux. Runs before config.fish, so ~/bin lands ahead of brew.
status is-interactive; or return

set -l android_path $HOME/Library/Android/sdk
# -m: /etc/paths.d puts brew's bin after /usr/bin; move it ahead
fish_add_path -gm $android_path/platform-tools $android_path/emulator (brew --prefix)/opt/curl/bin (brew --prefix)/opt/python/libexec/bin (brew --prefix)/bin

# without 1Password's agent, fall back to keys in the macOS keychain
if not test -S ~/.1password/agent.sock
    ssh-add -l >/dev/null 2>&1; or ssh-add --apple-load-keychain -q 2>/dev/null
end
