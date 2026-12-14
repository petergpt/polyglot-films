package main

import "math"

// Picture time is measured from frame zero. The two near sections of
// pennants lift offset in time as the gust progresses down their ropes.
func air(t float64) float64 {
	return .19 + .31*gauss((t-.81)/.58) + .22*gauss((t-1.35)/.39) +
		.48*gauss((t-2.87)/.63) + .49*gauss((t-3.49)/.58) + .29*gauss((t-4.98)/.54)
}

func mountain(out tape) {
	wind(out, -.89, .76, .14, 0x316892)
	wind(out, .84, .95, -.12, 0x16357f1)
	wind(out, .04, .75, 0, 0x574ad1)
	cloth(out)
	swifts(out)
	// Give the foreground a little room at the cuts, preserving the last
	// soft movement of the pennants and birds just beyond the picture.
	for n := range out {
		t := float64(n)/rate - preroll
		g := smooth(-.68, .377, t) * smooth(6.72, 5.48, t)
		out[n].left *= g
		out[n].right *= g
	}
}

func wind(out tape, pan, amount, delay float64, seed random) {
	var floor, gorge, tree, silk, cable band
	var patter, whistle onePole
	a := loss(3.82)
	b := loss(.67)
	// Low air off the cliff, turbulent edges of the ropes and the
	// changing narrow formant of wind crossing a tensioned line.
	for n := range out {
		t := float64(n)/rate - preroll - delay
		breath := patter.take(seed.white(), a) * 24.
		bend := whistle.take(seed.white(), b) * 41.
		swell := air(t)
		if n%48 == 0 {
			floor.set(71.+39*swell+10*math.Sin(.98*t+pan), .94)
			gorge.set(179.+146*swell+35*bend, 1.26)
			tree.set(512.+196*swell+87*breath, .84)
			silk.set(1640.+430*swell, 1.12)
			cable.set(388.+207*swell+25*bend+16*math.Sin(3.2*t+pan), 11+12*swell)
		}
		src := seed.white()
		texture := floor.take(src)*1.24 + gorge.take(src)*.56 + tree.take(src)*.174 + silk.take(src)*.041
		edge := cable.take(seed.white()) * .36 * swell * swell
		signal := (texture + edge) * (.36 + swell) * (.94 + .28*breath + .136*bend)
		out[n].add(.42*amount*signal, pan+.08*math.Sin(2.47*t+pan))
	}
}

// The angle used by the pennant drawing. Finding a sharp turn ties the
// little secondary flutters to individual pieces of cloth.
func lift(root int, t float64) float64 {
	q := float64(root)
	return .48 + .31*math.Sin(.34*q+13*t/6) + .21*math.Cos(.07*q+7.66*t/6)
}

func cloth(out tape) {
	rng := random(0x3a326541)
	// Lift at 0.8 and 1.2 seconds, the two largest pulls at frames
	// 67–86, then the fabric falls, billows once more and slips below us.
	for i, p := range [...]struct {
		time, force float64
		root, count int
	}{
		{.087, .38, 12, 3}, {.578, .61, 15, 5}, {1.047, .69, 13, 5}, {1.52, .52, 16, 4},
		{1.987, .26, 18, 2}, {2.47, .83, 19, 6}, {2.898, 1., 17, 7}, {3.315, .89, 20, 6},
		{3.81, .69, 21, 4}, {4.057, .57, 18, 4}, {4.66, .46, 22, 3}, {4.981, .63, 24, 4},
		{5.394, .48, 26, 4}, {5.701, .29, 28, 2},
	} {
		for j := 0; j < p.count; j++ {
			t := p.time + .067*float64(j) + .048*rng.white()
			root := p.root + p.count - j
			force := p.force * (.28 + .72*rng.u()) * (.72 + .38*lift(root, t))
			stereo := -.674 + float64(p.count-j)*.084 + .109*rng.white()
			// The first edge is loose. The second follows with a shorter
			// snap as the fold travels to the free corner.
			span := .078 + .064*rng.u()
			fabric(out, t, span, force, stereo, 1813*i+j*814+4329)
			if rng.u() > .38 {
				fabric(out, t+.37*span, .76*span, .36*force, stereo-.041, 1289*i+j*688+817)
			}
		}
	}
	// Distant pennants flutter across the other side of the two lines.
	for j := 0; j < 71; j++ {
		t := 5.98 * rng.u()
		root := 22 + j%20
		force := (.05 + .21*lift(root, t)) * (.27 + .92*air(t))
		fabric(out, t, .033+.067*rng.u(), force, -.047+.37*rng.white(), 7731*j+923)
	}
}

