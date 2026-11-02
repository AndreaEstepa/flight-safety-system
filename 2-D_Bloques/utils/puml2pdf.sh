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

INPUT_FILE_FILENAME="$(basename "$INPUT_FILE")"
INPUT_FILE_WORKDIR="$(dirname "$INPUT_FILE")"
OLDPWD="$(pwd)"

cd "$INPUT_FILE_WORKDIR"
cat "$INPUT_FILE_FILENAME" | plantuml \
    --check-before-run \
    --pipe \
    --svg \
    --verbose \
    > "$TMP_FILE"
cd "$OLDPWD"

echo "![](${TMP_FILE})" | pandoc \
    --from markdown \
    --output "$OUTPUT_FILE" \
    --pdf-engine=typst \
    --to pdf \
    --verbose
