# claude

A version-controlled copy of my global [Claude Code](https://code.claude.com) configuration.

The files in [`config/`](config/) mirror the layout of `~/.claude`. The install script symlinks each one into place, so editing `~/.claude/CLAUDE.md` edits the file in this repo, and changes show up in `git status` ready to commit.

## What's tracked

| Repo path | Linked to |
| --- | --- |
| `config/CLAUDE.md` | `~/.claude/CLAUDE.md` (global memory and instructions) |
| `config/settings.json` | `~/.claude/settings.json` (global settings) |

Anything machine-specific or sensitive, like `settings.local.json` and `.credentials.json`, stays out of the repo (see [`.gitignore`](.gitignore)).

## Setting up a machine

The repo can be cloned anywhere.

```sh
git clone git@github.com:AlexChesters/claude.git ~/code/claude
cd ~/code/claude
./install.sh --dry-run   # preview what will change
./install.sh
```

For each file in `config/`, the script:

1. Creates any missing parent folders under `~/.claude`.
2. Moves an existing file out of the way to `<name>.bak` (or `<name>.bak.<timestamp>` if a backup already exists).
3. Creates a symlink pointing at the file in this repo.

It's safe to re-run: files that are already linked are left alone. To target a different folder, set `CLAUDE_DIR`, for example `CLAUDE_DIR=/tmp/claude-test ./install.sh`.

> The links point at wherever the repo was cloned, so if you move the repo, run `./install.sh` again.

## Day-to-day use

Edit your config as normal, either in `~/.claude` or in this repo, since they're the same files. Then commit and push:

```sh
cd ~/code/claude
git add -A && git commit -m "Update CLAUDE.md" && git push
```

On another machine, `git pull` picks up the changes straight away, with no need to re-run the script.

## Adding more files

Put the file in `config/` at the same relative path it has under `~/.claude`, then run `./install.sh`. For example, to track a custom agent:

```sh
mkdir -p config/agents
mv ~/.claude/agents/reviewer.md config/agents/
./install.sh
```

The script links every file under `config/`, so there's no list to update. Folders like `agents/`, `commands/` and `skills/` work the same way.

## Undoing the setup

```sh
./install.sh --uninstall
```

This removes every symlink that points into this repo. Where a `.bak` file exists, it's restored. Otherwise a plain copy of the repo version is put in place, so you never end up with a missing file.
