import {
  abs,
  add,
  cos,
  cross,
  dot,
  eye,
  join,
  len,
  max,
  min,
  mul,
  norm,
  orient,
  PI,
  place,
  right,
  rotX,
  rotY,
  rotZ,
  scale,
  sin,
  sub,
  TAU,
  up,
} from './math.ts'
import type { Col, M, V } from './math.ts'

export type Mesh = { p: Float32Array; idx: Uint32Array }
export type Draw = [Mesh, M, Col]
export type Section = [number, number]
export type Profile = [number, number, number?, number?]
type Accept = (shape: Mesh, m: M, c: Col) => void
// Positions and smooth normals are interleaved. Faces are consistently wound
// outwards here, so the two unidirectional passes can reject back faces cheaply.
export class Clay {
  p: number[] = []
  t: number[] = []
  v(a: V, n: V) {
    const i = this.p.length / 6
    this.p.push(...a, ...n)
    return i
  }
  tri(a: number, b: number, c: number) {
    const p = this.p, i = 6 * a, j = 6 * b, k = 6 * c
    const dx = p[j] - p[i],
      dy = p[j + 1] - p[i + 1],
      dz = p[j + 2] - p[i + 2],
      cx = p[k] - p[i],
      cy = p[k + 1] - p[i + 1],
      cz = p[k + 2] - p[i + 2]
    const x = dy * cz - dz * cy, y = dz * cx - dx * cz, z = dx * cy - dy * cx
    if (x * x + y * y + z * z < 1e-24) return
    if (
      x * (p[i + 3] + p[j + 3] + p[k + 3]) + y * (p[i + 4] + p[j + 4] + p[k + 4]) +
          z * (p[i + 5] + p[j + 5] + p[k + 5]) >= 0
    ) this.t.push(a, b, c)
    else this.t.push(a, c, b)
  }
  quad(a: number, b: number, c: number, d: number) {
    this.tri(a, b, c)
    this.tri(c, d, a)
  }
  sheet(cols: number, rows: number, start: number, wrap = false) {
    for (let j = 1; j < rows; j++) {
      for (let i = 0; i < (wrap ? cols : cols - 1); i++) {
        const a = start + i + (j - 1) * cols, b = start + (i + 1) % cols + (j - 1) * cols
        this.quad(a, b, b + cols, a + cols)
      }
    }
  }
  face(a: V, b: V, c: V, d?: V, hint?: V) {
    const n = hint || norm(cross(sub(b, a), sub(c, a)))
    const i = this.v(a, n)
    this.v(b, n)
    this.v(c, n)
    if (d) {
      this.v(d, n)
      this.quad(i, i + 1, i + 2, i + 3)
    } else this.tri(i, i + 1, i + 2)
  }
  done(): Mesh {
    return { p: new Float32Array(this.p), idx: new Uint32Array(this.t) }
  }
}

