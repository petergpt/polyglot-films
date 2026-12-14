# A Hundred Eyes · R

Run from this directory with Rscript installed.

```sh
mkdir -p .work
./play music > .work/music.pcm
./play world > .work/world.pcm
./play note > .work/note.pcm
```

Each stream contains eight seconds of raw 48 kHz stereo PCM with signed 16-bit little-endian samples, left first. The shell selects the mode and forwards bytes. R synthesizes every sample using base arithmetic and the standard stats package. Each run seeds its own noise and needs no picture files or saved sounds.

**Harp.** The strings bend slightly under tension. The model sums their partials, the two directions of vibration, a fingertip release and the resonances of a wooden soundboard. The plucking point approaches the bridge as the peacock opens its train, then moves away for the softer final A. The isolated D4 starts 20 ms into the note stream at 293.664768 Hz and decays freely.

**Picture cues.** Times below are in seconds from picture frame zero, 0.75 s into the music and world streams.

| Time | Gesture |
|---|---|
| 0, 1.125, 1.5, 2.625 | A4, C5, G5, A5 over Fmaj9 |
| 3, 4.125, 4.5, 5.25 | G5, E5, D5, A4 over A7sus4 |
| 0.02–0.50 | A distant bird calls from the left of the canopy. |
| 0.14–4.84 | The six ranks spread. Individual shafts scrape and spring free as the air displaced by the whole train swells around 2.1 s. |
| 2.92–5.96 | The 159 plumes share the animation's seeded positions. Each quill rustles as its travelling ripple crosses zero. |
| 3.59–5.91 | A brighter rattle follows the moving stripe of light, crossing centre at 4.75 s. A second canopy call answers from the right at 4.97 s. |
