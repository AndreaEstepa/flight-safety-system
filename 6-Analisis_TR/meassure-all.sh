#!/bin/sh

RTA_BIN_DIR="build/bin/"
RTA_OUT_DIR="outputs"

make

[ ! -d "${RTA_OUT_DIR}" ] && mkdir -p "${RTA_OUT_DIR}"

for exe in "${RTA_BIN_DIR}"/*; do
    base="$(basename "${exe}")"
    printf 'go\nexit\n' | script -q -c "tsim-erc32 ${exe}" "${base}.log"
done
