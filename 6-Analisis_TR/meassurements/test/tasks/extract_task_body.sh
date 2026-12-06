#!/bin/sh

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 TASK_NAME SOURCE.adb" >&2
    exit 2
fi

task_name=$1
source_file=$2

awk -v name="$task_name" '
  BEGIN { name = tolower(name) }
  {
    line = tolower($0)
    if (!copying &&
        line ~ "^[[:space:]]*task[[:space:]]+body[[:space:]]+" name "([[:space:]]|$)") {
      copying = 1
    }
    if (copying) {
      print
      if (line ~ "^[[:space:]]*end[[:space:]]+" name "[[:space:]]*;") {
        exit
      }
    }
  }
  END {
    if (!copying) {
      exit 1
    }
  }
' "$source_file"
