# Amphitrite, the white pelican.
pearl=surface(shine=.076,gloss=8,edge=.66,wrap=.34,tex=3,amount=.007)
quill=surface(shine=.095,gloss=11,edge=.78,wrap=.27,tex=1,amount=.94)
primary=surface(shine=.21,gloss=32,edge=.58,wrap=.20,tex=1,amount=1.28)
ivory="FBF3E4"
horn=surface(shine=.29,gloss=30,edge=.39,wrap=.19,tex=3,amount=.01)
leather=surface(shine=.09,gloss=12,edge=.58,wrap=.38,tex=3,amount=.012)
eyeGlass=surface(shine=.15,gloss=120,edge=.23,wrap=.3,receive=.25)
skin=surface(shine=.17,gloss=21,edge=.36,wrap=.23,tex=3,amount=.012)
# A vane is an arched double surface wrapped around a curved rachis.
# The two sides meet at a fine edge. 'out' is the local outward normal.
vanes <- function(a,b,mid,width,out,col,mat=quill,roundness=.69,thick=.17,n=17,m=14,ridge=0){
  a=mat3(a);b=mat3(b);mid=mat3(mid)
  k=max(nrow(a),nrow(b),nrow(mid));a=rows(a,k);b=rows(b,k);mid=rows(mid,k)
  out=rows(out,k);col=rows(hex(col),k)
  i=rep(seq_len(k),each=n*m)
  u=rep(seq(.0001,.9999,length.out=n),m)
  v=rep(around(m)*pi2,each=n)
  centre=a[i,]*(1-u)^2+mid[i,]*(2*u*(1-u))+b[i,]*u^2
  axis=unit((mid-a)[i,]*(1-u)+(b-mid)[i,]*u)
  N=unit(cross(out[i,],axis))
  B=unit(cross(axis,N))
  r=rep_len(width,k)[i]*(sin(pi*u)^roundness)*(.78+.49*u)
  ca=cos(v)
  if(ridge>0){
    notch=.73+.123*cos(i*4.68)
    r=r*(1-.137*exp(-((u-notch)/.016)^2)*pmax(0,ca*(-1)^i)^3)
    r=r*(1-.093*exp(-((u-.927)/.017)^2)*pmax(0,-ca*(-1)^i)^4)
  }
  p=centre+N*(r*ca)+B*(r*(thick*sin(v)-.22*ca^2+.048*exp(-(ca/.15)^2)))
  colour=col[i,]*(.832+.184*ease(.04,.67,u)+.032*ease(.79,.992,u))
  grid(n,m,p,colour,mat,cbind(u,v/pi2),2)
  if(ridge>0){
    k0=rep((seq_len(k)-1)*n*m,each=n)+seq_len(n)
    pc=centre[k0,]+B[k0,]*(r[k0]*(thick+.05))
    tube(pc,rep(ridge*(1-seq01(n)^2)+.0003,k),tint(col,"D9AA74",.37)[rep(seq_len(k),each=n),,drop=FALSE],
      horn,ref=B[k0,],n=n,m=6)
  }
}
# IK on the plane of each crank. The middle joint points aft as in a real bird.
foot <- function(phase,side,shift,rise,t){
  P=pedal(phase,side)
  a=phase+(if(side==1)0 else pi)
  hip=c(-.213+shift,1.573+rise,.304*side)
  flex=.071*cos(a-.49)
  # The ball of the foot sits on the platform throughout its orbit.
  local=function(p)add(turn(p,flex),P)
  ankle=local(c(-.150,.137,.009*side))[1,]
  v=ankle-hip
  d=norm(v)
  l=.603;h=.559
  q=(l*l-h*h+d*d)/(2*d)
  knee=hip+q*unit(v)+sqrt(max(0,l*l-q*q))*unit(c(v[2],-v[1],0))
  knee[3]=.334*side
  kn=unit(knee-hip)
  thigh=rbind(hip-kn*.087,hip,mix(hip,knee,.48),mix(hip,knee,.74),mix(hip,knee,.83))
  pipe(thigh,c(.057,.152,.116,.07,.008),"F8E7D1",pearl,c(.032,.129,.102,.061,.007),n=30,m=22)
  l0=mix(hip,knee,.62)
  rods(l0,knee,.047,"DA5822",skin,m=14)
  oval(knee,c(.062,.059,.058),"E76724",skin,n=12,m=18)
  shin=mix(rows(knee,21),rows(ankle,21),seq01(21))
  shin[,2]=shin[,2]+.014*sin(pi*seq01(21))
  tube(shin,.036+.012*(2*seq01(21)-1)^2,tint("D65324","FF942A",seq01(21)),skin,m=15)
  # Raised scales around the lower part of the leg.
  a=seq(.5,.93,length.out=8)
  pp=mix(rows(knee,8),rows(ankle,8),a)
  pp[,2]=pp[,2]+.014*sin(pi*a)
  axis=unit(ankle-knee)
  rods(pp,add(pp,axis*.006),.037+.012*(2*a-1)^2,"E96A29",skin,m=11,bevel=FALSE)
  oval(ankle,c(.056,.055,.053),"F8842A",skin,n=11,m=16)
  pipe(local(rbind(c(-.154,.140,side*.009),c(-.139,.087,0),c(-.041,.061,0),c(.051,.047,0))),
    c(.043,.047,.036,.004),"FF8622",skin,c(.049,.065,.079,.035),n=15,m=12)
  # Four toes, the inner one slightly shorter. Scalloped membranes between them.
  oval(P+Y*.047,c(.096,.016,.069),"E76E22",skin,n=11,m=20)
  toes=c(-.155,-.059,.075,.174)*side
  tips=c(.121,.211,.225,.159)
  num=18;num2=31
  u=rep(seq01(num),num2);f=rep(3*seq01(num2),each=num)
  j=pmin(3,floor(f)+1);k=f-(j-1)
  xx=mix(tips[j],tips[j+1],k)-.049*sin(k*pi)
  zz=mix(toes[j],toes[j+1],k)
  x=mix(-.114,xx,u)
  y=.065-.031*u+.006*sin(pi*u)+.003*cos(f*2*pi)+.011*u^5-.10*zz*u
  z=zz*(.16+.84*u)
  p=local(cbind(x,y,z))
  grid(num,num2,p,tint("FFA22A","E65119",u^.87),leather)
  for(j in 1:4){
    z=toes[j];x=tips[j]
    pp=local(rbind(c(-.122,.081,z*.21),c(-.010,.067,z*.48),c(.8*x,.041-.10*z,z*.91),c(x,.046-.10*z,z),c(x+.018,.037-.10*z,z)))
    pipe(pp,c(.024,.021,.016,.012,.002),"F88121",skin,n=16,m=9)
    rods(pp[4,],pp[5,]+c(.005,-.006,0),.008,"932D24",horn,m=7)
  }
  u=seq(.18,.40,length.out=5)
  a=mix(rows(hip,5),rows(knee,5),u)
  a[,3]=a[,3]+side*.086
  b=add(a,kn*.214);b[,1]=b[,1]+seq(-.074,.071,length.out=5)
  vanes(a,b,add(mix(a,b,.5),Z*side*.043),.042,side*Z,"FBEDDC",n=11,m=10)
}
# Bent, elastic throat and distinct hooked culmen.
bill <- function(face,t,phase,gust){
  n=72;m=37
  u=rep(seq01(n),m);a=rep(seq(0,pi,length.out=m),each=n)
  seam=function(x).061*exp(-7*x)-.032*sin(pi*x)-.007*x
  depth=function(x).207*(1-x)^.49+.023+.018*sin(pi*x)
  slack=.032*sin(2*phase-1.1)+.069*bell(t,3.4,.25)-.036*bell(t,3.95,.27)+.011*cos(phase+.63)
  gap=.012+.058*bell(t,3.29,.21)+.006*(1+sin(phase-.24))
  x=.109+1.352*u
  y=seam(u)
  z=depth(u)
  # Fine dark plane in the mouth, widening in surprise.
  grid(n,2,face(cbind(rep(x[1:n],2),rep(y[1:n]-.008,2),c(-z[1:n],z[1:n]))),"782A24",leather)
  for(s in c(1,-1)){
    grid(n,2,face(cbind(rep(x[1:n],2),c(y[1:n],y[1:n]-gap*(.12+.88*seq01(n))),
      rep(z[1:n]*s,2))),"782517",leather)
  }
  # Pouch expands far below the lower mandible. Fine ribs run lengthwise.
  xx=x-.137*(1-u)^4
  sag=(.316+slack)*sin(pi*u^.66)^.83+.083*(1-u)+.025*(1-u)^3
  folds=.004*cos(26*a+sin(u*5)*1.5)*sin(pi*u)^.3*ease(.18,.43,u)
  yy=y-gap*(.12+.88*u)-sag*(sin(a)^.84)-folds*sin(a)
  zz=(z*(.98+.15*sin(a))+folds)*cos(a)
  col=colorRampAt(c("ED6028","FF8626","FFAA40","F8812F","DC542F"),c(0,.13,.34,.73,1),sin(a))
  col=col*(1-.13*bell(u,.014,.153)+.013*cos(37*a+u*7))
  grid(n,m,face(cbind(xx,yy,zz)),col,leather,cbind(u,a/pi))
  # Mandible ridges and grin.
  for(s in c(-1,1)){
    q=face(cbind(xx[1:n],y[1:n]-gap*(.12+.88*seq01(n))-.004,s*depth(seq01(n))))
    tube(q,.006+.016*(1-seq01(n)),"E67228",horn,m=10)
    tube(face(cbind(x[1:n],y[1:n]+.002,s*(depth(seq01(n))+.004))),
         .003+.008*(1-seq01(n)),"D84419",horn,m=10)
  }
  # Upper bill is flattened, with a shallow ridge down the middle.
  h=.049+.047*(1-u)^2+.023*bell(u,.13,.18)+.021*bell(u,.977,.073)
  yy=y+h*sin(a)^.85+.009*exp(-(cos(a)/.12)^2)-.022*ease(.94,1,u)
  top=colorRampAt(c("FF6C24","FFAA27","FFC850","FFE283"),c(0,.25,.84,1),sin(a))
  top=tint(top,"EF3922",.91*ease(.90,1,u))
  grid(n,m,face(cbind(x,yy,z*cos(a))),top,horn,cbind(u,a/pi))
  q=face(cbind(x[1:n],y[1:n]+h[1:n]+.010-.022*ease(.94,1,seq01(n)),0))
  tube(q,.0035+.006*seq01(n),"FFDF65",horn,m=8)
  # Small incised edges where the golden culmen meets the orbital skin.
  for(s in c(-1,1)){
    u=seq(.09,.28,length.out=24)
    az=.436+.11*sin(seq01(24)*pi)
    h=.049+.047*(1-u)^2+.023*bell(u,.13,.18)
    q=face(cbind(.109+1.352*u,seam(u)+h*sin(az)^.85,s*(depth(u)*cos(az)+.0027)))
    tube(q,.001+.0035*sin(pi*seq01(24)),"E37D1E",horn,m=7)
    # Smile at the gape
    q=face(rbind(c(.189,.013,.282*s),c(.218,-.001,.266*s),c(.243,-.009,.248*s),c(.275,-.009,.225*s),c(.337,-.007,.211*s)))
    pipe(q,c(.001,.008,.011,.012,.007),"D44E23",skin,n=21,m=9)
  }
  pipe(face(rbind(c(1.392,.047,0),c(1.44,.042,0),c(1.468,.013,0),c(1.472,-.036,0),c(1.447,-.065,0))),
       c(.014,.023,.024,.016,.001),"E33D23",horn,c(.021,.043,.034,.024,.001),n=25,m=12)
}
# Eye setup in the local coordinates of the head.
watch <- function(face,s,t,phase,gust){
  E=c(.137,.082,s*.280)
  N=unit(c(.335,.212,s*.935));U=unit(c(.935,0,-s*.335));V=unit(cross(N,U)[1,]*s)
  pos=function(x,y,z){
    n=max(length(x),length(y),length(z))
    face(rows(E,n)+rows(U,n)*x+rows(V,n)*y+rows(N,n)*z)
  }
  bulge=function(x,y).088-3.56*x*x-3.91*y*y
  blink=max(bell(t,.87,.056),bell(t,2.958,.048),bell(t,4.39,.063),bell(t,5.685,.050))
  startle=bell(t,3.32,.28)
  look=c(.015-.035*ease(2.36,2.54,t)*(1-ease(3.51,3.73,t))+.006*cos(phase),
    .001+.013*bell(t,2.59,.44)-.014*bell(t,3.535,.183)+.004*sin(phase))
  iris=.057-.007*startle
  # Overlapping concentric patches conform to the corneal dome.
  disk=function(rx,ry,col,lift=0,dx=0,dy=0,glaze=eyeGlass,n=10,m=48){
    a=rep(around(m)*pi2,each=n);r=rep(seq(.00001,1,length.out=n),m)
    x=dx+rx*r*cos(a);y=dy+ry*r*sin(a)
    p=pos(x,y,bulge(x,y)+lift)
    if(is.character(col)&&length(col)>1)col=colorRampAt(col,seq01(length(col)),r)
    grid(n,m,p,col,glaze,wrap=2)
  }
  disk(.131,.108,c("5BADB2","47AFAB","1F6B79","357B83"),-.030,glaze=skin)
  disk(.111,.099,c("D6853D","FFB22D","FC8424"),-.009,glaze=horn)
  disk(.101,.095,c("19434F","173550"),-.001)
  disk(.093,.090,c("FFFFE4","FFEDC5","FDD199"),.001)
  disk(iris+.006,iris+.006,"343140",.0025,look[1],look[2])
  disk(iris,iris,c("15516A","38B8C1","127A90","235267"),.0035,look[1],look[2])
  disk(.045-startle*.006,.047-startle*.006,c("030C1F","16233C"),.0045,look[1]+.002,look[2]+.001)
  disk(.015,.015,c(1.6,1.47,1.19),.0062,look[1]-.011,look[2]+.023,unlit,n=5,m=23)
  disk(.006,.006,c(.87,1.08,1.33),.0065,look[1]+.024,look[2]-.012,unlit,n=4,m=18)
  # Lid surfaces slide over the eye, covering the iris and highlights together.
  m=45;n=9
  for(sign in c(-1,1)){
    a=rep(seq(.001,pi-.001,length.out=m),each=n);u=rep(seq01(n),m)
    x=(.101+.018*u)*cos(a)
    line=if(sign==1).081+.018*startle else -.071-.021*startle
    y=(mix(mix(line,-.009,blink),sign*.105,u))*sin(a)
    uv=pos(x,y,bulge(x,y)+.013-.010*u^3)
    grid(n,m,uv,tint("236779","7BC4BC",u*.69),skin)
    k=seq(1,n*m,n)
    tube(pos(x[k],y[k],bulge(x[k],y[k])+.015),(.004+.004*sin(a[k]))*(if(sign==1)1 else .65),
      "102944",leather,ref=rows(N,m),m=8)
  }
  # Soft white superciliary feathers.
  u=seq01(33);yy=.069+.065*sin(pi*u)^.76+.019*startle-.012*sin(phase+.3)
  xx=-.21+.312*u
  q=pos(xx,yy,bulge(xx,yy)-.023)
  tube(q,.003+.025*sin(pi*u)^.82,"FFF6DF",pearl,ref=rows(N,33),m=10)
}
pelican <- function(t,phase,v){
  gust=ease(2.97,3.53,t)*(1-ease(4.07,4.87,t))
  rise=.013*sin(2*phase-.3)+.041*bell(t,3.38,.24)-.032*bell(t,3.73,.23)
  shift=.018*sin(phase+.51)+.063*gust
  head=c(.436+.033*sin(phase-.61)-.074*bell(t,3.188,.21)+.086*bell(t,3.61,.25)+.053*ease(4.63,5.28,t),
        2.775+.022*sin(2*phase-.91)+rise+.105*bell(t,3.24,.23)-.120*bell(t,3.62,.22)+.061*ease(4.7,5.15,t),
        .034*cos(phase)-.039*gust)
  nod=-.127+.024*sin(phase+.7)+.047*bell(t,.257,.27)+.118*bell(t,3.251,.151)-.153*bell(t,3.676,.29)+.183*ease(4.62,5.13,t)
  glance=.008*sin(phase)+.094*bell(t,2.77,.39)+.046*gust
  face=function(p)add(turn(p,nod,glance),head)
  for(side in c(-1,1))foot(phase,side,shift,rise,t)
  mantle(phase,head,shift,rise,nod,glance)
  bill(face,t,phase,gust)
  for(s in c(-1,1))watch(face,s,t,phase,gust)
  # Lively swept plume above the nape
  a=seq(-1,1,length.out=9)
  A=face(cbind(.083-.067*abs(a),.273-.057*a^2,.14*a))
  B=face(cbind(-.438+.093*a^2,.18-.067*a^2+.031*cos(phase-.79*a)+(.128+.065*sin(26*t-3*a))*gust,.206*a))
  M=face(cbind(-.21,.431-.09*a^2+.048*gust,.197*a))
  vanes(A,B,M,.045,Y,tint("FFDF9D","FFF6DE",.5+.5*cos(6*a)),thick=.58,n=21,m=12)
  feathers(t,phase,shift,rise,gust)
  ruff(face,t,phase,gust)
}
# Three articulated wing sections with five overlapping feather tracts.
# The two wings pitch differently into the gust; the nearer hand reaches
# toward the camera as the more distant one rises above the back.
wing <- function(t,phase,shift,rise,gust,s){
  near=s==1
  delay=if(near).073 else 0
  start=3.014+delay
  at=function(lag=0)ease(start+lag,3.438+delay+lag,t)*(1-ease(4.01+delay+lag,4.666+delay+lag,t))
  flap=if(near).126*cos((t-3.72)*9.2)-.069 else .066*sin((t-3.41)*10)
  wind=function(i) (.025*sin(34*t-i*4.3)+.013*sin(59*t-i*7.1))*gust
  wiggle=.036*sin(phase+.6)+.065*bell(t,3.07,.107)+.021*gust*sin(t*29)
  body=c(shift,rise,0)
  lead=function(i){
    A=cbind(-.91+1.159*i,2.117-.208*i^4+.084*sin(pi*i)+wiggle*(1-i),s*(.357+.086*sin(pi*i)-.055*i))
    if(near)B=cbind(-1.197+1.448*i,2.556-.62*i+.091*sin(pi2*i)+(1-i)*flap,1.60-1.318*i)
    else B=cbind(-.206+.419*i-.347*sin(pi*i),3.235-1.281*i+.063*sin(pi2*i)+(1-i)*flap,-1.61+1.322*i)
    k=at(.057*(1-i))
    add(mix(A,B,k),body)
  }
  trail=function(i){
    A=cbind(-1.382+.948*i^1.07,2.120-.589*sin(pi*.509*i)+wiggle*(1-i),s*(.293+.183*sin(pi*.65*i)))
    if(near)B=cbind(-1.756+1.329*i,2.107-.525*sin(pi*.58*i)+flap*(1-i),1.77-1.329*i)
    else B=cbind(-1.466+.989*i,2.887-1.175*i,-1.791+1.348*i)
    k=at(.134*(1-i))
    add(mix(A,B,k),body)
  }
  outer=function(i,lag=0){
    A=cbind(-.58+.223*i,2.063-.188*i+wiggle,s*(.39+.023*i))
    if(near)B=cbind(-1.164+.322*i,2.477-.397*i+flap,1.538-.075*i)
    else B=cbind(-.197-.527*i,3.209-.418*i,-1.51+.046*i)
    add(mix(A,B,at(.075+lag)),body)
  }
  tips=function(i){
    A=cbind(-1.785+.638*i^1.35,2.114-.54*i+.016*cos(17*i)+wiggle*1.39,s*(.187+.195*i))
    if(near)B=cbind(-1.869-.486*sin(pi*i*.972)+.124*i,3.017-1.692*i+1.63*flap,2.224+.254*sin(pi*i))
    else B=cbind(.403-2.372*i,3.907+.305*sin(pi*i)-.784*i+flap,-2.23-.244*sin(pi*i))
    k=at(.125+.071*i)
    p=mix(A,B,k)
    # The hand describes an arc rather than travelling through the forearm.
    p[,1]=p[,1]+.046*sin(19*i)*k-sin(pi*k)*(if(near).218 else .739)*(1-.59*i)
    p[,2]=p[,2]+sin(pi*k)*(if(near).132 else .421)*(1-.64*i)
    p[,3]=p[,3]+sin(pi*k)*s*.169
    p[,2]=p[,2]+wind(i)+.045*sin(18*t+i*7)*k+.043*cos(22*i)*k
    add(p,body)
  }
  normal=unit(c(if(near)-.23 else -.08,.14,1))
  # Long separated slate-black primaries and their pale shafts.
  i=seq01(10)
  A=outer(i);B=tips(i)
  M=mix(A,B,.54)
  M[,3]=M[,3]+mix(.159,.105,at(.14))
  M[,2]=M[,2]+mix(.094-.222*i,if(near)-.129+.231*i else .123-.098*i,at(.14))
  col=tint("152036","40526A",.22+.21*sin(18*i))
  vanes(A,B,M,mix(.083+.018*i,.14-.023*i,at(.128)),normal,col,primary,.735,.136,n=39,m=18,ridge=.0026)
  # Primary coverts overlap the roots and separate their black tips.
  i=seq01(11)
  A=outer(i,.011)
  U=tips(i)
  B=mix(A,U,.564-.063*i)
  A[,3]=A[,3]+(if(near).046-.237*(1-i)^2*sin(pi*at(.078)) else .084)
  B[,3]=B[,3]+.19
  M=mix(A,B,.59)
  M[,3]=M[,3]+.070
  M[,2]=M[,2]+.046-.095*i
  vanes(A,B,M,mix(.075,.125,at(.09)),normal,tint("9194A4","CDD6DC",.46+.41*cos(i*5)),roundness=.65,n=22,m=14)
  # A small fan over the wrist seals the joint between the primary and
  # secondary coverts. It becomes more visible as the hand rotates out.
  j=seq01(9)
  k=at(.084)
  A=lead(.108+.242*j)
  B=mix(outer(j),tips(j),.352-.090*j)
  A[,3]=A[,3]-.017+.088*sin(pi*k)
  B[,3]=B[,3]+.276+.044*k
  M=mix(A,B,.54)
  M[,2]=M[,2]+.028-.081*j
  M[,3]=M[,3]+.187+.038*k
  vanes(A,B,M,.062+.041*k,normal,tint("DED8D7","FDF3DE",.35+.4*cos(j*4)),roundness=.61,thick=.156,n=19,m=15)
  # Muscle and continuous skin underneath.
  i=seq01(32)
  q=lead(i);q[,3]=q[,3]-.075
  q[,2]=q[,2]-.065
  rr=.009+.096*(sin(pi*i)^.56)
  tube(q,rr,"ECE3D5",pearl,r2=rr*.87,m=18)
  a=rep(seq01(34),14);b=rep(seq(.02,.799,length.out=14),each=34)
  sheet=mix(lead(a),trail(a),b)
  sheet[,3]=sheet[,3]+(-.023+.071*sin(pi*b))
  grid(34,14,sheet,"E8DFD0",pearl)
  # Rounded leading edge covering the insertions of the lesser coverts.
  i=seq(.007,.998,length.out=42)
  q=mix(lead(i),trail(i),.116)
  q[,3]=q[,3]+.047-.097*i^4
  rr=.006+.094*sin(pi*i)^.52
  tube(q,rr,"F8F3E8",pearl,r2=rr*1.22,m=22)
  # Swept secondaries. Each row is shortened independently, making 
  # the overlap break into scallops from wrist to shoulder.
  for(row in 1:3){
    i=seq01(c(13,11,9)[row])
    i=c(.013,.037,.122)[row]+c(.964,.943,.854)[row]*i
    f=c(1,.702,.413)[row]
    A=lead(i);B=mix(A,trail(i),f)
    A[,3]=A[,3]+c(.002,.008,-.066)[row]
    B[,3]=B[,3]+(c(.044,.191,.267)[row]+.011*sin(29*i))
    B[,2]=B[,2]-.013*cos(27*i+row)+wind(i)*.48
    A[,2]=A[,2]+c(-.023,.011,-.028)[row]
    M=mix(A,B,.50)
    M[,2]=M[,2]+.075-.114*i
    M[,3]=M[,3]+c(.208,.154,.097)[row]
    w=c(.089,.092,.093)[row]*(1+.20*at(.09))
    col=tint(c("BDC5D2","DDDAD8","F0E7DC")[row],"FFF7E2",.39+.2*sin(i*24+row)+.21*i)
    vanes(A,B,M,w,normal,col,roundness=.59,thick=.174,n=20,m=16)
  }
}
feathers <- function(t,phase,shift,rise,gust){
  # The rudder is seen under the dark tips when the wings open.
  a=seq(-1,1,length.out=13)
  A=cbind(-.957+shift,1.955+rise,.21*a)
  B=cbind(-1.638+shift+.198*a^2,2.02+rise+.042*sin(phase+.4)+gust*(.117+.036*cos(31*t+a*8))-.149*a^2,.313*a)
  M=mix(A,B,.5);M[,2]=M[,2]-.067
  vanes(A,B,M,.091,Y,tint("CFCDCE","FFF2D3",.5+.43*cos(9*a)),thick=.21,n=18,m=12)
  for(side in c(-1,1))wing(t,phase,shift,rise,gust,side)
}
# A single changing loft, from the seat to the crown. Curves down the
# breast continue into the neck and finally into the pivoting head.
mantle <- function(phase,head,shift,rise,nod,glance){
  hull=rbind(
    c(1.305,-.379,-.335,.003),
    c(1.317,-.570,-.136,.137),
    c(1.376,-.744,.086,.257),
    c(1.484,-.947,.313,.381),
    c(1.629,-1.141,.472,.457),
    c(1.803,-1.347,.568,.507),
    c(1.942,-1.477,.592,.508),
    c(2.033,-1.301,.568,.471),
    c(2.139,-1.098,.493,.391),
    c(2.213,-.821,.424,.308),
    c(2.257,-.554,.380,.263),
    c(2.278,-.262,.358,.230),
    c(2.315,-.106,.350,.216),
    c(2.379,-.056,.365,.212))
  n=nrow(hull);m=72
  u=rep(around(m)*pi2,each=n)
  x=mix(hull[,2],hull[,3],.5+.5*cos(u))
  z=hull[,4]*sin(u)
  y=rep(hull[,1],m)
  j=ease(2.069,2.437,y)
  P=cbind(x+mix(shift,head[1]-.436,j),y+mix(rise,head[2]-2.775,j)+.028*sin(phase+.37)*ease(-.48,-1.32,x),
     z+j*head[3])
  cap=rbind(c(-.331,-.454,-.014,.222,.043),c(-.277,-.441,.133,.232,.173),
    c(-.226,-.436,.255,.249,.326),c(-.173,-.422,.325,.270,.529),
    c(-.098,-.399,.366,.305,.844))
  a=seq(0,pi/2-.0001,length.out=11)
  cap=rbind(cap,cbind(.332*sin(a),-.384*cos(a),.384*cos(a),.321*cos(a),1))
  nc=nrow(cap)
  u=rep(around(m)*pi2,each=nc)
  Q=add(turn(cbind(mix(cap[,2],cap[,3],.5+.5*cos(u)),rep(cap[,1],m),cap[,4]*sin(u)),nod*cap[,5],glance*cap[,5]),head)
  V=matrix(0,n+nc,m*3)
  V[seq_len(n),]=matrix(P,n,3*m);V[n+seq_len(nc),]=matrix(Q,nc,3*m)
  n2=3*(n+nc-1)+1
  basis=curve(diag(n+nc),n2)
  v=matrix(basis%*%V,n2*m,3)
  col=tint("EDDDDD","FFF9EE",ease(1.40,2.54,v[,2]))
  grid(n2,m,v,col,pearl,cbind(rep(seq01(n2),m),rep(around(m),each=n2)),2)
}
ruff <- function(face,t,phase,gust){
  # Cheek, temple and nape. A little warm colour near the ear.
  for(s in c(-1,1)){
    a=seq01(7)
    A=face(cbind(.042-.126*a^2,.122-.237*a,s*(.242-.057*a)))
    B=face(cbind(-.260-.172*sin(pi*a*.62),.183-.387*a+.014*sin(phase+4*a),s*(.204-.074*a)))
    M=face(cbind(-.076-.174*a,.167-.272*a,s*(.374-.028*a)))
    vanes(A,B,M,.043,Z*s,tint("FFF2D9","FFF9F1",a),roundness=.63,thick=.165,n=15,m=12)
    A=face(cbind(-.151-.119*a,.102-.148*a,s*(.212-.036*a)))
    B=face(cbind(-.437-.075*a+.018*sin(11*a),.109-.323*a+.011*sin(phase*2-4*a)+gust*.039*sin(28*t-a*5),
      s*(.065+.07*a)))
    M=face(cbind(-.329-.059*a,.167-.245*a,s*(.228-.034*a)))
    vanes(A,B,M,.040,Z*s,tint("F5DEBE","FFFDF2",.34+.6*a),roundness=.78,thick=.27,n=17,m=12)
  }
}
