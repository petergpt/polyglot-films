# Painted distance planes and three-dimensional foreground.
screen <- function(v,x,y,d){
  n=max(length(x),length(y),length(d))
  rows(v$eye,n)+rows(v$dir,n)*d+rows(v$right,n)*(x*d/v$lens)+rows(v$up,n)*(y*d/v$lens)
}
slice <- function(v,x,y0,y1,d,c0,c1){
  n=length(x)
  grid(n,2,rbind(screen(v,x,y0,d),screen(v,x,y1,d)),rbind(rows(hex(c0),n),rows(hex(c1),n)),unlit)
}
set.seed(260)
random <- function(n) matrix(runif(n*6),n,6)
cloudRand=random(150)
glintRand=random(580)
sprayRand=random(1640)
foamRand=random(6600)
stone=surface(shine=.052,gloss=9,edge=.09,wrap=.38,cast=0,tex=2,amount=.024)
chalk=surface(cast=0,shine=.055,gloss=15,edge=.1,wrap=.38,tex=3,amount=.016)
skyPaint=surface(0,cast=0,tex=4,amount=.013)
seaPaint=surface(0,cast=0,tex=3,amount=.029)
hills <- function(v,x0,x1,base,amp,colour,light,d,seed){
  n=191;k=seq01(n)
  x=mix(x0,x1,k)
  y=amp*((1-k)^.72*(.82+.15*cos(k*14+seed)+.095*sin(k*39)+.016*cos(k*136)+.009*sin(k*360)))
  c=rows(hex(colour),n)*(.98+.014*sin(k*42)+.016*cos(k*160))
  slice(v,x,base,base+y,d,light,c)
}
sloop <- function(v,x,y,s){
  # Tiny triangular sail bent in the offshore wind.
  q=function(x0,y0)screen(v,x+x0*s,y+y0*s,31)
  grid(2,2,rbind(q(-.37,.13),q(.09,.13),q(.035,1),q(.058,1)),hex(c("F2B888","FFF3D8","FFE6AB","FFF9E9")),unlit)
  grid(2,2,rbind(q(.14,.13),q(.40,.13),q(.10,.83),q(.105,.83)),hex(c("DD8E72","FED394","FAC189","FFDFAB")),unlit)
  grid(2,2,rbind(q(-.37,.058),q(.43,.058),q(-.27,0),q(.34,0)),hex(c("954E4D","A84C38","393757","253E56")),unlit)
}
vista <- function(t,v,travel){
  n=112;m=84
  u=rep(seq01(n),m);q=rep(seq01(m),each=n)
  x=(u-.5)*1.80;y=(q-.5)*1.01
  hz=-sum(v$dir*Y)*v$lens/sum(v$up*Y)
  sun=-.586+.437*v$pan+.065*v$flight
  sy=hz+.129
  D=sqrt((x-sun)^2+(y-sy)^2)
  sky=colorRampAt(c("FFF6CA","FFD39B","F2B1A0","D397A9","879EC1","629FB9"),
      c(-.02,.058,.174,.252,.366,.461),y-hz)
  glow=.87*exp(-D*5.6)+.41*exp(-(D/.146)^2)
  sky=tint(sky,"FFF6C3",clamp(glow))
  sky=sky+rows(c(.34,.20,.083),length(u))*exp(-D*11)
  grid(n,m,screen(v,x,y,72),sky,skyPaint,cbind(u*.9+v$pan*.23,q*.6))
  layer()
  discs(screen(v,sun,sy,70),"FFFEDD",.047*70/v$lens,alpha=1,soft=.045)
  discs(screen(v,sun,sy,69),c(.26,.18,.089),.152*69/v$lens,alpha=.86,soft=1,additive=1)
  # Feathered ribbons of high cirrus.
  r=cloudRand
  for(i in 1:6){
    x0=c(-.74,-.42,-.13,.35,.74,.82)[i]+.408*v$pan-.012*t
    y0=hz+c(.21,.108,.277,.41,.178,.283)[i]
    ix=(i-1)*25+1:25
    a=r[ix,]
    x=x0+(a[,1]-.5)*.39
    y=y0+(a[,2]-.5)*.039+.015*sin(9*x)
    d=61-i
    discs(screen(v,x,y,d),tint("F7BAC1","FFF3BE",a[,4]*.8),d/v$lens*(.036+.12*a[,3]),
      d/v$lens*(.003+.015*a[,6]),alpha=.06+.165*a[,5],soft=1)
  }
  # Ocean plane. A horizon gradient broken by receding rows of undulations.
  n=276;m=111
  u=rep(seq01(n),m);q=rep(seq01(m),each=n)^1.45
  x=(u-.5)*1.81;y=hz+.0015-.653*q
  range=pmax(.012,hz-y)
  xx=x-.409*v$pan+travel*.115*range
  trough=sin(137*range^.61+3.7*sin(xx*12-range*16)+t*1.9)
  ripple=sin(352*range^.68+3*cos(xx*38-t*2.0)+2.8*sin(xx*25+range*35)+t*2)
  glitter=sin(522*range^.66+2.9*sin(xx*69+range*31)+3.1*sin(xx*37-t*2.7)-t*2.6)
  sea=colorRampAt(c("A3889D","6197A8","448898","187F97","176079","174F6C"),
    c(0,.021,.055,.116,.231,.31),hz-y)
  sea=sea*(.984+.061*trough+.054*ripple+.037*glitter)
  sheen=exp(-((x-sun)/(.155+range*.73))^2)
  sea=tint(sea,"FFD59D",clamp(sheen*(.72-.94*range+.20*ripple+.17*glitter)))
  grid(n,m,screen(v,x,y,46),sea,seaPaint,cbind(xx*.54,range^(.8)*6+t*.025))
  sh=.408*v$pan-.007*t
  hills(v,-1.54+sh,-.417+sh,hz-.002,.110,"A47D91","D29898",42,2)
  hills(v,1.24+sh,.289+sh,hz-.002,.115,"A88098","DE9B92",42,3)
  hills(v,1.18+sh,.487+sh,hz-.012,.101,"796D8A","B98486",41,1)
  hills(v,1.12+sh,.572+sh,hz-.024,.075,"545E7B","986F72",40,3)
  # Honey-coloured cliff village on the receding headland.
  for(j in 1:24){
    x=.602+sh+.015*j
    y=hz-.010+.008*sin(j*2)+.00076*j
    w=.007+.009*cos(j*2)^2
    q=screen(v,x+c(-w,w,-w,w),y+c(-.009,-.009,.006,.006),37)
    grid(2,2,q,tint("95697B","F3B68A",c(.03,.15,.76,.67)),unlit)
  }
  beacon(v,.718+sh,hz+.007)
  sloop(v,.581+sh-.013*t,hz-.054,.043)
  sloop(v,-.815+sh-.009*t,hz-.063,.066)
  layer()
  r=glintRand
  depth=.30*r[,1]^1.39
  x=(r[,2]-.5)*2.53-.235+.426*v$pan-travel*.11*depth
  y=hz-.006-depth+.002*sin(r[,3]*222+t*3)
  a=exp(-((x-sun)/(.144+.58*depth))^2)
  power=(.1+.9*a)*(.24+.76*sin(r[,4]*55+t*2.8)^2)
  discs(screen(v,x,y,30),tint("95D6D2","FFFAC0",a),30/v$lens*(.002+r[,5]^3*(.033+depth*.12)),
     30/v$lens*(.0008+.0031*r[,6]^3),alpha=power,soft=.66,additive=.22)
  layer(blur=round(height*.00111),passes=2,clear=1)
}
ground <- function(t,travel,v){
  # Blocks and recessed joints pan with the wheels.
  a=seq(-8,8,length.out=287);b=seq(-2,4,length.out=124)
  n=length(a);m=length(b)
  x=rep(a,m);z=rep(b,each=n)
  p=x+travel
  c=tint("CC956D","F4BD88",.5+.26*sin(2.8*p+1.9*z)+.15*sin(9*p+3*z))
  dark=.168*(1-ease(-.87,-.734,z))
  for(xx in c(-wheelX,wheelX)){
    dark=dark+.46*bell(x,xx,.207)*bell(z,.02,.099)+.14*bell(x,xx,.46)*bell(z,.02,.181)
  }
  c=c*(1-dark-.12*bell(x,-.15,1.18)*bell(z,0,.50))
  grid(n,m,cbind(x,0,z),c,stone,cbind(p*.29,z*.51))
  joint=surface(shine=.07,gloss=10,wrap=.46,cast=0)
  for(i in 0:7){
    z0=-1.5+i*.59
    x0=(seq(-7,7)+.5*(i%%2))*1.35-travel%%1.35
    # Narrow shadow lines along the slightly bevelled pavement.
    p=cbind(rep(x0,each=4)+c(-.0048,.0048,-.0048,.0048),.0005,z0+c(0,0,.59,.59))
    grid(2,2,p,"966558",joint)
    grid(2,2,cbind(c(-9,9,-9,9),.00055,z0+c(-.003,-.003,.003,.003)),"AD7B60",joint)
  }
  # Wall plinth, dark shadow band, cap stones
  block(c(0,.178,-1.57),c(10,.18,.139),"CE9472",chalk)
  block(c(0,.332,-1.57),c(10,.041,.151),"865D5C",chalk)
  block(c(0,.376,-1.57),c(10,.009,.182),"D69D73",chalk)
  w=1.145
  for(i in -8:9){
    k=i+floor(travel/w);xx=i*w-travel%%w
    grid(2,2,cbind(xx+c(-.006,.006,-.006,.006),c(0,0,.314,.314),-1.429),"B37861",joint)
    block(c(xx,.433,-1.57),c(.499*w,.051,.202),tint("E4AC7E","FFD797",.5+.5*sin(k*6.7)),chalk)
  }
}
# The travelling break: a first crest runs up against the wall. Several
# backlit, aerated sheets follow it with different impulses. Droplets leave
# them on ballistic paths with independent launch times and velocities.
spindrift=surface(shine=.13,gloss=18,edge=.38,wrap=.42,cast=0,receive=0,tex=3,amount=.067)
spray <- function(t,v){
  dt=t-2.979
  if(dt< -1.18||dt>1.92)return(invisible(NULL))
  x0=-1.54-1.84*dt
  # A turquoise breaker rolling from offshore.
  n=203;m=46
  a=rep(seq(-1,1,length.out=n),m)
  u=rep(seq01(m),each=n)
  rad=1.95+.46*sin(dt*3)
  crest=ease(-1.18,-.122,dt)*(1-ease(.085,.482,dt))
  wave= .072*sin(11*a+4.72*dt)+.029*sin(44*a+4*dt)+.013*cos(102*a-dt*12)
  xx=x0+rad*a+.238*sin(pi*u)
  top=-.38+crest*(1.22-1.16*a^2+wave)
  yy=mix(-.69,top,u)
  zz=-2.15+min(0,2.64*dt)-.38*cos(pi*u)+.13*sin(6*a)
  col=colorRampAt(c("17536B","258E99","62D5C6","DDFBDC","FFFCDF"),c(0,.78,.88,.97,1),u)
  grid(n,m,cbind(xx,yy,zz),col,spindrift,cbind(a*1.3,u*.51))
  breaking=list()
  if(dt>-.18){
    for(j in 1:3){
      tau=dt+c(.035,-.048,-.107)[j]
      if(tau<0||tau>1.55)next
      bulge=exp(-((a+c(.15,-.22,.24)[j])/.60)^2)
      turbulence=.108*cos(11*a+j)+.047*sin(26*a+j*2)+.025*sin(69*a+j*4)+.022*sin(a*137+dt*8)+.013*cos(a*238+j*2)
      speed=c(5.1,4.87,3.98)[j]*(.19+.70*bulge+turbulence)
      bound=.086+(.72*exp(-3.9*tau)+(speed-5.36*tau)*tau)*(1-abs(a)^2.76)
      h=pmax(-.12,bound)
      # The crest curls as it travels, producing broad blue forms with a fine white edge.
      x=x0+(a+c(-.18,.22,-.019)[j])*(1.24+u^2*1.32*tau)+(-.95+.53*sin(5*a+j))*tau*u^1.63+.08*sin(13*a+j+t*2)*u^3
      y=mix(-.12,h,u^.788)
      z=-2.47+.17*j+.251*sin(8*a+j)+.23*sin(pi*u)-.087*u*u
      # A lip curls towards the camera, carrying a broken edge of foam.
      curl=ease(.06,.38,u)*ease(0,.27,tau)
      x=x+curl*(.091*cos(14*u+5*a+7*t)+.036*sin(27*u+51*a+7*t)+.013*sin(74*u+148*a-9*t))
      y=y+curl*(.043*sin(32*a+8*u+9*t)+.037*cos(16*u+18*a+t*3)+.016*sin(122*a+45*u))
      z=z+curl*(.084*cos(8*u+11*a+t*4)+.024*sin(63*a-14*u))
      foam=clamp(.079+.23*j+u*.623+.09*sin(58*a+4*u)+.052*sin(128*a+u*6)+.166*cos(18*a+j+u*8))
      col=tint("168593","99E5DB",foam)
      col=tint(col,"FFF8D9",clamp((u-.565)*1.297+.20*sin(21*a+j)+.165*foam))
      col=col*(.94+.084*ease(.91,.991,u))
      # The broken water is drawn as a cloud of aerated beads distributed
      # through the crest, to leave light and gaps between the jets.
      f=foamRand[(j-1)*2200+1:2200,]
      kk=floor((.07+.86*f[,1])*n)+1+n*floor((.13+.87*f[,2])*m)
      spray=cbind(x[kk]+.135*(f[,3]-.5),y[kk]+.164*(f[,4]-.5),z[kk]+.25*f[,6])
      radius=(.021+.118*f[,5]^1.62)*ease(0,.061,tau)*(1-ease(.91,1.399,tau))
      colour=tint(col[kk,],"FFFEED",.24*f[,4])
      colour=colour*(.81+.23*f[,6])
      r=sprayRand[(j-1)*340+1:340,]
      ii=floor((.03+.92*r[,1])*n)+1+(m-1)*n
      rad=(.014+.108*r[,2]^1.7)*ease(0,.168,tau)*(1-ease(.85,1.44,tau))
      p=cbind(x[ii]+(r[,5]-.5)*.053,y[ii]+(r[,3]-.5)*.099,z[ii])
      jj=ii-floor((.65*r[,6])*m)*n
      plume=cbind(x[jj]+.117*(r[,3]-.5),y[jj]+.086*(r[,5]-.5),z[jj]+.149)
      breaking[[j]]=list(p=p,rad=rad,c=col[ii,],t=tau,m=plume,colour=col[jj,],cloud=spray,radius=radius,tone=colour)
    }
  }
  layer()
  if(dt< -.08)return(invisible(NULL))
  for(b in breaking){
    if(is.null(b))next
    discs(b$cloud,b$tone,b$radius*1.1,b$radius,.739,soft=.955,additive=.063)
    discs(add(b$cloud,c(-.012,.019,0)),tint(b$tone,"FFFAEA",.61),b$radius*.39,b$radius*.31,.31,soft=.81,additive=.06)
    discs(b$m,tint(b$colour,"FFF8DF",.4),b$rad*1.18,b$rad*.84,.47,soft=.95,additive=.094)
    discs(b$m,c(1.19,1.24,1.13),b$rad*.278,b$rad*.323,.50,soft=.74,additive=.05)
    z=add(b$p,c(0,0,.132))
    discs(z,tint("B4E6DF","FFFADA",clamp(b$c[,1])),b$rad*1.14,b$rad,.66,soft=.777,additive=.043)
    discs(add(z,c(-.024,.016,.01)),"FFF4CB",b$rad*2.2,b$rad*2.1,.082,soft=1,additive=.18)
  }
  r=sprayRand
  age=dt+.047-.34*r[,1]^2.8
  speed=2.05+4.79*r[,2]^1.36
  x=x0+(r[,3]-.53)*(1.91+age*2.92)+.28*age*sin(r[,5]*42)
  y=.63+(speed-5.29*age)*age+.106*sin(18*r[,4])
  z=-2.152+age*(2.81*r[,6]-1.18)-.33*r[,3]
  ok=age>0 & y>.3 & x> -6
  if(!any(ok))return(invisible(NULL))
  p=cbind(x,y,z)[ok,,drop=FALSE]
  rad=.003+.020*r[ok,4]^3
  power=ease(0,.068,age[ok])*(1-ease(.89,1.69,age[ok]))
  col=tint("A4DAE1","FFEDC3",clamp(.47+.9*(r[ok,2]-.5)))
  discs(p,col,rad,rad*(1+.6*abs(1-age[ok])),power*.94,soft=.425,additive=.12)
  discs(add(p,c(-.002,.004,.003)),c(1.39,1.27,.96),rad*.61,rad*.51,power*.97,soft=.61,additive=.17)
  discs(p,c(.69,.47,.28),rad*3.35,rad*3.35,power*.108,soft=1,additive=1)
  layer(clear=1)
}
beacon <- function(v,x,y){
  # A small shore light, with the shaded side of the tower in blue lavender.
  level=function(y0,y1,b0,b1,c1,c2){
    p=screen(v,x+c(-b0,b0,-b1,b1),y+c(y0,y0,y1,y1),35)
    grid(2,2,p,hex(c(c1,c2,c1,c2)),unlit)
  }
  level(0,.059,.012,.0067,"FFE5BE","BD8083")
  level(.036,.045,.0088,.0082,"D26049","884550")
  level(.059,.063,.010,.010,"985954","532D47")
  level(.063,.071,.006,.006,"FFC666","C06843")
  level(.071,.081,.010,.001,"B95441","532D47")
}
