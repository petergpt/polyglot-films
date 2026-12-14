package main

import "math"

const (
	pi  = math.Pi
	tau = 2 * pi
)

func clamp(x, a, b float64) float64 { return max(a, min(b, x)) }
func sat(x float64) float64         { return clamp(x, 0, 1) }
func mix(a, b, t float64) float64   { return a + (b-a)*t }
func smooth(t float64) float64      { t = sat(t); return t * t * (3 - 2*t) }
func gate(a, b, t float64) float64  { return smooth((t - a) / (b - a)) }
func bell(t, c, r float64) float64  { x := (t - c) / r; return math.Exp(-x * x) }
func sq(x float64) float64          { return x * x }
func sn(x float64) float64          { return math.Sin(x) }
func cs(x float64) float64          { return math.Cos(x) }
func mag(x, y float64) float64      { return math.Sqrt(x*x + y*y) }
func hash(i int) float64 {
	x := uint32(i)*0x89bc211b + 0xf47320d5
	x = (x ^ (x >> 16)) * 0x7feb352d
	x = (x ^ (x >> 15)) * 0x846ca68b
	return float64(x^(x>>16)) * (1.0 / 4294967296)
}

type V struct{ x, y, z float64 }

var (
	X = V{1, 0, 0}
	Y = V{0, 1, 0}
	Z = V{0, 0, 1}
	O = V{}
)

func (a V) add(b V) V             { return V{a.x + b.x, a.y + b.y, a.z + b.z} }
func (a V) sub(b V) V             { return V{a.x - b.x, a.y - b.y, a.z - b.z} }
func (a V) mul(t float64) V       { return V{a.x * t, a.y * t, a.z * t} }
func (a V) plus(b V, t float64) V { return V{a.x + b.x*t, a.y + b.y*t, a.z + b.z*t} }
func (a V) had(b V) V             { return V{a.x * b.x, a.y * b.y, a.z * b.z} }
func (a V) dot(b V) float64       { return a.x*b.x + a.y*b.y + a.z*b.z }
func (a V) cross(b V) V           { return V{a.y*b.z - a.z*b.y, a.z*b.x - a.x*b.z, a.x*b.y - a.y*b.x} }
func (a V) len() float64          { return math.Sqrt(a.dot(a)) }
func (a V) unit() V {
	if a.dot(a) < 1e-18 {
		return X
	}
	return a.mul(1 / a.len())
}
func (a V) to(b V, t float64) V { return V{mix(a.x, b.x, t), mix(a.y, b.y, t), mix(a.z, b.z, t)} }
func (a V) turn(rad float64) V  { s, c := math.Sincos(rad); return V{a.x*c - a.y*s, a.x*s + a.y*c, a.z} }
func (a V) yaw(rad float64) V   { s, c := math.Sincos(rad); return V{a.x*c - a.z*s, a.y, a.x*s + a.z*c} }
func (a V) binormal() V {
	if math.Abs(a.z) > .78 {
		return a.cross(Y).unit()
	}
	return a.cross(Z).unit()
}
func rgb(hex int) V { return V{float64(hex >> 16 & 255), float64(hex >> 8 & 255), float64(hex & 255)} }
func bez(a, b, c, d V, t float64) V {
	u := 1 - t
	return a.mul(u*u*u).plus(b, 3*u*u*t).plus(c, 3*u*t*t).plus(d, t*t*t)
}
func arc(a, b, c V, t float64) V        { return a.to(b, t).to(b.to(c, t), t) }
func path(a, b, c, d V) func(float64) V { return func(t float64) V { return bez(a, b, c, d, t) } }

type finish uint8

const (
	feather finish = iota
	satin
	enamel
	chrome
	rubber
	gem
	lamp
	leather
	brass
)

type point struct {
	p, n, c V
	m       finish
}
type tri struct{ a, b, c int32 }

var pts []point
var faces []tri

func vert(p, n, c V, m finish) { pts = append(pts, point{p, n, c, m}) }
func sew(start, rows, cols int) {
	d := int32(cols + 1)
	for i := int32(start); i < int32(start+rows*(cols+1)); i += d {
		for j := i; j < i+d-1; j++ {
			faces = append(faces, tri{j, j + d, j + 1}, tri{j + d, j + d + 1, j + 1})
		}
	}
}

// Cross-sections of a shell. Use the actual surface derivatives for shading,
// including the curvature and variation in radius along its axis.
type section struct{ p, a, b V }

