#!/bin/sh

RTA_BIN_DIR="build/bin"
RTA_LOG_DIR="rta/logs"

make

[ ! -d "${RTA_LOG_DIR}" ] && mkdir -p "${RTA_LOG_DIR}"

for exe in "${RTA_BIN_DIR}"/rta_*; do
    base="$(basename "${exe}")"
    printf 'go\nexit\n' | script -q -c "tsim-erc32 ${exe}" "${RTA_LOG_DIR}/${base}.log"
done

printf '%s\n' 30 '' | tr ' ' '-'
grep -hor 'RTA .* s' "${RTA_LOG_DIR}" | sort
printf '%s\n' 30 '' | tr ' ' '-'
