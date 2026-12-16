default:
    @just --list

# Needs only sh and stow, so it works offline. Keep this directory in place
# after the install, because the links point into it.
#
# Stows the maki config and links the maki packages.
install:
    ./stow.sh

# The tarball has a copy of .git, with the repositories of the packages in
# .git/modules, so that you can commit and push on the offline system. The
# files are checked out from the last commit. Copy the tarball to the offline
# system, then run `tar -xzf` and `just install` there.
#
# Makes dist/dotfiles-agent-maki-<commit>.tar.gz from the last commit.
bundle:
    #!/bin/sh
    set -e
    # A line that does not start with a space is a submodule that is not
    # checked out, or not at the commit that this repo records.
    if git submodule status | grep -qv '^ '; then
        git submodule status >&2
        echo "error: run \`git submodule update --init\` first" >&2
        exit 1
    fi
    if [ -n "$(git status --porcelain --ignore-submodules=none)" ]; then
        echo "warning: the tarball has only committed changes" >&2
    fi
    name=dotfiles-agent-maki
    stage=$(mktemp -d)
    trap 'rm -rf "$stage"' EXIT
    mkdir "$stage/$name"
    cp -a "$(git rev-parse --absolute-git-dir)" "$stage/$name/.git"
    git -C "$stage/$name" reset -q --hard HEAD
    # .git/modules has the commits of the packages, so this needs no network.
    git -C "$stage/$name" submodule update -q --init --no-fetch
    mkdir -p dist
    out="dist/$name-$(git rev-parse --short HEAD).tar.gz"
    # Store no owner, so that a root extract does not give the files to the
    # uid that made the tarball.
    tar -czf "$out" --owner=0 --group=0 --numeric-owner -C "$stage" "$name"
    echo "$out"

# Needs maki on PATH. It sends no request to a model.
#
# Makes sure that the installed maki loads this config and its packages.
verify:
    #!/bin/sh
    set -e
    tools=$(maki prompt --tools --names)
    # The local profile of init.lua turns off batch.
    if echo "$tools" | grep -qx batch; then
        echo "error: maki did not apply init.lua" >&2; exit 1
    fi
    # maki-local-models gives the notes tool.
    if ! echo "$tools" | grep -qx notes; then
        echo "error: maki did not load maki-local-models" >&2; exit 1
    fi
    # init.lua puts the rules file in the prompt, with a "Mode:" line.
    rules=${MAKI_RULES:-$HOME/.config/maki/rules.md}
    prompt=$(maki prompt)
    if ! echo "$prompt" | grep -qF "$(head -n 1 "$rules")" ||
        ! echo "$prompt" | grep -qx "Mode: [a-z]*"; then
        echo "error: maki did not put $rules in the prompt" >&2; exit 1
    fi
    echo "maki loads the config and the packages"
