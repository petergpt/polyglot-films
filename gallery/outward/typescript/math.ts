/** Local coordinates use Y up and a camera looking along -Z at a zero yaw. */
export type V = [number, number, number]
export type Col = number
export type M = [number, number, number, number, number, number, number, number, number, number, number, number]
export const { cos, sin, tan, asin, acos, atan2, sqrt, min, max, abs, exp, pow, floor, ceil, round, trunc, hypot, PI } =
  Math
export const TAU = 2 * PI, DEG = PI / 180
export const eye: M = [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0]
export const up: V = [0, 1, 0], right: V = [1, 0, 0], front: V = [0, 0, 1]
export function add(a: V, b: V): V {
  return [a[0] + b[0], a[1] + b[1], a[2] + b[2]]
}
export function sub(a: V, b: V): V {
  return [a[0] - b[0], a[1] - b[1], a[2] - b[2]]
}
export function mul(a: V, b: number): V {
  return [a[0] * b, a[1] * b, a[2] * b]
}
export function dot(a: V, b: V) {
  return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
}
export function cross(a: V, b: V): V {
  return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]
}
export function len(a: V) {
  return sqrt(dot(a, a))
}
export function norm(a: V): V {
  return mul(a, 1 / (len(a) || 1))
}
export function sat(x: number) {
  return x > 1 ? 1 : x < 0 ? 0 : x
}
export function lerp(a: number, b: number, x: number) {
  return a + (b - a) * x
}
export function mix(a: V, b: V, x: number): V {
  return [lerp(a[0], b[0], x), lerp(a[1], b[1], x), lerp(a[2], b[2], x)]
}
export function smooth(a: number, b: number, x: number) {
  const u = sat((x - a) / (b - a))
  return u * u * (3 - 2 * u)
}
export function fract(a: number) {
  return a - floor(a)
}
export function arc(t: number, scale: number = 1) {
  return sin(PI * sat(t)) * scale
}
export function loop(t: number) {
  return .5 - .5 * cos(t * TAU)
}
export function seed(n: number) {
  let state = n | 0
  return () => ((state = Math.imul(state, 1664525) + 1013904223) >>> 0) / 4294967296
}
export function hash(x: number) {
  let y = Math.imul(x | 0, 0x45d9f3b)
  y = Math.imul(y ^ y >>> 16, 0x45d9f3b)
  return ((y ^ y >>> 16) >>> 0) / 4294967296
}
export function rgb(r: number, g: number, b: number) {
  return (round(sat(r / 255) * 255) << 16) | (round(sat(g / 255) * 255) << 8) | round(sat(b / 255) * 255)
}
export function tone(c: Col, l: number) {
  return (c & 0xff000000) | rgb((c >> 16 & 255) * l, (c >> 8 & 255) * l, (c & 255) * l)
}
export function blend(a: Col, b: Col, x: number) {
  return (a & 0xff000000) |
    rgb(lerp(a >> 16 & 255, b >> 16 & 255, x), lerp(a >> 8 & 255, b >> 8 & 255, x), lerp(a & 255, b & 255, x))
}
// The upper byte selects a simple studio surface response.
export const satin = (c: Col) => c & 0xffffff
export const enamel = (c: Col) => (c & 0xffffff) | 0x1000000
export const metal = (c: Col) => (c & 0xffffff) | 0x2000000
export const glow = (c: Col) => (c & 0xffffff) | 0x3000000
export const glass = (c: Col) => (c & 0xffffff) | 0x4000000
export const velvet = (c: Col) => (c & 0xffffff) | 0x5000000
export const water = (c: Col) => (c & 0xffffff) | 0x6000000
export const plain = (c: Col) => (c & 0xffffff) | 0x7000000
export const ink = (c: Col) => (c & 0xffffff) | 0x8000000
export function vec(a: M, x: number, y: number, z: number): V {
  return [a[0] * x + a[3] * y + a[6] * z, a[1] * x + a[4] * y + a[7] * z, a[2] * x + a[5] * y + a[8] * z]
}
export function point(a: M, b: V): V {
  const r = vec(a, ...b)
  r[0] += a[9]
  r[1] += a[10]
  r[2] += a[11]
  return r
}
export function join(a: M, b: M): M {
  return [
    ...vec(a, b[0], b[1], b[2]),
    ...vec(a, b[3], b[4], b[5]),
    ...vec(a, b[6], b[7], b[8]),
    ...point(a, [b[9], b[10], b[11]]),
  ]
}
export function basis(x: V, y: V, z: V, p: V = [0, 0, 0]): M {
  return [...x, ...y, ...z, ...p]
}
export function place(x: number, y: number, z: number): M {
  return [1, 0, 0, 0, 1, 0, 0, 0, 1, x, y, z]
}
export function scale(x: number, y = x, z = x): M {
  return [x, 0, 0, 0, y, 0, 0, 0, z, 0, 0, 0]
}
export function rotX(a: number): M {
  const s = sin(a), c = cos(a)
  return [1, 0, 0, 0, c, s, 0, -s, c, 0, 0, 0]
}
export function rotY(a: number): M {
  const s = sin(a), c = cos(a)
  return [c, 0, -s, 0, 1, 0, s, 0, c, 0, 0, 0]
}
export function rotZ(a: number): M {
  const s = sin(a), c = cos(a)
  return [c, s, 0, -s, c, 0, 0, 0, 1, 0, 0, 0]
}
export function orient(a: V, b: V): M {
  const y = norm(sub(b, a)), x = norm(cross(y, abs(y[2]) > .98 ? right : front))
  return basis(x, y, cross(x, y), mix(a, b, .5))
}
export function orbit(yaw: number, pitch: number): M {
  return join(rotY(yaw), rotX(-pitch))
}
export function ring(r: number, a: number, h = 0): V {
  return [cos(a) * r, h, sin(a) * r]
}
export function bezier(p: V, q: V, r: V, s: V, t: number): V {
  const a = mix(p, q, t), b = mix(q, r, t), c = mix(r, s, t)
  return mix(mix(a, b, t), mix(b, c, t), t)
}
export function cubic(p: V, q: V, r: V, s: V, n: number = 16) {
  return Array.from({ length: n + 1 }, (_, i) => bezier(p, q, r, s, i / n))
}
export function repeat(n: number, fn: (i: number, t: number) => void) {
  for (let i = 0; i < n; i++) fn(i, i / n)
}
