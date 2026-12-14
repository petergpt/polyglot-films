# Perl expression builder for per-pixel arithmetic. A program is a graph of
# Perl objects with scalar operations, sampling and standard math. Emit an
# optimized native kernel for this straight-line program during ./build.
package Fields;
use strict;use warnings;
use Exporter 'import';
our @EXPORT=qw(position params texel unit ramp lo hi absf powf sqrtf sinf cosf selectf composite shadebuild noise2 floorf expf);
use overload
    '+' => sub{binary('+',@_)}, '-' => sub{binary('-',@_)},
    '*' => sub{binary('*',@_)}, '/' => sub{binary('/',@_)},
    'neg' => sub{node('(-'.refname(shift).')')},
    '**' => sub{$_[2]?powf($_[1],$_[0]):powf($_[0],$_[1])},
    '<' => sub{binary('<',@_)},'>' => sub{binary('>',@_)},
    '""' => sub{refname(shift)}, fallback => 1;
my (@code,%memo,$serial);
sub refname {my $v=shift;return $$v if ref($v); die "bad constant" unless defined $v && $v=~/^[-+]?\d*\.?\d+(e[-+]?\d+)?$/i;return "((float)$v)"}
sub var {my $x=shift;bless \$x,__PACKAGE__}
sub node {my $e=shift;return $memo{$e} if exists $memo{$e};my $k='v'.(++$serial);push @code,"const float $k=$e;";return $memo{$e}=var($k)}
sub binary {my($operator,$a,$b,$reverse)=@_;($a,$b)=($b,$a) if $reverse;return node('('.refname($a).$operator.refname($b).')')}
sub fn {my $name=shift;return node("$name(".join(',',map{refname($_)} @_).')')}
sub position {return var('x'),var('y')}
sub params {my $i=4;return map {var('p['.($i++).']')} 1..$_[0]}
sub sqrtf {fn('sqrtf',@_)}
sub powf {fn('powf',@_)}
sub sinf {fn('sinf',@_)}
sub cosf {fn('cosf',@_)}
sub absf {fn('fabsf',@_)}
sub floorf {fn('floorf',@_)}
sub expf {fn('expf',@_)}
sub lo {fn('fminf',@_)}
sub hi {fn('fmaxf',@_)}
sub noise2 {fn('field',@_)}
sub selectf {my($a,$b,$c)=map{refname($_)} @_;node("($a?$b:$c)")}
sub composite {$_[0]+($_[1]-$_[0])*$_[2]}
sub unit {hi(0,lo(1,$_[0]))}
sub ramp {my $a=unit(($_[2]-$_[0])/($_[1]-$_[0]));return $a*$a*(3-2*$a)}
sub texel {
    my ($slot,$x,$y)=@_;my $k='s'.(++$serial);$x=refname($x);$y=refname($y);
    push @code,"const Triple $k=sample(tex[$slot],w,h,$x*sx-.5f,$y*sy-.5f);";
    return map {var("$k.$_")} qw(r g b);
}
sub shadebuild {
    my ($id,$program,@src)=@_;
    my $base=".work/filter$id";my $dst="$base.dylib";
    return if -e $dst && !grep {-M $_ < -M $dst} (@src,$0,'Fields.pm');
    @code=();%memo=();$serial=0;
    my @out=map{refname($_)} $program->();
    die "RGB required" unless @out==3;
    my $code=join("\n      ",@code);
    my $tmp="$base.$$";
    open my $fh,'>',"$tmp.c" or die $!;
    print $fh <<'C';
#include <math.h>
#include <stdint.h>
typedef uint32_t Pixel;
typedef struct {float r,g,b;} Triple;
static inline float curve(float f){return f*f*(3-2*f);}
static inline float hash(int x,int y) {
  uint32_t z=(uint32_t)x*0xd142f7df+(uint32_t)y*0x6c37fc19;
  z=(z^(z>>16))*0x7feb352du;z=(z^(z>>15))*0x846ca68bu;return (z>>8)*(1.0f/16777215.f);
}
static inline float lerp(float a,float b,float t){return a+(b-a)*t;}
static inline float field(float x,float y){
  int i=(int)floorf(x),j=(int)floorf(y);float u=curve(x-i),v=curve(y-j);
  return lerp(lerp(hash(i,j),hash(i+1,j),u),lerp(hash(i,j+1),hash(i+1,j+1),u),v);
}
static inline float channel(Pixel a,Pixel b,Pixel c,Pixel d,int k,float u,float v){
  return lerp(lerp((a>>k)&255,(b>>k)&255,u),lerp((c>>k)&255,(d>>k)&255,u),v);
}
static inline Triple sample(Pixel *image,int w,int h,float x,float y){
  x=fminf(w-1,fmaxf(x,0));y=fminf(h-1,fmaxf(y,0));
  int i=x,j=y,di=i<w-1,dj=j<h-1?w:0;
  image+=j*w+i;float u=x-i,v=y-j;
  Pixel a=image[0],b=image[di],c=image[dj],d=image[di+dj];
  return (Triple){channel(a,b,c,d,16,u,v),channel(a,b,c,d,8,u,v),channel(a,b,c,d,0,u,v)};
}
static inline uint32_t q(float v){return (uint32_t)fminf(255.f,fmaxf(0,v+.5f));}
void shade(int w,int h,Pixel *screen,Pixel **tex,float *p,int n){
  float sx=w/1920.f,sy=h/1080.f;
  int l=fmaxf(0,floorf(p[0]*sx)),r=fminf(w,ceilf(p[2]*sx));
  int t=fmaxf(0,floorf(p[1]*sy)),b=fminf(h,ceilf(p[3]*sy));
  for(int j=t;j<b;j++){
    float y=(j+.5f)/sy;
    for(int i=l;i<r;i++){
      float x=(i+.5f)/sx;
C
    print $fh "$code\n      screen[i+j*w]=0xff000000u|(q($out[0])<<16)|(q($out[1])<<8)|q($out[2]);\n    }\n  }\n}\n";
    close $fh or die $!;
    system('clang','-O3','-ffast-math','-std=c11','-dynamiclib',"$tmp.c",'-o',"$tmp.dylib")==0 or die 'shader compiler failed';
    rename "$tmp.dylib",$dst or die $!;unlink "$tmp.c";
}
1;
