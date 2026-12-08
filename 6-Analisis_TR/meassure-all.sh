#!/bin/sh

TTY_WIDTH="$(tput cols)"

RTA_BIN_DIR="build/bin"
RTA_LOG_DIR="rta/logs"

print_separator() {
    printf "%${TTY_WIDTH}s\n" '' | tr ' ' '-'
}

print_separator

printf 'Building if necessary...\n'
print_separator
make >/dev/null 2>&1

printf 'Running simulators to meassure RTAs...\n'
print_separator

[ ! -d "${RTA_LOG_DIR}" ] && mkdir -p "${RTA_LOG_DIR}"
for exe in "${RTA_BIN_DIR}"/rta_*; do
    base="$(basename "${exe}")"
    printf 'go\nexit\n' | script -q -c "tsim-erc32 ${exe}" \
        "${RTA_LOG_DIR}/${base}.log" >/dev/null 2>&1
done

printf 'Finished simulating; final results:\n'
print_separator

grep -hor 'RTA .* s' "${RTA_LOG_DIR}" | sort
print_separator
