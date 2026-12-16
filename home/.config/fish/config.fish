# Nix installer only patches /etc/zshrc /etc/bashrc, not fish; source its
# fish-native equivalent ourselves.
if test -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
    source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
end

set -g fish_greeting

# settings.json env values don't expand ~/$HOME, so this can't live there
set -gx CLAUDE_CODE_TMPDIR $HOME/src/claude-tmp

# Claude only sets TMPDIR for sandboxed commands; keep unsandboxed ones in sync
set -q CLAUDE_TMPDIR; and set -gx TMPDIR $CLAUDE_TMPDIR

# empty ALTERNATE_EDITOR: emacsclient starts a daemon if none is running
set -gx EDITOR 'emacsclient -c'
set -gx VISUAL $EDITOR
set -gx ALTERNATE_EDITOR ''

# Default autosuggestion color is too close to normal text brightness to read
# as "ghost text" (looks like it's already typed). Dim it to base16 Tomorrow's
# base03 (comment color, matches Ghostty's `theme = Tomorrow`) and italicize.
set -g fish_color_autosuggestion 969896 --italics

if status is-interactive
    # macOS paths are in conf.d/macos.fish
    fish_add_path -gm $HOME/bin $HOME/.local/bin $HOME/.docker/bin

    # on macOS, bin/1password-agent-link puts the socket here
    test -S ~/.1password/agent.sock; and set -gx SSH_AUTH_SOCK ~/.1password/agent.sock

    # before starship/zoxide/fzf: on some machines those come from mise
    mise activate fish | source
    starship init fish | source
    type -q direnv; and direnv hook fish | source
    type -q devenv; and devenv hook fish | source
    zoxide init fish --cmd cd | source
    fzf --fish | source

    abbr -a en 'emacsclient -n'
    abbr -a ecn 'emacsclient -n -c'
    abbr -a ec 'emacsclient -c'

    function e
        set -q argv[1]; or set argv .
        if string match -qr '^ghostel(,|$)' -- "$INSIDE_EMACS"
            for f in $argv
                ghostel_cmd find-file-other-window (path resolve -- $f)
            end
        else
            emacsclient -n $argv
        end
    end
end
