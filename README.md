# dotfiles-agent-maki

My [maki](https://maki.sh) config (`maki/`, a stow package) and the maki
packages that it loads (`packs/`, git submodules).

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
  `AGENTS.md`. Maki does not start if the value is not `auto` or `ask`.

To see the system prompt that a setting gives, run `MAKI_MODE=ask maki prompt`.
