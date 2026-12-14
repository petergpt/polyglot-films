"""Shared edit decision list with integer frames at 24 Hz."""
from common import *

def profile(path):
    title=json.loads(Path(path).read_text()).get('title','Glasshouse')
    if title=='Relay':
        return dict(title=title,id='relay',file='Relay',note='relay-master',seconds=120,
                    defaultGain=0.0,score=ROOT/'build/Relay.wav',
                    languages=20,credit='Twenty languages perform two bars each. Every instrument and sound was made in code.')
    if title=='Cloudburst':
        return dict(title=title,id='cloudburst',file='Cloudburst',note='cloudburst-master',seconds=80,
                    defaultGain=-1.0,score=ROOT/'build/Cloudburst.wav',
                    languages=14,credit='A journey through water. All sound synthesised in JavaScript.')
    return dict(title='Glasshouse',id='reel',file='Showreel',note='master',seconds=80,
                defaultGain=3.5,score=ROOT/'build/Glasshouse.wav',
                languages=20,credit='An original film in twenty programming languages. Score synthesized in C++.')

def edit(path):
    p=Path(path)
    sheet=json.loads(p.read_text())
    t=0
    cuts=[]
    for i,(k,start,count) in enumerate(sheet['takes']):
        l,n=identify(k)
        assert type(count)==type(start)==int and 0<=start<start+count<=144,(k,start,count)
        cuts.append(dict(key=k,start=start,count=count,frame=t,index=i))
        crop=sheet.get('crops',{}).get(k)
        if crop:
            w,x,y=crop
            assert w%32==0 and 3840<w<=7680 and 0<=x<=w-3840 and 0<=y<=w*9//16-2160
            cuts[-1]['crop']=crop
        t+=count
    work=profile(p)
    assert t==work['seconds']*24,t
    if work['id']=='relay':
        assert all(c['start']==0 and c['count']==144 and 'crop' not in c for c in cuts)
        assert len(cuts)==len(LANGS)==len(set(identify(c['key'])[0] for c in cuts))
    return cuts

def framing(cut):
    """Use a matching window of the HD original for previews and frame checks."""
    if not cut or 'crop' not in cut:return ''
    width,x,y=cut['crop']
    def px(v):return round(v*960/width)*2
    return f'crop={px(3840)}:{px(2160)}:{px(x)}:{px(y)},'

def timeline(cuts):
    for c in cuts:
        k,f,n,t=(c[w] for w in ('key','start','count','frame'))
        print('%5.2f  %3d  %-16s %03d – %03d  %s'%(t/24,n,k,f,f+n-1,details(k)['title']))
    print(len(cuts),'cuts',len(set(identify(c['key'])[0] for c in cuts)),'languages')
    
def probe(filename):
    return json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-show_format','-of','json',str(filename)]))
    
FF=['ffmpeg','-nostdin','-hide_banner','-v','error','-xerror','-threads','1','-filter_threads','1']
COLOR=['-colorspace','bt709','-color_trc','bt709','-color_primaries','bt709','-color_range','tv','-pix_fmt','yuv420p','-x264-params','colorprim=bt709:transfer=bt709:colormatrix=bt709']
def audio_opts(gain, sheet=ROOT/'music/cut.json'):
    work=profile(sheet)
    return ['-map','0:v:0','-map','1:a:0','-c:a','aac','-b:a','320k','-af',f'volume={gain}dB','-ar','48000','-ac','2','-metadata','title='+work['title'],'-metadata','artist=Polyglot','-metadata','comment='+work['credit'],'-movflags','+faststart','-y']
    
if __name__=='__main__':timeline(edit(sys.argv[1] if len(sys.argv)>1 else ROOT/'music/cut.json'))
