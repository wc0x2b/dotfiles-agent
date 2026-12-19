# dotfiles-agent-maki

My [maki](https://maki.sh) config, its packages, and a
[nono](https://nono.sh) sandbox to run it in.

## Install

Needs maki 0.8.0+, `just`, `stow`, `git`, `difft` and `nono`.

```sh
git submodule update --init
just install
nono pull nolabs-ai/maki
just verify
```

## Run

```sh
nmaki                                   # maki in the sandbox
nmaki --profile=frontier --mode=ask     # change the settings
nmaki --rules=~/.claude/CLAUDE.md       # use other rules
nmaki -- prompt                         # args after -- go to maki
```

| Option      | Values                | Default    |
|-------------|-----------------------|------------|
| `--profile` | `local`, `frontier`   | `local`    |
| `--mode`    | `auto`, `ask`         | `auto`     |
| `--rules`   | a file                | `rules.md` |

## Offline

```sh
just bundle                      # here: makes dist/dotfiles-agent-maki-<commit>.tar.gz
tar -xzf dotfiles-agent-maki-*.tar.gz && cd dotfiles-agent-maki
just install && just verify      # there
```

The tarball is a full git repo with the committed changes. Keep the
directory in place: the links point into it.

## Files

| Path | What |
|---|---|
| `maki/.config/maki/init.lua` | the settings that the options select |
| `maki/.config/maki/rules.md` | the default rules |
| `maki/.config/maki/providers.toml` | the models |
| `nono/.config/nono/profiles/maki.json` | what the sandbox can access |
| `fish/functions/nmaki.fish` | nmaki |
| `packs/` | maki packages (git submodules) |
| `justfile`, `stow.sh` | install, bundle, verify |

Docker access is root on the host, so the sandbox does not contain what
maki runs through docker or scuba.
