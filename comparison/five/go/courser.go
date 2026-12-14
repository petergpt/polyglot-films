package main

import "math"

func init() { films[1] = courser }

type runner struct {
	*Img
	t, q, gear, sway, lift, pitch, reach, nod, pulse, gain float64
	seq                                                    int
}

var penny = R(1, .267, .065)
var wire = R(1, .51, .193)
var solar = R(1, .789, .487)

func (r *runner) point(x, y float64) P {
	return V(x+r.sway+smooth(900, 1190, x)*r.reach, y+r.lift+(x-750)*r.pitch+smooth(948, 1210, x)*r.nod)
}
func (r *runner) curve(x0, y0, x1, y1, x2, y2, x3, y3 float64) Curve {
	return Curve{r.point(x0, y0), r.point(x1, y1), r.point(x2, y2), r.point(x3, y3)}
}
func (r *runner) cord(a, b Curve, count int, energy, cover float64) {
	r.seq += 821
	k := r.seq
	if cover > 0 {
		path := make([]P, 0, 42)
		for k := 0; k < 4; k++ {
			path = path[:0]
			trim := float64(k) * .037
			for j := 0; j <= 20; j++ {
				path = append(path, a.at(lerp(trim, 1-trim, float64(j)*.05)))
			}
			for j := 20; j >= 0; j-- {
				path = append(path, b.at(lerp(trim, 1-trim, float64(j)*.05)))
			}
			alpha := 1 - math.Pow(1-cover, .25)
			r.poly(path, R(.075, .023, .022).mul(alpha*r.gain), alpha)
		}
	}
	n := max(10, count/2)
	for i := 0; i < count; i++ {
		h := k + i*1371
		u := clamp((float64(i) + rand(h)*.36) / float64(count-1))
		f := .14 + .6*math.Pow(hash(h+3), 5) + .18*hash(h+21)
		if i == 0 || i == count-1 {
			f = .83
		}
		w := .39 + .85*hash(h+6)
		ht := rand(h + 11)
		arc := min(14, a[1].sub(b[1]).len()*.19) * ht
		cv := Curve{lrp(a[0], b[0], u), lrp(a[1], b[1], u).add(V(arc, arc*.7)), lrp(a[2], b[2], u).add(V(-arc, arc*.4)), lrp(a[3], b[3], u)}
		tint := blend(penny, wire, .18+.63*hash(h+7))
		if hash(h+14) > .92 {
			tint = solar
		}
		s := hash(h+12) * tau
		change := .12 * rand(h+1)
		prev := cv.at(max(0, change))
		for j := 1; j <= n; j++ {
			v := float64(j) / float64(n)
			q := min(1, v*(1-abs(change))+max(0, change))
			p := cv.at(q)
			shine := bell((p.x-(1370-(r.t-2.69)*977))/75) * r.pulse
			a := f * (.65 + .33*sin(8*v+s)) * (.08 + .92*smooth(0, .22, min(v, 1-v)+.032)) * (.82 + .18*cos(19*v+s))
			if i == 0 || i == count-1 {
				a += .125
			}
			r.emit(prev, p, w, tint.mul(a*energy*r.gain*(1+2.3*shine)))
			prev = p
		}
	}
}
func (r *runner) hair(tail bool) {
	count := 279
	if tail {
		count = 361
	}
	for i := 0; i < count; i++ {
		k := i*5363 + 378
		u := hash(k + 91)
		w := .33 + .85*hash(k+36)
		energy := (.11 + .56*math.Pow(hash(k+2), 4)) * r.gain
		hue := blend(penny, solar, .59*sq(hash(k+45)))
		var root P
		var extent, drop, amp float64
		phase := tau * hash(k+12)
		bundle := math.Floor(10 * u)
		if tail {
			root = r.point(469+30*u, 313+rand(k)*20)
			energy *= .52
			extent = 277 + 118*hash(k+87) + 33*rand(k+89)
			drop = 68 + u*157 + rand(k+79)*43
			amp = 11 + 16*u
		} else {
			root = r.curve(1093, 163, 980, 116, 866, 264, 778, 277).at(u)
			root.y += 16 * rand(k+61)
			extent = 129 + 142*hash(k+11) + 54*rand(k+61) + 60*(1-u)
			drop = -28 + hash(k+4)*101 + 46*(1-u)
			amp = 9 + 14*u
			energy *= 1.14
		}
		prev := root
		for j := 1; j <= 40; j++ {
			v := float64(j) / 40
			x := root.x - extent*v
			lag := r.q - v*.36
			flow := sin(10*v-5*r.t+.32*bundle)*amp + sin(19*v-9*r.t+phase)*6 + sin(33*v-8*r.t+phase)*2
			y := root.y + v*drop + v*flow
			if tail {
				y += sin(pi*v)*55 + v*(55*cos(lag*tau)-65) + v*17*sin(10*v-r.t*7)
				x -= 17 * sin(v*pi*1.5)
			} else {
				y -= sin(pi*v)*(13+hash(k+5)*88) + v*(37+28*sin(lag*tau-.6))
				y += 18 * v * sin(8*v-3*r.t+bundle)
			}
			p := V(x, y)
			wave := r.t - 2.88 - .35*v - .15*u
			if tail {
				wave = r.t - 3.40 - .36*v
			}
			brighten := 1 + 3.5*bell(wave/.13)
			color := hue.mul(energy * (.76 + .24*cos(11*v+phase)) * (1 - .93*sq(v)) * brighten)
			r.emit(prev, p, w, color)
			prev = p
		}
	}
}
func (r *runner) trunk() {
	c := r.curve
	// Lumbar contour and long barrel.
	r.cord(c(468, 341, 533, 179, 683, 325, 885, 246), c(468, 350, 573, 405, 730, 551, 932, 478), 75, 1.01, .89)
	r.cord(c(495, 310, 582, 202, 715, 325, 863, 240), c(495, 310, 615, 251, 666, 374, 886, 283), 39, .79, 0)
	r.cord(c(558, 332, 705, 272, 736, 399, 874, 294), c(557, 369, 654, 423, 790, 496, 892, 435), 40, .77, .39)
	r.cord(c(587, 393, 679, 354, 731, 464, 894, 380), c(605, 411, 709, 440, 808, 558, 921, 457), 35, 1.18, .52)
	// Haunches, shaded beneath the gluteal muscles.
	r.cord(c(443, 348, 463, 243, 548, 236, 633, 292), c(447, 369, 462, 447, 570, 479, 637, 374), 62, 1.05, .88)
	r.cord(c(453, 382, 423, 313, 527, 243, 608, 296), c(475, 400, 464, 356, 552, 278, 629, 387), 39, 1.01, .31)
	r.cord(c(517, 281, 628, 263, 669, 361, 700, 442), c(501, 296, 591, 318, 620, 402, 700, 442), 29, .91, .35)
	// The crests of the neck, sternum and shoulder.
	r.cord(c(774, 281, 904, 241, 956, 104, 1123, 146), c(810, 418, 940, 448, 982, 303, 1121, 228), 88, 1.07, .87)
	r.cord(c(800, 264, 906, 209, 987, 96, 1113, 147), c(815, 290, 961, 281, 1001, 129, 1111, 162), 45, 1.02, .24)
	r.cord(c(834, 332, 954, 306, 1037, 112, 1114, 181), c(843, 365, 948, 340, 1014, 217, 1120, 194), 28, .8, .4)
	r.cord(c(901, 383, 990, 325, 1031, 216, 1095, 198), c(939, 461, 1038, 415, 986, 322, 1100, 246), 34, 1.1, .59)
	r.cord(c(802, 271, 893, 204, 987, 354, 976, 391), c(800, 288, 831, 363, 834, 447, 944, 463), 47, 1.11, .81)
	r.cord(c(814, 251, 882, 233, 909, 286, 956, 407), c(811, 269, 856, 274, 858, 382, 944, 432), 31, 1.13, .37)
	r.cord(c(878, 287, 984, 357, 919, 420, 869, 452), c(879, 289, 889, 315, 815, 387, 865, 456), 24, .97, .26)
	r.cord(c(898, 456, 956, 458, 986, 417, 980, 368), c(913, 466, 984, 458, 1012, 390, 981, 367), 17, 1.13, 0)
}
func (r *runner) head() {
	c := r.curve
	pt := r.point
	// Two forward ears with hollow pinnae and a little fringe between them.
	r.cord(c(1104, 145, 1112, 97, 1159, 93, 1179, 84), c(1120, 165, 1167, 143, 1158, 112, 1179, 84), 18, .89, .91)
	r.cord(c(1087, 152, 1065, 113, 1084, 91, 1094, 69), c(1118, 157, 1140, 115, 1105, 97, 1094, 69), 19, 1, .9)
	r.cord(c(1093, 140, 1085, 120, 1093, 98, 1095, 89), c(1100, 141, 1115, 113, 1100, 99, 1095, 89), 7, .5, .92)
	// Forehead, bridge, jaw, muzzle and the tension of the mouth.
	r.cord(c(1057, 167, 1097, 94, 1174, 145, 1191, 190), c(1060, 222, 1110, 287, 1153, 253, 1193, 233), 40, 1.21, .93)
	r.cord(c(1137, 142, 1188, 141, 1191, 186, 1288, 264), c(1118, 240, 1151, 279, 1211, 246, 1250, 321), 50, .98, .72)
	r.cord(c(1176, 174, 1201, 204, 1238, 222, 1282, 260), c(1172, 189, 1198, 223, 1222, 260, 1266, 276), 22, .83, .35)
	r.cord(c(1052, 187, 1081, 144, 1140, 157, 1158, 219), c(1051, 202, 1041, 275, 1126, 300, 1158, 219), 32, 1.23, .83)
	r.cord(c(1079, 187, 1131, 179, 1137, 222, 1122, 243), c(1071, 192, 1050, 250, 1101, 281, 1122, 243), 18, .87, .65)
	r.cord(c(1133, 260, 1171, 231, 1201, 228, 1255, 287), c(1115, 269, 1189, 260, 1198, 264, 1257, 309), 20, .97, .4)
	r.cord(c(1239, 260, 1275, 224, 1322, 285, 1285, 300), c(1225, 283, 1248, 331, 1278, 324, 1288, 305), 23, 1.19, .93)
	r.bez(c(1224, 286, 1260, 312, 1261, 294, 1291, 301), 4, R(.06, .023, .02), 1)
	r.bez(c(1242, 299, 1261, 313, 1272, 298, 1289, 306), 1.3, solar, 0)
	r.cord(c(1252, 273, 1254, 259, 1272, 260, 1278, 283), c(1252, 273, 1259, 290, 1267, 277, 1278, 283), 4, .51, 1)
	r.bez(c(1250, 278, 1250, 258, 1269, 256, 1278, 281), 1.5, wire, 0)
	// Eye socket and hard pin of light.
	r.shade(pt(1152, 191), 32, 21, R(.011, .006, .007), 1)
	r.oval(pt(1152, 190), 12, 6, R(.04, .011, .004))
	r.bez(c(1137, 190, 1146, 179, 1156, 180, 1166, 190), 2.2, solar, 0)
	r.bez(c(1140, 190, 1148, 201, 1161, 196, 1164, 191), 1.7, wire, 0)
	r.glow(pt(1153, 190), 10, 8, penny.mul(.64))
	r.oval(pt(1156, 189), 3.6, 2.5, solar.mul(2))
	for i := 0; i < 43; i++ {
		k := i * 237
		n := rand(k + 3)
		r.bez(c(1095+18*rand(k+11), 135+rand(k+6)*16, 1139, 109+19*n, 1162, 125+17*n, 1189+22*rand(k+9), 151+19*rand(k+12)+10*sin(9*r.t+float64(i))), .75, wire.mul(.29+.19*n), 0)
	}
}

