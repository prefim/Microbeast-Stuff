# Credits and other people's work

Everything here is under the MIT licence in [LICENSE](LICENSE), apart from what is listed below.

## Included

**The LED font**, `source/font/font.asm`, is from the [MicroBeast firmware](https://github.com/atoone/MicroBeast). BEASTIE, BIGBEAST, ROADHOG and VOID80 each contain a copy of its table. Its licence is:

```
MIT License

Copyright (c) 2023 atoone

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

**The voices** of SPELLBEAST, CLOCK and SAY were made with [Flite](https://github.com/festvox/flite), the small speech synthesiser from Carnegie Mellon University, using its `kal` voice. For SPELLBEAST and CLOCK it was then turned into the TMS5100's format. No Texas Instruments speech is used, and these programs have no connection with them. SAY's rules for pronouncing words were learned from Flite's dictionary, which comes from the CMU Pronouncing Dictionary. Flite's licence is:

```
Language Technologies Institute
Carnegie Mellon University
Copyright (c) 1999-2017
All Rights Reserved.

Permission is hereby granted, free of charge, to use and distribute
this software and its documentation without restriction, including
without limitation the rights to use, copy, modify, merge, publish,
distribute, sublicense, and/or sell copies of this work, and to
permit persons to whom this work is furnished to do so, subject to
the following conditions:
1. The code must retain the above copyright notice, this list of
conditions and the following disclaimer.
2. Any modifications must be clearly marked as such.
3. Original authors' names are not deleted.
4. The authors' names are not used to endorse or promote products
derived from this software without specific prior written
permission.

CARNEGIE MELLON UNIVERSITY AND THE CONTRIBUTORS TO THIS WORK
DISCLAIM ALL WARRANTIES WITH REGARD TO THIS SOFTWARE, INCLUDING
ALL IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS, IN NO EVENT
SHALL CARNEGIE MELLON UNIVERSITY NOR THE CONTRIBUTORS BE LIABLE
FOR ANY SPECIAL, INDIRECT OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN
AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION,
ARISING OUT OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF
THIS SOFTWARE.
```

**The TMS5100's tables**, in `source/spell/chiptables.py`, and the models of the chip in `source/spell/voice/chip.c` and `source/say/voice/chip.c`, come from [MAME](https://github.com/mamedev/mame). They are copyright Frank Palazzolo, Couriersud and Jonathan Gevaryahu, under the 3-clause BSD licence:

```
Redistribution and use in source and binary forms, with or without modification, are permitted provided that the following conditions are met:
1. Redistributions of source code must retain the above copyright notice, this list of conditions and the following disclaimer.
2. Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the following disclaimer in the documentation and/or other materials provided with the distribution.
3. Neither the name of the copyright holder nor the names of its contributors may be used to endorse or promote products derived from this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

**A few bytes of the ZX Spectrum ROM**, about 100 of them, are in `ripper/games.py` and `ripper/chronos.py`. The old music players used them as random numbers for their drums. Amstrad have kindly given their permission for the redistribution of their copyrighted material but retain that copyright.

**The scores** of Für Elise, the Toccata, The Entertainer and the Prelude in C, in `source/classics/scores`, are from the [Mutopia Project](https://www.mutopiaproject.org), and were placed in the public domain (CC0) by the people who typeset them: Stelios Samelis, Chris Sawer, Tobias Erbsland and one who is anonymous. The Blue Danube was arranged for this project, and that arrangement is public domain too.

## Not included

`emulator/setup.sh` downloads these, and they keep their own licences:

- [MicroBeast firmware](https://github.com/atoone/MicroBeast) by Andrew Toone, MIT
- [BeastEm](https://github.com/atoone/BeastEm) by Andrew Toone, zlib licence. Its display, clock and I2C code is used
- `z80.h` and `z80pio.h` by Andre Weissflog, zlib licence, which come with BeastEm

## A note on tunes

The tunes included are our own, or by composers who died long enough ago for their music to belong to everyone. Music from old games belongs to its composers and publishers, so please don't add it here. The [ripper](ripper/README.md) makes tunes from tapes you already have, and contains none of the music itself.
