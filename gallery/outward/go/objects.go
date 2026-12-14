package main

// Opaque and translucent geometric details share the landscape z-buffer.
func (f *film) project(p V) V {
	q := p.sub(f.eye)
	k := f.focus / max(.01, q.z)
	if f.reflected {
		q.y = -q.y
	}
	return V{.5*float64(f.w) + q.x*k - f.focus*f.pan, f.horizon - q.y*k, q.z}
}
func (f *film) tri(a, b, c V, col V) {
	a = f.project(a)
	b = f.project(b)
	c = f.project(c)
	if min(a.z, b.z, c.z) < .1 {
		return
	}
	x0, y0 := max(0, int(min(a.x, b.x, c.x))), max(0, int(min(a.y, b.y, c.y)))
	x1, y1 := min(f.w-1, int(max(a.x, b.x, c.x))), min(f.h-1, int(max(a.y, b.y, c.y)))
	det := (b.y-c.y)*(a.x-c.x) + (c.x-b.x)*(a.y-c.y)
	if abs(det) < 1e-6 {
		return
	}
	for y := y0; y <= y1; y++ {
		for x := x0; x <= x1; x++ {
			u, v := float64(x)+.5-c.x, float64(y)+.5-c.y
			i, j := ((b.y-c.y)*u+(c.x-b.x)*v)/det, ((c.y-a.y)*u+(a.x-c.x)*v)/det
			if i < 0 || j < 0 || i+j > 1 {
				continue
			}
			l := y*f.w + x
			d := float32((a.z-b.z)*i + (c.z-b.z)*(1-i-j) + b.z)
			if f.dep[l] > d {
				f.dep[l] = d
				f.img[l] = col
			}
		}
	}
}

// Projected ellipses with soft radial falloff for spray, aperture blooms,
// backlit sand and other volumetric scatterers. Coordinates in world space.
func (f *film) puff(p V, rx, ry float64, c V, alpha float64) {
	q := f.project(p)
	if q.z < .33 {
		return
	}
	k := f.focus / q.z
	f.speck(q.x, q.y, q.z, max(.62, rx*k), max(.62, ry*k), c, alpha)
}
func (f *film) speck(X, Y, D, rx, ry float64, c V, alpha float64) {
	if alpha < .002 || X+rx < 0 || X-rx > float64(f.w) || Y+ry < 0 || Y-ry > float64(f.h) {
		return
	}
	i0, i1 := max(0, int(X-rx)), min(f.w-1, int(X+rx))
	j0, j1 := max(0, int(Y-ry)), min(f.h-1, int(Y+ry))
	invx, invy := 1/rx, 1/ry
	for y := j0; y <= j1; y++ {
		a := 1 - sq((float64(y)+.5-Y)*invy)
		for x := i0; x <= i1; x++ {
			i := y*f.w + x
			if float64(f.dep[i]) < D {
				continue
			}
			b := a - sq((float64(x)+.5-X)*invx)
			if b > 0 {
				f.img[i] = f.img[i].mix(c, min(1., b*b*alpha))
			}
		}
	}
}

// A thick taper in world space. Handy for fine cables, birds' legs,
// branches, spires and the edge of a waterfall.
func (f *film) stem(a, b V, ra, rb float64, col V) {
	v := b.sub(a)
	k := V{v.y, -v.x, 0}.unit()
	ar, br := k.scale(ra), k.scale(rb)
	f.tri(a.sub(ar), a.add(ar), b.sub(br), col)
	f.tri(a.add(ar), b.add(br), b.sub(br), col)
}