const geom = new Map<string, Mesh>()
function reuse(key: string, fn: () => Mesh): Mesh {
  let mesh = geom.get(key)
  if (!mesh) {
    mesh = fn()
    if (geom.size > 1600) {
      const keys = geom.keys()
      for (let i = 0; i < 300; i++) geom.delete(keys.next().value!)
    }
    geom.set(key, mesh)
  }
  return mesh
}
function bevelBox(w: number, h: number, d: number, b: number, n: number) {
  const mesh = new Clay(), half = [w / 2, h / 2, d / 2]
  b = min(w * .5, h * .5, d * .5, b)
  for (let ax = 0; ax < 3; ax++) {
    for (let side = -1; side <= 1; side += 2) {
      const i = (ax + 1) % 3, j = (ax + 2) % 3
      const coax = (l: number) => {
        const out: number[] = []
        if (b < 1e-6) return [-l, l]
        for (let a = 0; a <= n; a++) out.push(-l + b * (a / n))
        for (let a = 0; a <= n; a++) out.push(l - b * (1 - a / n))
        return out
      }
      const xs = coax(half[i]), ys = coax(half[j])
      const start = mesh.p.length / 6
      for (const v of ys) {
        for (const u of xs) {
          const p: V = [0, 0, 0], r: V = [0, 0, 0]
          p[ax] = half[ax] * side
          p[i] = u
          p[j] = v
          r[ax] = side
          if (b > 1e-6) {
            r[i] = (u - min(half[i] - b, max(-half[i] + b, u))) / b
            r[j] = (v - min(half[j] - b, max(-half[j] + b, v))) / b
            const normal = norm(r)
            mesh.v(add(p, mul(sub(normal, r), b)), normal)
          } else mesh.v(p, r)
        }
      }
      mesh.sheet(xs.length, ys.length, start)
    }
  }
  return mesh.done()
}
export function turn(profile: Profile[], sides = 24, start = 0, sweep = TAU): Mesh {
  const mesh = new Clay(), closed = sweep === TAU, width = sides + (closed ? 0 : 1)
  for (let i = 0; i < profile.length; i++) {
    const [r, h, nr, ny] = profile[i]
    const a = profile[max(0, i - 1)], b = profile[min(profile.length - 1, i + 1)]
    const n = norm([nr ?? b[1] - a[1], ny ?? a[0] - b[0], 0])
    for (let j = 0; j < width; j++) {
      const t = start + sweep * j / sides, c = cos(t), s = sin(t)
      mesh.v([r * c, h, r * s], [n[0] * c, n[1], n[0] * s])
    }
  }
  mesh.sheet(width, profile.length, 0, closed)
  return mesh.done()
}
function roundBody(ratio: number, bevel: number, aspect: number, n: number): Mesh {
  if (!bevel) {
    return turn([
      [0, -.5, 0, -1],
      [1, -.5, 0, -1],
      [1, -.5, 1, 1 - ratio],
      [ratio, .5, 1, 1 - ratio],
      [ratio, .5, 0, 1],
      [
        0,
        .5,
        0,
        1,
      ],
    ], n)
  }
  const r = min(.96, .48 / aspect, ratio * .96, bevel), v = r * aspect
  const tangent = (1 - ratio) * (1 / (1 - 2 * v))
  return turn([
    [0, -.5, 0, -1],
    [1 - r, -.5, 0, -1 / aspect],
    [1 - r * .293, -.5 + v * .293, 1, -1 / aspect],
    [1, -.5 + v, 1, tangent],
    [ratio, .5 - v, 1, tangent],
    [ratio - r * .293, .5 - v * .293, 1, 1 / aspect],
    [ratio - r, .5, 0, 1],
    [0, .5, 0, 1],
  ], n)
}
function orb(n: number) {
  const profile: Profile[] = []
  for (let j = 0; j <= n; j++) {
    const a = PI * (j / n - .5)
    profile.push([cos(a), sin(a), cos(a), sin(a)])
  }
  return turn(profile, n * 2)
}

