#!/bin/sh

INPUT_FILE="${1:?no file provided}"
OUT_DIR="$(pwd -P)/out"

plantuml() {
    command plantuml --check-before-run --output-dir "$1" --verbose "$2" "$@"
}

plantuml "$OUT_DIR" "$INPUT_FILE" --preproc
plantuml "$OUT_DIR" "$INPUT_FILE" --png
plantuml "$OUT_DIR" "$INPUT_FILE" --svg