func shell(m finish, rows, cols int, f func(float64) section, paint func(float64, float64) V) {
	base := len(pts)
	for i := 0; i <= rows; i++ {
		t := float64(i) / float64(rows)
		g := f(t)
		a, b := f(max(0, t-.001)), f(min(1, t+.001))
		for j := 0; j <= cols; j++ {
			u := float64(j) * tau / float64(cols)
			s, c := math.Sincos(u)
			radial := g.a.mul(c).plus(g.b, s)
			tangent := g.b.mul(c).plus(g.a, -s)
			over := b.p.sub(a.p).plus(b.a.sub(a.a), c).plus(b.b.sub(a.b), s)
			n := tangent.cross(over).unit()
			if n.dot(radial) < 0 {
				n = n.mul(-1)
			}
			vert(g.p.add(radial), n, paint(t, u), m)
		}
	}
	sew(base, rows, cols)
}
func solid(c V) func(float64, float64) V { return func(float64, float64) V { return c } }
func oval(o, a, b, d, c V, m finish, res int) {
	base := len(pts)
	rows := max(4, res/2)
	ai := a.mul(1 / a.dot(a))
	bi := b.mul(1 / b.dot(b))
	di := d.mul(1 / d.dot(d))
	for i := 0; i <= rows; i++ {
		sp, cp := math.Sincos((float64(i)/float64(rows) - .5) * pi)
		for j := 0; j <= res; j++ {
			st, ct := math.Sincos(float64(j) * tau / float64(res))
			p := o.plus(a, ct*cp).plus(b, sp).plus(d, st*cp)
			n := ai.mul(ct*cp).plus(bi, sp).plus(di, st*cp).unit()
			vert(p, n, c, m)
		}
	}
	sew(base, rows, res)
}
func bead(o V, r float64, c V, m finish, res int)    { oval(o, X.mul(r), Y.mul(r), Z.mul(r), c, m, res) }
func pipe(a, b V, r float64, c V, m finish, res int) { cone(a, b, r, r, c, m, res) }
func closeEnd(base, count int, p, n, c V, m finish) {
	center := int32(len(pts))
	vert(p, n, c, m)
	for j := 0; j <= count; j++ {
		vert(pts[base+j].p, n, c, m)
		if j > 0 {
			faces = append(faces, tri{center, center + int32(j), center + int32(j) + 1})
		}
	}
}
func cone(a, b V, ra, rb float64, c V, m finish, res int) {
	base := len(pts)
	d := b.sub(a)
	u := d.binormal()
	v := d.unit().cross(u)
	shell(m, 1, res, func(t float64) section { r := mix(ra, rb, t); return section{a.to(b, t), u.mul(r), v.mul(r)} }, solid(c))
	closeEnd(base, res, a, d.unit().mul(-1), c, m)
	closeEnd(base+res+1, res, b, d.unit(), c, m)
}
func tube(f func(float64) V, r0, r1 float64, c V, m finish, rows, cols int) {
	// Parallel transport keeps curved tubular parts smooth at inflections.
	base := len(pts)
	u := f(.001).sub(f(0)).unit().binormal()
	for i := 0; i <= rows; i++ {
		t := float64(i) / float64(rows)
		a, b := max(t-.0001, 0), min(t+.0001, 1)
		p := f(t)
		d := f(b).sub(f(a))
		l := d.len()
		w := d.unit()
		v := w.cross(u).unit()
		u = v.cross(w)
		slope := (r0 - r1) * (b - a) / max(l, 1e-6)
		for j := 0; j <= cols; j++ {
			s, k := math.Sincos(tau * float64(j) / float64(cols))
			n := u.mul(k).plus(v, s)
			vert(p.plus(n, mix(r0, r1, t)), n.plus(w, slope).unit(), c, m)
		}
	}
	sew(base, rows, cols)
	if max(r0, r1) > .008 {
		closeEnd(base, cols, f(0), f(0).sub(f(.001)).unit(), c, m)
		closeEnd(base+rows*(cols+1), cols, f(1), f(1).sub(f(.999)).unit(), c, m)
	}
}
func torus(o, a, b V, r, thick, side, lo, hi float64, c V, m finish, rows, cols int) {
	base := len(pts)
	axis := a.cross(b).unit()
	shell(m, rows, cols, func(t float64) section {
		u := mix(lo, hi, t)
		v := a.mul(cs(u)).plus(b, sn(u))
		return section{o.plus(v, r), v.mul(thick), axis.mul(side)}
	}, solid(c))
	if hi-lo < tau-.001 {
		closeEnd(base, cols, o.plus(a, r*cs(lo)).plus(b, r*sn(lo)), a.mul(sn(lo)).plus(b, -cs(lo)).unit(), c, m)
		closeEnd(base+rows*(cols+1), cols, o.plus(a, r*cs(hi)).plus(b, r*sn(hi)), a.mul(-sn(hi)).plus(b, cs(hi)).unit(), c, m)
	}
}
func polar(r, a float64) V { return V{r * cs(a), r * sn(a), 0} }
