#!/usr/bin/env bash

readonly SCRIPT_VERSION=1.0.0

readonly SCRIPT_NAME=$(basename ${BASH_SOURCE[0]})
readonly SCRIPT_DIR=$(dirname ${BASH_SOURCE[0]})
readonly SCRIPT_PATH=${BASH_SOURCE[0]}

function echo_usage()
{
	echo "${SCRIPT_NAME} - Version ${SCRIPT_VERSION}"
	echo ""
	echo "Create a default .gitconfig file in the home directory."
	echo ""
	echo "Usage: ${SCRIPT_NAME} [options] name email"
	echo ""
	echo "Options:"
	echo "      --help     Output this help information."
	echo "      --verbose  Verbose output."
	echo "  -v, --version  Output the version."
	echo ""
	echo "Arguments:"
	echo "  name   The name to set in the .gitconfig file."
	echo "  email  The email to set in the .gitconfig file."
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
name=
email=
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
	if [ -z "${name}" ]; then
		name=${1}
	elif [ -z "${email}" ]; then
		email=${1}
	else
		while [ ${#} -gt 0 ]; do
			echo_error "Invalid argument -- '${1}'" >&2
			shift
		done
		exit 1
	fi
	shift
done
if [ -z "${name}" ]; then
	echo_error_and_exit "Missing name parameter." >&2
fi
if [ -z "${email}" ]; then
	echo_error_and_exit "Missing email parameter." >&2
fi

[ ${verbose} == yes ] && echo_info "Setting git user.name to ${name} ..."
git config --global user.name "${name}" || exit 1
[ ${verbose} == yes ] && echo_info "Setting git user.email to ${email} ..."
git config --global user.email "${email}" || exit 1
[ ${verbose} == yes ] && echo_info "Setting git core.autocrlf to false ..."
git config --global --bool core.autocrlf false || exit 1
[ ${verbose} == yes ] && echo_info "Setting git core.filemode to false ..."
git config --global --bool core.filemode false || exit 1
[ ${verbose} == yes ] && echo_info "Setting git credential.helper to cache --timeout=3600 ..."
git config --global credential.helper "cache --timeout=3600" || exit 1
[ ${verbose} == yes ] && echo_info "Setting git push.default to simple ..."
git config --global push.default simple || exit 1

exit 0
