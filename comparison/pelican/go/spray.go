package main

import "math"

var (
	wallY, wallSlope float64
	impactX          float64
)

// Projected, anisotropic drops. The long axis follows the moving particle,
// with a soft fringe to include depth of field and the finite shutter.
func drop(p V, r, along, angle float64, c V, opacity, soft float64) {
	if opacity <= .006 {
		return
	}
	x, y, z := project(p)
	if z <= 0 {
		return
	}
	px := max(.65, focal*r/z)
	py := max(px, focal*along/z)
	if x < -py || x > float64(W)+py || y < -py || y > float64(H)+py {
		return
	}
	s, k := math.Sincos(angle)
	dx, dy := math.Abs(k)*px+math.Abs(s)*py, math.Abs(s)*px+math.Abs(k)*py
	x0, x1 := max(0, int(x-dx)), min(W, int(x+dx+1))
	y0, y1 := max(0, int(y-dy)), min(H, int(y+dy+1))
	u, v := k/px, s/px
	w, q := -s/py, k/py
	for j := y0; j < y1; j++ {
		sy := float64(j) + .5 - y
		a := u*(float64(x0)+.5-x) + sy*v
		b := w*(float64(x0)+.5-x) + sy*q
		for i := x0; i < x1; i++ {
			d := a*a + b*b
			a += u
			b += w
			if d >= 1 {
				continue
			}
			if float64(j) > wallY+wallSlope*float64(i) {
				continue
			}
			amt := opacity * min(1, (1-d)/soft)
			f := 3 * (j*W + i)
			put(f, get(f).to(c, amt))
		}
	}
}
func curveImpact() {
	// The crest steepens and spills as it reaches the back of the stones.
	strength := gate(2.247, 2.872, t) * (1 - gate(2.997, 3.167, t))
	if strength < .002 {
		return
	}
	z := min(-2.597, -2.631+(t-2.977)*6.32)
	for j := 0; j <= 15; j++ {
		v := float64(j) / 15
		for i := 0; i < 135; i++ {
			u := float64(i) / 134
			f := field(19.17*u+t*.78, 17.4)
			swell := sn(pi*u) * strength
			top := (.608 + .417*f + .102*sn(12*t+27*u)) * swell
			x := impactX + 8.64*(u-.5)
			y := top * sn(pi*(.019+.961*v))
			p := V{x, y, z + .435*(2*v-1) + .18*f + .148*y}
			c := V{28, 126, 146}.to(V{73, 201, 193}, sat(y*1.07))
			c = c.to(V{249, 241, 201}, gate(.281, .512, v)*gate(.84, .593, v)*(.53+.39*f))
			drop(p, .102, .108, 0, c, .737*swell, .745)
		}
	}
	for i := 0; i < 870; i++ {
		u := hash(i + 3187)
		f := field(19.17*u+t*.78, 17.4)
		swell := sn(pi*u) * strength
		top := (.608 + .417*f + .102*sn(12*t+27*u)) * swell
		p := V{impactX + 8.64*(u-.5), top + .052*sn(23*t+13*u) + .181*hash(i+3521)*swell, z + .189*f + .113*top}
		r := .003 + .025*hash(i+578)
		drop(p, r, r*1.6, .91, V{255, 251, 224}, swell*.99, .701)
	}
}

type flume struct {
	x, y, z, at, vx, vy, vz, tau float64
}

