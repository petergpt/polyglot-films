"""Rain on a Butterfly. An optical close-up painted directly in wing coordinates."""
import math
import numpy as np
from PIL import Image, ImageFilter

pi = math.pi
sq = np.square
sin, cos, exp = np.sin, np.cos, np.exp

def sat(x):
    return np.clip(x, 0, 1)

def smooth(x):
    a = sat(x)
    return a*a*(3-2*a)

def travel(t):
    return (238 + 214*t + 3*t*t + 8*math.sin(2*t),
            181 + 100*t + 14*math.sin(2.94*t-.2) + 2*t*t)

def drops(t):
    """The smaller caps initially rest a radius sum ahead along the wing."""
    R = 151.
    x, y = travel(t)
    sx = 1 + .027*math.sin(7*t) + .01*math.sin(4*t)
    angle = .45 + .2*math.sin(t*2)
    passengers = []
    blend = .012
    for hit, small in ((2., 99.), (3.5, 120.)):
        dt = t - hit
        px, py = travel(hit)
        a = .45 if hit == 2 else .51
        previous = 151 if hit == 2 else (151**2.38+99**2.38)**(1/2.38)
        rx = previous * (1 + .027*math.sin(7*hit) + .01*math.sin(4*hit))
        px += math.cos(a)*(rx + small - 1)
        py += math.sin(a)*(rx + small - 1)
        # Pin the stationary drops to the bending substrate up to the collision.
        if dt < 0:
            base = .0027*px-.0019*py
            delta = math.sin(base+2.1*t)-math.sin(base+2.1*hit)
            px -= 13*delta + 7*(math.sin(.0037*py-1.1*t)-math.sin(.0037*py-1.1*hit))
            py -= 27*delta + 7*(math.cos(.003*px+3*t)-math.cos(.003*px+3*hit))
            passengers.append((px, py, small, 1, a))
        else:
            f = float(smooth(dt/.45))
            R = R + f * ((R**2.38 + small**2.38)**(1/2.38)-R)
            sx += (.14*math.sin(17.6*dt)*math.exp(-3.65*dt) -
                   .14*math.sin(34*dt)*math.exp(-6.5*dt))
            x += f * 18 * math.exp(-1.35*dt)
            y += f * 11 * math.exp(-1.35*dt)
            if dt < .45:
                # The throat swells before the smaller lobe loses its identity.
                pull = float(smooth(dt/.49))
                px += pull*(x-px)
                py += pull*(y-py)
                passengers.append((px,py,small*(1-.15*f),1+.11*math.sin(pi*f),a))
                blend = .012 + .47 * math.sin(pi*f)
    return [(x,y,R,sx,angle), *passengers], blend

def trace(t, X, Y):
    """Rounded union of oblate caps. Carry its analytical slope for the lens."""
    lobes, k = drops(t)
    d = ux = uy = rad = None
    for x,y,r,stretch,angle in lobes:
        c,s = math.cos(angle),math.sin(angle)
        u,v = (X-x)/r, (Y-y)/r
        a = (u*c+v*s)/stretch**2
        b = (v*c-u*s)*stretch**2
        nx,ny = a*c-b*s, b*c+a*s
        f = 1 - nx*u - ny*v
        if d is None:
            d, ux, uy, rad = f, nx, ny, r
        else:
            mix = sat(.5 + .5/k * (f-d))
            d = d + mix*(f-d) + k*mix*(1-mix)
            ux = ux + mix*(nx-ux)
            uy = uy + mix*(ny-uy)
            rad = rad + mix*(r-rad)
    return d,ux,uy,rad

