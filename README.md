# bash-environment

Version 1.0.0

A Bash extension to source additional scripts.

bash-environment provides a way to source a set of Bash scripts from `~/.bashrc` without having to add each script to `~/.bashrc`.

## Usage

1. Log into the account that you wish to install bash-environment into.
1. Clone this repository into a directory you own.
1. Make `bashenv.sh` executable.
1. From the repository directory, run `./bashenv.sh install`.
1. Source `~/.bashrc` or start a new shell.

## How it works

`bashenv.sh install` creates the `~/.bashrc.d` directory if it does not exist. It also creates the local bin directory if it does not exist.

`bashenv.sh install` then adds a command to source `source-bashrc.d-scripts.sh` to the end of `~/.bashrc`. `source-bashrc.d-scripts.sh` sources the scripts in the `~/.bashrc.d` directory. Whenever `bashenv.sh install` is run, the command to source `source-bashrc.d-scripts.sh`is moved to the end of `~/.bashrc`.

`bashenv.sh install` copies the following scripts into the local bin directory:

- `create-gitconfig.sh` - Creates a default `~/.gitconfig` file.
- `create-ssh-key.sh` - Creates an SSH key pair.
- `git-clone.sh` - Clones a Git repository and sets `autocrlf` and `filemode` to false in that repository.
- `source-bashrc.d-scripts.sh` - Sources the scripts in the `~/.bashrc.d` directory.

Finally, `bashenv.sh install` copies the following scripts into the `~/.bashrc.d` directory:

- `local-bin.sh` - Adds the local bin directory to the PATH, if it is not already there.
- `misc-aliases.sh` - Adds useful aliases.
- `misc-vars.sh` - Exports useful variables to the environment.
