#!/usr/bin/env bash

readonly SCRIPT_VERSION=1.0.0

readonly SCRIPT_NAME=$(basename ${BASH_SOURCE[0]})
readonly SCRIPT_DIR=$(dirname ${BASH_SOURCE[0]})
readonly SCRIPT_PATH=${BASH_SOURCE[0]}

function echo_usage()
{
	echo "${SCRIPT_NAME} - Version ${SCRIPT_VERSION}"
	echo ""
	echo "Install the bash-environment framework."
	echo ""
	echo "Usage: ${SCRIPT_NAME} [options] args"
	echo ""
	echo "Options:"
	echo "      --help     Output this help information."
	echo "  -v, --version  Output the version."
	echo ""
	echo "Arguments:"
	echo "  bashrcdir      Print the local bashrc.d directory path."
	echo "  install        Install the bash-environment framework."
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

# Set the mode of a file or directory.
# Specify whether to use sudo when setting the mode.
# Valid values for use_sudo are "use_sudo", or any other value to indicate no sudo.
# Usage: set_mode use_sudo mode file_or_dir
function set_mode()
{
	local use_sudo=${1}
	local mode=${2}
	local file_or_dir=${3}
	echo_info "Setting mode for ${file_or_dir} to ${mode} ..."
	if [ "${use_sudo}" = "use_sudo" ]; then
		sudo chmod ${mode} ${file_or_dir}
	else
		chmod ${mode} ${file_or_dir}
	fi
}

# Create a directory, if it does not exist.
# Specify whether to use sudo when setting the mode.
# Valid values for use_sudo are "use_sudo", or any other value to indicate no sudo.
# Usage: create_dir use_sudo dir
function create_dir()
{
	local use_sudo=${1}
	local dir=${2}
	[ -d ${dir} ] && return
	echo_info "Creating ${dir} ..."
	if [ "${use_sudo}" = "use_sudo" ]; then
		sudo mkdir -p ${dir}
	else
		mkdir -p ${dir}
	fi
}

# Copy a file without inheriting the source file mode.
# Set the destination file mode after copying.
# Usage: copy_and_mode mode src_file dst_file
function copy_and_mode()
{
	local mode=${1}
	local src=${2}
	local dst=${3}
	echo_info "Copying ${src} to ${dst} ..."
	cp --no-preserve=mode ${src} ${dst}
	set_mode dont_use_sudo ${mode} ${dst}
}

# Argument variables with default values.
bashrcdir=false
install=false

# Parse the options using GNU getopt.
# On Mac OS X and FreeBSD, you have to install GNU getopt separately.
readonly GETOPT_SHORT_OPTIONS="v"
readonly GETOPT_LONG_OPTIONS="help,version"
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
	if [ "${1}" = "bashrcdir" ]; then
		bashrcdir=true
	elif [ "${1}" = "install" ]; then
		install=true
	else
		while [ ${#} -gt 0 ]; do
			echo_error "Invalid argument -- '${1}'" >&2
			shift
		done
		exit 1
	fi
else
	echo_error_and_exit "No argument provided" >&2
fi

# Define the local bashrc.d directory path.
readonly LOCAL_BASHRC_D_DIR=${HOME}/.bashrc.d

if [ "${bashrcdir}" = "true" ]; then
	echo "${LOCAL_BASHRC_D_DIR}"
	exit 0
fi

if [ "${install}" != "true" ]; then
	exit 0
fi

# Create the local bin directory.
echo_info "Determining where the local bin directory is ..."
LOCAL_BIN_DIR="$(systemd-path user-binaries)" || exit 1
readonly LOCAL_BIN_DIR
create_dir dont_use_sudo ${LOCAL_BIN_DIR}

# Copy the executable scripts to the local bin directory.
copy_and_mode u+x ${SCRIPT_DIR}/bin/create-gitconfig.sh ${LOCAL_BIN_DIR}/create-gitconfig.sh
copy_and_mode u+x ${SCRIPT_DIR}/bin/create-ssh-key.sh ${LOCAL_BIN_DIR}/create-ssh-key.sh
copy_and_mode u+x ${SCRIPT_DIR}/bin/git-clone.sh ${LOCAL_BIN_DIR}/git-clone.sh
copy_and_mode u+x ${SCRIPT_DIR}/bin/source-bashrc.d-scripts.sh ${LOCAL_BIN_DIR}/source-bashrc.d-scripts.sh

# Create the local bashrc.d directory.
create_dir dont_use_sudo ${LOCAL_BASHRC_D_DIR}

# Copy the bashrc.d scripts to the local bashrc.d directory.
copy_and_mode u+x ${SCRIPT_DIR}/.bashrc.d/local-bin.sh ${LOCAL_BASHRC_D_DIR}/local-bin.sh
copy_and_mode u+x ${SCRIPT_DIR}/.bashrc.d/misc-aliases.sh ${LOCAL_BASHRC_D_DIR}/misc-aliases.sh
copy_and_mode u+x ${SCRIPT_DIR}/.bashrc.d/misc-vars.sh ${LOCAL_BASHRC_D_DIR}/misc-vars.sh

# Text lines that delimit the hook in ~/.bashrc.
readonly BLOCK_START='# bash-environment - Start of block'
readonly BLOCK_WARNING='# Do not remove or modify any of the lines in this block.'
readonly BLOCK_END='# bash-environment - End of block'

# Install or replace the hook in ~/.bashrc.
readonly BASH_RC_FILE=${HOME}/.bashrc
sed -i "/^${BLOCK_START}/,/^${BLOCK_END}/d" ${BASH_RC_FILE}
echo "${BLOCK_START}" >> ${BASH_RC_FILE}
echo "${BLOCK_WARNING}" >> ${BASH_RC_FILE}
cat << EOF >> ${BASH_RC_FILE}
source ${LOCAL_BIN_DIR}/source-bashrc.d-scripts.sh
EOF
echo "${BLOCK_END}" >> ${BASH_RC_FILE}

exit 0
