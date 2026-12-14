# Rim · The Shepherd

The Metal part of Relay accompanies `metal-01`. On a Mac with the command line tools and a Metal GPU, run these commands from this directory.

```sh
mkdir -p .work
./play music > .work/music.pcm
./play world > .work/world.pcm
./play note  > .work/note.pcm
```

Each take is eight seconds of headerless signed 16-bit little-endian stereo at 48 kHz, left channel first. The script builds an Objective-C host in `.work` on demand. The host loads the shader, dispatches one GPU thread per stereo frame and writes 1,536,000 bytes. All synthesis, timing, spatial placement and quantization live in `Rim.metal`. The shader uses fixed seeds and needs no picture files or audio assets. Different GPUs may round differently.

## Bowed glass

The bow first skates across a glass rim, then catches. Friction excites a pair of close resonances and seven higher flexural modes. The two ears hear these modes from slightly different angles. The higher modes die away first when the bow lifts.

Both bars are in Dm9 at 80 BPM. Picture time starts 0.750 s into the music and world files.

| Pitch | Picture time (s) | Sample frame |
|---|---:|---:|
| D3 | 0.000 | 36000 |
| A3 | 1.125 | 90000 |
| E4 | 1.500 | 108000 |
| F4 | 2.625 | 162000 |
| D4 | 4.500 | 252000 |

The isolated note repeats the final D4 at 293.664768 Hz with a longer bow stroke. It starts at file time 0.020 s and releases at 1.520 s.

## Gravity well

An imagined sound for a silent orbit. The shader reconstructs the camera and moon trajectories to steer the pressure field and scale its strength with the moon’s apparent radius. Tiny ice fractures slide with the rings. Two stress modes converge as the moon turns at picture frame 70. The camera rolls level at frame 78. Pressure recedes as the moon crosses centre at frame 127 and rebounds as the trailing limb clears centre at frame 134. The swell reaches down to about 41 Hz.

A clean rebuild on the same Mac reproduced all three takes byte for byte. Measured peaks were 0.764 for music, 0.731 for world and 0.729 for note. All start and end at zero.
