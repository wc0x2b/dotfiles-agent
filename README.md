# dotfiles-agent-maki

My [maki](https://maki.sh) config (`maki/`, a stow package), the maki
packages that it loads (`packs/`, git submodules) and a
[nono](https://nono.sh) profile to run maki in a sandbox (`nono/`, a stow
package).

## Install offline

Needs maki 0.7.4 or later, `just`, GNU `stow`, `git` and `difft`.

```sh
# On this system:
git submodule update --init
just bundle

# On the offline system, with dist/dotfiles-agent-maki-<commit>.tar.gz:
tar -xzf dotfiles-agent-maki-<commit>.tar.gz
cd dotfiles-agent-maki
just install
just verify
```

The links point into the extracted directory, so keep it in place.

## Environment variables

`init.lua` reads these variables when maki starts:

- `MAKI_PROFILE`: `local` (the default) sets limits for small local models.
  `frontier` gives all tools and the default output limits.
- `MAKI_MODE`: `auto` (the default) is for long tasks: the agent works without
  questions. With `ask`, the agent asks you when it needs a choice. `init.lua`
  adds only a `Mode:` line to the prompt. The rules for each mode are in
  `rules.md`. Maki does not start if the value is not `auto` or `ask`.
- `MAKI_RULES`: the path of the rules file that `init.lua` puts in the prompt.
  The default is `rules.md` in the maki config directory. Use it to replace
  these rules with your own file, for example
  `MAKI_RULES=$HOME/.claude/CLAUDE.md maki`. Maki does not start if it cannot
  read the file. The research subagent gets no rules, because its prompt has
  no section that `init.lua` can add text to.

The rules are in `rules.md`, and not in `AGENTS.md`, because maki always loads
a global `AGENTS.md`, and a different file could then only add to it. Do not
add `~/.config/maki/AGENTS.md`, or both files go in the prompt.

To see the system prompt that a setting gives, run `MAKI_MODE=ask maki prompt`.

## Run maki in a sandbox

```sh
nono run --profile maki --allow-cwd -- maki
```

The files in `~/.config/maki` are links into this repo, so the `maki` profile
gives read access to `~/dotfiles-agent-maki`. If you clone the repo to a
different path, change the path in `nono/.config/nono/profiles/maki.json`.
The profile also gives read access to `~/.gitattributes`, which git reads
because `core.attributesfile` points to it.
