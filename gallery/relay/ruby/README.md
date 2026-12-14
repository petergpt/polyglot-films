# The Gilded Sea

Ruby plays a small double-strung lute over the three leaps in the mosaic. Run these commands in this directory. Each writes eight seconds of signed little-endian stereo PCM, 48 kHz and 16 bits, with no header.

```sh
mkdir -p .work
./play music > .work/music.pcm
./play world > .work/world.pcm
./play note > .work/note.pcm
```

The executable and all synthesis are Ruby, tested with Ruby 2.6.10. No build, samples, picture files or generated caches are needed. `engine.rb` provides fixed-seed noise, equal-power placement, a DC blocker, smooth file edges and peak scaling.

## Instrument

`lute.rb` gives each string a delay line with a fractional tuning filter and treble loss at each reflection. The pick crosses the pair in opposite directions on alternate strokes. The impulse, its slight scrape, the bridge force and ten short wooden resonances are synthesised separately. Tremolo accelerates towards the first crest, thins out, then returns with the second dolphin.

The bars follow B♭maj9 and Csus2 at 80 BPM. Times below are seconds from picture start. Add 0.750 for the position in either stem.

| Seconds | 0 | 1.125 | 1.500 | 2.625 | 3.000 | 3.750 | 4.875 |
|---|---|---|---|---|---|---|---|
| Pitch | B♭3 | F4 | C5 | D5 | G4 | D5 | C5 |

The isolated note starts at 0.020 seconds and decays freely. Its two strings straddle D4 at 293.664768 Hz.

## World

`world.rb` follows the horizontal travel and relative scale of the three animals. One thousand short, inharmonic stone strikes travel with them. Near a crest, the pitches gather around a whistle. Filtered surf, collapsing air cavities and rising bubble tones distinguish the water from the hard stone.

| Picture time | Sound |
|---|---|
| 0.01–0.97 s | Water thrown up at the left, followed by the first tail clearing the waves |
| 1.33–2.14 s | The leading dolphin calls and gives a short answer as it passes the sun |
| 2.30 s | The second animal appears at the left behind the near waves |
| 4.10 s | The leader lands beyond the right edge |
| 4.38–4.84 s | A smaller call rises across the second arc |
| 4.88–5.76 s | The distant animal surfaces, with a last call at 5.37 s and a final trail of spray at the right |

These are imagined voices for a moving mosaic. The conductor supplies the harmony and shared room sound.
