// Offshore wind. The crest is a curled sheet joined tangentially to a falling
// curtain at its vertical tangent. Phase continues along the falling section.
package main

import "math"

func init() { films[4] = offshore }

type breaker struct {
	*Img
	t, horizon, base, top, cx, cy, rx, ry, tip, raise, crash, front float64
	sun                                                             P
}

func waveAt(im *Img, t float64) breaker {
	bob := 11*sin(3.64*t) + 4*sin(7.93*t)
	raise := smooth(-.31, 2.3, t)
	crash := smooth(3.725, 4.72, t)
	front := max(0, t-3.713)
	x := 233 + 73*t + 255*front + 35*sin(t*1.41)
	y := 294 + bob - 174*raise + 21*sin(t*1.66) + 21*crash + 149*smooth(4.32, 6, t)
	ry := 161 + 142*raise - 11*crash
	rx := 277 + 107*raise
	tip := -.19 + 1.61*smooth(-.18, 2.37, t) + 1.31*sq(clamp((t-2.11)/1.72))
	return breaker{im, t, 455 + bob, 711 + bob, y, x, y + ry, rx, ry, tip, raise, crash, front, V(1363, 337+bob)}
}
func (b breaker) at(a, r float64) P {
	if a > pi*.5 {
		k := a - pi*.5
		return V(b.cx+b.rx*r+b.ry*k*(.17+.061*k), b.cy+b.ry*k)
	}
	return V(b.cx+b.rx*r*sin(a), b.cy-b.ry*r*cos(a))
}
func (b breaker) crown(x float64) float64 {
	d := (x - b.cx) / b.rx
	return b.top + 111*sq(d)/(1+.39*sq(d)) + 39*smooth(.5, 1.4, -d)
}
func (b breaker) rough(x float64) float64 {
	x = x - b.cx
	return 13*noise(x*.017-1.33*b.t) + 6*noise(x*.046-.81*b.t) + 4*noise(x*.107+b.t) + 2*noise(x*.341-3.72*b.t)
}
func (b breaker) sky(p P) C {
	x, y := p.x, p.y
	dx, dy := x-b.sun.x, y-b.sun.y
	r := math.Sqrt(dx*dx + dy*dy)
	s := smooth(-49, b.horizon+31, y)
	c := blend(hex(0x123756), hex(0xff8c4f), s)
	c = blend(c, hex(0x98b0bb), .43*bell((y-221)/129))
	// Low torn clouds close to the visible horizon.
	sx := x*.004 + b.t*.049
	sy := y * .021
	n := noise2(sx, sy) + .5*noise2(sx*2, sy*2) + .17*noise2(sx*6, sy*6)
	c = blend(c, hex(0x3b4b69), .61*smooth(.079, 1.03, n)*smooth(-19, 434, y))
	c = c.add(R(.26, .137, .092).mul(bell((n-.18)/.36) * smooth(44, 511, y)))
	c = blend(c, hex(0xffb24c), .54*bell(r/212))
	c = c.add(R(1, .854, .524).mul(.083*bell(r/347) + .134*bell(r/129) + .179*bell(r/54)))
	c = c.add(R(1, .94, .851).mul(1.41 * smooth(42, 40, r)))
	return c
}
func (b breaker) shelf(x float64) float64 {
	f := (x - b.cx) / b.rx
	return b.horizon - 12 - (.46+.321*b.raise)*(b.horizon-b.top)*smooth(2.51, -.51, f) + 6*noise(x*.031+b.t*.571) + 4*noise(x*.074-.9*b.t)
}

// A strip of waves in camera space. Height is projected forward, so a
// nearer crest can hide both a farther trough and part of the breaker.
type windMode struct{ x, z, amplitude, frequency float64 }

var windfield = []windMode{
	{.82, 2.31, .081, 4.81}, {-1.34, 5.43, .049, 7.42},
	{4.62, 8.16, .031, 9.28}, {-7.27, 12.91, .019, 11.63},
	{8.14, 24.7, .0091, 15.85}, {-12.41, 43.2, .0048, 18.06},
	{37.8, 77.11, .00236, 24.88}, {-35.1, 135.19, .0014, 29.19},
}
var windTable [8193]float64