def wing(x,y,t,cell,detail):
    """Select the foremost shingle, grow radial ribs and illuminate each facet."""
    # Torsion and bend move the wing and simultaneously tilt its interference colours.
    phase = .0027*x - .0019*y + 2.1*t
    bend = sin(phase)
    bend2 = cos(phase)
    x = x + 13*bend + 7*sin(.0037*y - 1.1*t)
    y = y + 27*bend + .000019*(x-900)**2 + 7*cos(.003*x + 3*t)
    u = (.849*x + .53*y)/125
    v = (.849*y - .53*x)/108
    u += .19*sin(.53*v) + .16*sin(.6*u)
    v += .12*u + .27*sin(.78*u)
    row = np.floor(v - .4).astype('i') + 1
    shadow = np.ones_like(x)
    free = True
    for j in range(4):
        r = row + j
        h = u - .48*(r % 2).astype('f') - .062*sin(v*1.94+u)
        ci = np.rint(h).astype('i')
        seed = cell[(r+16)%48, (ci+6)%32]
        p = h - ci.astype('f') - .064*(seed-.5)
        q = r.astype('f') - v
        # Rounded serrated tips, narrow roots. The tips float over the layer below.
        f = p*(1.84 + .17*q + .12*(seed-.45))
        tips = (.071+.044*seed)*cos((12.+4.7*seed)*f+seed*4) + .031*cos((32+5*seed)*f-1.2)
        z = q + .23 - .28*seed - .32*f**4 + tips
        gap = np.minimum(z, (1-abs(f))*.64)
        inside = (gap >= 0)
        if not j:
            F, Z, C, S = f,z,seed,q
        else:
            F = np.where(free, f, F)
            Z = np.where(free, z, Z)
            C = np.where(free, seed, C)
            S = np.where(free, q, S)
        free = free & ~inside
        if j<3:
            shadow *= np.where(free, .29 + .71*smooth(-gap*2.45), 1)
    # Microscopic corrugations with fine transverse ribs between the longitudinal struts.
    ph = (F*11.7 + C*.92 + S*(.066+F*.3) + .034*sin(v*5+u*7))*6.283
    wave = cos(ph)
    ribs = .68 + .22*wave + .26*sat(sin(ph+.55))**8
    grain = .9+.10*sin(u*85+v*118+2*wave)*sin(v*123-u*59)
    grain -= .32*sat(sin(u*145+v*77)*sin(v*147-u*45))**12
    ribs *= grain
    ribs += .065*cos(2*ph) + .084*sin(v*156+ph*.7)*(.5-.5*wave)
    # The alternating structural colour bands sweep across the curved surface.
    tilt = .39*bend2 + .14*cos(t*2.6 + .7*u) + .64*F + .31*Z
    a = .39 + .54*sin(.52*u - .35*v + 1.78*tilt*.49 + .38*bend)
    a += .28*(C-.5) + .18*cos(1.64*v + .32*u)
    col = sat(a+.1)
    ochre = smooth((a-.74)*3.4)
    blue = 1-smooth((a+.2)*3.2)
    glow = .46 + .62*sat(1-tilt**2)
    rim = exp(-78*np.maximum(Z,0)) + .57*exp(-57*abs(1-abs(F)))
    shine = sat(1-abs(tilt-.4)*3.6)**2 * (.15 + .85*C)
    fleck = sat(1-abs(tilt+.26)*8)**2
    light = (.58 + .65*C) * glow * (.90 + .3*cos(F*3))
    light *= (.72 + .28*sat(1-Z)) * shadow
    mod = ribs*detail + .77*(1-detail)
    spec = ((shine*.63 + .28*fleck) * sat(sin(ph+.58))**5 + .074*shine)*detail
    light *= mod
    rimlight = rim*(.26+.58*C) * (.65+.35*wave) * shadow
    metal = 85*rimlight + 118*spec*shadow
    R = 4 + (9 + 25*blue + 30*col + 291*ochre)*light + .86*metal
    G = 10 + (135 - 78*blue + 110*col - 76*ochre)*light + metal
    B = 21 + (251 - 121*col - 100*ochre)*light + metal*(1-.42*ochre)
    return np.stack([R,G,B],-1)

def lens(t,X,Y,scale):
    """Populate refraction coordinates and shading parameters only near the water."""
    W,H = X.shape[1],Y.shape[0]
    beads,k = drops(t)
    ig = []
    for x,y,r,s,a in beads:
        ig.append((x-r*1.55, x+r*1.62, y-r*1.5, y+r*1.72))
    left = max(0, int(min(p[0] for p in ig)*scale))
    right = min(W,int(max(p[1] for p in ig)*scale))
    upper = max(0,int(min(p[2] for p in ig)*scale))
    lower = min(H,int(max(p[3] for p in ig)*scale))
    box = np.s_[upper:lower,left:right]
    x,y = X[box], Y[box]
    d, nx, ny, r = trace(t,x,y)
    dz = np.sqrt(sat(d)+.021)
    # Positive thickness refracts towards the optical axis.
    f = (.425 + .34*(1-dz))*smooth(d*scale*r*.54)
    X[box] = x - f*nx*r
    Y[box] = y - f*ny*r
    shade, *_ = trace(t,x-.142*r,y-.246*r)
    return box, d, nx, ny, r, shade

