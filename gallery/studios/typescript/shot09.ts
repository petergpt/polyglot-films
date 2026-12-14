/** Right of Way. A side-pivot road bridge folds flat against the quay. */
import { Lens } from './lens.ts'
import { Model } from './mesh.ts'
import type { Section } from './mesh.ts'
import {
  abs,
  cos,
  enamel,
  fract,
  glass,
  glow,
  hash,
  lerp,
  metal,
  PI,
  ring,
  seed,
  sin,
  smooth,
  TAU,
  velvet,
  water,
} from './math.ts'
import type { Col, V } from './math.ts'
import { axle, brass, currents, hoop, ivory, ruby, steel, tree, wheel, windowPane } from './props.ts'

const iron = 0x184845, lead = metal(0x5c7580), navy = 0x1c3141, tiles = 0xe7c299, amber = 0xf7bd23, white = 0xfff0cf
const pivot = 2.564
function guildhouse(m: Model, rng: () => number, index: number) {
  const wh = 2.134, h = 2.667 + 1.365 * rng(), brick = [0xb64a31, 0xe68751, 0x93483d, 0xe2af6e, 0x775248][index % 5]
  m.box(0, h * .5, 0, wh, h, 2.753, brick, .049)
  const top: Section[] = [
    [-1.067, -.044],
    [-1.067, .154],
    [-.872, .154],
    [-.872, .391],
    [-.623, .391],
    [-.623, .689],
    [-.379, .689],
    [-.379, .991],
    [.379, .991],
    [.379, .689],
    [.623, .689],
    [.623, .391],
    [.872, .391],
    [.872, .154],
    [1.067, .154],
    [1.067, -.044],
  ]
  m.panel(0, h, 1.324, top, .173, brick)
  m.box(0, h + .949, 1.329, .894, .102, .312, white, .032)
  for (const s of [-1, 1]) {
    m.at(
      .527 * s,
      h + .317,
      0,
      () => m.box(0, 0, 0, 1.533, .177, 2.737, index % 2 ? 0x9d4934 : 0x374952, .041),
      0,
      0,
      -s * .647,
    )
    for (let k = 0; k < 3; k++) m.box(s * (.99 - .249 * k), h + .133 + k * .259, 1.427, .282, .078, .173, white, .021)
  }
  wheel(m, 0, h + .387, 1.453, .213, .129, white, 20, .037)
  wheel(m, 0, h + .387, 1.521, .143, .062, glass(0x364355), 16, .016)
  for (let j = 0; j < 3; j++) {
    for (let i = -1; i <= 1; i++) {
      windowPane(m, i * .621, .529 + j * (h - .926) * .5, 1.381, .399, .616, white, glass(index % 2 ? 0x476a70 : 0x315466), 1)
    }
  }
  for (let j = 0; j < 9; j++) {
    m.at(
      (j - 4) * .234,
      1.181,
      1.704,
      () => m.box(0, 0, 0, .247, .093, .841, j % 2 ? white : index % 2 ? 0xc23d2f : iron, .026),
      0,
      .367,
    )
    m.box((j - 4) * .234, .954, 2.087, .247, .186, .066, j % 2 ? white : index % 2 ? 0xc23d2f : iron, .031)
  }
  m.box(.551, h + .556, -.257, .387, .989, .341, 0x763a33, .033)
  m.box(.55, h + 1.091, -.257, .469, .138, .443, white, .036)
}
function banks(m: Model) {
  const rng = seed(87279)
  m.box(0, -.48, 0, 37, .96, 15, water(0x338e94))
  for (const s of [-1, 1]) {
    m.box(0, .093, s * 8.819, 37, 1.034, 10.316, 0x9c634d, .081)
    m.box(0, .612, s * 9.186, 37, .171, 10.662, 0xe2b793, .022)
    m.box(0, .741, s * 8.751, 2.276, .137, 12.511, 0x535a61, .061)
    for (let i = 0; i < 13; i++) m.box(0, .817, s * (3.61 + i * .69), .057, .031, .352, white, .012)
    for (let i = -20; i <= 20; i++) {
      const x = i * .781
      if (abs(x) > 1.152) m.box(x, .62, s * 3.779, .755, .172, .479, tiles, .032)
      if (abs(x) < 1.33) continue
      for (let j = 0; j < 6; j++) m.box(x, .681, s * (4.235 + j * .472), .749, .061, .448, j % 2 ? 0xe6bc92 : 0xd5a77d, .021)
      if (i % 2 === 0) {
        m.cyl(x, .783, s * 3.777, .062, .319, iron, .062, 7)
        m.cyl(x, .979, s * 3.777, .102, .078, iron, .102, 10, .032)
      }
      if (i % 3 === 0) {
        m.rod([x, .073, s * 3.588], [x, .67, s * 3.588], .061, 0x673729, .061, 8)
        hoop(m, x, .361, s * 3.527, .183, .076, navy, 14, 6)
      }
    }
    for (let j = 0; j < 6; j++) {
      for (const u of [-1, 1]) {
        const x = u * (2.85 + j * 2.188)
        m.at(x, .677, s * 8.522, () => guildhouse(m, rng, abs(j + (u < 0 ? 1 : 3) + (s < 0 ? 2 : 1))), s < 0 ? 0 : PI)
        if (j % 2 === 0) {
          tree(m, x, .703, s * 4.956, 1.737 + rng() * .639, [0xe35d28, 0xd89832, 0x988738][j / 2], rng)
          m.box(x, .732, s * 4.956, 1.362, .139, 1.041, 0x865532, .046)
        } else {
          for (const k of [-1, 1]) {
            m.box(x + k * .484, .952, s * 4.346, .09, .502, .542, iron, .026)
            m.box(x + k * .484, 1.189, s * 4.563, .097, .569, .126, iron, .021)
          }
          for (let k = 0; k < 3; k++) m.box(x, 1.134, s * (4.138 + .155 * k), 1.379, .079, .138, 0x955536, .024)
          m.box(x, 1.382, s * 4.592, 1.378, .248, .08, 0x9f5933, .032)
        }
        m.cyl(x - .623, 1.523, s * 4.891, .038, 1.651, iron, .038, 7)
        m.cyl(x - .623, 2.41, s * 4.891, .133, .367, 0xffd56b, .162, 6)
        m.cyl(x - .623, 2.676, s * 4.891, .219, .189, iron, .036, 6)
      }
    }
    m.box(0, .231, s * 3.309, 2.49, .889, 1.471, 0x995334, .04)
    for (const q of [-1, 1]) {
      m.box(q * 1.145, .754, s * 3.242, .204, .194, 1.328, white, .033)
      m.box(q * 1.144, 1.016, s * 3.484, .282, .731, .267, iron, .066)
      m.ball(q * 1.141, 1.441, s * 3.484, .127, .184, .127, 0xffdb66, 6)
    }
  }
  m.cyl(0, .276, -pivot, 1.064, .711, iron, 1.075, 32, .076)
  m.box(0, .327, -16.071, 43, .711, 7.533, 0xcaa785)
  m.box(0, .706, -14.316, 42, .108, 2.797, 0x626977)
  for (const s of [-1, 1]) {
    for (let j = 0; j < 7; j++) {
      const x = s * (2.593 + j * 2.341)
      tree(m, x, .592, -11.512, 2.046 + 1.273 * rng(), j % 2 ? 0xb87931 : 0x907d3c, rng)
      m.box(x, 2.337, -17.864, 2.317, 3.671, 2.651, j % 2 ? 0xc66943 : 0xad4e38, .037)
      for (let k = 0; k < 2; k++) m.box(x, k + 2.458, -16.502, 1.814, .449, .103, 0x254151, .043)
    }
  }
  m.box(0, .769, -14.986, 2.283, .103, 8.848, 0x535a61, .041)
  // Moored punts and their varnished ribs give scale to the opposite banks.
  for (const s of [-1, 1]) {
    for (let k = 0; k < 3; k++) {
      m.at(s * (-4.416 - k * 3.032), .105, s * (-2.95), () => {
        m.ball(0, .071, 0, 1.323, .216, .414, k % 2 ? ruby : 0x1f7390, 12)
        m.ball(0, .177, 0, 1.173, .176, .343, 0xae754b, 10)
        for (const i of [-1, 0, 1]) m.box(i * .594, .354, 0, .153, .055, .641, ivory, .021)
        for (const u of [-1, 1]) m.rod([u * .84, .298, 0], [u * 1.241, .428, -.773 * s], .017, 0xffe3b3, .017, 6)
      }, .044 * s)
    }
  }
  m.box(-1.95, 1.288, -4.161, 1.198, 1.326, 1.083, iron, .041)
  for (const j of [-1, 0, 1]) m.box(-1.954 + j * .366, 1.657, -3.604, .312, .423, .056, glass(0x77b4c2), .013)
  m.box(-1.95, 1.957, -4.161, 1.333, .137, 1.265, ivory, .044)
  m.box(-1.95, 2.093, -4.161, 1.394, .182, 1.257, 0xd05039, .079)
  m.cyl(-1.984, 2.394, -4.116, .052, .46, iron, .052, 8)
  m.dot([-1.984, 2.612, -4.116], .128, amber, 6)
  for (let i = 0; i < 34; i++) {
    const x = 7.126 * sin(i * 72.074) + 4.187
    m.ball(x, .011, -3.488 + .167 * sin(i), .16 + hash(i) * .351, .014, .042, 0x1d7775, 4)
  }
}
function bridge(m: Model, t: number) {
  const open = smooth(.057, .313, t) - smooth(.611, .838, t)
  const blocked = smooth(0, .08, t) - smooth(.828, .892, t)
  m.at(0, .74, -pivot, () => {
    const d = 2 * pivot
    m.box(0, -.088, d / 2, 2.062, .265, d, iron, .031)
    m.box(0, .017, d / 2, 1.862, .071, d, 0x5b6167, .019)
    for (let i = 0; i < 8; i++) m.box(0, .061, .35 + i * .632, .059, .021, .355, white, .009)
    for (const s of [-1, 1]) {
      m.box(s * .977, .04, d / 2, .18, .164, d, white, .024)
      m.box(s * 1.005, .571, d / 2, .099, .092, d, iron, .019)
      m.box(s * 1.005, .21, d / 2, .098, .071, d, iron, .019)
      for (let i = 0; i < 10; i++) {
        m.box(s * 1.006, .334, i * d / 9, .078, .537, .074, iron, .013)
        if (i !== 9) m.beam([s * 1.006, .198, i * d / 9], [s * 1.006, .563, (i + 1) * d / 9], .045, .042, iron)
      }
    }
    m.cyl(0, .074, 0, .516, .096, lead, .514, 24, .043)
    m.ring(0, .131, 0, .418, .033, brass, 20)
    for (let j = 0; j < 8; j++) m.dot(ring(.307, TAU * j / 8, .133), .041, steel, 4)
  }, PI * .5 * open)
  for (const s of [-1, 1]) {
    m.at(s * 1.178, 1.263, s * 3.177, () => {
      m.box(0, -.173, 0, .174, .716, .256, amber, .046)
      m.at(
        0,
        0,
        0,
        () => {
          for (let i = 0; i < 9; i++) m.box(-s * (i + .496) * .236, 0, 0, .238, .088, .102, i % 2 ? white : ruby, .013)
        },
        0,
        0,
        -s * (1 - blocked) * 1.451,
      )
      m.dot([0, .18, 0], .109, blocked > .3 ? glow(0xff3411) : glow(0x58d353), 6)
    })
  }
}
function motor(m: Model, t: number, s: number, c: Col, offset: number) {
  const travel = 2.286 * (1 - smooth(-.028, .203, t)) - 5.194 * smooth(.854, 1.042, t)
  m.at(.539 * s, .79, s * (4.559 + offset + travel), () => {
    m.box(0, .303, 0, .792, .366, 1.591, c, .111, 2)
    m.box(0, .59, -.107, .713, .477, .918, glass(0x2e5061), .155, 2)
    m.box(0, .783, -.117, .698, .111, .897, c, .054)
    for (const i of [-1, 1]) {
      m.box(i * .36, .591, -.084, .044, .338, .081, c, .019)
      m.box(i * .214, .356, .794, .19, .111, .06, ivory, .027)
      for (const j of [-1, 1]) {
        axle(m, i * .38, .178, .494 * j, .18, .161, navy, 16, .039)
        axle(m, i * .47, .178, .494 * j, .091, .045, steel, 12, .017)
      }
    }
  }, s > 0 ? PI : 0)
}
function tug(m: Model) {
  const shape: Section[] = [[-1.964, -.69], [.948, -.69], [1.655, -.509], [2.071, 0], [1.655, .509], [.948, .69], [
    -1.964,
    .69,
  ]]
  m.at(0, .131, 0, () => m.panel(0, 0, 0, shape, .583, navy), 0, PI / 2)
  m.at(0, .398, 0, () => m.panel(0, 0, 0, shape, .147, ruby), 0, PI / 2)
  m.at(0, .474, 0, () => m.panel(0, 0, 0, shape.map(([u, v]) => [u * .969, v * .911]), .037, 0xb2744b), 0, PI / 2)
  m.box(.473, .882, 0, 1.191, .853, 1.084, white, .076)
  for (const s of [-1, 1]) {
    for (let j = 0; j < 3; j++) m.box(.109 + j * .376, 1.096, s * .546, .292, .263, .037, glass(0x143e4d), .018)
    for (let j = 0; j < 5; j++) {
      const x = -1.653 + j * .692
      hoop(m, x, .302, s * .697, .167, .076, navy, 16, 6)
      m.rod([x, .303, s * .738], [x, .54, s * .654], .022, white, .028, 6)
    }
    m.box(1.076, 1.097, s * .246, .029, .269, .411, glass(0x1d4658), .013)
  }
  m.box(.474, 1.357, 0, 1.339, .136, 1.221, enamel(amber), .047)
  m.cyl(.771, 1.621, .035, .042, .512, iron, .042, 7)
  m.dot([.771, 1.911, .032], .091, ruby, 5)
  m.cyl(-.522, .902, 0, .244, .814, amber, .217, 20, .032)
  m.cyl(-.522, 1.296, 0, .263, .239, navy, .263, 20, .031)
  for (const x of [-1.519, -1.027]) {
    for (const s of [-1, 1]) {
      m.box(x, .744, .247 * s, .44, .46, .434, x === -1.519 ? 0xf6903c : 0x21898a, .043)
      m.box(x, .751, .247 * s, .083, .459, .447, white, .022)
    }
  }
  const line: V[] = [[1.24, .706, -.573], [1.578, .713, -.481], [1.896, .691, 0], [1.578, .713, .481], [1.24, .706, .573]]
  m.tube(line, .024, white, 7)
  for (const v of line) m.rod(v, [v[0], .489, v[2]], .021, white, .021, 6)
}
export function film(lens: Lens, t: number) {
  const x = lerp(-8.093, 14.76, t)
  const m = lens.begin({
    target: [1.543 * sin(PI * (t - .432)), .801, -1.193 + .531 * sin(PI * t)],
    span: 19.223 + 3.798 * cos(TAU * t),
    pitch: .668 + .248 * sin(PI * t),
    yaw: .551 - .953 * t,
    distance: 37,
    sun: [-.564, 1, .237],
    ambient: [.929, .975, 1.073],
    direct: [1.109, .959, .836],
    bounce: [1.226, .788, .56],
    contrast: 1.088,
    vignette: .194,
    haze: .037,
    focus: .18,
    slab: 1.088,
    aperture: 1.428,
  })
  m.memo('quays', () => banks(m))
  bridge(m, t)
  currents(m, t, 0, -15, 15, -3.511, 3.612, 228, 0x64bfc2, 'x')
  for (const s of [-1, 1]) {
    motor(m, t, s, s === 1 ? enamel(0xe93722) : enamel(0xfcae2e), 0)
    motor(m, t, s, s === 1 ? enamel(0x306a7a) : ivory, 2.309)
  }
  m.at(x, .047 * sin(6 * PI * t), .498, () => m.memo('tug', () => tug(m)), 0, .029 * sin(13 * t), .022 * cos(t * 16))
  for (let i = 0; i < 8; i++) {
    const a = fract(i / 8 + 2.724 * t), r = .097 + .145 * sin(a * PI)
    m.ball(x - .522 - a * 2.318, 1.613 + .983 * a, .493 + .061 * sin(9 * a), r * 1.239, r, r, velvet(0xf7e6d1), 6)
  }
  for (const s of [-1, 1]) {
    for (let i = 0; i < 57; i++) {
      const a = fract(hash(i * 14 + 36) + t * 1.398),
        x0 = x + 1.784 - a * 6.786,
        z = .478 + s * (.376 + 1.893 * a + .177 * hash(i * 218))
      const r = .043 + .109 * hash(53 * i + 66)
      m.ball(x0, .013, z, r * 1.619, .033, r * .587, i % 2 ? 0xace5d9 : 0x6ac5bf, 4)
    }
  }
}
