// Iridescent scale field, a flexible wing chart and a refracting wet surface.
package main

import "math"

func init() { films[3] = wingFilm }

type scale struct {
	x, y, w, h, lean, bow, skew, teeth, phase, angle, value, striation, cut, tooth float64
}
type wing struct {
	*Img
	t, flex, tilt, phase, bow float64
	scales                    [52][62]scale
}

func (w *wing) layout() {
	for i := range w.scales {
		for j := range w.scales[i] {
			n := i - 25
			m := j - 25
			k := i*3712 + j*1729
			s := &w.scales[i][j]
			s.x = float64(m)*75 + float64(i%2)*37.5 + rand(k)*9 + 8*rand(i*187)
			s.y = float64(n)*72 + rand(k+7)*13 + rand(i*28+422)*7
			s.w = 52 + rand(k+4)*7
			s.h = 176 + rand(k+3)*23
			s.lean = rand(k+9) * 17
			s.bow = rand(k+14) * 9
			s.skew = rand(k+73) * 10
			s.teeth = 3 + math.Floor(hash(k+19)*5)
			s.phase = tau * hash(k+29)
			s.tooth = .09 * sin(s.phase)
			s.angle = .146*rand(k+27) + .061*rand(i*175)
			s.value = .69 + .31*hash(k+93)
			s.striation = 14 + math.Floor(hash(k+5)*5)
			s.cut = 7 + hash(k+78)*10
		}
	}
}
func (w *wing) wave(x, y float64) P {
	return V(15*sin(w.phase*.77+.004*y)+.027*(x-800)*w.flex, 21*sin(w.phase+.0035*x)+7*cos(.007*y+w.phase*.84))
}

// Continuous interpolation on an angular table keeps the large number
// of ridge harmonics inexpensive at native resolution.
var ridgeHarmonics [8193]float64