func (a flume) atTime(age float64) V {
	// Closed form for ballistic travel with linear drag, under gravity.
	k := a.tau * (1 - math.Exp(-age/a.tau))
	return V{impactX + a.x + a.vx*k, a.y + a.vy*k - 9.81*a.tau*(age-k), a.z + a.vz*k}
}
func (a flume) motion(age float64) (float64, float64) {
	u := math.Exp(-age / a.tau)
	vx, vy := a.vx*u-2.4*(1-u), a.vy*u-9.81*a.tau*(1-u)
	return math.Atan2(vx, vy), mag(vx, vy)
}
func fountain() {
	for j := 0; j < 37; j++ {
		seed := j * 623
		x := (hash(seed+15)*2 - 1) * 2.71
		strength := 1 - .49*sq(x/2.71)
		jet := flume{x, .483, -2.593, 2.901 + .058*hash(seed+1) + .014*x*x, (x-.43)*1.137 + hash(seed+6)*3.84 - 1.92, (10.91 + 4.021*hash(seed+2)) * strength, .16 + 1.26*hash(seed+3), .331 + .116*hash(seed+4)}
		a := t - jet.at
		if a < 0 || a > 1.35 {
			continue
		}
		// Water sheets breaking down into cords and aerated foam.
		for i := 0; i < 69; i++ {
			u := float64(i) / 68
			age := a - .592*(1-u)
			if age < 0 {
				continue
			}
			f := jet
			f.vy *= .377 + .623*u
			f.vx *= .556 + .444*u
			p := f.atTime(age)
			if p.y <= .46 {
				continue
			}
			p.x += .095 * sn(14*u+3.534*float64(j)+4*t) * u
			angle, speed := f.motion(age)
			r := (.316 + .111*hash(seed+5)) * (1 - .719*u)
			c := V{91, 183, 191}.to(V{247, 245, 206}, gate(.019, 2.517, p.y)*(.731+.237*hash(seed+6)))
			alpha := (1 - gate(.097, .541, age)) * gate(.461, .762, p.y) * strength
			drop(p, r, r+speed*.012, angle, c, alpha*.49, .948)
			drop(p, r*.35, r*.467+speed*.008, angle, c.to(V{255, 255, 237}, .64), alpha*.395, .924)
			for k := 0; k < 3; k++ {
				l := seed + i*13 + k*163
				phase := hash(l + 812)
				q := p.add(V{r * (phase*3 - 1.4), r * (hash(l+12)*2 - 1), .108 * hash(l+145)})
				rad := (.009 + .052*hash(l+201)) * (1 - .37*u)
				drop(q, rad, rad+speed*.004, angle, V{248, 253, 224}, alpha*(.284+.69*phase), .717)
			}
		}
	}
}
func windblown() {
	for i := 0; i < 3216; i++ {
		seed := i*59 + 1771
		x := (hash(seed)*2 - 1) * 2.78
		strength := 1 - .37*sq(x/2.78)
		v := hash(seed + 2)
		jet := flume{x, .563, -2.569, 2.919 + .434*sq(hash(seed+1)) + .018*x*x, x*1.19 - .384 + hash(seed+6)*9.17 - 4.585, (7.02 + 10.91*v) * strength, hash(seed+3)*3.62 - 1.024, .34 + .156*hash(seed+4)}
		dt := t - jet.at
		if dt < 0 || dt > 1.31 {
			continue
		}
		p := jet.atTime(dt)
		p.x -= sq(dt) * 1.916
		if p.y < .7 {
			continue
		}
		opacity := gate(.692, .873, p.y) * (1 - gate(.371+.22*hash(seed+111), 1.21+.099*v, dt))
		if opacity <= .03 {
			continue
		}
		r := .004 + .029*sq(sq(hash(seed+7)))
		angle, speed := jet.motion(dt)
		warm := hash(seed + 8)
		color := V{201, 241, 241}.to(V{255, 251, 197}, warm)
		drop(p, r+.002, r+.002+.004*speed, angle, color, .776*opacity, .584)
		if r > .019 {
			drop(p.plus(X, .41*r).plus(Y, .32*r), r*.52, r*.52+.002*speed, angle, V{255, 255, 245}, opacity, .46)
			if warm > .563 {
				drop(p, r*2.391, r*2.391, angle, V{255, 235, 163}, opacity*.217, .981)
				drop(p, r*.267, r*4.51, 1.46, V{255, 254, 199}, opacity*.376, .99)
			}
		}
	}
}
func splash() {
	if t < 2.231 || t > 4.761 {
		return
	}
	x0, y0, _ := project(V{-12, .638, -2.504})
	x1, y1, _ := project(V{12, .638, -2.504})
	wallSlope = (y1 - y0) / (x1 - x0)
	wallY = y0 - x0*wallSlope
	impactX = tau*(.805*3+.009*sn(2.5*3))*ratio*wheelR - travel - 1.026
	curveImpact()
	if t >= 2.891 {
		fountain()
		windblown()
	}
}
