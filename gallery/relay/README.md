# Relay

Twenty studios pass a melody from one to the next. Each has two bars to play it on an instrument made with the same language as the picture. Each also performs a single D. Listen for the two high taps under the first moon. They belong to the beetle that appears eighteen seconds in.

At 80 beats per minute a beat lasts exactly 18 frames. Two bars of four beats fill an entire six-second film. Every change of soloist is a cut. The sound of one world can arrive before its picture and ring across the cut into the next.

| Time | Language | Instrument | Listen for |
| --- | --- | --- | --- |
| 0:00 | [Metal](metal/) | Bowed glass | The weight of the moon |
| 0:06 | [PostScript](postscript/) | Limestone flute | A breath cut short by the shadow |
| 0:12 | [C](c/) | Plucked skin | An eyelid closing across the lens |
| 0:18 | [Swift](swift/) | Enamel keys | The joints of a metal beetle |
| 0:24 | [Kotlin](kotlin/) | Celesta | Paper turning into wings |
| 0:30 | [Python](python/) | Water globes | Two drops with different masses |
| 0:36 | [OpenCL](opencl/) | Glass marimba | Bubbles bursting around a slice of fruit |
| 0:42 | [Lua](lua/) | Underwater reed | Suckers letting go of stone |
| 0:48 | [Ruby](ruby/) | Paired lute | A tremolo at the top of a leap |
| 0:54 | [Fortran](fortran/) | Bowed strings | The surf taking over from the cellos |
| 1:00 | [JavaScript](javascript/) | Electric piano | Tyres throwing up rainwater |
| 1:06 | [Perl](perl/) | Ocarina | A tear becoming a waterfall |
| 1:12 | [Go](go/) | Temple bowl | Birds and fluttering flags |
| 1:18 | [Objective-C](objc/) | Silk zither | A bend on a plucked string |
| 1:24 | [Java](java/) | Pipes | The rigging pulling taut |
| 1:30 | [ARM64 assembly](arm64/) | Wooden bars | A hoofbeat that crosses the cut |
| 1:36 | [TypeScript](typescript/) | Festival fiddle | Four fireworks and their echoes |
| 1:42 | [C++](cpp/) | Guitar | A planted heel and a turning skirt |
| 1:48 | [R](r/) | Harp | A ripple travelling across the feathers |
| 1:54 | [GLSL](glsl/) | Organ | F becoming F sharp as the gate opens |

## Build the music

From the directory containing `relay/`, run

```sh
python3 -B relay/players.py --repeat
python3 -B relay/mix.py
```

The first command invokes all twenty performers in sequence, checks the format and levels, and takes a second recording of each part. Omit `--repeat` for a single performance. The second command creates `build/Relay.wav`, two minutes of stereo sound at 48 kHz, 24 bits per sample. Its companion `build/Relay.json` records the files, levels and every note of the accompaniment. No picture files or recordings are required.

To hear just the orchestra, run `python3 -B relay/mix.py --layer orchestra` after building the players. Use `--layer music` for the soloists or `--layer world` for the sounds of the action. Each writes a separate file. For a short experiment, run

```sh
python3 -B relay/players.py metal postscript c
python3 -B relay/mix.py --first 3
```

This produces an eighteen-second sketch. A partial orchestra only uses the notes of the selected instruments, so some voices will be missing.

## How it works

[`parts.json`](parts.json) gives each soloist the picture ID, two chords, a sequence of beat and pitch pairs and an interpretation. The players make the attacks, phrasing, ornaments and dynamics. Each folder includes its own notes on synthesis. Each `play` command accepts a single argument and writes eight seconds of headerless stereo PCM, signed 16-bit little-endian, at 48 kHz.

* `music` plays the lead part. The picture starts at 0.75 seconds and ends at 6.75.
* `world` uses the same timing for the action, weather and room sounds.
* `note` plays one D4, about 293.66 Hz, starting at 0.02 seconds.

[`score.py`](score.py) borrows the isolated D from each player to make a shared orchestra. [`mix.py`](mix.py) changes its pitch by resampling, places the players across a stereo stage, balances the action against the music and synthesises the reflections of a common room. The only audio inputs are the sixty performances. [`cut.json`](cut.json) keeps the twenty pictures in the same order as the music.

## Tools

This edition targets an Apple silicon Mac. It uses Python 3 with NumPy, Apple command line tools including Clang and Swift, GNU Fortran, Go, a JDK, the Kotlin compiler and standard library, Ghostscript, Lua, Node.js with native TypeScript support, Perl, Ruby and R. The shader hosts also need access to Metal, OpenGL and OpenCL. Look in each player's README for the local compiler settings. The Go launcher accepts `GO` pointing to the compiler. Set `KOTLIN_LIB` to the Gradle library directory with the Kotlin compiler and standard library. Use `JAVA` to override the Java executable.

The instruments are original acoustic and electronic approximations. No samples, instrument plug-ins, MIDI files or external sound libraries are used. Small numerical differences are possible on other machines.
