"""Keep the English subtitle selectable, off by default. FFmpeg enables each single track even with disposition 0."""
import struct,sys
def boxes(f,start,end):
 i=start
 while i+8<=end:
  f.seek(i);n,x=struct.unpack('>I4s',f.read(8))
  assert 8<=n<=end-i
  yield x,i+8,i+n
  i+=n
 assert i==end
def one(f,a,b,name):
 block,=[(p,q) for x,p,q in boxes(f,a,b) if x==name]
 return block
with open(sys.argv[1],'r+b') as f:
 a,b=one(f,0,f.seek(0,2),b'moov')
 tracks=[]
 for key,start,stop in boxes(f,a,b):
  if key!=b'trak':continue
  m,n=one(f,start,stop,b'mdia');h,_=one(f,m,n,b'hdlr')
  f.seek(h+8)
  if f.read(4)==b'sbtl':tracks.append(one(f,start,stop,b'tkhd')[0])
 t,=tracks
 f.seek(t);version,flags=struct.unpack('>HH',f.read(4));assert version==0 and flags in (2,3)
 if flags==3:
  f.seek(t+3);f.write(b'\x02')
 print('Optional subtitle flag',t+3,flags,'to 2')
