#!/bin/sh
set -e

cd ..
make
cp build/bin/main utils/main
