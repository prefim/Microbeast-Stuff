#!/bin/sh
# Makes ../say_data.inc from scratch. Only needed to change SAY's voice or its rules: to add words, edit ../mywords.txt
# Needs Linux, git, gcc, make, Python with numpy and scipy, the hunspell-en-us dictionary, and some English text to count words in
set -e
cd "$(dirname "$0")"
sh ../../spell/voice/setup.sh
F=../../spell/voice/flite; B=$(ls -d $F/build/*/lib)
gcc -w -O2 -I$F/include -o dump dump.c $B/libflite_cmu_us_kal.a $B/libflite_usenglish.a $B/libflite_cmulex.a $B/libflite.a -lm
gcc -O3 -shared -fPIC -w -o chip.so chip.c -lm
python3 corpus.py ${DICT:-/usr/share/hunspell/en_US.dic} ${TEXT:-/usr/share/doc}
./dump words words.txt > pron.txt
python3 dur.py ${PROSE:-../../../docs/TECHNICAL.md}
python3 voice.py
python3 gen.py
