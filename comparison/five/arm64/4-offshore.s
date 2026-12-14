// OFFSHORE WIND
// The peel has a different local clock at each point down the wave.
// The wall, the falling sheet, the near water and the air above the
// crest have separate moving coordinates, all viewed from the trough.
.include "pen.inc"
fields spread,lobe,reach,spill,near4,advance,island,churn,shear,tip4
fields rise4,haze,shr,camX,camY,sunX,sunY,track,sky,base,glint,ray,halo,amber,flare
fields x,y,xt,yt,depth,u,v,p,q,s,t,h,idx,st,ph,drift,mat,tilt,ripple
fields horizon,top,foot,tall,peak,face,impact,lag,fall,drop,hollow,age
fields splosh,flood,lip,thick,edge,bank,boom,melt,tear,lipY,seaY
fields r,g,b,r0,g0,b0,r1,g1,b1,r2,g2,b2,temp,shade,bloom,trans,green
fields f,gx,gy,hx,hy,fine,foam,velvet,wet,grain,under,wrack,light,sunlit
fields dx,dy,dist,n0,n1,n2,n3,n4,fbm,warp,alpha,spray,dust,white
fields i,j,n,seed,wind,trail,scale,ev,at,origin,oo,oy,ix,iy,vi
fields zoom,core,glass,splinter,fringe,dev,az,rift,lay,tech,bb
.globl _film4
_film4:
    enter
    E camY,time,2.03,*,cos,11,*,time,4.1,*,sin,5,*,+
    E camX,time,1.7,*,sin,14,*
    E sunX,1611,camX,+
    E sunY,439,camY,+
    E horizon,646,camY,+
    E track,time,55,*
    E ph,time,1.67,*
    shader raster,Lsurf,0,0,1920,1080
    bl Lspindrift
    leave
// Coordinates of an undisturbed longitudinal section at (xt,at).
Lsection:
    beginfun
    E idx,xt,1840,/,0,max
    E lag,idx,0.54,*,idx,sq,2.04,*,+,idx,0.72,-,0,max,sq,7.6,*,+
    E impact,at,3.73,-,lag,-
    E age,impact,2.45,+
    E rise4,at,idx,1.27,*,-,0.36,+,2.63,/,ease
    E fall,age,2.45,/,sat
    E hollow,age,0.72,+,1.27,/,ease
    E melt,impact,0.08,+,1.08,/,ease
    E boom,impact,0.39,-,sq,3.7,*,neg,exp
    E tall,idx,0.078,*,idx,sq,0.592,*,+,rev,0.16,max
    E tall,tall,rise4,337,161,lin,*,melt,rev,*
    E peak,horizon,tall,-,xt,0.0051,*,at,0.65,*,-,sin,19,*,+
    E peak,peak,xt,0.0028,*,1.85,+,at,0.81,*,+,cos,12,*,+
    E foot,idx,0.73,*,rev,238,*,horizon,+,camY,0.56,*,+
    E foot,foot,xt,0.0026,*,at,1.44,*,-,cos,29,*,+
    E dev,idx,1.74,*,sat,rev,sq,hollow,*
    E peak,peak,dev,99,*,+,melt,129,*,+
    E drop,fall,sqrt,fall,*,0.936,0.075,lin
    E drop,drop,fall,pi,*,sin,dev,*,0.245,*,fall,0.56,-,2.39,*,ease,rev,*,+
    E lipY,peak,foot,peak,-,drop,*,+
    endfun

// Five octaves rigidly transported in material coordinates. A separate
// displacement pass supplies the fine folds and ragged foam boundaries.
.macro turbulence
    E n0,gx,gy,noise
    E n1,gx,2.07,*,46,+,gy,2.03,*,noise
    E n2,gx,4.41,*,gy,4.22,*,38,+,noise
    E n3,gx,9.57,*,26,+,gy,9.79,*,noise
    E n4,gx,21.3,*,gy,22.1,*,noise
    E fbm,n0,0.384,*,n1,0.261,*,+,n2,0.181,*,+,n3,0.111,*,+,n4,0.063,*,+
