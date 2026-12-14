# La Gazelle, a step-over roadster. All lengths are in the same scene units.
radius=.565
wheelX=.93
rear=c(-wheelX,radius,0);front=c(wheelX,radius,0)
crank=c(-.083,.572,0)
seatpost=c(-.34,1.196,0)
seat=c(-.352,1.333,0)
stem=c(.835,1.11,0);steer=c(.758,1.34,0)
gear=24/16
cr=0.163;sr=cr/gear;arm=.224
red="E42532";deepred="AE1327";black="172135";cream="FFF1BF"
enamel=surface(shine=.59,gloss=41,edge=.39,wrap=.11)
chrome=surface(shine=1.40,gloss=33,edge=.34,wrap=.055)
brass=surface(shine=.94,gloss=34,edge=.3,wrap=.08)
rubber=surface(shine=.065,gloss=12,edge=.14,tex=3,amount=.021)
hide=surface(shine=.22,gloss=15,edge=.32,tex=3,amount=.034)
spokeMetal=surface(shine=.72,gloss=17,edge=.15,cast=0,receive=.52)
steel="9FB2C0";gold="E89339";graphite="374054"
pedal <- function(phase,side)crank+c(side*arm*cos(phase),-side*arm*sin(phase),side*.294)
wheel <- function(p,spin,back){
  # Tread, fine beads, ivory walls and polished rolled rim.
  ring(p,radius-.042,.042,"1B2430",rubber,144,18,.046)
  ring(p,.471,.019,steel,chrome,132,12,.033)
  ring(p,.457,.006,"3A4B60",chrome,128,8,.031)
  for(side in c(1,-1)){
    ring(p+Z*side*.032,.510,.018,"F6D79B",hide,128,11,.009)
    ring(p+Z*side*.040,.529,.0038,"A87942",brass,128,6)
    ring(p+Z*side*.031,.487,.0042,"DBA257",chrome,128,7)
    # The two flanges lace in opposite directions.
    a=around(12)*pi2-spin+if(side>0)0 else pi/12
    b=a+rep(c(.41,-.41),6)*side
    P=circle(p+Z*side*.068,.053,b)
    Q=circle(p+Z*side*.013,.457,a)
    rods(P,Q,.00325,"8496A9",spokeMetal,m=6,bevel=FALSE)
    rods(Q,mix(Q,P,.055),.0057,"D9BD81",brass,m=6,bevel=FALSE)
    rods(p+side*Z*.057,p+side*Z*.073,.062,steel,chrome,m=26)
    rods(p+side*Z*.1,p+side*Z*.129,.035,gold,brass,m=6)
    rods(p+side*Z*.125,p+side*Z*.135,.022,steel,chrome,m=12)
  }
  rods(p-Z*.086,p+Z*.086,.039,"859BA9",chrome,m=22)
  # Valve stem on the turning rim
  a=.55-spin
  rods(circle(p,.41,a),circle(p,.467,a),.0072,"283144",rubber)
  rods(circle(p,.422,a),circle(p,.451,a),.0076,gold,brass)
  # Half-round lacquered fender. Its rolled edges catch the light.
  arc=if(back)seq(.36,pi+.2,length.out=85) else seq(.91,pi-.34,length.out=85)
  q=circle(p,.604,arc)
  tube(q,.0175,red,enamel,r2=.071,m=16)
  tube(circle(p+Z*.068,.604,arc),.0054,gold,brass,m=7)
  tube(circle(p+Z*.069,.601,arc),.003,"FFF19F",brass,m=7)
  for(side in c(1,-1)){
    b=if(back)c(2.60,3.17) else c(2.55)
    A=circle(p+Z*.068*side,.596,b)
    rods(p+Z*.081*side,A,.007,"A5A3A4",chrome,m=7)
    oval(A,c(.012,.012,.010),gold,brass,n=7,m=10)
  }
  if(back){
    oval(q[76,]+c(-.016,0,0),c(.027,.044,.048),"920B22",enamel)
    oval(q[76,]+c(-.036,0,0),c(.012,.022,.032),"FF5041",enamel)
  }
}
chain <- function(phase,spin) {
  A=rear+Z*.163;B=crank+Z*.163
  # Exact outer tangent and arc-length motion on the two pitch circles.
  delta=B-A;axis=unit(delta);perp=c(-axis[2],axis[1],0)
  d=norm(delta);phi=acos((sr-cr)/d);len=d*sin(phi)
  c1=len;c2=c1+2*cr*phi;c3=c2+len;total=c3+sr*(pi2-2*phi)
  nodes=function(k){
    k=k%%total
    a=ifelse(k<c1,phi,ifelse(k<c2,phi-(k-c1)/cr,ifelse(k<c3,-phi,-phi-(k-c3)/sr)))
    f=ifelse(k<c1,k/len,ifelse(k<c2,1,ifelse(k<c3,1-(k-c2)/len,0)))
    r=mix(sr,cr,f)
    rows(A,length(f))+rows(axis,length(f))*(d*f+r*cos(a))+rows(perp,length(f))*(r*sin(a))
  }
  ring(A,sr-.009,.014,"434962",chrome,n=64,m=8)
  rods(A-Z*.024,A+Z*.024,.07,"596477",chrome,m=28)
  ring(B,cr-.016,.016,steel,chrome,n=72,m=10)
  ring(B+Z*.013,cr-.025,.005,"FBE49B",brass,n=72,m=7)
  ang=around(5)*pi2-phase
  rods(circle(B,.023,ang),circle(B,.139,ang+.35),.016,"C2A272",chrome,m=9)
  oval(circle(B+Z*.013,.118,ang+.32),c(.011,.011,.006),"EEB459",brass,n=7,m=9)
  for(s in c(1,-1)){
    D=if(s==1)B else A
    r=if(s==1)cr else sr
    a=if(s==1)around(24)*pi2-phase else around(16)*pi2-spin
    rods(circle(D,r-.011,a),circle(D,r+.005,a),.008,"817975",chrome,m=6,bevel=FALSE)
  }
  pitch=total/66
  p=nodes(around(66)*total+phase*cr)
  q=p[c(2:66,1),]
  rods(p,q,.0092,hex(rep(c("414758","7A6855"),33)),chrome,m=7,bevel=FALSE)
  oval(add(p,Z*.008),c(.0074,.0074,.0045),"FFCE78",brass,n=6,m=7)
  rods(crank-Z*.19,crank+Z*.193,.050,deepred,enamel,m=30)
  rods(crank+Z*.185,crank+Z*.209,.039,gold,brass,m=22)
  for(side in c(1,-1)){
    P=pedal(phase,side);q=P;q[3]=side*.208
    rods(crank+side*Z*.207,q,.0205,"DAD0B4",chrome,m=12)
    rods(q-side*Z*.017,q+side*Z*.169,.018,steel,chrome,m=11)
    block(P,c(.096,.024,.096),"495166",chrome)
    block(P+side*Z*.099,c(.078,.012,.003),"FFA626",brass)
    for(x in c(-.072,.072))
      block(P+X*x+Y*.022,c(.018,.009,.091),"232530",rubber)
  }
}
bicycle <- function(spin,phase){
  wheel(rear,spin,TRUE);wheel(front,spin,FALSE)
  for(s in c(-1,1)){
    # Rear stays and slender bowed front fork
    P=rear+s*Z*.095
    rods(P,seatpost+s*Z*.036,.019,deepred,enamel)
    rods(P,crank+s*Z*.055,.021,red,enamel)
    q=front+Z*s*.093
    pipe(rbind(q,q+c(-.051,.110,0),stem+c(-.003,-.15,.076*s),stem),c(.017,.022,.031,.027),red,enamel)
    rods(stem+c(.008,-.05,.047*s),stem+c(.012,-.079,.058*s),.032,gold,brass)
  }
  rods(crank,seatpost,.039,red,enamel,m=20)
  rods(crank,stem,.043,red,enamel,m=22)
  pipe(rbind(seatpost,c(.13,1.155,0),steer-Y*.104),.032,red,enamel)
  rods(stem-Y*.018,steer,.049,red,enamel,m=22)
  for(f in c(.09,.135,.88,.92)){
    rods(mix(crank,stem,f),mix(crank,stem,f+.011),.044,gold,brass,m=18)
  }
  for(f in c(.015,.84,.925)){
    rods(mix(stem,steer,f),mix(stem,steer,f+.052),.054,"FCC465",brass,m=19)
  }
  rods(seatpost-Y*.026,seatpost+Y*.014,.044,"E7A147",brass,m=20)
  rods(seatpost,seat,.028,steel,chrome,m=16)
  for(s in c(-1,1)){
    a=seq(0,6*pi,length.out=34)
    spring=cbind(-.444+.034*cos(a),1.227+.071*a/(6*pi),.085*s+.034*sin(a))
    tube(spring,.006,"6B7681",chrome,ref=Y,m=6)
    rods(c(-.45,1.232,.085*s),c(-.33,1.24,0),.009,steel,chrome)
  }
  pipe(rbind(c(-.615,1.34,0),c(-.539,1.334,0),c(-.363,1.32,0),c(-.16,1.315,0),c(-.070,1.325,0)),
       c(.004,.058,.064,.041,.004),"713120",hide,c(.018,.176,.166,.083,.034),n=31,m=20)
  # Cockpit, bow handlebar, cork grips and tiny brass bell
  pivot=c(.875,1.418,0)
  pipe(rbind(steer-Y*.03,steer+Y*.039,pivot),.026,steel,chrome)
  for(s in c(-1,1)){
    A=pivot+c(-.065,.070,s*.333);B=A+c(-.165,.009,s*.049)
    pipe(rbind(pivot,pivot+c(.019,.017,s*.129),pivot+c(.015,.053,s*.257),A,B),
      .0185,"BAD5DF",chrome,ref=Y,n=33,m=13)
    rods(A,B,.0295,"823F28",hide,m=19)
    for(j in c(0,.145,.295,.445,.595,.745,.895))
      rods(mix(A,B,j),mix(A,B,j+.032),.030,"C2834C",hide,m=12)
    rods(B,B-X*.019,.032,gold,brass,m=14)
    rods(A,A+X*.018,.034,gold,brass,m=14)
    pipe(rbind(A-X*.022,A+c(.046,-.053,0),B+c(.034,-.086,0)),c(.012,.008,.013),steel,chrome,n=15,m=8)
    pipe(rbind(A,pivot+c(.128,-.016,.204*s),pivot+c(.175,-.156,.064*s),stem+c(.028,.032,.009*s)),
       .005,"27364A",rubber,n=26,m=7)
  }
  bell=pivot+c(.018,.104,.211)
  oval(bell,c(.057,.045,.060),"EBA030",brass,n=14,m=21)
  rods(bell+Y*.039,bell+Y*.056,.010,steel,chrome)
  chain(phase,spin)
}
