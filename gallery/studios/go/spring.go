package main

import "math"

// 8. Aerial over a prismatic spring. A short eruption breaks the mirror,
// drives travelling ripples and leaves a plume drifting over the terraces.
func spring(v *world) {
	v.water = false
	v.exposure = .93
	v.bloom = .12
	v.contrast = 1.078
	v.vignette = .27
	crust := bark()
	v.shot = func(f *film) { f.camera(V{}, 0, .493, .801+.049*sin(pi*f.t)) }
	mineral := func(X, Z, dx float64) summit {
		a, b := crust.sample(X*.093, Z*.093, dx*.098)
		q := hypot(X*.91, Z*1.13)
		angle := math.Atan2(Z, X)
		warp := noise(X*.18, Z*.17) + .39*noise(.49*X, .52*Z)
		// Long radial drainage channels, warped by mineral deposits.
		theta := angle + .013*a + .031*warp
		radial := rough(theta*18, q*.21)
		channels := rough(theta*67+.48*radial, q*.47+.22*b)
		if angle > 2.68 {
			q0 := s(2.68, pi, angle)
			rr := rough((theta-tau)*18, q*.21)
			channels = mix(channels, rough((theta-tau)*67+.48*rr, q*.47+.22*b), q0)
			radial = mix(radial, rr, q0)
		}
		r := q + 1.39*warp + .14*a + .21*b + .32*radial
		ridge := s(5.4, 10.2, r)
		step := s(-.73, .91, radial+.31*channels)
		c := rgb(0x051e4b).mix(rgb(0x007ca4), s(.71, 4.11, r+.19*a))
		c = c.mix(rgb(0x0bc7b6), s(3.12, 5.56, r))
		c = c.mix(rgb(0xa8e8a3), s(4.92, 6.16, r))
		c = c.mix(rgb(0xf2c044), s(5.64, 6.61, r+.12*channels))
		rust := rgb(0x92341b).mix(rgb(0xfa7014), s(-.9, 1.12, radial+.41*b))
		c = c.mix(rust, s(6.08, 7.32, r+.52*radial))
		chalk := rgb(0xdba366).mix(rgb(0xf8e7be), clamp(.4+.32*b+.17*channels))
		edge := r + step*3.41 + channels*.47
		c = c.mix(chalk, s(9.32, 11.47, edge))
		c = c.scale(.98 + ridge*(.104*a+.11*b+.14*channels+.046*radial))
		// A few smaller vents interrupt the mineral apron.
		for _, vent := range []V{{-9.8, 2.2, 5.1}, {7.2, 2.91, 11.04}, {12.1, 1.11, 3.4}, {8.57, 1.8, 7.9}} {
			if abs(X-vent.x) > 2*vent.y || abs(Z-vent.z) > 2*vent.y {
				continue
			}
			R := hypot((X-vent.x)*1.17+.33*(Z-vent.z), (Z-vent.z)*.84)/vent.y + .16*a + .082*b + .19*warp
			c = c.mix(rgb(0xe89623), s(1.61, .91, R)*.86).mix(rgb(0x159b9c), s(1.1, .69, R)).mix(rgb(0x054c66), s(.72, .04, R)).gain(9*a + 7*b)
		}
		p := summit{h: float32(r)}
		p.paint(c)
		return p
	}
	var bed []summit
	v.direct = func(f *film) {
		N := clampI(f.w*3/2, 1190, 4112)
		if bed == nil {
			bed = make([]summit, N*N)
			for j := 0; j < N; j++ {
				v := 1.76*float64(j)/float64(N-1) - .88
				Z := 10 * v / (1 - abs(v))
				for i := 0; i < N; i++ {
					u := 1.76*float64(i)/float64(N-1) - .88
					X := 10 * u / (1 - abs(u))
					dx := 17.6 / float64(N) / sq(1-max(abs(u), abs(v)))
					bed[j*N+i] = mineral(X, Z, dx)
				}
			}
		}
		t := f.t
		F := f.focus
		az := -.47 + .86*t
		tilt := .55 + .423*t
		H := 18.24 - 1.92*t
		side := V{cos(az), 0, -sin(az)}
		look := V{sin(az) * cos(tilt), -sin(tilt), cos(az) * cos(tilt)}
		up := look.cross(side)
		target := V{1.18 - .86*t, 0, .25}
		cam := target.plus(look, -H/sin(tilt))
		project := func(p V) V {
			v := p.sub(cam)
			return V{side.dot(v), up.dot(v), look.dot(v)}
		}
		for y := 0; y < f.h; y++ {
			dv := (f.horizon - float64(y) - .5) / F
			left := look.plus(up, dv)
			d := -cam.y / left.y
			for x := 0; x < f.w; x++ {
				i := y*f.w + x
				ray := left.plus(side, (float64(x)+.5-.5*float64(f.w))/F)
				X, Z := cam.x+d*ray.x, cam.z+d*ray.z
				u, v := X/(10+abs(X)), Z/(10+abs(Z))
				xx, zz := min(float64(N)-1.01, max(0., (u+.88)*float64(N-1)/1.76)), min(float64(N)-1.01, max(0., (v+.88)*float64(N-1)/1.76))
				k := int(zz)*N + int(xx)
				a, b, c0, e := bed[k], bed[k+1], bed[k+N], bed[k+N+1]
				du, dv := frac(xx), frac(zz)
				c := a.color().mix(b.color(), du).mix(c0.color().mix(e.color(), du), dv)
				r := mix(mix(float64(a.h), float64(b.h), du), mix(float64(c0.h), float64(e.h), du), dv)
				q := hypot(X*.91, Z*1.13)
				still := s(7.72, 5.86, r)
				if still > 0 {
					da, db := f.clouds.read(.22*X+.014*t, .34*Z+.416*t)
					k := q + .119*da + .061*noise(.18*X, .17*Z) - 12.2*(t-.186)
					// The front wave expands ahead of a train of trailing crests.
					undulation := .07*sin(15*k+.81*da) + .061*sin(21*k+.61*db)
					band := s(.62, .08, k) * s(-6., -3., k)
					glint := s(.68, 1.38, da+.68*db) * s(-.77, 5.16, Z)
					c = c.scale(1+still*(.039*da+undulation*band)).plus(V{123, 141, 136}, still*(.84*glint+.53*pow4(clamp(undulation*8))*band*s(7.3, 1.11, q)))
				}
				shadow := bell((X-1.83)/2) * bell((Z-1.34)/3) * s(.21, .58, t) * s(.99, .69, t)
				f.img[i] = c.scale(1 - .32*shadow)
				f.dep[i] = float32(d + .063)
			}
		}
		// Spurt strength at emission controls each drop's parabolic trajectory.
		for i := 0; i < 40500; i++ {
			seed := i*11 + 573
			emitted := .13 + .53*rng(seed)
			dt := (t - emitted) * 6
			if dt < 0 || dt > 2.72 {
				continue
			}
			pressure := s(.13, .293, emitted) * s(.66, .47, emitted)
			speed := (2.24 + 8.19*pressure) * (.39 + .61*rng(seed+1))
			y := dt*speed - 4.9*dt*dt
			if y < 0 {
				continue
			}
			angle := rng(seed+2) * tau
			width := .066 + dt*1.68*rng(seed+3)
			X := width*cos(angle) + .31*dt*dt
			Z := width * sin(angle)
			scale := rng(seed + 4)
			r := .009 + .062*pow8(scale)
			c := rgb(0x83cade).mix(V{296, 318, 334}, s(-1.42, .86, -X+.81*noise(seedF(seed), 4.2*dt)))
			f.puff(project(V{X, y, Z}), r, r*1.87, c, .69)
			if i < 3280 {
				f.puff(project(V{X, y, Z}), 4.71*r, 5.92*r, c, .135)
			}
		}
		// Cloudlets advect in the same wind as the fountain.
		for i := 0; i < 856; i++ {
			n := i*8 + 27
			age := frac(t*.73 + rng(n))
			emitted := t - age/.73
			strength := s(.148, .29, emitted) * s(.61, .43, emitted)
			spread := .65 + age*3.
			x := -.42 + age*10.86 + spread*index(n+1)
			y := .39 + age*(3.45+7.32*strength)*(.71+.49*index(n+2))
			z := spread*index(n+3) + .56*sin(7.91*age+float64(n))
			opacity := (.027 + .12*strength) * s(.91, .53, age) * s(0., .12, age)
			f.puff(project(V{x, y, z}), .51*spread, .43*spread, V{224, 241, 244}, opacity)
		}
	}
}
func seedF(i int) float64 { return float64(i) }