func init() {
	for i := range ridgeHarmonics {
		ridgeHarmonics[i] = sin(tau * float64(i) / 8192)
	}
}
func wingSine(a float64) float64 {
	q := a*(8192/tau) + 2097152
	k := int(q)
	i := k & 8191
	return lerp(ridgeHarmonics[i], ridgeHarmonics[i+1], q-float64(k))
}
func wingCos(a float64) float64 { return wingSine(a + pi*.5) }
func (w *wing) chart(p P) (float64, float64, float64) {
	x, y := p.x-800, p.y-450
	slow := wingSine(w.phase + .0035*p.x)
	rise := wingCos(w.phase + .0035*p.x)
	x -= 15*wingSine(w.phase*.77+.004*p.y) + .027*x*w.flex
	y -= 21*slow + 7*wingCos(.007*p.y+w.phase*.84)
	u := .855*x + .518*y
	v := -.518*x + .855*y
	u += .000093*v*v + .000176*u*v + 26*wingSine(.005*v+.0019*u)
	v += 31*wingSine(.0037*u-.0018*v) + .000086*sq(u) + 7*wingSine(.013*u)
	return u, v, rise
}
func prism(a float64) C {
	// Approximate the angle-dependent structural colour of a chitin lattice.
	navy := hex(0x131c51)
	blue := hex(0x185edd)
	azure := hex(0x00bcf4)
	green := hex(0x08d997)
	lime := hex(0x7dc854)
	amber := hex(0xffb031)
	copper := hex(0xb34120)
	switch {
	case a < -.7:
		return blend(navy, blue, smooth(-1.32, -.7, a))
	case a < -.25:
		return blend(blue, azure, smooth(-.7, -.25, a))
	case a < .2:
		return blend(azure, green, smooth(-.25, .20, a))
	case a < .56:
		return blend(green, lime, smooth(.20, .56, a))
	case a < .99:
		return blend(lime, amber, smooth(.56, .99, a))
	default:
		return blend(amber, copper, smooth(.99, 1.48, a))
	}
}
func (w *wing) field(p P) C {
	u, v, flex := w.chart(p)
	i, j := int(math.Floor(v/72))+25, int(math.Floor(u/75))+25
	var winner *scale
	var f, g, margin, prior, shadow float64
	depth := -1e4
	shadow = 1e5
	prior = 1e5
	// The far end of each spatulate scale covers the base of the next.
	// Keep the smallest gap to an overlying tip for ambient occlusion.
	for a := i; a <= i+3; a++ {
		for b := j + 2; b >= j-1; b-- {
			s := &w.scales[a][b]
			dy := v - s.y
			if dy > 31 || dy < -s.h-4 || abs(u-s.x) > 93 {
				continue
			}
			z := 1 + dy/s.h
			dx := u - s.x - s.lean*z - s.bow*(4*z*(1-z))
			r := s.w * max(.13, 1-.61*sq(1-z)-.1*sq(z))
			if abs(dx) > r+23 {
				continue
			}
			x := dx / r
			rounded := 16*sq(x) + 7*sq(sq(x)) + s.skew*x
			tooth := mod((x+1)*.5*s.teeth+s.tooth, 1)
			edge := -dy - rounded - s.cut*sq(abs(tooth*2-1))*(.77+.29*wingCos(s.phase+6*x))
			if edge < 21 {
				edge -= .82*wingSine(49*x+s.phase) + .72*wingSine(104*x+s.phase)
			}
			d := min(edge, r-abs(dx), s.h+dy)
			if d > -.56 {
				h := -s.y + .115*s.x
				if h > depth {
					winner = s
					depth = h
					f = x
					g = z
					margin = d
					shadow = prior
				}
			} else if -d < prior {
				prior = -d
			}
		}
		if winner != nil {
			break
		}
	}
	if winner == nil {
		return R(.013, .029, .053)
	}
	s := winner
	// Fine ridges diverge towards the toothed free edge and carry smaller
	// crossribs. Narrow ridges fade smoothly when the proof gets small.
	h := s.striation*(.5+.5*f) + .067*wingSine(13*g+s.phase+f) + .136*wingSine(4*g+2*f+s.phase) + .024*wingSine(32*g+s.phase+12*f)
	groove := mod(h, 1)
	micro := smooth(.056, .716, w.s)
	rib := smooth(.07, .36, groove) * smooth(.95, .42, groove)
	rib = lerp(.54, rib, micro)
	rail := bell((groove-.33)/.089) * micro
	shadowRib := bell((groove-.84)/.067) * micro
	cross := .5 + .5*wingSine(275*g+f*8+2.8*wingSine(3*h)+s.phase)
	lattice := .764 + .236*lerp(.5, cross, min(1, w.s*.722))
	a := .51*wingSine(.0067*u+.0021*v+.61*w.t) + .46*wingCos(.0062*v+.0013*u-.72*w.t) + .39*flex + .33*w.tilt
	a += s.angle + .097*f + .14*(g-.5) + .043*wingCos(6*f+.17*s.phase)
	base := prism(a)
	// Patches of dark pigmented cells nest under the shifting colour.
	vein := abs(v - 482 + .13*u + .00028*sq(u) + 26*wingSine(.006*u))
	patch := abs(v + 513 + .14*u - 53*wingSine(.004*u))
	pigment := min(1, .16+.84*smooth(13, 102, min(vein, patch)+s.angle*46))
	brightness := s.value * (.56 + .54*smooth(.16, .95, g)) * (1 - .42*sq(f))
	brightness *= .47 + .53*smooth(0, 16, shadow)
	brightness *= .68 + .32*smooth(0, 7, margin)
	brightness *= pigment * (.94 + .14*wingSine(s.phase+5*f))
	sheen := bell((a+.24)/.35) + .44*bell((a-.78)/.316)
	c := base.mul(brightness * (.56 + .57*rib + .18*rail - .14*shadowRib) * lattice)
	flash := bell((a - .138*s.angle + .089*f + .082) / .121)
	c = c.add(blend(base, gray(1), .37).mul(.265 * flash * brightness * (.34 + .92*rail)))
	notch := bell((g - .87 - .029*wingCos(s.phase+6*f)) / .061)
	c = c.add(base.mul(.117 * notch * brightness))
	c = c.add(blend(base, gray(1), .69).mul((.046 + .39*sheen) * rail * brightness))
	rim := bell((margin-1.13)/.707) * (.36 + .49*rail)
	c = c.add(blend(base, gray(1), .47).mul(rim * (.51 + .24*wingSine(s.phase+f*3)) * pigment))
	c = c.add(R(.008, .012, .022))
	if margin < .52 {
		c = c.mul(.55 + .45*smooth(-.54, .52, margin))
	}
	return c
}

type pearl struct {
	p       P
	r       float64
	dir     P
	stretch float64
}
type surface struct {
	d, r   float64
	normal P
}