func fabric(out tape, t, span, force, pan float64, seed int) {
	rng := random(seed)
	start := at(preroll + t)
	var cloth, fold, edge, rope band
	softness := rng.white()
	for i := 0; i < at(span*2.38) && i+start < len(out); i++ {
		a := float64(i) / rate
		u := a / span
		tension := math.Exp(-3.2 * u)
		// A quick change of air pressure excites a broad, slack membrane.
		// A much shorter high band follows the creasing and uncreasing.
		if i%12 == 0 {
			cloth.set((158+254*tension)*(1+.16*softness), 1.21)
			fold.set((615+514*tension)*(1+.29*softness), 1.07)
			edge.set((2340+2060*tension)*(1-.26*softness), 1.19)
			rope.set(157+29*softness+68*tension, 3.16)
		}
		noise := rng.white()
		thrum := rope.take(noise*.59) + cloth.take(noise)*1.03
		crack := edge.take(rng.white())*.28 + fold.take(noise)*.87
		onset := smooth(0, .094+.035*softness, u)
		x := onset * (thrum*math.Exp(-3.09*u) + crack*(.58*math.Exp(-5.4*u)+.24*gauss((u-.31-.07*softness)/.148)))
		out[i+start].add(x*force*1.14, pan)
	}
}

func swifts(out tape) {
	// A few individuals call above the eaves and bank out to the left.
	// The flock rises at ~1.4 s. By frame 108 it has crossed the sun.
	type voice struct{ start, span, hz, sweep, volume, pan float64 }
	flock := [...]voice{
		{1.438, .167, 2860, 748, .44, .039},
		{1.677, .109, 3030, 492, .31, -.021},
		{1.924, .264, 2517, 790, .52, -.169},
		{2.331, .155, 3307, 511, .34, -.166},
		{2.865, .217, 2962, 829, .72, -.337},
		{3.031, .111, 3139, 556, .43, -.356},
		{3.421, .233, 2356, 731, .68, -.438},
		{3.694, .153, 2616, 667, .49, -.527},
		{3.899, .121, 3448, 415, .34, -.28},
		{4.219, .262, 2871, 1060, .79, -.61},
		{4.534, .109, 2968, 657, .39, -.67},
		{4.922, .148, 2480, 833, .58, -.692},
		{5.173, .112, 2670, 624, .33, -.801},
		{5.457, .178, 3088, 802, .36, -.918},
	}
	rng := random(0x2856124)
	for i, v := range flock {
		base := at(preroll + v.start)
		phase := 0.
		var breath band
		var throat onePole
		rough := loss(62.)
		for k := 0; k < at(v.span); k++ {
			a := float64(k) / rate
			u := a / v.span
			jitter := throat.take(rng.white(), rough)
			arch := 1. - sq(1.73*(u-.44-.118*math.Sin(1.83*float64(i))))
			if i%4 == 2 {
				arch = .88 - .65*math.Sin(3.9*u-.27)
			}
			if i%5 == 4 {
				arch += .24 * math.Sin(11*u)
			}
			f := v.hz + v.sweep*(arch-.38*u) + 233*jitter + 39*math.Sin(118.*a+float64(i))
			phase += tau * f / rate
			if k%24 == 0 {
				breath.set(f, 10)
			}
			flit := math.Sin(phase+.38*math.Sin(phase*.5)) + .117*math.Sin(phase*2.01)
			throatNoise := breath.take(rng.white())
			gate := smooth(.0, .19, u) * smooth(1., .64, u) * (.88 + .12*math.Sin(a*173.6))
			call := (flit*.048 + throatNoise*.304) * v.volume * gate
			out[base+k].add(call, v.pan-.047*u)
			// A short reply off the opposing rock face.
			out[base+k+at(.153)].add(.149*call, .396)
		}
	}
	// Two birds catch the gust near the camera. Their wing rhythm follows
	// the projection's 66.3 radians over the six-second shot.
	for j := 0; j < 2; j++ {
		var wing, tip band
		wing.set(438+95*float64(j), 1.57)
		tip.set(1718+302*float64(j), 1.21)
		for k := 0; k < at(6.); k++ {
			t := float64(k) / rate
			ph := 66.3*t/6. + 3.16*float64(j)
			lift := math.Exp(6.7 * (math.Sin(ph) - 1.))
			fall := math.Exp(5.2 * (math.Sin(ph+pi*.83) - 1.))
			flap := .81*wing.take(rng.white()) + .196*tip.take(rng.white())
			gain := .53 * gauss((t-4.373+.29*float64(j))/.81)
			out[at(preroll)+k].add(gain*flap*(lift+.32*fall), -.71+.23*float64(j))
		}
	}
}
