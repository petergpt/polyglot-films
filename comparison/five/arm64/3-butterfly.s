// LEPIDOPTERA
// A camera the size of a pin. Peeling, foil-like scales follow curved rows.
// The second kernel traces three coalescing spherical caps over this field.
.include "pen.inc"
fields breath,flap,reach,wx,wy,u,v,row,tx,ty,m,n,seed,shuffle
fields edge,tip,bristle,tint,band,vein,gloss,ridge,grate,etch,gold,jade
fields grain,stopper,r,g,b,light,pulse,scaleZ,aux
fields ox,oy,stretch,skew,shrink,aa
fields mainx,mainy,ra,rb,drop1,drop2,ax,ay,bx,by,ar,br,join1,join2
fields p1,p2,wobble,squash,lux,occl
fields dx,dy,q,x2,y2,q2,blend,rr,nx,ny,nz,dist,spec,caustic,fresnel
fields glare,fx,fy,slip,shadow,blur,bgR,bgG,bgB,mask,bias,lx,ly,sx,sy,op
.globl _film3
_film3:
    enter
    E breath,time,1.68,*,sin
    E flap,time,2.46,*,cos
    E reach,time,1.43,*,0.55,+,sin
    E wx,breath,16,*
    E wy,reach,10,*
    E aa,width,1560,/,ease,0.44,0.56,lin
    shader raster,Lscale,0,0,1920,1080
    V snapshot,0
    V snapshot,1
    V blur,1,3.3
    // Capillary capture. Drop volumes add, the rim overshoots the new
    // equilibrium twice and a little transverse wobble survives the impact.
    E drop1,time,2.115,-,0.365,/,ease
    E drop2,time,3.62,-,0.38,/,ease
    E join1,time,1.935,-,0.135,/,ease,9000,*,2,+
    E join2,time,3.435,-,0.135,/,ease,10600,*,2,+
    E p1,time,2.115,-,0,max
    E p2,time,3.62,-,0,max
    E wobble,p1,22,*,sin,p1,3.9,*,neg,exp,*,p2,21,*,sin,p2,3.8,*,neg,exp,*,1.2,*,+
    E squash,wobble,0.132,*,time,8.2,*,sin,0.015,*,+,1,+
    E ox,1,squash,/,1,-
    E oy,squash,1,-
    E stretch,ox,0.8,*,oy,0.2,*,+,1,+
    E skew,ox,oy,-,0.4,*
    E shrink,oy,0.8,*,ox,0.2,*,+,1,+
    E mainx,time,213,301,lin,time,3.2,*,sin,8,*,+,wx,+,wobble,7,*,+
    E mainy,time,102,216,lin,time,1.6,*,sin,14,*,+,wy,+,wobble,5,*,+
    E ra,136,drop1,8.3,*,+,drop2,10.7,*,+
    E rb,ra,squash,*
    E ax,918,wx,+,mainx,drop1,mix
    E ay,515,wy,+,mainy,drop1,mix
    E bx,1249,wx,+,mainx,drop2,mix
    E by,668,wy,+,mainy,drop2,mix
    E ar,79,drop1,rev,sqrt,*
    E br,89,drop2,rev,sqrt,*
    E lx,breath,0.06,*,0.365,+
    E ly,reach,0.04,*,0.451,+
    shader raster,Llens,0,0,1920,1080
    leave

// Evaluate one candidate scale. Offsets are fixed in wing material space.
.macro scale_coords
    E ty,row,59,*,v,-
    E tx,u,77,/,row,0.493,*,+,ty,0.0011,*,+
    E seed,row,1459,*,tx,flr,+
    E tx,tx,frac,dub,1,-
    E shuffle,seed,rnd
    E m,seed,12033,+,rnd
    E n,seed,7083,+,rnd
    E edge,tx,abs
    E bristle,tx,11,*,m,1.35,*,+,cos
    E tip,ty,edge,sq,dup,sq,0.79,*,+,13.2,*,-,bristle,3.2,*,-,shuffle,8,*,-,3.3,-
