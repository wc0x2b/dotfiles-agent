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
