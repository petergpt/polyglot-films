// The dancer is sculpted in a local frame at the planted toe. Y is height
// above the floor and Z points towards the camera.
package main

import "math"

var (
	claret    = hex(0x720523)
	garnet    = hex(0xd3132e)
	poppy     = hex(0xed2338)
	carmine   = hex(0xbe0722)
	redVelvet = hex(0x51001c)
	oldGold   = hex(0xf3ae3b)
	thread    = hex(0xffdc7e)
	skin      = hex(0xc87752)
	skinShade = hex(0xa24d37)
	hair      = hex(0x211524)
	liner     = hex(0x1e0717)
)

type dancer struct {
	*scene3
	t, angle, spin, lift, tilt, lean, flare, settle, opening float64
}

func pirouette(t float64) float64 {
	u := clamp(t-1.5) + max(0, min(2, t-2.5))
	k := .463
	if u < k {
		u *= u / (2 * k)
	} else if u > 3-k {
		u = 3 - k - sq(3-u)/(2*k)
	} else {
		u -= k * .5
	}
	return 2 * tau * u / (3 - k)
}
func pose(s *scene3, t float64) dancer {
	omega := smooth(1.5, 1.963, t) * smooth(4.5, 4.037, t)
	turn := pirouette(t)
	flare := smooth(1.461, 2.35, t) * smooth(5.41, 4.249, t)
	settle := sin(10.32*max(0, t-4.43)) * math.Exp(-2.12*max(0, t-4.43))
	lift := 6*smooth(.144, 1.16, t) + 9*omega - 10*bell((t-1.36)/.155) - 13*bell((t-4.514)/.132) - 4.1*settle
	tilt := .085*sin(2.53*t)*omega + .066*cos(t*2.18)*(1-omega)
	return dancer{s, t, turn, omega, lift, tilt, .047 * sin(1.63*t), flare, settle, smooth(4.46, 5.51, t)}
}
func (d dancer) local(x, y, z float64) vec {
	if y > 264 {
		q := smooth(269, 452, y)
		x += 6*(1-d.spin)*sin(1.31*d.t) + d.lean*(y-331)*q
		y += d.lift + d.tilt*x*q
	}
	return W(x, y, z).yaw(d.angle)
}
func (d dancer) axis() vec { return W(0, 1, 0) }
func (d dancer) legs() {
	for _, sgn := range []float64{-1, 1} {
		off := sgn > 0
		hip := d.local(sgn*30, 293, 0)
		foot := W(0, 0, 0)
		if off {
			lift := smooth(1.324, 1.923, d.t) * smooth(4.719, 4.16, d.t)
			foot = W(49+44*d.spin, 78*lift, -17-118*lift)
		}
		tilt := .48 + .317*d.spin
		if off {
			tilt += .31 * d.spin
		}
		footpoint := func(x, y, z float64) vec {
			return foot.add(W(x, y, z).pitch(tilt).yaw(.34 * sgn)).yaw(d.angle)
		}
		ankle := footpoint(0, 26, -37)
		knee := mix3(ankle, hip, .476).add(W(sgn*(2+12*d.spin), 0, 15+13*bell((d.t-4.51)/.22)).yaw(d.angle))
		if off {
			knee = knee.add(W(21, 35, 18).mul(d.spin).yaw(d.angle))
		}
		d.limb(ankle, knee, []float64{9, 10, 11, 13, 15, 16, 17, 16, 14.4, 14.2}, skin, .091)
		d.limb(knee, hip, []float64{14.2, 16, 19, 22, 23, 25, 26, 26, 28}, skin, .11)
		d.bead(knee, 14.2, skin, .083)
		// Closed red shoes, narrow straps and gilt heels. The front toe is
		// the axis of rotation, and no lateral translation is applied to it.
		d.patch(28, 12, true, func(u, v float64) (vec, C, float64) {
			a := tau * u
			y := 3.22 + 10.79*v
			z := -54 * v
			width := 5 + 6*sin(pi*math.Pow(v, .6))
			h := 4 + 5*sin(pi*v)
			c := claret
			if sin(a) > .36 {
				c = garnet
			}
			if v > .51 && sin(a) > .3 {
				c = skin
			}
			if v < .08 {
				c = claret
			}
			return footpoint(cos(a)*width, y+sin(a)*h, z), c, .172
		})
		// Rounded closed toe and a low clasp bridge the seam at the floor.
		toe := footpoint(0, 3.77, -1.37)
		d.ellipsoid(toe, footpoint(6.13, 3.77, -1.37).sub(toe), footpoint(0, 7.96, -1.37).sub(toe), footpoint(0, 3.77, 3.1).sub(toe), garnet, .166, 19)
		d.bead(footpoint(0, 8.32, -7.33), 1.97, oldGold, .56)
		d.turn(footpoint(0, 12, -51), footpoint(0, 1, -57), 8, 3, claret, .18)
		d.turn(footpoint(0, 12, -35), ankle, 10, 9, skin, .11)
		d.turn(footpoint(0, 22, -37), footpoint(0, 28, -37), 10.1, 10.4, carmine, .12)
		d.turn(footpoint(0, 26, -37), footpoint(0, 27.5, -37), 10.6, 10.6, oldGold, .39)
	}
}
func profile(a []float64, u float64) float64 {
	q := clamp(u) * float64(len(a)-1)
	i := min(len(a)-2, int(q))
	v := q - float64(i)
	b, c := a[i], a[i+1]
	db := (c - a[max(0, i-1)]) * .5
	dc := (a[min(len(a)-1, i+2)] - b) * .5
	return b + (db+((3*(c-b)-2*db-dc)+(2*(b-c)+db+dc)*v)*v)*v
}
func (d dancer) chest() {
	// Continuous shoulder line, neck and collarbones.
	neck := d.local(0, 477, -2)
	d.limb(d.local(0, 431, -3), neck, []float64{24, 22, 19, 16, 14, 14, 15}, skin, .079)
	d.turn(neck, d.local(0, 492, -3), 15, 15, skin, .091)
	d.patch(66, 28, true, func(u, v float64) (vec, C, float64) {
		a := tau * u
		w := profile([]float64{38, 41, 46, 50, 53, 61, 57, 37, 18}, v)
		h := profile([]float64{28, 32, 33, 36, 35, 29, 23, 20, 18}, v)
		y := 361 + 97*v
		skinTone := blend(skin, skinShade, .21*bell((v-.823)/.038)*sq(cos(a)))
		return d.local(w*sin(a), y, h*cos(a)), skinTone, .074
	})
	// Sateen bodice drawn over the figure with a scalloped sweetheart neckline.
	garment := func(u, v float64) vec {
		a := tau * u
		x := sin(a)
		z := cos(a)
		edge := 411 + 19*abs(x) + 8*sin(pi*abs(x))*max(0, z) - 26*sq(max(0, -z))
		y := 292 + (edge-292)*v
		q := (y - 292) / 137
		radius := profile([]float64{61, 55, 45, 41, 42, 46, 51, 55, 58, 62}, q)
		rz := profile([]float64{38, 36, 32, 29, 31, 34, 36, 41, 44, 36}, q)
		rz += 4.3 * bell((q-.859)/.107) * sq(sin(2*a))
		return d.local((radius+.4)*x, y, (rz+.2)*z)
	}
	d.patch(96, 46, true, func(u, v float64) (vec, C, float64) {
		c := blend(claret, garnet, .39+.44*sq(cos(tau*u*6+.7*v)))
		c = c.mul(.82 + .19*sin(v*38+sin(tau*u*2)))
		return garment(u, v), c, .167
	})
	for _, v := range []float64{.954, .99, .384, .469} {
		d.patch(109, 2, true, func(u, q float64) (vec, C, float64) {
			a := tau * u
			p := garment(u, v+(q-.5)*.027)
			return p.add(W(sin(a), 0, cos(a)).yaw(d.angle).mul(1)), oldGold, .39
		})
	}
	for i := 0; i < 11; i++ {
		f := (float64(i) - 5) * .07
		var prev vec
		for j := 0; j < 25; j++ {
			v := .466 + float64(j)*.021
			u := f + .027*sin(pi*v)
			a := tau * u
			p := garment(u, v).add(W(sin(a), 0, cos(a)).yaw(d.angle).mul(.81))
			if j > 0 {
				d.turn(prev, p, .68, .68, blend(oldGold, claret, .48), .24)
			}
			prev = p
		}
	}
	// Filigree waist plate and a short necklace.
	for i := 0; i < 43; i++ {
		u := float64(i) / 43
		a := tau * u
		p := garment(u, .425).add(W(sin(a), 0, cos(a)).yaw(d.angle).mul(.78))
		d.bead(p, 2.3, oldGold, .48)
	}
	for i := 0; i < 31; i++ {
		a := float64(i)/30*pi - pi/2
		p := d.local(27*sin(a), 452-17*sq(cos(a)), 31*cos(a))
		d.bead(p, 1.49, thread, .48)
	}
	d.bead(d.local(0, 433, 33), 4.53, oldGold, .46)
	d.bead(d.local(0, 433, 36), 2.7, hex(0x15938a), .48)
	d.bead(d.local(0, 347, 33), 4.2, oldGold, .58)
	for i := 0; i < 5; i++ {
		a := float64(i) * tau / 5
		d.bead(d.local(4.2*cos(a), 347+3.7*sin(a), 34), 1.93, claret, .33)
	}
}
func (d dancer) arms() {
	for _, side := range []float64{-1, 1} {
		up := smooth(.11+max(0, side)*.19, 1.52, d.t)
		left := (1 - side) * .5
		lift := left
		if d.t > 1.5 {
			lift = lerp(left, .5+.5*sin((d.t-1.5)*2.31+pi/2)*(-side), smooth(1.51, 1.94, d.t))
		}
		theta := lerp(-.954, .243+.734*lift, up) + d.spin*.115*sin(3.58*d.t)
		phi := lerp(-1.57, .386+1.557*lift, up)
		theta = lerp(theta, -.341+.122*left, d.opening)
		phi = lerp(phi, .151+.29*left, d.opening)
		theta += .039 * sin(4*d.t+side)
		phi += .087 * sin(3*d.t+side)
		sweep := .14 + .32*sin(d.t*2.37+1.6*side)*d.spin + .132*d.opening
		vector := func(angle, theta float64) vec {
			return W(side*cos(angle)*cos(theta), sin(angle), cos(angle)*sin(theta)).yaw(d.angle)
		}
		shoulder := d.local(59*side, 434, 0)
		arm := vector(theta, sweep)
		fore := vector(phi, sweep+.18)
		elbow := shoulder.add(arm.mul(98))
		wrist := elbow.add(fore.mul(82))
		d.bead(shoulder, 18.42, skin, .1)
		d.limb(shoulder, elbow, []float64{18.3, 18.9, 17.6, 16.3, 15, 14.2, 12.3, 11.7, 11.9}, skin, .094)
		d.bead(elbow, 12, skin, .082)
		d.limb(elbow, wrist, []float64{11.7, 12.4, 12.1, 11.2, 10.1, 9.1, 8.3, 7.4, 7}, skin, .103)
		// Ruffled sleeves, snug at the top of each arm.
		u := normal(arm)
		v := arm.cross(u)
		for k := 0; k < 2; k++ {
			d.patch(74, 7, true, func(q, r float64) (vec, C, float64) {
				a := tau * q
				b := sin(9*a-1.3*d.t+side) + .35*sin(a*14+side)
				radius := 18.7 + r*(5.63+2.77*b)
				p := shoulder.add(arm.mul(float64(k)*11 + r*(15+3*b))).add(u.mul(radius * sin(a))).add(v.mul(radius * cos(a)))
				color := garnet
				if r > .96 {
					color = thread
				}
				return p, color, .182
			})
		}
		for i := 0; i < 5; i++ {
			p := wrist.sub(fore.mul(5 + 3.01*float64(i)))
			d.turn(p, p.sub(fore.mul(1.84)), 9.41, 9.63, oldGold, .62)
		}
		// Wrist roll opens the palm in the last beat and spreads five digits.
		handA := phi + .376*sin(d.t*3.12+side)*(1-.594*d.opening) + .245*d.opening
		axis := vector(handA, sweep+.12)
		span := vector(handA+pi*.5, sweep+.12)
		palm := axis.cross(span).unit()
		roll := .83 * (1 - d.opening) * sin(2.78*d.t)
		across := span.mul(cos(roll)).add(palm.mul(sin(roll)))
		flat := axis.cross(across)
		d.ellipsoid(wrist.add(axis.mul(10.1)), axis.mul(14.2), across.mul(9.2), flat.mul(4.5), skin, .097, 16)
		for i := 0; i < 5; i++ {
			f := float64(i) - 1.5
			length := []float64{14.8, 19.1, 21.1, 19.2, 13.2}[i]
			root := wrist.add(axis.mul(19.4)).add(across.mul(3.55 * f))
			spread := f * (.068 + .174*d.opening)
			if i == 4 {
				root = wrist.add(axis.mul(8.3)).add(across.mul(5.6))
				spread = .912
			}
			base := axis.add(across.mul(spread)).unit()
			mid := root.add(base.mul(length * .548))
			tip := mid.add(base.add(flat.mul(.56 * (1 - d.opening))).unit().mul(length * .495))
			d.turn(root, mid, 2.32, 1.69, skin, .093)
			d.turn(mid, tip, 1.72, 1.23, skin, .107)
			d.bead(tip, 1.22, garnet, .228)
		}
	}
}
func (d dancer) head() {
	yaw := d.angle - .789*sin(d.angle) - .25*smooth(1.37, .17, d.t) + .037*sin(3*d.t)
	pitch := .118*smooth(1.21, .06, d.t) - .083*d.opening + .049*sin(2.7*d.t)
	roll := .083*cos(2.2*d.t) - d.tilt*.59
	center := d.local(0, 511, 0)
	absolute := func(p vec) vec { return center.add(p.pitch(pitch).roll(roll).yaw(yaw)) }
	ellipse := func(p vec, r vec, c C, spec float64, n int) {
		base := absolute(p)
		d.ellipsoid(base, absolute(p.add(W(r.x, 0, 0))).sub(base), absolute(p.add(W(0, r.y, 0))).sub(base), absolute(p.add(W(0, 0, r.z))).sub(base), c, spec, n)
	}
	shape := func(y float64) (float64, float64, float64) {
		v := (y + 36) / 78
		x := profile([]float64{6.4, 16.7, 23.2, 26.5, 29, 29.3, 29.8, 29.4, 26.5, 20.4, 2}, v)
		z := profile([]float64{7, 17, 22, 25, 27.3, 28.3, 29, 30, 27, 19, 3}, v)
		bias := profile([]float64{13, 7, 5, 3, 1, 0, -.17, -1, -2, -3, -3}, v)
		return x, z, bias
	}
	face := func(x, y float64) float64 {
		w, r, bias := shape(y)
		z := r*math.Sqrt(max(0, 1-sq(x/w))) + bias
		z += 4.91*bell(x/4.3)*bell((y+2)/8) + 4.21*bell(x/5.7)*bell((y+7.1)/3.2)
		z += 2.01 * bell(x/12) * bell((y+16)/5)
		z += 1.7 * bell((abs(x)-13)/8.1) * bell((y+5)/5)
		z -= 1.26 * bell((abs(x)-11.91)/7) * bell((y-3)/4)
		z += 1.38 * bell((abs(x)-11.1)/9) * bell((y-8.21)/3)
		return z
	}
	surface := func(x, y, z float64) vec { return absolute(W(x, y, face(x, y)+z)) }
	d.patch(87, 71, true, func(u, v float64) (vec, C, float64) {
		a := tau * u
		y := lerp(-36, 42, v)
		rx, rz, bias := shape(y)
		x, z := rx*sin(a), rz*cos(a)+bias
		c := skin
		if cos(a) > 0 {
			z = face(x, y)
			cheek := bell((abs(x)-16)/6) * bell((y+7)/3.71)
			c = blend(c, hex(0xd84635), .366*cheek)
			c = blend(c, hex(0x772032), .29*bell((abs(x)-10)/7)*bell((y-4)/3.6))
		}
		return absolute(W(x, y, z)), c, .081
	})
	// Almond eyes, arched brows and fine painted eyeliner.
	blink := 0.
	for _, t := range []float64{1.11, 2.85, 4.581, 5.592} {
		blink = max(blink, bell((d.t-t)/.037))
	}
	for _, sgn := range []float64{-1, 1} {
		eye := func(u, v float64) vec {
			x := sgn * (4.47 + 15.31*u)
			y := 1.7 + 2.03*u + sin(pi*u)*(4.93*v-1.69)*(1-.917*blink)
			return surface(x, y, .54)
		}
		d.patch(21, 5, false, func(u, v float64) (vec, C, float64) {
			c := hex(0xffeaca)
			if v > .8 {
				c = liner
			}
			return eye(u, v), c, .017
		})
		if blink < .73 {
			d.bead(surface(sgn*11.9, 2.72, .93), 2.29, liner, .114)
			d.bead(surface(sgn*11.3, 3.61, 3.17), .737, thread, .42)
		}
		for j := 0; j < 14; j++ {
			a, b := float64(j)/14, float64(j+1)/14
			d.turn(eye(a, 1), eye(b, 1), .857, .854, liner, .038)
			brow := func(v float64) vec { return surface(sgn*(4.1+17*v), 9.12+2.7*sin(pi*v)+.87*v, 1) }
			d.turn(brow(a), brow(b), 1.39-.92*a, 1.39-.92*b, hair, .027)
		}
		d.turn(eye(.93, 1), surface(sgn*22, 5.8, 1), 1, .181, liner, .02)
		d.ellipsoid(surface(sgn*3.26, -8.86, .35), W(1.67, 0, 0).yaw(yaw), W(0, .55, 0), W(0, 0, .76).yaw(yaw), skinShade, .04, 9)
		ellipse(W(28.62*sgn, -3, 0), W(5.13, 9.2, 4.32), skin, .11, 13)
		// Swinging gold drops attached to the ear lobes.
		ear := absolute(W(30.9*sgn, -9.8, 2.7))
		d.bead(ear, 2.91, oldGold, .67)
		end := ear.add(W(sgn*(3.17+3*d.spin), -14.21, 3.82*sin(5.8*d.t)).yaw(yaw))
		d.turn(ear, end, .62, .54, oldGold, .43)
		d.bead(end, 3.41, thread, .55)
	}
	d.patch(28, 6, false, func(u, v float64) (vec, C, float64) {
		x := (u - .5) * 20
		y := -17.5 + 1.93*sq(2*u-1) + (v-.5)*5.82*sin(pi*u) - .66*bell(x/1.7)
		c := hex(0xb3072a)
		if v < .48 {
			c = poppy
		}
		if abs(v-.5) < .09 {
			c = claret
		}
		return surface(x, y, .88+sin(pi*v)), c, .146
	})
	// Lacquered hair sweeps away from the cheeks into a high coiled bun.
	d.patch(89, 32, true, func(u, v float64) (vec, C, float64) {
		a := tau * u
		front := cos(a)
		edge := lerp(-.92, .461, smooth(-.96, .59, front))
		edge += .074 * sin(a*3+.7)
		q := lerp(edge, pi*.499, v)
		r := 1.1 + .023*sin(41*a+v*5)
		p := W(30.9*sin(a)*cos(q)*r, 46*sin(q), 34.7*front*cos(q)*r-4)
		return absolute(p), hair.mul(.88 + .31*sin(a*31+v*1.9)), .123
	})
	ellipse(W(-2, 35, -27), W(24, 22, 25), hair, .145, 26)
	for j := 0; j < 27; j++ {
		a := tau * float64(j) / 27
		d.bead(absolute(W(-2+19*sin(a), 39+12*cos(a), -9)), 1.8, oldGold, .48)
	}
	flower := absolute(W(-24, 32, 1))
	for j := 0; j < 17; j++ {
		a := 2.4 * float64(j)
		r := 3.22 + .62*float64(j)
		p := flower.add(W(-.53*r, r*cos(a), r*sin(a)).yaw(yaw))
		d.ellipsoid(p, W(5.72, 0, 0).yaw(yaw), W(0, 5.41, 0), W(0, 0, 6.4).yaw(yaw), blend(poppy, claret, hash(j)*.86), .131, 10)
	}
}
