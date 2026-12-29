#!/usr/bin/env bash

# This script is sourced into the interactive shell, possibly multiple times.
# Do not make its variables readonly, and add any new ones to cleanup().

SCRIPT_VERSION=1.0.0

SCRIPT_NAME=$(basename ${BASH_SOURCE[0]})
SCRIPT_DIR=$(dirname ${BASH_SOURCE[0]})
SCRIPT_PATH=${BASH_SOURCE[0]}

function echo_usage()
{
	echo "${SCRIPT_NAME} - Version ${SCRIPT_VERSION}"
	echo ""
	echo "Source the scripts in the ~/.bashrc.d directory."
	echo ""
	echo "Usage: source ${SCRIPT_NAME}"
	echo ""
	echo "Options:"
	echo "      --help     Output this help information."
	echo "  -v, --version  Output the version."
}

# ANSI color escape sequences for use in echo_color().
BLACK='\e[30m'
RED='\e[31m'
GREEN='\e[32m'
YELLOW='\e[33m'
BLUE='\e[34m'
MAGENTA='\e[35m'
CYAN='\e[36m'
WHITE='\e[37m'
RESET='\e[0m'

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

# Echo an error message.
# Usage: echo_error message
function echo_error()
{
	local message=${1}
	echo_color ${RED} "${SCRIPT_NAME}: Error: ${message}"
}

# Remove this script's variables and functions from the interactive shell.
# Usage: cleanup
function cleanup()
{
	unset -v SCRIPT_VERSION SCRIPT_NAME SCRIPT_DIR SCRIPT_PATH
	unset -v BLACK RED GREEN YELLOW BLUE MAGENTA CYAN WHITE RESET
	unset -v GETOPT_SHORT_OPTIONS GETOPT_LONG_OPTIONS PARSED_ARGS return_code
	unset -f echo_usage echo_color echo_error cleanup
}

# Parse the options using GNU getopt.
# On Mac OS X and FreeBSD, you have to install GNU getopt separately.
GETOPT_SHORT_OPTIONS="v"
GETOPT_LONG_OPTIONS="help,version"
PARSED_ARGS=$(getopt -o ${GETOPT_SHORT_OPTIONS} -l ${GETOPT_LONG_OPTIONS} -n ${SCRIPT_NAME} -- "${@}")
return_code=${?}
if [ ${return_code} -ne 0 ]; then
	echo_error "getopt returned ${return_code}" >&2
	cleanup
	return 1
fi

# Re-index positional arguments to match parsed structure.
# The quotes around "${PARSED_ARGS}" are necessary.
eval set -- "${PARSED_ARGS}"

# Parse the command line arguments.
while true; do
	case "${1}" in
		--help)
			echo_usage
			cleanup
			return 0
			;;
		-v | --version)
			echo "${SCRIPT_VERSION}"
			cleanup
			return 0
			;;
		--)
			shift
			break
			;;
	esac
done
if [ ${#} -gt 0 ]; then
	while [ ${#} -gt 0 ]; do
		echo_error "Invalid argument -- '${1}'" >&2
		shift
	done
	cleanup
	return 1
fi

# Clean up before sourcing, so as not to remove anything that the scripts define.
cleanup

for script in ~/.bashrc.d/*.sh; do
	source ${script}
done
unset -v script

return 0
