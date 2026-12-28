# MicroBeast Stuff

Games, demos and tools for the [Feersum MicroBeast](https://github.com/atoone/MicroBeast), a Z80 computer you build from a kit. It runs CP/M 2.2 and has its own keyboard, a 24 character LED display and a tiny one-bit speaker. These programs use all of them, usually with PuTTY for a colour screen.

![BIGBEAST](images/bigbeast.gif)

| | What it is | Paste this | Type this |
|---|---|---|---|
| [**BIGBEAST**](#bigbeast) | The MicroBeast megademo, with music and drums | `BIGBEAST.txt` | `BIGBEAST` |
| [**SPELLBEAST**](#spellbeast) | A talking spelling toy. The Z80 makes the voice itself. No PC needed | `SPELL.txt` | `SPELL` |
| [**CHESS**](#chess) | Plays chess at five levels, or plays itself | `CHESS.txt` | `CHESS` |
| [**SAY**](#say) | Speaks anything you type, or reads a file aloud | `SAY.txt` | `SAY` |
| [**CLOCK**](#clock) | A talking clock with chimes and an alarm | `CLOCK.txt` | `CLOCK` |
| [**COPYBEAST**](#copybeast) | A memory game with lights and notes. No PC needed | `COPY.txt` | `COPY` |
| [**PIANO**](#piano) | The LED display becomes a piano and plays along. No PC needed | `PIANO.txt` | `PIANO` |
| [**ROADHOG**](#roadhog) | A racing game on the LED display. No PC needed | `ROADHOG.txt` | `ROADHOG` |
| [**VOID80**](#void80) | Solid 3D space trading and combat | `VOID80.txt` | `VOID80` |
| [**DEEP80**](#deep80) | A torchlit dungeon roguelike | `DEEP80.txt` | `DEEP80` |
| [**DROP80**](#drop80) | Falling blocks | `DROP80.txt` | `DROP80` |
| [**JUKEBOX**](#jukebox) | Plays beeper tunes from the disk, with six included | `JUKEBOX.txt` and the `-BT.txt` files | `JUKEBOX` |
| [**BEASTIE**](#beastie) | LEDs, sound and colour in one small demo | `BEASTIE.txt` | `BEASTIE` |
| **MEGA80** | The RC2014 megademo that BIGBEAST grew from | `MEGA80.txt` | `MEGA80` |
| [**GET**](#get) | Receives files pasted into PuTTY, and checks them | See [Installing](#installing) | `GET` |
| [**BAUD**](#baud) | Changes the serial speed | `BAUD.txt` | `BAUD` |

In all the pictures here, the red strip at the bottom is the MicroBeast's own LED display.

## What you need

- A MicroBeast with firmware 1.6 or later
- **PuTTY** on your MicroBeast's COM port: 19200 baud, 8 data bits, no parity, 1 stop bit, **no flow control**. Set it to UTF-8 (Window > Translation) and an 80x24 window

## Installing

You only do steps 1 to 5 once.

1. On the MicroBeast's keyboard choose **Launch CP/M**. At `A>` type `STAT CON:=TTY:` and press Enter. The `=` is Ctrl+O. Now you can type in PuTTY.
2. In PuTTY, type `B:` and press Enter.
3. Open `paste/1-GET-FIRST.txt`, copy all of it and right-click in PuTTY to paste. Nothing much seems to happen. Wait about 3 seconds.
4. Copy and paste all of `paste/2-GET-SECOND.txt`. It ends with OK. If it stops short, type `>>`, then press 0 until you see an error, and go back to step 3.
5. Type `GET`. At Ready, paste any other file from the `paste` folder. Wait for Saved, then paste the next. Esc finishes.
6. **Type `A:WRITE` and answer Y.** Drive B: is only RAM, so this saves it to flash. It replaces any disk you saved there before.

Drive B: always powers up empty, and `A:RESTORE` brings your saved copy back. With firmware 1.7 or later, `A:SETOPTS` makes that automatic: press a key, then Y N Y Y. It will also start CP/M and turn on PuTTY typing for you.

After adding files, run `A:WRITE` again.

**They won't all fit at once.** Drive B: holds 246K and everything here comes to 306K. Leave out MEGA80, and a few others that you use least. `ERA NAME.COM` makes room by deleting a file.

---

## BIGBEAST

Six scenes: title, tunnel, plasma, fire, waterfall and a spinning crystal, with a three-part tune on the speaker and effects on the LEDs. The first five pictures are each drawn once, then brought to life by changing only PuTTY's 16 palette colours.

The serial port keeps time for the music. Every character sent down the wire is one sample of sound, so nothing is ever allowed to stop. That needs **115200 baud**, so run `BAUD` first.

| Key | Action |
|---|---|
| Space | Next scene |
| + / - | Faster / slower |
| R | Reverse |
| V | Sound on or off |
| Q | Quit |

Space and Q also work on the MicroBeast's keyboard.

## SPELLBEAST

![SPELLBEAST](images/spellbeast.gif)

Your MicroBeast can talk. [Hear it](sounds/spellbeast.wav) (recorded from the emulator).

This is in the spirit of the talking spelling toys of 1978. They had a special speech chip, the TMS5100, which modelled a human throat: a buzz or a hiss going through ten filters, 8,000 times a second. Here the Z80 does those sums itself, in very nearly real time, from speech in the chip's own data format. There are 84 seconds of it in 17K.

| Key | Game |
|---|---|
| 1 | **Spell:** it says ten words, and you type them. Two tries each |
| 2 | **Say:** it shows a word, waits for you to say it, then says it |
| 3 | **Guess:** find the mystery word, with seven wrong guesses allowed |
| 4 | **Talk:** press letters and numbers to hear them |
| V | Loudness, from 1 (cleanest) to 4 (loudest), which is where it starts |
| Q | Quit, from the menu |

There are 80 words over four levels, from CAT to CHRYSANTHEMUM. Enter checks a word, Backspace rubs out, Up says it again, and Down or Esc goes back to the menu. All the keys work on the MicroBeast's keyboard or in PuTTY, and it is happy at any speed.

You can [teach it other words](docs/TECHNICAL.md#spellbeast).

## CHESS

![CHESS](images/chess.gif)

Type the two squares, such as `e2e4`, in PuTTY or on the MicroBeast's keyboard. The LEDs show its move on the left and yours on the right, so you can also play on a real board with no PC. It knows castling, en passant, promotion and draws, and a few openings so that games differ.

| Key | Action |
|---|---|
| 0 | No players: it plays itself, one game after another. Any other key takes over |
| L | Level, from 1 to 5 |
| U / S | Take back a move / swap sides |
| N | New game |
| M | Stop thinking and move now |
| V | Sound on or off |
| Q | Quit |

Levels 1 and 2 take a few seconds, 3 about 10 seconds, 4 about 30, and 5 can take nearly two minutes. It starts at 3.

## SAY

![SAY](images/say.png)

SPELLBEAST can only say the words it was given. SAY can say anything. [Hear it](sounds/say.wav) (recorded from the emulator).

```
SAY HELLO WORLD
SAY @README.TXT
SAY
```

The second one reads a text file aloud, a sentence at a time. The third asks for things to say. Any key stops it talking. It understands numbers, years, money, `21st`, `CP/M` and file names.

At the `Say>` prompt, Enter on its own repeats the last thing and Q quits. You can change the voice too:

| Type | |
|---|---|
| /H /L /R /N | High, low, robot, normal |
| /F /S /M | Fast, slow, medium |
| /1 to /4 | Loudness. 3 is the clearest, 4 the loudest |

It thinks before each sentence, for a little longer than the sentence takes to say. It will get some words wrong, but you can [teach it better](docs/TECHNICAL.md#say).

## CLOCK

![CLOCK](images/clock.png)

Shows the date and time from the MicroBeast's own clock chip, chimes on the hour and says the time. [Hear it](sounds/clock.wav) (recorded from the emulator).

| Key | Action |
|---|---|
| D | Say the date |
| S | Set the time: four digits, such as 1742 |
| A | Set the alarm, or Enter for none |
| C | Chimes on or off. They are silent from 11 at night to 8 in the morning |
| Q | Quit |
| Any other key | Say the time |

It can't change the date.

## COPYBEAST

![COPYBEAST](images/copybeast.gif)

Watch and listen, then repeat the pattern with keys 1 to 4. It gets longer and faster. You have six seconds for each key. It's quickest to play straight from the LEDs, on the MicroBeast's own keyboard. Q quits.

## PIANO

![PIANO](images/piano.gif)

Plays the Blue Danube, louder than JUKEBOX does, while the keys light up on the LED display. Each character is one white key, its lower left stroke, and the black key next to it, its upper middle stroke. Press 1 to play. Any key stops the tune, and Q quits from the menu.

If you have a tape of Jet Set Willy, you can [make a version](ripper/README.md#jet-set-willy-on-the-piano) that plays both tunes from the game.

## ROADHOG

![ROADHOG](images/roadhog.gif)

Stand the MicroBeast **on its side, right hand end up**. The LED display becomes a three lane road, coming towards you from the top. It gets faster and faster, and the engine note climbs with it. The longer you last, the higher your score.

| Key on the MicroBeast | Action |
|---|---|
| Up | Steer left, and start |
| Down | Steer right, and start |
| Q | Quit |

Flashing things are bonuses. Everything else is traffic.

## VOID80

![VOID80](images/void80.gif)

Trade between twelve star systems, fight off pirates, upgrade your ship and find out why the lamp at the end of the chart went dark. The ships are solid, shaded 3D, calculated live by the Z80. It is best at 115200 baud.

This version adds zaps and explosions, and flight dials on the LEDs: **S**hield, **E**nergy, **L**aser heat, **K**ills and **M**issiles. A blinking S means a pirate has you in its sights.

| Key | Action |
|---|---|
| Arrows or WASD | Roll, dive and climb. Up dives, like a flight stick |
| Z / X | Rudder, for fine aiming |
| + / - | Speed |
| Space | Fire lasers. Watch the heat |
| M | Homing missile |
| G, then H | Choose a star, then jump to it |
| F | Skip ahead when nobody is near |
| C | Docking computer, if you have bought one |
| V | Sound on or off |
| P / Q | Pause / quit |

**To dock:** the station turns its yellow bay towards you. Slow to half speed or less and fly straight in.

**To save:** choose Save Code while docked and note the 12 characters. Press C on the title screen to carry on from there.

**Getting started:** buy grain at Arden and sell it at Brack. There is a flying lesson on the docked screen.

## DEEP80

![DEEP80](images/deep80.gif)

The lost EPROM is on level 8. Go and get it. The dungeon is new every time, and you only see what your torch reaches.

| Key | Action |
|---|---|
| Arrows or hjkl | Move and attack |
| y u b n | Move diagonally |
| > | Go down stairs |
| p / r | Drink a potion / read a scroll |
| . or Space | Rest a turn |
| ? / X | Help / give up |

Letter keys are lower case, apart from X.

## DROP80

![DROP80](images/drop80.gif)

| Key | Action |
|---|---|
| Left / right, or A / D | Move |
| Up, or W | Turn |
| Down, or S | Move down |
| Space | Drop |
| P / Q | Pause / quit |

## JUKEBOX

![JUKEBOX](images/jukebox.png)

Finds every tune (`.BT` file) on the disk and lists up to 16 of them, on the screen and on the LEDs. It works at any speed, and with no PC at all.

| Key, on either keyboard | Action |
|---|---|
| Up / Down | Choose a tune |
| Enter | Play it. Any key stops it |
| Q | Quit |

Six tunes are included. [Hear the Blue Danube](sounds/danube.wav) (recorded from the emulator).

| Paste this | Tune |
|---|---|
| `BIGBEAST-BT.txt` | The BIGBEAST megademo tune |
| `DANUBE-BT.txt` | The Blue Danube, by Johann Strauss |
| `ELISE-BT.txt` | Für Elise, by Beethoven |
| `PRELUDE-BT.txt` | Prelude in C, by J S Bach |
| `RAGTIME-BT.txt` | The Entertainer, by Scott Joplin |
| `TOCCATA-BT.txt` | Toccata in D minor, by J S Bach |

The classical ones were arranged for five voices from public domain scores, and you can [add more](docs/TECHNICAL.md#classical-tunes). Music from old games isn't included, because it isn't ours to share, but if you have the tape files you can **[rip your own](ripper/README.md)**:

```
python ripper/rip.py AGENTX.TAP
```

That knows the tunes from these tapes:

- `CHRON.TAP` (Chronos)
- `AGENTX.TAP` (Agent X)
- `Agent_X_2.tzx` (Agent X II)
- `Future_Games_-_Side_1.tzx` (Future Games, side 1)
- `TRANTOR.TAP` (Trantor: The Last Stormtrooper)
- `STNSTEEL.TAP` (Stainless Steel)

Each tune file brings its own player, so any style of beeper music can be added. The format is in the [technical notes](docs/TECHNICAL.md#jukebox-and-its-tune-files).

## BEASTIE

![BEASTIE](images/beastie.gif)

A small demo to show what the hardware can do. Space changes the LED effect and Q quits. Happy at 19200 baud.

---

## GET

`DOWNLOAD.COM` can lose characters when you paste a long file, because the MicroBeast's serial chip only holds 16 of them. GET takes the whole file into memory first, checks it, and only then saves it. If anything was lost it says so, and you paste again. A line spins in PuTTY and on the LEDs while it reads.

To send your own programs, turn them into text on your PC and paste the result into GET:

```
python tools/beastpack.py MYPROG.COM
```

## BAUD

`BAUD` on its own switches between 19200 and 115200. `BAUD 38400` and `BAUD 57600` give the speeds in between.

Change PuTTY to match (Change Settings > Serial > Speed), then press Enter. If you don't, it goes back by itself after about 40 seconds. A reset always returns to 19200. If GET ever reports lost characters at 115200, use 38400 for pasting.

---

## What's in here

| Folder | |
|---|---|
| `paste` | Text files to paste into GET |
| `com` | The same programs as ordinary CP/M files |
| `asm` | Each program as one complete 8080/Z80 assembler listing |
| `source` | What the listings are built from. `python source/build.py` rebuilds everything and needs only Python 3 |
| `tools` | The assembler, and the packer for GET |
| `ripper` | [Makes JUKEBOX tunes](ripper/README.md) from your own ZX Spectrum tapes |
| `emulator` | Runs the real MicroBeast firmware without a window, for testing and for making the pictures |
| `sounds` | What the talking programs and a tune sound like |
| `docs` | [How it all works](docs/TECHNICAL.md), and the traps to avoid |

Every file has been installed and checked on emulated machines with firmware 1.6, 1.7 and 1.8, and most of them have been run on a real, hand-built MicroBeast.

Got an RC2014 as well? The originals of VOID80, DEEP80 and MEGA80 are at [RC2014-Stuff](https://github.com/prefim/RC2014-Stuff).

## Credits

Designed and tested by Mat Recardo on a hand-built MicroBeast. Code written with Claude, by Anthropic.

Thanks to Andrew Toone of Feersum Technology for the MicroBeast itself, and for publishing its firmware, which made all this possible. The LED font comes from there. See [CREDITS.md](CREDITS.md).

## Licence

[MIT](LICENSE). Do what you like with it, but keep the notice.
