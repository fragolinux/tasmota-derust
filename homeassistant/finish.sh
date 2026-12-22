#!/usr/bin/env bash
# When the server ends by itself, stop the container, so that Home Assistant shows it.
if [[ "${1}" -ne 0 && "${1}" -ne 256 ]]; then
    echo "${1}" >/run/s6-linux-init-container-results/exitcode
fi
[[ "${1}" -eq 256 ]] || exec /run/s6/basedir/bin/halt
