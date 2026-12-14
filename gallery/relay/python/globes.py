"""An instrument of struck drops and the sound of dew on a wing."""
import os
import sys
from math import tau, sqrt, sin
try:
    os.nice(12)
except OSError:
    # Some managed shells disallow changing process priority.
    pass
import numpy as np

SR = 48000
START = .75
N = 8 * SR


def ramp(a, b, x):
    z = np.clip((x-a)/(b-a), 0., 1.)
    return z*z*(3.-2.*z)


def curve(t, attack, decay):
    return -np.expm1(-t/attack)*np.exp(-t/decay)


def glide(t, start, end, tau_s):
    """Phase in cycles for an exponentially changing frequency."""
    return end*t - (start-end)*tau_s*np.expm1(-t/tau_s)


def band(rng, n, low, high):
    """A tiny cloud of independent random-phase pressure waves."""
    f = np.fft.rfftfreq(n, 1/SR)
    a = -np.expm1(-(f/low)**2)*np.exp(-(f/high)**2)
    spectrum = rng.normal(size=len(f)) + 1j*rng.normal(size=len(f))
    wave = np.fft.irfft(spectrum*a, n=n)
    return wave / np.sqrt(np.mean(wave*wave))


class Stage:
    def __init__(self, seed):
        self.rng = np.random.default_rng(seed)
        self.audio = np.zeros((N, 2), dtype=np.float64)

    def add(self, at, source, pan):
        start = round(at*SR)
        n = min(len(source), N-start)
        if n <= 0:
            return
        if isinstance(pan, np.ndarray):
            pan = pan[:n]
        self.audio[start:start+n, 0] += source[:n] * np.sqrt(.5-.5*pan)
        self.audio[start:start+n, 1] += source[:n] * np.sqrt(.5+.5*pan)

    def render(self, peak, first):
        y = self.audio
        t = np.arange(N)/SR
        # A DC correction with smooth shoulders leaves the lead-in silent.
        y *= (ramp(0.,.035,t)*ramp(8.,7.71,t))[:, None]
        w = ramp(first,first+.07,t)*ramp(7.89,7.42,t)
        y -= w[:, None]*(y.sum(axis=0)/w.sum())
        y *= peak/np.max(np.abs(y))
        assert np.isfinite(y).all()
        return np.rint(y*32767).astype('<i2').tobytes()


def globe(stage, at, hz, strength, position, wet, sustain):
    """Tap a suspended water globe. A pair of surface waves split in the
    moving meniscus, while the shorter-lived modes sketch out the attack."""
    life = .57*(585./hz)**.46 * sustain
    duration = min(8-at, 10*life)
    t = np.arange(round(duration*SR))/SR
    cap = ramp(duration,duration-.065,t)
    # The drop flattens at the hit, then overshoots the equilibrium pitch.
    cycles = glide(t, hz*(.90-.032*wet), hz, .0068)
    cycles -= hz*(.012+.004*wet)*.031*np.expm1(-t/.031)
    cycles += .047*np.sin(tau*(4.75+1.45*wet)*t)*np.exp(-t/.31)
    cycles += .050*wet*np.sin(tau*glide(t,16.,3.3,.058))*np.exp(-t/.21)
    ringing = curve(t,.013+.004*wet,life)*cap*strength
    tide = np.sin(tau*(4.7+.65*wet)*t + .16)*np.exp(-t/.205)
    ringing *= (1+.152*tide)*(1-.15*ramp(800,1440,hz))
    drift = .092*np.sin(tau*(.79+.21*wet)*t)*np.exp(-t/.65)
    stage.add(at, ringing*np.sin(tau*cycles), position+drift)
    stage.add(at, .30*ringing*np.sin(tau*(cycles*1.0019+.059))*
              curve(t,.025,.81*life), position-.15-drift)
    stage.add(at, .13*ringing*np.sin(tau*(cycles*.9968+.121))*
              np.exp(-t/(life*.68)), position+.22)

    # A moving meniscus modulates the radiating area. Its upper
    # harmonics arrive with slightly different delays at the two ears.
    for mode, level, side in ((2.,.205,.29),(3.,.158,-.32),(4.,.097,.24)):
        loss = 1/(1+(mode*hz/2980)**2)
        phi = cycles*mode + .106*tide + .007*t*mode*hz*.13
        shell = np.sin(tau*(phi+.097*mode))
        shell *= curve(t,.009+.004*wet,life*.85/mode)*cap
        stage.add(at, shell*(strength*level*loss),position+side)

    # Capillary modes of a free sphere, l=3..7. Surface tension raises
    # the higher modes and viscosity damps them much more quickly.
    span = round(min(duration,.88)*SR)
    u = t[:span]
    for l, amount in enumerate((.364, .281, .177, .127, .095), start=3):
        ratio = sqrt(l*(l-1)*(l+2)/8.)
        loss = (2/l)**2.54
        rad = 1/np.sqrt(1+(ratio*hz/2860)**4)
        phase = ratio*cycles[:span] - .077*l
        phase += (.064+.047*wet)*np.sin(tau*glide(u, 30., 8., .015))*np.exp(-u/.057)
        mode = curve(u, .0028, .48*loss*(1-.23*wet))
        mode *= np.sin(tau*phase)*ramp(u[-1],.76*u[-1],u)
        stage.add(at, amount*strength*rad*mode, position+(-1)**l*.12)

    # The small air pocket against the finger flexes just before the
    # fundamental blooms. The diffuse contact is kept close to the strike.
    u = t[:round(.27*SR)]
    plip = np.sin(tau*glide(u, hz*.43, hz*(1.04+.20*wet), .011))
    plip *= curve(u,.00125,.016+.004*wet)
    steam = band(stage.rng,len(u),730,3720)*(curve(u,.0008,.0065)+.17*curve(u,.008,.029))
    thump = np.sin(tau*glide(u,.79*hz,.41*hz,.005))*curve(u,.0011,.019)
    stage.add(at, strength*(.49*plip+.099*steam+.328*thump)*ramp(.27,.235,u),position)
    # The first pressure pulse returns from opposite sides of the globe,
    # breaking into smaller bubbles as the surface recovers.
    for i, elapsed in enumerate((.013,.033,.054,.083)):
        k = (1+.11*wet)*elapsed
        spread = (-1)**i*.24
        base = hz*(.56+.18*i)
        eddy = np.sin(tau*glide(u,.51*base,base*1.38,.009+i*.003))
        eddy += .27*band(stage.rng,len(u),620,3560)
        level = .308*(.64**i)*(.49+wet)*strength
        stage.add(at+k,level*eddy*curve(u,.004,.024)*ramp(.27,.23,u),position+spread)


