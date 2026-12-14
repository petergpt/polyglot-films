# Cloudburst

Eighty seconds through a storm. The city clock at 8.224 seconds and the bell under the sea at 31.88 seconds share twelve modes of vibration. Under water, high overtones are quieter and the bell rings for longer. The rain opens into a single pitched drop, disappears below the surface and returns as spray.

## Make the soundtrack

From the gallery folder, run this with Node.js.

```sh
node sound/Cloudburst.cjs
```

The result is `build/Cloudburst.wav`, a 48 kHz, 24-bit stereo file with 3,840,000 sample frames. Supply another output path as the first argument to keep an earlier mix. The final 4K and HD films use the same 320 kb/s stereo AAC stream with 1 dB of attenuation applied during encoding.

## Listen for

| Seconds | On screen | In the sound |
|---|---|---|
| 0–10.5 | Eye of a storm, clock, lightning | Wind circles the listener. A ticking pair of pitches gives way to the bronze clock and thunder. |
| 10.5–23.5 | Rain on the road and on plants | The motor changes pitch as the rider shifts. Individual drops begin to stand out. Two frog calls emerge from the background. |
| 23.5–30.5 | Drop to pearl | The rain recedes. A low drop hits at frame 671. The bright noise of the crown follows the impact. |
| 30.5–44.5 | Bell, octopus, shark, kelp | A darker version of the clock. The low pulses and bubbles move independently. The first whale call falls in pitch. |
| 44.5–55.5 | Whale tail, surf, print | The air opens out and a breaker travels across the stereo field. The hiss thins out as the waves turn to paper. |
| 55.5–63.5 | Folded cranes and a pair of live cranes | Sharp creases become soft feathers. Each footfall has its own splash. A short note marks the touch of the beaks. |
| 63.5–80 | Starlings, eclipse, two worlds and a whale | As the birds fall silent, just a few high notes hang in the air. Two rising and falling calls carry the leap across the cut to the aurora. |

## Change the sound

* `weather.cjs` contains the opening weather, engine model, frog calls and raindrop impact.
* `Cloudburst.cjs` handles the underwater section, surfacing, crane duet, starlings and whale songs.
* `sea.cjs` mixes oscillators, filtered noise and stereo position. Twelve feedback delays supply the acoustic space. The final stage attenuates peaks and adds dither when converting to integer samples.
* `cut.json` gives each film key, starting frame and duration in frames at 24 fps. The sound cues are absolute times in seconds. After an edit, update the cue times in the JavaScript as well. One picture frame is exactly 2,000 stereo sample frames.

All sounds are synthesised from code. The animal calls are stylised performances. The score contains no recorded samples or external packages.
