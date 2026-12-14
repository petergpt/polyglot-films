"""Crystalline spherulites growing between crossed polarising filters."""
from optics import *

def compete(f):
    # Earliest front owns the location. Neighbouring fronts stop at their
    # shared boundary, leaving a narrow seam of disordered material.
    w,h=f.w,f.h
    t0=np.full((h,w),10,F)
    t1=t0.copy()
    phase=np.zeros_like(t0);angle=phase.copy();radius=phase.copy()
    rng=rs(7054)
    sites=[
        (-.244,.037,-.401,.514),(.42,-.061,-.247,.476),(-.775,.348,-.207,.381),
        (.737,-.32,-.177,.424),(-.661,-.304,-.212,.385),(.122,.441,-.11,.423),
        (-.038,-.451,-.016,.517),(.77,.378,.010,.513),(.459,.328,.126,.393),
        (.201,-.237,.147,.352),(-.539,.319,.11,.292),(.783,.036,.169,.431)]
    for i in range(49):
        x,y,ts,rate=rng.uniform((-1.,-.59,.229,.341),(.97,.57,.539,.581)).tolist()
        sites.append((x,y,ts,rate))
    variation=noise(w,h,103,64,35)-.5
    tiny=noise(w,h,721,416,22)-.5
    for j,(x,y,age,rate) in enumerate(sites):
        b=f.box(x,y,rate*(.944-age))
        if b is None:continue
        u,v=f.xy(b,x,y)
        theta=np.arctan2(v,u)
        rho=hypot(u,v)
        ph=rng.uniform(0,92)
        modulation=.022*np.sin(theta*9+ph)+.011*np.sin(47*theta+ph+.32*np.sin(138*rho))
        modulation+=.007*np.sin(127*theta+ph)
        start=age+rho/rate*(1.+modulation)
        winning=start<t0[b]
        t1[b][:]=np.minimum(t1[b],np.maximum(t0[b],start))
        np.minimum(t0[b],start,out=t0[b])
        angle[b][winning]=theta[winning]
        phase[b][winning]=ph
        radius[b][winning]=rho[winning]
    # Fan-like bundles cross the filter at slowly changing optical axes.
    a=angle+.047*np.sin(36*radius+4*angle+phase)+.024*np.cos(21*angle+phase)
    b=np.sin(176*a+1.7*np.sin(8*a+56*radius+phase))
    g=np.sin(247*a+6*phase+2*np.sin(29*radius))
    veins=.56*b+.26*g+.08*np.sin(507*a+4*phase)+.12*tiny
    rings=radius*(9.1+3*np.cos(phase))+.08*np.sin(7*angle+phase)+.027*veins
    band=np.sin(tau*rings)
    quanta=np.floor(9*a+phase)
    # Thickness and orientation are fixed for each deposited crystallite.
    retard=841+375*np.cos(phase*4.14)+47*np.sin(quanta*2.37)+43*band
    retard+=109*np.sin(9*radius+phase)+18*variation+19*veins+9*tiny
    retard+=146*np.sin(3*angle+phase+4*radius)+41*np.sin(8*a+phase)
    orient=a+.076*band+.04*veins+.32*np.cos(phase)+.056*np.sin(quanta*1.74)
    seam=ss(.0,.018,t1-t0)
    tip=ss(.001,.022,radius)
    return t0,retard,orient,veins,seam,tip,rings

def spectrum():
    light=np.linspace(388,751,82,dtype=F)
    thickness=np.arange(2800,dtype=F)[:,None]
    phase=pi*thickness/light
    output=[]
    for center,width in ((632,26),(543,21),(459,19)):
        response=gauss((light-center)/width)
        output.append((np.sin(phase)**2*response).sum(axis=1)/response.sum())
    c=np.stack(output)
    c=(c-c.mean(axis=0))*.91+c.mean(axis=0)
    return np.maximum(0,c)**.69

def frame(f):
    t=f.t
    t0,ret,orientation,veins,seam,tip,rings=f.memo('faces',lambda:compete(f))
    spectra=f.memo('spectrum',spectrum)
    age=t-t0
    # Rotate the analyser while the last narrow channels of melt disappear.
    cross=np.sin(2*orientation-.38-3.07*t)
    trans=.117+.854*(cross*cross)**.43
    texture=.98+.133*veins+.044*np.sin(17*rings)
    # A sensitive-tint plate slips in after contact.
    delta=ret+ss(.536,.986,t)*(162*np.sin(2*orientation-1.81)+127)
    delta+=27*np.cos(14*t-13*t0)*gauss(age*.76)
    p=np.clip(np.abs(delta).astype(np.int32),0,2799)
    crystal=tuple(218*v[p] for v in spectra)
    c=tint(crystal,trans*texture*(.27+.73*seam)*tip)
    veil=1-ss(.002,.048,age)
    rim=gauss((age-.010)*48)*tip
    c=add(c,tint((53,63,47),rim))
    fluid=f.memo('melt',lambda:noise(f.w,f.h,43,26,517))
    glass=add((8,8,16),tint((14,12,23),fluid+.38*np.cos(19*t0-7*t)))
    f.data=ink(c,glass,ss(.001,-.011,age))
    return f.print(.205,1.52,.67,215,.011)
