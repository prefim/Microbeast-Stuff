# Technical notes

For anyone writing programs for the MicroBeast, or changing these ones. The best source on the machine is its own [firmware and wiki](https://github.com/atoone/MicroBeast).

## The machine

- Z80 at 8MHz, CP/M 2.2, 24 character 14 segment LED display, own keyboard, 1 bit speaker
- 16C550 serial chip at port 20H. Status is 25H: bit 0 received, bit 5 ready to send. It holds 16 characters, and there is no software buffer behind it
- Speed: divisor 6 = 19200, 3 = 38400, 2 = 57600, 1 = 115200. The BIOS sets 19200 only at a cold start
- Firmware 1.6 to 1.8: BIOS at EA00, BDOS entry DC06, CCP at D400
- A: is ROM and B: is RAM
- The speaker is bit 3 of port 24H. Keep the other bits as they were: they belong to the serial port. It is the OUT2 pin of the 16C550, which is low when the bit is 1
- The keyboard is read at port 0, with the row on the top half of the address: `MVI A,row` then `IN 0`. A pressed key reads as 0
- Fixed BIOS calls in 1.6 and later: FDFA version, FDF7 play a note (D octave 2-6, E 0-11, C tenths), FDD6 write an LED character (HL segments, A column), FDD3 LED brightness, FDD0 read the clock (HL = 7 bytes in BCD: second, minute, hour, day of the week, day, month, year)

## Traps

- `STAT CON:=BAT:` locks PuTTY out. With no character waiting, the BIOS waits on the MicroBeast's keyboard. Use `TTY:`
- Normal console output also goes to the LEDs, which is slow and shows colour codes as rubbish. `source/common/BEASTIO.INC` goes straight to the serial chip and accepts both keyboards
- Setting the IOBYTE to 42H sends BIOS output to the LEDs only
- The BIOS only redraws an LED character when it changes, so anything you wrote to the LEDs directly can stay behind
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
python emulator/test_chess.py   # checks the chess moves against known answers
python emulator/test_card.py    # checks CFDRIVE with a badly behaved card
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
- Half way through each sample it moves to the average of that one and the next. Without this, a copy of the speech an octave or two up comes out as harshness, and the MicroBeast's speaker is far better at those high tones than at speech
- The pulses must be evenly spaced. An extra delay once per sample makes silence whistle at 4kHz, so the extra work is split between neighbouring pulses, where it cancels out
- Loudness 2 to 4 boost the sound and flatten the peaks. Loudness 4 also favours high tones, which the small speaker does best
- Memory: pages 36H and 37H hold the multiplication tables, 38H and 39H the words being said, and 3AH to 3FH the letters. RAM above the B: drive is free on a standard machine. CFDRIVE uses 35H, so it isn't in the way

**To change the words** you need Linux, git, gcc, make, and Python with numpy and scipy:

1. Edit `source/spell/words.py`. Each level must have 20 words of up to 16 letters
2. Run `sh source/spell/voice/setup.sh` once. It fetches Flite, which does the talking
3. Run `python source/spell/voice/voice.py`, which makes `voice.txt`
4. Run `python source/build.py --install`

There is about 5K free for longer words. The build stops with an error if the speech reaches 8000H.

## Adding speech to a program

`source/speech` is the voice from SPELLBEAST as a library, and `source/clock` is an example that uses it. Put `@PAGES@` at 200H, `@SPEECH@` with the code, `@SPEECHVAR@` with the variables and `@SOUNDS@` at the end. Then `SAY1` says one sound and `SAYQ` says a list of them with no gaps. The code and variables must be below 4000H. `words.py` lists what it can say, and is run in the same way as SPELLBEAST's `voice.py`.

## SAY

- **Text to words:** numbers, symbols and abbreviations become words. Anything without a vowel is spelled out
- **Words to sounds:** first it looks in a list of over 500 awkward words. If the word isn't there, each letter has a tree of questions, such as "is the next letter E?", which ends in a sound. The trees were learned from 79,000 words. They take 15K
- **Sounds to speech:** it has all 1,600 pairs of 40 sounds, from the middle of one to the middle of the next, with four frames for each. That comes to 16K, because each frame is two numbers from lists of 256 filter shapes, and a loudness. The filter is SPELLBEAST's
- The pitch sinks along each phrase, lifts on the words that matter, and goes up at the end of a question

**To teach it a word,** add it to `source/say/mywords.txt`, which explains how, then run `python source/build.py --install`. That needs only Python.

`source/say/voice/make.sh` makes the voice and the trees again from scratch. The result depends a little on the texts it counts words in.

## CHESS

- The board is 128 bytes with 16 to a row, so a square AND 88H shows when a piece has moved off the edge
- It looks ahead with alpha-beta search, one move deeper each time, then follows captures until things go quiet. It looks at about 600 positions a second
- A position is judged on the pieces and how good each one's square is. Both are kept up to date as moves are made, so judging is nearly free
- Moves are tried in order: the biggest capture first, then the move that worked best in a similar place
- The LEVELS table sets how deep each level goes and how many positions it may look at. `pieces.py` holds the pictures, and `tables.py` the values of the squares

## PIANO

- Each LED has its own brightness, on page 1 of the display chips, at 16 x character + stroke. The chips are at I2C addresses A0H (left) and A6H (right). PIANO draws the keyboard once, then only changes brightnesses
- A message to the chips would interrupt the sound if it was sent all at once. So all 96 of them, a dim one and a lit one for each key, are worked out in advance as a list of steps, and every turn of the sound loop sends one step. The list is read with the stack pointer. Every turn takes the same time whether or not there is anything to send, so the LEDs can't be heard
- Volume: a voice is only as loud as its share of the time. PIANO plays two notes at once, each with two of its four voices, and the notes of a chord take turns. That is about 4.5dB louder than four separate notes

## CFDRIVE

- **Where it lives:** 409 bytes go in the spare space at the end of the BIOS. The rest is in page 35H, which is set aside for drive B: but never used, because B: ends just before the end of 34H. The page is put at 8000H only while the driver works, with interrupts off
- It changes six entries in the BIOS jump table: warm boot, home, select, track, read and write. Drives A: and B: go straight on to the old routines
- CP/M needs a table and a 256 byte map of used blocks for every drive, always in sight. There isn't room for 14, so there is one, and it is swapped with copies in page 35H when the drive changes. CP/M always selects a drive before using it, so it never notices
- The card has 512 byte sectors and CP/M 128 byte records. One sector is kept in memory. It is written out when it is full, when another is needed, after a directory change and on a warm boot
- **Waiting for the card:** after a command, wait for busy (bit 7 of the status) to go off **and** for data ready (bit 3) to come on. With the card and module used here, busy went off early anywhere from once in about 130 transfers to once in many thousand. Code that only looks at busy, as the RC2014's does, then reads or writes rubbish. CFDRIVE asks twice, and also checks the error bit, and that the card isn't still waiting for data when it should have had it all
- Before each use it checks that the driver is still there. If something has written over page 35H, you get an error instead of a crash
- The layout is the RC2014's: 8MB drives, 4K blocks, 512 directory entries, 32 sectors to a track, with one spare track on the first drive only

## Classical tunes

`source/classics/classics.py` reads [LilyPond](https://lilypond.org) scores, shares the notes between five voices and makes `.BT` files. `lily.py` understands enough of the language for the scores in that folder, and perhaps not for others. To add one, put the score in `scores` and add a line to `PIECES`. Notes go up an octave to suit the small speaker. Please only add music that is out of copyright, from a score that you may share.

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
