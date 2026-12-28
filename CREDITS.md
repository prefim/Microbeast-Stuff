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

**A few bytes of the ZX Spectrum ROM**, about 100 of them, are in `ripper/games.py` and `ripper/chronos.py`. The old music players used them as random numbers for their drums. Amstrad have kindly given their permission for the redistribution of their copyrighted material but retain that copyright.

## Not included

`emulator/setup.sh` downloads these, and they keep their own licences:

- [MicroBeast firmware](https://github.com/atoone/MicroBeast) by Andrew Toone, MIT
- [BeastEm](https://github.com/atoone/BeastEm) by Andrew Toone, zlib licence. Its display, clock and I2C code is used
- `z80.h` and `z80pio.h` by Andre Weissflog, zlib licence, which come with BeastEm

## A note on tunes

The only tune included is our own. Music from old games belongs to its composers and publishers, so please don't add it here. The [ripper](ripper/README.md) makes tunes from tapes you already have, and contains none of the music itself.
