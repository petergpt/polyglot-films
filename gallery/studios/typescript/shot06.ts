/** Last Tile. Energy runs down a spiral, through a row of dominoes
 * and into the spring-loaded party horn at the end of the board. */
import { Lens } from './lens.ts'
import { Model } from './mesh.ts'
import type { Section } from './mesh.ts'
import { cos, cubic, enamel, exp, glow, lerp, max, metal, min, PI, point, sat, seed, sin, smooth, sqrt, TAU } from './math.ts'
import type { V } from './math.ts'
import { axle, brass, coal, copper, gear, ivory, ruby, steel, studs, wheel } from './props.ts'

const petrol = enamel(0x093b4a), teal = 0x00616b, inkblue = 0x162d44, maroon = 0x6d273d
const colours = [0xff3843, 0x03bbaf, 0xffdd83, 0xf87924, 0x58a6d8, 0xff7b8f]
const ox = -4.391, oz = -.562, R = 1.694, rad = .424, z = oz + R, rail = .046
const turns = 1.287
const step = .58, n = 12, start = -1.356, last = start + (n - 1) * step
const first = .468, delay = .0249, hit = first + delay * n + .014
function spiral(t: number, r = R): V {
  const a = PI * .5 + (1 - t) * turns * TAU
  return [ox + cos(a) * r, .064 + 4.225 * (1 - t), oz + sin(a) * r]
}
function table(m: Model) {
  m.box(0, -.787, 0, 22, 1.172, 11, inkblue, .346, 2)
  m.box(0, -.288, 0, 21, .182, 10.494, brass, .089)
  m.box(0, -.151, 0, 20.722, .29, 10.156, petrol, .141, 2)
  for (let j = -8; j <= 8; j++) {
    m.box(j * 1.257, -.012, 0, .02, .016, 9.523, 0x103548)
    for (let i = 0; i < 6; i++) m.ball(j * 1.257, -.006, -4.171 + i * 1.616, .056, .021, .056, brass, 4)
  }
  for (const s of [-1, 1]) {
    m.box(0, .154, s * 4.291, 20.286, .393, .563, maroon, .093)
    m.box(0, .373, s * 4.291, 20.27, .081, .598, brass, .036)
    for (let i = -22; i <= 22; i++) m.dot([i * .438, .431, s * 4.291], .092, glow(0xffb143), 5)
  }
  for (const side of [-1, 1]) {
    m.box(side * 10.743, 1.676, -1.35, .62, 13, 8.869, 0x07364b)
    for (let j = -5; j < 4; j++) {
      m.box(side * 10.382, 1.822, j * .968, .172, 8, .164, brass, .059)
      for (const h of [1, 2, 3, 4]) m.dot([side * 10.279, h, .423 + j * .968], .124, glow(0xff7847), 5)
    }
  }
  for (let j = -3; j <= 3; j++) {
    const x = j * 3.178
    m.box(x, 2.185, -5.729, 3.197, 12, .765, 0x0b2237, .082)
    m.box(x, 2.187, -5.163, 2.817, 6.737, .454, 0x034459, .16)
    for (let u = 0; u < 9; u++) {
      m.box(x, u * .57 + .166, -4.943, 2.359, .226, .175, teal, .069)
      m.box(x, u * .57 + .251, -4.866, 2.179, .039, .131, brass, .016)
    }
  }
  m.box((start + last) / 2 + .347, .044, z, 7.733, .099, 1.613, 0x0a3440, .044)
  for (const s of [-1, 1]) m.box((start + last) / 2 + .347, .093, z + s * .729, 7.689, .076, .081, brass, .033)
  m.cyl(ox, .189, oz, .828, .352, copper, .81, 36, .115)
  m.cyl(ox, .512, oz, .614, .381, maroon, .551, 32, .065)
  m.cyl(ox, 2.641, oz, .158, 4.126, brass, .158, 32, .023)
  m.ring(ox, .699, oz, .294, .105, brass)
  m.ball(ox, 4.747, oz, .315, .372, .315, ruby, 10)
  m.ring(ox, 4.743, oz, .319, .053, brass)
  for (const s of [-1, 1]) {
    const path: V[] = []
    for (let i = 0; i <= 164; i++) path.push(spiral(i / 164, R + .242 * s))
    path.push([start - .502, .064, z + .242 * s])
    m.tube(path, rail, brass, 8, true)
  }
  for (let i = 0; i < 13; i++) {
    const a = i / 12, p = spiral(a), q = spiral(a, R + .256)
    m.cyl(ox, p[1] - .089, oz, .233, .129, copper, .233, 16, .026)
    m.rod([ox, p[1] - .083, oz], [q[0], p[1] - .083, q[2]], .041, steel)
    m.dot([q[0], p[1] - .083, q[2]], .083, ruby, 5)
  }
  for (let i = 0; i < 32; i++) {
    const x = ox + 2.622 * cos(TAU * i / 32), y = oz + 2.622 * sin(TAU * i / 32)
    m.cyl(x, .023, y, .051, .056, glow(i % 2 ? 0xffbd62 : 0xe64138), .056, 8)
  }
  for (let j = 0; j < 3; j++) m.ring(ox, .004, oz, 2.916 + j * .171, .022, brass, 72, 5)
  // Small mechanisms along the far side of the board.
  for (let i = -3; i <= 4; i++) {
    const x = i * 2.1 + .562
    m.cyl(x, .261, -3.167, .553, .433, copper, .504, 24, .054)
    m.cyl(x, .796, -3.167, .311, .673, 0x1e5771)
    m.box(x, 1.362, -3.489, .218, .794, .262, metal(0x183443), .049)
    wheel(m, x, 1.62, -3.257, .146, .636, brass, 12)
    m.cyl(x, 1.127, -3.167, .394, .133, brass, .394, 24, .049)
    for (const x0 of [-.32, .32]) m.cyl(x + x0, .884, -3.167, .039, .659, steel)
  }
  for (let i = 0; i < 8; i++) {
    const x = -1.336 + i * 1.173
    m.cyl(x, .082, -1.182, .334, .172, 0x155160, .343, 22, .039)
    m.ring(x, .186, -1.182, .251, .054, brass)
  }
}
function marble(m: Model, t: number) {
  let p: V, rotation: number
  const f = sat(t / .392), q = .497 * f + .503 * f * f
  const base = .064 + sqrt((rad + rail) ** 2 - .242 ** 2)
  const end = start - .106 - rad
  if (t < .392) {
    p = spiral(q)
    p[1] += base - .064
    rotation = -q * turns * TAU * R / rad
  } else {
    const a = sat((t - .392) / (first - .392)), delta = max(0, t - first)
    const x = lerp(ox, end, a) - .438 * (1 - exp(-delta * 29))
    p = [x, base + .052 * sin(a * PI), z]
    rotation = -(turns * TAU * R + x - ox) / rad
  }
  m.at(
    ...p,
    () => {
      m.ball(0, 0, 0, rad, rad, rad, enamel(0xf8162e), 19)
      for (const u of [-1, 1]) m.ring(0, u * .096, 0, .415, .019, ivory, 36, 6)
      m.ring(0, 0, 0, .424, .014, brass, 36, 6)
    },
    (1 - q) * turns * TAU,
    0,
    rotation,
  )
}
const tileHeight = 1.296, hingeX = .116, hingeY = .097
const faceX = 1.919 - 1.087, faceY = .974, faceRadius = .428, faceBevel = .076
function blank(m: Model, colour: number) {
  m.box(0, tileHeight / 2, 0, .231, tileHeight, .653, colour, .073, 2)
}
function button(m: Model, x: number, atZ: number) {
  axle(m, x, faceY, atZ, faceRadius, .235, ruby, 26, faceBevel)
}
// The central XY section contains the full silhouette of both solids. Take the
// convex hull of their actual vertices, including the small bevel facets.
function profile(draw: (m: Model) => void): Section[] {
  const vertices: Section[] = []
  draw(
    new Model(({ p }, mat) => {
      for (let i = 0; i < p.length; i += 6) {
        const [x, y] = point(mat, [p[i], p[i + 1], p[i + 2]])
        vertices.push([x, y])
      }
    }),
  )
  vertices.sort(([x, y], [u, v]) => x - u || y - v)
  function chain() {
    const side: Section[] = []
    for (const p of vertices) {
      while (side.length > 1) {
        const [x, y] = side[side.length - 2], [u, v] = side[side.length - 1]
        if ((u - x) * (p[1] - y) > (v - y) * (p[0] - x) + 1e-10) break
        side.pop()
      }
      side.push(p)
    }
    side.pop()
    return side
  }
  const lower = chain()
  vertices.reverse()
  return lower.concat(chain())
}
const tileOutline = profile((m) => m.at(-hingeX, 0, 0, () => blank(m, ruby)))
const capOutline = profile((m) => button(m, faceX, 0))
function stroke(angle: number) {
  const c = cos(angle), s = sin(angle)
  const falling = tileOutline.map(([x, y]): Section => [hingeX + x * c + y * s, hingeY + y * c - x * s])
  if (max(...falling.map(([, y]) => y)) < faceY - faceRadius) return .568
  // The least horizontal translation that separates the two outlines is
  // set by one edge normal. The contact migrates from the flat to the rim.
  let travel = Infinity
  for (const shape of [falling, capOutline]) {
    for (let i = 0; i < shape.length; i++) {
      const [x, y] = shape[i], [u, v] = shape[(i + 1) % shape.length]
      if (Math.abs(y - v) < 1e-10) continue
      const slope = (x - u) / (y - v)
      const support = ([a, b]: Section) => a - slope * b
      travel = min(travel, max(...falling.map(support)) - min(...capOutline.map(support)))
    }
  }
  // As the tip rolls around the lower lip, the catch takes the spring load.
  // The cap backs off to its original detent once the domino slides clear.
  const latched = hingeY + tileHeight * c + hingeX * s < faceY - faceRadius + faceBevel
  return max(latched ? .568 : 0, travel)
}
function tile(m: Model, i: number) {
  const c = enamel(colours[i % 6]), dark = i % 6 === 2 ? 0x642832 : ivory
  blank(m, c)
  m.box(0, .653, .325, .195, .033, .017, brass, .008)
  for (const s of [-1, 1]) {
    m.box(.117 * s, .65, 0, .021, .033, .592, brass, .009)
    for (let j = 0; j < 2; j++) {
      const count = 1 + (i + 2 * j) % 6, y = .343 + .615 * j
      const pip = (a: number, b: number) => axle(m, s * .121, y + b * .139, a * .143, .042, .032, dark, 10)
      if (count % 2) pip(0, 0)
      if (count >= 2) {
        pip(-1, 1)
        pip(1, -1)
      }
      if (count >= 4) {
        pip(-1, -1)
        pip(1, 1)
      }
      if (count === 6) {
        pip(-1, 0)
        pip(1, 0)
      }
    }
  }
}
function cascade(m: Model, t: number) {
  // Top-right corner against the following tile's left plane. Solving in
  // reverse keeps every contact in the fan from passing through its neighbour.
  let neighbour = PI / 2, finalAngle = 0
  for (let i = n - 1; i >= 0; i--) {
    const force = sat((t - first - delay * i) / .076)
    const stop = i === n - 1 ? PI / 2 : neighbour + Math.asin((step * cos(neighbour) - .231) / 1.296)
    const angle = min(PI * .5 * force ** 1.61, stop)
    if (i === n - 1) finalAngle = angle
    neighbour = angle
    const x = start + i * step
    m.at(x + hingeX, hingeY, z, () => m.at(-hingeX, 0, 0, () => m.memo('tile' + i, () => tile(m, i))), 0, 0, -angle)
    if (force > 0) m.dot([x, .123, z + .506], .06, glow(0xffb75e), 5)
    else m.dot([x, .12, z + .506], .063, copper, 5)
  }
  return finalAngle
}
function horn(m: Model, t: number, finalAngle: number) {
  const x = last + 1.919, d = max(t - hit, 0), push = stroke(finalAngle), recoil = sin(91 * d) * exp(-18 * d)
  // Leave the back of the cap clear of the actuator housing at full compression.
  const housing = x + .124
  m.box(housing, .568, z, .925, 1.129, 1.031, maroon, .125)
  m.box(housing, .598, z + .504, .736, .731, .11, brass, .053)
  wheel(m, housing, .624, z + .578, .281, .107, push > .48 ? glow(0xff7927) : ruby, 24, .036)
  studs(m, housing, .59, z + .594, .578, .562, .031, steel)
  const capX = last + faceX + push
  axle(m, capX + .418, faceY, z, .117, .787, steel, 14)
  button(m, capX, z)
  m.cyl(x - 1.17, .408, -.91, .486, .82, petrol, .372, 22, .063)
  m.tube(cubic([x, .747, z], [x + .435, .981, -.679], [x - 1.23, .244, -.9], [x - 1.16, .981, -.9]), .219, copper)
  m.at(
    x - 1.163,
    .76,
    -.905,
    () => {
      m.cyl(0, .275, 0, .499, .571, petrol, .49, 26, .068)
      m.ring(0, .483, 0, .492, .097, brass)
      m.lathe(
        0,
        .48,
        0,
        [
          [.21, 0],
          [.253, .627],
          [.298, .969],
          [.443, 1.334],
          [.681, 1.571],
          [1.053, 1.749],
          [1.234, 1.803],
          [1.186, 1.85],
          [.965, 1.791],
          [.628, 1.627],
          [.392, 1.391],
          [.23, .981],
          [.156, .492],
          [.134, 0],
        ],
        brass,
        56,
      )
      m.ring(0, 2.294, 0, 1.186, .101, ruby, 52)
      m.cyl(0, 1.145, 0, .181, .16, coal)
      for (let i = 0; i < 8; i++) m.ring(0, .451 + i * .097, 0, .274, .04, copper, 20)
    },
    0,
    .309 + .127 * recoil,
    .411 + .098 * recoil,
  )
  const rng = seed(1421)
  for (let i = 0; i < 274; i++) {
    const dt = (d - .024 - .099 * rng()) * 6, angle = TAU * rng(), v = 1.774 + 3.029 * rng(), power = 4.82 + 5.846 * rng()
    if (dt <= 0) continue
    const p: V = [
      x - 1.927 + (cos(angle) * v - 2.281) * dt,
      2.493 + power * dt - 6.143 * dt * dt,
      -.481 + (sin(angle) * v + 1.564) * dt,
    ]
    m.at(
      ...p,
      () => m.box(0, 0, 0, .127, .216, .034, i % 7 ? enamel(colours[i % 6]) : brass, .012),
      angle + dt * 11,
      rng() * TAU + dt * 7,
      dt * 13,
    )
  }
}
export function film(lens: Lens, t: number) {
  const follow = smooth(.263, .831, t), swing = smooth(.078, .548, t), burst = smooth(.734, 1, t)
  const m = lens.begin({
    target: [
      -4.142 + 9.196 * follow,
      2.768 + .807 * (1 - smooth(.04, .179, t)) - 1.716 * swing + 1.431 * burst,
      -.587 + 1.633 * swing - .885 * burst,
    ],
    span: 8.718 + 1.774 * swing + .983 * burst,
    pitch: .549 - .324 * swing + .087 * burst,
    yaw: .555 - 1.039 * swing + .263 * burst,
    distance: 21,
    sky: 0x071b34,
    ground: 0x041d2b,
    sun: [-.341, 1, .677],
    ambient: [.852, .935, 1.121],
    direct: [1.169, .984, .748],
    bounce: [1.18, .61, .489],
    haze: .014,
    hazeStart: -1.214,
    softness: .038,
    vignette: .334,
    glow: 1.217,
    focus: .062,
    slab: 1.446,
    aperture: 1.546,
    contrast: 1.104,
  })
  m.memo('board', () => table(m))
  for (let i = -3; i <= 4; i++) {
    m.at(
      i * 2.1 + .562,
      1.619,
      -3.167,
      () => gear(m, .959, .131, i % 2 ? copper : brass, 15, 5),
      0,
      0,
      ((i % 2) ? 1 : -1) * t * TAU,
    )
  }
  for (let j = 0; j < 8; j++) {
    const y = .169 + (.091 + .649 * (.5 + .5 * cos(t * 19 + j))) * (.335 + .665 * smooth(.3, .882, t))
    m.cyl(-1.336 + j * 1.173, .189 + y * .5, -1.182, .195, y, j % 2 ? ruby : yellow, .195, 18, .043)
    m.cyl(-1.336 + j * 1.173, .219 + y, -1.182, .193, .091, glow(j % 2 ? 0xff7c28 : 0x47e2db), .186, 16, .038)
  }
  marble(m, t)
  const finalAngle = cascade(m, t)
  horn(m, t, finalAngle)
}
const yellow = enamel(0xf8c053)