export function splineBody(pts: V[], radii: number | number[], n = 10, close = false): Mesh {
  const m = new Clay()
  let last: V | null = null
  for (let j = 0; j < pts.length; j++) {
    const p = pts[j], v = norm(sub(pts[min(j + 1, pts.length - 1)], pts[max(0, j - 1)]))
    const x: V = last ? norm(sub(last, mul(v, dot(v, last)))) : norm(cross(v, abs(v[1]) > .94 ? right : up))
    const y = cross(v, x)
    const r = typeof radii === 'number' ? radii : radii[j]
    for (let i = 0; i < n; i++) {
      const a = TAU * i / n, d = add(mul(x, cos(a)), mul(y, sin(a)))
      m.v(add(p, mul(d, r)), d)
    }
    last = x
  }
  m.sheet(n, pts.length, 0, true)
  if (close) {
    for (const j of [0, pts.length - 1]) {
      const p = pts[j], d = norm(sub(p, pts[j === 0 ? 1 : j - 1]))
      const k = m.v(p, d)
      for (let i = 0; i < n; i++) {
        const a = (j * n + i) * 6
        m.v([m.p[a], m.p[a + 1], m.p[a + 2]], d)
      }
      for (let i = 0; i < n; i++) m.tri(k, k + 1 + i, k + 1 + (i + 1) % n)
    }
  }
  return m.done()
}
export function extrusion(xys: Section[], depth: number) {
  const m = new Clay(), v: V = [0, 0, 1], n = xys.length
  let area = 0
  for (let i = 0; i < n; i++) {
    const a = xys[i], b = xys[(i + 1) % n]
    area += a[0] * b[1] - a[1] * b[0]
  }
  if (area < 0) xys = [...xys].reverse()
  const f = depth * .5
  for (let i = 0; i < n; i++) {
    const [x, y] = xys[i], [u, w] = xys[(i + 1) % n]
    m.face([x, y, f], [x, y, -f], [u, w, -f], [u, w, f])
  }
  const cross2 = (a: Section, b: Section, c: Section) => (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
  const list = xys.map((_, i) => i)
  const j = m.p.length / 6
  for (const side of [1, -1]) for (const [x, y] of xys) m.v([x, y, side * f], mul(v, side))
  while (list.length >= 3) {
    let ok = false
    for (let k = 0; k < list.length; k++) {
      const a = list[(k - 1 + list.length) % list.length],
        b = list[k],
        c = list[(k + 1) % list.length],
        p = xys[a],
        q = xys[b],
        r = xys[c]
      if (cross2(p, q, r) <= 0) continue
      if (
        list.some((i) =>
          i !== a && i !== b && i !== c && cross2(p, q, xys[i]) >= 0 && cross2(q, r, xys[i]) >= 0 &&
          cross2(r, p, xys[i]) >= 0
        )
      ) continue
      m.tri(j + a, j + b, j + c)
      m.tri(j + n + a, j + n + b, j + n + c)
      list.splice(k, 1)
      ok = true
      break
    }
    if (!ok) break
  }
  return m.done()
}

const memo = new Map<string, Draw[]>()
export class Model {
  mat: M = eye
  send: Accept
  constructor(send: Accept) {
    this.send = send
  }
  emit(mesh: Mesh, c: Col, m?: M) {
    this.send(mesh, m ? join(this.mat, m) : this.mat, c)
  }
  save(m: M, f: () => void) {
    const prev = this.mat
    this.mat = join(prev, m)
    f()
    this.mat = prev
  }
  at(x: number, y: number, z: number, f: () => void, yaw = 0, pitch = 0, roll = 0) {
    let m = place(x, y, z)
    if (yaw) m = join(m, rotY(yaw))
    if (pitch) m = join(m, rotX(pitch))
    if (roll) m = join(m, rotZ(roll))
    this.save(m, f)
  }
  memo(key: string, f: () => void) {
    let data = memo.get(key)
    if (!data) {
      const prev = this.mat, out = this.send
      this.mat = eye
      data = []
      this.send = (shape, m, c) => data!.push([shape, m, c])
      f()
      this.mat = prev
      this.send = out
      memo.set(key, data)
    }
    for (let i = 0; i < data.length; i++) {
      const [shape, m, c] = data[i]
      this.emit(shape, c, m)
    }
  }
  box(x: number, y: number, z: number, w: number, h: number, d: number, c: Col, b = 0, n = 1) {
    if (min(w, h, d) <= 1e-6) return
    if (!b) this.emit(reuse('box', () => bevelBox(1, 1, 1, 0, 1)), c, [w, 0, 0, 0, h, 0, 0, 0, d, x, y, z])
    else this.emit(reuse('b' + [w, h, d, b, n], () => bevelBox(w, h, d, b, n)), c, place(x, y, z))
  }
  ball(x: number, y: number, z: number, w: number, h: number, d: number, c: Col, n = 8) {
    if (min(w, h, d) <= 1e-6) return
    this.emit(reuse('s' + n, () => orb(n)), c, [w, 0, 0, 0, h, 0, 0, 0, d, x, y, z])
  }
  dot(p: V, r: number, c: Col, n = 6) {
    this.ball(...p, r, r, r, c, n)
  }
  cyl(x: number, y: number, z: number, r: number, h: number, c: Col, rt = r, n = 24, b = 0) {
    if (min(r, h) <= 1e-6) return
    const q = rt / r, v = b / r, s = b ? r / h : 1
    this.emit(reuse('c' + [q, v, s, n], () => roundBody(q, v, s, n)), c, [r, 0, 0, 0, h, 0, 0, 0, r, x, y, z])
  }
  rod(a: V, b: V, r: number, c: Col, rt = r, n = 12, bevel = 0) {
    if (r <= 1e-6) return
    const d = len(sub(b, a))
    if (d < 1e-6) return
    const m = orient(a, b)
    const q = rt / r, v = bevel / r, s = bevel ? r / d : 1
    this.emit(reuse('c' + [q, v, s, n], () => roundBody(q, v, s, n)), c, join(m, scale(r, d, r)))
  }
  beam(a: V, b: V, w: number, d: number, c: Col, bevel = 0) {
    const l = len(sub(b, a))
    if (l < 1e-6) return
    this.save(orient(a, b), () => this.box(0, 0, 0, w, l, d, c, bevel))
  }
  tube(pts: V[], r: number | number[], c: Col, n = 10, close = false) {
    this.emit(splineBody(pts, r, n, close), c)
  }
  lathe(x: number, y: number, z: number, profile: Profile[], c: Col, n = 32, start = 0, sweep = TAU) {
    this.emit(turn(profile, n, start, sweep), c, place(x, y, z))
  }
  ring(x: number, y: number, z: number, r: number, w: number, c: Col, n = 32, m = 8, start = 0, sweep = TAU) {
    const shape = reuse('r' + [w / r, n, m, start, sweep], () => {
      const p: Profile[] = []
      for (let j = 0; j <= m; j++) {
        const a = TAU * j / m
        p.push([1 + cos(a) * w / r, sin(a) * w / r, cos(a), sin(a)])
      }
      return turn(p, n, start, sweep)
    })
    this.emit(shape, c, [r, 0, 0, 0, r, 0, 0, 0, r, x, y, z])
  }
  panel(x: number, y: number, z: number, xy: Section[], depth: number, c: Col) {
    this.emit(extrusion(xy, depth), c, place(x, y, z))
  }
}
