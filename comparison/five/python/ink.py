"""Thin Python access to the system's low-level Cairo drawing primitives."""
import ctypes as C
import math, ctypes.util, os
from PIL import Image

_lib = C.CDLL(os.environ.get('CAIRO_LIBRARY') or ctypes.util.find_library('cairo') or 'libcairo.2.dylib')
v, i, d = C.c_void_p, C.c_int, C.c_double
def bind(name, result, *args):
    fn = getattr(_lib,'cairo_'+name)
    fn.restype = result
    fn.argtypes = args
    return fn

_surface = bind('image_surface_create_for_data',v,v,i,i,i,i)
_new = bind('create',v,v)
_drop_surface = bind('surface_destroy',None,v)
_drop = bind('destroy',None,v)
_flush = bind('surface_flush',None,v)
_source = bind('set_source_rgba',None,v,d,d,d,d)
_pattern = bind('set_source',None,v,v)
_linear = bind('pattern_create_linear',v,d,d,d,d)
_radial = bind('pattern_create_radial',v,d,d,d,d,d,d)
_stop = bind('pattern_add_color_stop_rgba',None,v,d,d,d,d,d)
_release = bind('pattern_destroy',None,v)
_move = bind('move_to',None,v,d,d)
_line = bind('line_to',None,v,d,d)
_curve = bind('curve_to',None,v,d,d,d,d,d,d)
_rect = bind('rectangle',None,v,d,d,d,d)
_arc = bind('arc',None,v,d,d,d,d,d)
_close = bind('close_path',None,v)
_begin = bind('new_path',None,v)
_fill = bind('fill',None,v)
_stroke = bind('stroke',None,v)
_width = bind('set_line_width',None,v,d)
_cap = bind('set_line_cap',None,v,i)
_join = bind('set_line_join',None,v,i)
_clip = bind('clip',None,v)
_paint = bind('paint',None,v)
_push = bind('save',None,v)
_pop = bind('restore',None,v)
_scale = bind('scale',None,v,d,d)
_translate = bind('translate',None,v,d,d)
_rotate = bind('rotate',None,v,d)
_op = bind('set_operator',None,v,i)
_aa = bind('set_antialias',None,v,i)

class Canvas:
    """Positions use 1920 by 1080 units by default. Colours are RGB, optional opacity 0 to 1."""
    def __init__(self,w,h,units=(1920,1080)):
        self.w,self.h = w,h
        self.data = bytearray(w*h*4)
        self.buffer = (C.c_ubyte * len(self.data)).from_buffer(self.data)
        self.surface = _surface(self.buffer, 0, w, h, 4*w)
        self.c = _new(self.surface)
        _scale(self.c,w/units[0],h/units[1])
        _join(self.c,1)
        _cap(self.c,1)
    def __del__(self):
        if hasattr(self,'c'):
            _drop(self.c)
            _drop_surface(self.surface)
    def push(self): _push(self.c)
    def pop(self): _pop(self.c)
    def translate(self,x,y): _translate(self.c,x,y)
    def rotate(self,a): _rotate(self.c,a)
    def scale(self,x,y=None): _scale(self.c,x,x if y==None else y)
    def cap(self,mode): _cap(self.c,mode)
    def add(self,on=True): _op(self.c,12 if on else 2)
    def new(self): _begin(self.c)
    def color(self,color):
        if color is None: return
        _source(self.c,color[0]/255,color[1]/255,color[2]/255,color[3] if len(color)>3 else 1)
    def grad(self,coords,*stops):
        p = (_linear if len(coords)==4 else _radial)(*coords)
        for t,col in stops:
            _stop(p,t,col[0]/255,col[1]/255,col[2]/255,col[3] if len(col)>3 else 1)
        _pattern(self.c,p)
        _release(p)
    def paint(self,color=None):
        self.color(color)
        _paint(self.c)
    def move(self,x,y): _move(self.c,x,y)
    def to(self,x,y): _line(self.c,x,y)
    def cubic(self,a,b,c): _curve(self.c,*a,*b,*c)
    def arc(self,x,y,r,a=0,b=math.tau): _arc(self.c,x,y,r,a,b)
    def close(self): _close(self.c)
    def fill(self,color=None):
        self.color(color)
        _fill(self.c)
    def stroke(self,color=None,width=1):
        self.color(color)
        _width(self.c,width)
        _stroke(self.c)
    def clip(self): _clip(self.c)
    def path(self,pts):
        c = self.c
        _move(c,*pts[0])
        for p in pts[1:]:
            if len(p)==2: _line(c,*p)
            else: _curve(c,*p)
    def line(self,pts,color=None,width=1):
        self.path(pts)
        self.stroke(color,width)
    def poly(self,pts,color=None):
        self.path(pts)
        self.fill(color)
    def box(self,x,y,w,h,color=None):
        _rect(self.c,x,y,w,h)
        self.fill(color)
    def circle(self,x,y,r,color=None):
        _arc(self.c,x,y,r,0,math.tau)
        self.fill(color)
    def oval(self,x,y,rx,ry,color=None,a=0,width=0):
        self.push()
        self.translate(x,y)
        if a: self.rotate(a)
        self.scale(rx,ry)
        self.arc(0,0,1)
        self.pop()
        if width: self.stroke(color,width)
        else: self.fill(color)
    def image(self,alpha=False):
        _flush(self.surface)
        mode,raw = ('RGBA','BGRa') if alpha else ('RGB','BGRX')
        if alpha:
            return Image.frombytes('RGBa',(self.w,self.h),bytes(self.data),'raw',raw).convert(mode)
        return Image.frombytes(mode,(self.w,self.h),bytes(self.data),'raw',raw)
