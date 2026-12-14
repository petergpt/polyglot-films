package main

import "math"

var (
	scarlet = rgb(0xea2926)
	wine    = rgb(0xb11120)
	gold    = rgb(0xffc05c)
	steel   = rgb(0xd3dce4)
	black   = rgb(0x29293b)
	spoke   = rgb(0xa9aab1)
	hide    = rgb(0x85351e)
	thread  = rgb(0xf9d799)
)

const (
	wheelR = .695
	hubX   = 1.208
	axleX  = -.151
	axleY  = .695
	crank  = .355
	ratio  = 36. / 20.
)

var (
	drive  = V{axleX, axleY, 0}
	saddle = V{-.568, 1.745, 0}
	sides  = [2]float64{-1, 1}
)

func wheel(x float64) {
	o := V{x, wheelR, 0}
	turn := -travel / wheelR
	// A plump tyre with cream sidewalls, narrow beads and a bright rim.
	torus(o, X, Y, .642, .053, .053, 0, tau, black, rubber, 144, 16)
	torus(o, X, Y, .588, .021, .036, 0, tau, steel, chrome, 144, 10)
	for _, s := range sides {
		torus(o.plus(Z, s*.040), X, Y, .615, .016, .007, 0, tau, rgb(0xf3d9a5), satin, 144, 8)
		torus(o.plus(Z, s*.052), X, Y, .644, .004, .003, 0, tau, rgb(0x555364), rubber, 144, 6)
		torus(o.plus(Z, s*.030), X, Y, .578, .004, .004, 0, tau, gold, brass, 144, 6)
		// The laced spokes have an analytic shutter pass in optics.go.
		p := o.plus(Z, s*.083)
		pipe(p.plus(Z, -.014), p.plus(Z, .014), .086, steel, chrome, 32)
		oval(p, Z.mul(.035), Y.mul(.084), X.mul(.084), steel, chrome, 24)
		torus(p.plus(Z, s*.013), X, Y, .077, .008, .008, 0, tau, gold, brass, 32, 6)
		p = o.plus(Z, s*.154)
		pipe(p, p.plus(Z, s*.017), .042, steel, chrome, 6)
		oval(p.plus(Z, s*.016), Z.mul(.019), X.mul(.035), Y.mul(.035), gold, brass, 12)
	}
	pipe(o.plus(Z, -.13), o.plus(Z, .13), .052, steel, chrome, 24)
	pipe(o.add(polar(.526, turn)), o.add(polar(.576, turn)), .008, black, rubber, 8)
	bead(o.add(polar(.527, turn)), .011, gold, brass, 8)
	// Rolled fenders with a thin fluted brass edge.
	lo, hi := .31*pi, 1.025*pi
	if x < 0 {
		lo, hi = .035*pi, 1.164*pi
	}
	torus(o, X, Y, .751, .021, .089, lo, hi, scarlet, enamel, 88, 16)
	for _, s := range sides {
		torus(o.plus(Z, .077*s), X, Y, .751, .009, .011, lo, hi, gold, brass, 88, 6)
		for _, a := range []float64{.822 * pi, hi - .025} {
			pipe(o.plus(Z, .114*s), o.add(polar(.745, a)).plus(Z, .08*s), .008, steel, chrome, 8)
		}
	}
	if x < 0 {
		p := o.add(polar(.74, 1.073*pi))
		oval(p.plus(X, -.023), X.mul(.052), Y.mul(.065), Z.mul(.054), wine, enamel, 16)
		oval(p.plus(X, -.064), X.mul(.026), Y.mul(.047), Z.mul(.042), rgb(0xff6434), gem, 16)
	}
}
func collar(a, b V, r float64, c V) {
	d := b.sub(a).unit()
	pipe(a, b, r, c, enamel, 16)
	for _, t := range []float64{.124, .852} {
		u := a.to(b, t)
		pipe(u, u.plus(d, .017), r+.0026, gold, brass, 16)
		pipe(u.plus(d, .025), u.plus(d, .03), r+.0028, thread, satin, 16)
	}
}
func roadster() {
	wheel(-hubX)
	wheel(hubX)
	seatTop := V{-.515, 1.582, 0}
	headTop, headLow := V{.77, 1.653, 0}, V{.842, 1.465, 0}
	collar(drive, seatTop, .055, scarlet)
	collar(headLow, headTop, .065, scarlet)
	oval(headLow, X.mul(.071), Y.mul(.054), Z.mul(.154), scarlet, enamel, 32)
	bead(headTop, .068, scarlet, enamel, 24)
	a, b := seatTop.to(drive, .103), headTop.to(headLow, .166)
	topTube := path(a, V{-.114, 1.607, 0}, V{.512, 1.573, 0}, b)
	tube(topTube, .044, .048, scarlet, enamel, 30, 16)
	tube(func(t float64) V { return topTube(t).plus(Z, .044).plus(Y, .006) }, .004, .004, gold, brass, 24, 6)
	tube(path(drive, V{.029, .849, 0}, V{.543, 1.302, 0}, headLow), .063, .054, scarlet, enamel, 24, 20)
	for _, s := range sides {
		rear := V{-hubX, wheelR, .122 * s}
		front := V{hubX, wheelR, .123 * s}
		pipe(rear, seatTop.plus(Z, .033*s).plus(Y, -.093), .029, scarlet, enamel, 12)
		pipe(rear, drive.plus(Z, .104*s), .031, wine, enamel, 12)
		oval(rear, Z.mul(.031), Y.mul(.077), X.mul(.072), scarlet, enamel, 16)
		tube(path(headLow.plus(Z, .094*s), V{.944, 1.442, s * .208}, V{1.018, .693, s * .134}, front), .044, .027, scarlet, enamel, 24, 14)
		oval(front, Z.mul(.027), Y.mul(.067), X.mul(.063), scarlet, enamel, 16)
	}
	pipe(seatTop.plus(Y, -.06), seatTop.plus(Y, .028), .066, wine, enamel, 18)
	pipe(seatTop.plus(Y, .024), saddle.plus(Y, -.046), .044, steel, chrome, 16)
	for _, s := range sides {
		tube(func(t float64) V {
			return saddle.add(V{-.143 + .039*sn(t*5*tau), -.147 + .096*t, .097*s + .039*cs(t*5*tau)})
		}, .009, .009, steel, chrome, 52, 6)
		pipe(saddle.add(V{-.16, -.139, .104 * s}), saddle.add(V{.103, -.072, .091 * s}), .013, steel, chrome, 8)
	}
	oval(saddle, X.mul(.311), Y.mul(.085), Z.mul(.211), hide, leather, 44)
	torus(saddle.plus(Y, -.011), X.mul(.31), Z.mul(.21), 1, .017, .008, 0, tau, thread, satin, 40, 8)
	for i := -2; i <= 2; i++ {
		a := .5*pi + float64(i)*.41
		bead(saddle.add(V{.305 * cs(a), .019, .21 * sn(a)}), .011, gold, brass, 8)
	}
	// Steering head and curved upright touring bars.
	stem := V{.673, 1.922, 0}
	pipe(headLow.plus(Y, -.029), headTop.plus(Y, .038), .046, steel, chrome, 18)
	pipe(headTop, stem, .033, steel, chrome, 16)
	for _, p := range []V{headLow, headTop} {
		pipe(p.plus(Y, -.022), p.plus(Y, .022), .073, gold, brass, 20)
	}
	center := V{1.031, 1.934, 0}
	tube(path(stem.plus(Y, -.053), V{.681, 1.972, 0}, V{.91, 1.859, 0}, center), .039, .043, steel, chrome, 12, 12)
	bead(center, .063, scarlet, enamel, 20)
	for _, s := range sides {
		p := V{.867, 2.035, .475 * s}
		tube(path(center, V{1.052, 1.948, .342 * s}, V{1.139, 2.043, .435 * s}, p), .026, .025, steel, chrome, 22, 12)
		q := p.add(V{-.227, .005, .047 * s})
		pipe(p, q, .039, hide, leather, 14)
		for i := 0; i <= 8; i++ {
			u := float64(i) / 8
			a, b := p.to(q, u), p.to(q, u+.034)
			if i == 0 || i == 8 {
				pipe(a, b, .043, gold, brass, 12)
			} else {
				pipe(a, b, .040, rgb(0xad5632), leather, 12)
			}
		}
		bead(q, .041, hide, leather, 12)
		tube(path(p, p.add(V{.012, -.117, 0}), q.add(V{.043, -.074, 0}), q.add(V{.02, -.087, 0})), .014, .009, steel, chrome, 10, 8)
		if s > 0 {
			end := caliper(hubX, 1.902, headLow, s)
			tube(path(p, p.add(V{.266, -.117, .03}), V{1.289, 1.777, .17}, end), .007, .007, black, rubber, 26, 8)
		} else {
			end := caliper(-hubX, 1.032, seatTop.to(V{-hubX, wheelR, 0}, .29), s)
			guide := func(u float64) V { return topTube(u).add(V{0, .046, -.033}) }
			tube(path(p, p.add(V{.208, -.25, -.118}), V{1.171, 1.694, -.067}, guide(.879)), .007, .007, black, rubber, 26, 8)
			tube(func(u float64) V { return guide(mix(.879, .085, u)) }, .007, .007, black, rubber, 20, 8)
			for _, u := range []float64{.085, .879} {
				bead(guide(u), .016, gold, brass, 10)
			}
			tube(path(guide(.085), V{-.599, 1.564, -.081}, V{-.716, 1.532, -.121}, end), .007, .007, black, rubber, 16, 8)
		}
	}
	bell := V{1.01, 2.069, .342}
	oval(bell, X.mul(.071), Y.mul(.048), Z.mul(.071), gold, brass, 24)
	torus(bell.plus(Y, -.017), X, Z, .066, .007, .007, 0, tau, black, rubber, 20, 6)
	bead(bell.plus(Y, .051), .012, gold, brass, 8)
	// Headlamp and lens.
	lampAt := V{1.17, 1.606, 0}
	pipe(headTop, lampAt, .022, steel, chrome, 12)
	oval(lampAt, X.mul(.139), Y.mul(.107), Z.mul(.109), wine, enamel, 28)
	torus(lampAt.plus(X, .088), Y, Z, .09, .015, .022, 0, tau, steel, chrome, 26, 8)
	oval(lampAt.plus(X, .099), X.mul(.033), Y.mul(.082), Z.mul(.082), rgb(0xffeda7), satin, 22)
	transmission()
}
func pedal(s float64) V { return drive.add(polar(crank, -phase).mul(s)).plus(Z, .352*s) }
func transmission() {
	// Exact closed tangent loop of 70 links riding a 36/20 tooth pair.
	length := hubX + axleX
	radius := .29
	for i := 0; i < 12; i++ {
		d := radius * (1 - 1/ratio)
		theta := math.Acos(-d / length)
		radius = (2*math.Sqrt(length*length-d*d) + 2*radius*(theta+(pi-theta)/ratio)) * 36 / (70 * tau)
	}
	rearR := radius / ratio
	pitch := radius * tau / 36
	theta := math.Acos((rearR - radius) / length)
	run := length * sn(theta)
	rear := V{-hubX, axleY, .209}
	front := drive.plus(Z, .209)
	f, r := polar(radius, theta), polar(rearR, theta)
	link := func(d float64) V {
		d = math.Mod(d, pitch*70)
		if d < run {
			return rear.add(r).to(front.add(f), d/run)
		}
		d -= run
		if d < 2*radius*theta {
			return front.add(polar(radius, theta-d/radius))
		}
		d -= 2 * radius * theta
		if d < run {
			return front.add(polar(radius, -theta)).to(rear.add(polar(rearR, -theta)), d/run)
		}
		return rear.add(polar(rearR, -theta-(d-run)/rearR))
	}
	torus(front, X, Y, radius-.025, .029, .018, 0, tau, steel, chrome, 72, 8)
	pipe(rear.plus(Z, -.022), rear.plus(Z, .022), rearR, spoke, chrome, 42)
	oval(rear, X.mul(rearR), Y.mul(rearR), Z.mul(.029), black, rubber, 28)
	torus(rear.plus(Z, .025), X, Y, rearR*.67, .012, .008, 0, tau, gold, brass, 32, 8)
	for i := 0; i < 5; i++ {
		a := float64(i)*tau/5 - phase
		cone(front, front.add(polar(radius-.022, a)), .048, .027, steel, chrome, 10)
		bead(front.add(polar(radius-.041, a)).plus(Z, .023), .013, gold, brass, 8)
	}
	for i := 0; i < 70; i++ {
		d := phase*radius + float64(i)*pitch
		a, b := link(d), link(d+pitch)
		c := black
		if i%2 == 0 {
			c = spoke
		}
		pipe(a, b, .015, c, rubber, 6)
		bead(a, .018, c, satin, 8)
		bead(a.plus(Z, .014), .009, gold, brass, 6)
	}
	pipe(drive.plus(Z, -.25), drive.plus(Z, .25), .073, wine, enamel, 24)
	for _, s := range sides {
		hub := drive.plus(Z, s*.252)
		p := pedal(s)
		cone(hub, p.plus(Z, -s*.104), .039, .028, steel, chrome, 12)
		bead(hub, .052, steel, chrome, 20)
		bead(hub.plus(Z, .044*s), .023, gold, brass, 10)
		pipe(p.plus(Z, -.112), p.plus(Z, .112), .019, steel, chrome, 8)
		oval(p, X.mul(.111), Y.mul(.031), Z.mul(.112), black, rubber, 18)
		oval(p.plus(Z, .094), X.mul(.096), Y.mul(.023), Z.mul(.022), steel, chrome, 12)
		oval(p.plus(Z, .111), X.mul(.063), Y.mul(.015), Z.mul(.011), rgb(0xff9d30), satin, 10)
	}
}

