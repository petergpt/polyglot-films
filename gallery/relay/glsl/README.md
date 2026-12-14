# A Sea Apart · The organ in the towers

Run from this directory on a Mac with Apple command line tools and GPU access for offscreen OpenGL 4.1.

```sh
mkdir -p .work
./play music > .work/music.pcm
./play world > .work/world.pcm
./play note  > .work/note.pcm
```

Each command builds as needed and writes 384,000 stereo frames to standard output. The format is signed little-endian 16-bit PCM, left then right, at 48 kHz. The picture starts at sample 36,000 in the music and world stems.

## The instrument

The central diapason speaks first. A longer stopped pipe takes a little more air to fill. Two side ranks beat against the centre, and the shorter pipes grow brighter as the sun fills the opening. Small pressure changes, a rush of air at the lip and valve travel shape each attack. The octave pipes follow the same keys throughout.

The seven keys are D4, A4, E5, F5, F♯5, E5 and D5. They enter at picture times 0, 1.125, 1.500, 2.625, 3.000, 3.750 and 4.500 seconds. The move from D minor ninth to D major with an added ninth opens the upper ranks. The last key lifts at 5.446 seconds and the tail ends within the shot. The isolated D4 starts at 0.020 seconds, uses a 293.664768 Hz centre pipe and releases at 1.520 seconds.

## The sea and the gate

Rain and water creep in before the picture. The hoist engages at 0.149 seconds. Between 0.596 and 5.005 seconds the gate rotates through 0.68 radians. Inverting its acceleration curve gives the eleven contact times as the 96-tooth rim passes the guides. Spray builds around the rising rim. The rising sound in both walls gives way to the pressure release at 3.526 seconds, followed by brief high metal resonances. The lock catches at 5.184 seconds and the water recedes into silence.

## Source and checks

`synthesis.glsl` computes one stereo frame per GPU fragment. Every tone, noise source, envelope, timing decision and stereo position lives there. `host.c` opens the graphics context, compiles the shader, reads a two-channel floating-point target, checks sample range and packs PCM. `play` builds into `.work`. No files from the picture studio or recorded sounds are loaded.

I listened to the stems and a temporary combined audition. I softened the rising whistle and opened the lower pipes after the first listen. The final measured peaks were 0.769 for music, 0.719 for the world and 0.688 for D4. All three streams had 1,536,000 bytes and silent edges. Floating-point results may vary slightly between GPUs.
