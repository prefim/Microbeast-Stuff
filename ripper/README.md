# Rip your own tunes

Some of the best beeper music ever written is on old ZX Spectrum tapes. It belongs to its composers and publishers, so it isn't included here. If you have the tape files, this script makes [JUKEBOX](../README.md#jukebox) tunes from them on your own PC.

It needs Python 3 and nothing else.

```
python ripper/rip.py AGENTX.TAP
```

It works on several tapes at once, and on Windows you can drag tape files onto `rip.py`. Each tune takes a few seconds. The results go in a folder called `tunes`:

- `AGENTX-BT.txt` to paste into GET, like everything else
- `AGENTX.BT`, the tune itself

Then run `JUKEBOX`. Any new tunes show up in the list by themselves.

## Tapes it knows

These are the exact files it was made and tested with:

| Tape file | Game | Music by | Length | You get |
|---|---|---|---|---|
| `CHRON.TAP` | Chronos | Tim Follin | 3 min | `CHRONOS-BT.txt` |
| `AGENTX.TAP` | Agent X | Tim Follin | 3 min | `AGENTX-BT.txt` |
| `Agent_X_2.tzx` | Agent X II | Tim Follin | 5 min | `AGENTX2-BT.txt` |
| `Future_Games_-_Side_1.tzx` | Future Games, side 1 | Tim Follin | 2 min 40 s | `FUTURE-BT.txt` |
| `TRANTOR.TAP` | Trantor: The Last Stormtrooper | David Whittaker | 3 min 15 s | `TRANTOR-BT.txt` |
| `STNSTEEL.TAP` | Stainless Steel | No credit found | 1 min 6 s | `SSTEEL-BT.txt` |

## Jet Set Willy on the piano

`JETSET.TAP` (Jet Set Willy, Software Projects, 1984) makes something different: `JSWPIANO.txt`, a version of [PIANO](../README.md#piano) that plays the title tune and the in-game tune on the LED display. Paste it into GET, then type `JSWPIANO`.

## If a tape isn't recognised

The name of your file doesn't matter, because tapes are recognised by what is inside them. Other copies of the same games should work too, as long as the game itself hasn't been compressed or changed. If one isn't recognised, compare it with these:

| Tape file | Size in bytes | SHA-1 |
|---|---|---|
| `CHRON.TAP` | 30286 | `87dcb71ca6b457a647c923483b6dd95155ea5924` |
| `AGENTX.TAP` | 73557 | `9700db4799f39fdb477abb81931896782411ce17` |
| `Agent_X_2.tzx` | 144980 | `b012043f4804d2b39f295ab4213d458035964406` |
| `Future_Games_-_Side_1.tzx` | 100080 | `f72bcf1f5197dabd3bff11cded351a47be094d22` |
| `TRANTOR.TAP` | 47841 | `6f1049e08708a15488edf7fec360238b967c7356` |
| `STNSTEEL.TAP` | 44663 | `c1d075ec3257cd76e2ea43b1a6c02d8cb9b50bf8` |
| `JETSET.TAP` | 33154 | `8f262ef399d2135c5440a1a9ea1286971f8b86a9` |

To get the SHA-1 of a file in Windows: `certutil -hashfile AGENTX.TAP SHA1`

This repository doesn't supply tape files or say where to find them. Please don't add tapes or ripped tunes to it either.

## How it works

`z80.py` is a small Spectrum: just the processor and memory, with a note of every time the speaker clicks. `games.py` runs the game's own music player on it and writes down what it asks for on every tick: the pitch and pulse width of each voice, and the clicks of each drum. The sound loop in the middle is worked out by arithmetic instead of being run, which is why five minutes of music takes about a second.

`convert.py` turns that into a list of changes, folds up the repeats, and joins it to `player.src`, a five voice player for the MicroBeast. Most voices are moved up an octave, because the MicroBeast's speaker is too small for low notes. The drums are kept click for click.

Three are done differently:

- **Chronos** has its own player translated for the MicroBeast by `chronos.py`, giving each instruction the same time as on a Spectrum. The game's own unpacker is run first
- **Stainless Steel** is a plain list of notes, so it is simply read
- **Jet Set Willy** is two plain lists of notes, read by `source/piano/build_piano.py`. In the game, each lost life changes the pitch of the in-game tune. This is the version with all your lives

To add another game you need to find its player, work out where it keeps its pitches and widths, and write a recorder in `games.py`. The three Tim Follin ones are the best examples to copy.
