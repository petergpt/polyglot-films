import { Model } from './mesh.ts'
import { Lens } from './lens.ts'
import { abs, cos, cubic, enamel, glow, hash, metal, PI, ring, seed, sin, smooth, TAU, tone } from './math.ts'
import type { V } from './math.ts'
import { copper, pebble, pin, valley, wheel } from './props.ts'
import { bandRed, bone, dark, hematite, lamp, navy, paper, petrol, pilot, red, rim, tin } from './palette.ts'
import { machine } from './sorter.ts'
import { clerk } from './clerk.ts'
import { camera } from './motion.ts'
import { mail } from './crane.ts'

function packageBox(m: Model, x: number, y: number, z: number, w: number, h: number, d: number, i: number) {
  const tint = i % 2 ? 0xba6032 : 0xe3a055, bow = i % 3 === 0 ? red : i % 3 === 1 ? petrol : bone
  m.at(x, y + .5 * h, z, () => {
    m.box(0, 0, 0, w, h, d, tint, .041)
    m.box(0, .387 * h, 0, w + .034, .177 * h, d + .031, tone(tint, 1.131), .026)
    m.box(0, 0, 0, .1 * w, h + .029, d + .061, bow, .015)
    m.box(0, 0, 0, w + .049, h + .037, .099 * d, bow, .017)
    m.at(-.214 * w, .111 * h, d / 2 + .027, () => m.box(0, 0, 0, .227 * w, .261 * h, .021, paper, .006), 0, 0, .15)
    m.dot([-.182 * w, .109 * h, d / 2 + .046], .033, red, 5)
  }, .107 * sin(i * 11))
}
function depot(m: Model) {
  m.box(0, .301, .117, 9.51, .601, 4.049, petrol, .218, 3)
  m.box(0, .653, .017, 9.438, .188, 4.25, rim, .082)
  m.box(0, .786, .017, 9.313, .137, 4.166, enamel(0x146174), .062)
  for (let i = -18; i <= 18; i++) {
    const x = i * .244
    m.box(x, .343, 2.093, .164, .422, .097, dark, .038)
    pin(m, x, .622, 2.131, .034, copper)
  }
  for (const s of [-1, 1]) {
    for (let j = 0; j < 6; j++) {
      const x = (3.247 + j * .247) * s
      m.at(x, .701, 2.157, () => m.box(0, 0, 0, .12, .167, .043, j % 2 ? bandRed : paper, .012), 0, 0, .468)
    }
    m.box(s * 3.497, .973, 1.743, 1.812, .191, .316, navy, .079)
    for (let i = 0; i < 6; i++) pin(m, s * (2.863 + i * .266), .971, 1.921, .057, i % 2 ? lamp : rim)
  }
  for (let i = 0; i < 3; i++) {
    packageBox(m, -3.882 + .119 * i, .852 + .381 * i, .119, .803, .384, .662, i + 2)
    packageBox(m, 3.843 - .052 * i, .852 + .473 * i, .533, .974, .467, .728, i + 7)
  }
  packageBox(m, -3.843, .854, 1.017, .748, .456, .829, 4)
  packageBox(m, 3.963, 2.276, .46, .781, .284, .712, 1)
  m.box(0, .917, 1.551, 4.291, .178, .574, dark, .071)
  for (let i = -11; i <= 11; i++) wheel(m, .173 * i, .991, 1.567, .084, .501, tin, 11)
}
function moonPort(m: Model) {
  for (let j = 0; j < 3; j++) {
    const x = [6.361, 10.338, -5.499][j], z = [-4.983, -7.87, -4.829][j]
    m.at(x, 0, z, () => {
      m.cyl(0, .28, 0, 1.381, .541, hematite, 1.096, 24, .039)
      m.ball(0, .45, 0, 1.149, 1.161, 1.149, metal(0x83a1bc), 12)
      for (let i = 0; i < 14; i++) {
        const a = i * TAU / 14
        m.at(0, 0, 0, () => {
          m.box(0, .699, 1.092, .331, .253, .093, navy, .038)
          m.box(0, .714, 1.144, .259, .183, .041, i % 4 ? lamp : pilot, .018)
          m.rod([.244, .328, 1.268], [.222, 1.173, .911], .027, tin)
        }, a)
      }
      m.ring(0, .433, 0, 1.216, .079, navy, 29)
      m.ring(0, .971, 0, 1.036, .059, navy, 29)
      m.ring(0, 1.398, 0, .672, .045, tin, 23)
      for (let i = 0; i < 8; i++) {
        const a = i * TAU / 8
        m.dot(ring(.73, a, 1.376), .068, i % 2 ? lamp : copper, 5)
      }
      m.cyl(0, 1.623, 0, .251, .195, navy, .182, 14)
      m.cyl(0, 1.946, 0, .059, .579, tin, .071, 12)
      m.at(
        0,
        2.153,
        0,
        () => {
          m.lathe(
            0,
            0,
            0,
            [[0, -.181], [.361, -.108], [.627, .11], [.668, .152], [.69, .214], [.624, .179], [.398, -.004], [
              0,
              -.104,
            ]],
            0xc5d5df,
            28,
          )
          m.ring(0, .187, 0, .666, .036, rim, 24, 5)
          for (let i = 0; i < 3; i++) m.rod(ring(.513, i * TAU / 3, .076), [0, .58, 0], .023, tin)
          m.dot([0, .574, 0], .071, pilot)
        },
        .334,
        .538,
        j % 2 ? -.764 : .887,
      )
    }, .109 * j)
  }
  for (let i = 0; i < 7; i++) {
    const x = i * 1.121 + 5.853
    m.cyl(x, .539, -1.944, .062, 1.081, tin, .063, 9)
    m.at(
      x,
      1.028,
      -1.944,
      () => {
        m.box(0, 0, 0, 1.052, .616, .086, navy, .023)
        for (let j = -1; j <= 1; j++) {
          for (const k of [-1, 1]) {
            m.box(.337 * j, .143 * k, .056, .308, .256, .025, enamel(0x233f84))
            m.box(.337 * j, .143 * k, .071, .283, .014, .01, metal(0x8ab6ee))
          }
        }
      },
      .064,
      -.531,
    )
  }
}

