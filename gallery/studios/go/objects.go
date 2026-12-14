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
func (f *film) seabird(p V, size, phase, bank float64, col V) {
	f.swift(p, size, phase, bank, col, 1)
}
func (f *film) swift(p V, size, phase, bank float64, col V, direction float64) {
	d := p.z - f.eye.z
	if d < .3 {
		return
	}
	// A fast crescent-winged silhouette with a swept carpal joint.
	lean := .68 + .14*sin(.14*phase)
	a := V{direction * lean, .075 + .08*sin(.085*phase), direction * .85}.unit()
	sideways := V{-a.z, 0, a.x}.unit()
	high := sideways.cross(a)
	across := sideways.scale(cos(bank)).plus(high, sin(bank))
	high = across.cross(a)
	move := func(side, front, up float64) V {
		return p.plus(across, side*size).plus(a, front*size).plus(high, up*size)
	}
	nose, beak := move(0, .38, .02), move(0, .48, .01)
	throat, belly, tail := move(0, .28, -.045), move(0, 0, -.07), move(0, -.36, 0)
	left, right, spine := move(-.085, .12, 0), move(.085, .12, 0), move(0, .1, .082)
	tint := col.mix(f.haze, fogFactor(d*.006))
	for _, q := range []V{left, right} {
		f.tri(beak, nose, throat, tint)
		f.tri(q, nose, throat, tint)
		f.tri(q, nose, spine, tint)
		f.tri(q, belly, throat, tint)
		f.tri(q, belly, tail, tint)
		f.tri(q, spine, tail, tint)
	}
	f.tri(belly, tail, spine, tint)
	dh := sin(phase)*.4 + .04
	bend := .49*sin(phase-.82) - .11
	for _, b := range []float64{-1, 1} {
		prev, back := move(0, .245, .05), move(0, -.175, 0)
		f.tri(tail, back, move(b*.142, -.53, .005), tint)
		f.tri(move(b*.088, -.22, 0), back, move(b*.142, -.53, .005), tint)
		for j := 1; j <= 8; j++ {
			q := float64(j) / 8
			lift := q * (dh + (bend-dh)*q*q*.63)
			chord := .288 * (1 - pow4(q)) * (1.04 - .38*q)
			edge := .212 + .28*q - .95*q*q
			front := move(b*q, edge, lift)
			end := move(b*q, edge-chord, lift-.026)
			f.tri(front, prev, back, tint)
			f.tri(front, end, back, tint)
			prev, back = front, end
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

// Perspective-correct projective interpolation for near-field surfaces.
func (f *film) triGrad(a, b, c, ca, cb, cc V) {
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
				f.dep[l] = float32(d)
				f.img[l] = ca.scale(i*d).plus(cb, j*d).plus(cc, w*d)
			}
		}
	}
}

func (f *film) conifer(root V, H float64, seed int) {
	p := f.project(root)
	if p.z < .4 || p.x < -100 || p.x > float64(f.w)+100 || p.y < -10 {
		return
	}
	crown := root.add(V{.037 * H * index(seed+49), H, 0})
	f.stem(root, crown, .029*H, .003, rgb(0x201822))
	base := rgb(0x0c1e20).scale(.67 + .63*rng(seed+73))
	for j := 0; j < 22; j++ {
		a := float64(j) / 22
		phi := float64(j)*2.4 + float64(seed)
		v := V{cos(phi), 0, sin(phi)}
		r := H * (.14 + .12*rng(j*21+seed)) * (1 - a)
		trunk := root.mix(crown, .12+.86*a)
		peak := trunk.add(V{0, (.11 + .17*(1-a)) * H, 0})
		tip := trunk.plus(v, r).add(V{0, -.064 * H, 0})
		color := base.plus(V{57, 27, 8}, s(.06, -.99, v.x)*(.27+.73*a))
		f.tri(peak, trunk, tip, color)
		f.tri(peak, trunk, tip.add(V{r * .5, -.05 * H, r * .38}), color.scale(.71))
	}
}