def music(solo=False):
    stage = Stage(2842)
    if solo:
        globe(stage, .020, 293.664768, 1., 0., .61, 1.05)
        return stage.render(.706, .020)
    # beat, pitch, touch, lateral position, meniscus, sustain
    score = (
        (0.,  'D5', .98, -.32, .45, 1.06),
        (1.5, 'A5', .73, -.19, .79, .76),
        (2.,  'E6', .79, -.11, .48, 1.15),
        (3.5, 'F6', .68, -.012,.83, .68),
        (4.,  'D6', .81,  .12, .28, 1.15),
        (5.5, 'C6', .66,  .22, .65, .80),
        (6.,  'A5', .88,  .34, .50, 1.36),
    )
    semitones = {'D5':5, 'A5':12, 'E6':19, 'F6':20, 'D6':17, 'C6':15}
    for beat, key, *touch in score:
        globe(stage, START+beat*.75, 440*2**(semitones[key]/12), *touch)
    return stage.render(.727, START)


def bridge(stage, frame, r, pan, weight):
    """The entrained air and capillary recoil of a single coalescence."""
    at = START + frame/24
    scale = (r/.064)**1.5
    rng = stage.rng
    # Air squeezed sideways in the last few frames of the approach.
    span = .139*scale
    t = np.arange(round(span*SR))/SR
    draw = band(rng,len(t),395/scale,2550/scale)
    draw *= ramp(0,span,t)**2*ramp(span,span-.012,t)
    stage.add(at-span, .047*weight*draw, pan+.08)
    # A contracting air pocket bends upward, followed by the much lower
    # response of the newly joined volume. Both resonate longer at mass.
    t = np.arange(round(.895*SR))/SR
    u = t/scale
    top = glide(u, 149., 525., .022)+.037*np.sin(tau*11*u)*np.exp(-u/.061)
    low = glide(u, 263., 132., .026)
    pressure = .72*np.sin(tau*top)*curve(u,.0023,.040)
    pressure += .55*np.sin(tau*low)*curve(u,.0031,.086)
    pressure += .22*np.sin(tau*(top*2.061+.11))*curve(u,.0015,.023)
    hiss = band(rng,len(t),540/scale,4120/scale)
    pressure += .102*hiss*curve(u,.0015,.014)
    pressure *= weight*ramp(.89,.73,t)
    stage.add(at, pressure,pan+.087*ramp(0.,.46,t))
    # Snap, rounded shoulder, and the small aftershocks visible in the
    # film. Grains of different size scatter before the liquid settles.
    for j in range(15):
        onset = .001+(.081+.018*scale)*rng.random()**1.8
        k = rng.uniform(850,2820)/scale
        tau_s = rng.uniform(.0018,.007)*scale
        s = np.arange(round(10*tau_s*SR))/SR
        sound = np.sin(tau*glide(s,.56*k,k,.0025))*curve(s,.00044,tau_s)
        stage.add(at+onset, (.046+.051*rng.random())*weight*sound,
                  pan+rng.uniform(-.165,.165))
    for j,delay in enumerate((.068,.181,.326)):
        s = t[:int(.54*SR)]
        start_hz = (262.-36*j)/scale
        sound = np.sin(tau*glide(s, start_hz, start_hz*1.65,.017))
        sound *= curve(s,.003+.001*j,.029+.008*scale)
        sound += .26*band(rng,len(s),140,1100)*curve(s,.004,.022)
        stage.add(at+delay*(.78+.22*scale),weight*.23*(.69**j)*sound,pan+.12*delay)


