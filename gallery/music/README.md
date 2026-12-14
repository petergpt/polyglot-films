# Glasshouse

An original stereo score for the Polyglot showreel. The piece lasts eighty seconds. A bar is two seconds, so a quarter note at 120 beats per minute lasts exactly twelve frames at 24 fps.

The first notes on the felt keys are D, E, A and F. They return with more space around them at the ice fracture, forty seconds in. Glass enters above the ascending line in the second half. The last return of the little figure lands on F sharp as the lantern rises.

## Make the soundtrack

Run the following from the gallery folder with Clang++, FFmpeg and Python 3 available.

```sh
./music/build
./music/build music/cut.json score Instruments
./music/build music/cut.json effects Effects
```

The first command writes the complete mix to `build/Glasshouse.wav`. The others print the instrumental track and the foreground sounds separately. Each is a 48 kHz, 24-bit stereo WAV. Each passes through its own room and output stage, so summing these two auditions will differ slightly from the mix. The build also writes a loudness log. The final film uses 3.5 dB of additional gain and 320 kb/s AAC. That mix is identical in the two movies.

## Change a sound

- In `Glasshouse.cpp`, `keys` excites two slightly detuned banks of stretched harmonics. `pane` strikes a glass bar with upper modes that die away faster than the note itself. Five subtly different players share each voice in `bowed`.
- `score` contains the pulse, chords, four-note theme and closing cadence. `lights` carries the higher line. The chord table uses MIDI note numbers only as pitch names.
- `Foley.hpp` builds the wingbeats, rail joints, hammer blow, cracking ice and paper rustle from shaped noise, resonances and changes in pressure. `apply` chooses sounds by film key and source frame. Changing a cut moves the associated sounds.
- `mix` feeds early reflections into eight delay lines. A rotating delay tap softens the metallic ringing of a fixed echo. The output stage attenuates the room just before the ice breaks.
- `events.py` converts the edit into frame numbers. Each row in `cut.json` contains the film key, the first source frame and the frame count. Numbering starts at zero. Run `python3 -B tools/edl.py` to see the sequence in seconds.

No audio recordings, sample libraries, impulse responses, synthesiser presets or external scores are needed.