// Each translucent ribbon carries a material coordinate, time since
// launch and density. Stretch the turbulence as the sheet accelerates.
func (f *film) curtain(a, b, c, ca, cb, cc V) {
	a = f.project(a)
	b = f.project(b)
	c = f.project(c)
	if min(a.z, b.z, c.z) < .1 {
		return
	}
	x0, y0 := max(0, int(min(a.x, b.x, c.x))), max(0, int(min(a.y, b.y, c.y)))
	x1, y1 := min(f.w-1, int(max(a.x, b.x, c.x))), min(f.h-1, int(max(a.y, b.y, c.y)))
	det := (b.y-c.y)*(a.x-c.x) + (c.x-b.x)*(a.y-c.y)
	if abs(det) < 1e-6 {
		return
	}
	az, bz, cz := 1/a.z, 1/b.z, 1/c.z
	for y := y0; y <= y1; y++ {
		for x := x0; x <= x1; x++ {
			u, v := float64(x)+.5-c.x, float64(y)+.5-c.y
			i, j := ((b.y-c.y)*u+(c.x-b.x)*v)/det, ((c.y-a.y)*u+(a.x-c.x)*v)/det
			if i < 0 || j < 0 || i+j > 1 {
				continue
			}
			w := (1 - i - j) * cz
			i *= az
			j *= bz
			l := y*f.w + x
			d := 1 / (i + j + w)
			if float64(f.dep[l]) > d {
				tex := ca.scale(i*d).plus(cb, j*d).plus(cc, w*d)
				q, r := f.ripples.read(.925*tex.x, .77*(tex.y-f.t))
				opacity := s(1., .811, abs(tex.x)) * clamp(.14+.37*tex.z+.21*q+.26*r)
				if opacity < .012 {
					continue
				}
				tint := rgb(0x295e75).mix(V{235, 266, 262}, clamp(.149+.879*tex.z+.22*q+.093*r))
				under := f.img[l]
				if f.dep[l] > 1e5 {
					under = rgb(0xffdfab)
				}
				f.img[l] = under.mix(tint, opacity)
				f.dep[l] = float32(d)
			}
		}
	}
}

// Deodar cedars grow in layers of drooping branches. Tiny notches in the
// canopy are carved with the same world-locked material as the bank shrubs.
func (f *film) conifer(root V, H float64, seed int) {
	p := f.project(root)
	if p.z < .4 {
		return
	}
	extent := f.focus * H / p.z
	if p.x < -extent*.39 || p.x > float64(f.w)+extent*.39 || p.y < -extent*1.2 || p.y > float64(f.h)+extent*1.2 {
		return
	}
	crown := root.add(V{.034 * H * index(seed+49), H, 0})
	f.stem(root, crown, .013*H, .0017*H, rgb(0x2d241b))
	base := rgb(0x072524).scale(.68 + .59*rng(seed+73))
	for j := 0; j < 54; j++ {
		t := float64(j) / 54.
		id := seed*79 + j*37
		phi := float64(j)*2.4 + float64(seed)
		v := V{cos(phi), 0, sin(phi)}
		r := H * (.18 + .119*rng(id+4)) * (1 - t*t)
		start := root.mix(crown, .109+.89*t)
		end := start.plus(v, r).add(V{0, -.202*r + .058*H*index(id+3), 0})
		tip := f.project(end)
		src := f.project(start)
		X, Y := (src.x+tip.x)*.5, (src.y+tip.y)*.5
		rx := abs(tip.x-src.x)*.59 + .019*extent
		ry := (.039 + .038*rng(id+1)) * extent * (1 - .64*t)
		tilt := .52 * (tip.y - src.y) * (tip.x - src.x) / rx
		dz := .5 * (tip.z - src.z) * (tip.x - src.x) / rx
		offset := rng(id + 2)
		lit := s(.23, -1, v.x) * (.19 + .81*t) * (.2 + .68*rng(id+7))
		col := base.plus(V{119, 119, 28}, lit)
		for y := max(0, int(Y-ry*1.46-abs(tilt))); y <= min(f.h-1, int(Y+ry*1.46+abs(tilt))); y++ {
			for x := max(0, int(X-rx)); x <= min(f.w-1, int(X+rx)); x++ {
				u := (float64(x) + .5 - X) / rx
				a := (float64(y) + .5 - Y - u*tilt) / ry
				z := 1 - u*u - a*a
				if z < 0 {
					continue
				}
				p := y*f.w + x
				depth := float32(.5*(src.z+tip.z) + u*dz - .019*H*z)
				if f.dep[p] <= depth {
					continue
				}
				q, b := f.leaf[0].read(offset+.102*u, .41*offset+.036*a)
				if z < .29+.52*b-.47*q {
					continue
				}
				f.img[p] = col.scale(max(.2, .82-.24*a+.43*q+.17*b)).plus(V{69, 61, 23}, safe(-a*.62+q*.46+b*.51-.24))
				f.dep[p] = depth
			}
		}
	}
}