func (m pearl) sample(p P) surface {
	q := p.sub(m.p)
	x := m.dir.dot(q) / m.stretch
	y := m.dir.perp().dot(q) * m.stretch
	normal := m.dir.mul(x / (m.stretch * m.r)).add(m.dir.perp().mul(y * m.stretch / m.r))
	return surface{math.Sqrt(x*x+y*y) - m.r, m.r, normal}
}
func (s surface) unite(b surface, k float64) surface {
	if k <= .01 {
		if s.d < b.d {
			return s
		}
		return b
	}
	u := clamp(.5 + .5*(b.d-s.d)/k)
	return surface{lerp(b.d, s.d, u) - k*u*(1-u), lerp(b.r, s.r, u), lrp(b.normal, s.normal, u)}
}
func (w *wing) rolling(t float64) P {
	p := V(234+184*t+12*sin(2.81*t), 181+83*t+11*sin(2.53*t))
	return p.add(w.wave(p.x, p.y))
}
func (w *wing) drops() (pearl, []pearl, float64) {
	t := w.t
	p := w.rolling(t)
	r := 138.
	axis := V(.878, .478)
	stretch := 1 + .012*sin(5*t) + .008*sin(11.3*t)
	var small []pearl
	joint := 0.
	for i, join := range []float64{2, 3.5} {
		dt := t - join
		amount := smooth(.044, .426, dt)
		z := []float64{92, 112}[i]
		bearing := []float64{.647, .289}[i]
		initial := w.rolling(join).add(polar(bearing, []float64{230, 262}[i]))
		pose := w.wave(initial.x, initial.y)
		tPhase := w.phase
		f := w.flex
		w.phase = 1.73 * join
		w.flex = sin(w.phase)
		back := w.wave(initial.x, initial.y)
		w.phase = tPhase
		w.flex = f
		q := initial.add(pose).sub(back)
		if dt > 0 {
			p = p.add(polar(bearing, 36*sin(pi*clamp(dt/.76))*math.Exp(-1.37*dt)))
			stretch += .185 * sin(20*dt) * math.Exp(-4.28*dt)
			axis = polar(.45+.103*sin(12*dt), 1)
			joint = max(joint, 72*smooth(-.048, .141, dt)*smooth(.52, .21, dt))
		}
		r = math.Cbrt(r*r*r + z*z*z*amount)
		if amount < .999 {
			q = lrp(q, p, smooth(.044, .393, dt))
			sz := z * math.Cbrt(1-amount)
			small = append(small, pearl{q, sz, polar(bearing, 1), 1 + .186*bell((dt-.137)/.071)})
		}
	}
	return pearl{p, r, axis, stretch}, small, joint
}
func skyReflection(x, y, z float64) C {
	// A broad luminous canopy and its broken reflection at grazing angles.
	f := .52 - .47*y
	c := blend(hex(0x020e20), hex(0x89bee0), sq(f))
	pattern := sin(13*x+11*z)*sin(7*y-12*z) + .36*sin(23*x+14*y-18*z)
	c = c.mul(.8 + .16*pattern)
	k := smooth(-.21, .41, y) * smooth(.79, .26, abs(z))
	c = blend(c, hex(0x0e494a).mul(.58+.3*pattern), k)
	light := smooth(.61, .431, abs(x+.387+.07*pattern)) * smooth(.226, .112, abs(y+.718+.055*pattern)) * smooth(-.12, .4, z)
	gap := smooth(.012, .066, abs(x+.547+.036*pattern))
	c = c.add(R(1, .964, .867).mul(light * (.41 + 1.33*gap)))
	dot := sq((x+.56)/.103) + sq((y+.414)/.087)
	c = c.add(gray(2.43 * bell(dot) * smooth(.17, .69, z)))
	secondary := sq((x-.67)/.164) + sq((y+.453)/.119)
	c = c.add(R(.79, .931, 1.04).mul(.777 * bell(secondary) * smooth(.18, .62, z)))
	strip := smooth(.084, .024, abs(x+.83-.11*y)) * smooth(.53, .14, abs(y-.065)) * smooth(-.24, .29, z)
	c = c.add(R(.71, .88, .98).mul(1.46 * strip))
	return c
}
func (w *wing) lens(p P, c C, s surface) C {
	r := s.r
	d := s.d
	n := s.normal
	if r < 1 || d > r*.63 {
		return c
	}
	// Occlusion at the contact line and a caustic on the far side.
	if d > -.83 {
		axis := V(.577, .817)
		k := n.unit().dot(axis)
		shade := .52*bell(d/(r*.078)) + .43*smooth(-.53, .81, k)*bell((d-r*.09)/(r*.241))
		c = c.mul(1 - shade)
		c = c.add(R(.97, .88, .62).mul(.52 * bell((d-r*.127)/(r*.057)) * smooth(.62, .995, k)))
		if d > .81 {
			return c
		}
	}
	rho := clamp(1 + d/r)
	nz := math.Sqrt(max(.0001, 1-rho*rho))
	n = n.mul(1 / max(.96, n.len()))
	// Snell refraction projected onto the scale plane. The steep outer
	// portion of the cap shows a compressed second image close to the rim.
	offset := n.mul(-r * (.373 + .137*sq(rho) + .312*sq(sq(rho)) + .084*sq(sq(sq(rho)))))
	q := p.add(offset)
	glass := w.sample(q.x*w.s-.5, q.y*w.s-.5)
	if rho > .82 {
		secondary := w.sample((p.x+n.x*r*.185)*w.s, (p.y+n.y*r*.185)*w.s)
		glass = blend(glass, secondary, .61*smooth(.82, .973, rho))
	}
	side := n.x*.589 + n.y*.808
	fresnel := .047 + .93*math.Pow(1-nz, 3.5)
	reflected := skyReflection(2*n.x*nz+.029*w.tilt, 2*n.y*nz+.061*w.flex, 2*nz*nz-1)
	fresnel = max(fresnel, min(1, max(reflected.r, reflected.g)*.27))
	// Water body, dark meniscus and internal caustic.
	inside := glass.mul(1.19 + .33*side - .66*smooth(.57, .98, rho))
	inside = inside.mul(1 - .57*bell((rho-.94)/.042))
	bright := (.18 + .92*smooth(.23, .99, side)) * bell((rho-.853)/.046)
	inside = inside.add(blend(glass, gray(.91), .52).mul(bright))
	inside = blend(inside, reflected, fresnel)
	inside = inside.add(R(.79, .947, 1).mul((.36 + .53*sq(side)) * bell((d+1.67)/1.15)))
	return blend(c, inside, smooth(.81, -.83, d))
}

