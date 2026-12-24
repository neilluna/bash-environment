#!/usr/bin/env bash

readonly SCRIPT_VERSION=1.0.0

readonly SCRIPT_NAME=$(basename ${BASH_SOURCE[0]})
readonly SCRIPT_DIR=$(dirname ${BASH_SOURCE[0]})
readonly SCRIPT_PATH=${BASH_SOURCE[0]}

function echo_usage()
{
	echo "${SCRIPT_NAME} - Version ${SCRIPT_VERSION}"
	echo ""
	echo "Clone a Git repository and set autocrlf and filemode to false."
	echo ""
	echo "Usage: ${SCRIPT_NAME} [options] remote [local]"
	echo ""
	echo "Options:"
	echo "      --help     Output this help information."
	echo "      --verbose  Verbose output."
	echo "  -v, --version  Output the version."
	echo ""
	echo "Arguments:"
	echo "  remote  The remote repository URL."
	echo "  local   The local directory to clone into."
}

# ANSI color escape sequences for use in echo_color().
readonly BLACK='\e[30m'
readonly RED='\e[31m'
readonly GREEN='\e[32m'
readonly YELLOW='\e[33m'
readonly BLUE='\e[34m'
readonly MAGENTA='\e[35m'
readonly CYAN='\e[36m'
readonly WHITE='\e[37m'
readonly RESET='\e[0m'

# Echo a color message.
# Echoing ANSI escape codes for color works, yet tput does not.
# This may be caused by tput not being able to determine the terminal type.
# Usage: echo_color color message
function echo_color()
{
	local color=${1}
	local message=${2}
	echo -e "${color}${message}${RESET}"
}

# Echo an informational message.
# Usage: echo_info message
function echo_info()
{
	local message=${1}
	echo_color ${CYAN} "${message}"
}

# Echo an error message.
# Usage: echo_error message
function echo_error()
{
	local message=${1}
	echo_color ${RED} "${SCRIPT_NAME}: Error: ${message}"
}

# Echo an error message and exit.
# Usage: echo_error_and_exit message
function echo_error_and_exit()
{
	local message=${1}
	echo_error "${message}"
	exit 1
}

# Argument variables with default values.
remote=
local=
verbose=no

# Parse the options using GNU getopt.
# On Mac OS X and FreeBSD, you have to install GNU getopt separately.
readonly GETOPT_SHORT_OPTIONS="v"
readonly GETOPT_LONG_OPTIONS="help,verbose,version"
parsed_args=$(getopt -o ${GETOPT_SHORT_OPTIONS} -l ${GETOPT_LONG_OPTIONS} -n ${SCRIPT_NAME} -- "${@}")
return_code=${?}
readonly PARSED_ARGS=${parsed_args}
if [ ${return_code} -ne 0 ]; then
	echo_error_and_exit "getopt returned ${return_code}" >&2
fi

# Re-index positional arguments to match parsed structure.
# The quotes around "${PARSED_ARGS}" are necessary.
eval set -- "${PARSED_ARGS}"

# Parse the command line arguments.
while true; do
	case "${1}" in
		--help)
			echo_usage
			exit 0
			;;
		--verbose)
			verbose=yes
			shift
			;;
		-v | --version)
			echo "${SCRIPT_VERSION}"
			exit 0
			;;
		--)
			shift
			break
			;;
	esac
done
while [ ${#} -gt 0 ]; do
	if [ -z "${remote}" ]; then
		remote=${1}
	elif [ -z "${local}" ]; then
		local=${1}
	else
		while [ ${#} -gt 0 ]; do
			echo_error "Invalid argument -- '${1}'" >&2
			shift
		done
		exit 1
	fi
	shift
done
if [ -z "${remote}" ]; then
	echo_error_and_exit "Missing remote parameter." >&2
fi
if [ -z "${local}" ]; then
	local=$(basename -s .git ${remote})
fi
if [ -d ${local} ]; then
	echo_error_and_exit "Directory '${local}' already exists." >&2
fi

# Clone the repo and change to its directory.
[ ${verbose} == yes ] && echo_info "Cloning ${remote} to ${local} ..."
git clone ${remote} ${local} || exit 1
cd ${local} || exit 1

# Fix autocrlf and filemode.
[ ${verbose} == yes ] && echo_info "Setting core.autocrlf to false ..."
git config core.autocrlf false || exit 1
[ ${verbose} == yes ] && echo_info "Setting core.filemode to false ..."
git config core.filemode false || exit 1

# Get the default branch name.
readonly DEFAULT_BRANCH=$(git remote show origin | grep "HEAD branch" | awk '{print $3}')
[ ${verbose} == yes ] && echo_info "The default branch is '${DEFAULT_BRANCH}'"

exit 0
