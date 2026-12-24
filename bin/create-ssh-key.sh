#!/usr/bin/env bash

readonly SCRIPT_VERSION=1.0.0

readonly SCRIPT_NAME=$(basename ${BASH_SOURCE[0]})
readonly SCRIPT_DIR=$(dirname ${BASH_SOURCE[0]})
readonly SCRIPT_PATH=${BASH_SOURCE[0]}

function echo_usage()
{
	echo "${SCRIPT_NAME} - Version ${SCRIPT_VERSION}"
	echo ""
	echo "Create an SSH private and public key pair. The keys will be placed in the"
	echo "current directory, and named the same as the key comment."
	echo ""
	echo "Usage: ${SCRIPT_NAME}: [options]"
	echo ""
	echo "Options:"
	echo "      --help     Output this help information."
	echo "  -h, --host     Specify the host name."
	echo "  -u, --user     Specify the user name."
	echo "      --verbose  Verbose output."
	echo "  -v, --version  Output the version."
	echo ""
	echo "Note:"
	echo "  The key comment and key file basename will be created as follows:"
	echo "    id_user_host_yyyymmdd"
	echo "  where yyyymmdd is the current date."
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
user=${USER}
host=$(hostname)
verbose=no

# Parse the options using GNU getopt.
# On Mac OS X and FreeBSD, you have to install GNU getopt separately.
readonly GETOPT_SHORT_OPTIONS="h:u:v"
readonly GETOPT_LONG_OPTIONS="help,host:,user:,verbose,version"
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
		-h | --host)
			host=${2}
			shift 2
			;;
		-u | --user)
			user=${2}
			shift 2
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
if [ ${#} -gt 0 ]; then
	while [ ${#} -gt 0 ]; do
		echo_error "Invalid argument -- '${1}'" >&2
		shift
	done
	exit 1
fi

readonly COMMENT=id_${user}_${host}_$(date +%Y%m%d)
readonly KEY_FILE=${COMMENT}

[ ${verbose} == yes ] && echo_info "The key comment will be ${COMMENT}"

if [ -f ${KEY_FILE} ]; then
	echo_error_and_exit "${KEY_FILE} already exists."
fi

if [ -f ${KEY_FILE}.pub ]; then
	echo_error_and_exit "${KEY_FILE}.pub already exists."
fi

ssh-keygen -C ${COMMENT} -f ${KEY_FILE} -N "" || exit 1
if [ ${verbose} == yes ]; then
	echo ""
	echo_info "${KEY_FILE}.pub contains:"
	cat ${KEY_FILE}.pub
fi

exit 0
