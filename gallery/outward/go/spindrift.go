package main

// Follow a thread of the curtain over the lip to recover its landing
// point. Vapour, skipping beads and whitewater use this same footprint.
func pouring(z float64, c int) float64 {
	return .82 + .22*noise(z*1.77, float64(c)) + .124*noise(z*7.1, 2.1)
}
func (p fall) landing(c int, z float64) float64 {
	return shore(p.bank, z) + p.bank*(.47-p.speed*sqrt((p.drop+.28)/5.14)*pouring(z, c))
}
func (f *film) mist() {
	for c, p := range cascades {
		if p.z < f.eye.z+3 {
			continue
		}
		for j := 0; j < 117; j++ {
			i := j*19 + c*53
			age := frac(f.t*.63 + rng(i))
			z := p.z + index(i+2)*p.width*1.04
			x := p.landing(c, z) - p.bank*(age*.92+.68*index(i+1))
			z -= .39 + age*(1.64+.85*index(i+8))
			y := .18 + age*(1.12+1.04*index(i+3))
			r := .29 + .87*age + .41*rng(i+4)
			f.puff(V{x, y, z}, r*1.38, r, rgb(0xb1ded6), .117*s(1., .18, age))
		}
		for j := 0; j < 5150; j++ {
			i := j*37 + c*11 + 19
			age := frac(rng(i) + f.t*.96)
			z := p.z + index(i+1)*p.width
			vx := .95 + 2.19*index(i+2)
			vz := .66 + 2.11*index(i+3)
			vy := 1.43 + 3.36*pow4(rng(i+4))
			y := .04 + age*(vy-4.91*age)
			if y < 0 {
				continue
			}
			x := p.landing(c, z) - p.bank*(vx*age+.19*index(i+6))
			z -= vz*age + .28
			r := .009 + .051*pow4(rng(i+5))
			f.puff(V{x, y, z}, r*1.27, r*(1.31+.24*vy), V{212, 251, 243}, .5+.37*rng(i+7))
		}
		// Thousands of tiny floating bubbles carry the transverse motion of
		// each fall downstream, leaving half-curls as they meet the current.
		for j := 0; j < 4813; j++ {
			i := j*43 + c*109 + 387
			age := frac(rng(i) + f.t*.52)
			z := p.z + index(i+1)*p.width*.98
			reach := age * (1.24 + 3.82*rng(i+2))
			x := p.landing(c, z) - p.bank*(reach+.22*index(i+4))
			z -= age*(.92+5.58*rng(i+3)) + .35
			dx := .52 * noise(x*.61, z*.58+f.t*.71)
			r := .017 + .082*pow4(rng(i+5))
			f.puff(V{x + dx, .02, z}, r*1.71, r*.58, rgb(0xd1f2ea), (.34+.49*rng(i+6))*s(.98, .27, age))
		}
	}
}

// The near cascade directs a transverse current out into the valley.
func crest(x, t float64) float64 {
	return 28.78 - .91*(x+1.5) + .41*sin(1.1*(x+1.5)+t*2.13) + .145*sin(2.31*x+t*1.73)
}
func surge(x float64) float64 { return s(-8.7, -6.8, x) * s(.83, -2.14, x) }
func (f *film) spray() {
	if f.k < 40 {
		return
	}
	if f.eye.z < 34 {
		for i := 0; i < 4571; i++ {
			seed := i * 23
			x := -8.14 + 8.8*rng(seed)
			z := crest(x, f.t)
			age := frac(rng(seed+1) + 1.68*f.t)
			amplitude := surge(x) * clamp(.49+.38*noise(x*1.46, age*1.28-f.t)+.33*rng(seed+3))
			x += .83*age + .21*index(seed+5)
			y := .017 + max(0., age*(1.76*amplitude+1.49*pow4(rng(seed+8))-4.91*age))
			z += .12*index(seed+4) - 1.87*age
			r := .007 + .039*pow4(rng(seed+2))
			f.puff(V{x, y, z}, r*1.6, r*(.55+2.4*y), rgb(0xecfff7), .72*amplitude*s(.89, .07, age))
		}
	}
	// Use the posture at the instant each bead left the paper. The faster
	// letter draws away from its own trail as the water falls back.
	for j := 0; j < 3910; j++ {
		id := j * 19
		age := .86 * frac(f.t/.86+rng(id))
		born := f.k - 24*age
		if born < hit-.32 {
			continue
		}
		p := letterPose(born, camera(born))
		impact := bell((born - hit - 1.08) / 2.8)
		kick := bell((born - 70.4) / 3.31)
		skip := bell((born - 118.71) / 3.4)
		wet := clamp(s(.205, .086, p.p.y) + kick + .65*impact + .47*skip)
		if wet < .06 {
			continue
		}
		edge := float64(2*(j%2) - 1)
		u := .5 + .5*edge*(.54+.48*rng(id+1))
		v := rng(id + 2)
		x := p.corner(u, v, born/24.)
		force := .93*impact + 1.25*kick + .63*skip
		speed := .56 + (1.19+2.24*force)*rng(id+3)
		y := min(.063, x.y) + age*(speed-4.91*age)
		if y <= 0 {
			continue
		}
		x.x += edge*age*(.51+.82*rng(id+4)+1.6*force*rng(id+5)) - .13*age
		x.z -= age * (1.84 + 3.41*rng(id+6))
		x.y = y
		size := .006 + .018*pow4(rng(id+7))
		f.puff(x, size, size*(1.12+.21*speed), V{269, 273, 226}, .84*wet)
	}
}
