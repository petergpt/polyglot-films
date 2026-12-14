import { writeSync } from 'node:fs'
import { Lens } from './lens.ts'
import { film } from './office.ts'
import { handoff, track } from './motion.ts'
import { abs, exp, max, min, round, smooth, sqrt } from './math.ts'
import { pane } from './palette.ts'

const [w, h, first, count] = process.argv.slice(2).map(Number)
if (![w, h, first, count].every(Number.isInteger) || min(w, h) <= 0 || first < 0 || count < 1 || first + count > 144) {
  throw new Error('Usage: ./render WIDTH HEIGHT FIRST COUNT')
}
const image = Buffer.alloc(w * h * 4), lens = new Lens(w, h)
function byte(x: number) {
  return x <= 0 ? 0 : x >= 255 ? 255 : round(x)
}
function frame(f: number) {
  if (f === 0) {
    image.fill(0)
    return
  }
  film(lens, f)
  const raw = lens.finish(), [cx, cy] = track(f)
  const color = lens.paint, depth = lens.z, W = lens.W
  const covered = (q: number) => color[q] === pane && depth[q] > -1e4 ? 1 : 0
  const power = handoff(f)
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      const i = y * w + x, j = i * 4, k = i * 3
      let r = raw[k], g = raw[k + 1], b = raw[k + 2], a = 1
      if (f < 47) {
        const p = 2 * ((h - 1 - y) * W + x)
        const q = .25 * (covered(p) + covered(p + 1) + covered(p + W) + covered(p + W + 1))
        if (q > 0) {
          const dx = ((x + .5) / w - cx) * lens.span / 1.119, dy = ((y + .5) / h - cy) * lens.span * 9 / 16 / .716
          const rho = sqrt(dx * dx + dy * dy)
          const glint = exp(-((dx + .47 - .013 * f + .31 * dy) ** 2) / .006) * smooth(.38, -.71, dy)
          const glass = smooth(0, 12, f) * (.027 + .209 * smooth(.79, 1, rho) + .209 * glint)
          a = 1 - q * (1 - glass)
          const shade = q * glass
          r = (r + shade * 255) / a
          g = (g + shade * (167 + 65 * glint)) / a
          b = (b + shade * (64 + 126 * glint)) / a
        }
      }
      if (power > 0) {
        const dx = (x + .5 - w / 2) / w, dy = (y + .5 - h / 2) / w
        const radius = sqrt(dx * dx + dy * dy)
        const core = power * smooth(.277 * power + .006, .117 * power + .004, radius)
        const bloom = power * exp(-(radius * radius) / (.067 * power + .001))
        const spikes = power * max(0, 1 - radius / .43) * exp(-abs(dy + .074 * dx) / .006)
        r += core * 362 + bloom * 121 + spikes * 241
        g += core * 283 + bloom * 89 + spikes * 178
        b += core * 196 + bloom * 32 + spikes * 120
      }
      image[j] = byte(r)
      image[j + 1] = byte(g)
      image[j + 2] = byte(b)
      image[j + 3] = byte(255 * a)
    }
  }
}
for (let f = first; f < first + count; f++) {
  const t = process.cpuUsage()
  frame(f)
  if (process.env.PROFILE) console.error(f, process.cpuUsage(t).user / 1e6, 'CPU seconds')
  for (let p = 0; p < image.length;) p += writeSync(1, image, p, image.length - p)
}
