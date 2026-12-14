package main

import "math"

// Coordinates in the vehicle are metres to its right, up, and aft of
// the front tyre patch. Wheel hubs, headlamps and the driver all use this frame.
type auto struct {
	lane
	x, z, sn, cs, hop, bank, bump float64
	mirror                        bool
}

func car(l lane, mirror bool) auto {
	t := l.t
	x := -.48 + .46*t - .31*sq(max(0, t-1.85)) - .38*sq(max(0, t-3.5))
	z := 12.3 - 1.53*t - .14*t*t - .168*sq(max(0, t-3.3))
	theta := math.Atan2(-.46+.62*max(0, t-1.85)+.76*max(0, t-3.5), 1.53+.28*t+.336*max(0, t-3.3))
	sn, cs := math.Sincos(theta)
	dt := max(0, t-4)
	bump := -.054 * sin(21*dt) * math.Exp(-4.25*dt)
	return auto{l, x, z, sn, cs, .014*sin(13*t) + .011*sin(t*19) + bump, .033*sin(3*t) - .081*smooth(3.36, 4.38, t), bump, mirror}
}
func (a auto) proj(x, y, z float64) P {
	b := a.z + a.cs*z - a.sn*x
	v := a.x + a.cs*x + a.sn*z
	u := smooth(.18, .64, y)
	y += u * (a.hop + x*a.bank + z*a.bump*.17)
	if a.mirror {
		y = -y
	}
	f := 1090 / max(b, .49)
	return V(664+v*f, 534+(.623-y)*f)
}
func (a auto) width(x, z float64) float64 { return 1090 / max(.49, a.z+a.cs*z-a.sn*x) }
func (a auto) wheel(x, z float64, front bool) {
	p := a.proj
	xc := .091
	if !front {
		xc = .102
	}
	w := a.width(x, z)
	theta := a.z / .268
	c := hex(0x071019)
	edge := hex(0x1a2a3a)
	// Tyre sidewalls, radial hubcap, rotating spokes and wet tread.
	for _, side := range []float64{-1, 1} {
		wall := func(r float64, c C) {
			path := make([]P, 0, 48)
			for j := 0; j < 48; j++ {
				f := tau * float64(j) / 48
				path = append(path, p(x+xc*side, .268+r*cos(f), z+r*sin(f)))
			}
			a.fill(path, c)
		}
		wall(.27, c)
		if side < 0 {
			continue
		}
		wall(.246, edge)
		wall(.224, c)
		wall(.167, hex(0x537184))
		wall(.147, streetInk)
		wall(.11, hex(0x9a8770))
		wall(.077, streetInk)
		for j := 0; j < 8; j++ {
			u := tau*float64(j)/8 + theta
			a.line(p(x+xc, .268+.049*cos(u), z+.049*sin(u)), p(x+xc, .268+.153*cos(u), z+.153*sin(u)), .015*w, hex(0x90725b))
		}
		wall(.047, hex(0x8398a4))
	}
	for i := 0; i < 49; i++ {
		u := pi * float64(i) / 48
		v := u + pi/48
		point := func(dx, f float64) P { return p(x+dx, .266-.269*cos(f), z-.269*sin(f)) }
		tint := blend(c, edge, .08+.43*sq(sin(u)))
		a.fill([]P{point(-xc, u), point(xc, u), point(xc, v), point(-xc, v)}, tint)
		if i%2 == 0 {
			a.line(point(-xc, u), point(xc, v), .004*w, edge.mul(.84))
		}
		a.line(point(xc, u), point(xc, v), .006*w, hex(0x614534).mul(.68))
	}
}
func (a auto) draw() {
	if a.t > 5.54 {
		return
	}
	p := a.proj
	sheet := func(c C, q ...P) { a.fill(q, c) }
	black := hex(0x07101a)
	ink := hex(0x101425)
	shadow := hex(0x282633)
	brass := hex(0xb77425)
	yellow := hex(0xffbd17)
	lemon := hex(0xffdf56)
	metal := hex(0x899aab)
	sky := hex(0x7ab2c8)
	faceW := a.width(0, .1)
	rightW := a.width(.72, 1.25)
	// Trapezoidal steel floor and far side.
	a.wheel(-.64, 1.83, false)
	sheet(ink, p(-.64, .31, 2.19), p(.76, .29, 2.19), p(.77, .31, .42), p(.42, .34, .076), p(-.4, .34, .076), p(-.77, .32, .39))
	sheet(black, p(-.71, .312, .37), p(-.71, 1.91, .46), p(-.71, 1.96, 2.13), p(-.71, .26, 2.23))
	sheet(hex(0x18232d), p(-.67, 1.23, 2.13), p(-.67, 1.9, 2.13), p(.69, 1.9, 2.13), p(.69, 1.23, 2.13))
	// The open passenger compartment has a rear bench, metal grab rails
	// and a rolled-up rain flap.
	sheet(hex(0x101622), p(.69, .39, 2.25), p(.69, 1.89, 2.17), p(.69, 1.89, .37), p(.69, .37, .36))
	sheet(hex(0x412f32), p(.69, .67, 2.13), p(.69, 1.28, 2.13), p(.69, 1.25, 1.88), p(.69, .67, 1.84))
	sheet(hex(0x8b4931), p(.69, .645, 1.91), p(.69, .756, 1.91), p(.69, .756, 1.32), p(.69, .65, 1.27))
	for i := 0; i < 5; i++ {
		u := 1.34 + .118*float64(i)
		a.line(p(.69, .66, u), p(.69, .76, u), rightW*.009, brass)
	}
	a.line(p(.696, 1.20, 1.16), p(.696, .65, 1.16), .04*rightW, metal)
	a.line(p(.696, 1.20, 1.16), p(.696, 1.20, 1.97), .03*rightW, metal)
	for i := 0; i < 14; i++ {
		z := 1.18 + .045*float64(i)
		a.line(p(.689, .81, z), p(.689, 1.79, z), rightW*.015, blend(black, hex(0x713527), .46*bell((z-1.613)/.041)))
	}
	a.line(p(.69, 1.87, 1.04), p(.69, .4, 1.04), .041*rightW, brass)
	sheet(shadow, p(.70, .39, 2.25), p(.70, 1.9, 2.15), p(.70, 1.92, 1.96), p(.70, .44, 1.88))
	sheet(hex(0x171d27), p(.751, .26, 2.22), p(.751, .96, 2.25), p(.751, .94, 1.78), p(.751, .6, 1.45), p(.751, .53, .36), p(.751, .29, .36))
	sheet(yellow, p(.755, .80, 2.24), p(.755, .92, 2.24), p(.755, .91, 1.83), p(.755, .78, 1.74))
	a.line(p(.757, .38, 2.19), p(.757, .38, .39), .025*rightW, metal)
	a.line(p(.742, .57, 1.33), p(.742, .57, .38), .03*rightW, brass)
	a.wheel(.69, 1.83, false)
	for _, side := range []float64{-.73, .737} {
		c := ink
		if side > 0 {
			c = shadow
		}
		a.line(p(side, 1.18, .37), p(side, 1.84, .52), .064*rightW, c)
		a.line(p(side, 1.81, 2.16), p(side, 1.81, .49), .088*rightW, c)
		a.line(p(side, 1.82, 2.15), p(side, 1.82, .49), .016*rightW, brass)
	}
	sheet(hex(0xd48314), p(.72, 1.82, .35), p(.72, 1.96, .42), p(.7, 2.05, .7), p(.675, 2.04, 2.06), p(.715, 1.98, 2.22), p(.722, 1.79, 2.24))
	for i := 0; i < 29; i++ {
		u := .52 + .058*float64(i)
		a.line(p(.728, 1.81, u), p(.71, 2.01, u+.05), rightW*.012, brass)
	}
	// A wheel fork which turns slightly ahead of the roof.
	a.wheel(0, 0, true)
	for _, side := range []float64{-1, 1} {
		a.line(p(.116*side, .254, 0), p(.116*side, .802, .082), .038*faceW, metal)
		a.line(p(.132*side, .26, .007), p(.132*side, .74, .082), .018*faceW, shadow)
	}
	sheet(black, p(-.725, .295, .335), p(.725, .295, .335), p(.718, .827, .28), p(-.718, .827, .28))
	sheet(ink, p(-.715, .32, .285), p(-.143, .396, .069), p(-.144, .671, .059), p(-.709, .634, .232))
	sheet(ink, p(.715, .32, .285), p(.143, .396, .069), p(.144, .671, .059), p(.709, .634, .232))
	for _, side := range []float64{-1, 1} {
		a.line(p(.676*side, .361, .292), p(.192*side, .433, .062), faceW*.011, metal.mul(.51))
	}
	// Front fender.
	for i := 0; i < 19; i++ {
		u := float64(i) / 19
		v := u + 1./19
		q := func(f, x float64) P { return p(x, .427+.17*math.Sqrt(max(0, f)), lerp(-.26, .06, f)) }
		sheet(blend(hex(0x0b1824), hex(0x394858), u), q(u, -.15), q(u, .15), q(v, .15), q(v, -.15))
		a.line(q(u, .142), q(v, .142), faceW*.01, brass)
	}
	a.line(p(-.15, .427, -.26), p(.15, .427, -.26), .017*faceW, metal)
	// Water beads catch tiny white highlights along the lacquered roof.
	// The driver is partly hidden behind blue reflected glass.
	win := func(x, y float64) P { return p(x, y, .104+.324*(y-1.13)) }
	a.fill([]P{win(-.624, 1.14), win(-.538, 1.84), win(.55, 1.84), win(.625, 1.14)}, hex(0x0d2031))
	a.shade(win(-.07, 1.49), faceW*.46, faceW*.45, hex(0x301f24), .76)
	q := func(x, y float64) P { return p(x, y, .467) }
	cloth := hex(0x8c694c)
	skin := hex(0x773722)
	sheet(cloth, q(-.308, 1.035), q(-.276, 1.38), q(-.223, 1.43), q(-.079, 1.48), q(.068, 1.47), q(.239, 1.42), q(.29, 1.11))
	a.line(q(-.175, 1.431), q(-.069, 1.292), .034*faceW, brass)
	a.line(q(.074, 1.46), q(-.069, 1.292), .038*faceW, brass)
	a.line(q(-.052, 1.31), q(-.046, 1.08), .014*faceW, black)
	a.line(q(.16, 1.416), q(.298, 1.24), .104*faceW, cloth)
	a.line(q(.288, 1.24), win(.222, 1.188), .064*faceW, skin)
	a.line(q(-.213, 1.39), q(-.273, 1.218), .111*faceW, cloth)
	a.line(q(-.283, 1.22), win(-.221, 1.20), .054*faceW, skin)
	a.line(q(-.045, 1.5), q(-.057, 1.42), .117*faceW, skin)
	a.oval(q(-.05, 1.559), .103*faceW, .132*faceW, skin)
	a.oval(q(-.067, 1.653), .114*faceW, .068*faceW, black)
	a.oval(q(-.14, 1.614), .023*faceW, .042*faceW, black)
	a.line(q(-.06, 1.571), q(-.087, 1.536), .011*faceW, hex(0xb96738))
	a.line(q(-.124, 1.581), q(-.075, 1.585), .012*faceW, black)
	a.line(q(-.039, 1.589), q(.013, 1.58), .014*faceW, black)
	a.oval(q(-.072, 1.509), .044*faceW, .01*faceW, black)
	a.oval(q(-.021, 1.566), .014*faceW, .007*faceW, black)
	a.oval(q(-.092, 1.566), .014*faceW, .007*faceW, black)
	a.line(q(-.09, 1.489), q(-.056, 1.486), .006*faceW, hex(0xfab579))
	a.line(q(.034, 1.573), q(.034, 1.52), .017*faceW, skin)
	a.line(q(-.092, 1.447), q(-.054, 1.369), .015*faceW, shadow)
	a.line(q(.26, 1.399), q(.19, 1.348), .009*faceW, brass)
	// A string of marigolds and rear view mirror.
	a.line(win(.007, 1.813), win(.007, 1.747), faceW*.019, black)
	a.line(win(-.102, 1.743), win(.088, 1.743), faceW*.055, black)
	a.line(win(-.092, 1.749), win(.078, 1.749), faceW*.009, sky.mul(.64))
	for i := 0; i < 16; i++ {
		v := float64(i) / 16
		a.oval(win(.328+.017*sin(pi*v+6*a.t)*v, 1.799-v*.229), .012*faceW, .011*faceW, blend(hex(0xd72b11), lampGold, hash(i)))
	}
	a.oval(q(-.024, 1.568), .0022*faceW, .0024*faceW, metal)
	a.oval(q(-.095, 1.568), .0022*faceW, .0024*faceW, metal)
	a.line(q(.025, 1.592), q(.025, 1.512), .021*faceW, brass)
	a.line(win(-.27, 1.205), win(.26, 1.205), .035*faceW, black)
	for _, x := range []float64{-.21, .22} {
		a.oval(win(x, 1.208), .041*faceW, .031*faceW, skin)
	}
	a.poly([]P{win(-.612, 1.14), win(-.532, 1.838), win(.548, 1.838), win(.625, 1.14)}, sky.mul(.112), .112)
	// Slivers of the lighted theatre travel across the windscreen.
	for i := 0; i < 11; i++ {
		x := .235 + .028*float64(i) + .054*sin(1.41*a.t)
		a.emit(win(x, 1.76), win(x-.099, 1.22), .013*faceW, lampGold.mul(.076+.047*rand(i)))
	}
	for i := 0; i < 280; i++ {
		k := i*72 + 49
		x := .52 * rand(k)
		y := 1.16 + .626*mod(hash(k+1)-.075*a.t, 1)
		a.emit(win(x, y), win(x-.002, y+.009+.018*hash(k+13)), .0023*faceW, sky.mul(.34))
	}
	// Sloping brass uprights and a framed canary-yellow roof.
	for _, side := range []float64{-1, 1} {
		x := side
		sheet(yellow, win(x*.575, 1.091), win(x*.506, 1.797), win(x*.42, 1.857), p(x*.632, 1.932, .363), p(x*.745, 1.813, .32), p(x*.749, 1.06, .295))
		sideHue := brass
		if x < 0 {
			sideHue = blend(yellow, brass, .82)
		}
		sheet(sideHue, p(x*.747, 1.056, .31), p(x*.738, 1.787, .31), p(x*.658, 1.94, .374), p(x*.739, 1.839, .535), p(x*.763, 1.04, .475))
		if x < 0 {
			sheet(sideHue, win(x*.61, 1.093), win(x*.548, 1.811), p(x*.711, 1.814, .35), p(x*.707, 1.109, .306))
		}
		a.line(win(.586*x, 1.117), win(.522*x, 1.817), .034*faceW, black)
		a.line(win(.609*x, 1.108), win(.549*x, 1.82), .008*faceW, lemon)
		a.line(p(.688*x, 1.29, .285), p(.861*x, 1.389, .18), faceW*.016, metal)
		a.oval(p(.853*x, 1.454, .176), .071*faceW, .088*faceW, black)
		a.oval(p(.849*x, 1.458, .169), .058*faceW, .072*faceW, shadow)
		a.oval(p(.837*x, 1.49, .165), .037*faceW, .03*faceW, hex(0x375064))
	}
	for j := 0; j < 39; j++ {
		u := float64(j) / 39
		v := u + 1.12/39
		top := func(z float64) P {
			return p((z-.5)*1.46, 1.882+.139*math.Pow(max(0, sin(pi*z)), .41), .344+.115*sq(z*2-1))
		}
		edge := func(z float64) P { return p((z-.5)*1.458, 1.783+.041*sin(pi*z), .251+.089*sq(z*2-1)) }
		c := blend(brass, yellow, smooth(.01, .41, u))
		if u > .84 {
			c = blend(c, lemon, .41)
		}
		sheet(c, top(u), top(v), edge(v), edge(u))
		a.line(top(u), top(v), faceW*.014, lemon)
		a.line(edge(u), edge(v), faceW*.035, black)
		a.line(edge(u).add(V(0, -.014*faceW)), edge(v).add(V(0, -.014*faceW)), faceW*.009, metal)
	}
	for j := 0; j < 277; j++ {
		k := j * 149
		x := rand(k) * .68
		y := 1.853 + hash(k+81)*.085
		if abs(x) > .581 && y > 1.92 {
			continue
		}
		a.emit(p(x, y, .32), p(x, y+.009, .32), .0034*faceW, lampWhite.mul(.35))
	}
	// Front pressing. Curved paint catches a long amber reflection.
	body := func(u, y float64) P { return p((u-.5)*1.47, y, .005+.312*sq(u*2-1)) }
	for i := 0; i < 45; i++ {
		u := float64(i) / 45
		v := u + 1.11/45
		dark := blend(black, hex(0x253546), .54*sq(sin(3.87*u)))
		dark = blend(dark, hex(0x713c25), .74*bell((u-.84)/.042))
		bottom := func(f float64) float64 { return .463 + .143*bell((f-.5)/.183) }
		sheet(dark, body(u, bottom(u)), body(u, 1.112), body(v, 1.112), body(v, bottom(v)))
		sheet(blend(brass, yellow, .27+.67*sq(sin(3.62*u))), body(u, 1.022), body(v, 1.022), body(v, 1.119), body(u, 1.119))
		a.line(body(u, 1.118), body(v, 1.118), .019*faceW, black)
		a.line(body(u, 1.015), body(v, 1.015), .014*faceW, brass)
		a.line(body(u, bottom(u)), body(v, bottom(v)), .033*faceW, metal)
		a.line(body(u, bottom(u)+.046), body(v, bottom(v)+.046), .011*faceW, brass)
	}
	// Wiper.
	w := .96 * sin(a.t*6.08)
	a.line(win(.058, 1.123), win(.058+.395*sin(w), 1.123+.412*cos(w)), .015*faceW, black)
	a.line(win(.058+.25*sin(w), 1.123+.25*cos(w)), win(.058+.598*sin(w), 1.123+.598*cos(w)), .026*faceW, black)
	for i := 0; i < 5; i++ {
		y := .692 + .055*float64(i)
		for _, s := range []float64{-.26, .26} {
			a.line(body(.43+s, y), body(.566+s, y), .017*faceW, black)
			a.line(body(.43+s, y+.014), body(.566+s, y+.014), .006*faceW, metal)
		}
	}
	for _, u := range []float64{.05, .95} {
		c := body(u, .933)
		a.oval(c, faceW*.052, faceW*.075, black)
		a.oval(c, faceW*.041, faceW*.057, brass)
		a.light(c, faceW*.023, lampGold)
	}
	a.line(body(.453, 1.066), body(.547, 1.066), .053*faceW, black)
	c := p(0, .813, -.042)
	a.oval(c, .17*faceW, .17*faceW, black)
	a.oval(c, .153*faceW, .153*faceW, metal)
	a.oval(c, .132*faceW, .132*faceW, brass)
	a.oval(c, .112*faceW, .112*faceW, lampWhite.mul(1.41))
	a.glow(c, .311*faceW, .311*faceW, lampWhite.mul(.73))
	a.glow(c, .158*faceW, .158*faceW, gray(1.13))
	a.glow(c, .727*faceW, .724*faceW, lampGold.mul(.26))
	if !a.mirror {
		a.glow(c, 2.17*faceW, .017*faceW, lampWhite.mul(.42))
		a.glow(c, 1.18*faceW, .058*faceW, lampWhite.mul(.35))
	}
}
