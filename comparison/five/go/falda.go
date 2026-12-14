// The skirt is a set of flounces attached to a gathered petticoat.
// Each ring has angular inertia. Its folds carry pulses down to the hem.
package main

import "math"

func (d dancer) skirt() {
	wave := func(a, r float64) (vec, float64, float64) {
		lag := .115*r + .182*r*r
		spin := pirouette(d.t-lag) + .095*r*sin(2.1*d.t) + r*.219*d.settle
		open := smooth(1.46+lag*.51, 2.31+lag*.73, d.t) * smooth(5.29+lag*.49, 4.28+lag*.53, d.t)
		open *= .989 + .024*sin(5.14*d.t-3*r)
		roll := (.231 + 1.115*open + .073*d.settle*r)
		ca, sa := math.Cos(roll), math.Sin(roll)
		phi := a + spin
		buckle := sin(5*a-3.11*d.t+4*r) + .71*sin(3*a+1.81*d.t)
		flutes := sin(18*a+2.33*r+.46*sin(3*d.t)+.83*buckle) + .48*sin(29*a-3.31*r-.813*d.t)
		length := (267 + 37*open) * r
		radial := 48 + length*(sa+.062*(1-open)*r) + (9*flutes+9*buckle)*r
		y := 347 + d.lift - length*ca
		y += r * r * (open*(22*buckle+9*sin(9*a+3*r+1.32*d.t)) + (4+12*open)*flutes)
		y += r * r * d.settle * 23
		return W(radial*sin(phi), y, radial*cos(phi)), phi, flutes
	}
	d.patch(245, 27, true, func(u, v float64) (vec, C, float64) {
		p, _, f := wave(u*tau, v)
		c := blend(redVelvet, claret, .49+.28*f)
		return p, c, .087
	})
	count := 5
	for layer := count - 1; layer >= 0; layer-- {
		start := .049 + .184*float64(layer)
		k := float64(layer)
		ribbon := func(a, v float64) vec {
			u := start + v*.217
			p, phi, flute := wave(a, u)
			frill := sin((21+2*k)*a+3.08*v+.75*flute+3.19*k) + .59*sin(37*a-2.02*v+.5*k)
			lift := (10 + 4.26*k) * (.79 + .21*d.flare)
			width := 4 + lift*math.Pow(v, .761)*(1+.39*frill) + 7*sin(pi*v)
			edge := 2.41 * v * v * frill * (1 + k*.238)
			p = p.add(W(sin(phi)*width, edge+(11+2.61*k)*v*d.flare+3.1*v*cos(37*a-v), cos(phi)*width))
			p.y = max(11, p.y)
			return p
		}
		d.patch(336, 15, true, func(u, v float64) (vec, C, float64) {
			a := u * tau
			c := blend(claret, garnet, smooth(.05, .71, v))
			c = c.mul(.75 + .13*sin(16*a+2.96*v+k) + .17*smooth(.36, .81, v) + .102*sin(7*a-2*d.t))
			if v > .774 {
				c = blend(c, poppy, .163)
			}
			return ribbon(a, v), c, .173
		})
		// Twin woven edges. Each hem follows exactly the same surface as the skirt.
		for j := 0; j < 2; j++ {
			d.patch(343, 3, true, func(u, v float64) (vec, C, float64) {
				a := tau * u
				q := .788 + float64(j)*.157 + v*(.018+.034*float64(j))
				p := ribbon(a, q)
				_, phi, _ := wave(a, start+.217*q)
				p = p.add(W(sin(phi)*1.5, .71+1.39*d.flare, cos(phi)*1.5))
				tint := oldGold
				if j == 1 {
					tint = blend(thread, oldGold, sq(cos(a*41)))
				}
				return p, tint, .45
			})
		}
		for i := 0; i < 81; i++ {
			a := tau * float64(i) / 81
			p := ribbon(a, .887)
			_, phi, _ := wave(a, start+.191)
			d.bead(p.add(W(sin(phi), .86, cos(phi))), 1.26+.31*k, thread, .52)
		}
	}
}
func (d dancer) petals() {
	for i := 0; i < 181; i++ {
		k := i*1553 + 567
		start := 1.24 + 1.63*hash(k+7)
		end := 4.18 + 1.817*hash(k+4)
		if i%7 == 0 {
			start = 0
			end = .001
		}
		f := clamp((d.t - start) / (end - start))
		a0 := tau * hash(k+8)
		turn := 4.67 + 8.54*hash(k+31)
		theta := a0 + turn*(f+.041*sin(2*pi*f))
		height := (217 + 441*hash(k+91)) * math.Pow(sin(pi*f), 1.233)
		r := 157 + 332*hash(k+27) + f*(49+147*hash(k+51))
		if i%7 == 0 {
			r += 104
		}
		center := W(r*sin(theta), height+.34, r*cos(theta))
		width := 4.19 + 6.47*hash(k+17)
		c := blend(carmine, hex(0xff8e85), sq(hash(k+11)))
		d.patch(6, 4, false, func(u, v float64) (vec, C, float64) {
			q := (u - .5) * 2
			x := q * width * .77 * math.Sqrt(max(0, 1-sq(1.98*v-.99)))
			z := (v - .5) * width * 2.02
			y := .169 * width * (q*q + .59*sq(v-.5))
			offset := W(x, y, z).pitch(.8 * sin(28*f+a0) * sin(pi*f)).roll(7.2 * sin(pi*f) * cos(theta*.31)).yaw(theta)
			return center.add(offset), c, .122
		})
	}
}
