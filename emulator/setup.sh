#!/bin/sh
# Fetches the MicroBeast firmware and the BeastEm chip emulations, then builds libbeast.so.
# Needs git and g++. Python needs Pillow for the pictures.
set -e
cd "$(dirname "$0")"
mkdir -p third_party
[ -d third_party/MicroBeast ] || git clone --depth 1 https://github.com/atoone/MicroBeast.git third_party/MicroBeast
[ -d third_party/BeastEm ] || git clone --depth 1 https://github.com/atoone/BeastEm.git third_party/BeastEm
S=third_party/BeastEm/src
mkdir -p build
: > build/SDL.h      # BeastEm's headers mention SDL, but nothing used here needs it
for f in z80.h z80pio.h i2c.cpp i2c.hpp rtc.cpp rtc.hpp display.cpp display.hpp debug.hpp; do cp "$S/$f" build/; done
cp beast.cpp digit.hpp build/
cd build
g++ -O3 -w -shared -fPIC -I. beast.cpp i2c.cpp rtc.cpp display.cpp -o ../libbeast.so
echo "Built libbeast.so"
