/** The wax button stays on the folded breast for the entire flight. */
import { Clay, Model } from './mesh.ts'
import { add, blend, cos, enamel, hash, lerp, mix, PI, scale, sin, smooth, TAU, tone } from './math.ts'
import type { Col, V } from './math.ts'
import { hoop, wheel } from './props.ts'
import { bandBlue, bandRed, dark, foldWhite, garnet, paper, red } from './palette.ts'
import { beat, camera, fold } from './motion.ts'

function leaf(m: Model, c: Col, a: V, b: V, d: V, e?: V) {
  const model = new Clay()
  model.face(a, b, d, e)
  if (e) model.face(e, d, b, a)
  else model.face(d, b, a)
  m.emit(model.done(), c)
}
function seal(m: Model, p: V, q: number) {
  m.at(...p, () =>
    m.save(scale(1 - .325 * q), () => {
      m.memo('seal', () => {
        wheel(m, 0, 0, .014, .157, .038, garnet, 33, .013)
        wheel(m, 0, 0, .041, .152, .036, enamel(0xf01e12), 31, .013)
        hoop(m, 0, 0, .061, .111, .012, enamel(0xdf1510), 24)
        for (let i = 0; i < 13; i++) {
          const a = i * TAU / 13
          m.ball(.141 * cos(a), .141 * sin(a), .026, .024 + .008 * hash(i), .021, .02, red, 5)
        }
      })
    }))
}
function letter(m: Model, f: number) {
  const q = fold(f)
  const halfX = 1.002, halfY = .547
  const initial: V[] = [[-halfX, halfY, 0], [0, halfY, 0], [halfX, halfY, 0], [halfX, -halfY, 0], [0, -halfY, 0], [
    -halfX,
    -halfY,
    0,
  ]]
  const settled: V[] = [[-.558, .139, 0], [-.042, .214, 0], [.454, .163, 0], [.358, -.113, .027], [-.096, -.337, 0], [
    -.47,
    -.063,
    .013,
  ]]
  const P = initial.map((p, i) => {
    const a = mix(p, settled[i], q)
    a[2] -= sin(PI * q) * (.302 + .076 * (i % 3))
    return a
  })
  const O = mix([0, -.061, .024], [.017, -.063, .156], q)
  const F: Col[] = [paper, paper, 0xead8b4, 0xffecc9, 0xffefd0, 0xead8b4]
  const G: Col[] = [0xfff3db, foldWhite, 0xdcd3bf, 0xe3dfd3, 0xfaf0d7, 0xece0c6]
  for (let i = 0; i < 6; i++) {
    const a = P[i], b = P[(i + 1) % 6]
    leaf(m, blend(F[i], G[i], q), a, b, O)
    if (q > .013) {
      const back: V = [0, -.018, -q * .177]
      leaf(m, tone(G[i], .941), a, b, back)
    }
    const edge = 1 - smooth(0, .928, q)
    if (edge > .002) {
      const c = blend(0xc59765, paper, .63 * q)
      m.rod(a, b, .0084 * edge, c, .0084 * edge, 5)
      if (i !== 1 && i !== 4) m.rod(O, a, (i === 0 || i === 2 ? .013 : .009) * edge, 0xaa7941, .008 * edge, 6)
      const pt = (t: number, d: number): V => add(mix(mix(a, b, t), O, d), [0, 0, .0034])
      const depth = i % 3 === 2 ? .109 : .164
      for (let j = 0; j < 5; j++) {
        const t = .027 + j * .196
        leaf(
          m,
          (i + j) % 2 ? bandBlue : bandRed,
          pt(t, .021),
          pt(t + .109, .021),
          pt(t + .172, depth),
          pt(t + .066, depth),
        )
      }
    }
  }
  seal(m, O, q)
  // Three creases run out to the two tips. Their folds are hidden behind the
  // sealed panels when the envelope passes through the rollers.
  if (q > 0) {
    const tail = mix([-.853, .392, -.067], [-1.289, .366 + .067 * cos(beat(f) + .315), .023], smooth(71, 84, f))
    const head = mix([.509, .365, -.061], [.783, .506 + .061 * cos(beat(f) + 1), -.004], smooth(70, 82, f))
    const nose = mix([.807, .274, -.036], [1.23, .199 + .053 * cos(beat(f) + 1.1), .002], smooth(72, 86, f))
    for (const s of [-1, 1]) {
      const crease: V = [-.497, .031, .133 * q * s]
      leaf(m, foldWhite, P[0], tail, crease)
      leaf(m, 0xd9dce0, P[5], crease, tail)
      const cheek = add(head, [.075 * q, -.176 * q, s * .067 * q])
      const throat = mix([.539, .299, -.07], [.721, .308, s * .079], q)
      const neck: V = [.399, .068, .139 * s * q]
      leaf(m, 0xf2ecd7, P[2], head, neck)
      leaf(m, foldWhite, neck, head, throat)
      leaf(m, 0xdacdb9, P[3], neck, throat)
      leaf(m, foldWhite, head, nose, cheek)
      leaf(m, 0xf4e2bc, head, cheek, throat)
      leaf(m, 0xedcc9d, cheek, nose, throat)
      if (q > .723) {
        const scale = smooth(.723, 1, q)
        const glint = add(mix(mix(head, cheek, .376), nose, .131), [0, .016, .041 * s])
        m.ball(...glint, .024 * scale, .024 * scale, .024 * scale, dark, 5)
      }
      // The paper wing is a pair of stiff facets. The tip follows the
      // tension of the leading edge with a short lag on each downstroke.
      const unfurl = smooth(71, 86, f)
      const a: V = [-.42, .11, .096 * s], b: V = [.32, .112, .079 * s]
      const angle = .123 + .919 * cos(beat(f) + .033 * s)
      const end = angle + .144 * sin(beat(f) - .36)
      const tip: V = [
        -.454 + .172 * sin(beat(f) - .12) + s * .112,
        .156 + 1.178 * sin(end),
        s * (.117 + 1.178 * cos(end)),
      ]
      const elbow: V = [lerp(a[0], tip[0], .615) - .029, .156 + .74 * sin(angle), s * (.063 + .73 * cos(angle))]
      const rib: V = add(mix(mix(a, b, .509), tip, .423), [.034, .073, .073 * s])
      const a0 = mix([-.516, .232, -.04], a, unfurl), b0 = mix([.446, .224, -.042], b, unfurl)
      const e = mix([-.705, -.362, -.046], elbow, unfurl), g = mix([-.113, -.193, -.041], rib, unfurl)
      const top = mix([-.751, -.446, -.076], tip, unfurl)
      leaf(m, 0xffedd0, a0, b0, g)
      leaf(m, 0xe1d8c6, a0, g, e)
      leaf(m, 0xfffcf4, e, g, top)
      leaf(m, 0xfff3e4, b0, top, g)
      if (unfurl > .131) {
        for (let j = 0; j < 3; j++) {
          const t = .066 + .092 * j
          const edge = (x: number, bias: number) =>
            add(mix(mix(b0, top, x), g, bias), [0, .003 * smooth(-.2, .2, angle), .004 * s])
          leaf(m, j % 2 ? bandBlue : bandRed, edge(t, 0), edge(t + .055, 0), edge(t + .053, .114), edge(t - .007, .114))
        }
      }
    }
  }
}
export function mail(m: Model, f: number) {
  if (f < 41 || f >= 130) return
  const { letter: p, scale: size, pitch, yaw } = camera(f)
  const opened = smooth(53, 65, f), q = fold(f)
  const turn = yaw * opened + .077 * sin(f * .144) * opened + .218 * q
  const tilt = -PI * .5 * (1 - opened) + opened * (-pitch - .014 - .074 * q)
  const roll = .132 * sin((f - 60) * .164) * opened * (1 - q) + q * (.063 * sin(beat(f)) - .071)
  m.at(...p, () => m.save(scale(size), () => letter(m, f)), turn, tilt, roll)
}
