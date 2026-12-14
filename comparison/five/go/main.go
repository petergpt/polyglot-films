// A small linear-light drawing surface, shared by five Go short films.
package main

import (
	"math"
	"os"
	"strconv"
)

const pi = math.Pi
const tau = 2 * math.Pi
const shortSide = 900.

type P struct{ x, y float64 }
type C struct{ r, g, b float64 }
type Pix struct{ r, g, b float32 }
type Img struct {
	w, h int
	s    float64
	p    []Pix
}

func V(x, y float64) P               { return P{x, y} }
func (a P) add(b P) P                { return P{a.x + b.x, a.y + b.y} }
func (a P) sub(b P) P                { return P{a.x - b.x, a.y - b.y} }
func (a P) mul(b float64) P          { return P{a.x * b, a.y * b} }
func (a P) dot(b P) float64          { return a.x*b.x + a.y*b.y }
func (a P) len() float64             { return math.Sqrt(a.x*a.x + a.y*a.y) }
func (a P) unit() P                  { return a.mul(1 / max(a.len(), 1e-9)) }
func (a P) rot(theta float64) P      { s, c := math.Sincos(theta); return P{a.x*c - a.y*s, a.y*c + a.x*s} }
func (a P) perp() P                  { return P{-a.y, a.x} }
func polar(a, r float64) P           { s, c := math.Sincos(a); return P{r * c, r * s} }
func lrp(a, b P, k float64) P        { return a.add(b.sub(a).mul(k)) }
func R(r, g, b float64) C            { return C{r, g, b} }
func hex(h int) C                    { return R(float64(h>>16), float64(h>>8&255), float64(h&255)).mul(1 / 255.) }
func gray(v float64) C               { return C{v, v, v} }
func (a C) add(b C) C                { return C{a.r + b.r, a.g + b.g, a.b + b.b} }
func (a C) sub(b C) C                { return C{a.r - b.r, a.g - b.g, a.b - b.b} }
func (a C) mul(b float64) C          { return C{a.r * b, a.g * b, a.b * b} }
func (a C) tint(b C) C               { return C{a.r * b.r, a.g * b.g, a.b * b.b} }
func (a C) pix() Pix                 { return Pix{float32(a.r), float32(a.g), float32(a.b)} }
func (a Pix) col() C                 { return C{float64(a.r), float64(a.g), float64(a.b)} }
func blend(a, b C, k float64) C      { return a.add(b.sub(a).mul(k)) }
func clamp(x float64) float64        { return min(1, max(0, x)) }
func smooth(a, b, v float64) float64 { v = clamp((v - a) / (b - a)); return v * v * (3 - 2*v) }
func bell(x float64) float64         { return 1 / (1 + x*x) }
func sat(a float64) float64          { return a / (1 + a) }
func mod(x, period float64) float64  { return x - math.Floor(x/period)*period }
func lerp(a, b, k float64) float64   { return a + (b-a)*k }
func sq(a float64) float64           { return a * a }
func abs(a float64) float64          { return math.Abs(a) }
func sin(a float64) float64          { return math.Sin(a) }
func cos(a float64) float64          { return math.Cos(a) }
func hash(k int) float64 {
	u := uint32(k)
	u ^= u >> 16
	u *= 0x7feb352d
	u ^= u >> 15
	u *= 0x846ca68b
	u ^= u >> 16
	return float64(u) * (1. / 4294967296.)
}
func rand(k int) float64 { return 2*hash(k) - 1 }
func noise(x float64) float64 {
	i := int(math.Floor(x))
	return lerp(rand(i), rand(i+1), smooth(0, 1, x-float64(i)))
}
func noise2(x, y float64) float64 {
	i, j := int(math.Floor(x)), int(math.Floor(y))
	x = smooth(0, 1, x-float64(i))
	y = smooth(0, 1, y-float64(j))
	i += 271807 * j
	return lerp(lerp(rand(i), rand(i+1), x), lerp(rand(i+271807), rand(i+271808), x), y)
}
func cubic(a, b, c, d P, t float64) P {
	s := 1 - t
	return a.mul(s * s * s).add(b.mul(3 * s * s * t)).add(c.mul(3 * s * t * t)).add(d.mul(t * t * t))
}

type Curve [4]P

func (a Curve) at(t float64) P { return cubic(a[0], a[1], a[2], a[3], t) }
func (a Curve) dir(t float64) P {
	s := 1 - t
	return a[1].sub(a[0]).mul(s * s).add(a[2].sub(a[1]).mul(2 * t * s)).add(a[3].sub(a[2]).mul(t * t)).unit()
}
func makeImg(w, h int) *Img { return &Img{w, h, float64(w) / 1600, make([]Pix, w*h)} }
func (im *Img) sample(x, y float64) C {
	x = min(float64(im.w-1), max(0, x))
	y = min(float64(im.h-1), max(0, y))
	i := int(y)*im.w + int(x)
	j := min(i+im.w, len(im.p)-1)
	u := min(1, im.w-1-int(x))
	return blend(blend(im.p[i].col(), im.p[i+u].col(), x-float64(int(x))), blend(im.p[j].col(), im.p[min(len(im.p)-1, j+u)].col(), x-float64(int(x))), y-float64(int(y)))
}