def world():
    stage = Stage(376)
    rng = stage.rng
    t = np.arange(N)/SR-START
    z = np.clip(t*24/143,0,1)
    move = .3*z+.7*ramp(.06,.96,z)
    x = -.69+1.4*move
    y = -.256+.559*move+.058*np.sin(10*z-1.3)
    phi = -.55+.083*np.sin(4*z)
    # Relative position on the twisting wing. Each scale is covered by
    # much finer grooves. Compute crossings instead of a metronomic roll.
    dx,dy = x-.145+.26*z,y+.033-.06*z
    across = dx*np.cos(phi)+dy*np.sin(phi)
    along = dy*np.cos(phi)-dx*np.sin(phi)
    travel = np.sqrt(np.gradient(across)**2+np.gradient(along)**2)*SR
    speed = np.clip(travel/.405,0,1)*ramp(0,.092,t)*ramp(143/24,5.82,t)
    growth = .106 / (.106**3+.064**3*ramp(42,52,z*143)+.087**3*ramp(81,93,z*143))**(1/3)
    pan = .84*x
    window = ramp(-.55,.32,t)*ramp(6.57,5.89,t)
    # Patches of chitin flex at different times. Their diffuse rustle
    # stays in the image as the central bead travels between them.
    for portion, side in enumerate((-.72,.02,.75)):
        q = z*5.6 + portion*3.71
        a = np.sin(q)+.51*np.sin(1.875*q+side)
        shimmer = .11+.47*(.5+.5*np.cos(3*a))**3
        dry = band(rng,N,610,3020)
        broad = band(rng,N,122,836)
        fine = .6+.4*np.sin(11*a+.9*np.sin(1.8*q))**2
        air = .017*dry*fine+.021*broad
        stage.add(0,window*shimmer*air,side)
    # Fine rolling contact against the moving microscopic ridges.
    tread = (.40+.60*np.sin(19*along+.46*np.sin(33*across))**2)
    roll = band(rng,N,165,843)*.030+band(rng,N,950,2670)*.009
    stage.add(0, roll*tread*window*(.27+speed)/growth,pan)
    pos = np.cumsum(np.abs(np.diff(across)))*74.2
    for j in range(int(pos[-1])):
        p = np.searchsorted(pos,j+rng.uniform(.15,.89))
        rise = t[p]
        gain = (.011+.063*rng.random()**2)*(.36+speed[p])*tread[p]/growth[p]
        hz = rng.uniform(660,1560)*growth[p]
        length = rng.uniform(.0021,.0073)
        s = np.arange(round(.074*SR))/SR
        wave = np.sin(tau*glide(s,hz*.74,hz,.003))*curve(s,.0007,length)
        stage.add(START+rise,gain*wave,pan[p]+rng.uniform(-.074,.074))
    # Deeper spring of the free edges of the scales under the bead.
    rows = np.cumsum(np.abs(np.diff(along)))/.137
    for j in range(int(rows[-1])):
        p = np.searchsorted(rows,j+.61)
        s = np.arange(round(.293*SR))/SR
        hz = rng.uniform(175,293)*growth[p]
        flick = band(rng,len(s),233,2150)*curve(s,.008,.037)
        flick += .57*np.sin(tau*glide(s,hz*1.34,hz,.027))*curve(s,.0028,.039)
        stage.add(START+t[p],.055*flick*ramp(.293,.236,s),pan[p])
    # First contact of each pair, measured on the revised picture.
    bridge(stage,43,.064,-.269,.81)
    bridge(stage,81,.087,.196,1.)
    return stage.render(.751, .18)


if __name__ == '__main__':
    if len(sys.argv) != 2 or sys.argv[1] not in ('music','world','note'):
        sys.exit('usage: ./play music | world | note')
    key = sys.argv[1]
    sys.stdout.buffer.write(world() if key=='world' else music(key=='note'))
