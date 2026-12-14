# Swift 01 · Enamel scarab

Run these commands in this folder on macOS with the Swift compiler installed.

```sh
mkdir -p .work
./play music > .work/music.pcm
./play world > .work/world.pcm
./play note  > .work/note.pcm
```

Each call sends 384,000 stereo frames to stdout as headerless 48 kHz signed 16-bit little-endian PCM, left channel first. The shell launcher builds under `.work` as needed. `Enamel.swift` synthesizes every sample from damped oscillators and filtered, seeded noise. It requires no film files, audio assets, or plug-ins.

The **music** starts at sample 36,000 and spans two bars at 80 BPM. A hard enamel cap clicks against a spring-metal tongue. An out-of-tune pair of support modes slowly trades energy with the tongue as higher bending modes fade. Harder blows brighten the climb from G4 through B♭4, D5 and F5 to A5. The second bar descends through G5 and D5 to a softly struck C5. The **note** is a free-decaying D4 at 293.664768 Hz, struck 20 ms into the file.

The **world** imagines the brooch as a clockwork mechanism. Times below start at picture frame zero, 0.75 s into the stem.

| Picture time | Cue |
| --- | --- |
| 0.14 and 0.27 s | Two tiny feeler clicks |
| 0.65–0.76 s | Spring tension and paired catches |
| 0.72–4.35 s | Fifteen escapement teeth follow the easing of the blue covers |
| 1.97–5.30 s | Each gold wing opens with thirteen small foil creases. The stereo field follows their spread. |
| 2.09 and 4.71 s | Brief pitched glints on the two rubies |
| 3.40–5.60 s | Rising body, moving air, and the last joint and wing stops |

The mechanism and sparkle sounds are artistic interpretations. Only the principal line is scored here. Harmony, room sound and final balance belong to the ensemble mix.
