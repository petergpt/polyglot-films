#!/usr/bin/env python3
"""Perform the score on the twenty single notes and mix it with the two-bar performances."""
from players import *
from score import arrange
import wave,argparse,functools

# Each line gives the principal player, the action, the ensemble and send to room.
# Music and action are measured separately before applying these relative levels.
balance=[
    (93,41,1.29,.25),(86,28,1.11,.22),(88,19,1.51,.18),(85,29,1.38,.17),
    (85,26,1.33,.24),(82,37,1.31,.17),(83,34,1.22,.18),(94,35,1.31,.23),
    (90,31,1.41,.18),(92,71,1.18,.22),(88,37,1.33,.16),(88,33,1.27,.2),
    (87,28,1.24,.25),(88,24,1.24,.19),(99,36,1.29,.21),(94,38,1.25,.18),
    (86,42,1.28,.21),(110,30,1.13,.18),(92,33,1.21,.23),(111,39,1.24,.25)
]
step=.75
letters={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}
def frequency(name):
    match=re.fullmatch('([A-G])([b#]?)([1-7])',name)
    base,alter,height=match.groups()
    index=12*(int(height)+1)+letters[base]+{'b':-1,'':0,'#':1}[alter]
    return 440*2**((index-69)/12)

def smooth(x):
    x=np.clip(x,0.,1.)
    return x*x*(3-2*x)
def count(t):return int(round(RATE*t))
def timebase(n):return np.arange(n,dtype=np.float32)/RATE
def db(x):return 20.*np.log10(np.maximum(1.e-10,x))
def rms(x):return np.mean(x*x)**.5
def fade(x,on,off):
    before=min(count(on),len(x))
    after=min(count(off),len(x))
    if before:x[:before]*=smooth(np.linspace(0,1,before,dtype=np.float32))[:,None]
    if after:x[-after:]*=smooth(np.linspace(1,0,after,dtype=np.float32))[:,None]
    return x

# Compare busy and sparse passages in 100 ms windows. Smooth the contribution of
# the bottom octave and give the high midrange a little more weight in the meter.
def reference(x,solo=True):
    hop=4800
    n=len(x)//hop
    raw=x[:hop*n].reshape(n,hop,2)
    b=np.sqrt((raw*raw).mean(axis=(1,2)))
    if solo:
        parts=np.argsort(b)[-max(3,round(n*.29)):]
    else:
        parts=np.argsort(b)[-max(1,round(n*.32)):]
    f=np.fft.rfftfreq(hop,1/RATE)
    weighting=f**2/(f**2+59**2)*(1+.54*f**2/(f**2+1670**2))
    spectrum=np.fft.rfft(raw[parts]*np.hanning(hop)[None,:,None],axis=1)
    power=((np.abs(spectrum)*weighting[None,:,None])**2).mean(axis=(1,2))/(hop*.375)
    return max(float(np.sqrt(power.mean())),.42*float(np.sqrt((b[parts]**2).mean())),1.e-6)
def stereo(x,pan,width):
    y=x.mean(axis=1)
    s=(x[:,0]-x[:,1])*(.5*width)
    return np.column_stack(((y+s)*math.sqrt(1-pan),(y-s)*math.sqrt(1+pan))).astype('f4')
@functools.lru_cache(maxsize=4)
def sample(voice):
    z=levels(pcm(voice,'note').read_bytes()).astype(np.float32)
    return z[count(.018):]
def pitch(x,ratio,N):
    # Resample with a 20-tap windowed sinc. Narrow the band for upward shifts.
    # A 1024-phase coefficient table keeps all voices on their own tuning.
    n=min(N,int((len(x)-15)/ratio))
    base=np.arange(-9,11)
    d=base[None,:]-np.arange(1024)[:,None]/1024
    scale=min(.972,.972/ratio)
    table=np.sinc(d*scale)*np.sinc(d/10)*scale
    table=(table/table.sum(axis=1)[:,None]).astype('f4')
    x=np.pad(x,((9,10),(0,0)))
    block=8192
    y=np.zeros((n,2),dtype='f4')
    for i in range(0,n,block):
        j=min(n,i+block)
        units=np.rint(np.arange(i,j)*(ratio*1024)).astype('i8')
        indices=(units>>10)[:,None]+(base[None,:]+9)
        y[i:j]=np.einsum('ij,ijk->ik',table[units&1023],x[indices],optimize=False)
    return y