// Premultiplied colour is applied with independent extinction. Extinction zero
// leaves pure emitted light, extinction one paints an opaque surface.
func (im *Img) over(i int, c C, a, e float64) {
	p := &im.p[i]
	d := float32(1 - e*a)
	b := float32(a)
	p.r = p.r*d + float32(c.r)*b
	p.g = p.g*d + float32(c.g)*b
	p.b = p.b*d + float32(c.b)*b
}
func (im *Img) stroke(a, b P, width float64, c C, e float64) {
	if width <= 0 {
		return
	}
	ax, ay := a.x*im.s-.5, a.y*im.s-.5
	dx, dy := (b.x-a.x)*im.s, (b.y-a.y)*im.s
	d := max(1e-12, dx*dx+dy*dy)
	w := width * im.s
	r := max(.5, w*.5)
	gain := min(1, w)
	x0 := max(0, int(min(ax, ax+dx)-r-1))
	x1 := min(im.w-1, int(max(ax, ax+dx)+r+1))
	y0 := max(0, int(min(ay, ay+dy)-r-1))
	y1 := min(im.h-1, int(max(ay, ay+dy)+r+1))
	r += .55
	for y := y0; y <= y1; y++ {
		uy := float64(y) - ay
		xl, xr := x0, x1
		if abs(dy) > 3 {
			mid := ax + uy*(dx/dy)
			reach := r * (1 + abs(dx/dy))
			xl = max(x0, int(mid-reach))
			xr = min(x1, int(mid+reach+1))
		}
		for x := xl; x <= xr; x++ {
			ux := float64(x) - ax
			k := clamp((ux*dx + uy*dy) / d)
			v := sq(ux-k*dx) + sq(uy-k*dy)
			if v < r*r {
				im.over(y*im.w+x, c, gain*min(1, r-math.Sqrt(v)), e)
			}
		}
	}
}
func (im *Img) line(a, b P, w float64, c C) { im.stroke(a, b, w, c, 1) }
func (im *Img) emit(a, b P, w float64, c C) { im.stroke(a, b, w, c, 0) }
func (im *Img) bez(curve Curve, w float64, c C, e float64) {
	n := max(3, int((curve[3].sub(curve[0]).len()+curve[2].sub(curve[1]).len())*.095+4))
	a := curve[0]
	for i := 1; i <= n; i++ {
		b := curve.at(float64(i) / float64(n))
		im.stroke(a, b, w, c, e)
		a = b
	}
}
func (im *Img) ellipse(pos P, rx, ry float64, c C, e, soft float64) {
	ox, oy := pos.x*im.s-.5, pos.y*im.s-.5
	rx *= im.s
	ry *= im.s
	if rx <= 0 || ry <= 0 {
		return
	}
	gain := min(1, 2*rx) * min(1, 2*ry)
	rx = max(rx, .5)
	ry = max(ry, .5)
	for y := max(0, int(oy-ry-1)); y <= min(im.h-1, int(oy+ry+1)); y++ {
		dy := (float64(y) - oy) / ry
		yy := dy * dy
		if yy > 1+1/ry {
			continue
		}
		for x := max(0, int(ox-rx-1)); x <= min(im.w-1, int(ox+rx+1)); x++ {
			dx := (float64(x) - ox) / rx
			v := dx*dx + yy
			if soft > 0 {
				if v < 1 {
					im.over(y*im.w+x, c, gain*sq(clamp((1-v)/soft)), e)
				}
			} else {
				a := .5 + (1-v)*.5/math.Sqrt(sq(dx/rx)+sq(dy/ry)+1e-9)
				if a > 0 {
					im.over(y*im.w+x, c, gain*min(1, a), e)
				}
			}
		}
	}
}
func (im *Img) oval(p P, rx, ry float64, c C) { im.ellipse(p, rx, ry, c, 1, 0) }
func (im *Img) glow(p P, rx, ry float64, c C) { im.ellipse(p, rx, ry, c, 0, 1) }
func (im *Img) shade(p P, rx, ry float64, c C, opacity float64) {
	im.ellipse(p, rx, ry, c.mul(opacity), opacity, 1)
}
func (im *Img) poly(path []P, c C, e float64) {
	if len(path) < 3 {
		return
	}
	var crossing [128]float64
	low, high := im.h-1, 0
	for _, p := range path {
		y := int(p.y * im.s)
		low = min(low, y)
		high = max(high, y+1)
	}
	for y := max(0, low); y <= min(im.h-1, high); y++ {
		py := (float64(y) + .5) / im.s
		n := 0
		prev := path[len(path)-1]
		for _, p := range path {
			if (prev.y > py) != (p.y > py) && n < len(crossing) {
				v := (prev.x + (py-prev.y)*(p.x-prev.x)/(p.y-prev.y)) * im.s
				j := n
				for ; j > 0 && crossing[j-1] > v; j-- {
					crossing[j] = crossing[j-1]
				}
				crossing[j] = v
				n++
			}
			prev = p
		}
		for k := 0; k+1 < n; k += 2 {
			l, r := crossing[k], crossing[k+1]
			for x := max(0, int(l)); x <= min(im.w-1, int(r)); x++ {
				im.over(y*im.w+x, c, clamp(min(r, float64(x+1))-max(l, float64(x))), e)
			}
		}
	}
}
func (im *Img) fill(path []P, c C) { im.poly(path, c, 1) }
func (im *Img) rect(x, y, w, h float64, c C, e float64) {
	x *= im.s
	y *= im.s
	w *= im.s
	h *= im.s
	for j := max(0, int(y)); j <= min(im.h-1, int(y+h)); j++ {
		a := clamp(min(y+h, float64(j+1)) - max(y, float64(j)))
		for i := max(0, int(x)); i <= min(im.w-1, int(x+w)); i++ {
			im.over(j*im.w+i, c, a*clamp(min(x+w, float64(i+1))-max(x, float64(i))), e)
		}
	}
}

