// Small immediate drawing interface to cairo for Lua. All coordinates, paths,
// layers, sampling grids and compositing instructions are supplied by Lua.
#include <math.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <lua.h>
#include <lauxlib.h>
#include <cairo.h>

static int w,h,sp;
static double sx,sy;
static cairo_t *c, *stack[64];
static cairo_surface_t *surface(void) {return cairo_image_surface_create(CAIRO_FORMAT_ARGB32,w,h);}
static cairo_surface_t *surf(lua_State *L,int i) {return *(cairo_surface_t**)luaL_checkudata(L,i,"bitmap");}
static int wrap(lua_State *L,cairo_surface_t *s){
    cairo_surface_t **ptr=lua_newuserdatauv(L,sizeof(*ptr),0);
    *ptr=s; luaL_setmetatable(L,"bitmap"); return 1;
}
static int release(lua_State *L) {
    cairo_surface_destroy(surf(L,1)); return 0;
}
#define N(i) luaL_checknumber(L,i)
#define I(i) ((int)luaL_checkinteger(L,i))
#define F(fn) static int f_##fn(lua_State *L)
#define ENTRY(fn) {#fn, f_##fn}
#define VOID0(fn) F(fn) { (void)L; cairo_##fn(c); return 0; }
#define VOID2(fn) F(fn) { cairo_##fn(c,N(1),N(2)); return 0; }
static cairo_t *context(cairo_surface_t *s) {
    cairo_t *r=cairo_create(s); cairo_scale(r,sx,sy);
    cairo_set_line_join(r,CAIRO_LINE_JOIN_ROUND);
    cairo_set_line_cap(r,CAIRO_LINE_CAP_ROUND);
    cairo_set_tolerance(r,.22);return r;
}
F(begin) {
    if(c) cairo_destroy(c);
    w=I(1);h=I(2);sx=w/N(3);sy=h/N(4);
    cairo_surface_t *s=surface();
    c=context(s);cairo_surface_destroy(s);
    return 0;
}
F(push){
    if(sp>=63) return luaL_error(L,"too many canvas layers");
    stack[sp++]=c;
    cairo_surface_t *s=surface();
    c=context(s);cairo_surface_destroy(s);
    return 0;
}
F(pop){
    if(!sp) return luaL_error(L,"no layers to pop");
    cairo_surface_t *s=cairo_surface_reference(cairo_get_target(c));
    cairo_destroy(c);c=stack[--sp]; return wrap(L,s);
}
F(copy){
    cairo_surface_t *s=surface();
    cairo_surface_t *src=cairo_get_target(c);
    cairo_surface_flush(src);
    memcpy(cairo_image_surface_get_data(s),cairo_image_surface_get_data(src),(size_t)w*h*4);
    cairo_surface_mark_dirty(s);return wrap(L,s);
}
VOID0(save)
VOID0(restore)
VOID0(clip)
VOID0(fill)
VOID0(paint)
VOID0(new_path)
VOID0(close_path)
VOID0(fill_preserve)
VOID2(move_to)
VOID2(line_to)
VOID2(scale)
VOID2(translate)
F(rotate){cairo_rotate(c,N(1));return 0;}
F(curve){cairo_curve_to(c,N(1),N(2),N(3),N(4),N(5),N(6));return 0;}
F(rect){cairo_rectangle(c,N(1),N(2),N(3),N(4));return 0;}
F(arc){cairo_arc(c,N(1),N(2),N(3),N(4),N(5));return 0;}
F(stroke){cairo_set_line_width(c,N(1));cairo_stroke(c);return 0;}
F(mode){cairo_set_operator(c,I(1));return 0;}
F(antialias){cairo_set_antialias(c,I(1));return 0;}
#define RGB(q) (((q)>>16)&255)/255.,(((q)>>8)&255)/255.,((q)&255)/255.
F(color){int q=I(1);cairo_set_source_rgba(c,RGB(q),luaL_optnumber(L,2,1.));return 0;}
static int grad(lua_State *L,cairo_pattern_t *p,int i){
    for(int n=lua_gettop(L);i+2<=n;i+=3){
       int q=I(i+1);
       cairo_pattern_add_color_stop_rgba(p,N(i),RGB(q),N(i+2));
    }
    cairo_set_source(c,p);cairo_pattern_destroy(p);return 0;
}
F(linear){return grad(L,cairo_pattern_create_linear(N(1),N(2),N(3),N(4)),5);}
F(radial){return grad(L,cairo_pattern_create_radial(N(1),N(2),N(3),N(4),N(5),N(6)),7);}
F(draw) {
    cairo_surface_t *s=surf(L,1); double alpha=luaL_optnumber(L,2,1);
    cairo_save(c);
    if(lua_gettop(L)>=6){
        cairo_translate(c,N(3),N(4));cairo_scale(c,N(5)/w,N(6)/h);
    }else cairo_identity_matrix(c);
    cairo_set_source_surface(c,s,0,0);cairo_paint_with_alpha(c,alpha);cairo_restore(c);return 0;
}
// Separable moving-window convolution in premultiplied colour space.
static void box(unsigned char *src,unsigned char *dst,int width,int height,int radius){
    float factor=1.f/(radius*2+1);
    for(int y=0;y<height;y++) {
        unsigned char *s=src+(size_t)width*4*y;
        int sums[4]={0};
        for(int x=-radius;x<=radius;x++)for(int i=0;i<4;i++)sums[i]+=s[4*(x<0?0:x)+i];
        for(int x=0;x<width;x++){
            int l=x-radius<0?0:x-radius,r=x+radius+1>=width?width-1:x+radius+1;
            unsigned char *d=dst+4*(x*height+y);
            for(int i=0;i<4;i++){
                d[i]=(int)(sums[i]*factor+.5f);sums[i]+=s[4*r+i]-s[4*l+i];
            }
        }
    }
}
F(blur) {
    cairo_surface_t *s=surf(L,1);cairo_surface_flush(s);
    int passes=(int)luaL_optinteger(L,3,2);
    int radius=fmin(fmin(w-1,h-1),fmax(1.,N(2)*sx*sqrt(3./passes)));
    cairo_surface_t *a=surface(), *b=surface();
    unsigned char *in=cairo_image_surface_get_data(s);
    unsigned char *da=cairo_image_surface_get_data(a), *db=cairo_image_surface_get_data(b);
    for(int pass=0;pass<passes;pass++){
        box(in,da,w,h,radius);box(da,db,h,w,radius);in=db;
    }
    cairo_surface_destroy(a);
    cairo_surface_mark_dirty(b);
    return wrap(L,b);
}
typedef struct {float x,y,a;} Vertex;
static inline Vertex mix(Vertex a,Vertex b,float t) {
    return (Vertex){a.x+(b.x-a.x)*t,a.y+(b.y-a.y)*t,a.a+(b.a-a.a)*t};
}
// Bilinear image sampler. The caller provides a rectangular UV and opacity mesh.
F(warp){
    cairo_surface_t *s=surf(L,1); cairo_surface_flush(s);
    unsigned char *src=cairo_image_surface_get_data(s);
    double x0=N(2)*sx,y0=N(3)*sy,dx=N(4)*sx,dy=N(5)*sy;
    int nx=I(6),ny=I(7);
    int x1=fmax(0,floor(x0)),y1=fmax(0,floor(y0)),x2=fmin(w,ceil(x0+dx)),y2=fmin(h,ceil(y0+dy));
    luaL_checktype(L,8,LUA_TTABLE);
    Vertex *v=malloc((size_t)(nx+1)*(ny+1)*sizeof(Vertex));
    int n=1;for(int i=0;i<=(nx+1)*(ny+1)-1;i++){
        lua_rawgeti(L,8,n++);lua_rawgeti(L,8,n++);lua_rawgeti(L,8,n++);
        v[i]=(Vertex){lua_tonumber(L,-3)*sx-.5,lua_tonumber(L,-2)*sy-.5,lua_tonumber(L,-1)};
        lua_pop(L,3);
    }
    cairo_surface_t *out=surface();
    unsigned char *pixels=cairo_image_surface_get_data(out);
    for(int y=y1;y<y2;y++){
        double gy=fmin(ny-1e-5,fmax(0,(y+.5-y0)*ny/dy)); int iy=gy;float fy=gy-iy;
        for(int x=x1;x<x2;x++){
            double gx=fmin(nx-1e-5,fmax(0,(x+.5-x0)*nx/dx));int ix=gx;float fx=gx-ix;
            Vertex *row=v+iy*(nx+1)+ix;
            Vertex uv=mix(mix(row[0],row[1],fx),mix(row[nx+1],row[nx+2],fx),fy);
            if(uv.a<=0) continue;
            float u=fmaxf(0,fminf(w-1.0001f,uv.x)),j=fmaxf(0,fminf(h-1.0001f,uv.y));
            int a=fminf(w-1,(int)u),b=fminf(h-1,(int)j);u-=a;j-=b;
            unsigned char *px=src+4*(b*w+a), *dst=pixels+4*(y*w+x);
            int du=a+1<w?4:0,dv=b+1<h?w*4:0;
            for(int k=0;k<4;k++){
                float top=px[k]*(1-u)+px[k+du]*u;
                float bot=px[k+dv]*(1-u)+px[k+du+dv]*u;
                dst[k]=fminf(255.f,uv.a*(top*(1-j)+bot*j)+.5f);
            }
        }
    }
    free(v);cairo_surface_mark_dirty(out);return wrap(L,out);
}
F(output){
    if(sp) return luaL_error(L,"unbalanced layers");
    if(cairo_status(c)!=CAIRO_STATUS_SUCCESS)return luaL_error(L,"%s",cairo_status_to_string(cairo_status(c)));
    cairo_surface_t *s=cairo_get_target(c); cairo_surface_flush(s);
    unsigned char *px=cairo_image_surface_get_data(s), *row=malloc(w*3);
    unsigned amount=luaL_optinteger(L,1,0);uint32_t hash=73;
    for(int y=0;y<h;y++){
        for(int x=0;x<w;x++,px+=4) {
            hash^=hash<<13;hash^=hash>>17;hash^=hash<<5;
            int n=(int)(((hash&255)+(hash>>24))*amount)>>8;
            n-=amount;
            for(int i=0;i<3;i++) {
                int val=px[2-i]+n;row[3*x+i]=val<0?0:val>255?255:val;
            }
        }
        if(fwrite(row,1,w*3,stdout)!=(size_t)w*3) {free(row);return luaL_error(L,"write failure");}
    }
    free(row);return 0;
}
int luaopen_gfx(lua_State *L){
  luaL_newmetatable(L,"bitmap");
  lua_pushcfunction(L,release);lua_setfield(L,-2,"__gc"); lua_pop(L,1);
  const luaL_Reg functions[]={
      ENTRY(begin), ENTRY(push), ENTRY(pop), ENTRY(copy), ENTRY(save), ENTRY(restore), ENTRY(clip),
      ENTRY(fill), ENTRY(paint), ENTRY(new_path), ENTRY(close_path), ENTRY(fill_preserve),
      ENTRY(move_to), ENTRY(line_to), ENTRY(scale), ENTRY(translate), ENTRY(rotate), ENTRY(curve),
      ENTRY(rect), ENTRY(arc), ENTRY(stroke), ENTRY(mode), ENTRY(antialias), ENTRY(color),
      ENTRY(linear), ENTRY(radial), ENTRY(draw), ENTRY(blur), ENTRY(warp), ENTRY(output), {NULL,NULL}};
  luaL_newlib(L,functions);return 1;
}