func init() {
	for i := range windTable {
		windTable[i] = sin(float64(i) * tau / 8192)
	}
}
func windSin(q float64) float64 {
	v := q*1303.7972938088067 + 4194304
	i := int(v)
	j := i & 8191
	return lerp(windTable[j], windTable[j+1], v-float64(i))
}
func (b breaker) seaStrip(i int, x float64, col column) {
	age := b.surfage(x)
	origin := lerp(col.shore-106, b.horizon-1, smooth(.47, .928, age))
	origin = max(b.horizon-.5, origin)
	step := .927 / b.s
	py0 := -1.
	pcol := C{}
	prevAlpha := 0.
	for yp := math.Floor(origin/step) * step; yp < 1041; yp += step {
		d := max(12, yp-b.horizon)
		u, v := (x-800)/d, 987/d
		h, sx, sz := 0., 0., 0.
		for j, k := range windfield {
			p := u*k.x + v*k.z + b.t*k.frequency
			a := k.amplitude * smooth(1.47, .382, k.z*987*step/(d*d))
			if j > 2 {
				a *= .71
			}
			if a < .00001 {
				continue
			}
			h += windSin(p) * a
			co := windSin(p+pi*.5) * a
			sx += k.x * co
			sz += k.z * co
		}
		y := yp - h*d*.711*smooth(37, 254, d)
		{
			micro := noise2(u*17+.44*b.t, v*41+6.5*b.t)
			n := noise2(u*5+.232*b.t, v*11+3.6*b.t)
			sx = .77*sx + .073*micro + .042*n
			sz = .691*sz + .153*micro + .071*n
			// Reflect a ray in the perturbed normal.
			rx := (x - 800) / 987
			q := 2 * (d/987 + sz + sx*rx) / (1 + sx*sx + sz*sz)
			vx, vy, vz := rx-sx*q, q-d/987, 1-sz*q
			flash := sq(vx-.57*vz) + sq(vy-.119*vz)
			sun := bell((x - b.sun.x) / (63 + .138*d))
			k := smooth(-.23, .531, vy)
			ocean := blend(hex(0x051e31), hex(0x255565), .48+.41*n+.27*micro)
			day := blend(hex(0x789ba6), hex(0xf8a86e), sun)
			wall := smooth(b.cx+951, b.cx-157, x) * smooth(.86, .135, age)
			day = blend(day, hex(0x14717b), .693*wall)
			foam := smooth(.68, 1.14, n+.53*micro+.14*h) * (.29 + .52*smooth(3.83, 5.1, b.t))
			c := blend(ocean, day, k*(.64-.29*smooth(94, 357, d)))
			c = c.add(R(1, .727, .41).mul((.113*sun + 1.06*bell(flash/.019)) * smooth(-.31, .035, vy)))
			c = c.add(R(1, .934, .77).mul(1.48 * bell(flash/.0036)))
			c = blend(c, hex(0xb5d7d0), foam)
			c = c.mul(.86 + .1*n + .094*micro + .12*(1-wall))
			a := smooth(origin, origin+106, yp)
			if d < 122 && age > .51 {
				a = max(a, smooth(.53, .93, age))
				horizon := blend(hex(0x66838b), hex(0xebaa74), .67*sun)
				c = blend(horizon, c, smooth(11, 114, d))
			}
			if py0 >= 0 && y > py0 {
				for j := max(0, int(py0*b.s)); j <= min(b.h-1, int(y*b.s)); j++ {
					z := clamp(((float64(j)+.5)/b.s - py0) / max(.05, y-py0))
					alpha := lerp(prevAlpha, a, z)
					b.over(j*b.w+i, blend(pcol, c, z), alpha, 1)
				}
			}
			pcol = c
			prevAlpha = a
		}
		py0 = y
	}
	// Unresolved wind ripples throw narrow highlights across the mapped swells.
	for j := max(0, int(origin*b.s)); j < b.h; j++ {
		y := (float64(j) + .5) / b.s
		d := max(0, (y-b.horizon)/431)
		u := (x - 784) / (.72 + .44*d)
		v := 1004 / (.364 + d)
		n := noise2(.008*u-.59*b.t, .013*v-1.24*b.t)
		ch := noise2(.016*u+.56*b.t, .063*v-1.63*b.t)
		micro := noise2(.052*u-.76*b.t, .151*v+.91*b.t)
		slope := .41*n + .34*ch + .281*micro + .289*windSin(.039*v+.011*u-2.31*b.t+2*n)
		sun := bell((x - b.sun.x + 26*n) / (43 + 146*d))
		c := blend(hex(0x031426), hex(0x548598), smooth(-.169, .619, slope))
		c = c.add(R(1, .74, .41).mul(1.52 * sq(sun) * smooth(.188, .607, slope)))
		c = c.add(R(1, .871, .63).mul(1.982 * sq(sun) * smooth(.443, .789, slope)))
		c = blend(c, hex(0x94c6be), smooth(.47, .92, ch+.37*micro)*smooth(4.15, 5.31, b.t)*.65)
		alpha := smooth(origin, origin+106, y) * (.584 + .19*smooth(.52, .07, d)) * smooth(.019, .21, d)
		b.over(j*b.w+i, c, alpha, 1)
	}
}

