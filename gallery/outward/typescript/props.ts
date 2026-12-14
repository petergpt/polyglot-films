/** Small repeatable constructions. Units are local to each set. */
import { Clay, Model } from './mesh.ts'
import type { Section } from './mesh.ts'
import { abs, cos, enamel, hash, ink, lerp, metal, min, PI, seed, sin, TAU, tone } from './math.ts'
import type { Col, V } from './math.ts'

export const brass = metal(0xf9b657),
  copper = metal(0xd27440),
  steel = metal(0xb3c7d3),
  coal = ink(0x21243a),
  ivory = 0xffe9b7,
  ruby = enamel(0xe83326)
export function wheel(m: Model, x: number, y: number, z: number, r: number, d: number, c: Col, n = 20, b = 0) {
  m.rod([x, y, z - d / 2], [x, y, z + d / 2], r, c, r, n, b)
}
export function axle(m: Model, x: number, y: number, z: number, r: number, d: number, c: Col, n = 20, b = 0) {
  m.rod([x - d / 2, y, z], [x + d / 2, y, z], r, c, r, n, b)
}
export function hoop(
  m: Model,
  x: number,
  y: number,
  z: number,
  r: number,
  w: number,
  c: Col,
  n = 28,
  s = 6,
  start = 0,
  sweep = TAU,
) {
  m.at(x, y, z, () => m.ring(0, 0, 0, r, w, c, n, s, start, sweep), 0, PI / 2)
}
export function gear(m: Model, r: number, d: number, c: Col, N = 16, spokes = 5, trim = brass) {
  const step = TAU / N, h = r * PI * .62 / N
  hoop(m, 0, 0, 0, r - h * .93, d * .75, c, N * 2, 6)
  for (let i = 0; i < N; i++) {
    const a = i * step
    m.at(
      (r - h * .2) * cos(a),
      (r - h * .2) * sin(a),
      0,
      () => m.box(0, 0, 0, h * 1.48, h * 1.32, d, c, h * .14),
      0,
      0,
      a,
    )
  }
  for (let i = 0; i < spokes; i++) {
    const a = TAU * i / spokes
    m.beam([0, 0, 0], [cos(a) * (r - h), sin(a) * (r - h), 0], r * .13, d * .88, c, .025)
  }
  wheel(m, 0, 0, 0, r * .22, d * 1.4, c, 24, .032)
  wheel(m, 0, 0, d * .75, r * .133, d * .3, trim, 18, .016)
  wheel(m, 0, 0, d * .98, r * .06, d * .26, coal, 12)
}
export function pin(m: Model, x: number, y: number, z: number, r = .033, c = brass) {
  m.ball(x, y, z, r, r, r * .62, c, 4)
}
export function studs(m: Model, x: number, y: number, z: number, w: number, h: number, r = .035, c = brass) {
  for (const i of [-1, 1]) for (const j of [-1, 1]) pin(m, x + i * w * .5, y + j * h * .5, z, r, c)
}
export function stripe(m: Model, x: number, y: number, z: number, w: number, h: number, d: number, c: Col, b = .035) {
  m.box(x, y, z, w, h, d, c, min(b, h * .48, w * .48, d * .48))
}
export function pebble(m: Model, p: V, r: number, c: Col, seedN = 0) {
  const rand = seed(seedN)
  m.at(
    ...p,
    () => m.ball(0, 0, 0, r * (1 + rand() * .5), r * (.65 + .45 * rand()), r * (.75 + .5 * rand()), c, 4),
    rand() * TAU,
    rand(),
    rand(),
  )
}
export function fir(m: Model, x: number, y: number, z: number, h: number, c: Col, snow = 0, style = 0) {
  const n = 8 + style % 3
  m.cyl(x, y + h * .22, z, h * .055, h * .44, 0x694233, h * .04, 7)
  for (let i = 0; i < 3; i++) {
    const j = .20 + .174 * i
    const r = h * (.235 + .012 * cos(style) - i * .035), hh = h * (.39 + .042 * i)
    m.cyl(x, y + (j + .5 * hh / h) * h, z, r, hh, tone(c, .84 + i * .1), r * .045, n)
    if (snow) m.cyl(x, y + j * h + hh * .63, z, r * .848, hh * .782, snow, r * .032, n)
  }
}
export function tree(m: Model, x: number, y: number, z: number, h: number, c: Col, rand: () => number) {
  const bend = (rand() - .5) * .27
  m.rod([x, y, z], [x + h * bend, y + h * .77, z], h * .052, 0x795034, h * .028, 8)
  for (let i = 0; i < 5; i++) {
    const a = i * TAU / 5, r = h * (.18 + .1 * rand())
    const p: V = [x + h * (bend + .178 * cos(a)), y + h * (.6 + .18 * rand()), z + h * .17 * sin(a)]
    m.rod([x + bend * h * .5, y + h * .4, z], p, .02 * h, 0x795034, .01 * h, 6)
    m.ball(...p, r, r * (1 + .36 * rand()), r, tone(c, .9 + .19 * rand()), 5)
  }
  m.ball(x + h * bend, y + h * .82, z, h * .23, h * .29, h * .23, tone(c, 1.07), 5)
}
export function cloud(m: Model, x: number, y: number, z: number, r: number, c: Col = 0xfffbef, style = 0) {
  const rand = seed(style)
  for (let i = -2; i <= 2; i++) {
    const a = (.35 + .35 * rand()) * (1 - .12 * abs(i))
    m.ball(x + r * .48 * i, y + r * a * .48, z + r * .15 * rand(), r * (.34 + .46 * rand()), r * a, r * a, c, 6)
  }
  m.ball(x, y, z, r * 1.35, r * .22, r * .44, c, 7)
}
export function crest(m: Model, x: number, y: number, z: number, r: number, w: number, d: number, c: Col, n = 28) {
  const a: Section[] = []
  for (let i = 0; i <= n; i++) {
    const t = PI * i / n
    a.push([r * cos(t), r * sin(t)])
  }
  for (let i = n; i >= 0; i--) {
    const t = PI * i / n
    a.push([(r - w) * cos(t), (r - w) * sin(t)])
  }
  m.panel(x, y, z, a, d, c)
}
export function windowPane(
  m: Model,
  x: number,
  y: number,
  z: number,
  w: number,
  h: number,
  trim: Col,
  pane: Col,
  style = 0,
) {
  const b = min(w, h) * .09
  m.box(x, y, z, w + b, h + b, b * 1.25, trim, b * .35)
  m.box(x, y, z + b * .65, w - b, h - b, b * .55, pane, b * .2)
  if (style === 0 || style === 1) m.box(x, y, z + b, w, b * .67, b * .5, trim, b * .1)
  if (style === 0 || style === 2) m.box(x, y, z + b, b * .67, h, b * .5, trim, b * .1)
  m.box(x, y - h * .5 - b * .22, z + b * .5, w + b * 2, b, b * 2.3, trim, b * .22)
}
export function valley(
  m: Model,
  x: number,
  y: number,
  z: number,
  r: number,
  h: number,
  ratio: number,
  c: Col,
  id: number,
  ice: Col | undefined = undefined,
  n = 12,
) {
  const rng = seed(id), mesh = new Clay(), snow = new Clay()
  const a: V[] = [], b: V[] = [], d: V[] = []
  const dx = r * (rng() - .5) * .65, dz = r * ratio * (rng() - .5) * .4
  const top: V = [dx, h, dz]
  for (let i = 0; i < n; i++) {
    const q = i * TAU / n, u = cos(q) * r, v = sin(q) * r * ratio
    const s = .8 + rng() * .3, f = .33 + .18 * rng(), g = .59 + .25 * rng()
    a.push([s * u, 0, s * v])
    b.push([u * (1 - f) * (.8 + .4 * rng()) + dx * f, h * f, v * (1 - f) + dz * f])
    d.push([u * (1 - g) + dx * g, h * g, v * (1 - g) + dz * g])
  }
  for (let i = 0; i < n; i++) {
    const j = (i + 1) % n
    mesh.face(a[i], b[i], a[j])
    mesh.face(b[i], b[j], a[j])
    mesh.face(b[i], d[i], b[j])
    mesh.face(d[i], d[j], b[j])
    ;(ice ? snow : mesh).face(d[i], top, d[j])
  }
  m.at(x, y, z, () => {
    m.emit(mesh.done(), c)
    if (ice) m.emit(snow.done(), ice)
  })
}
export function fizz(
  m: Model,
  t: number,
  path: (a: number, i: number) => V,
  items: number,
  c: Col,
  radius: number,
  life = 1,
) {
  for (let i = 0; i < items; i++) {
    const a = (t * life + i / items) % 1, r = radius * (.4 + .6 * hash(i + 9)) * (.1 + .9 * sin(PI * a))
    m.dot(path(a, i), r, c, 4)
  }
}
export function currents(
  m: Model,
  t: number,
  y: number,
  x0: number,
  x1: number,
  z0: number,
  z1: number,
  n: number,
  c: Col,
  axis = 'z',
) {
  const rng = seed(29384)
  for (let i = 0; i < n; i++) {
    const a = rng(),
      s = .17 + .83 * rng(),
      b = (rng() + t * s) % 1,
      x = lerp(x0, x1, axis === 'z' ? a : b),
      z = lerp(z0, z1, axis === 'z' ? b : a)
    const scale = .65 + .45 * rng(), long = (.08 + rng() * .44) * scale, slim = .011 + .029 * rng()
    m.ball(
      x,
      y + slim * .12,
      z,
      axis === 'z' ? slim : long,
      .01 + slim * .4,
      axis === 'z' ? long : slim,
      tone(c, .88 + .19 * rng()),
      4,
    )
  }
}
