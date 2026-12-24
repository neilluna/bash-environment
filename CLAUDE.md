# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

A Bash environment and scriptlet framework for Linux. It is pure Bash, with no build step, test suite, or lint configuration.

## Commands

```bash
bash -n bin/git-clone.sh     # Syntax-check a script
bash bashenv.sh install      # Install into $HOME (modifies ~/bin, ~/.bashrc.d and ~/.bashrc)
bash bashenv.sh bashrcdir    # Print the local bashrc.d directory path
```

Everything is installed relative to `$HOME`, so test against a throwaway home directory rather than the real one:

```bash
export HOME=$(mktemp -d); touch ~/.bashrc
bash bashenv.sh install
bash --norc -c 'source ~/.bashrc; alias'
```

Scripts are committed without the executable bit (the installer sets `u+x` on the copies), so run them from the repo with `bash <script>`. GNU `getopt` is required.

## Architecture

`bashenv.sh install` copies files out of the repo; the installed environment does not refer back to it, so changes take effect only after reinstalling.

1. `bin/*.sh` is copied to `~/bin`, and `.bashrc.d/*.sh` to `~/.bashrc.d`. Each file is listed explicitly in `bashenv.sh`, so **a new script must also be given a `copy_and_mode` line there**.
2. A delimited block in `~/.bashrc` is deleted and re-appended on each install. The `BLOCK_START` and `BLOCK_END` text is what finds the old block, so changing it orphans blocks from earlier installs.
3. That block sources `~/bin/source-bashrc.d-scripts.sh`, which sources every `~/.bashrc.d/*.sh`. Other tools can add their own scripts to that directory, using `bashenv.sh bashrcdir` to locate it.

There are two kinds of script, with different rules:

- **Executed** (`bashenv.sh` and most of `bin/`): use `exit`.
- **Sourced into the user's interactive shell** (`bin/source-bashrc.d-scripts.sh` and `.bashrc.d/*.sh`): use `return`, never `exit`, which would close the user's shell. Variables and functions leak into that shell, and the scripts may be sourced repeatedly, so they must be idempotent.

## Conventions

- Scripts in `bin/` are standalone. The header, color constants, `echo_*` helpers and `getopt` parsing are repeated in each one instead of shared, so apply changes to that boilerplate to every script, including `bashenv.sh`. The style is kept in sync with the sibling projects `vagrant-dev-sys` and `ansible-dev-sys`.
- Constants are `readonly UPPER_CASE`, except in `bin/source-bashrc.d-scripts.sh`, where `readonly` would break re-sourcing; its variables and functions are unset by `cleanup()` instead, so add any new ones there. Other variables are lowercase, and `local` within functions. Indent with tabs, and put a function's opening brace on its own line.
- Each script has its own `SCRIPT_VERSION`; the project version is in `README.md`, with changes recorded in `CHANGELOG.md` (Keep a Changelog, Semantic Versioning).
- Use LF line endings. Development happens on Windows but the scripts run on Linux.
- Commit messages are prefixed with the issue number (`17 - Refactor the install script`), and branches are named `<issue>-<Description>`.