type column struct {
	shelf, crown, shore, tram, dy, light float64
}

func (b breaker) seaColumn(x float64) column {
	peak := b.crown(x) + b.rough(x)
	peak = lerp(peak, b.shelf(x), smooth(b.cx-b.rx*.374, b.cx+b.rx*.41, x))
	peak += 215 * smooth(.18, .81, b.surfage(x))
	base := b.base + 26*noise(x*.004-1.83*b.t) + 18*noise(x*.011+.73*b.t) + 9*noise(x*.035+1.56*b.t) + 4*noise(x*.092-b.t)
	shore := base - 139*smooth(b.cx+412, b.cx+1078, x)
	return column{b.shelf(x), peak, shore, noise((x-b.cx)*.005 + b.t), noise((x-b.cx)*.03 - .37*b.t), bell((x - b.sun.x) / 434)}
}
func (b breaker) body(x, y float64, col column) C {
	dx, dy := x-b.cx, y-b.cy
	v := clamp((y - col.crown) / max(122, col.shore-col.crown))
	// A curved chart on the face carries gravity streaks, striations
	// and foam uphill and round into the wind.
	sx := (dx + .311*dy + .00117*dy*dy + 68*sin(.005*dy+b.t*.617))
	sy := y + 104*b.t + 34*sin(dx*.006+.35*b.t)
	f := noise2(sx*.0077, sy*.0057)
	n := noise2(sx*.036+f, sy*.018)
	fine := noise2(sx*.119+2*n, sy*.037)
	micro := noise2(sx*.317+2*fine, sy*.137)
	lace := noise2(sx*.074+1.83*f, sy*.041+n)
	variation := .56*f + .34*n + .216*fine + .146*micro
	gouge := sq(smooth(.19, .97, n+.24*fine))
	// Dark penetrating shadow under the lip, surrounded by a transparent
	// green wall. The uprush at the toe reflects the amber sky.
	c := blend(hex(0x03686d), hex(0x083248), smooth(.27, .978, v+.09*f))
	translucence := smooth(.93, .09, v+.091*n) * (.44 + .47*bell((dx-171)/561))
	c = blend(c, hex(0x29c496), translucence)
	c = c.mul(.837 + .217*variation + .136*gouge)
	glow := bell((y - b.top - 137 - .071*dx) / 151)
	c = c.add(R(.125, .28, .163).mul(glow * (.38 + .31*variation)))
	ring := math.Sqrt(sq((dx-44)/(b.rx*.891)) + sq((dy-81)/(b.ry*.917)))
	arc := noise2(ring*13+1.73*n, x*.005-b.t*.82)
	annulus := bell((ring - .823 + .044*arc) / .193)
	c = c.add(hex(0x2a9b81).mul(annulus * (.29 + .14*arc)))
	hollow := smooth(1.033, .37, ring+.076*variation) * smooth(.13, 1.21, b.tip) * (.94 - .15*smooth(.69, .99, v))
	c = blend(c, hex(0x021d31).mul(1.024+.27*n), hollow)
	shade := smooth(.71, .06, abs(v-.634)) * smooth(b.cx+579, b.cx+83, x)
	c = c.mul(1 - .19*shade)
	if x > b.cx-73 {
		l := smooth(b.cx-73, b.cx+510, x)
		p := clamp((y - col.shelf) / (col.shore - col.shelf))
		far := blend(hex(0x09937e), hex(0x10445a), smooth(0, .88, p))
		far = blend(far, hex(0xabf397), .76*col.light*smooth(.66, .03, p))
		far = far.mul(.84 + .21*variation + .22*gouge)
		c = blend(c, far, l*(1-hollow))
	}
	// Long narrow lines in the face follow the current into the hollow.
	strand := bell((fine + .812*n - .436) / .068)
	c = c.add(R(.43, .88, .82).mul(.19 * strand * (.46 + gouge) * (1 - .62*hollow)))
	c = c.add(R(.149, .41, .437).mul((.5 + .5*micro) * smooth(.49, .92, lace+.43*variation) * (1 - .794*hollow)))
	c = c.add(R(.2, .65, .53).mul(.179 * annulus * (.35 + .55*arc + .14*micro)))
	// Refracted sunlight travels along the crest's underside.
	c = c.add(R(.34, .588, .31).mul(.23 * annulus * bell((arc+.28)/.16) * smooth(b.cy, b.top, y)))
	c = c.add(R(.366, .721, .632).mul(.119 * sq(gouge) * (1 - hollow) * smooth(.92, .39, v)))
	froth := smooth(.78, 1.23, v+.37*lace+.17*micro+.09*fine)
	c = blend(c, hex(0x90c6c8), .42*froth*(1-.77*hollow))
	// Tranverse filament reflections reveal the depth of the opening.
	flow := noise2(ring*23+.97*fine, sy*.018+arc)
	c = c.add(R(.092, .276, .312).mul(smooth(.23, .892, flow+.24*micro) * annulus * .41))
	c = blend(c, hex(0x558f99), smooth(-.12, .512, b.surfage(x))*.51)
	return c
}
func (b breaker) curl(x, y float64, under C, col column) C {
	// At first the lip points up. Later it falls past the vertical tangent.
	dx := (x - b.cx) / b.rx
	dy := (b.cy - y) / b.ry
	var theta, r float64
	if dy >= 0 {
		theta = math.Atan2(dx, dy)
		r = math.Sqrt(dx*dx + dy*dy)
	} else {
		if dx < .364 {
			return under
		}
		theta = pi*.5 - dy
		r = dx + dy*(.17-.061*dy)*b.ry/b.rx
	}
	if theta < -1.31 || theta > b.tip+.25 || r < .5 || r > 1.46 {
		return under
	}
	at := theta - .79*b.t
	u := r*16 + .39*sin(theta*2.64-.7*b.t) + .17*sin(9*theta-4*b.t) + .063*noise(theta*73-6.3*b.t)
	broad := noise2(u*.77, at*2.86)
	fine := noise2(3.1*u+.64*broad, at*5.72)
	micro := noise2(8.5*u+.81*fine, 11.9*at)
	tail := smooth(.016, 1.61, theta)
	crest := 1 + .22*tail + .031*noise(theta*11-1.9*b.t) + .013*noise(theta*33-3.2*b.t) + .007*noise(theta*83-5.11*b.t) + .009*micro
	thickness := .401 - .039*smooth(1.1, 2.53, theta)
	inner := 1 - thickness + .04*noise(7.6*theta-1.4*b.t) + .019*fine
	end := b.tip + .12*broad + .087*fine + .058*micro - .49*smooth(.874, 1.35, r)
	mask := smooth(-1.31, -.474, theta) * smooth(0, .051+.208*tail, crest-r) * smooth(0, .093, r-inner) * smooth(0, .093, end-theta)
	mask *= smooth(.879, .16, b.surfage(x))
	if mask < .001 {
		return under
	}
	v := clamp((r - inner) / (crest - inner))
	rim := smooth(.63, 1, v)
	n := .51*broad + .31*fine + .21*micro
	c := blend(hex(0x063c50), hex(0x07977a), smooth(-.07, .431, v))
	c = blend(c, hex(0x9cebbd), smooth(.26, 1.09, v+.077*n))
	c = c.mul(.882 + .117*broad + .119*fine + .097*micro)
	c = c.add(R(.42, .765, .541).mul(.39 * bell((v-.59-.09*broad)/.124) * (.77 + .43*n)))
	// Thin streams trail on the dark inner wall.
	strand := bell((micro + .39*fine - .09) / .094)
	c = c.add(R(.53, 1, .83).mul(strand * (.069 + .118*rim)))
	foam := smooth(.46, .843, n+.38*rim+.29*smooth(.216, .038, end-theta))
	c = blend(c, hex(0xefedd9), foam)
	c = c.add(R(.95, .951, .862).mul(.46*smooth(.93, 1, v) + .39*smooth(.09, 0, end-theta)))
	return blend(under, c, mask)
}
func (b breaker) paint() {
	for i := 0; i < b.w; i++ {
		x := (float64(i) + .5) / b.s
		col := b.seaColumn(x)
		for j := 0; j < b.h; j++ {
			y := (float64(j) + .5) / b.s
			var c C
			top := col.shelf
			top = min(top, col.crown)
			top = lerp(top, col.crown, smooth(-.39, .43, b.surfage(x)))
			if y < min(top, b.horizon) {
				c = b.sky(V(x, y))
			} else if y > col.shore+43 || y < top {
				c = hex(0x0b2a39)
			} else {
				c = b.body(x, y, col)
			}
			if y < col.shore && x > b.cx-b.rx*1.31 && x < b.cx+b.rx*1.74 && y > b.top-b.ry*.24 {
				c = b.curl(x, y, c, col)
			}
			b.p[j*b.w+i] = c.pix()
		}
		b.seaStrip(i, x, col)
	}
}

