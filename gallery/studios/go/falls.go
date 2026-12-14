package main

// 14. A section of green volcanic escarpment, several separate flumes,
// downstream spray and a transient bow suspended inside the mist.
func falls(v *world) {
	v.skyTop = rgb(0x246aa7)
	v.skyLow = rgb(0xc6e5e4)
	v.stratus = .641
	v.wind = -.116
	v.sunRadius = 0
	v.bearing = V{1.73, .89, 1}
	v.cloud = rgb(0x94bfce)
	v.cloudLit = rgb(0xfffbdb)
	v.haze = rgb(0xbfe6e7)
	v.far = 329
	v.radius = 1.19
	v.offset = 22
	v.deep = rgb(0x06404a)
	v.shallow = rgb(0x487f74)
	v.mirror = .72
	v.wave = 1.84
	v.flow = 1.72
	v.contrast = 1.079
	v.vignette = .321
	v.bloom = .123
	v.shot = func(f *film) {
		t := f.t
		f.camera(V{-18.6 + 33.83*t, 5.81 + 6.41*t, .41 + 10.3*t}, .238-.513*t, .621-.127*t, .657+.043*t)
	}
	edge := func(x float64) float64 { return 67.1 - .0083*x*x + 1.47*sin(.29*x) + .48*noise(x*.51, .44) }
	v.height = func(x, z, step float64) (float64, float64) {
		r := rough(.52*x, .49*z)
		lip := edge(x)
		ledge := s(-1.16, .46, z-lip+.26*r)
		island := max(0., 9.3-.41*abs(x-36)-.42*abs(z-42)) + max(0., 8.5-.49*abs(x+31)-.56*abs(z-24))
		hill := s(23, 47, abs(x))*(5.38+4.79*noise(.074*x, .081*z)) + s(94, 157, z)*(27+13*crag(.051*x, .043*z, 6, .48))
		shore := -3.8 + island + 1.77*crag(.26*x, .19*z, 6, .47) + .31*r
		grass := s(0, .77, noise(x*.29, z*.18))
		top := 27.28 + hill + .33*r + .86*grass*s(11, 16, abs(x)) + 3.8*bell((x+13.2)*.36) + 1.71*bell((x+22)*.47) + 2.49*bell((x-18)*.38)
		return mix(shore, top, ledge), grass
	}
	v.paint = func(p patch) V {
		stone := rgb(0x111b26).mix(rgb(0x546572), clamp(.08+.59*p.n.y+.5*p.sun+.12*p.mat))
		moss := rgb(0x234329).mix(rgb(0xadc741), s(-.76, 1.22, .42*p.curve+.31*p.sun+.71*noise(p.x*.46, p.z*.55)))
		return stone.mix(moss, s(.411, .82, p.n.y+.33*p.mat)).scale(.73 + .27*p.occlusion + .27*p.shadow)
	}
	cliff := bark()
	leaf := canopy()
	v.before = func(f *film) {
		for j := 0; j < f.h; j++ {
			v := (f.horizon - .5 - float64(j)) / f.focus
			for i := 0; i < f.w; i++ {
				k := j*f.w + i
				d := float64(f.dep[k])
				if d > 182 {
					continue
				}
				X, Y, Z := f.eye.x+d*(f.pan+(float64(i)+.5-.5*float64(f.w))/f.focus), f.eye.y+v*d, d+f.eye.z
				if Y < -.54 {
					continue
				}
				a, b := cliff.sample(.066*(X+.17*Z), .057*(Y-.49*Z), d*.054/f.focus)
				q, r := leaf.sample(.049*(X+.23*Z), .068*(Y-.63*Z), d*.059/f.focus)
				moss := s(-.51, 1.39, b+.4*r+.87*noise(X*.291, Y*.163)+.39*noise(X*.81, Y*.16)+.67*s(21, 27, Y))
				plant := rgb(0x183e28).mix(rgb(0x8db833), s(-.94, 2.06, q+.61*a+.29*b))
				c := f.img[k].scale(max(.11, .87+.29*a+.33*q))
				f.img[k] = c.mix(plant, moss*.96)
			}
		}
		forest(f, leaf)
		f.cataract(edge)
	}
	v.mirrorObjects = func(f *film) { f.cataract(edge) }
	v.customAir = func(f *film, c V, u, v, d float64) V {
		if d < 1e5 {
			c = c.mix(rgb(0x9dc0c1), fogFactor(.0023*d+.009*safe(d-79)))
		}
		return c
	}
	v.customWater = func(f *film, c, tint V, x, z, d, depth float64) V {
		a, b := f.clouds.read(.037*x+.029*f.t, .049*z+.166*f.t)
		bank := s(1.41, .036, abs((x+2.2)/24.)) * s(25., 61., z+6*a)
		foam := s(.44, .87, a+.51*b) * s(22., 54., z)
		return c.mix(rgb(0x8be1d6), .38*bank).mix(rgb(0xd8f4f3), clamp(.68*bank+.41*foam)).gain(b * 9)
	}
	v.after = func(f *film) {
		// Rolling vapor catches the light. The bow intensifies with the gust.
		t := f.t
		for i := 0; i < 447; i++ {
			k := i*11 + 7
			age := frac(t*.97 + rng(k))
			z := 52 + 6*index(k+4) - age*9
			X := -4 + 19*index(k+1) + age*7.81
			Y := .61 + age*(4.4+10*rng(k+2))
			r := (1.03 + 2.75*age) * (.63 + .41*rng(k+5))
			alpha := .39 * s(1., .17, age) * (.71 + .35*index(k+6))
			f.puff(V{X, Y, z}, 1.47*r, r, rgb(0xcdecf1), alpha)
		}
		peak := s(.12, .56, t) * s(1.17, .81, t)
		for y := int(.25 * float64(f.h)); y < f.h; y++ {
			dy := (float64(y)/float64(f.h) - 1.29) * .5625
			for x := 0; x < f.w; x++ {
				dx := float64(x)/float64(f.w) - .44 + .164*t
				r := hypot(dx, dy)
				if r < .345 || r > .41 {
					continue
				}
				h := (r - .379) * 48
				color := V{94 * bell((h-.46)*2.6), 79 * bell(h*2.7), 108 * bell((h+.48)*2.5)}
				beam := s(.421, .1, abs(dx)) * (.78 + .23*noise(dx*14.-2*t, dy*14))
				k := y*f.w + x
				if f.dep[k] > 28 {
					f.img[k] = f.img[k].plus(color, peak*beam)
				}
			}
		}
		for j := 0; j < 10; j++ {
			k := float64(j)
			f.swift(V{27. - 47*t + 11.1*index(j*3+2), 6.1 + 7.41*t + 2.41*sin(k+t*5.3), 37. + 8*index(j*3+4)}, .47+.24*rng(j*3+11), t*42.1+k*3.1, -.24+.35*sin(t*9+k), rgb(0x152126), -1)
		}
	}
}
func (f *film) cataract(edge func(float64) float64) {
	const slices = 174
	t := f.t
	for k, p := range []V{{-4.1, 5.31, 3.16}, {6.7, 3.89, 2.65}, {-18.2, 1.63, 1.54}, {12.71, .83, 2.71}, {-25.71, .37, 1.56}, {-15.52, .31, 1.27}, {2.31, .42, 1.41}, {-23.1, .28, 1.11}} {
		grid := int(p.y*23) + 6
		var prev, prior [slices + 1]V
		for i := 0; i <= grid; i++ {
			x := (2*float64(i)/float64(grid) - 1)
			X := p.x + p.y*x
			Z := edge(X)
			flow := p.z * (.84 + .21*noise(X*.82, 1.4) + .11*noise(X*3.71, t))
			veins := .32*noise(X*3.92, float64(k)) + .23*noise(X*.61, 6.2)
			var last, ink V
			for j := 0; j <= slices; j++ {
				q := float64(j) / slices
				age := q * 2.42
				along := age - 6*t
				a := rough(X*1.91, along*3.1)
				b := noise(X*4.7, along*8.9)
				cross := (.49*a*q+.071*b+.28*x*q)*s(0, .82, p.y) + 1.64*q*q
				y := 28.05 - 4.91*age*age + .29*a + .15*b + 1.88*bell((X+13.2)*.42) + 1.03*bell((X+22)*.47)
				z := Z + .39 - age*flow + .25*a*q
				world := V{X + cross, y, z}
				shade := clamp(.59 + .31*a + .33*b + veins + .21*x - .081*q - .41*pow8(x))
				color := rgb(0x36697e).mix(V{236, 250, 245}, shade)
				if j > 0 {
					if i > 0 && p.y > .48 {
						f.triGrad(prev[j-1], last, world, prior[j-1], ink, color)
						f.triGrad(prev[j-1], world, prev[j], prior[j-1], color, prior[j])
					}
					prev[j-1] = last
					prior[j-1] = ink
				}
				last = world
				ink = color
			}
			prev[slices] = last
			prior[slices] = ink
		}
		if f.reflected {
			continue
		}
		// Spray follows individual parabolic paths. A particle carries its
		// own speed and birth time, keeping the whitewater attached to the lip.
		count := 1740 + int(3500*p.y)
		for j := 0; j < count; j++ {
			i := j*31 + k*14343
			q := frac(t*6./2.42 + rng(i))
			age := q * 2.42
			x := index(i + 2)
			X := p.x + x*p.y
			z := edge(X)
			a := noise(X*1.71, (age-t*6)*3.1)
			flow := p.z * (.98 + .26*noise(X*.82, 1.4) + .1*a + .56*index(i+3))
			y := 28.14 - 4.91*age*age + .23*a + .24*index(i+9) + 1.88*bell((X+13.2)*.42) + 1.03*bell((X+22)*.47)
			if y < -.08 {
				continue
			}
			center := X + q*(.71*a+.27*x+1.64*q)
			center += index(i+4) * (.25 + q*(.31+1.39*pow4(rng(i+5))))
			pos := V{center, y, z + .14 - age*flow + .24*index(i+6)}
			r := (.036 + .17*pow4(rng(i+8))) * (.94 + q)
			tint := V{245, 261, 255}.scale(.94 + .054*a + .095*index(i+12))
			if rng(i+7) < .09 {
				tint = rgb(0x79adc1)
			}
			f.puff(pos, r, r*(1.73+q*2.13), tint, .27+.35*rng(i+1))
		}
		for j := 0; j < 302; j++ {
			i := j*29 + k*91
			q := frac(4.1*t + rng(i))
			X := p.x + 1.48 + p.y*index(i+1) + q*(.53+1.66*index(i+3))
			z := edge(p.x) - 2.28*p.z - 1. - q*(2.1+2.21*index(i+4))
			y := q * (1 - q) * (1.77 + 5.33*rng(i+2))
			r := (.08 + .31*rng(i+5)) * (.64 + q)
			f.puff(V{X, y, z}, r, .73*r, rgb(0xf1ffff), .85*(1.-q))
		}
	}
}
