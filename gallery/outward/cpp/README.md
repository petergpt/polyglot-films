# The Light We Kept

Through the keeper’s porthole comes the letter. A touch wakes a folded paper coast, a red-capped lighthouse and a white gull.

| Local frames | Sound cues |
| --- | --- |
| 17–27 | Moonlit air, the letter taking shape in the mist at 24 |
| 29–58 | Flutter, leading corner on wood at 49, soft rebound at 55 |
| 60–62 | A fingertip depresses the wax |
| 64–88 | The flap springs back, then the paper folds rise in turn |
| 89–96 | The lantern turns towards us as the hand comes to rest |
| 104–141 | A folded gull crosses the light and lands by the cottage |

C++20 generates the scenery, shadow maps, fingertip contact, folded stock, moving light and camera. The lens track and the brass rim share a projection. The aperture leaves the frame at 40. No assets or runtime libraries beyond the standard library are needed. The gull and paper mechanisms are stylised.

Run `./build` with Clang, then `./track` for the 48 placements. For example, `./render 1920 1080 61 1` writes one frame of straight RGBA to standard output. The script builds automatically if needed.