// Spindrift leaves the crest against the direction of travel. A swept family
// of launch points makes the wind catch and then release individual wisps.
func (b breaker) spray() {
	for j := 0; j < 21840; j++ {
		k := j*719 + 973
		ttl := .163 + .797*hash(k+39)
		age := mod(b.t+hash(k+87)*ttl, ttl)
		prev := waveAt(b.Img, b.t-age)
		u := hash(k + 7)
		ang := lerp(-1.03, min(1.19, prev.tip), u)
		p := prev.at(ang, .98+rand(k+12)*.068)
		if ang < -.27 || j%5 == 0 {
			x := u * (max(63, prev.cx+45))
			p = V(x, prev.crown(x)+prev.rough(x))
		}
		v := V(-161-513*hash(k+23), -62-243*sq(hash(k+14)))
		p = p.add(v.mul(age)).add(V(-83*age*age, 234*age*age+age*17*sin(11*age+u*21)))
		f := 1 - age/ttl
		c := blend(hex(0x95dcdf), hex(0xfff5d0), .32+.53*u)
		bright := (.07 + .38*sq(hash(k+73))) * f * smooth(.84, .12, b.surfage(p.x)) * (.431 + .569*prev.raise)
		if j%17 == 0 {
			b.glow(p, 9+29*age, 7+21*age, c.mul(bright*.15))
		} else {
			b.emit(p, p.add(V(-v.x*.009, -(v.y+480*age)*.009)), .43+1.44*hash(k+4), c.mul(bright))
		}
	}
}
func (b breaker) lip() {
	// The lightest streams break free of the falling lip.
	for j := 0; j < 10241; j++ {
		k := j*313 + 372
		age := mod(b.t+hash(k+3)*.83, .83)
		prev := waveAt(b.Img, b.t-age)
		if prev.tip < .41 {
			continue
		}
		r := .667 + .499*hash(k+82)
		p := prev.at(prev.tip+.141*rand(k+11)-.23*hash(k+54), r)
		leap := cos(min(pi*.5, prev.tip))*187 + 74
		v := V(leap+rand(k+28)*181, 72+134*sin(prev.tip)+rand(k+31)*135)
		p = p.add(v.mul(age)).add(V(-131*age*age, 433*age*age))
		if p.y > b.base+6 {
			continue
		}
		c := blend(hex(0x60d9d4), hex(0xfffbd9), hash(k+29))
		brightness := (1 - age/.83) * smooth(.41, 1.28, prev.tip) * .51
		if j%7 == 0 {
			b.glow(p, 4, 6+8*age, c.mul(brightness*.288))
		} else {
			b.emit(p, p.add(V((v.x-261*age)*.012, (v.y+866*age)*.012)), .54+1.72*hash(k+55), c.mul(brightness*(.097+.49*sq(hash(k+47)))))
		}
	}
}
func (b breaker) surfage(x float64) float64 {
	return b.t - 3.748 - max(0, x-817)/337 - .054*noise(x*.008)
}
func (b breaker) whitewater() {
	if b.t < 3.56 {
		return
	}
	// A succession of falling sections impacts the trough. Wind throws
	// high curtains of airborne brine across the standing wave.
	for i := 0; i < 2601; i++ {
		k := i*863 + 713
		x := hash(k+1) * 1611
		d := b.surfage(x) - hash(k+27)*.241
		if d < 0 || d > 1.83 {
			continue
		}
		power := .42 + .58*bell((x-706)/438)
		y := b.base - (821+421*hash(k+13))*power*d + 679*d*d
		if y > b.base+12 {
			continue
		}
		p := V(x-183*d+rand(k+91)*d*421, y)
		radius := 6 + hash(k+3)*67 + 32*d
		opacity := smooth(0, .17, d) * smooth(1.82, .69, d)
		c := blend(hex(0x88bec8), hex(0xfff4d1), hash(k+43))
		b.shade(p, radius, radius*1.31, c, .094*opacity)
	}
	// Tumbling white water, with foamy cavities, warm highlights and teal shadows.
	for i := 0; i < b.w; i++ {
		x := (float64(i) + .5) / b.s
		age := b.surfage(x)
		if age <= 0 {
			continue
		}
		h := smooth(0, .392, age) * (382 + 95*bell((age-.46)/.38) + 48*noise(x*.006+.91*b.t) + 23*noise(x*.029-1.32*b.t))
		base := b.base + 246*smooth(.08, 1.62, age) + 42*noise(x*.009-.671*b.t)
		for j := max(0, int((base-h-134)*b.s)); j <= min(b.h-1, int((base+53)*b.s)); j++ {
			y := (float64(j) + .5) / b.s
			u := x*.011 - .47*b.t
			v := y*.012 + 2.19*b.t
			n := noise2(u, v) + .41*noise2(u*2.14+1.21*b.t, v*2.17)
			m := noise2(3.15*u+.91*n, 3.1*v+n)
			detail := noise2(9.9*u+1.23*m, 9.93*v+1.56*n)
			froth := noise2(x*.286+5*m, y*.317+3*n+9*b.t)
			f := n + .61*m + .31*detail + .15*froth
			alpha := smooth(0, 43, y-base+h+47*f) * smooth(-26, 46, base-y+11*f) * smooth(0, .16, age)
			if alpha < .01 {
				continue
			}
			z := clamp((base - y) / max(1, h))
			slope := noise2(u-.36, v-.42)
			dent := noise2(u*2.1+.7*n, v*1.96+.87*m)
			light := clamp(.301 + .262*z + .152*f + .061*froth + .094*detail + .138*(n-slope) + .116*dent)
			c := blend(hex(0x053e53), hex(0xc4e2de), smooth(-.05, .78, light))
			c = blend(c, hex(0xfff6da), smooth(.63, .967, light))
			c = c.mul(.984 + .09*light + .081*froth)
			b.over(j*b.w+i, c, alpha, 1)
		}
	}
	for i := 0; i < 31062; i++ {
		k := i*1473 + 112
		x := hash(k+9)*1903 - 183
		d := b.surfage(x) - hash(k+4)*.42
		if d <= 0 || d > 1.78 {
			continue
		}
		vn := 665 + 853*hash(k+28)
		speed := rand(k+12)*631 - 51
		p := V(x+speed*d-213*d*d, b.base-vn*d+933*d*d+31*rand(k+5))
		if p.y > b.base+75 {
			continue
		}
		a := smooth(0, .08, d) * smooth(1.79, .78, d)
		c := blend(hex(0x7dbbca), hex(0xfff6df), hash(k+31))
		b.emit(p, p.add(V((speed-426*d)*.005, (1866*d-vn)*.005)), .41+2.53*sq(hash(k+61)), c.mul(a*.36))
	}
}

