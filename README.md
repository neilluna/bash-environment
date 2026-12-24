# bash-environment

Version 1.0.0

A Bash environment and scriptlet framework for Linux.

bash-environment creates a directory, `.bashrc.d`, in the user's home directory. This directory is used to house small helper scripts that set up the user's environment and aliases. bash-environment adds commands to `.bashrc` to source these helper scripts.

bash-environment also copies the following scripts to the `bin` directory in the user's home directory, creating the directory if necessary, and overwriting any existing files with the same names:

- `create-gitconfig.sh` - Create a default `.gitconfig` file.
- `create-ssh-key.sh` - Create an SSH key pair.
- `git-clone.sh` - Clone a Git repository, and set `autocrlf` and `filemode` to false.
- `source-bashrc.d-scripts.sh` - Source the scripts in `.bashrc.d`. This is used by `.bashrc`.

## Use:

1. Log into the account that you wish to install bash-environment into.
1. Clone the repository into a directory you own.
1. Make `bashenv.sh` executable.
1. From the repository directory, run `./bashenv.sh install`.