.endm
.macro blend opacity
    E r,r,r1,\opacity,mix
    E g,g,g1,\opacity,mix
    E b,b,b1,\opacity,mix
.endm
.macro aeration
    E white,fbm,167,104,lin,n4,18,*,+
    E white,white,trans,33,*,+
    E r1,white,trans,0.37,0.67,lin,*
    E g1,white,trans,0.089,0.93,lin,*,4,+
    E b1,white,trans,0.159,*,rev,*,9,+
.endm
.p2align 4
Lsurf:
    enter
    str d0,[x19,#var_px]
    str d1,[x19,#var_py]
    E x,px,camX,-
    E y,py
    E xt,x
    E at,time
    bl Lsection
    E dx,px,sunX,-
    E dy,py,sunY,-
    E dist,dx,sq,dy,sq,+,sqrt
    E trans,1,dist,0.002,*,sq,1,+,/
    E grain,px,flr,py,flr,2079,*,+,rnd,0.5,-
    // Crumples along the crest silhouette.
    E s,x,track,+,0.011,*,time,0.89,*,noise,0.5,-
    E t,x,track,+,0.047,*,ph,noise,0.5,-
    E p,x,track,+,0.192,*,time,3.66,*,noise,0.5,-
    E edge,s,32,*,t,13,*,+,p,7,*,+
    E top,peak,edge,+
    E lip,lipY,edge,1.44,*,+
    E h,y,top,-
    E q,y,foot,-
    E v,h,foot,top,-,75,max,/
    E flood,impact,0.18,+,0.88,/,ease
    E boom,boom,impact,0.072,+,0.36,/,ease,*
    E bank,boom,365,*,melt,277,*,+
    E spray,y,foot,-,bank,+
    cond lt,Lsky,h,0
    cond gt,Locean,q,82
    bl Lwall
    cond lt,Lwash,q,96,neg
    E r0,r
    E g0,g
    E b0,b
    bl Lwater
    E alpha,q,ripple,0.5,-,174,*,+,71,+,0.00762,*,ease
    E r,r0,r,alpha,mix
    E g,g0,g,alpha,mix
    E b,b0,b,alpha,mix
    b Lwash
Locean:
    bl Lwater
    b Lwash
Lsky:
    E sky,y,horizon,/,sat
    E halo,dist,0.00128,*,sat,rev,sq
    E r,sky,157,47,lin,halo,121,*,+
    E g,sky,75,104,lin,halo,68,*,+
    E b,sky,5,142,lin,halo,9,*,+
    E gx,x,track,0.59,*,+,0.0024,*
    E gy,y,0.014,*,camY,0.012,*,-,x,0.00084,*,+
    E gy,gy,gx,0.61,*,gy,0.57,*,noise,1.3,*,+
    turbulence
    E alpha,fbm,0.425,-,3.46,*,ease,sky,0.38,0.32,lin,*
    E r1,sky,110,145,lin,halo,106,*,+
    E g1,sky,44,155,lin,halo,51,*,+
    E b1,sky,15,neg,171,lin,halo,12,*,+
    blend alpha
    E halo,halo,1.35,*,halo,sq,+
    E glint,1,dist,0.0063,*,sq,1,+,/
    E base,dist,62,-,0.53,*,ease,rev
    E r,r,glint,95,*,+,base,190,*,+
    E g,g,glint,58,*,+,base,152,*,+
    E b,b,glint,7,*,+,base,84,*,+
    // Wind-hung haze sits above the moving edge.
    E gx,x,time,260,*,+,0.009,*
    E gy,h,time,93,*,+,0.019,*
    E haze,gx,gy,noise,gx,3.4,*,gy,2.3,*,noise,0.52,*,+
    E dust,gx,0.62,*,gy,0.56,*,noise,haze,*,0.155,-,1.74,*,ease
    E alpha,h,179,/,1,+,sat,sq,haze,*,0.67,*,rise4,*,melt,rev,*
    E alpha,alpha,dust,0.85,0.75,lin,*,sat
    E r1,trans,59,191,lin
    E g1,trans,21,215,lin
    E b1,trans,39,neg,228,lin
    blend alpha
    b Lwash

Lwall:
    beginfun
    // Coordinates run upward on the standing face, reverse on the lip.
    E u,v,0.23,-,sq
    E hx,x,time,106,*,+,v,102,*,+,u,214,*,-
    E hy,h,time,153,*,+,v,136,*,+
    E tilt,hx,0.0063,*,hy,0.0042,*,noise,0.5,-
    E gx,hx,tilt,91,*,+,0.029,*
    E gy,hy,0.0057,*
    turbulence
    E core,fbm
    E ripple,n2,0.27,*,n3,0.46,*,+,n4,0.27,*,+
    // Jade transmission between the sun and the darker vaulted tube.
    E glass,v,0.24,-,abs,1.05,*,sat,rev
    E light,core,0.89,0.51,lin,tilt,0.24,*,+,glass,*
    E light,light,trans,0.79,0.49,lin,*
    E light,light,hollow,0.38,0.73,lin,*
    E shade,x,398,-,0.00121,*,sq,v,0.54,-,2.31,*,sq,+
    E shade,shade,0.88,*,sat,rev,sq,hollow,*
    E under,y,lip,-,0.0046,*,sat,rev
    E under,under,hollow,*,fall,0.76,*,rev,*
    E light,light,shade,0.96,*,rev,*,under,0.43,*,rev,*
    E r,light,sq,85,*,3,+,trans,sq,light,*,79,*,+
    E g,light,165,21,lin,ripple,19,*,+
    E b,light,132,35,lin,ripple,18,*,+,trans,light,*,54,*,-
    E velvet,core,0.548,-,4.2,*,ease,0.42,*,ripple,0.31,*,+
    E shr,v,0.083,-,1.14,*,sat,rev
    E shr,shr,trans,0.46,0.47,lin,*,shade,rev,*
    E r,r,velvet,shr,*,73,*,+
    E g,g,velvet,shr,*,62,*,+
    E b,b,velvet,shr,*,41,*,+
    // Thin strands of washed-back froth ride over the face.
    E gx,hx,tilt,34,*,+,0.017,*
    E gy,hy,0.0089,*
    turbulence
    E foam,fbm,0.57,-,abs,11,*,sat,rev,sq
    E foam,foam,n0,0.36,-,3,*,ease,*,n3,*,v,sq,*
    E r,r,shade,0.46,*,rev,*
    E g,g,shade,0.51,*,rev,*
    E b,b,shade,0.46,*,rev,*
    E r,r,foam,113,*,+
    E g,g,foam,129,*,+
    E b,b,foam,131,*,+
    // Turnover. The outer sheet gathers speed and turbulence as it falls.
    E gx,x,time,61,*,+,tilt,64,*,+,0.016,*
    E gy,h,time,112,*,-,age,0,max,sq,106,*,-,0.008,*
    turbulence
    E splinter,fbm,0.5,-,91,*,n4,15,*,+
    E thick,lip,y,-,splinter,fall,0.92,0.46,lin,*,+
    E alpha,thick,0.067,*,ease
    E alpha,alpha,hollow,0.71,0.29,lin,*
    E light,fbm,1.05,0.53,lin,trans,0.54,0.61,lin,*
    E light,light,v,0.73,*,rev,*
    E r1,light,sq,84,12,lin
    E g1,light,136,22,lin
    E b1,light,108,39,lin
    blend alpha
    E foam,fbm,0.41,-,3.7,*,ease
    E foam,foam,fall,0.86,0.14,lin,*,alpha,*
    E foam,foam,h,56,/,sat,rev,fbm,*,0.95,*,+,sat
    aeration
    blend foam
    E fringe,thick,15,-,abs,0.043,*,sat,rev,sq,fall,*,fbm,*
    E r,r,fringe,187,*,+
    E g,g,fringe,165,*,+
    E b,b,fringe,143,*,+
    endfun

Lwater:
    beginfun
    // Ripple fields in perspective with an advected long swell and
    // progressively shorter wind wavelets raking across it.
    E depth,480,y,horizon,-,207,+,/
    E hx,x,960,-,depth,*,time,92,*,+
    E hy,depth,2360,*,time,557,*,+
    E warp,hx,0.0024,*,hy,0.0022,*,noise,0.5,-
    E az,hx,0.0039,*,hy,0.0025,*,23,+,noise,0.5,-
    E gx,hx,0.0068,*,warp,1.19,*,+
    E gy,hy,0.0094,*,az,1.97,*,+,warp,1.6,*,+
    turbulence
    E ripple,fbm,warp,0.13,*,+,az,0.11,*,+
    E core,ripple,0.34,-,2.4,*,ease
    E base,core,sq,0.68,*,n3,0.094,*,+,n2,0.126,*,+
    E light,base,trans,0.53,0.61,lin,*
    E r,light,121,4,lin
    E g,light,116,24,lin
    E b,light,122,31,lin
    E r,r,trans,core,*,41,*,+
    E g,g,trans,core,*,13,*,+
    E g,g,warp,21,*,+
    E b,b,warp,29,*,+
    E glass,dx,warp,143,*,+,az,161,*,+,abs,327,/,sat,rev
    E glint,fbm,0.545,-,4.8,*,ease,sq,glass,*,3.87,*,sat
    E r,r,glint,241,*,+
    E g,g,glint,167,*,+
    E b,b,glint,88,*,+
    E light,ripple,0.643,-,5.7,*,ease,0.43,*
    E r,r,light,127,*,+
    E g,g,light,146,*,+
    E b,b,light,164,*,+
    endfun
Lwash:
    // Above the foam envelope both layer masks are identically zero.
    cond ge,Lsuds,q,153,neg
    cond lt,Lfinish4,impact,0.056,neg
    cond lt,Lfinish4,spray,513,neg
Lsuds:
    // A surge of foam at the seaward edge of the trough. On impact the
    // volume turns inside out, throwing a dusty aerated crown into the sky.
    E gx,x,y,0.21,*,+,time,205,*,+,0.008,*
    E gy,y,time,157,*,-,boom,271,*,+,0.011,*
    E warp,gx,gy,noise,0.5,-
    E az,gx,1.32,*,gy,1.28,*,47,+,noise,0.5,-
    E gx,gx,warp,0.95,*,+
    E gy,gy,az,0.83,*,+
    turbulence
    E velvet,fbm
    E gx,gx,3.63,*,ph,0.49,*, -,n1,0.76,*,+
    E gy,gy,3.79,*,ph,0.36,*,+,n2,1.29,*,+
    turbulence
    E velvet,fbm,velvet,0.51,mix
    E gx,gx,2.94,*,n4,0.8,*,+
    E gy,gy,3.39,*,n3,1.04,*,+
    E n0,gx,gy,noise
    E n1,gx,2.1,*,gy,2.4,*,noise
    E fbm,n0,n1,0.4,mix,velvet,0.715,mix
    E splinter,fbm,0.5,-,n3,0.5,-,0.11,*,+,n4,0.5,-,0.15,*,+
    E wrack,q,splinter,147,*,+,35,+,0.019,*,ease
    E wet,q,0.0033,*,sat,rev
    E foam,fbm,0.512,-,5.4,*,ease,wrack,*,wet,*,0.43,*
    E foam,foam,fbm,0.44,-,abs,26,*,sat,rev,sq,wrack,*,wet,*,0.18,*,+
    E bank,spray,splinter,boom,538,187,lin,*,+
    E bank,bank,62,/,ease
    // The front leaves the lip clock when it reaches the near water.
    // Cross-seas pull fingers forward, open pockets, and leave separated
    // ribbons of foam amid the reflected sunlight.
    E near4,q,117,+,229,/,ease,time,3.79,-,0.47,/,ease,*
    E advance,impact
    E island,0
    cond lt,Lflat4,near4,0.0001
    E shear,x,0.0043,*,time,0.87,*,-,y,0.0104,*,time,1.59,*,-,noise,0.5,-
    E reach,y,0.026,*,x,0.0036,*,+,time,3.61,*,-,shear,2.8,*,+,sin
    E lobe,x,0.0077,*,time,1.82,*,-,y,0.027,*,time,3.2,*,-,noise,0.5,-
    E spread,shear,1.41,*,lobe,0.64,*,+,reach,0.165,*,+
    E spread,spread,splinter,0.87,*,+,0.054,+
    E advance,impact,spread,near4,*,+
    E tip4,advance,0.52,+,0.65,/,ease,advance,0.4,-,0.81,/,ease,rev,*
    E churn,n4,0.48,*,velvet,0.4,*,+,n1,0.31,*,+
    E island,churn,0.56,-,4.37,*,ease,tip4,*,near4,*,0.81,*
Lflat4:
    E flood,bank,advance,0.055,+,0.28,/,ease,*
    E flood,flood,island,max
    // The wet edge thins in places but a slower receding wash remains.
    E spill,advance,0.45,+,1.23,/,ease
    E spill,spill,impact,0.47,+,1.16,/,ease,0.57,mix
    E flood,flood,spill,near4,0.39,*,mix
    E alpha,foam,flood,max
    E alpha,alpha,fbm,0.75,0.645,lin,*,sat
    E white,fbm,n4,0.14,*,+,303,35,lin
    E white,white,boom,21,*,+
    E white,white,y,609,-,0.0018,*,sat,0.24,*,rev,*
    E r1,white,trans,0.31,0.78,lin,*
    E g1,white,0.96,*,9,+
    E b1,white,trans,0.19,*,rev,*,16,+
    blend alpha
Lfinish4:
    E r,r,grain,6,*,+
    E g,g,grain,6,*,+
    E b,b,grain,6,*,+
    emit r,g,b

Lspindrift:
    beginfun
    V save
    // The emission point is re-evaluated at the instant of release.
    loop i
        E seed,i,rnd
        E ev,time,0.98,*,i,152,+,rnd,+,frac
        E at,time,ev,1.02,*,-
        E xt,seed,2210,30,lin
        bl Lsection
        E wind,i,444,+,rnd,358,160,lin
        E trail,i,71,+,rnd
        E x,xt,ev,wind,*,-,camX,+
        E y,peak,ev,trail,352,41,lin,*,-,ev,sq,306,*,+
        E scale,i,311,+,rnd
        E alpha,ev,rev,sq,scale,*,rise4,0.68,0.23,lin,*,melt,rev,*
        E y,y,i,4,+,rnd,33,*,+,15,-
        E alpha,alpha,trail,0.64,0.2,lin,*
        P ray,0xfdf6dc,x,y,x,scale,4.1,*,+,y,trail,1.7,*,+,scale,1.8,0.46,lin,alpha
    next i,7794
    loop j
        E seed,j,903,+,rnd
        E xt,seed,2210,*,133,-
        E ev,time,1.13,*,j,223,+,rnd,+,frac
        E at,time,ev,0.88,*,-
        bl Lsection
        cond lt,Lair4,impact,0.25,neg
        E wind,j,411,+,rnd,647,*,420,-
        E trail,j,771,+,rnd
        E x,xt,ev,wind,*,+,camX,+
        E y,foot,ev,trail,1062,457,lin,*,-,ev,sq,1194,*,+
        E scale,j,610,+,rnd
        E alpha,ev,rev,scale,*,impact,1.66,/,sat,rev,*
        E alpha,alpha,impact,0.25,+,0.29,/,ease,*
        E alpha,alpha,trail,0.71,0.26,lin,*
        P disc,0xe3faff,x,y,scale,3,0.31,lin,scale,5,0.21,lin,alpha
Lair4:
    next j,7126
    V restore
    endfun