.endm
.p2align 4
Lscale:
    enter
    str d0,[x19,#var_px]
    str d1,[x19,#var_py]
    E fx,px,wx,-
    E fy,py,wy,-
    E u,fx,fy,0.61,*,-,fy,fx,*,0.000162,*,+
    E u,u,fy,0.004,*,fx,0.0019,*,+,breath,0.28,*,+,sin,22,*,+
    E v,fy,fx,0.42,*,+,fx,sq,0.000047,*,-
    E v,v,u,0.0047,*,reach,0.38,*,+,sin,34,*,+,flap,fx,960,-,*,0.019,*,+
    E row,v,59,/,flr,1,+
    scale_coords
    cond ge,Lcovered,tip,0
    E row,row,1,+
    scale_coords
Lcovered:
    // A forked rib in the chitin, two amber crescents and a rolling
    // incidence angle govern the hue of each tiny diffraction grating.
    E band,u,0.00485,*,v,0.00235,*,+,v,0.005,*,sin,0.43,*,+
    E pulse,breath,1.65,*,flap,0.54,*,+
    E tint,band,pulse,+,shuffle,1.22,*,+,sin,0.5,*,0.5,+
    E jade,tint,0.14,-,1.24,*,ease
    E aux,u,0.0032,*,v,0.0013,*,+,v,0.003,*,cos,0.51,*,+
    E gold,aux,0.15,+,reach,0.46,*,+,cos,n,0.24,*,+,0.775,-,4.9,*,ease
    E vein,aux,1.75,*,0.2,+,sin,abs,n,0.065,*,+,0.2,-,6.2,*,ease
    E vein,vein,0.83,0.17,lin
    E grate,tx,m,8.4,63,lin,*,ty,0.038,*,+,tx,ty,*,0.023,*,+
    E ridge,grate,cos,aa,*,0.5,*,0.5,+
    E etch,ty,1.57,*,tx,4,*,+,grate,0.28,*,+,sin
    E grain,u,1.11,*,flr,v,1.21,*,flr,8123,*,+,rnd
    E gloss,band,1.34,*,pulse,+,m,0.73,*,+,tx,0.43,*,+,ty,0.012,*,+,cos
    E gloss,gloss,0.5,*,0.5,+,sq
    E light,ridge,0.52,0.59,lin,etch,0.062,*,+,grain,0.24,*,+
    E stopper,tip,52,-,0.046,*,ease,0.79,*,rev
    E light,light,stopper,*,gloss,0.39,0.675,lin,*,vein,*,m,0.44,0.74,lin,*
    E light,light,edge,0.92,-,12,*,ease,0.7,*,rev,*
    E r,jade,4,11,lin,219,gold,mix,light,*
    E g,jade,114,66,lin,144,gold,mix,light,*
    E b,jade,94,neg,204,lin,35,gold,mix,light,*
    E spec,ridge,sq,sq,gloss,sq,*,stopper,*,vein,*,grain,0.8,0.62,lin,*,98,*
    E spec,spec,tip,0.41,*,sat,rev,51,*,+,grain,13,*,+
    E r,r,spec,0.77,*,+,3,+
    E g,g,spec,0.92,*,+,3,+
    E b,b,spec,+,4,+
    emit r,g,b

.macro mergecap cx,cy,cr,k,skip
    E x2,px,\cx,-
    E y2,py,\cy,-
    E q2,\cr,sq,x2,sq,-,y2,sq,-
    E shadow,shadow,x2,\cr,0.26,*,-,sq,y2,\cr,0.34,*,-,sq,+,\cr,sq,/,min
    cond lt,\skip,q2,\k,neg
    E blend,q2,q,-,\k,/,0.5,*,0.5,+,sat
    E dx,dx,x2,blend,mix
    E dy,dy,y2,blend,mix
    E q,q,q2,blend,mix,blend,blend,rev,*,\k,*,+
.endm
.p2align 4
Llens:
    enter
    str d0,[x19,#var_px]
    str d1,[x19,#var_py]
    E ox,px,mainx,-
    E oy,py,mainy,-
    E dx,ox,stretch,*,oy,skew,*,+
    E dy,oy,shrink,*,ox,skew,*,+
    E q,ra,sq,dx,sq,-,dy,sq,-
    E shadow,dx,ra,0.26,*,-,sq,dy,ra,0.35,*,-,sq,+,ra,sq,/
    cond le,Ldone1,ar,0.01
    mergecap ax,ay,ar,join1,Ldone1
Ldone1:
    cond le,Ldone2,br,0.01
    mergecap bx,by,br,join2,Ldone2
Ldone2:
    E blur,py,px,0.43,*,-,128,-,abs,140,-,0.002,*,ease
    E blur,blur,px,960,-,abs,770,-,0.0048,*,ease,max
    E light,shadow,0.64,-,0.72,*,ease,0.69,0.31,lin
    samplebuf 0,px,py,r,g,b
    cond lt,Lsharp,blur,0.008
    samplebuf 1,px,py,bgR,bgG,bgB
    E r,r,bgR,blur,mix
    E g,g,bgG,blur,mix
    E b,b,bgB,blur,mix
Lsharp:
    E r,r,light,*
    E g,g,light,*
    E b,b,light,*
    cond le,Ldry,q,0
    E rr,q,dx,sq,+,dy,sq,+,sqrt
    E nx,dx,rr,/
    E ny,dy,rr,/
    E nz,q,sqrt,rr,/
    E mask,q,rr,/,0.37,*,sat
    E fresnel,nz,rev
    E dist,nx,lx,*,ny,ly,*,+
    // Magnification, thin dark rim, the reflected skylight and the
    // bright counter-caustic all travel over the actual ridges below.
    E slip,fresnel,sq,0.152,*,0.435,+,fresnel,sq,sq,1.18,*,+
    E fx,px,dx,slip,*,-,nz,8,*,+
    E fy,py,dy,slip,*,-,nz,9,*,+
    samplebuf 0,fx,fy,bgR,bgG,bgB
    E light,nz,0.09,-,1.35,*,ease,0.94,0.16,lin
    E caustic,dist,0.062,-,2.4,*,sat,nz,0.54,-,abs,3.8,*,sat,rev,*,sq
    E light,light,caustic,0.89,*,+
    E glare,nx,lx,+,sq,ny,ly,+,sq,+
    E spec,158,glare,10,*,1,+,sq,/
    E spec,spec,glare,32,*,sat,rev,129,*,+
    E sx,nx,lx,+,ny,ly,+,0.53,*,+
    E sy,ny,ly,+,nx,lx,+,0.53,*,-
    E bias,sx,4.25,*,sq,sy,12,*,sq,+
    E spec,spec,1.14,bias,-,6,*,sat,264,*,+
    E spec,spec,365,nx,0.1,-,sq,ny,0.67,+,sq,+,213,*,1,+,sq,/,+
    E spec,spec,fresnel,sq,sq,dist,0.4,*,0.72,+,*,267,*,+
    E spec,spec,caustic,102,*,+
    E spec,spec,nz,0.26,-,abs,14,*,sat,rev,dist,0.3,+,sat,*,94,*,+
    E r,r,bgR,light,*,spec,0.92,*,+,mask,mix
    E g,g,bgG,light,*,spec,0.99,*,+,5,+,mask,mix
    E b,b,bgB,light,*,spec,1.07,*,+,9,+,mask,mix
Ldry:
    emit r,g,b
