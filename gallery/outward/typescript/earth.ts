/** A tiny Earth on the Moon's horizon. Loose continental outlines are
 * crumpled on the rotating normal field of the sphere. */
import { abs, atan2, cos, floor, hash, lerp, rgb, sat, sin, smooth, sqrt } from './math.ts'
type Island = number[][]
const land: Island[] = [
  [
    [-.622, .327],
    [-.487, .452],
    [-.156, .448],
    [-.119, .373],
    [.046, .371],
    [.188, .181],
    [.327, .14],
    [.193, .032],
    [.168, -.161],
    [.078, -.213],
    [.083, -.321],
    [-.034, -.464],
    [-.137, -.511],
    [-.221, -.398],
    [-.293, -.289],
    [-.279, -.111],
    [-.383, .003],
    [-.532, -.006],
    [-.692, .176],
  ],
  [
    [-.557, .481],
    [-.452, .572],
    [-.573, .658],
    [-.304, .668],
    [-.28, .785],
    [-.057, .781],
    [.183, .929],
    [.486, .816],
    [.721, .586],
    [.863, .529],
    [.966, .306],
    [.842, .187],
    [.878, .083],
    [.648, .242],
    [.599, .058],
    [.459, .194],
    [.389, .373],
    [.326, .244],
    [.197, .22],
    [.111, .448],
    [-.128, .481],
    [-.19, .578],
    [-.255, .493],
    [-.331, .526],
    [-.471, .438],
  ],
  [[-.952, .368], [-.867, .484], [-.771, .532], [-.84, .69], [-.926, .551]],
  [[-.915, .041], [-.764, .057], [-.612, -.129], [-.796, -.391], [-.774, -.568], [-.916, -.31]],
  [[.653, -.205], [.859, -.147], [.824, -.464], [.681, -.484], [.594, -.39]],
  [[.218, -.151], [.266, -.137], [.248, -.296], [.209, -.284]],
]
function inside(x: number, y: number, line: Island) {
  let odd = false
  for (let i = 0, j = line.length - 1; i < line.length; j = i++) {
    const a = line[j], b = line[i]
    if ((a[1] > y) !== (b[1] > y) && x < (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]) + a[0]) odd = !odd
  }
  return odd
}
function noise(x: number, y: number) {
  const u = floor(x), v = floor(y), a = smooth(u, u + 1, x), b = smooth(v, v + 1, y)
  const k = u * 17 + v * 211
  return lerp(lerp(hash(k), hash(k + 17), a), lerp(hash(k + 211), hash(k + 228), a), b)
}
export function earth(x: number, y: number, z: number, f: number) {
  const t = .0041 * (f - 92)
  const a = x * cos(t) - z * sin(t), b = y + .08 * a
  const q = a + .038 * sin(b * 19.17 + 4.42 * a) + .053 * (noise(a * 42, b * 21) - .5)
  const r = b + .049 * sin(16.32 * a + 2.27 * b) + .057 * (noise(21.9 * b, 36.1 * a) - .5)
  let ground = false
  for (const area of land) {
    if (inside(q, r, area)) {
      ground = true
      break
    }
  }
  const high = noise(7 * a, 16 * b)
  let haze = 0
  for (const [u, v, w] of [[-.53, -.258, .31], [.227, .59, .458], [.163, -.572, .227]]) {
    const dx = q - u, dy = r - v, rad = sqrt(dx * dx + dy * dy)
    haze += smooth(w, .02, rad) * smooth(.11, .736, cos(atan2(dy, dx) * 2 + rad * 23 + 1.683 * high))
  }
  const cloud = .61 * noise(7 * q - 2 * r, 12 * r + .316 * f / 36) + .239 * noise(14 * q + .016 * f, 33 * r) +
    .15 * noise(31 * q, 67 * r)
  const alpha = .921 * sat(smooth(.536, .767, cloud) + .96 * haze + .56 * smooth(.744, .938, abs(r)))
  const bright = sat(.433 + .81 * y - .715 * x + .171 * z)
  const air = smooth(.546, .091, z)
  const day = ground ? [26 + 64 * high, 139 + 46 * high, 121 + 40 * high] : [9, 65 + 27 * high, 135 + 49 * high]
  const dot = ground && hash(floor(x * 123) + floor(y * 132) * 467) > .977 ? 1 - bright : 0
  return rgb(
    6 + bright * lerp(day[0], 211, alpha) + air * 76 + dot * 221,
    14 + bright * lerp(day[1], 244, alpha) + air * 161 + dot * 167,
    36 + bright * lerp(day[2], 255, alpha) + air * 202 + dot * 74,
  )
}