def paint_water(tex, d,nx,ny,r,shade,scale):
    depth = np.sqrt(sat(d))
    face = sat(d*scale*r*.45+.5)
    rim = (1-depth)**2
    bright = sat(.55 - .54*ny - .31*nx)
    key = sat(.52 + .46*ny + .39*nx)
    # Contact, penumbra and the small pool of light refracted onto the scales.
    shadow = .39*sat(.75+shade*2.1) + .22*exp(-5.6*abs(d))
    underside = 1 - shadow
    inside = (.84 + .21*depth + .16*key) * (1-.89*exp(-d.clip(0)*6.7))
    caustic = key**5 * exp(-sq((d-.31)*4.7))
    gain = underside + face*(inside-underside)
    gain += caustic * face * .81
    tex *= gain[...,None]
    # Reflected sky, an elongated canopy opening and a harder solar point.
    a = .823*nx-.568*ny
    b = .568*nx+.823*ny
    sky = smooth((-b-.22)*3.1) * (1-.62*depth)
    slit = abs(b+.63+.37*a*a + .019*sin(a*19))
    strip = smooth((.078-slit)*32)*smooth((.55-abs(a))*12)
    bar = exp(-sq((a+.14)*5) - sq((b+.63)*23))
    sun = exp(-sq((a-.265)*32)-sq((b+.51)*44))
    glint = 1.4*sun + strip*(.41+.23*sin(9*a)) + .82*bar
    glint += exp(-sq((a+.46)*24)-sq((b+.47)*16))
    glint += .64*exp(-sq((a+.45)*7)-sq((b-.76+.37*a*a)*42))
    glint += .50*exp(-sq((a+.04)*10) -sq((b+.765)*50))
    edge = exp(-sq((d-.071)*24)) * (.05+bright**5)
    # Oblique glints break up against the upper edge of the surrounding foliage.
    sky *= .83 + .17*cos(21*a+1.4*sin(16*b))*cos(8*b)
    light = sky*.45 + .55*rim*bright + glint*.89 + .89*edge
    light += .29*caustic + .18*key**4*exp(-sq((d-.08)*30))
    light = sat(light)*face
    tex += (np.array([230,250,255],'f') - tex) * light[...,None]
    tex += face[...,None] * (glint+edge)[...,None]*60
    spectrum = sat(1-abs(a-.12))**2*key**5*face
    tex[...,0] += 92*spectrum*exp(-sq((d-.126)*53))
    tex[...,1] += 80*spectrum*exp(-sq((d-.148)*53))
    tex[...,2] += 75*spectrum*exp(-sq((d-.169)*53))

def make(w,h):
    rng = np.random.default_rng(3395)
    cell = rng.random((48,32), dtype=np.float32)
    X = ((np.arange(w,dtype='f')+.5)*(1920/w))[None,:]
    Y = ((np.arange(h,dtype='f')+.5)*(1080/h))[:,None]
    scale = w/1920
    detail = min(1, scale*2.04)
    scatter = []
    for x,y,z in rng.uniform([15,15,0],[1905,1065,1],(113,3)):
        if abs(.48*x + 68-y) > 241:
            scatter.append((x,y,4+z**4*17))
    # Fixed shallow depth of field. Focus runs along the bead's path.
    vignette = 1-.14*((X-931)/980)**2-.16*((Y-555)/555)**2
    defocus = smooth((abs(.48*X+68-Y)-220)/480)
    aperture = Image.fromarray(np.uint8(defocus*231))
    def frame(t):
        x,y = np.broadcast_arrays(X,Y)
        x,y = x.copy(), y.copy()
        params = lens(t,x,y,scale)
        tex = wing(x,y,t,cell,detail)
        paint_water(tex[params[0]], *params[1:], scale)
        # Distant pinned pinpricks of dew.
        for px,py,r in scatter:
            ph = .0027*px-.0019*py+2.1*t
            xx = px - 13*math.sin(ph) - 7*math.sin(.0037*py-1.1*t)
            yy = py - 27*math.sin(ph) - 7*math.cos(.003*px+3*t)
            i = slice(max(0,int((yy-1.52*r)*scale)),max(0,int((yy+1.8*r)*scale)))
            j = slice(max(0,int((xx-1.52*r)*scale)),max(0,int((xx+1.65*r)*scale)))
            nx,ny = (X[:,j]-xx)/r, (Y[i,:]-yy)/r
            d = 1 - nx*nx - ny*ny
            shade = 1 - (nx-.145)**2 - (ny-.24)**2
            paint_water(tex[i,j],d,nx,ny,r,shade,scale)
        tex *= vignette[...,None]
        rgb = Image.fromarray(np.uint8(tex.clip(0,255)))
        return Image.composite(rgb.filter(ImageFilter.GaussianBlur(max(.38,5.7*scale))),rgb,aperture)
    return frame
