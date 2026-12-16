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

The tarball has a copy of `.git`, with the repositories of the packages, so
the extracted directory is a git repo with its history, branches and remotes.
The files are checked out from the last commit; changes that are not
committed are not in the tarball. On the offline system, add a remote and
push, for example `git remote add offline <url>` and `git push offline`.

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
nono pull nolabs-ai/maki
nono run --profile maki --allow-cwd -- maki
```

`just install` also links the fish function `nmaki`, which runs the same
command. Its options set the variables of `init.lua`, and the arguments
after `--` go to maki:

```fish
nmaki --profile=frontier --mode=ask --rules=~/.claude/CLAUDE.md -- prompt
```

Each option is optional, and `init.lua` uses its default for each option
that you do not give. `--rules` also gives the sandbox read access to the
file.

The `maki` profile extends the `nolabs-ai/maki` profile, so pull that pack
first. Run `just install` before the pull: the pack writes a skill into
`~/.config/maki`, and the pull fails if that path is a broken link.

The profile adds these grants to `nolabs-ai/maki`:

- Read access to `~/dotfiles-agent-maki`, because the files in
  `~/.config/maki` are links into this repo. If you clone the repo to a
  different path, change the path in `nono/.config/nono/profiles/maki.json`.
- Read access to `~/.gitattributes`, which git reads because
  `core.attributesfile` points to it.
- Read access to `/tmp`. The base profile gives only write access, and git
  (for `diff.external`), `mktemp` and scuba must read the temp files that they
  make.
- Read access to `~/.local/pipx/venvs/scuba`, where pipx installs scuba.
- Read and write access to `~/.docker/buildx`, which `docker build` locks.
  The rest of `~/.docker` stays blocked, because it can hold registry
  credentials.

Docker works because Linux nono does not block `/run/docker.sock`. Access to
that socket is root access on the host, so the sandbox does not contain a
command that maki runs through docker or scuba.
