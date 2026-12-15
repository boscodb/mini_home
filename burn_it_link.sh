# rm -rf ~/.config/i3
# ln -sfn "$(realpath ./.config/i3)" ~/.config/i3
#
# rm -rf ~/.config/nvim
# ln -sfn "$(realpath ./.config/nvim)" ~/.config/nvim
#
# rm -f ~/.tmux.conf
# ln -sfn "$(realpath ./.tmux.conf)" ~/.tmux.conf # On a fresh machine/install, TPM will need to be installed manually. There is no benefit in 'vendoring' it in this repo.
#
# rm ~/.config/nono
# ln -sfn "$(realpath ./.config/nono)" ~/.config/nono
#
# rm -rf ~/.agents
# ln -sfn "$(realpath ./.agents)" ~/.agents
#
# rm -rf ~/.config/nix
# ln -sfn "$(realpath ./.config/nix)" ~/.config/nix
#
# rm -rf ~/.config/doom
# ln -sfn "$(realpath ./.config/doom)" ~/.config/doom
# # ~/.config/emacs/bin/doom sync
# # ~/.config/emacs/bin/doom doctor
#
# rm -f ~/.local/bin/sbcl
# ln -sfn "$(realpath ./helpers__via_stow/cl/roswell/sbcl)" ~/.local/bin/sbcl

# # Clean up manually-managed symlinks.
# # This was in use before using GNU stow.
# # Reminder to use unlink, and not vs rm, to remove symlinks.
# for path in \
#   "$HOME/.config/i3" \
#   "$HOME/.config/nvim" \
#   "$HOME/.config/nono" \
#   "$HOME/.config/nix" \
#   "$HOME/.config/doom" \
#   "$HOME/.agents" \
#   "$HOME/.tmux.conf" \
#   "$HOME/.local/bin/sbcl"; do
#   [ -L "$path" ] && unlink "$path"
# done

# # gnu stow simulATE
# stow --simulate --verbose --dir "$PWD" --target "$HOME" dotfiles helpers__via_stow

# Keep ~/.local/bin a REAL directory so stow cannot "fold" it into a single
# symlink pointing back into this repo. Folding breaks `npm link`: npm writes
# ~/.local/bin/<cmd> as a relative symlink to ../lib/node_modules/..., which
# only resolves when bin/ and lib/ are true siblings under the npm prefix.
mkdir -p "$HOME/.local/bin"

# Same for ~/.pi/agent
mkdir -p "$HOME/.pi/agent"

# Same for ~/.codex
mkdir -p "$HOME/.codex"

# Keep ~/.claude/skills real so Claude-specific skills can coexist with
# per-skill links to the shared ~/.agents/skills directory.
mkdir -p "$HOME/.claude/skills"

# GNU stow ACTUAL
# --simulate
stow --restow --verbose --dir "$PWD" --target "$HOME" dotfiles__allowed_by_nono_defaults helpers__via_stow dotfiles__restricted_by_nono_defaults
