#!/bin/sh
# Stows each package of this repo into $HOME, and links each maki package
# into the maki package directory. Needs only sh and stow, so it works
# offline.
set -e

# Use the directory of this script, so the repo can be cloned to any path.
dotfiles_dir=$(cd "$(dirname "$0")" && pwd)

echo "Linking dotfiles to home directory ($HOME)"

cd "$dotfiles_dir" || exit 1

# Check the maki packages first, so that an error does not leave a part of
# the install done.
for pack in packs/*/; do
    if [ ! -f "$pack/plugin.toml" ]; then
        echo "error: $pack is empty. Run \`git submodule update --init\`." >&2
        exit 1
    fi
done

for package in */; do
    package=${package%/}
    # packs holds maki packages, and dist holds the tarballs of
    # `just bundle`. They are not dotfiles.
    case $package in dist | packs) continue ;; esac
    stow -R -t "$HOME" "$package"
    echo "$package stowed."
done

# Link each maki package into the opt directory, and not the whole site
# directory, because maki writes its package approvals to site/.
maki_opt="${XDG_DATA_HOME:-$HOME/.local/share}/maki/site/pack/wc0x2b/opt"
mkdir -p "$maki_opt"
for pack in "$dotfiles_dir"/packs/*/; do
    pack=${pack%/}
    ln -sfn "$pack" "$maki_opt/$(basename "$pack")"
    echo "$(basename "$pack") linked into $maki_opt."
done

echo "Files are now stowed"
