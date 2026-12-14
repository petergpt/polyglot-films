package main

var (
	t, phase, travel, pride, startle, duck, headPitch, headYaw float64
	hips, head                                                 V
	neutralHead                                                = V{.481, 3.514, 0}
	neutralBody                                                = V{-.563, 2.284, 0}
)

func locate(sec float64) {
	t = sec
	phase = .715 + tau*(.805*t+.009*sn(2.5*t)-.158*gate(2.985, 4.105, t)+.111*gate(4.31, 5.96, t))
	travel = (phase - .715) * ratio * wheelR
	startle = gate(2.988, 3.308, t) * (1 - gate(3.56, 4.52, t))
	duck = gate(3.031, 3.409, t) * (1 - gate(3.526, 4.382, t))
	pride = gate(4.332, 5.126, t)
	hips = V{.028*cs(phase*2+.53) - .047*duck, .015 + .020*cs(phase*2-.5) + .048*startle, .056*sn(phase+.07) - .081*duck}
	head = V{.052*sn(phase*2-.42) - .097*duck + .034*pride, .035*sn(phase*2-.92) + .018*sn(t*3.6) - .351*duck + .107*pride + .065*bell(t, 3.111, .103), .067*sn(phase+.4) + .068*startle}
	headPitch = .012 + .033*sn(phase*2-1.43) + .024*cs(3*t) - .139*duck + .127*pride + .06*bell(t, 4.811, .302)
	headYaw = .052 + .029*sn(phase) + .134*bell(t, 3.48, .44) + .11*bell(t, .511, .479)
	turn := gate(.16, 2.61, t)
	pull := gate(2.68, 3.55, t) * (1 - gate(4.26, 5.48, t))
	camera(V{.045 + .04*turn - .143*pull, 2.007 + .014*turn + .124*pull + .029*pride, 0}, .506-.455*turn+.070*pull, 7.48+.468*turn+.41*pull, 2.162-.08*turn+.107*pull, 4.68+.029*turn+.337*pull+.098*pride)
}
func bodyPos(p V) V {
	w := gate(2.431, 3.475, p.y)
	tilt := .024*sn(phase) + .027*pride - .125*startle
	q := p.sub(neutralBody).turn(tilt).add(neutralBody).add(hips)
	return q.to(facePos(p.sub(neutralHead)), w)
}
func faceDir(p V) V     { return p.turn(headPitch).yaw(headYaw) }
func facePos(local V) V { return neutralHead.add(head).add(faceDir(local)) }
func frame(sec float64) {
	locate(sec)
	pts = pts[:0]
	faces = faces[:0]
	roadster()
	bird()
	vertexPass()
	coast()
	splash()
	foreground()
	spokes()
	grade()
}