def arrange_voice(voice,key,length,level,pan):
    ratio=frequency(key)/frequency('D4')
    x=pitch(sample(voice),ratio,count(length))
    x-=x.mean(axis=0)
    fade(x,.003,min(.54,length*.39))
    value=reference(x,False)
    z=min(level*.001/value,.34/max(np.abs(x).max(),.001))
    return stereo(x,pan,.6)*z

# The room starts with a few asymmetric reflections. The diffuse tail loses
# brightness as it decays. All sources in this space are the languages' own sounds.
def chamber(dry):
    B=65536
    window=2*B
    output=np.zeros_like(dry)
    t=timebase(B)
    rng=np.random.default_rng(213771)
    f=np.fft.rfftfreq(window,1/RATE)
    scatter=(1.-1./(1.+(f/170.)**2))*(1./(1.+(f/6100.)**2))
    for i in range(2):
        ir=np.zeros(B)
        for dt,v in ((.021,.69),(.037,.5),(.046,-.39),(.071,.29),(.103,-.26),(.168,.16)):
            ir[count(dt+rng.uniform(-.006,.007))]+=v
        tail=np.exp(-5.12*t)*smooth((t-.049)*13.)*smooth((1.36-t)*8)
        cloud=rng.standard_normal(B)
        dark=np.convolve(cloud,np.ones(8)/2.828,mode='same')
        ir+=tail*.023*(.52*cloud+dark*smooth((t+.071)*1.72))
        kernel=np.fft.rfft(ir,window)*scatter
        for j in range(0,len(dry),B):
            z=dry[j:j+B]
            mono=.81*z[:,i]+.49*z[:,1-i]
            echo=np.fft.irfft(np.fft.rfft(mono,window)*kernel,window)
            size=min(window,len(output)-j)
            output[j:j+size,i]+=echo[:size]
    return output

def limit(x,trim):
    # The playback editions use the same mastering pass. Work in 1 ms cells.
    # Extra space around a fast peak prevents the limiter from changing its shape.
    length=len(x)
    n=length//48
    y=x.reshape(n,48,2)
    av=(y*y).mean(axis=(1,2))
    rmsbar=np.sqrt(np.maximum(0,np.convolve(av,np.hanning(580)/289.5,mode='same')))
    makeup=10**(trim/20.)/.107*min(.165,.116*(.117/max(.02,rms(x)))**.84)
    g=makeup/(1+(rmsbar*makeup/.204)**4)**.132
    peak=np.abs(y).max(axis=(1,2))*g
    for i in range(n-2,-1,-1):peak[i]=max(peak[i],.975*peak[i+1])
    for i in range(1,n):peak[i]=max(peak[i],.993*peak[i-1])
    g=g/(1+(peak/.84)**10)**.087
    positions=np.arange(n)*48+23.5
    for k in range(0,length,RATE):
        b=min(k+RATE,length)
        x[k:b]*=np.interp(np.arange(k,b),positions,g)[:,None]
    # Saturation starts only near the ceiling.
    top=np.maximum(np.abs(x)-.67,0.)
    x+=np.sign(x)*(.172*np.tanh(top/.172)-top)
    del top
    fade(x,.082,1.085)
    assert np.isfinite(x).all() and np.max(abs(x))<.85
    return x
def save(dest,x):
    dest.parent.mkdir(exist_ok=True,parents=True)
    tmp=dest.with_name(f'.{dest.name}.{os.getpid()}')
    rng=np.random.default_rng(3472)
    with wave.open(str(tmp),'wb') as w:
        w.setparams((2,3,RATE,len(x),'NONE','not compressed'))
        for i in range(0,len(x),RATE):
            z=x[i:i+RATE].astype('f8')
            noise=rng.random(z.shape)-rng.random(z.shape)
            bits=np.round(z*8388606+noise).astype('<i4')
            w.writeframesraw(bits.view('u1').reshape(-1,4)[:,:3].tobytes())
    tmp.replace(dest)

