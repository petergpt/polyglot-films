/** Last Ride. Every carving and light has a partner half a revolution away. */
import { Lens } from './lens.ts'
import { Model, turn } from './mesh.ts'
import type { Profile } from './mesh.ts'
import { cos, cubic, enamel, exp, glass, glow, hash, loop as ease, PI, ring, sin, TAU } from './math.ts'

import { brass, coal, copper, hoop, ivory, pin, ruby, wheel } from './props.ts'
export const loop = true
const crimson = enamel(0xbe2138),
  navy = 0x211d46,
  cyan = enamel(0x0a7980),
  mauve = 0x73416a,
  bulb = glow(0xffad42),
  milk = 0xffeacf
function swan(m: Model, i: number) {
  const black = i === 2,
    feathers = black ? 0x211e49 : milk,
    edge = black ? 0x52437e : 0xffd9ba,
    trim = [crimson, cyan, 0xe3b255, mauve][i]
  m.ball(0, 0, 0, .912, .404, .422, enamel(feathers), 11)
  const curve = cubic([.471, .093, 0], [1.175, .226, 0], [.412, 1.187, 0], [.967, 1.079, 0], 19)
  m.tube(curve, curve.map((_, i) => .122 + .161 * exp(-i * .279) + .017 * sin(i / 19 * PI)), enamel(feathers), 13)
  m.ball(.953, 1.103, 0, .236, .19, .191, enamel(feathers), 10)
  m.at(
    1.193,
    1.024,
    0,
    () => {
      m.ball(.044, 0, 0, .238, .073, .109, 0xff7131, 6)
      m.ball(-.033, .064, 0, .078, .082, .122, 0x412032, 6)
    },
    0,
    0,
    -.354,
  )
  m.cyl(.904, 1.306, 0, .09, .083, brass, .116, 12, .017)
  for (let j = 0; j < 5; j++) m.dot([.904 + .092 * cos(j * TAU / 5), 1.371, .092 * sin(j * TAU / 5)], .035, brass, 4)
  for (const s of [-1, 1]) {
    m.dot([1.012, 1.143, s * .169], .034, black ? ivory : coal, 5)
    m.at(
      -.214,
      .093,
      s * .329,
      () => {
        m.ball(-.132, .032, 0, .645, .256, .126, enamel(edge), 8)
        for (let j = 0; j < 7; j++) {
          const x = -.578 + .096 * j, h = .239 - j * .042
          m.at(
            x,
            h,
            s * .094,
            () => m.ball(0, 0, 0, .429 - j * .014, .088, .094, j % 2 ? edge : feathers, 6),
            0,
            0,
            -.51 + j * .039,
          )
        }
        m.at(.157, .065, s * .164, () => {
          wheel(m, 0, 0, 0, .201, .092, brass, 14, .031)
          wheel(m, 0, 0, s * .046, .143, .061, trim, 14, .028)
          pin(m, 0, 0, s * .09, .066, brass)
        })
      },
      0,
      -s * .185,
      0,
    )
  }
  m.at(-.842, .132, 0, () => m.ball(0, 0, 0, .343, .107, .296, feathers, 8), 0, 0, -.606)
  m.box(-.112, .376, 0, .638, .136, .539, trim, .067)
  m.box(-.112, .311, 0, .698, .096, .568, brass, .04)
  m.at(-.407, .494, 0, () => m.box(0, 0, 0, .126, .348, .557, trim, .063), 0, 0, .171)
  m.rod([-.084, -.454, -.302], [-.084, -.454, .302], .048, brass)
}
function festoon(m: Model) {
  m.cyl(0, .536, 0, 4.862, .437, navy, 4.912, 84, .124)
  m.cyl(0, .774, 0, 4.811, .179, 0x914023, 4.814, 84, .071)
  m.ring(0, .377, 0, 4.88, .093, brass, 80)
  m.ring(0, .729, 0, 4.856, .071, brass, 80)
  for (let j = 0; j < 6; j++) m.ring(0, .864, 0, 1.633 + j * .573, .018, brass, 64, 4)
  for (let i = 0; i < 64; i++) {
    const a = i * TAU / 64
    m.dot(ring(4.892, a, .553), .082, i % 4 === 0 ? glow(0xe64531) : bulb, 5)
    m.rod(ring(1.326, a, .851), ring(4.655, a, .851), .014, 0x4c1c26, .014, 5)
  }
  m.cyl(0, 2.797, 0, 1.558, 3.9, crimson, 1.558, 24)
  for (const y of [.913, 1.172, 3.958, 4.295]) {
    m.cyl(0, y, 0, 1.713, .251, brass, 1.713, 32, .077)
    m.ring(0, y, 0, 1.714, .074, navy, 32)
  }
  for (let i = 0; i < 12; i++) {
    m.at(0, 0, 0, () => {
      m.box(0, 2.628, 1.541, .667, 2.349, .112, cyan, .056)
      m.ball(0, 2.651, 1.607, .294, .959, .084, glass(0x115771), 9)
      for (const s of [-1, 1]) m.rod([.342 * s, 1.314, 1.572], [.342 * s, 3.958, 1.572], .053, brass)
      for (let j = 0; j < 8; j++) m.dot([.339, 1.584 + j * .307, 1.647], .041, bulb, 4)
    }, i * TAU / 12)
  }
  m.cyl(0, 4.397, 0, 4.883, .142, 0x9e4135, 4.883, 72)
  m.cyl(0, 4.738, 0, 4.951, .614, crimson, 4.927, 72)
  for (let i = 0; i < 20; i++) {
    const a = TAU * i / 20
    const profile: Profile[] = [
      [4.963, 4.971],
      [4.821, 5.161],
      [3.941, 5.277],
      [3.124, 5.572],
      [1.892, 6.067],
      [.816, 6.537],
      [.268, 6.861],
      [0, 6.93],
    ]
    m.emit(turn(profile, 5, a, TAU / 20), i % 2 ? crimson : ivory)
    m.tube(profile.slice(0, 7).map(([r, y]) => ring(r, a, y + .021)), .037, brass, 6)
    m.at(0, 0, 0, () => {
      m.ball(0, 4.508, 4.952, .797, .453, .148, i % 2 ? navy : cyan, 9)
      hoop(m, 0, 4.577, 5.123, .286, .057, brass, 17, 5)
      m.at(0, 4.589, 5.141, () => m.box(0, 0, 0, .334, .334, .086, i % 2 ? ivory : crimson, .039), 0, 0, PI / 4)
      pin(m, 0, 4.589, 5.22, .069, bulb)
      for (let j = -3; j <= 3; j++) {
        m.dot([j * .213, 4.134 + .233 * (j / 3) ** 2, 5.06], .052, j % 2 ? bulb : glow(0xff6921), 5)
      }
      m.cyl(.766, 4.383, 4.908, .089, .912, brass, .06, 8)
      m.dot([.766, 3.913, 4.908], .097, bulb, 5)
    }, a)
  }
  for (const y of [4.916, 5.097]) m.ring(0, y, 0, 4.939, .076, brass, 76)
  m.ball(0, 6.914, 0, .331, .418, .331, brass, 12)
  m.cyl(0, 7.508, 0, .044, 1.097, brass)
}
function fairground(m: Model) {
  m.box(0, -.261, 0, 39, .263, 34, 0x272044)
  for (let x = -9; x <= 9; x++) {
    for (let z = -7; z <= 6; z++) {
      if (x * x + z * z < 23) continue
      m.box(x * 1.05, -.143, z * 1.05, 1.026, .044, 1.026, (x + z) % 2 ? 0x4d3360 : 0x34284a, .017)
    }
  }
  for (let j = 0; j < 4; j++) {
    m.cyl(0, -.121 + j * .112, 0, 5.84 - j * .226, .16, j % 2 ? navy : copper, 5.84 - j * .226, 76, .044)
  }
  for (let i = 0; i < 64; i++) m.dot(ring(5.597, TAU * i / 64, .088), .077, glow(0xf6552d), 4)
  for (let i = 0; i < 9; i++) {
    const x = (i - 4) * 3.918, z = -9.432 - .631 * hash(i)
    m.box(x, .863, z, 3.498, 1.998, 2.591, i % 2 ? 0x5d264f : 0x194966, .125)
    for (let j = 0; j < 9; j++) {
      const u = x - 1.631 + j * .411
      m.box(u, 1.131, z + 1.386, .376, .92, .186, j % 2 ? ivory : crimson, .051)
      m.dot([u, 2.187, z + 1.792], .097, bulb, 5)
    }
    for (let j = 0; j < 12; j++) {
      m.emit(turn([[2.317, 1.853], [.131, 3.959]], 3, j * TAU / 12, TAU / 12), j % 2 ? crimson : ivory, [
        1,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        1,
        x,
        0,
        z,
      ])
    }
  }
  for (const s of [-1, 1]) {
    for (let i = 0; i < 8; i++) {
      const x = s * (6.494 + i * .075), z = 4.139 - i * 1.39
      m.cyl(x, 1.334, z, .079, 2.691, navy, .068, 10)
      m.ball(x, 2.784, z, .158, .196, .158, glow(0xff923b), 6)
      m.cyl(x, 3.077, z, .256, .192, brass, 0, 12)
    }
  }
  for (let i = 0; i < 146; i++) {
    const x = hash(581 + i) * 33 - 16, y = hash(i + 319) * 12 + 1.311
    m.dot([x, y, -11.282], .015 + .045 * hash(i * 131), glow(0xffdbc1), 4)
  }
}
export function film(lens: Lens, t: number) {
  const rise = ease(t), angle = t * PI, phase = t * TAU
  const m = lens.begin({
    target: [.891 * sin(phase), 2.472 + 1.112 * rise, 3.836 * (1 - rise)],
    span: 7.716 + 10.497 * rise,
    pitch: .049 + .148 * rise,
    yaw: .207 * sin(phase - .374),
    distance: 26,
    sun: [-.299, .628, 1.211],
    sky: 0x0c0e31,
    ground: 0x331539,
    ambient: [1.016, .855, 1.09],
    direct: [1.248, .989, .769],
    bounce: [1.433, .563, .411],
    fill: .971,
    directGain: 1.016,
    glow: 1.086,
    vignette: .362,
    aperture: 1.534,
    slab: .964,
    haze: .057,
    hazeStart: -3.384,
    fog: 0x201238,
    focus: .75 + 1.213 * rise,
    contrast: 1.094,
  })
  m.memo('fair', () => fairground(m))
  m.panel(0, 7.771, 0, [[0, -.287], [0, .277], [1.224, .429], [.899, .132], [1.166, -.082]], .076, crimson)
  for (const j of [-1, 1]) {
    m.at(j * 9.473, 4.549, -10.722, () => {
      for (const s of [-1, 1]) m.rod([s * 2.421, -4.889, 0], [0, 0, 0], .083, 0x78506a)
      m.at(
        0,
        0,
        0,
        () => {
          hoop(m, 0, 0, 0, 2.873, .087, copper, 48)
          hoop(m, 0, 0, 0, 2.529, .039, ivory, 48)
          for (let i = 0; i < 12; i++) {
            const a = i * TAU / 12
            m.rod([0, 0, 0], [2.898 * cos(a), 2.898 * sin(a), 0], .027, copper, .027, 5)
            m.dot([cos(a) * 2.855, sin(a) * 2.855, .041], .123, i % 2 ? bulb : glow(0xff372d), 4)
            m.at(
              2.879 * cos(a),
              2.879 * sin(a),
              .067,
              () => {
                m.cyl(0, -.351, 0, .217, .287, i % 2 ? ruby : cyan, .294, 10)
                m.cyl(0, -.179, 0, .291, .078, bulb, .291, 10)
                for (const s of [-1, 1]) m.rod([s * .225, -.185, 0], [0, .033, 0], .028, brass, .024, 5)
              },
              0,
              0,
              phase / 3,
            )
          }
        },
        0,
        0,
        -phase * .3333333333333,
      )
    })
  }

  m.at(0, 0, 0, () => m.memo('canopy', () => festoon(m)), angle)
  for (let i = 0; i < 8; i++) {
    m.at(0, 0, 0, () => {
      m.cyl(0, 2.602, 3.557, .061, 3.527, brass, .061, 12)
      for (const h of [.958, 1.19, 3.897, 4.121]) m.cyl(0, h, 3.557, .123, .161, brass, .123, 12, .034)
      const cycle = phase * 2 + i * PI / 2
      m.at(
        .114,
        1.956 + .421 * sin(cycle),
        3.555,
        () => m.memo('swan' + i % 4, () => swan(m, i % 4)),
        0,
        0,
        .087 * cos(cycle),
      )
    }, i * TAU / 8 + angle)
  }
}
