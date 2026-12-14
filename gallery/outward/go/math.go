package main

import "math"

// World units are arbitrary within each location. +z into the landscape,
// +y towards the zenith. RGB values are in a display-referred working space.
const pi = math.Pi
const tau = 2 * pi

func abs(x float64) float64             { return math.Abs(x) }
func sqrt(x float64) float64            { return math.Sqrt(x) }
func sq(x float64) float64              { return x * x }
func hypot(x, y float64) float64        { return math.Sqrt(x*x + y*y) }
func frac(x float64) float64            { return x - math.Floor(x) }
func mix(a, b, t float64) float64       { return a + (b-a)*t }
func clamp(x float64) float64           { return min(1., max(0., x)) }
func clampI(x, lo, hi int) int          { return min(hi, max(lo, x)) }
func hermite(x float64) float64         { return x * x * (3 - 2*x) }
func s(a, b, x float64) float64         { return hermite(clamp((x - a) / (b - a))) }
func gauss(x float64) float64           { return math.Exp(-x * x) }
func bell(x float64) float64            { x = x * x; return 1 / ((1 + x) * (1 + x)) }
func pow4(x float64) float64            { x *= x; return x * x }
func pow8(x float64) float64            { x *= x; x *= x; return x * x }
func pow16(x float64) float64           { x = pow8(x); return x * x }
func pow32(x float64) float64           { x = pow16(x); return x * x }
func smoothmax(a, b, r float64) float64 { d := max(0., r-abs(a-b)); return max(a, b) + .25*d*d/r }
func smoothmin(a, b, r float64) float64 { return -smoothmax(-a, -b, r) }
func sin(x float64) float64             { return math.Sin(x) }
func cos(x float64) float64             { return math.Cos(x) }
func safe(x float64) float64            { return max(0., x) }
func hash(x uint32) uint32 {
	x ^= x >> 16
	x *= 0x7feb352d
	x ^= x >> 15
	x *= 0x846ca68b
	x ^= x >> 16
	return x
}
func rng(n int) float64   { return float64(hash(uint32(n)+8234356)) * (1. / 4294967296) }
func index(x int) float64 { return 2*rng(x) - 1 }

// V serves for both world vectors and RGB.
type V struct{ x, y, z float64 }

func vec(x, y, z float64) V       { return V{x, y, z} }
func rgb(x int) V                 { return V{float64((x >> 16) & 255), float64((x >> 8) & 255), float64(x & 255)} }
func (u V) add(v V) V             { return V{u.x + v.x, u.y + v.y, u.z + v.z} }
func (u V) sub(v V) V             { return V{u.x - v.x, u.y - v.y, u.z - v.z} }
func (u V) mul(v V) V             { return V{u.x * v.x, u.y * v.y, u.z * v.z} }
func (u V) scale(a float64) V     { return V{u.x * a, u.y * a, u.z * a} }
func (u V) plus(v V, a float64) V { return V{u.x + v.x*a, u.y + v.y*a, u.z + v.z*a} }
func (u V) mix(v V, t float64) V  { return V{u.x + (v.x-u.x)*t, u.y + (v.y-u.y)*t, u.z + (v.z-u.z)*t} }
func (u V) dot(v V) float64       { return u.x*v.x + u.y*v.y + u.z*v.z }
func (u V) cross(v V) V           { return V{u.y*v.z - v.y*u.z, u.z*v.x - v.z*u.x, u.x*v.y - v.x*u.y} }
func (u V) len() float64          { return sqrt(u.dot(u)) }
func (u V) unit() V               { return u.scale(1 / math.Sqrt(1e-30+u.dot(u))) }
func (u V) light() float64        { return u.x*.255 + u.y*.65 + u.z*.095 }
func (u V) gain(k float64) V      { return V{u.x + k, u.y + k, u.z + k} }
func (u V) dist(v V) float64      { return u.sub(v).len() }

// A periodic, continuous random field. Different octaves rotate on the
// underlying lattice to minimise the appearance of the grid.
const nsz = 512

var field [nsz + 1][nsz + 1]float64

func init() {
	for j := 0; j <= nsz; j++ {
		for i := 0; i <= nsz; i++ {
			field[j][i] = index((j%nsz)*nsz + i%nsz)
		}
	}
}
func noise(x, y float64) float64 {
	i, j := math.Floor(x), math.Floor(y)
	u, v := hermite(x-i), hermite(y-j)
	a, b := int(i)&(nsz-1), int(j)&(nsz-1)
	return mix(mix(field[b][a], field[b][a+1], u), mix(field[b+1][a], field[b+1][a+1], u), v)
}
func fb(x, y float64, n int, g float64) float64 {
	h, a := 0., 1.
	for i := 0; i < n; i++ {
		h += a * noise(x, y)
		a *= g
		x, y = 1.715*x-1.107*y+10.15, 1.107*x+1.715*y+77.921
	}
	return h
}
func crag(x, y float64, n int, g float64) float64 {
	h, a := 0., 1.
	for i := 0; i < n; i++ {
		q := 1 - abs(noise(x, y))
		h += a * (q*q - .43)
		a *= g * (.65 + .53*q)
		x, y = 1.715*x-1.107*y+10.15, 1.107*x+1.715*y+77.921
	}
	return h
}
func rough(x, y float64) float64 {
	return noise(x, y) + .53*noise(x*1.871-y, y*1.871+x) + .27*noise(x*3.262-2.73*y, y*3.262+2.73*x)
}
func hashpixel(i, j int) float64 {
	return float64(hash(uint32(i)*92837+uint32(j)*3496043))*(1./4294967296) - .5
}

// A seamless two-channel atlas for moving cloud and wave detail.
type pair struct{ a, b float32 }
type atlas struct {
	w int
	v []pair
}

func texture(w int, fn func(x, y float64) (float64, float64)) atlas {
	a := atlas{w, make([]pair, w*w)}
	for j := 0; j < w; j++ {
		for i := 0; i < w; i++ {
			x, y := fn(float64(i)/float64(w), float64(j)/float64(w))
			a.v[j*w+i] = pair{float32(x), float32(y)}
		}
	}
	return a
}
func (a *atlas) read(x, y float64) (float64, float64) {
	x *= float64(a.w)
	y *= float64(a.w)
	i, j := math.Floor(x), math.Floor(y)
	u, v := float32(x-i), float32(y-j)
	X, Y := int(i)&(a.w-1), int(j)&(a.w-1)
	x1, y1 := (X+1)&(a.w-1), (Y+1)&(a.w-1)
	p, q := a.v[Y*a.w+X], a.v[Y*a.w+x1]
	r, l := a.v[y1*a.w+X], a.v[y1*a.w+x1]
	m := p.a + u*(q.a-p.a)
	n := r.a + u*(l.a-r.a)
	k := p.b + u*(q.b-p.b)
	h := r.b + u*(l.b-r.b)
	return float64(m + (n-m)*v), float64(k + (h-k)*v)
}
func cyclic(x, y float64, period int) float64 {
	i, j := math.Floor(x), math.Floor(y)
	u, v := hermite(x-i), hermite(y-j)
	a, b := int(i)&(period-1), int(j)&(period-1)
	a1, b1 := (a+1)&(period-1), (b+1)&(period-1)
	return mix(mix(field[b][a], field[b][a1], u), mix(field[b1][a], field[b1][a1], u), v)
}
func tilefb(x, y float64, p, n int, g float64) float64 {
	h, a := 0., 1.
	for i := 0; i < n; i++ {
		h += a * cyclic(x*float64(p), y*float64(p), p)
		a *= g
		p *= 2
		x, y = x+.124, y+.111
	}
	return h
}
