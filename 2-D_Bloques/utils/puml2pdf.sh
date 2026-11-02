#!/bin/sh

for dep in pandoc plantuml typst; do
    if ! command -v "$dep" >/dev/null 2>&1; then
        printf '%s: dependency %s not found\n' "$0" "$dep" >&2
        exit 1
    fi
done

INPUT_FILE="${1:?"Usage: $0 INPUT.PUML [OUTPUT.PDF]"}"
OUTPUT_FILE="${2:-"${INPUT_FILE%.*}.pdf"}"
TMP_FILE="$(mktemp -t "puml.XXXXXX.svg")"

cat "$INPUT_FILE" | plantuml \
    --check-before-run \
    --pipe \
    --svg \
    --verbose \
    > "$TMP_FILE"

echo "![](${TMP_FILE})" | pandoc \
    --from markdown \
    --output "$OUTPUT_FILE" \
    --pdf-engine=typst \
    --to pdf \
    --verbose
