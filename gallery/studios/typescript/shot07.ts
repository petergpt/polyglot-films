/** The Whale District. A ferry with streets of its own. */
import { Lens } from './lens.ts'
import { Clay, Model, turn } from './mesh.ts'
import type { Profile } from './mesh.ts'
import {
  add,
  cos,
  cross,
  enamel,
  exp,
  fract,
  glow,
  ink,
  lerp,
  max,
  min,
  mul,
  norm,
  PI,
  sat,
  scale,
  seed,
  sin,
  smooth,
  sqrt,
  sub,
  TAU,
  tone,
} from './math.ts'
import type { Col, V } from './math.ts'
import { brass, cloud, copper, ivory, ruby, tree, wheel, windowPane } from './props.ts'

const ultramarine = enamel(0x226899), blue = 0x388fc1, mahogany = 0x813632, cream = 0xffe5b6
const tailStart = -5.12
function section(x: number, a: number, t: number, expand = 0): V {
  const r = sqrt(max(.0000001, 1 - ((x - .042) / 5.182) ** 2)) * (.302 + .698 * smooth(-5.3, 1.59, x))
  const lift = .129 * x + .093 + .237 * exp(-((x - 1) ** 2) / 6)
  const swim = smooth(-1.54, -5.156, x)
  const h = lift + swim * (.56 + .999 * sin(TAU * 1.159 * t + x * .541))
  return [x, h + sin(a) * (r * 1.898 + expand), cos(a) * (r * 2.211 + expand)]
}
function skin(m: Model, t: number, lo: number, hi: number, c: Col) {
  const surface = new Clay(), steps = 70, n = 26
  for (let i = 0; i <= steps; i++) {
    const x = .042 + 5.182 * sin(PI * (i / steps - .5))
    for (let j = 0; j <= n; j++) {
      const a = lerp(lo, hi, j / n)
      const p = section(x, a, t)
      const tangent = sub(section(x + .00043, a, t), section(x - .00043, a, t))
      const normal = norm(cross(tangent, sub(section(x, a + .001, t), section(x, a - .001, t))))
      surface.v(p, normal)
    }
  }
  surface.sheet(n + 1, steps + 1, 0)
  m.emit(surface.done(), c)
}
function fluke(m: Model, t: number, s: number) {
  const surface = new Clay()
  const point = (x: number, a: number): V => {
    const r = .709 * sqrt(max(0, 1 - x ** 2.1)) * (1 - .49 * x)
    return [
      -.32 - .372 * x - 1.1 * x * x + sin(a) * r,
      .303 * x + .244 * x * x + .15 * cos(a) * r * 1.627 + .303 * sin(6.8 * t + x) * x,
      s * 2.41 * x,
    ]
  }
  for (let i = 0; i <= 15; i++) {
    for (let j = 0; j < 14; j++) {
      const u = i / 15, a = j * TAU / 14, p = point(u, a)
      const tangent = sub(point(min(1, u + .01), a), point(max(0, u - .01), a))
      const n = norm(mul(cross(tangent, sub(point(u, a + .01), point(u, a - .01))), s))
      surface.v(p, n)
    }
  }
  surface.sheet(14, 16, 0, true)
  m.emit(surface.done(), ultramarine)
}
function ferry(m: Model, t: number) {
  skin(m, t, -.308, PI + .308, ultramarine)
  skin(m, t, PI + .308, TAU - .308, cream)
  const trace = (a: number, x1: number, x2: number, r: number, c: Col) => {
    const p = Array.from({ length: 47 }, (_, j) => section(lerp(x1, x2, j / 46), a, t))
    m.tube(p, r, c, 7)
  }
  for (const s of [1, -1]) {
    trace(s === 1 ? -.308 : PI + .308, -4.814, 5.117, .026, mahogany)
    for (let j = 1; j <= 5; j++) {
      trace(s === 1 ? -.308 - j * .209 : PI + .308 + j * .209, -1.721 + j * .183, 5.013, .021, 0xeeb788)
    }
    // Tail strokes propagate from the trunk into two flexible lobes.
    const pivot = section(tailStart, 0, t)[1]
    m.at(tailStart, pivot, 0, () => fluke(m, t, s), 0, 0, .32 * cos(TAU * 1.159 * t - 1.726))
    m.at(
      .119,
      .031,
      s * 1.971,
      () => {
        m.at(-1.267, .017, s * .67, () => m.ball(0, 0, 0, 1.721, .259, .604, ultramarine, 13), s * .447)
        for (let i = 0; i < 5; i++) m.ball(-.449 - .463 * i, .236 - .012 * i, s * (.247 + .181 * i), .13, .065, .084, blue, 6)
      },
      s * .196,
      s * (.568 * sin(t * TAU * 1.23 + .711) + .178),
      .073,
    )
    for (let j = 0; j < 8; j++) {
      const a = .052 + .073 * sin(j * .723)
      const p = section(-3.737 + j * .689, s === 1 ? a : PI - a, t)
      m.at(...p, () => m.dot([0, 0, 0], .058 + .023 * cos(j), 0x6eb2c4, 5))
    }
    for (let i = 0; i < 3; i++) {
      const p = section(2.227 + .181 * i, s > 0 ? -.137 - .031 * (i % 2) : PI + .137 + .031 * (i % 2), t)
      m.dot(p, .052, s > 0 ? 0xf79075 : 0x9be6d6, 5)
    }
    const eye = section(3.126, s > 0 ? .062 : PI - .062, t, .017)
    m.at(...eye, () => {
      const blink = 1 - .957 * exp(-((t - .547) ** 2) / .0001)
      m.ball(0, 0, 0, .248, .299 * blink, .122 * blink, ink(0x131729), 12)
      m.ball(.052, .103 * blink, .116 * blink, .067, .069 * blink, .045 * blink, 0xffffef, 7)
      m.at(-.077, .421, -.05, () => m.ball(0, 0, 0, .208, .041, .068, 0x19446a, 6), 0, 0, .181)
    }, s > 0 ? .324 : PI - .324)
  }
  // Two brass straps hold the village cradle clear of the moving tail.
  for (const x of [-1.536, 1.318]) {
    for (const s of [-1, 1]) {
      const start = section(x, s === 1 ? .17 : PI - .17, t)
      m.rod(start, [x, 2.136, s * 1.188], .086, mahogany)
      m.dot(start, .125, brass)
    }
  }
}
function house(m: Model, w: number, h: number, d: number, c: Col, tile: Col) {
  m.box(0, h * .5, 0, w, h, d, c, .048)
  m.panel(0, h, 0, [[-w * .5, 0], [w * .5, 0], [0, w * .581]], d, c)
  for (const s of [-1, 1]) {
    m.at(
      w * s * .268,
      h + w * .252,
      0,
      () => m.box(0, 0, 0, w * .877, .106, d + .161, tile, .034),
      0,
      0,
      -s * .855,
    )
  }
  m.box(w * .263, h + w * .491, -d * .206, .121, .428, .149, mahogany, .021)
  m.box(w * .263, h + w * .721, -d * .206, .151, .058, .182, copper, .015)
  for (const side of [-1, 1]) {
    for (let k = 0; k < 4; k++) {
      m.at(
        side * w * (.126 + .102 * k),
        h + w * (.514 - .118 * k),
        0,
        () => m.box(0, 0, 0, .097, .059, d + .181, tone(tile, 1.137), .022),
        0,
        0,
        -side * .855,
      )
    }
  }
  windowPane(m, -w * .213, h * .617, d * .502, w * .216, h * .293, ivory, glow(0xffaf4a), 3)
  windowPane(m, w * .213, h * .618, d * .502, w * .216, h * .296, ivory, glow(0xffb43e), 3)
  wheel(m, 0, h + .146, d * .5, .081, .04, 0x853b2b, 14)
  m.box(0, .202, d * .503, w * .246, .426, .079, 0x663034, .022)
  for (const s of [-1, 1]) {
    m.at(s * w * .5, h * .526, 0, () => windowPane(m, 0, 0, 0, d * .331, h * .368, ivory, glow(0xff984a), 3), s * PI * .5)
  }
}
function city(m: Model) {
  const rng = seed(18967)
  m.save(scale(1, .989, .472), () => {
    m.cyl(0, 1.897, 0, 3.368, .492, mahogany, 3.56, 48, .056)
    m.cyl(0, 2.186, 0, 3.617, .144, 0x7e9b57, 3.621, 48, .032)
    m.ring(0, 2.137, 0, 3.613, .076, brass, 56)
    m.ring(0, 1.818, 0, 3.443, .073, brass, 56)
  })
  for (let i = 0; i < 41; i++) {
    const a = i * TAU / 41
    const p: V = [3.505 * cos(a), 2.197, 1.67 * sin(a)]
    const q: V = [3.505 * cos(a + TAU / 41), 2.197, 1.67 * sin(a + TAU / 41)]
    m.rod(p, add(p, [0, .363, 0]), .023, mahogany, .023, 6)
    m.rod(add(p, [0, .299, 0]), add(q, [0, .299, 0]), .019, brass, .019, 6)
    m.dot(add(p, [0, .369, 0]), .037, glow(0xff9329), 4)
    if (i % 2 === 0) m.dot([p[0] * .998, 2.004, p[2] * .998], .066, glow(0xffc346), 5)
  }
  for (const z of [-.689, .695]) {
    for (let i = -2; i <= 2; i++) {
      const x = i * 1.012 + z * .156
      if (z > 0 && i === 1) continue
      m.at(x, 2.253, z, () =>
        house(
          m,
          .774 + .114 * rng(),
          .698 + .289 * rng(),
          .837,
          [0xbc4935, 0xffd481, 0xf49352, 0x4a9b92, 0xe96144][i + 2],
          i % 2 ? 0x1b6173 : 0x943029,
        ), .262 * sin(i * 3 + z * .781))
    }
  }
  for (const x of [-2.827, 2.743]) {
    for (let j = -1; j <= 1; j++) {
      tree(m, x - .085 * cos(j), 2.161, j * .448, 1.061 + rng() * .47, j % 2 ? 0x4d813f : 0x55984d, rng)
    }
  }
  for (let j = 0; j < 5; j++) {
    const x = -.376, y = 2.422 + j * .35, z = -.037
    m.cyl(x, y, z, .434 - j * .028, .353, j % 2 ? ivory : ruby, .428 - j * .029, 20)
  }
  m.cyl(-.376, 4.075, -.037, .531, .145, mahogany, .531, 20, .053)
  m.cyl(-.376, 4.382, -.037, .331, .478, glow(0xffc34d), .331, 12)
  m.cyl(-.376, 4.792, -.037, .532, .367, 0x216275, .025, 16)
  for (let j = 0; j < 8; j++) {
    m.cyl(-.376 + .35 * cos(j * TAU / 8), 4.382, -.037 + .35 * sin(j * TAU / 8), .027, .511, mahogany, .026, 6)
  }
  m.dot([-.376, 5.013, -.037], .081, brass)
  // The grain mill's shuttered sail wheel is wound by the relative wind.
  m.cyl(1.191, 2.851, .683, .471, 1.232, 0xf9ae67, .343, 18)
  m.cyl(1.191, 3.661, .683, .514, .424, mahogany, .041, 16)
}
function wind(m: Model, t: number) {
  m.at(
    1.191,
    3.387,
    1.229,
    () => {
      for (let i = 0; i < 4; i++) {
        m.at(
          0,
          0,
          0,
          () => {
            m.box(0, .474, 0, .053, .946, .047, mahogany, .019)
            m.box(.102, .653, .013, .191, .586, .034, ivory, .014)
            for (let j = 0; j < 5; j++) m.box(.096, .376 + .136 * j, .038, .22, .025, .031, mahogany, .009)
          },
          0,
          0,
          PI * i / 2,
        )
      }
      wheel(m, 0, 0, .05, .122, .128, brass, 16, .04)
    },
    0,
    0,
    t * TAU * 1.647,
  )
  for (let i = 0; i < 9; i++) {
    const a = fract(t * 1.673 + i / 9), r = (.05 + .164 * sin(a * PI)) * (1 - a * .88)
    m.ball(-1.617 - a * 2.032, 3.523 + .896 * a + .068 * sin(a * 6 + i), .542, r * 1.53, r, r, 0xfff3dc, 6)
  }
}
function aerostat(m: Model, c: Col) {
  const profile: Profile[] = []
  for (let i = 0; i <= 17; i++) {
    const h = PI * i / 17
    profile.push([sin(h) * (1 + .188 * sin(h)), cos(h) * 1.49 - .168 * sin(h * 2)])
  }
  profile.reverse()
  for (let j = 0; j < 12; j++) m.emit(turn(profile, 4, j * TAU / 12, TAU / 12), j % 2 ? c : 0xffe6b1)
  m.ring(0, -1.361, 0, .324, .046, brass, 18)
  m.box(0, -2.003, 0, .673, .416, .641, mahogany, .067)
  m.box(0, -1.801, 0, .718, .128, .695, brass, .033)
  for (const s of [-1, 1]) {
    for (const j of [-1, 1]) m.rod([s * .303, -1.756, j * .301], [s * .433, -1.122, j * .432], .022, mahogany, .022, 6)
  }
}
export function film(lens: Lens, t: number) {
  const phase = TAU * 1.159 * t, climb = smooth(.021, .92, t)
  const m = lens.begin({
    target: [-.164, 1.528 + .249 * sin(phase), .159],
    span: 17.641 - 2.176 * sin(t * PI),
    pitch: .049 + .268 * climb,
    yaw: .667 - .973 * climb,
    distance: 32,
    sky: 0x6ab1d4,
    ground: 0xffa578,
    horizon: 1.169,
    sun: [-.411, .852, .812],
    direct: [1.171, .96, .74],
    ambient: [.899, .939, 1.147],
    bounce: [1.395, .782, .623],
    softness: .068,
    vignette: .133,
    warmth: .028,
    haze: .105,
    hazeStart: -2.162,
    fog: 0xffceb4,
    focus: .432,
    slab: 1.394,
    aperture: 1.213,
    glow: 1.048,
  })
  m.at(
    .17,
    .227 * sin(phase),
    0,
    () => {
      ferry(m, t)
      m.memo('wharf', () => city(m))
      wind(m, t)
    },
    .06 * sin(phase),
    0,
    .051 * cos(phase),
  )
  // The pennants trail from the edge of the same moving deck as the houses.
  m.at(
    .17,
    .227 * sin(phase),
    0,
    () => {
      const points: V[] = []
      for (let i = 0; i < 21; i++) {
        const u = i / 20,
          p: V = [
            -3.166 - u * 3.838,
            2.331 + .285 * sin(8.01 * u - 10.16 * t) * u - .648 * sin(u * PI),
            .176 + .171 * sin(u * 7 + 4 * t),
          ]
        points.push(p)
        if (i === 0 || i % 3) continue
        m.at(
          ...p,
          () => m.panel(0, -.011, 0, [[-.113, 0], [.114, 0], [-.118, -.328]], .035, i % 2 ? ruby : 0xf8b749),
          .464 * cos(i + 7 * t),
          .323 * sin(t * 4 + i),
          .31 * cos(7 * t + i),
        )
      }
      m.tube(points, .018, 0x6a422e, 6)
    },
    .06 * sin(phase),
    0,
    .051 * cos(phase),
  )
  const rng = seed(4710)
  for (let i = 0; i < 24; i++) {
    const x = -14 + rng() * 37 - 10.89 * t, z = -4.817 - rng() * 13.716, y = -5.811 + rng() * 2.526
    cloud(m, x, y, z, 1.794 + 2.259 * rng(), i % 2 ? 0xffead5 : 0xffdbbe, i)
  }
  for (let i = 0; i < 9; i++) {
    const x = 18.42 * rng() - 6 - t * 16, z = 2.822 + rng() * 4.823
    cloud(m, x, -4.17 + rng() * .762, z, 1.586 + 1.31 * rng(), 0xffe6cd, i)
  }
  for (let i = 0; i < 4; i++) {
    const x = [-9.036, 1.917, 11.29, 15.928][i] - 11.381 * t, y = 1.261 + i * .685 + 2.164 * sin(t * 2 + i * .642)
    m.at(
      x,
      y,
      -7.643 - i * .463,
      () =>
        m.save(
          scale(i === 2 ? .857 : 1.136),
          () => m.memo('balloon' + i, () => aerostat(m, [0xd36142, ruby, 0x438c7b, 0x9e4153][i])),
        ),
      .453 * i,
      .062 * cos(4 * t + i),
      .137 * sin(6 * t + i),
    )
  }
}

export function grade(lens: Lens, t: number) {
  const { width: w, height: h, data, depth } = lens
  const sx = w * (.168 - .119 * t), sy = h * (.197 + .302 * t)
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      const z = depth[(h - y - 1) * w + x], j = (y * w + x) * 3
      const a = (x - sx) / h, b = (y - sy) / h, d = a * a + b * b
      const haze = sat((-z - 2) * .143), halo = (.161 + .767 * haze) * .013 / (.017 + d)
      const sun = z < -65 ? smooth(.0072, .0067, d) : 0
      data[j] = min(255, lerp(data[j] + halo * 147, 255, sun))
      data[j + 1] = min(255, lerp(data[j + 1] + halo * 76, 251, sun))
      data[j + 2] = min(255, lerp(data[j + 2] + halo * 14, 205, sun))
    }
  }
}