// Centre-mounted rim brake, its pads following the tangent of the rim.
func caliper(hub, angle float64, anchor V, cableSide float64) V {
	center := V{hub, wheelR, 0}
	tangent := polar(1, angle+pi/2)
	radial := polar(1, angle)
	boss := center.plus(radial, .796)
	pipe(anchor, boss, .018, steel, chrome, 12)
	bead(boss, .036, wine, enamel, 16)
	for _, s := range sides {
		pad := center.plus(radial, .588).plus(Z, s*.052)
		pivot := center.plus(radial, .703).plus(Z, s*.128)
		oval(pad, tangent.mul(.069), radial.mul(.021), Z.mul(.015), black, rubber, 16)
		tube(path(boss, boss.plus(Z, s*.119), pivot, pad.plus(Z, .023*s)), .017, .011, steel, chrome, 14, 8)
		pipe(pad.plus(Z, .01*s), pad.plus(Z, .047*s), .023, steel, chrome, 12)
		bead(pad.plus(Z, .047*s), .019, gold, brass, 10)
	}
	end := boss.plus(Z, cableSide*.097).plus(Y, .057)
	pipe(boss.plus(Z, .048*cableSide), end, .014, steel, chrome, 10)
	bead(end, .018, gold, brass, 12)
	return end
}
