-- A tiny drawing vocabulary on top of Cairo. Colours are sRGB packed integers.
g=require("gfx")
sin,cos,pi,tau,abs,floor,max,min,sqrt,exp,atan=math.sin,math.cos,math.pi,2*math.pi,math.abs,math.floor,math.max,math.min,math.sqrt,math.exp,math.atan
M,L,C,Z=g.move_to,g.line_to,g.curve,g.close_path
save,restore,translate,rotate,scale=g.save,g.restore,g.translate,g.rotate,g.scale
col,linear,radial=g.color,g.linear,g.radial
over,add,screen,multiply=2,12,15,14
function clamp(x,a,b) return min(b or 1,max(a or 0,x)) end
function mix(a,b,t) return a+(b-a)*t end
function smooth(a,b,x) local f=clamp((x-a)/(b-a)) return f*f*(3-2*f) end
function bell(v) return exp(-v*v) end
function length(x,y) return sqrt(x*x+y*y) end
function unit(x,y) local r=max(.00001,length(x,y)) return x/r,y/r end
function hash(i)
    i=(i~(i>>16))*0x7feb352d&0xffffffff
    i=(i~(i>>15))*0x846ca68b&0xffffffff
    return ((i~(i>>16))&0xffffffff)/4294967296
end
function randoms(seed)
    return function(a,b)
        seed=seed+1
        local h=hash(seed)
        return (a or 0)+((b or 1)-(a or 0))*h
    end
end
function noise(x,s)
    local i=floor(x)
    return mix(hash(i+(s or 0)),hash(i+1+(s or 0)),smooth(0,1,x-i))
end
function rgb(r,g,b)
    return (floor(clamp(r+.5,0,255))<<16)|(floor(clamp(g+.5,0,255))<<8)|floor(clamp(b+.5,0,255))
end
function tint(a,b,t)
    return rgb(mix(a>>16,b>>16,t),mix((a>>8)&255,(b>>8)&255,t),mix(a&255,b&255,t))
end
function pale(c,f) return rgb((c>>16)*f,((c>>8)&255)*f,(c&255)*f) end
function path(p)
    M(p[1],p[2])
    local i=3
    while i<=#p do
        local v=p[i]
        if type(v)=="table" then C(table.unpack(v)) i=i+1
        else L(v,p[i+1]) i=i+2 end
    end
end
function polygon(p) M(p[1],p[2]) for i=3,#p,2 do L(p[i],p[i+1]) end Z() end
function spline(p,k)
    local m=#p
    k=(k or 1)/6
    M(p[1],p[2])
    for i=1,m-2,2 do
        local a,b=max(i-2,1),min(i+4,m-1)
        C(p[i]+(p[i+2]-p[a])*k,p[i+1]+(p[i+3]-p[a+1])*k,
          p[i+2]-(p[b]-p[i])*k,p[i+3]-(p[b+1]-p[i+1])*k,p[i+2],p[i+3])
    end
end
function fil(c,a) if c then col(c,a) end g.fill() end
function pen(w,c,a) if c then col(c,a) end g.stroke(w) end
function paint(c,a) if c then col(c,a) end g.paint() end
function shape(p,c,a) path(p) Z() fil(c,a) end
function edge(p,w,c,a) path(p) pen(w,c,a) end
function closefill(p,c,a,w,d,b)
    path(p) Z() if c then col(c,a) end g.fill_preserve() pen(w,d,b)
end
function stroke(p,w,c,a) spline(p) pen(w,c,a) end
function line(x,y,X,Y,w,c,a) M(x,y) L(X,Y) pen(w,c,a) end
function rect(x,y,w,h,c,a) g.rect(x,y,w,h) fil(c,a) end
function disk(x,y,r,c,a)
    if r<=0 then return end
    g.arc(x,y,r,0,tau) fil(c,a)
end
function oval(x,y,rx,ry,ang)
    save() translate(x,y) if ang then rotate(ang) end scale(max(.001,rx),max(.001,ry))
    g.arc(0,0,1,0,tau) restore()
end
function ellipse(x,y,rx,ry,c,a,ang)
    oval(x,y,rx,ry,ang) fil(c,a)
end
function ring(x,y,rx,ry,w,c,a,ang)
    oval(x,y,rx,ry,ang) pen(w,c,a)
end
function halo(x,y,rx,ry,c,a,ang)
    save() translate(x,y) if ang then rotate(ang) end scale(rx,ry)
    radial(0,0,0,0,0,1,0,c,a,.33,c,a*.597,.7,c,a*.114,1,c,0)
    rect(-1,-1,2,2) restore()
end
function through(fn,...)
    g.push() fn(...) return g.pop()
end
function blend(canvas,a,op)
    if op then g.mode(op) end g.draw(canvas,a or 1) if op then g.mode(over) end
end
function grid(x,y,w,h,nx,ny,fn)
    local tab,n={},1
    for j=0,ny do
        for i=0,nx do
            tab[n],tab[n+1],tab[n+2]=fn(x+w*i/nx,y+h*j/ny,i,j)
            n=n+3
        end
    end
    return tab
end
function warped(canvas,x,y,w,h,nx,ny,fn)
    return g.warp(canvas,x,y,w,h,nx,ny,grid(x,y,w,h,nx,ny,fn))
end
-- Interpolate key frames. The first column is a non-uniform time coordinate.
function keys(track,t)
    local i=1
    while i<#track-1 and t>track[i+1][1] do i=i+1 end
    local a,b,c,d=track[max(1,i-1)],track[i],track[i+1],track[min(#track,i+2)]
    local dt=c[1]-b[1]
    local u=clamp((t-b[1])/dt)
    local u2,u3=u*u,u*u*u
    local r={}
    for k=2,#b do
        local db=(c[k]-a[k])/(c[1]-a[1])*dt
        local dc=(d[k]-b[k])/(d[1]-b[1])*dt
        r[k-1]=(2*u3-3*u2+1)*b[k]+(u3-2*u2+u)*db+(-2*u3+3*u2)*c[k]+(u3-u2)*dc
    end
    return table.unpack(r)
end
