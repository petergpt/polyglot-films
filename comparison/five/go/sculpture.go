// A small two-sided triangle rasterizer for the dancer. The same triangles
// have a second projection, reflected in the sheet of water.
package main

import "math"

type vec struct{ x, y, z float64 }

func W(x, y, z float64) vec       { return vec{x, y, z} }
func (a vec) add(b vec) vec       { return W(a.x+b.x, a.y+b.y, a.z+b.z) }
func (a vec) sub(b vec) vec       { return W(a.x-b.x, a.y-b.y, a.z-b.z) }
func (a vec) mul(k float64) vec   { return W(a.x*k, a.y*k, a.z*k) }
func (a vec) cross(b vec) vec     { return W(a.y*b.z-a.z*b.y, a.z*b.x-a.x*b.z, a.x*b.y-a.y*b.x) }
func (a vec) dot(b vec) float64   { return a.x*b.x + a.y*b.y + a.z*b.z }
func (a vec) unit() vec           { return a.mul(1 / math.Sqrt(a.dot(a)+1e-13)) }
func (a vec) yaw(ang float64) vec { s, c := math.Sincos(ang); return W(a.x*c+a.z*s, a.y, a.z*c-a.x*s) }
func (a vec) pitch(ang float64) vec {
	s, c := math.Sincos(ang)
	return W(a.x, a.y*c-a.z*s, a.z*c+a.y*s)
}
func (a vec) roll(ang float64) vec { s, c := math.Sincos(ang); return W(a.x*c-a.y*s, a.x*s+a.y*c, a.z) }
func mix3(a, b vec, k float64) vec { return a.add(b.sub(a).mul(k)) }
func normal(a vec) vec {
	if abs(a.x) < .92 {
		return a.cross(W(1, 0, 0)).unit()
	}
	return a.cross(W(0, 0, 1)).unit()
}

const eyeY = 574.
const floorY = 716.
const focusD = 2050.

func project(p vec) P {
	z := focusD / (focusD - p.z)
	return V(800+p.x*z, floorY-eyeY+(eyeY-p.y)*z)
}

type renderVertex struct {
	p             vec
	screen, image P
	c             C
	sheen         float64
}
type fragment struct {
	depth float32
	rgb   Pix
}
type scene3 struct {
	w, h          int
	s             float64
	front, mirror []fragment
	grid          []renderVertex
}