// Separable, multi-octave print halation. Sample the highlights, diffuse them
// across the negative and then add the scattered light to the master.
func (im *Img) bloom(scale int, gain, thres float64) {
	step := max(1, int(.5+float64(scale)*im.s))
	w, h := (im.w+step-1)/step, (im.h+step-1)/step
	small := makeImg(w, h)
	fac := float32(gain / float64(step*step))
	thr := float32(thres)
	for y := 0; y < im.h; y++ {
		for x := 0; x < im.w; x++ {
			c := im.p[y*im.w+x]
			v := max(c.r, c.g, c.b)
			if v <= thr {
				continue
			}
			p := &small.p[y/step*w+x/step]
			a := fac * (v - thr) / v
			p.r += c.r * a
			p.g += c.g * a
			p.b += c.b * a
		}
	}
	temp := make([]Pix, w*h)
	for j := 0; j < 2; j++ {
		for i := 0; i < w*h; i++ {
			h0 := i - i%w
			h1 := h0 + w - 1
			p0, p1, p2, p3, p4 := small.p[max(h0, i-2)], small.p[max(h0, i-1)], small.p[i], small.p[min(h1, i+1)], small.p[min(h1, i+2)]
			temp[i] = p0.col().add(p1.col().mul(4)).add(p2.col().mul(6)).add(p3.col().mul(4)).add(p4.col()).mul(.0625).pix()
		}
		for i := 0; i < w*h; i++ {
			p0, p1, p2, p3, p4 := temp[max(i%w, i-2*w)], temp[max(i%w, i-w)], temp[i], temp[min((h-1)*w+i%w, i+w)], temp[min((h-1)*w+i%w, i+2*w)]
			small.p[i] = p0.col().add(p1.col().mul(4)).add(p2.col().mul(6)).add(p3.col().mul(4)).add(p4.col()).mul(.0625).pix()
		}
	}
	for y := 0; y < im.h; y++ {
		for x := 0; x < im.w; x++ {
			p := &im.p[y*im.w+x]
			*p = p.col().add(small.sample((float64(x)+.5)/float64(step)-.5, (float64(y)+.5)/float64(step)-.5)).pix()
		}
	}
}
func toByte(x float64) byte { return byte(clamp(x)*255 + .5) }
func (im *Img) bytes() []byte {
	b := make([]byte, im.w*im.h*3)
	for i, p := range im.p {
		b[i*3] = toByte(float64(p.r))
		b[i*3+1] = toByte(float64(p.g))
		b[i*3+2] = toByte(float64(p.b))
	}
	return b
}

var films = map[int]func(*Img, float64){}

func main() {
	if len(os.Args) != 7 {
		panic("usage: render ID WIDTH HEIGHT FIRST COUNT TOTAL")
	}
	a := [6]int{}
	for i, s := range os.Args[1:] {
		v, err := strconv.Atoi(s)
		if err != nil {
			panic(err)
		}
		a[i] = v
	}
	fn := films[a[0]]
	if fn == nil || a[1] <= 0 || a[2] <= 0 || a[3] < 0 || a[4] < 0 || a[5] <= 0 || a[3]+a[4] > a[5] {
		panic("unknown film or bad frame interval")
	}
	for i := a[3]; i < a[3]+a[4]; i++ {
		im := makeImg(a[1], a[2])
		fn(im, 6*float64(i)/float64(a[5]))
		if _, err := os.Stdout.Write(im.bytes()); err != nil {
			panic(err)
		}
	}
}
