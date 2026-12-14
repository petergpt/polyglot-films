// Copper Air. Physical bronze, mountain wind and the eaves at vespers.
package main

import (
	"math"
	"os"
)

const (
	rate    = 48000
	frames  = 8 * rate
	preroll = .75
	pi      = math.Pi
	tau     = 2 * pi
)

type stereo struct{ left, right float64 }
type tape []stereo

func smooth(a, b, x float64) float64 {
	t := min(1., max(0., (x-a)/(b-a)))
	return t * t * (3 - 2*t)
}
func sq(x float64) float64         { return x * x }
func gauss(x float64) float64      { return math.Exp(-x * x) }
func lerp(a, b, p float64) float64 { return a + (b-a)*p }
func at(seconds float64) int       { return int(math.Round(seconds * rate)) }
func (a *stereo) add(x, pan float64) {
	pan = max(-1., min(1., pan))
	a.left += x * math.Sqrt(1-pan)
	a.right += x * math.Sqrt(1+pan)
}

// Private reproducible noise. Different performers use distinct seeds.
type random uint32

func (r *random) white() float64 {
	x := *r
	x ^= x << 13
	x ^= x >> 17
	x ^= x << 5
	*r = x
	return float64(int32(x)) * (1. / 2147483648.)
}
func (r *random) u() float64 { return .5 + .5*r.white() }

// A first-order loss term, with no state shared between sounds.
type onePole float64

func (s *onePole) take(x, k float64) float64 {
	*s += onePole(k * (x - float64(*s)))
	return float64(*s)
}
func loss(hz float64) float64 { return 1. - math.Exp(-tau*hz/rate) }

// The two poles follow a formant. A zero at DC and another at Nyquist
// keep this a bandpass, with unit gain at the centre frequency.
type band struct{ g, p, q, x1, x2, y1, y2 float64 }

func (b *band) set(hz, Q float64) {
	sn, cs := math.Sincos(tau * hz / rate)
	alpha := sn / (2 * Q)
	b.g = alpha / (1. + alpha)
	b.p = 2 * cs / (1. + alpha)
	b.q = (alpha - 1) / (1. + alpha)
}
func (b *band) take(x float64) float64 {
	y := b.g*(x-b.x2) + b.p*b.y1 + b.q*b.y2
	b.y2, b.y1 = b.y1, y
	b.x2, b.x1 = b.x1, x
	return y
}

func main() {
	if len(os.Args) != 2 {
		os.Exit(2)
	}
	out := make(tape, frames)
	switch os.Args[1] {
	case "music":
		melody(out)
	case "world":
		mountain(out)
	case "note":
		bronze(out, .02, 293.664768, 1., 0., 7.98, 0)
	default:
		os.Exit(2)
	}
	peak := 0.
	var lowL, lowR onePole
	k := loss(13)
	for n, s := range out {
		t := float64(n) / rate
		gain := smooth(0, .008, t) * smooth(8., 7.64, t)
		s.left = (s.left - lowL.take(s.left, k)) * gain
		s.right = (s.right - lowR.take(s.right, k)) * gain
		out[n] = s
		peak = max(peak, math.Abs(s.left), math.Abs(s.right))
	}
	if peak < 1.e-7 || math.IsNaN(peak) || math.IsInf(peak, 0) {
		os.Stderr.WriteString("Invalid audio level\n")
		os.Exit(1)
	}
	gain := .728 * 32767. / peak
	pcm := make([]byte, 4*len(out))
	for n, s := range out {
		a, b := int16(math.Round(s.left*gain)), int16(math.Round(s.right*gain))
		pcm[4*n], pcm[4*n+1] = byte(a), byte(a>>8)
		pcm[4*n+2], pcm[4*n+3] = byte(b), byte(b>>8)
	}
	if _, err := os.Stdout.Write(pcm); err != nil {
		os.Exit(1)
	}
}