func newScene(im *Img) *scene3 {
	slope := min(2.27, max(.816, im.s*1.66))
	width := int(1600 * slope)
	height := int(900 * slope)
	return &scene3{width, height, slope, make([]fragment, width*height), make([]fragment, width*(height/2+1)), nil}
}
func (s *scene3) shade(c C, n, p vec, spec float64) C {
	view := W(-p.x, eyeY-p.y, focusD-p.z).unit()
	if n.dot(view) < 0 {
		n = n.mul(-1)
	}
	key := W(-.638, .717, .281)
	hot := clamp(n.dot(key))
	fill := clamp(n.dot(W(.413, .342, .84)))
	bounce := clamp(n.dot(W(-.21, -.9, .17)))
	light := R(.521, .423, .514).add(R(.781, .689, .509).mul(hot)).add(R(.24, .28, .31).mul(fill)).add(R(.172, .127, .081).mul(bounce))
	h := key.add(view).unit()
	gloss := clamp(n.dot(h))
	gloss = sq(sq(sq(sq(gloss))))
	rim := sq(sq(1-clamp(view.dot(n)))) * clamp(.61-.69*n.x+.27*n.y)
	shine := R(1, .821, .488).mul(spec * (.71*gloss + .8*rim))
	return c.tint(light).add(shine)
}
func (s *scene3) triangle(a, b, c *renderVertex, mirrored bool) {
	p, q, r := a.screen, b.screen, c.screen
	pixels := s.front
	off := 0
	if mirrored {
		p, q, r = a.image, b.image, c.image
		pixels = s.mirror
		off = s.h / 2
	}
	den := (q.x-p.x)*(r.y-p.y) - (q.y-p.y)*(r.x-p.x)
	if abs(den) < 1e-8 {
		return
	}
	ax, ay := (r.y-p.y)/den, (p.x-r.x)/den
	bx, by := (p.y-q.y)/den, (q.x-p.x)/den
	xl, xh := max(0, int(min(p.x, q.x, r.x))), min(s.w-1, int(max(p.x, q.x, r.x)))
	yl, yh := max(off, int(min(p.y, q.y, r.y))), min(s.h-1, int(max(p.y, q.y, r.y)))
	if xl > xh || yl > yh {
		return
	}
	z0 := a.p.z + 2200
	dz1, dz2 := b.p.z-a.p.z, c.p.z-a.p.z
	dc1, dc2 := b.c.sub(a.c), c.c.sub(a.c)
	for j := yl; j <= yh; j++ {
		yy := float64(j) + .5 - p.y
		u := (float64(xl)+.5-p.x)*ax + yy*ay
		v := (float64(xl)+.5-p.x)*bx + yy*by
		idx := (j-off)*s.w + xl
		for i := xl; i <= xh; i++ {
			if min(u, v) >= -1e-7 && u+v <= 1.0000001 {
				depth := float32(z0 + u*dz1 + v*dz2)
				if depth >= pixels[idx].depth {
					pixels[idx] = fragment{depth, a.c.add(dc1.mul(u)).add(dc2.mul(v)).pix()}
				}
			}
			u += ax
			v += bx
			idx++
		}
	}
}
func (s *scene3) patch(w, h int, closed bool, surface func(float64, float64) (vec, C, float64)) {
	n := (w + 1) * (h + 1)
	if cap(s.grid) < n {
		s.grid = make([]renderVertex, n)
	} else {
		s.grid = s.grid[:n]
	}
	for j := 0; j <= h; j++ {
		for i := 0; i <= w; i++ {
			u, v := float64(i)/float64(w), float64(j)/float64(h)
			p, c, f := surface(u, v)
			x := project(p).mul(s.s)
			mirror := project(W(p.x, -p.y, p.z)).mul(s.s)
			s.grid[j*(w+1)+i] = renderVertex{p, x, mirror, c, f}
		}
	}
	for j := 0; j <= h; j++ {
		for i := 0; i <= w; i++ {
			ix := j*(w+1) + i
			a, b := max(0, i-1), min(w, i+1)
			if closed && (i == 0 || i == w) {
				a, b = w-1, 1
			}
			dx := s.grid[j*(w+1)+b].p.sub(s.grid[j*(w+1)+a].p)
			dy := s.grid[min(h, j+1)*(w+1)+i].p.sub(s.grid[max(0, j-1)*(w+1)+i].p)
			v := &s.grid[ix]
			v.c = s.shade(v.c, dx.cross(dy).unit(), v.p, v.sheen)
		}
	}
	for j := 0; j < h; j++ {
		for i := 0; i < w; i++ {
			ix := j*(w+1) + i
			a, b, c, d := &s.grid[ix], &s.grid[ix+1], &s.grid[ix+w+1], &s.grid[ix+w+2]
			s.triangle(a, b, d, false)
			s.triangle(a, d, c, false)
			if min(a.image.y, b.image.y, c.image.y, d.image.y) < float64(s.h) {
				s.triangle(a, b, d, true)
				s.triangle(a, d, c, true)
			}
		}
	}
}
func (s *scene3) ellipsoid(p, e1, e2, e3 vec, c C, spec float64, n int) {
	s.patch(n, max(5, n/2), true, func(u, v float64) (vec, C, float64) {
		st, ct := math.Sincos(tau * u)
		sv, cv := math.Sincos((v - .5) * (pi - .001))
		return p.add(e1.mul(ct * cv)).add(e2.mul(sv)).add(e3.mul(st * cv)), c, spec
	})
}
func (s *scene3) bead(p vec, r float64, c C, spec float64) {
	s.ellipsoid(p, W(r, 0, 0), W(0, r, 0), W(0, 0, r), c, spec, 10)
}
func (s *scene3) turn(a, b vec, r1, r2 float64, c C, spec float64) {
	v := b.sub(a).unit()
	u := normal(v)
	w := v.cross(u)
	s.patch(11, 1, true, func(x, y float64) (vec, C, float64) {
		sn, cs := math.Sincos(tau * x)
		r := lerp(r1, r2, y)
		return mix3(a, b, y).add(u.mul(r * cs)).add(w.mul(r * sn)), c, spec
	})
}
func (s *scene3) limb(a, b vec, profile []float64, c C, shine float64) {
	d := b.sub(a).unit()
	u := normal(d)
	v := d.cross(u)
	s.patch(24, len(profile)-1, true, func(x, y float64) (vec, C, float64) {
		sn, cs := math.Sincos(tau * x)
		r := profile[int(y*float64(len(profile)-1)+.5)]
		return mix3(a, b, y).add(u.mul(r * cs)).add(v.mul(r * sn)), c, shine
	})
}
func (s *scene3) sample(p P, mirror bool, base C, step float64) C {
	x, y := p.x*s.s, p.y*s.s
	off := 0
	pixels := s.front
	if mirror {
		off = s.h / 2
		pixels = s.mirror
	}
	if x < 1 || x > float64(s.w)-2 || y < float64(off)+1 || y > float64(s.h)-2 {
		return base
	}
	// Four subpixel samples. Empty fragments see the courtyard behind them.
	c := C{}
	for j := 0; j < 2; j++ {
		for i := 0; i < 2; i++ {
			x1 := min(s.w-1, max(0, int(x+step*(float64(i)-.5))))
			y1 := min(s.h-1, max(off, int(y+step*(float64(j)-.5))))
			a := pixels[(y1-off)*s.w+x1]
			if a.depth > 0 {
				c = c.add(a.rgb.col())
			} else {
				c = c.add(base)
			}
		}
	}
	return c.mul(.25)
}
