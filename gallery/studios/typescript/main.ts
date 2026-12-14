/** The single-process RGB24 spooler. Writes are synchronous for back pressure. */
import { writeSync } from 'node:fs'
import { Lens } from './lens.ts'
const [id, w, h, first, count, total] = process.argv.slice(2).map(Number)
if (
  ![id, w, h, first, count, total].every(Number.isInteger) || !w || !h || first < 0 || count < 0 || first + count > total ||
  total < 1 || id < 1 || id > 15
) throw new Error('Usage: ./render ID WIDTH HEIGHT FIRST COUNT TOTAL')
const { film, loop, grade } = await import('./shot' + String(id).padStart(2, '0') + '.ts')
const camera = new Lens(w, h)
for (let i = first; i < first + count; i++) {
  const cpu = process.cpuUsage(), start = performance.now()
  film(camera, i / (loop ? total : Math.max(1, total - 1)))
  const rendered = performance.now()
  const image = camera.finish()
  if (grade) grade(camera, i / (loop ? total : Math.max(1, total - 1)))
  if (process.env.PROFILE) {
    console.error(
      'Frame ' + i + '  model and raster ' + (rendered - start).toFixed(1) + ' ms, total ' +
        (performance.now() - start).toFixed(1) + ' ms, process ' + (process.cpuUsage(cpu).user / 1000).toFixed(1) + ' ms',
    )
  }
  for (let o = 0; o < image.length;) o += writeSync(1, image, o, image.length - o)
}
