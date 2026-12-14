package main

// 11. A wall survey laid on its side. Cross sections of the two canyon
// walls form an irregular ribbon of negative space. Powder and grains pass
// through the beam at different depths.
func slot(v *world) {
	v.water = false
	v.contrast = 1.066
	v.exposure = .961
	v.bloom = .245
	v.vignette = .48
	v.shot = func(f *film) {
		t := f.t
		f.camera(V{-.43 + .67*t, 1.19 + .27*sin(pi*t), .3 + 2.34*t}, .073-.173*t, .594+.027*t, .662+.063*t)
	}
	const cols = 1251
	const rows = 1304
	type sides struct{ l, r summit }
	wall := func(z, y, b float64) float64 {
		q := .56*sin(.82*z-.71*y) + .33*sin(1.531*z+.817*y) + .22*sin(.86*y+.11*z)
		curve := 1.56 + .46*sin(.691*z+.391*y) + .39*sin(y*1.71+z*1.08+b*.336) + .081*rough(y*.8, z*1.41)
		q += s(11, 16, z) * 2.96
		return q + b*curve
	}
	type crossSection struct {
		z float64
		v []sides
	}
	sections := make([]crossSection, rows)
	points := make([]sides, rows*cols)
	const low = -.11
	const high = 16.
	step := (high - low) / (cols - 1)
	for j := 0; j < rows; j++ {
		z := .2 + 27.83*float64(j)/float64(rows-1)
		r := crossSection{z, points[j*cols : (j+1)*cols]}
		for i := 0; i < cols; i++ {
			y := low + float64(i)*step
			r.v[i].l.h = float32(wall(z, y, -1))
			r.v[i].r.h = float32(wall(z, y, 1))
		}
		sections[j] = r
	}
	for j, r := range sections {
		a, b := sections[max(0, j-1)], sections[min(rows-1, j+1)]
		for i := 0; i < cols; i++ {
			y := low + float64(i)*step
			for _, side := range []float64{-1, 1} {
				q := &r.v[i].l
				near, far := a.v[i].l.h, b.v[i].l.h
				up, dn := r.v[min(i+1, cols-1)].l.h, r.v[max(0, i-1)].l.h
				if side > 0 {
					q = &r.v[i].r
					near, far = a.v[i].r.h, b.v[i].r.h
					up, dn = r.v[min(i+1, cols-1)].r.h, r.v[max(0, i-1)].r.h
				}
				n := V{-side, side * float64(up-dn) / (2 * step), side * float64(far-near) / (b.z - a.z)}.unit()
				x := float64(q.h)
				z := r.z
				width := float64(r.v[i].r.h - r.v[i].l.h)
				interior := s(1.02, 4.95, width)
				light := .13 + .34*n.y + .36*interior + .13*sin(.46*z+.78*y) + .1*safe(n.z)
				bounce := s(-.19, .92, light)
				rock := rgb(0x22112d).mix(rgb(0xae2d1e), bounce)
				rock = rock.mix(rgb(0xff8629), s(.43, .89, light))
				rock = rock.mix(rgb(0xffea9b), s(.81, 1.02, light))
				zone := .47 + .53*sin(1.11*z+x*.49-y*.43)
				q.paint(rock.plus(V{8, 13, 44}, zone*(1-bounce)).scale(.54 + .53*s(-.24, 1., y)))
			}
		}
	}
	v.direct = func(f *film) {
		t := f.t
		F := f.focus
		base := V{-.21 + .56*t, 0, 8.63 - .54*t}
		for y := 0; y < f.h; y++ {
			sy := (f.horizon - .5 - float64(y)) / F
			floorZ := 1.e6
			if sy < 0 {
				floorZ = -f.eye.y / sy
			}
			left, right := 0, f.w-1
			lastL, lastR := -1., float64(f.w)+1
			lastA, lastB := V{}, V{}
			d0 := 0.
			for j := 0; j < rows && left <= right; j++ {
				section := &sections[j]
				d := section.z - f.eye.z
				if d < .1 {
					continue
				}
				if d > floorZ {
					break
				}
				u := (f.eye.y + sy*d - low) / step
				k := int(u)
				if k < 0 || k >= cols-1 {
					break
				}
				a, b := section.v[k], section.v[k+1]
				u -= float64(k)
				center := .5*float64(f.w) - f.pan*F
				px := center + (mix(float64(a.l.h), float64(b.l.h), u)-f.eye.x)*F/d
				qx := center + (mix(float64(a.r.h), float64(b.r.h), u)-f.eye.x)*F/d
				l, r := a.l.color().mix(b.l.color(), u), a.r.color().mix(b.r.color(), u)
				if px > lastL {
					for left <= right && float64(left)+.5 <= px {
						k := y*f.w + left
						v := clamp((float64(left) + .5 - lastL) / (px - lastL))
						f.img[k] = lastA.mix(l, v)
						f.dep[k] = float32(mix(d0, d, v))
						left++
					}
				}
				if qx < lastR {
					for right >= left && float64(right)+.5 >= qx {
						k := y*f.w + right
						v := clamp((float64(right) + .5 - lastR) / (qx - lastR))
						f.img[k] = lastB.mix(r, v)
						f.dep[k] = float32(mix(d0, d, v))
						right--
					}
				}
				d0 = d
				lastA, lastB = l, r
				lastL, lastR = px, qx
			}
			a0, b0 := -1e3, 1e3
			if floorZ < 28. && left <= right {
				a0, b0 = wall(floorZ+f.eye.z, 0, -1), wall(floorZ+f.eye.z, 0, 1)
			}
			for x := left; x <= right; x++ {
				k := y*f.w + x
				f.dep[k] = float32(floorZ)
				f.img[k] = V{249, 76, 19}
			}
			for x := 0; x < f.w; x++ {
				i := y*f.w + x
				sx := (float64(x)+.5-float64(f.w)*.5)/F + f.pan
				d := float64(f.dep[i])
				X := f.eye.x + sx*d
				Y := f.eye.y + sy*d
				Z := d + f.eye.z
				c := f.img[i]
				if d > 1000 {
					c = rgb(0xffdf96)
				} else if Y < .001 {
					spot := bell((X-base.x)/.59) * bell((Z-base.z)/1.31)
					c = rgb(0x643738).mix(rgb(0xdb7341), clamp(.23+.31*X+.27*noise(.65*X, .52*Z)))
					touch := s(-.08, .81, min(abs(X-a0), abs(X-b0)))
					stone := noise(34*X, 36*Z)
					c = c.scale((.94+.16*stone+.16*noise(8*X, 7*Z))*(.28+.71*touch)).plus(V{364, 226, 107}, spot)
					c = c.plus(V{45, 24, 9}, s(.53, .81, stone))
				} else {
					// Successive bedding planes rise and curl with the wall itself.
					wave := Y + .115*X + .15*sin(.73*Z+.9*X) + .043*noise(1.1*Y, .99*Z) - .14*Z
					reed := noise(19*wave, .54*Z+.16*X)
					grain := noise(66*wave, .89*Z+X)
					fault := pow8(clamp(1 - abs(noise(7*wave, 1.21+Z*.14))))
					fine := noise(wave*128, .76*X+.28*Z)
					edge := s(-.16, .68, Y)
					absorb := (.94 + .11*reed + .091*grain - .19*fault + .116*noise(X*67+Y*61, Z*51) + .058*fine) * (.47 + .53*edge)
					c = c.scale(absorb)
				}
				c = c.plus(V{89, 33, 17}, fogFactor(d*.079))
				// Ray integral through a narrow illuminated tube of dust.
				Y0 := f.eye.y + sy*(base.z-f.eye.z)
				radial := f.eye.x + sx*(base.z-f.eye.z) - base.x + .35*Y0
				q := radial / (.29 + .051*max(0., Y0))
				visibility := s(base.z-1.16, base.z+.49, Z) * s(-.38, .02, Y0)
				atmosphere := .89 + .14*rough(radial*3.76+t*4.1, Y0*1.07+t*.55)
				shaft := visibility * (.56*bell(q*.46) + .46*s(1.17, .49, abs(q))) * atmosphere
				c = c.plus(V{231, 152, 89}, shaft)
				f.img[i] = c
			}
		}
		// A loosened lip slips. Coarse grains precede a fine fan of dust.
		for j := 0; j < 22168; j++ {
			k := j*9 + 549
			emit := .089 + .54*rng(k)
			dt := 6 * (t - emit)
			if dt < 0 || dt > 1.44 {
				continue
			}
			speed := .58 + 1.06*rng(k+1)
			Y := 6.67 - .21*dt - 4.71*dt*dt
			z := 7.57 + .06*index(k+2) + .24*dt*index(k+3)
			X := 1.33 - speed*dt + .068*index(k+4) + .12*sin(29*emit+z)
			if Y < 0 {
				bounce := dt - 1.168
				Y = .018 + .67*bounce - 3.61*bounce*bounce
				if Y < 0 {
					continue
				}
			}
			energy := (.53 + .27*sin(emit*32)) * s(.09, .21, emit) * s(.63, .5, emit)
			r := .0018 + .0055*rng(k+5)
			f.puff(V{X, Y, z}, r, r*(1+3.2*dt), V{267, 141, 56}, .72*energy)
		}
		for n := 0; n < 836; n++ {
			age := t - .269 - .5*rng(n*3+16)
			if age < 0 {
				continue
			}
			r := .051 + .62*age
			X := .41 - 1.7*age + (.32+age)*index(n*3+12)
			f.puff(V{X, .094 + age*(.91+.63*index(n*3+13)), 7.57 + index(n*3+14)*.62}, r*1.34, r, V{273, 164, 85}, s(.57, .09, age)*.056)
		}
		// Thin curtains of drifting particles articulate the shaft in 3D.
		for n := 0; n < 13728; n++ {
			j := n * 8
			z := base.z + .92*index(j+2)
			y := 6.93 * frac(rng(j+3)-t*(.47+.17*rng(j+4)))
			x := -.62 + index(j)*1.68 + .29*sin(2.41*y+t*4.18+float64(n))
			a := bell((x-base.x+.35*y)/.57) * bell((z-base.z)/.91)
			r := .0028 + .011*pow8(rng(j+6))
			f.puff(V{x, y, z}, r, r*1.42, V{474, 362, 191}, a)
		}
	}
}