function terrain(m: Model) {
  const rng = seed(2178)
  m.box(0, -.574, -3.121, 72, 1, 19.707, 0x665f84)
  m.box(0, -.932, 12.118, 64, .46, 14.292, 0x544f72)
  for (let i = 0; i < 37; i++) {
    const x = (rng() - .5) * 51, z = -11.468 - rng() * 5.189
    valley(m, x, -1.62, z, 2 + rng() * 4.471, 1.712 + 2.921 * rng(), .693, 0x62688b, i + 8, 0x8488a5, 9)
  }
  for (let i = 0; i < 140; i++) {
    const x = (rng() - .5) * 29, z = rng() * 16 - 9.72
    if (abs(x) < 4.68 && abs(z) < 2.281) continue
    pebble(m, [x, -.061, z], .04 + .199 * rng(), tone(0x787290, .631 + rng() * .445), i)
  }
  for (let j = 0; j < 22; j++) {
    const x = (hash(j * 71 + 1) - .5) * 23, z = hash(j * 193 + 55) * 11.42 - 5.591
    if (abs(x) < 4.466 && abs(z) < 2.147) continue
    const r = .253 + hash(j * 715 + 31) * .887
    m.ring(x, -.061, z, r, r * .114, 0x9790ab, 23, 5)
    m.cyl(x, -.069, z, r * .918, .028, 0x45405f, r * .918, 24)
  }
  for (let i = 0; i < 472; i++) {
    const x = (rng() - .5) * 91, y = rng() * 39 - 4, z = -18.271 - 7 * rng()
    m.dot([x, y, z], .022 + .081 * rng() ** 2, glow(i % 3 ? 0xb3d8f6 : 0xffd891), 4)
  }
  for (let i = 0; i < 16; i++) {
    const x = (i - 8) * 2.346
    m.cyl(x, .663, -5.447, .045, 1.41, hematite, .051, 7)
    m.dot([x, 1.392, -5.447], .113, i % 3 ? lamp : pilot, 6)
    m.tube(
      cubic([x, 1.332, -5.447], [x + .461, .721, -5.447], [x + 1.426, .793, -5.447], [x + 2.348, 1.327, -5.447], 8),
      .027,
      navy,
      5,
    )
  }
}
function sparks(m: Model, f: number) {
  if (f < 61) return
  for (let j = 0; j < 134; j++) {
    const t0 = 61 + hash(j + 911) * 68
    const t = (f - t0) / (21 + hash(j + 709) * 17)
    if (t < 0 || t > 1) continue
    const a = j * 2.399963, dis = 1.322 + hash(j + 459) * 1.462
    const pos = camera(t0).letter
    const r = (.011 + .051 * hash(j + 41)) * sin(t * PI)
    const q: V = [pos[0] + dis * cos(a) * t, pos[1] + dis * sin(a) * t + .129 * t - .87 * t * t, pos[2] - .814 * t]
    if (j % 5 === 0) {
      m.at(
        ...q,
        () => m.box(0, 0, 0, 1.37 * r, 2.184 * r, .879 * r, j % 2 ? copper : bone, .006),
        f * .063 + j,
        f * .033,
        j + f * .117,
      )
    } else m.dot(q, r, j % 2 ? lamp : glow(0xffd579), 4)
  }
}
export function film(lens: Lens, f: number) {
  const { span, target, distance, pitch, yaw } = camera(f)
  const m = lens.begin({
    target,
    span,
    distance,
    pitch,
    yaw,
    sun: [-.56, .778, 1.15],
    ambient: [.815, .842, 1.211],
    direct: [1.183, 1.034, .808],
    bounce: [1.328, .578, .392],
    glow: 1.171,
    contrast: 1.086,
    fill: 1.043,
    softness: .055,
    slab: .865 + .513 * smooth(14, 52, f),
    focus: smooth(44, 63, f) * 1.166 + smooth(62, 96, f) * 2.393 + 2.461 * smooth(91, 132, f),
    aperture: .859 + .38 * smooth(63, 136, f),
    haze: .051,
    hazeStart: -1.233,
    vignette: .248,
    fog: 0x211f4f,
    sky: 0x060921,
    ground: 0x322353,
  })
  m.memo('hills', () => terrain(m))
  m.memo('port', () => moonPort(m))
  m.ball(8.821, 4.44, -7.842, 1.061, 1.061, 1.061, 0x9000000 | f, 25)
  m.memo('desk', () => depot(m))
  clerk(m, f)
  machine(m, f)
  mail(m, f)
  sparks(m, f)
}
