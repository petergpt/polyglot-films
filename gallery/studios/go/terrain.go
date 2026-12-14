package main

import "math"

// The survey grid follows the frustum. Range increases geometrically,
// so that a near ripple and a mountain thirty kilometres away can both
// occupy several sample points per final pixel. It stays fixed to the world.
type summit struct{ h, r, g, b float32 }

func (p summit) color() V   { return V{float64(p.r), float64(p.g), float64(p.b)} }
func (p *summit) paint(c V) { p.r = float32(c.x); p.g = float32(c.y); p.b = float32(c.z) }

type ridge struct {
	z, step, x0, high float64
	v                 []summit
}
type land struct {
	rows   []ridge
	across int
}
type patch struct {
	x, h, z, dx                        float64
	n                                  V
	sun, shadow, occlusion, curve, mat float64
}
type terrainFn func(x, z, step float64) (height, material float64)
type shaderFn func(p patch) V

func (r *ridge) height(x float64) float64 {
	q := (x - r.x0) / r.step
	i := clampI(int(q), 0, len(r.v)-2)
	return mix(float64(r.v[i].h), float64(r.v[i+1].h), clamp(q-float64(i)))
}
func (g *land) point(x, z float64) float64 {
	i, j := 0, len(g.rows)-1
	for j-i > 1 {
		k := (i + j) >> 1
		if g.rows[k].z > z {
			j = k
		} else {
			i = k
		}
	}
	return mix(g.rows[i].height(x), g.rows[j].height(x), clamp((z-g.rows[i].z)/(g.rows[j].z-g.rows[i].z)))
}

func survey(dim int, far, offset, radius float64, sun V, elev terrainFn, paint shaderFn) *land {
	n, m := dim, dim*2/3
	g := &land{make([]ridge, m), n}
	all := make([]summit, m*n)
	for j := 0; j < m; j++ {
		z := offset * (math.Pow(1+far/offset, float64(j)/float64(m-1)) - 1)
		width := (z + offset) * radius
		r := ridge{z, 2 * width / float64(n-1), -width, -1e10, all[j*n : (j+1)*n]}
		for i := 0; i < n; i++ {
			x := r.x0 + float64(i)*r.step
			h, material := elev(x, z, r.step)
			r.high = max(r.high, h)
			r.v[i] = summit{float32(h), float32(material), 0, 0}
		}
		g.rows[j] = r
	}
	// Sweep the light horizon from the sun toward the camera. Project a
	// stretched shadow plane to the next row, retaining the incident height.
	prev, cur := make([]float64, n), make([]float64, n)
	light := sun.unit()
	for j := m - 1; j >= 0; j-- {
		r := &g.rows[j]
		r0, r1 := &g.rows[max(0, j-1)], &g.rows[min(m-1, j+1)]
		dz := r1.z - r.z
		bias := dz * sun.y / max(.015, sun.z)
		sx := dz * sun.x / max(.015, sun.z)
		for i := 0; i < n; i++ {
			p := &r.v[i]
			x, h := r.x0+float64(i)*r.step, float64(p.h)
			fx := (x + sx - r1.x0) / r1.step
			idx := clampI(int(fx), 0, n-2)
			fence := -1.e5
			if j < m-1 && idx > 0 && idx < n-2 {
				fence = mix(prev[idx], prev[idx+1], fx-float64(idx)) - bias
			}
			cur[i] = max(fence, h)
			left, right := float64(r.v[max(i-1, 0)].h), float64(r.v[min(n-1, i+1)].h)
			back, front := r1.height(x), r0.height(x)
			normal := V{(left - right) * .5 / r.step, 1, (front - back) / (r1.z - r0.z)}.unit()
			shadow := s(-r.step*.95, r.step*.78, h-fence+.25*r.step)
			shade := max(0., light.dot(normal))
			curve := (4*h - left - right - front - back) * normal.y / r.step
			// Broad, secondary occlusion sampled outside the normal footprint.
			k := min(28, n/80)
			near, far := &g.rows[max(j-k/2, 0)], &g.rows[min(m-1, j+k/2)]
			broad := float64(r.v[max(i-k, 0)].h) + float64(r.v[min(n-1, i+k)].h) + near.height(x) + far.height(x) - 4*h
			ambient := clamp(.94 + .105*curve - .105*broad*normal.y/(r.step*float64(k)))
			albedo := paint(patch{x, h, r.z, r.step, normal, shade, shadow, ambient, curve, float64(p.r)})
			p.paint(albedo)
		}
		prev, cur = cur, prev
	}
	return g
}

type edge struct {
	y, h, d float64
	color   V
	top     int
}

func (f *film) landscape(g *land, mirror, ceiling bool) {
	w, h := f.w, f.h
	dst, dep := f.img, f.dep
	eyeY := f.eye.y
	sign := 1.
	if ceiling {
		sign = -1
	}
	if mirror {
		dst = f.reflect
		dep = f.rdep
		eyeY = -eyeY
	}
	// Column span rasterization. For a reflection we march the abovewater
	// surface back toward its shore so that near details eclipse the far bank.
	e := f.edges
	base := f.horizon
	if ceiling {
		base = float64(h) - base
	}
	if mirror {
		base = float64(h) - base
	}
	if mirror && ceiling {
		mirror = false
		ceiling = false
	}
	for i := 0; i < w; i++ {
		e[i] = edge{y: float64(h), top: h}
	}
	prevZ := -1.
	for j := range g.rows {
		k := j
		if mirror {
			k = len(g.rows) - 1 - j
		}
		r := &g.rows[k]
		d := r.z - f.eye.z
		if d < .18 {
			continue
		}
		if mirror && r.high <= 0 {
			prevZ = -1
			continue
		}
		yscale := sign * f.focus / d
		mid := (f.eye.x + f.pan*d - r.x0) / r.step
		stride := d / (f.focus * r.step)
		left := mid - (float64(w)-1)*.5*stride
		for x := 0; x < w; x++ {
			u := left + float64(x)*stride
			i := int(u)
			if i < 0 || i >= g.across-1 {
				continue
			}
			a, b := r.v[i], r.v[i+1]
			u -= float64(i)
			level := mix(float64(a.h), float64(b.h), u)
			y := base + (eyeY-level)*yscale
			last := &e[x]
			// Ignore submerged facets in the mirror pass. Keep a one-cell overlap
			// across the shoreline, which is hidden by the direct terrain pass.
			c := a.color().mix(b.color(), u)
			if mirror {
				if prevZ > 0 && (level > 0 || last.h > 0) && y > last.y {
					top := max(0, int(last.y+.5))
					bottom := min(h, int(y+.5))
					if top < bottom {
						dy := 1 / (y - last.y)
						for iy := top; iy < bottom; iy++ {
							q := (float64(iy) + .5 - last.y) * dy
							l := (h-1-iy)*w + x
							dst[l] = last.color.mix(c, q)
							dep[l] = float32(mix(prevZ, d, q))
						}
					}
				}
			} else if y < float64(last.top)-.5 && y < last.y {
				top := max(0, int(y+.5))
				dy := 1 / (last.y - y)
				for iy := top; iy < last.top; iy++ {
					q := clamp((float64(iy) + .5 - y) * dy)
					l := iy*w + x
					if ceiling {
						l = (h-1-iy)*w + x
					}
					dist := float32(mix(d, max(prevZ, .15), q))
					if dep[l] > dist {
						dst[l] = c.mix(last.color, q)
						dep[l] = dist
					}
				}
				last.top = top
			}
			last.y = y
			last.h = level
			last.color = c
		}
		prevZ = d
	}
}