// Defocus perpendicular to the bead path. Each scan is a variable aperture
// separable tent using continuous widths, so focus has no popping steps.
func (w *wing) macroFocus() {
	n := w.w * w.h
	tmp := make([]Pix, n)
	for pass := 0; pass < 2; pass++ {
		for y := 0; y < w.h; y++ {
			for x := 0; x < w.w; x++ {
				h := abs((float64(y)-.449*float64(x))/w.s - 91 + 31*w.tilt)
				aperture := w.s*5.3*smooth(106, 733, h) + .3*(1-min(1, w.s))
				r := int(aperture) + 1
				if h < 105 && w.s >= 1 {
					tmp[y*w.w+x] = w.p[y*w.w+x]
					continue
				}
				col := C{}
				sum := 0.
				for i := -r; i <= r; i++ {
					a := max(0, 1-abs(float64(i))/(1+aperture))
					j := y*w.w + min(w.w-1, max(0, x+i))
					if pass == 1 {
						j = x + min(w.h-1, max(0, y+i))*w.w
					}
					col = col.add(w.p[j].col().mul(a))
					sum += a
				}
				tmp[y*w.w+x] = col.mul(1 / sum).pix()
			}
		}
		w.p, tmp = tmp, w.p
	}
}
func wingFilm(im *Img, t float64) {
	w := wing{Img: im, t: t, phase: t * 1.73, flex: sin(1.73 * t), tilt: sin(2.58 * t)}
	w.layout()
	for y := 0; y < im.h; y++ {
		for x := 0; x < im.w; x++ {
			p := V((float64(x)+.5)/im.s, (float64(y)+.5)/im.s)
			im.p[y*im.w+x] = w.field(p).pix()
		}
	}
	w.macroFocus()
	main, small, k := w.drops()
	final := make([]Pix, len(im.p))
	for y := 0; y < im.h; y++ {
		for x := 0; x < im.w; x++ {
			p := V((float64(x)+.5)/im.s, (float64(y)+.5)/im.s)
			if abs(p.y-.449*p.x-88) > 342 {
				v := 1 - .159*sq((p.x-800)/800) - .167*sq((p.y-450)/450)
				final[y*im.w+x] = im.p[y*im.w+x].col().mul(v).add(gray(.011 * rand(y*im.w+x))).pix()
				continue
			}
			s := main.sample(p)
			for _, m := range small {
				if abs(p.x-m.p.x) > 2*m.r+42 {
					continue
				}
				q := m.sample(p)
				if q.d < 1.2*m.r || s.d < main.r*.42 {
					s = s.unite(q, k)
				}
			}
			c := w.lens(p, im.p[y*im.w+x].col(), s)
			v := 1 - .159*sq((p.x-800)/800) - .167*sq((p.y-450)/450)
			final[y*im.w+x] = c.mul(v).add(gray(.011 * rand(y*im.w+x))).pix()
		}
	}
	im.p = final
	im.bloom(6, .19, .745)
}
