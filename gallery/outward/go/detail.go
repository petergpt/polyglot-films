package main

import "math"

// Fractured surfaces and foliage have sub-mesh texture mapped in world
// space. Mip levels are reduced from the original procedural signal.
type pyramid []atlas

func mip(a atlas) pyramid {
	p := pyramid{a}
	for a.w >= 8 {
		w := a.w >> 1
		b := atlas{w, make([]pair, w*w)}
		for y := 0; y < w; y++ {
			for x := 0; x < w; x++ {
				j := y*2*a.w + 2*x
				l, r, o, t := a.v[j], a.v[j+1], a.v[j+a.w], a.v[j+a.w+1]
				b.v[y*w+x] = pair{.25 * (l.a + r.a + o.a + t.a), .25 * (l.b + r.b + o.b + t.b)}
			}
		}
		a = b
		p = append(p, a)
	}
	return p
}
func (p pyramid) sample(u, v, footprint float64) (float64, float64) {
	v0 := max(1., footprint*float64(p[0].w))
	i := clampI(int((math.Float64bits(v0)>>52)&2047)-1023, 0, len(p)-1)
	a, b := p[i].read(u, v)
	if i == len(p)-1 {
		return a, b
	}
	d := float64(uint(1) << uint(i))
	r, l := p[i+1].read(u, v)
	return mix(a, r, v0/d-1), mix(b, l, v0/d-1)
}
func bark() pyramid {
	return mip(texture(1024, func(x, y float64) (float64, float64) {
		a := tilefb(x, y, 8, 6, .52)
		b := tilefb(y-.39, x+.42, 4, 6, .54)
		t := tilefb(x+.028*b, y-.016*a, 16, 6, .69)
		q := tilefb(y+.018*a, x+.08*b, 8, 7, .63)
		fault := s(.38, .006, abs(q))
		line := tilefb(x+.019*a, y*3+.054*b, 32, 5, .49)
		return t + .37*a - .93*fault + .62*line, .72*b + .48*t + .5*q
	}))
}
func canopy() pyramid {
	const n = 1024
	a := texture(n, func(x, y float64) (float64, float64) {
		return tilefb(x, y, 4, 6, .64), tilefb(x, y, 16, 6, .62)
	})
	// Layered, self-occluding hemispheres. Clusters and individual leaflets
	// use the same local up direction to maintain a coherent rim light.
	for j := 0; j < 146000; j++ {
		seed := j * 21
		x0, y0 := int(n*rng(seed)), int(n*rng(seed+1))
		radius := (1 + 34/(1+float64(j)*.00177)) * (.33 + 1.28*rng(seed+2))
		ry := radius * (.39 + .95*rng(seed+3))
		col := index(seed + 4)
		for y := -int(ry); y <= int(ry); y++ {
			Y := float64(y) / ry
			for x := -int(radius); x <= int(radius); x++ {
				X := float64(x) / radius
				zz := 1 - X*X - Y*Y
				if zz < 0 {
					continue
				}
				Z := sqrt(zz)
				intensity := float32(.45*X - .88*Y - .37*Z + col*.37)
				k := ((y+y0)&(n-1))*n + ((x + x0) & (n - 1))
				u := a.v[k]
				u.a = .89*u.a + .54*intensity + .091
				u.b = .91*u.b + .42*float32(col)
				a.v[k] = u
			}
		}
	}
	return mip(a)
}

type shrub struct {
	p, col  V
	r, seed float64
}

func forest(f *film, leaf pyramid) {
	var trees []shrub
	if f.state == nil {
		g := f.land
		for j := 1; j < len(g.rows); j++ {
			r := &g.rows[j]
			if r.z > 185 {
				break
			}
			rate := (r.z - g.rows[j-1].z) * r.step / .145
			for i := 1; i < len(r.v)-1; i++ {
				seed := (i + j*2047) * 7
				q := r.v[i]
				Y := float64(q.h)
				X := r.x0 + r.step*float64(i)
				if Y < .17 || Y > 57 || rng(seed) > rate {
					continue
				}
				breadth := noise(X*.73, r.z*.5+1.32) + .57*noise(X*2.4, r.z*1.59)
				if breadth+rng(seed+2)*1.25 < .83 {
					continue
				}
				radius := (.09 + .29*rng(seed+3)) * (1 + .25*breadth)
				c := q.color().mul(V{.93, 1, .79}).plus(V{3, 6, 4}, rng(seed+1))
				trees = append(trees, shrub{V{X, Y + radius*.17, r.z - radius*.35}, c, radius, rng(seed + 4)})
			}
		}
		f.state = trees
	} else {
		trees = f.state.([]shrub)
	}
	for _, a := range trees {
		if a.p.z < f.eye.z+2.7 {
			continue
		}
		p := f.project(a.p)
		rad := f.focus * a.r / p.z
		if rad < .76 || p.x < -rad || p.x > float64(f.w)+rad || p.y < -rad*1.36 || p.y > float64(f.h)+rad {
			continue
		}
		seed := a.seed
		px := p.x + rad*.096*sin(5.6*f.t+seed*32)
		for y := max(0, int(p.y-rad*1.31)); y <= min(f.h-1, int(p.y+rad*.97)); y++ {
			v := (float64(y) + .5 - p.y) / rad
			for x := max(0, int(px-rad)); x <= min(f.w-1, int(px+rad)); x++ {
				u := (float64(x) + .5 - px) / rad
				z := 1 - u*u - sq(v*.89+.14)
				if z < 0 {
					continue
				}
				id := y*f.w + x
				d := float32(p.z - a.r*sqrt(z)*.65)
				if f.dep[id] <= d {
					continue
				}
				h, b := leaf[0].read(seed+.042*u, .5*seed+.046*v)
				if z < .43+.49*b+.27*h {
					continue
				}
				shade := .8 - .37*v + .21*u + .48*h + .27*b
				tint := a.col.scale(max(.13, shade)).plus(V{11, 7, 2}, safe(-.86*v+.46*h))
				if f.dep[id]-d < float32(a.r*1.62) {
					tint = tint.mix(f.img[id], .44*clamp(.84+v-.32*b))
				}
				f.img[id] = tint
				f.dep[id] = d
			}
		}
	}
}
