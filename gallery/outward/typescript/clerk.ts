/** Spring-driven hare. The right paw grips a lever throughout its throw. */
import { Model } from './mesh.ts'
import type { V } from './math.ts'
import { abs, add, cos, cubic, enamel, exp, glow, max, min, mix, sin, smooth } from './math.ts'
import { brass, copper, pin, wheel } from './props.ts'
import { bone, garnet, inkBlue, navy, pilot, red, rim, tin } from './palette.ts'
import { knob, pull } from './sorter.ts'
const shell = enamel(0xf8eddf), milk = 0xfff4db, pink = 0xee7673, blue = enamel(0x0b54a0)
function ears(m: Model, sign: number) {
  m.ball(0, .681, 0, .292, .932, .191, shell, 12)
  m.ball(.014 * sign, .778, .113, .182, .681, .114, pink, 12)
  m.ball(.012 * sign, .777, .148, .121, .521, .101, 0xf7a483, 9)
  wheel(m, 0, .021, .021, .215, .323, brass, 20, .034)
  wheel(m, 0, .028, .196, .136, .066, navy, 17, .018)
  wheel(m, 0, .028, .248, .051, .056, rim, 8, .011)
}
function cheeks(m: Model) {
  m.ball(0, 0, 0, .989, .817, .729, shell, 15)
  for (const s of [-1, 1]) {
    m.ball(.388 * s, -.211, .143, .57, .448, .589, shell, 12)
    m.at(.599 * s, -.236, .693, () => m.ball(0, 0, 0, .153, .091, .017, 0xff9585, 8), .318 * s)
    m.ball(.169 * s, -.268, .697, .301, .211, .176, milk, 10)
    for (let j = -1; j <= 1; j++) {
      m.tube(
        cubic([s * .389, -.27 + j * .044, .774], [s * .516, -.268 + j * .082, .884], [s * .862, -.27 + j * .11, .847], [
          s * 1.072,
          -.303 + j * .149,
          .831,
        ], 9),
        [.013, .013, .013, .012, .012, .011, .01, .009, .008, .006],
        copper,
        5,
      )
      m.dot([s * (.261 + j * .036), -.287 + .043 * abs(j), .859], .011, 0x925139, 4)
    }
    m.tube(
      cubic([0, -.261, .877], [.013 * s, -.379, .888], [.122 * s, -.423, .865], [.191 * s, -.333, .864], 11),
      .015,
      0x583446,
      7,
    )
  }
  m.ball(0, -.191, .896, .112, .076, .071, enamel(0xcd4b43), 8)
  m.ball(.039, -.169, .956, .025, .014, .012, milk, 5)
  m.box(0, -.427, .826, .103, .106, .054, milk, .024)
  // Short peaked cap with a stitched braid and lacquered visor.
  m.at(
    -.107,
    .673,
    .184,
    () => {
      m.cyl(0, .045, 0, .528, .303, navy, .631, 27, .061)
      m.cyl(0, -.046, 0, .563, .084, brass, .572, 28, .028)
      m.ball(0, .194, -.094, .701, .176, .677, blue, 11)
      m.ball(0, -.087, .401, .583, .061, .463, inkBlue, 12)
      wheel(m, 0, .081, .601, .142, .067, brass, 18, .015)
      wheel(m, 0, .081, .641, .101, .043, red, 18, .014)
      pin(m, 0, .084, .676, .049, brass)
      for (const s of [-1, 1]) {
        m.tube(
          cubic([.467 * s, -.03, .27], [.324 * s, -.12, .597], [.121 * s, -.108, .61], [0, -.111, .614]),
          .021,
          rim,
          6,
        )
        m.dot([s * .458, -.025, .304], .049, rim, 6)
      }
    },
    -.089,
    -.063,
    .104,
  )
}
function torso(m: Model) {
  m.cyl(0, -.121, 0, .621, 1.174, blue, .486, 21, .097)
  m.cyl(0, -.51, 0, .618, .127, navy, .618, 21, .045)
  m.ball(0, .177, 0, .719, .492, .524, blue, 10)
  for (const s of [-1, 1]) {
    m.at(s * .228, .404, .442, () => m.box(0, 0, 0, .394, .264, .178, bone, .069), 0, 0, s * .581)
    m.at(s * .127, .284, .571, () => m.ball(0, 0, 0, .172, .12, .104, red, 7), 0, 0, s * .148)
  }
  m.dot([0, .294, .624], .092, garnet)
  for (let j = 0; j < 3; j++) m.dot([0, .081 - .196 * j, .543], .044, brass, 6)
  m.at(-.258, .022, .517, () => m.box(0, 0, 0, .117, .937, .089, copper, .041), 0, 0, .459)
}
function arm(m: Model, s: number, base: V, hand: V) {
  const elbow = add(mix(base, hand, .51), [s * .279, -.164, -.171])
  m.dot(base, .227, rim, 8)
  m.dot(elbow, .179, copper, 7)
  m.rod(base, elbow, .162, blue, .151, 16, .037)
  m.rod(elbow, hand, .087, tin, .087, 13)
  m.rod(mix(elbow, hand, .38), mix(elbow, hand, .906), .146, blue, .136, 13, .048)
  m.rod(mix(elbow, hand, .691), mix(elbow, hand, .79), .156, rim, .155, 12)
  m.rod(mix(elbow, hand, .871), mix(elbow, hand, .966), .167, bone, .164, 12)
  m.ball(...hand, .215, .178, .194, shell, 9)
  for (let i = -1; i <= 1; i++) {
    m.ball(hand[0] + .129 * s, hand[1] + i * .079, hand[2] + .096, .111, .059, .109, milk, 6)
  }
}
export function clerk(m: Model, f: number) {
  const lever = pull(f), stretch = smooth(61, 88, f), breathe = .027 * sin(f * .204)
  const x = -2.221 + .039 * cos(f * .146) + .056 * lever
  const y = 1.405 + breathe - .07 * lever + .066 * stretch, z = .276
  m.at(x, y, z, () => m.memo('jacket', () => torso(m)))
  const focus = .276 + .184 * smooth(14, 71, f)
  const glance = -.144 - .073 * lever + .497 * stretch
  const nod = .096 * sin(.162 * f) + .211 * lever - .275 * stretch
  m.at(
    x + .091 * lever,
    y + .99 + breathe,
    z + .04,
    () => {
      m.memo('head', () => cheeks(m))
      for (const s of [-1, 1]) {
        const lag = max(0, f - 44 - s * .691)
        const flick = lag > 0 ? .343 * sin(lag * .533) * exp(-.109 * lag) : 0
        m.at(
          s * .492,
          .527,
          -.191,
          () => m.memo('ears' + s, () => ears(m, s)),
          s * .163,
          -.09 + .136 * sin(f * .138 + s),
          -s * (.221 + .22 * lever + flick + (s === -1 ? .173 : .011)) + .072 * sin(f * .129 + s),
        )
        const blink = 1 - smooth(2.7, .24, min(abs(f - 39), abs(f - 79), abs(f - 114)))
        m.at(s * .389, .052, .68, () => {
          m.ball(0, 0, 0, .111, .024 + .143 * blink, .065, inkBlue, 10)
          m.ball(.038, glance * .048 + .041, .06, .036, .034 * blink, .023, glow(0xfff7cf), 7)
          m.ball(-.018, -.057, .062, .014, .014 * blink, .011, pilot, 5)
          m.at(0, .221 - .035 * lever, 0, () => m.ball(0, 0, 0, .109, .027, .028, 0x904b39, 6), 0, 0, .118 * s)
        }, s * .281)
      }
    },
    focus,
    nod,
    .071 * cos(f * .133) - .041 * lever,
  )
  const held = add(knob(f), [-.184, .02, .005])
  arm(m, 1, [x + .568, y + .299, z + .081], held)
  const spare: V = [x - .719, 1.019 + .08 * (1 - lever) + .324 * stretch + .068 * sin(f * .214), 1.257]
  arm(m, -1, [x - .558, y + .241, z + .08], spare)
}