type stride struct{ x, y, angle, kneeX, kneeY, elbowX, elbowY float64 }

func (a stride) combine(b stride, k float64) stride {
	return stride{a.x + b.x*k, a.y + b.y*k, a.angle + b.angle*k, a.kneeX + b.kneeX*k, a.kneeY + b.kneeY*k, a.elbowX + b.elbowX*k, a.elbowY + b.elbowY*k}
}
func gaitInterp(v []stride, u float64) stride {
	k := min(len(v)-2, max(0, int(u)))
	f := clamp(u - float64(k))
	g := 1 - f
	var a stride
	return a.combine(v[k], g*g*(1+2*f)).combine(v[k+1], f*f*(3-2*f)).combine(v[k+1].combine(v[max(0, k-1)], -1), .5*g*g*f).combine(v[min(len(v)-1, k+2)].combine(v[k], -1), -.5*g*f*f)
}
func phase(t float64) float64 {
	x := clamp((t - 2.55) / .9)
	return .20 + 1.66*t + .283*(.9*(x*x*x-.5*sq(sq(x)))+max(0, t-3.45))
}
func phaseTime(p float64) float64 {
	t := (p - .2) / 1.74
	for j := 0; j < 6; j++ {
		t += (p - phase(t)) / 1.83
	}
	return t
}
func strideWorld(p float64) float64 {
	x := clamp((p - 4.48) / 1.6)
	return p*1320 + 230*(1.6*(x*x*x-.5*sq(sq(x)))+max(0, p-6.08))
}
func legInfo(i int, p float64) (hor, off, span, land, ground float64) {
	g := smooth(4.48, 6.08, p)
	switch i {
	case 0:
		return 542, .00, .211, 88 + 32*g, 681
	case 1:
		return 934, .365, .214, 76 + 20*g, 681
	case 2:
		return 542, .141, .216, 175 + 33*g, 696
	default:
		return 934, .528, .219, 163 + 32*g, 696
	}
}
func (r *runner) stance(i int) (P, P, P, P, float64) {
	x, off, d, _, ground := legInfo(i, r.q)
	q := mod(r.q-off, 1)
	hind := i%2 == 0
	_, _, _, land, _ := legInfo(i, r.q-q)
	_, _, _, next, _ := legInfo(i, r.q-q+1)
	end := land + strideWorld(r.q-q) - strideWorld(r.q-q+d)
	var a, b stride
	var keys []stride
	if hind {
		a = stride{land, ground, 0, land - 82, 550, 110 + land*.15, 445}
		b = stride{end, ground, 0, end + 48, 545, 75 + end*.32, 461}
		keys = []stride{b, {end - 106, ground - 60, 1.05, end + 14, 520, 6, 444}, {end - 113, ground - 130, 1.48, end + 21, 494, -2, 447}, {end - 54, ground - 144, 1.66, end + 82, 468, 31, 440}, {-90, ground - 117, 1.34, -35, 485, 71, 446}, {40, ground - 87, .98, 8, 509, 114, 433}, {next - 10, ground - 58, .51, 56, 538, 138, 433}, {next + 55, ground - 33, -.07, next - 53, 548, 143, 434}, {next, ground, 0, next - 82, 550, 110 + next*.15, 445}}
	} else {
		a = stride{land, ground, 0, land*.57 - 35, 552, land*.25 - 75, 454}
		b = stride{end, ground, 0, end*.63 - 27, 538, end*.22 - 73, 447}
		keys = []stride{b, {end - 70, ground - 68, 1.06, end*.61 - 36, 507, -114, 449}, {end - 27, ground - 143, 1.64, -73, 498, -104, 438}, {-131, ground - 164, 1.94, 5, 500, -89, 443}, {-23, ground - 165, 1.68, 86, 484, -31, 439}, {92, ground - 147, 1.15, 123, 463, 1, 430}, {next + 69, ground - 117, .42, 126, 474, 12, 427}, {next + 83, ground - 61, -.12, next * .66, 512, 0, 440}, {next, ground, 0, next*.57 - 35, 552, next*.25 - 75, 454}}
	}
	s := a
	if q <= d {
		f := q / d
		s = a.combine(b.combine(a, -1), f)
		s.x = land + strideWorld(r.q-q) - strideWorld(r.q)
		s.kneeY += 13 * sin(pi*f)
		s.elbowY += 8 * sin(pi*f)
	} else {
		s = gaitInterp(keys, 8*(q-d)/(1-d))
	}
	knee := V(x+s.kneeX, s.kneeY+.33*r.lift+.4*(x-750)*r.pitch)
	elbow := V(x+s.elbowX, s.elbowY+.74*(r.lift+(x-750)*r.pitch))
	root := r.point(x, 376)
	if hind {
		root = r.point(x, 333)
	}
	return root, elbow, knee, V(x+s.x, s.y), s.angle
}
func (r *runner) tendon(a, b P, w1, w2, bow float64, n int, energy float64) {
	d := b.sub(a)
	u := d.unit().perp()
	curve := func(k float64) Curve {
		return Curve{a.add(u.mul(w1 * k * .78)), a.add(d.mul(.27)).add(u.mul(w1*k + bow)), a.add(d.mul(.72)).add(u.mul(w2*k + bow)), b.add(u.mul(w2 * k * .8))}
	}
	r.cord(curve(-1), curve(1), n, energy, .77)
	r.cord(curve(-.93), curve(-.45), max(3, n/4), energy*.86, 0)
}
func (r *runner) leg(i int) {
	root, arm, knee, hoof, tilt := r.stance(i)
	if i < 2 {
		r.gain = .56
	} else {
		r.gain = 1
	}
	shift := func(x, y float64) P { return hoof.add(V(x, y).rot(tilt)) }
	ankle := shift(-20, -50)
	if i%2 == 0 {
		// The stifle folds into the flank. Each group flows right through
		// the bend instead of terminating in a rigid cross-section.
		hip := root.add(V(-18, -49))
		cap := arm.add(V(13, -27))
		r.cord(Curve{hip, root.add(V(-112, -54)), root.add(V(-122, 63)), arm.add(V(-81, 24))}, Curve{hip, root.add(V(81, -63)), cap.add(V(48, -7)), arm.add(V(4, 17))}, 41, .85, .92)
		heel := knee.add(V(-17, -2))
		r.cord(Curve{root.add(V(-34, -58)), root.add(V(-104, -11)), root.add(V(-136, 75)), heel}, Curve{root.add(V(-30, -61)), root.add(V(102, 18)), arm.add(V(10, 24)), knee.add(V(13, 4))}, 52, .99, .71)
		r.cord(Curve{root.add(V(3, -47)), root.add(V(114, -22)), arm.add(V(82, -36)), knee.add(V(14, 2))}, Curve{root.add(V(-9, -43)), root.add(V(14, 15)), arm.add(V(44, -7)), knee.add(V(-5, 3))}, 29, 1.13, .67)
		r.cord(Curve{root.add(V(-44, -34)), root.add(V(-130, 10)), root.add(V(-76, 63)), heel}, Curve{root.add(V(-47, -33)), root.add(V(-60, -15)), root.add(V(-77, 47)), knee}, 16, 1.14, .27)
		r.cord(Curve{root.add(V(-1, -57)), root.add(V(64, -76)), cap.add(V(25, -51)), cap}, Curve{root.add(V(-3, -47)), root.add(V(-32, -1)), arm.add(V(-23, -22)), cap}, 17, .89, .35)
	} else {
		r.cord(Curve{root.add(V(30, -36)), root.add(V(61, 0)), arm.add(V(28, 9)), knee.add(V(12, -1))}, Curve{root.add(V(-12, -13)), root.add(V(-78, -39)), arm.add(V(-62, 27)), knee.add(V(-15, 3))}, 32, 1.04, .77)
		r.cord(Curve{root.add(V(-28, -67)), root.add(V(32, 5)), arm.add(V(-27, 0)), knee.add(V(1, 1))}, Curve{root.add(V(-28, -62)), root.add(V(-15, -21)), arm.add(V(-83, 27)), knee.add(V(-15, 1))}, 24, 1.11, .66)
		r.cord(Curve{root.add(V(21, -8)), root.add(V(56, 57)), arm.add(V(18, -9)), knee.add(V(20, 4))}, Curve{root.add(V(17, -8)), root.add(V(38, 38)), arm.add(V(-29, 4)), knee.add(V(7, 4))}, 14, .98, .31)
	}
	r.tendon(knee, ankle, 13, 10, 1, 16, 1.14)
	r.tendon(ankle, shift(-4, -9), 12, 9, 1.3, 13, 1.05)
	for _, p := range []P{knee, ankle} {
		r.glow(p, 24, 25, penny.mul(.34*r.gain))
		r.glow(p, 7, 7, solar.mul(.53*r.gain))
	}
	r.cord(Curve{shift(-18, -4), shift(-21, -18), shift(-14, -25), shift(2, -24)}, Curve{shift(22, -2), shift(15, -13), shift(11, -23), shift(2, -24)}, 17, 1.09, .9)
	r.bez(Curve{shift(-17, -8), shift(-12, -12), shift(4, -8), shift(18, -8)}, 1, wire.mul(r.gain*.73), 0)
	r.emit(shift(-18, -3), shift(21, -2), 1.7, solar.mul(r.gain))
	r.gain = 1
}
func (r *runner) sparks() {
	for i := 0; i < 4; i++ {
		x, off, d, _, y := legInfo(i, r.q)
		phase0 := math.Floor(r.q-off) + off
		for j := 0; j < 115; j++ {
			k := int(phase0+8)*7213 + i*3701 + j*1757
			from := phase0 + d*sq(hash(k+3))
			dt := r.t - phaseTime(from)
			if dt < 0 || dt > .51 {
				continue
			}
			_, _, _, land, _ := legInfo(i, phase0)
			vx := -680*hash(k+6) + 233
			vy := -109 - 746*sq(hash(k+2))
			p := V(x+land+strideWorld(phase0)-strideWorld(r.q)+vx*dt+rand(k+9)*23, y-3+vy*dt+1440*dt*dt)
			if p.y > y {
				continue
			}
			spark := blend(penny, solar, hash(k+21)).mul((.31 + 1.05*hash(k+44)) * smooth(.47, .01, dt))
			r.emit(p, p.add(V(2+hash(k+5)*6, (vy+2880*dt)*-.007)), .52+hash(k+30)*1.33, spark)
			if j%5 == 0 {
				r.glow(p, 17, 7, spark.mul(.22))
			}
		}
	}
}
func (r *runner) sky() {
	s := r.s
	for j := 0; j < r.h; j++ {
		y := (float64(j) + .5) / s
		base := blend(hex(0x020613), hex(0x194655), sq(y/720))
		if y > 563 {
			base = blend(hex(0x173443), hex(0x040811), smooth(560, 846, y))
		}
		for i := 0; i < r.w; i++ {
			x := (float64(i) + .5) / s
			v := .95 - .25*sq((x-800)/800) + .047*noise2(x*.004+r.t*.2, y*.019)
			r.p[j*r.w+i] = base.mul(v).pix()
		}
	}
	for i := 0; i < 746; i++ {
		k := i*235 + 36
		v := hash(k + 71)
		p := V(mod(hash(k+5)*1680-r.t*12, -1680)+1640, hash(k)*511)
		r.glow(p, 1+1.26*v, 1+1.26*v, hex(0x73a7b9).mul(sq(sq(v))*.43))
	}
	for z := 0; z < 4; z++ {
		for i := 0; i < r.w; i++ {
			x := (float64(i)+.5)/s + strideWorld(r.q)*[]float64{.011, .026, .057, .111}[z] + float64(z)*1235
			h := 410 + float64(z)*51 + noise(x*.0025)*69 + noise(x*.009)*24 + noise(x*.027)*9 + noise(x*.092)*4
			if z == 3 {
				h = 557 + noise(x*.005)*23 + noise(x*.056)*4
			}
			for j := max(0, int(h*s)); j < min(r.h, int(602*s)); j++ {
				y := (float64(j) + .5) / s
				v := (.72 - .16*float64(z)) + .24*smooth(h, 588, y)
				r.over(j*r.w+i, hex(0x0c293a).mul(v), smooth(h-2, h+3, y), 1)
			}
		}
	}
	r.glow(V(799, 507), 967, 195, R(.025, .069, .088))
	for j := 0; j < 165; j++ {
		k := j * 283
		x := mod(hash(k)*1700-.079*strideWorld(r.q), 1700) - 50
		y := 541 + rand(k+4)*18 + 9*noise((x+.079*strideWorld(r.q))*.006)
		v := hash(k + 3)
		if v > .6 {
			r.glow(V(x, y), 2+3*v, 1.9, penny.mul(.35*v))
			r.glow(V(x, y), 13, 7, penny.mul(.073*v))
		}
	}
}
func (r *runner) water() {
	s := r.s
	for j := r.h - 1; j >= int(677*s); j-- {
		y := (float64(j) + .5) / s
		d := y - 688
		for i := 0; i < r.w; i++ {
			x := (float64(i) + .5) / s
			xx := x + strideWorld(r.q)
			rip := noise2(xx*.014, y*.52) + .58*noise2(xx*.049, y*.86)
			small := noise2(xx*.03, y*1.06)
			reflY := min(678, 688-d*1.15+(.23*abs(d)+3)*rip+small*d*.074)
			col := r.sample((x+(.091*abs(d)+2)*small)*s, reflY*s)
			c := r.p[j*r.w+i].col()
			a := smooth(-11, 8, d)
			ref := col.mul(.58 + .24*small + .12*rip)
			r.p[j*r.w+i] = c.mul(1 + .29*rip + .17*small).add(ref.mul(a)).pix()
		}
	}
	for j := 0; j < 2700; j++ {
		k := j*9351 + 421
		u := hash(k)
		p := V(mod(hash(k+3)*1930-strideWorld(r.q)*(.52+u*.66), 1930)-145, 581+u*325)
		v := hash(k + 21)
		r.emit(p, p.add(V(12+sq(u)*83*v, 0)), .73+sq(u), R(.066, .122, .134).mul(.76*v))
	}
}
func courser(im *Img, t float64) {
	q := phase(t)
	g := smooth(2.55, 3.45, t)
	r := runner{Img: im, t: t, q: q, gear: g, gain: 1, seq: 127, pulse: smooth(2.46, 2.88, t) * smooth(4.01, 3.51, t)}
	r.lift = -21*cos(tau*(q-.921)) - 3*sin(2*tau*q)
	r.pitch = .062 * sin(tau*(q-.283))
	r.nod = 10*sin(tau*(q-.34)) + g*15
	r.reach = 20*g + 6*sin(tau*q)
	r.sway = -5 * sin(tau*q)
	r.sky()
	r.hair(true)
	r.leg(0)
	r.leg(1)
	r.hair(false)
	r.trunk()
	r.leg(2)
	r.leg(3)
	r.head()
	r.sparks()
	r.water()
	im.bloom(3, .42, .22)
	im.bloom(12, .54, .18)
	im.bloom(38, .51, .106)
	for i, q := range im.p {
		p := q.col()
		c := R(p.r, p.g, p.b)
		// A soft shoulder keeps copper distinct from white-hot highlights.
		if c.r > .68 {
			c.r = .68 + .32*sat((c.r-.68)*3.15)
		}
		if c.g > .8 {
			c.g = .8 + .2*sat((c.g-.8)*5)
		}
		if c.b > .85 {
			c.b = .85 + .15*sat((c.b-.85)*6)
		}
		im.p[i] = c.add(gray(.006 * rand(i))).pix()
	}
}
