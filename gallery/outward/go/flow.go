package main

func (f *film) falls() {
	for c, p := range cascades {
		const strips = 83
		if p.z < f.eye.z+4 {
			continue
		}
		var pos, ink [strips + 1]V
		for j := 0; j <= 139; j++ {
			u := 1 - float64(j)/139*2
			z := p.z + u*p.width
			X := shore(p.bank, z)
			v := pouring(z, c)
			var left, last V
			for i := 0; i <= strips; i++ {
				q := float64(i) / strips
				age := sqrt(p.drop/4.89) * q
				a := rough(2.83*z, 4.1*(age-f.t))
				b := noise(z*6.4, 9.1*(age-f.t))
				x := X + p.bank*(.47-age*p.speed*v+(.12*a+.059*b)*q+.15*q*q*a)
				y := p.drop + .29 + .079*b + .065*a - 5.14*age*age
				point := V{x, y, z + .22*a*q + .32*q*q}
				grain := noise(z*16.8, 5.43*(age-f.t)) + .57*noise(z*22.33, 17.22*(age-f.t))
				shade := clamp(.53 + .22*a + .216*b + .14*grain + .18*noise(9.1*z, 1.1) + .096*q - .19*pow4(u))
				inkNow := V{u, age, shade}
				if i > 0 {
					if j > 0 {
						f.curtain(pos[i-1], pos[i], point, ink[i-1], ink[i], inkNow)
						f.curtain(pos[i-1], point, left, ink[i-1], inkNow, last)
					}
					pos[i-1], ink[i-1] = left, last
				}
				left, last = point, inkNow
			}
			pos[strips], ink[strips] = left, last
		}
		if f.reflected {
			continue
		}
		for j := 0; j < 14971; j++ {
			i := j*17 + 531*c
			z := p.z + p.width*index(i)
			age := frac(rng(i+1)+f.t/sqrt(p.drop/4.89)) * sqrt(p.drop/4.89)
			a := rough(z*1.77, 3.33*(age-f.t))
			speed := p.speed * (pouring(z, c) + .14*a + .21*index(i+3))
			x := shore(p.bank, z) + p.bank*(.39-age*speed)
			y := p.drop + .29 - 4.91*age*age + .17*index(i+2)
			r := .011 + .04*pow4(rng(i+7))
			f.puff(V{x, y, z + .17*a*age}, r, r*(1.84+age*1.95), V{235, 255, 249}, .23+.37*rng(i+6))
		}
	}
}
func (f *film) mirror(x, y float64, origin int, depth float64) V {
	x = max(0., min(float64(f.w-1), x))
	y = min(float64(f.h-1), max(0., f.horizon, y))
	i, j := int(x), int(y)
	a, b := float64(i), float64(j)
	nx, ny := min(f.w-1, i+1), min(f.h-1, j+1)
	// At the bank a displaced ray can leave the reflected surface.
	// Return to the undisturbed ray before it samples sky through a rock.
	if depth < .81 && f.rdep[origin] < 1e5 && max(f.rdep[j*f.w+i], f.rdep[j*f.w+nx], f.rdep[ny*f.w+i], f.rdep[ny*f.w+nx]) > 1e5 {
		return f.reflect[origin]
	}
	top := f.reflect[j*f.w+i].mix(f.reflect[j*f.w+nx], x-a)
	bottom := f.reflect[ny*f.w+i].mix(f.reflect[ny*f.w+nx], x-a)
	return top.mix(bottom, y-b)
}
func (f *film) current() {
	F := f.focus
	w, h := float64(f.w), float64(f.h)
	k, t := f.k, f.t
	p := f.trail
	dt := (k - hit) / 24.
	for y := max(0, int(f.horizon)); y < f.h; y++ {
		v := (float64(y) + .5 - f.horizon) / F
		if v <= .0001 {
			continue
		}
		d := f.eye.y / v
		Z := d + f.eye.z
		for x := 0; x < f.w; x++ {
			i := y*f.w + x
			if float64(f.dep[i]) <= d {
				continue
			}
			u := (float64(x)+.5-.5*w)/F + f.pan
			X := f.eye.x + d*u
			a, b := f.ripples.read(X*.041-t*.011, Z*.112+.138*t)
			q, r := f.ripples.read(X*.081+.021*t, Z*.241+.198*t)
			strength := .44 + .51*s(17, 91, k)
			sx := (.014*a + .006*q + .009*b) * strength
			sz := (.014*b + .011*r + .009*q) * strength
			if dt > 0 && dt < 2.4 {
				dx, dz := X-.68, Z-contact+dt*1.69
				dist := hypot(dx, dz) + .001
				v := dist - 2.97*dt + .061*q
				wake := .073 * sin(14*v+.46*a) * s(-1.94, -.23, v) * s(.41, .06, v) * s(2.4, .24, dt)
				sx += wake * dx / dist
				sz += wake * dz / dist
			}
			// Oblique standing wave pushed out by the left cascade. Rough
			// water redirects the actual mirror instead of painting an outline.
			white := 0.
			if X > -8.7 && X < .83 && Z < 39 && Z > 22 {
				ridge := Z - crest(X, t) + .16*a + .086*b
				weight := surge(X) * s(2.2, .16, abs(ridge)) * (.63 + .26*r + .114*b)
				sx += weight * (.071*sin(8.76*ridge+q) + .033*r)
				sz += weight * (.133*sin(6.9*ridge+.4*r) + .055*b)
				white += .88 * weight * s(-.184, .71, a*.71+q*.47+r*.43)
			}
			dx, dz := X-f.seal.p.x, Z-f.seal.p.z
			near := s(.44, .07, f.seal.p.y)
			if k > 40 && near > .01 {
				shape := abs(dx) - .64 - .233*dz + .07*r
				turn := near * s(-.41, .24, dz) * s(5.31, .36, dz) * bell(shape/.22)
				sx += .039 * turn * dx
				sz += .046 * turn * sin(shape*27+2*q)
				white += turn * .64 * s(-.36, .69, q+.36*r+.17*a)
			}
			aperture := 0.
			if k < 43 {
				U := 2 * ((float64(x)+.5)/w - p.centreX) / p.zoom
				V := 2 * ((float64(y)+.5)/h - p.centreY) / p.zoom
				edge := 1.461 - .613*s(0, 9, k) - .091*s(21, 42, k) - .669*s(39, 43, k)
				arc := hypot(U, V+.061*U*U) + .092*a + .026*r + .055*b
				m := arc - edge
				curl := .21 * s(0, 8, k) * sin(48*m+1.67*a) * s(-.18, -.01, m) * s(.31, .036, m)
				sx += curl * U
				sz += curl * V
				if abs(U) < 1 && abs(V) < 1 {
					aperture = s(.049, -.046, m)
					if k > 5 {
						aperture *= s(.993, .948, max(abs(U), abs(V)))
					}
					flicker := .024 + .084*abs(q) + .28*pow8(clamp(.52+.45*r))
					aperture *= 1. - s(0, 22, k)*flicker
					aperture *= 1. - s(.002, .71, safe(curl*9))
				}
			}
			fresnel := .201 + .73*pow4(1-clamp(.72*(v-.83*sz+.41*u*sx)))
			if k < 44 {
				fresnel += .31 * s(46, 9, k)
			}
			depth := max(0., (float64(f.dep[i])-d)*v)
			fetch := F * s(0, .254, depth)
			px := float64(x) + fetch*(.68*sx-.39*u*sz)
			py := float64(y) + fetch*1.08*sz
			bounce := f.mirror(px, py, i, depth)
			tint := rgb(0x026776).mix(rgb(0x45d0a5), clamp(.51+.23*a+.47*b)).scale(.65 + .18*q)
			tint = tint.mix(f.img[i], .87/(1.+depth*1.23))
			c := tint.mix(bounce, clamp(fresnel))
			glint := 1 / (1 + sq((u-f.sun.x+.9*sx)/.023) + sq((v-f.sun.y+.97*sz)/.018))
			c = c.plus(V{323, 209, 96}, .39*glint+2.34*safe(glint-.19))
			c = c.scale(1. - .36*bell(dx/.83)*bell(dz/.54)*near - .126*bell(dx/1.04)*bell((dz+.26)/.89)*s(1.84, .16, f.seal.p.y))
			ice := s(.73, 1.44, a*.61+q*.47+.38*r) * s(.1, .61, abs(X)*.16)
			c = c.mix(rgb(0xe8f7d2), clamp(ice*.47+white))
			f.img[i] = c
			f.dep[i] = float32(d)
			f.alpha[i] = byte(255.5 - 255.*clamp(aperture))
		}
	}
}