def mix(howmany=20,file=None,trim=0.,layer='full'):
    chosen=LANG[:howmany]
    assert all(current(lang) for lang in chosen),'Record each player with relay/players.py first.'
    seconds=howmany*6
    N=seconds*RATE
    bus=np.zeros((N,2),dtype='f4')
    send=np.zeros_like(bus)
    logbook=[]
    samples=[]
    def add(at,x,wet):
        head=count(at)
        begin=max(0,head)
        end=min(N,head+len(x))
        if end<=begin:return
        section=x[begin-head:end-head]
        bus[begin:end]+=section
        if wet:send[begin:end]+=wet*section
    for cue,lang in enumerate(chosen,1):
        start=(cue-1)*6
        lead,world,ensemble,room=balance[cue-1]
        log('Mixing',cue,lang)
        source=read(DOCS/f'{lang}.json')
        take=dict(key=source['film'],instrument=lang,begins=start,
                  stems={key:rec['sha256'] for key,rec in source['stems'].items()})
        for part,level,wet in (('music',lead,room),('world',world,room*.53)):
            if layer not in ('full',part):continue
            x=levels(pcm(lang,part).read_bytes()).astype('f4')
            r=reference(x)
            gain=min(.643/max(.001,abs(x).max()),level*.001/r)
            x*=gain
            take[part]=dict(scale=round(float(gain),5),rmsDB=round(float(db(rms(x))),2))
            add(start-.75,x,wet)
        def note(voice,name,b,d,v,p):
            if layer not in ('full','orchestra') or voice not in chosen:return
            x=arrange_voice(voice,name,d*step,v*ensemble,p)
            add(start+b*step,x,room+.115)
            samples.append([cue,voice,name,b,d,v,p])
        arrange(cue,note)
        logbook.append(take)
    if howmany==20 and layer in ('full','orchestra'):
        assert set(LANG)=={s[1] for s in samples}
    # A dip in the ensemble under the head of the shadow, centred on totality.
    if howmany>=2:
        t=timebase(count(1.9))-.95
        hush=(1-.82*np.exp(-abs(t/.225)**3))[:,None]
        cut=count(8.96)-len(t)//2
        bus[cut:cut+len(t)]*=hush
        send[cut:cut+len(t)]*=hush
    log('Room and mastering',len(samples),'supporting notes')
    bus+=chamber(send)
    del send
    x=limit(bus,trim)
    dest=Path(file) if file else ROOT/'build'/('Relay.wav' if howmany==20 and layer=='full' else f'Relay-{howmany}-{layer}.wav')
    assert not (dest.resolve()==ROOT/'build/Relay.wav' and (howmany!=20 or layer!='full'))
    save(dest,x)
    meta=dict(seconds=seconds,rate=RATE,sampleFrames=N,layer=layer,sha256=digest(dest.read_bytes()),
              peakDB=round(float(db(abs(x).max())),3),rmsDB=round(float(db(rms(x))),3),trim=trim,
              parts=logbook,support=samples,voices=sorted({s[1] for s in samples}))
    for j,t in enumerate(logbook):
        span=x[j*RATE*6:(j+1)*RATE*6]
        t['mixed']=dict(peakDB=round(float(db(abs(span).max())),2),rmsDB=round(float(db(rms(span))),2),
                        referenceDB=round(float(db(reference(span))),2))
    write(dest.with_suffix('.json'),meta)
    log('Wrote',dest,meta['peakDB'],'dB peak',meta['rmsDB'],'dB RMS')
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--first',type=int,choices=range(1,21),default=20)
    p.add_argument('--layer',choices=['full','music','world','orchestra'],default='full')
    p.add_argument('--output',type=Path)
    p.add_argument('--trim',type=float,default=0)
    a=p.parse_args()
    mix(a.first,a.output,a.trim,a.layer)
