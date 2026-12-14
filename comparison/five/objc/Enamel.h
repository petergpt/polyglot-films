#pragma once
#import "Studio.h"
#import <cairo.h>

// Small path vocabulary shared by the two painted films.
static cairo_t *g;
typedef struct {int w,h;byte* data;cairo_surface_t *surface;} Painting;
static Painting blank(Frame f){
    cairo_surface_t *surface=cairo_image_surface_create(CAIRO_FORMAT_ARGB32,f.w,f.h);
    Painting v={f.w,f.h,cairo_image_surface_get_data(surface),surface};
    return v;
}
static void begin(Painting v){
    g=cairo_create(v.surface);
    cairo_scale(g,v.w/1920.,v.h/1080.);
    cairo_set_line_join(g,CAIRO_LINE_JOIN_ROUND);
    cairo_set_line_cap(g,CAIRO_LINE_CAP_ROUND);
}
static void end(Painting v){cairo_destroy(g);cairo_surface_flush(v.surface);}
static void dispose(Painting v){cairo_surface_destroy(v.surface);}
static void copyPainting(Painting p0){
    cairo_save(g);cairo_identity_matrix(g);
    cairo_set_source_surface(g,p0.surface,0,0);cairo_paint(g);cairo_restore(g);
}
finline C readRGB(Painting a,int x,int y){
    byte *v=a.data+(x+y*a.w)*4;
    return rgb(v[2],v[1],v[0]);
}
finline float readA(Painting a,int x,int y){return a.data[(x+y*a.w)*4+3]/255.f;}
finline void pixelRGB(Painting a,int x,int y,C c){
    byte *v=a.data+(x+y*a.w)*4;
    v[0]=channel(c.z);v[1]=channel(c.y);v[2]=channel(c.x);v[3]=255;
}
finline void paint(C c,float alpha){cairo_set_source_rgba(g,c.r/255.f,c.g/255.f,c.b/255.f,alpha);}
finline void start(P a){cairo_new_path(g);cairo_move_to(g,a.x,a.y);}
finline void add(P a){cairo_line_to(g,a.x,a.y);}
finline void bend(P b,P c,P d){cairo_curve_to(g,b.x,b.y,c.x,c.y,d.x,d.y);}
finline void join(){cairo_close_path(g);}
finline void fillC(C c,float a){paint(c,a);cairo_fill(g);}
finline void fill(int c){fillC(hex(c),1);}
finline void wash(int c,float a){fillC(hex(c),a);}
finline void strokeC(C c,float w,float a){paint(c,a);cairo_set_line_width(g,w);cairo_stroke(g);}
finline void line(int color,float width){strokeC(hex(color),width,1);}
finline void rim(int color,float width,float a){strokeC(hex(color),width,a);}
finline void trace(P a,P b,C c,float w,float a0){start(a);add(b);strokeC(c,w,a0);}
finline void segment(P a,P b,int c,float w){trace(a,b,hex(c),w,1);}
finline void rect(float x,float y,float w,float h){cairo_new_path(g);cairo_rectangle(g,x,y,w,h);}
finline void box(float x,float y,float w,float h,int color){rect(x,y,w,h);fill(color);}
finline void circle(P at,float r){cairo_new_path(g);cairo_arc(g,at.x,at.y,fmaxf(.001,r),0,TAU);}
finline void oval(P at,float u,float v){
    cairo_save(g);cairo_translate(g,at.x,at.y);cairo_scale(g,fmaxf(.001,u),fmaxf(.001,v));
    circle(p(0,0),1);cairo_restore(g);
}
finline void spot(P at,float r,int c){circle(at,r);fill(c);}
finline void bead(P a,float x,float y,int c){oval(a,x,y);fill(c);}
finline void poly(P *v,int n){start(v[0]);for(int i=1;i<n;i++)add(v[i]);join();}
finline void corners(P a,P b,P c,P d){start(a);add(b);add(c);add(d);join();}
finline void stop(cairo_pattern_t *pat,float at,C c,float alpha){
    cairo_pattern_add_color_stop_rgba(pat,at,c.r/255.f,c.g/255.f,c.b/255.f,alpha);
}
finline void shadeC(P from,P to,C a,C b){
    cairo_pattern_t *pat=cairo_pattern_create_linear(from.x,from.y,to.x,to.y);
    stop(pat,0,a,1);stop(pat,1,b,1);
    cairo_set_source(g,pat);cairo_fill(g);cairo_pattern_destroy(pat);
}
finline void shade(P from,P to,int a,int b){shadeC(from,to,hex(a),hex(b));}
finline void blend3(P from,P to,int a,int b,int c,float q){
    cairo_pattern_t *pat=cairo_pattern_create_linear(from.x,from.y,to.x,to.y);
    stop(pat,0,hex(a),1);stop(pat,q,hex(b),1);stop(pat,1,hex(c),1);
    cairo_set_source(g,pat);cairo_fill(g);cairo_pattern_destroy(pat);
}
finline void aura(P a,float r,C color,float alpha){
    cairo_pattern_t *pat=cairo_pattern_create_radial(a.x,a.y,.02,a.x,a.y,r);
    stop(pat,0,color,alpha);stop(pat,.2,color,.51*alpha);stop(pat,.49,color,alpha*.13);stop(pat,1,color,0);
    circle(a,r);cairo_set_source(g,pat);cairo_fill(g);cairo_pattern_destroy(pat);
}
finline void gloss(P a,float r,int c,float opacity){aura(a,r,hex(c),opacity);}
finline void blurOval(P a,float x,float y,int c,float opacity){
    cairo_save(g);cairo_translate(g,a.x,a.y);cairo_scale(g,x,y);gloss(p(0,0),1,c,opacity);cairo_restore(g);
}
finline void repeatPath(C c,float a){paint(c,a);cairo_fill_preserve(g);}
