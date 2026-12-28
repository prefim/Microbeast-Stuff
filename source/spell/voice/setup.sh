#!/bin/sh
# Fetches and builds Flite, which does the talking, and the model of the chip
set -e
cd "$(dirname "$0")"
gcc -O2 -shared -fPIC -o chip.so chip.c -lm
[ -d flite ] || git clone --depth 1 https://github.com/festvox/flite.git
cd flite && ./configure && make
