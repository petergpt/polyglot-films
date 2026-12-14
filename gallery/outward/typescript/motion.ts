/** One camera and one optical surface throughout the reveal. */
import { add, exp, lerp, max, mix, orbit, sin, smooth, sub, TAU, vec } from './math.ts'
import type { V } from './math.ts'
import { pathToFileURL } from 'node:url'

export const eye: V = [.984, 2.393, .779]
export const beat = (f: number) => (f - 96) * TAU / 16
export const handoff = (f: number) => smooth(123, 128, f) * (1 - smooth(130, 139, f))
export const slip = (f: number) => smooth(42, 59, f)
export const fold = (f: number) => smooth(67, 85, f)
export function camera(f: number) {
  const pull = smooth(15, 48, f), approach = smooth(61, 95, f), pan = smooth(41, 82, f)
  const span = 1.504 + 8.543 * (1 - exp(-((f / 30.77) ** 1.514))) + 5.399 * smooth(59, 143, f)
  const distance = 8.369 + 1.59 * (span - 1.504)
  const yaw = -.281 * pan + .263 * smooth(82, 135, f)
  const pitch = .154 * smooth(42, 62, f) - .185 * smooth(64, 122, f)
  const o = orbit(yaw, pitch)
  const rise = smooth(57, 71, f), opening = fold(f), fly = smooth(79, 142, f)
  const accel = max(0, f - 74)
  const flight = accel < 10 ? .05 * accel * accel : accel - 5
  const letter: V = [
    eye[0] - .821 * rise + .00079 * flight * flight + .0121 * flight,
    eye[1] + .461 * rise + 1.996 * smooth(66, 82, f) + 3.612 * fly + .128 * sin(beat(f)) * opening,
    eye[2] - .717 + 1.852 * slip(f) + .326 * rise + .367 * opening + .193 * flight,
  ]
  const centre: V = add(letter, [0, -.028 + .026 * opening - .128 * sin(beat(f)) * opening, .133 * opening])
  const drift = 3.495 + 2.664 * fly
  const back = sub(centre, vec(o, 0, 0, drift))
  const toDesk = mix(eye, [.061, 2.234, .779], pull)
  const target = mix(toDesk, back, approach)
  const scale = lerp(1, span * .264 * (distance - drift) / distance / 2.471, smooth(76, 99, f))
  return { span, distance, yaw, pitch, target, letter, scale, o }
}
export function track(f: number) {
  const { span, target } = camera(f)
  if (f === 0) return [.5, .5, 1, 0]
  const cx = .5 + (eye[0] - target[0]) / span, cy = .5 - (eye[1] - target[1]) / span * 16 / 9
  const beyond = max(0, span - 2.738), knee = .852
  const ratio = 1 / (1 + (beyond < knee ? .5 * beyond * beyond / knee : beyond - knee * .5) / 2.738)
  return [cx, cy, ratio, 0]
}
if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  for (let i = 0; i < 48; i++) console.log(track(i).join(' '))
}
