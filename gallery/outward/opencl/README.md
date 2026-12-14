# A Sea of Ice

The kelp forest turns out to be inside an ice cube. It falls into a glass of citrus punch beside the sealed letter on a sunny deck.

| Local frames | Score cue |
| --- | --- |
| 3–19 | A cold rim emerges around the underwater view. |
| 29–39 | A glint crosses the facet as it turns away. |
| 53–57 | The cube clears the rim and hits the punch. |
| 65–79 | The paper parasol rocks and the spray reaches its crest. |
| 81–106 | Ice bobs up. Drops scatter over the wood. |
| 107–143 | Bubbles, surf and the breeze continue. |

Run `./build` on a Mac with Clang and access to an Apple OpenCL GPU. Use `./track` for the 48 placements and `./render 1920 1080 70 1` for one frame of straight RGBA on standard output. Arguments give width, height, first frame and count.

OpenCL C traces the faceted ice, glass, petals and drops. A moving distance field shapes the splash. The air, liquid and sun reflections use approximate optics. A small C host shares the projection with the GPU and handles binary output. The previous world enters through the alpha matte during compositing.
