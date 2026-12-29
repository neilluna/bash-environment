#!/usr/bin/env bash
# Keep this script idempotent. It will probably be called multiple times.

if ! _local_bin_dir="$(systemd-path user-binaries)"; then
	unset _local_bin_dir
	return 1
fi

_local_bin_dir=${_local_bin_dir%/}

case ":${PATH}:" in
	*":${_local_bin_dir}:"* | *":${_local_bin_dir}/:"*) ;;
	*) PATH=${_local_bin_dir}${PATH:+:${PATH}} ;;
esac

unset _local_bin_dir