// A second run of foam explodes underneath the descending curtain
// as the break moves across the frame.
func (b breaker) collision() {
	if b.t < 3.632 {
		return
	}
	foot := b.at(2.54, .864)
	for i := 0; i < 7392; i++ {
		k := i*3761 + 317
		age := mod(b.t-3.63+hash(k)*.86, .86)
		if age > b.t-3.63 {
			continue
		}
		dir := rand(k + 3)
		speed := 419 * dir
		vy := 789*hash(k+9) + 86
		p := foot.add(V(-224*age+speed*age+73*rand(k+36), -vy*age+923*age*age+26*rand(k+77)))
		if p.y > foot.y+44 {
			continue
		}
		c := blend(hex(0x75adbb), hex(0xfff4db), hash(k+37))
		a := smooth(.86, .09, age) * smooth(3.642, 3.837, b.t)
		if i%7 == 0 {
			b.shade(p, 16, 21, c, .089*a)
		} else {
			b.emit(p, p.add(V((speed-224)*.008, (1846*age-vy)*.008)), .53+1.61*hash(k+13), c.mul(.48*a))
		}
	}
}

// Fine threads of torn surface film follow the arc of the breaker.
// They break up at the advancing edge and disperse after impact.
func (b breaker) filament() {
	for j := 0; j < 1374; j++ {
		k := j*373 + 929
		u := mod(hash(k+3)+b.t*(.232+.148*hash(k+17)), 1)
		a := u*3.76 - 1.07
		r := .671 + .332*hash(k+33)
		if a > b.tip-.026 {
			continue
		}
		n := .047 + .259*sq(hash(k+72))
		bright := n * smooth(-1.07, -.6, a) * smooth(b.tip, b.tip-.28, a) * (.23 + .77*smooth(.64, 1, r))
		p := b.at(a, r)
		bright *= smooth(.91, .21, b.surfage(p.x)) * smooth(b.base, b.base-78, p.y)
		if bright < .001 {
			continue
		}
		color := blend(hex(0x3edfb5), hex(0xeaffd6), hash(k+43))
		for h := 0; h < 7; h++ {
			f := float64(h+1) / 7
			z := a - f*(.021+.144*hash(k+9))
			q := b.at(z, r+.016*sin(18*z+hash(k+26)*36)*f+.004*rand(k+937*h))
			b.emit(p, q, .39+.74*hash(k+14), color.mul(bright*sin(pi*f)))
			p = q
		}
	}
	// Spray over the distant, backlit shoulder.
	for j := 0; j < 4716; j++ {
		k := j*173 + 311
		x := b.cx + b.rx*.811 + hash(k+4)*1132
		y := b.shelf(x)
		d := mod(hash(k+5)+1.51*b.t, 1)
		pos := V(x-77*d, y-28*d*(1-d)*4*hash(k+17)+6*rand(k+113))
		bright := smooth(.53, -.19, b.surfage(pos.x)) * (1 - d) * (.051 + .34*sq(hash(k+83)))
		b.emit(pos, pos.add(V(2.6, 1.3)), .56+1.2*hash(k+41), R(.78, .963, .831).mul(bright))
	}
}
func offshore(im *Img, t float64) {
	b := waveAt(im, t)
	b.paint()
	b.filament()
	b.spray()
	b.lip()
	b.whitewater()
	b.collision()
	im.bloom(4, .183, .773)
	im.bloom(23, .219, .68)
	for i, v := range im.p {
		x := float64(i%im.w)/float64(im.w) - .56
		y := float64(i/im.w)/float64(im.h) - .45
		c := v.col().mul(.981 - .48*sq(x) - .42*sq(y))
		if c.r > .826 {
			c.r = .826 + .174*sat((c.r-.826)*5.74)
		}
		if c.g > .813 {
			c.g = .813 + .187*sat((c.g-.813)*5.38)
		}
		if c.b > .811 {
			c.b = .811 + .189*sat((c.b-.811)*5.29)
		}
		im.p[i] = c.add(gray(.012 * rand(i))).pix()
	}
}
