package main

import "math"

// A set of hand-beaten bowls struck with the same leather-faced mallet.
// The score is in beats from the first picture, 18 frames per beat.
func melody(out tape) {
	type hit struct{ beat, hz, level, position, clear float64 }
	score := [...]hit{
		{0, 293.664768, 1., -.071, 1.56},
		{2, 261.6255653, .83, .087, .85},
		{3, 220., .81, -.108, .89},
		{4, 195.997718, .97, .061, 1.66},
		{6, 174.6141157, .92, -.034, 2.72},
	}
	for j, p := range score {
		bronze(out, preroll+p.beat*.75, p.hz, p.level, p.position, p.clear, j)
	}
}

// The rim bends in pairs of nearly degenerate modes. Small asymmetries in
// the bronze split the two frequencies, causing a slow exchange of energy.
// Higher modes move at inharmonic ratios and lose energy more rapidly.
type mode struct {
	ratio, level, life, split, pair, attack float64
}

var rim = [...]mode{
	{1., .719, 2.07, -.821, .51, .0121},
	{2.712, .307, 1.97, 1.512, .53, .0091},
	{5.0472, .165, 1.27, -2.716, .47, .0068},
	{7.938, .076, .91, 3.36, .45, .0041},
	{11.286, .044, .456, 3.64, .361, .0019},
	{14.891, .029, .302, -4.49, .314, .0016},
	{18.562, .022, .213, 6.16, .275, .0014},
	{22.544, .011, .174, 5.96, .245, .0013},
	{27.273, .0072, .133, -7.51, .221, .0011},
	{31.812, .0038, .081, 8.21, .183, .0009},
	// Coupling into the air and the thick base of the bowl.
	{2.0161, .129, 1.26, 1.031, .36, .0281},
	{.4983, .22, .264, .68, .238, .0091},
}

func bronze(out tape, start, hz, level, pan, mute float64, which int) {
	const reference = 293.664768
	rng := random(0x531ab827 + uint32(which)*709)
	base := at(start)
	force := level * level
	for j, m := range rim {
		h := float64(j)
		// Variation in wall thickness changes the partials from bowl to bowl.
		shape := 1.
		if j != 0 {
			shape += .0037 * rng.white()
		}
		freq := hz * m.ratio * shape
		delta := m.split * (.94 + .14*rng.white()) * math.Sqrt(hz/reference)
		strength := m.level * level * (1. - .046*h*(1.-force))
		life := m.life * math.Pow(reference/hz, .27)
		stop := min(len(out)-base, at(min(mute+1.39, life*10)))
		// Alternating directivity of the two lobes, with modest separation
		// even at the fundamental so the low body stays centred in mono.
		p := pan + rng.white()*(.092+.041*h)
		q := pan - .71*(p-pan) + .136*rng.white()
		phi := rng.white() * .37
		psi := -math.Copysign(2.48-.112*h+.24*rng.white(), delta)
		if j == 0 {
			phi = 0
			psi = 2.648
		}
		pitchArc := .0029 * freq * .042 * tau
		mainLevel, pairLevel := strength, strength*m.pair
		// Opposed antinodes give each pair a different arrival angle.
		// Keep the body close to centre. At the rim the quadrature
		// contribution widens the sound while cancelling in mono.
		width := .04
		if j != 0 && hz*m.ratio > 360 {
			width = .361 * math.Sin(.59+h*2.29)
		}
		for n := 0; n < stop; n++ {
			t := float64(n) / rate
			// The mallet initially loads the rim, which relaxes as the
			// strike recedes. A hand lightly arrests the previous tone.
			swell := 1 - .39*math.Exp(-t/(.204+.018*h))
			if j >= 2 {
				swell = .56 + .44*math.Exp(-t/.232)
			}
			if j > 0 && j < 5 {
				swell = .63 + .26*math.Exp(-t/.054) + .43*gauss((t-.31-.094*h)/.265)
			}
			clear := max(0., t-mute)
			quiet := math.Exp(-t/life - 5.35*clear - 6.3*sq(clear))
			env := smooth(0, m.attack, t) * swell * quiet * smooth(float64(stop), float64(stop)-255, float64(n))
			phase := tau*freq*t + phi + pitchArc*(1-math.Exp(-t/.042))
			d1, c1 := math.Sincos(phase)
			d2, c2 := math.Sincos(phase + tau*delta*t + psi)
			out[base+n].add(mainLevel*env*d1, p)
			out[base+n].add(pairLevel*env*d2, q)
			side := env * width * (mainLevel*c1 - pairLevel*c2)
			out[base+n].left += side
			out[base+n].right -= side
		}
	}
	// Contact and the short, non-pitched rasp as the leather lifts off.
	// The two cavities are excited by the same imperfect pressure pulse.
	var felt, rough, brush, wood band
	felt.set(hz*.59, 1.88)
	wood.set(hz*1.691, 3.24)
	rough.set(1482+240*rng.white(), 1.22)
	brush.set(3940+710*rng.white(), .89)
	for n := 0; n < at(.255); n++ {
		t := float64(n) / rate
		pressure := sq(math.Sin(pi * min(1., t/.0058)))
		grit := rng.white()
		clack := .67*felt.take(pressure) + .41*wood.take(pressure)
		scuff := (.28*rough.take(grit) + .083*brush.take(grit)) * smooth(0, .0014, t) * math.Exp(-t/.014)
		grain := math.Sin(tau*hz*.538*t+1.96*(1.-math.Exp(-t/.05))) * .123 * math.Exp(-t/.041) * smooth(0, .004, t)
		out[base+n].add((clack+scuff+grain)*force*smooth(.25, .15, t), pan)
	}
}
