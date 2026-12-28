# Technical notes

For anyone writing programs for the MicroBeast, or changing these ones. The best source on the machine is its own [firmware and wiki](https://github.com/atoone/MicroBeast).

## The machine

- Z80 at 8MHz, CP/M 2.2, 24 character 14 segment LED display, own keyboard, 1 bit speaker
- 16C550 serial chip at port 20H. Status is 25H: bit 0 received, bit 5 ready to send. It holds 16 characters, and there is no software buffer behind it
- Speed: divisor 6 = 19200, 3 = 38400, 2 = 57600, 1 = 115200. The BIOS sets 19200 only at a cold start
- Firmware 1.6 to 1.8: BIOS at EA00, BDOS entry DC06, CCP at D400
- A: is ROM and B: is RAM
- The speaker is bit 3 of port 24H. Keep the other bits as they were: they belong to the serial port
- The keyboard is read at port 0, with the row on the top half of the address: `MVI A,row` then `IN 0`. A pressed key reads as 0
- Fixed BIOS calls in 1.6 and later: FDFA version, FDF7 play a note (D octave 2-6, E 0-11, C tenths), FDD6 write an LED character (HL segments, A column), FDD3 LED brightness

## Traps

- `STAT CON:=BAT:` locks PuTTY out. With no character waiting, the BIOS waits on the MicroBeast's keyboard. Use `TTY:`
- Normal console output also goes to the LEDs, which is slow and shows colour codes as rubbish. `source/common/BEASTIO.INC` goes straight to the serial chip and accepts both keyboards
- Setting the IOBYTE to 42H sends BIOS output to the LEDs only
- After writing to the LEDs directly, print 24 stars and then 24 spaces with the IOBYTE at 42H, so the BIOS catches up
- Installing GET takes two pastes because DOWNLOAD searches the directory and creates the file after the colon. On a drive with files on it, that takes long enough to lose characters
- RC2014 programs that read buttons on port 0 will read the keyboard instead
- The speaker is tiny. Keep tunes above about 200Hz. Moving a low tune up an octave works well

- The arrow keys on the MicroBeast's keyboard changed in firmware 1.8. Up, down, right, left are 81H, 82H, 83H, 84H. Before that, up, down, left, right were 80H, 81H, 82H, 83H. Firmware 1.7 says it is 1.8, so BEASTIO.INC looks for the timer routine at FDBB instead
- In firmware 1.6 the keyboard interrupt puts the normal memory pages back. If you page something else into 4000H to BFFFH, turn interrupts off while you use it

## Building

`python source/build.py` builds everything and compares it with `com`. Add `--install` to update `com`, `paste` and `asm`.

`tools/asm80.py` is a small 8080 assembler. Z80 instructions are written as `DB`. The `beastify` function in `build.py` turns an RC2014 source into a MicroBeast one by swapping the console routines.

VOID80 is written in a small language of its own: `game.src` is the game, `comp.py` the compiler and `rt.asm` the 3D and drawing code. `mb_patch.py` and `mb_sound.asm` add the MicroBeast's sound and LED dials.

## Testing without the machine

On Linux, with git, g++, Python 3 and Pillow:

```
sh emulator/setup.sh        # fetches the firmware and builds the emulator
python emulator/test.py     # installs every paste file on three firmware versions
python emulator/film.py     # makes the pictures. Also needs ffmpeg
```

`cpm.py` has the helpers: boot, paste, read the disk, look at a program's variables by name. `term.py` draws the PuTTY screen and the LEDs, using the DejaVu Sans Mono font.

## How BIGBEAST keeps time

- At 115200 baud a character takes 86.8 microseconds, or 694 clocks. PUTC works out one sample of sound per character, so the music never drifts. To wait, it sends zeros, which PuTTY ignores
- PUTC uses about 200 clocks. The state of the sound is kept in the second register set, IX and IYL. Interrupts stay off throughout
- The LED chips are fed one bit at a time while the serial chip is busy. The BIOS call for an LED takes about 0.7 milliseconds, which would click

## Sound in VOID80

- One short effect per frame, played after the screen has been sent. The most important one wins
- The rumble of an explosion is made while waiting for the serial chip, so it costs almost no speed

## ROADHOG

- The main loop makes one sample of sound and sends one bit to the LED chips, over and over. That gives about 44 frames a second. The game runs once per frame, with interrupts off and keys read straight from the matrix
- The three rows of each LED character are the lanes. SEGS and CARS hold the shapes, and NEWCOL makes the traffic

## SPELLBEAST

- The TMS5100 makes 8000 samples a second, each needing about 20 multiplications. A Z80 at 8MHz has only 1000 clocks for each sample, so every multiplication is a look up: 128 tables of 256 bytes hold A x B / 128. One filter stage takes about 57 clocks
- The sums are done in 8 bits, where the chip used 14. Each word has a loudness gain, chosen so that nothing overflows
- It takes about 1.1 seconds to work out one second of speech. Each piece is worked out first, then played. Letters are kept once made, and are got ready while it waits for keys
- Playing sends 25 one-bit pulses for each sample, by adding the sample to a running total and sending the carry
- Loudness 2 to 4 boost the sound and flatten the peaks. Loudness 4 also favours high tones, which the small speaker does best
- Memory: pages 36H and 37H hold the multiplication tables, 38H and 39H the words being said, and 3AH to 3FH the letters. RAM above the B: drive is free on a standard machine

**To change the words** you need Linux, git, gcc, make, and Python with numpy and scipy:

1. Edit `source/spell/words.py`. Each level must have 20 words of up to 16 letters
2. Run `sh source/spell/voice/setup.sh` once. It fetches Flite, which does the talking
3. Run `python source/spell/voice/voice.py`, which makes `voice.txt`
4. Run `python source/build.py --install`

There is about 5K free for longer words. The build stops with an error if the speech reaches 8000H.

## JUKEBOX and its tune files

JUKEBOX lists up to 16 `.BT` files from the current drive, or from B: if there are none there. A tune file brings its own player, and is loaded at 1000H:

| Address | |
|---|---|
| 1000H | The letters `BT1` |
| 1003H | A jump to the player |
| 1006H | 24 characters for the LEDs, then two zeros |
| 1020H | Up to 60 characters for the screen, ending in a zero |
| after that | The player and its music. It must all fit below B000H |

- The player should call 103H often. Z means stop. It changes only A
- To stop, put port 24H back as it was, restore any memory paging, and return with interrupts off
- `header()` in `source/jukebox/head.py` makes the start of a tune file, and `asm/BIGBEAST-BT.ASM` is a complete example
