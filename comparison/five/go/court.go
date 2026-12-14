package main

import "math"

func init() { films[5] = theCourt }
func paving(x, z float64) C {
	side := 152.
	a := mod(x+76, side) - 76
	b := mod(z+76, side) - 76
	n := int(math.Floor((x+76)/side)) + int(math.Floor((z+76)/side))*17131
	edge := max(abs(a), abs(b))
	c := blend(hex(0xc98f61), hex(0xffdf9d), .55+.38*hash(n+3))
	if n%2 == 0 {
		c = c.mul(.887)
	}
	// An inlaid star and diamond pattern under the shallow water.
	if edge > 70 {
		c = glaze.mul(1.116)
	}
	if edge > 74.4 {
		c = hex(0x5e3f35)
	}
	if edge < 32 {
		d := min(edge, (abs(a)+abs(b))*.707)
		if d < 20 {
			c = glaze.mul(1.21)
		}
		if d < 16 {
			c = limestone
		}
		if d < 12 {
			c = brick
		}
		if d < 5 {
			c = limestone
		}
	}
	if abs(a)+abs(b) > 127 {
		c = glaze
		if abs(a)+abs(b) > 134 {
			c = oldGold
		}
		if abs(a)+abs(b) > 142 {
			c = glaze
		}
	}
	return c
}
func archFloor(x float64) float64 { return 448 + max(0, abs(x-800)-254)*.423 }
func (p palace) floor(d dancer) {
	// Process the water from near to far while the image above the line
	// still contains the complete architecture.
	for j := p.h - 1; j >= 0; j-- {
		y := (float64(j) + .5) / p.s
		k := (y - floorY + eyeY) / eyeY
		for i := 0; i < p.w; i++ {
			x := (float64(i) + .5) / p.s
			foot := archFloor(x)
			pt := V(x, y)
			c := p.p[j*p.w+i].col()
			if y >= foot {
				wx, wz := (x-800)/k, focusD*(1-1/k)
				radius := math.Sqrt(wx*wx + wz*wz)
				n := noise2(.016*x+.163*p.t, .14*y-.48*p.t)
				micro := noise2(.048*x-.172*p.t, .39*y+.913*p.t)
				swell := noise2(.005*x-.32*p.t, .063*y-.61*p.t)
				ring, wave := 0., 0.
				for _, o := range []float64{.066, 1.376, 2.255, 2.939, 3.758, 4.481, 5.08} {
					dt := p.t - o
					if dt < 0 || dt > 2.61 {
						continue
					}
					r := radius - dt*282 + 1.13*n + .79*micro
					if abs(r) > 171 {
						continue
					}
					a := bell(r/49) * smooth(0, .143, dt) * smooth(2.42, .451, dt)
					ring += a * sin(.251*r)
					wave += a * bell((mod(r+12.46, 24.92)-12.46)/2.41) * (.74 + .31*n + .123*micro)
				}
				dx := .93*n + 1.9*swell + ring*3.4*wx/(radius+.01)
				dy := 2.77*swell + 3.84*n + 1.63*micro + 8.41*ring
				c = paving(wx+dx*.66, wz+dy*.716)
				dark := .847 - .39*smooth(522, 861, abs(wx))
				shade := .34 * smooth(.21, 1, sin(wx*.0074+wz*.0042+.53)) * smooth(141, 571, abs(wx))
				slats := .5 + .5*cos((wx-wz*.889)*.014)
				longShadow := smooth(.32, .71, slats) * .51 * smooth(191, 631, abs(wx)+.171*abs(wz))
				c = c.mul((dark - shade) * (1 - longShadow))
				reflected := p.sample((x+dx)*p.s, (2*foot-y+dy)*p.s)
				c = blend(c, reflected, .461+.061*n+.144*smooth(714, 441, y))
				c = blend(c, hex(0x528d92), .129+.113*micro)
				c = c.mul(1 - .123*ring + .031*micro)
				shadow := bell((wx-137)/168) * bell((wz-43)/67)
				skirt := bell((wx-92)/(148+d.flare*152)) * bell((wz-31)/(69+d.flare*160))
				c = c.mul(1 - .36*shadow - .296*skirt - .166*bell(radius/46))
				damp := .12 + .77*smooth(0, 69, radius)
				c = d.sample(V(x+dx*damp, y+dy*damp), true, c, .69*d.s/p.s).mul(.89)
				c = c.add(R(.073, .149, .177).mul(.733 + .44*micro))
				sparkle := smooth(.646, 1.184, n+.38*micro)
				c = c.add(R(1, .891, .644).mul(.65*wave + sparkle*bell((x-452)/361)*.67))
			}
			c = d.sample(pt, false, c, .53*d.s/p.s)
			p.p[j*p.w+i] = c.pix()
		}
	}
}
func theCourt(im *Img, t float64) {
	p := palace{im, t}
	p.garden()
	geometry := newScene(im)
	turning := smooth(1.43, 1.92, t) * smooth(4.72, 4.206, t)
	// A short, centred shutter protects the gold braids and the hands at
	// peak angular speed. All poses are rebuilt independently in local time.
	var raw, integral []Pix
	samples := 1
	if turning > .113 && im.s > .48 {
		samples = 3
		raw = append([]Pix(nil), im.p...)
		integral = make([]Pix, len(im.p))
	}
	for i := 0; i < samples; i++ {
		if i > 0 {
			clear(geometry.front)
			clear(geometry.mirror)
			copy(im.p, raw)
		}
		dt := float64(i-samples/2) * .00179 * turning
		d := pose(geometry, t+dt)
		d.legs()
		d.chest()
		d.arms()
		d.head()
		d.skirt()
		d.petals()
		p.floor(d)
		if samples == 3 {
			weight := []float64{.231, .538, .231}[i]
			for j, v := range im.p {
				integral[j] = integral[j].col().add(v.col().mul(weight)).pix()
			}
		}
	}
	if samples > 1 {
		im.p = integral
	}
	im.bloom(6, .118, .88)
	im.bloom(29, .134, .813)
	for i, p := range im.p {
		x, y := float64(i%im.w)/float64(im.w)-.5, float64(i/im.w)/float64(im.h)-.5
		c := p.col().mul(1.011 - .41*sq(x) - .29*sq(y))
		im.p[i] = c.add(gray(.012 * rand(i))).pix()
	}
}
