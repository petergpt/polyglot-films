use v5.32;
use strict;
use warnings;
use POSIX qw(floor atan2);
use List::Util qw(min max);
use constant PI => 3.141592653589793;
use constant TAU => 6.283185307179586;

# At 1600 x 900 design units a leaf vein may be just half a unit wide.
# Every stroke and every layer is repainted at the requested resolution.
sub frac { $_[0]-floor($_[0]) }
sub clamp { $_[0]<0?0:$_[0]>1?1:$_[0] }
sub rng { $_[0]+rand($_[1]-$_[0]) }
sub sign { $_[0]<0?-1:1 }
sub rr { my $q=sin($_[0]*68.323+4.324)*43872.35; $q-floor($q) }
sub pick { $_[int rand scalar @_] }
sub lerp { $_[0]+($_[1]-$_[0])*$_[2] }
sub smooth { my $s=clamp(($_[2]-$_[0])/($_[1]-$_[0])); $s*$s*(3-2*$s) }
sub bump { exp(-($_[0]-$_[1])**2/($_[2]*$_[2])) }
sub blend {
 my ($u,$v,$t)=@_; $t=clamp($t);my $q=1-$t;
 (int(($u>>16)*$q+($v>>16)*$t+.5)<<16)|
 (int(($u>>8&255)*$q+($v>>8&255)*$t+.5)<<8)|
 int(($u&255)*$q+($v&255)*$t+.5);
}
sub at { _save(); _transform(@_); }
sub end { _restore() }
sub zoom { my ($x,$y,$k)=@_; at($x*(1-$k),$y*(1-$k),0,$k); }
sub a { [$_[0],$_[1]] }
sub linear { [0,@_] }
sub radial { [1,@_[0..2],0,@_[3..$#_]] }
sub stops {
 my $n=scalar(@_)-1;my $i=0;
 map { ($i++/$n, ref $_ ? @$_:($_,1)) } @_;
}
sub lg { my ($x,$y,$u,$v,@c)=@_; [0,$x,$y,$u,$v,stops(@c)] }
sub vgrad { my ($u,$v,@c)=@_; [0,0,$u,0,$v,stops(@c)] }
sub hgrad { my ($u,$v,@c)=@_; [0,$u,0,$v,0,stops(@c)] }
sub rg { my ($x,$y,$r,@c)=@_; [1,$x,$y,$r,0,stops(@c)] }
sub ink {
 my $p=shift;
 if (!ref $p){_ink($p);}
 elsif (@$p==2){_ink(@$p)}
 else{_grad(@$p)}
}
sub box { ink(shift); _rect(@_) }
sub sky { ink(vgrad(0,900,@_)); _rect(0,0,1600,900) }
sub ov { ink(shift); _ov(@_) }
sub ring { my ($p,$w,$x,$y,$rx,$ry,$r)=@_; ink($p); _ov($x,$y,$rx,$ry//$rx,$r//0,$w); }
sub poly { ink(shift); _line(0,@_); }
sub line { ink(shift); _line(@_); }
sub bez { ink(shift); _curve(@_); }
sub form { ink(shift); _curve(0,@_); }
sub path { ink(shift);_path(0,@_) }
sub draw { ink(shift);_path(@_) }
sub cut { _save();_path(-1,@_); }
sub glow {
 my ($c,$o,$x,$y,$rx,$ry,$r)=@_; return unless $o>.002 && $rx>.001;
 $ry//=$rx; return if $ry<.001;
 _save();_transform($x,$y,$r//0,$rx,$ry);
 _grad(1,0,0,1,0,0,$c,$o,.26,$c,.58*$o,.62,$c,.14*$o,1,$c,0);
 _rect(-1,-1,2,2);_restore();
}
sub shine {
 my ($c,$o,$x,$y,$rx,$ry,$r)=@_;
 _mode(2);glow($c,$o,$x,$y,$rx,$ry,$r);_mode(0);
}
sub spark {
 my ($c,$o,$x,$y,$r,$theta,$s)=@_;
 return if $r<.05 || $o<.002;
 at($x,$y,$theta//0,$r,$r*($s//1.45));
 ink(a($c,$o)); _line(0,0,-1,.055,-.12,.2,-.056,1,0,.2,.056,.055,.12,0,1,-.055,.12,-.2,.056,-1,0,-.2,-.056,-.055,-.12);end();
}
sub jewel {
 my ($x,$y,$r,$c,$dark,$light)=@_; return if $r<.05;
 $dark//=0x481c1a;$light//=0xfff3bf;
 ov($dark,$x,$y,$r*1.09);
 ov(rg($x-$r*.28,$y-.5*$r,$r*1.46,$light,$c,$dark),$x,$y,$r);
 ov(a(0xffffff,.93),$x-.27*$r,$y-.52*$r,.2*$r,.135*$r,-.34);
}
sub fibre {
 # A tapered brush following one cubic Bezier, with true perpendicular taper.
 my ($c,$w,$x,$y,$u,$v,$a,$b,$p,$q)=@_;
 my ($n,$m)=($v-$y,$x-$u);my $d=sqrt($n*$n+$m*$m)+.001;
 $n*=$w/$d*.5; $m*=$w/$d*.5;
 my ($i,$j)=($q-$b,$a-$p); $d=sqrt($i*$i+$j*$j)+.001;
 $i*=$w/$d*.24; $j*=$w/$d*.24;
 form($c,$x+$n,$y+$m,$u+$n,$v+$m,$a+$i,$b+$j,$p,$q,$a-$i,$b-$j,$u-$n,$v-$m,$x-$n,$y-$m);
}
sub blade {
 my ($c,$x,$y,$r,$len,$w,$curl)=@_;
 $curl//=0;
 my ($u,$v)=(cos($r),sin($r));
 my ($dx,$dy)=($u*$len,$v*$len);
 form($c,$x,$y,$x+$dx*.16-$v*($w+$curl),$y+$dy*.16+$u*($w+$curl),$x+$dx*.58-$v*($w+$curl),$y+$dy*.58+$u*($w+$curl),$x+$dx,$y+$dy,
 $x+$dx*.58+$v*($w-$curl),$y+$dy*.58-$u*($w-$curl),$x+$dx*.16+$v*($w-$curl),$y+$dy*.16-$u*($w-$curl),$x,$y);
}
sub mountain {
 # A signed ridge sampled at a sequence of octaves and finer strata.
 my ($p,$y,$h,$seed,$scale,$base,$ed)=@_;
 $scale//=1; $base//=960;
 my @xy;
 for my $x (-20..820){
  my $u=($x*2+$seed*111)/$scale;
  my $r=0;
  for(0..6){
   my $q=$u/260*2**$_;
   my $e=floor($q);
   $r+=(lerp(rr($e+523*$_+$seed),rr(1+$e+523*$_+$seed),frac($q))-.46)*(.51**$_);
  }
  push @xy,$x*2,$y+$h*$r;
 }
 poly($p,-40,$base,@xy,1640,$base);
 line($ed,1.7,@xy) if $ed;
}
sub cloud {
 # Soft luminous curls in scalloped banks, varied by their local seed.
 my ($x,$y,$w,$h,$dark,$rim,$o,$seed)=@_;
 return if $w<1||$h<1;
 $seed//=0;
 for my $i (0..52){
  my $q=$i*31+$seed*172;
  my $u=rr($q+1)*2-1; my $s=(1-$u*$u)**.5;
  my $r=$h*(.08+.66*rr($q+4))*$s;
  my $l=$w*(.045+.27*rr($q+8))*$s;
  my $v=($h*.25-$h*rr($q+5)*.79)*$s;
  my $cx=$x+$u*$w;my $cy=$y+$v;
  my $p=blend($dark,$rim,.26+.68*rr($q+14));
  ov(vgrad($cy-$r,$cy+$r,a($p,$o*.8),a($dark,$o*.4),a($dark,0)),$cx,$cy,$l,$r);
  line(a($rim,.31*$o),.65,$cx-$l*.75,$cy-$r*.45,$cx+$l*.5,$cy-$r*.56) if $i%5==0;
 }
 glow($dark,$o*.61,$x,$y+$h*.16,$w*1.29,$h*.84);
}
sub pine {
 my($x,$y,$s,$col,$seed,$light,$tilt)=@_;return if $s<2;
 at($x,$y,$tilt//0,$s*.01);
 poly($col,-1.4,3,0,-100,1.7,3);
 for my $i (0..31){
  my $u=$i/32;my $v=$u*85-96;my $k=$i%2==0?1:-1;
  my $r=(2+22*$u)*(.63+.5*rr(23*$i+$seed));
  my $d=(.7+rr(31*$i+$seed))*(4+6*$u);
  my $t=$r*$k;
  poly($col,-$k,$v-3,$t*.34,$v+.38*$d-1,$t*.9,$v+$d-.7,$t,$v+$d*1.22,$t*.77,$v+$d,$t*.79,$v+$d*.83+3,$t*.3,$v+$d*.84+1,$t*.26,$v+$d+2,-2*$k,$v+4);
  if ($light && $i%2==0){line($light,.8,$t*.16,$v,$t*.95,$v+$d)}
 }
 end();
}
sub glints {
 my ($t,$seed,$x,$w,$top,$h,$n,$col,$o)=@_;
 for(1..$n){
  my $u=$seed+$_*11;my $v=rr($u+2);
  my $p=$x+$w*(2*rr($u)-1)*(.44+$v*.78);
  my $y=$top+$v*$h;
  my $z=.5+.5*sin($t*(5+13*rr($u+4))+$_*14);
  my $l=(2+rr($u+3)*28)*(.37+$v);
  my $d=$t*9+$_;
  ov(a($col,$z*$o),$p+sin($d)*11,$y+sin($d)*1.5,$l*(.34+$z),.25+1.5*$v*rr($u+6));
 }
}
sub motes {
 my ($t,$n,$seed,$col,$size,$dx,$dy,$o,$shine)=@_;
 for(1..$n){
  my $p=$_*31+$seed; my $d=rr($p+1);my $q=rr($p+4)*TAU+$t*(2+$d*6);
  my $x=-50+1700*frac(rr($p+2)+$dx*$t*(.55+$d)/1700)+sin($q)*(3+14*$d);
  my $y=-50+1000*frac(rr($p+3)+$dy*$t*(.55+$d)/1000)+cos($q)*14;
  my $r=(.1+.93*$d**3)*$size;
  my $a=$o*(.5+.5*sin($q*1.31));
  if($shine && $d>.74){glow($col,.38*$a,$x,$y,$r*7.9);}
  ov(a($col,$a),$x,$y,$r);
 }
}
sub heavens {
 my ($n,$seed,$c,$low,$alpha)=@_;
 for(1..$n){
  my $p=$seed+$_*13;my $x=1600*rr($p);my $y=$low*rr($p+1);my $r=.3+rr($p+2)**6*1.8;
  my $o=$alpha*rr($p+5);
  ov(a($c,$o),$x,$y,$r);
  if($r>1.94){spark($c,$o,$x,$y,$r*3,.17);glow($c,.6*$o,$x,$y,$r*8);}
 }
}
sub disc {
 my ($x,$y,$r,$c,$rim,$halo,$o)=@_;
 glow($halo,.58*$o,$x,$y,$r*3.8);glow($halo,.78*$o,$x,$y,$r*1.88);
 ov(rg($x-$r*.22,$y-$r*.36,$r*1.37,a($c,$o),a($rim,$o)),$x,$y,$r);
 ring(a($c,$o),1.2,$x,$y,$r);
 for(1..290){
  my $q=$_*7;my $a=rr($q)*TAU;my $d=$r*sqrt(rr($q+1))*.92;
  ov(a(pick($c,$halo),$o*rr($q+4)*.22),$x+cos($a)*$d,$y+sin($a)*$d,.5+$r*rr($q+5)**3*.07,.4+$r*rr($q+6)**4*.024,-.18);
 }
}
sub branch {
 my ($p,$x,$y,$len,$ang,$width,$depth,$seed,$leaves)=@_;
 my $da=.84*rr(2*$seed)-.42;
 my ($u,$v)=($x+$len*cos($ang+$da),$y+$len*sin($ang+$da));
 my ($x1,$y1)=($x+$len*.56*cos($ang),$y+$len*.56*sin($ang));
 my ($x2,$y2)=($u-$len*.23*cos($ang+$da*2),$v-$len*.23*sin($ang+$da*2));
 bez($p,$width,$x,$y,$x1,$y1,$x2,$y2,$u,$v);
 if($depth>0){
  for my $k (-1,1){
   my $q=$seed*3+$k;
   branch($p,$u,$v,$len*(.53+.33*rr($q+101)),$ang+$da+(.18+rr($q+11)*.7)*$k,$width*.66,$depth-1,$q,$leaves);
  }
 }elsif($leaves){$leaves->($u,$v,$ang+$da,$seed)}
}
sub glider {
 my ($x,$y,$w,$phase,$color,$ang)=@_; my $v=sin($phase);
 at($x,$y,$ang//0,$w*.01);
 for my $k(-1,1){
  at(0,0,0,$k,1);
  form($color,0,0,22,-5-25*$v,30,-12-19*$v,53,-33*$v,33,-6-20*$v,25,-4-15*$v,0,4);
  end();
 }
 ov($color,0,1,6,2.5);
 end();
}
sub birdflight {
 my ($x,$y,$num,$w,$t,$seed,$c)=@_;
 for(1..$num){
  my $p=$seed+$_*5;my $u=rr($p)-.5;my $v=rr($p+1)-.5;
  glider($x+$u*$w*8+$t*rr($p+3)*$w*2,$y+abs($u)*$w*1.3+$v*$w*1.5+sin($p+$t*9)*$w*.27,$w*(.55+rr($p+2)),$p+$t*(21+rr($p+4)*10),$c,.17*sin($p+$t*7));
 }
}
1;
