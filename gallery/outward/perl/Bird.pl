use v5.32;
use warnings;
use strict;
# A folded cream sheet. Positive X points down the neck, positive Z
# across the paper. Front and reverse faces catch different colours.
my $vellum=0xfff4d7;
my $red=0xd72f2d;
my $blue=0x2155a3;
my $white=0xffffed;
my ($cy,$sy,$cp,$sp,$cb,$sb,$close,$f,$inklight);
sub proj {
 my ($x,$y,$z,$u,$v,$curl)=@_;
 my $d=$y*$cb+$z*$sb;
 my $w=$z*$cb-$y*$sb;
 my $p=$x*$cp-$d*$sp;
 $d=$x*$sp+$d*$cp;
 my $a=$p*$sy+$w*$cy;
 my $b=$p*$cy-$w*$sy;
 my $m=789/(789-$b);
 my $s=$close;
 if($f>108){
  my $w=112+.625*max(0,$f-108)**2+6*max(0,$f-112);
  $u*=$w/184; $v*=$w/184;
 }
 return [$m*$a*(1-$s)+$s*$u,($d-6)*$m*(1-$s)+$s*$v+($curl//0)*sin($s*PI)];
}
sub pt {
 my ($a,$b,$v)=@_;
 return [lerp($a->[0],$b->[0],$v),lerp($a->[1],$b->[1],$v)];
}
sub panel {
 my ($ink,$shadow,$a,$b,$c,@more)=@_;
 my @p=($a,$b,$c,@more);
 my ($x,$y)=@$a;my ($u,$v)=@$c;
 my @xy=map{@$_}@p;
 my $col=lg($x,$y,$u+1,$v+1,$ink,blend($ink,$shadow,.29),$shadow);
 poly($col,@xy);
 line(a(0x83433e,.47),.68,@xy,@$a);
 line(a($white,.86),.83,@$a,@$b);
 if($f>=45){
  for my $j(0..23) {
   my $v=rr(37*$j+11);my $u=.93*rr(91*$j+15);
   my $p=pt($a,pt($b,$c,$v),$u);
   my $q=pt($a,pt($b,$c,$v+.032),$u+.018);
   line(a($j%3?$white:0x8c6547,.22*rr(31*$j+14)),.4,@$p,@$q);
  }
 }
}
sub edge {
 my ($u,$v,$inner,$n,$ofs,$w)=@_;
 $w//=.112;

 for my $i(0..$n-1){
  my $p=$i/$n;
  my $a=pt(pt($u,$v,$p+.06/$n),$inner,.023);
  my $b=pt(pt($u,$v,$p+.62/$n),$inner,.023);
  my $c=pt(pt($u,$v,$p+.81/$n),$inner,$w);
  my $d=pt(pt($u,$v,$p+.25/$n),$inner,$w);
  my $co=($i+$ofs)%2==0?$blue:$red;
  poly(lg(@$a,@$c,$co,blend($co,0x272438,.29)),@$a,@$b,@$c,@$d);
 }
}
sub seal {
 my ($x,$y,$r,$angle,$ratio)=@_;
 at($x,$y,$angle,$ratio*$r/10,$r/10);
 ov(a(0x5f352c,.39),1.5,2.4,11.2,10.6);
 ov(rg(-4,-7,19,0xff7653,0xd51d27,0x8e0c1a),0,0,10.4,10.5);
 for my $i(0..17){
  my $v=$i*TAU/18;
  ov(blend(0xbf171f,0xf74435,.26+.23*cos($v+2)),cos($v)*9.13,sin($v)*9.13,1.63+.5*rr($i*39));
 }
 ring(0xf5543a,.73,0,0,9.2);
 ov(rg(-2,-5,14,0xff583b,0xd4161c,0xb30912),0,0,7.8);
 ring(0xa21621,.73,0,0,7.9);
 ov(a(0xffc27e,.83),-3.3,-6,2.8,.74,-.4);
 end();
}
sub tail {
 my $q=proj(-126,-49+5*sin(.4*$f),0,-44,-27,-21);
 my $a=proj(-39,-19,0,-48,-27,-16);
 my $b=proj(-26,26,0,-43,26);
 my $c=proj(-33,6,-8,-12,11);
 my $e=proj(-114,-40,4,-40,-26);
 panel(0xfff8d1,0xa3a9c3,$q,$a,$c);
 panel(0xdbd2be,0x747998,$q,$c,$b);
 panel(0xa3acbe,0x606583,$e,$q,$b);
 edge($q,$a,$c,7,1,.29);
}
sub wing {
 my ($k,$near)=@_;
 $near=.5-.5*$k*$sy;
 my $beat=TAU*($f-32)/16;
 my $v=cos($beat)+.096*sin($beat*2+$k*.46);
 my $root=.24+.54*$v;
 my $elbow=.39+.61*cos($beat-.24);
 my $tip=.23+.89*cos($beat-.62)+$k*.07;
 my $roll=sin($beat-.2);
 my $ay=-8-47*sin($root);
 my $az=25+47*cos($root);
 my $by=$ay-52*sin($elbow);
 my $bz=$az+52*cos($elbow);
 my $ty=$by-67*sin($tip);
 my $tz=$bz+67*cos($tip);
 my $r=proj(33,1,3*$k,2*$k,0);
 my $b=proj(-39,5,4*$k,49*$k,24);
 my $a=proj(-13,$ay,$az*$k,44*$k,-21,10);
 my $e=proj(-97,$ay+22+13*$cy,$az*$k*.79,49*$k,22,16);
 my $d=proj(-19,$by+3,$bz*$k,28*$k,-18,-13);
 my $u=proj(-118,$by+21+16*$cy+8*$roll,$bz*$k*.827,51*$k,13,12);
 my $t=proj(-73+28*$roll,$ty,$tz*$k,2*$k,3,-32);
 my $fold=proj(-52,$ay-10,$az*$k*.91,44*$k,0,6);
 my $l=clamp(.49+.18*$k+.29*$v);
 my $main=blend(0xbdc0d3,$white,.18+.33*$near+.51*$l);
 my $shine=blend(0xf7dfb9,0xfffdf1,.54+.46*$roll);
 my $under=blend(0x869bca,0xffdfaf,.23+$l*.49);
 my $cold=blend(0x51638d,0xa49fa5,$inklight);
 panel($cold,$under,$e,$u,$t);
 panel($under,$main,$e,$fold,$b);
 panel($white,$main,$t,$d,$fold);
 panel($main,$under,$t,$fold,$u);
 panel($main,$shine,$r,$a,$b);
 panel($under,$cold,$b,$a,$fold);
 panel($main,$shine,$a,$d,$fold);
 panel($shine,$under,$u,$fold,$e);
 line(a(0xffffff,.91),1.37,@$r,@$a,@$d,@$t);
 edge($a,$r,$b,6,1,.171);
 edge($d,$a,$fold,5,0,.268);
 edge($t,$d,$u,7,1,.161);
 line(a(0x5b5360,.57),.89,@$u,@$e,@$b);
 for my $i(1..16){
  my $v=rr($i*71);
  my $q=pt($a,$fold,$v);
  line(a(0xffffff,.32),.5,@$q,@{pt($q,$t,.8*rr($i+31))});
 }
}
sub neck {
 my $bob=3.7*cos(.38*$f);
 my $turn=(1-2*smooth(57,63,$f)+2*smooth(82,88,$f))*$cy;
 my $tilt=5*sin($f*.167)+17*$turn;
 my $width=10*$cy;

 my $a=proj(9,2,-3-$width*.91,-47,-27);
 my $b=proj(41,7,6+$width*.87,45,-25);
 my $c=proj(74,-69+$bob,$tilt-$width*.34,-2,-25,-19);
 my $d=proj(85,-71+$bob,$tilt+5+$width*.62,14,-25,-19);
 my $e=proj(86,-42+$bob,$tilt+2+$width*.61,0,-13,-13);
 my $g=proj(118-15*$cy,-31+$bob,$tilt+28*$turn+2,0,6,-29);
 my $m=proj(61,-16+$bob,$tilt*.29,3,-13,-9);
 panel(0xc3c3c4,0x7085ac,$a,$m,$b);
 panel($white,0xe7d2ad,$a,$c,$m);
 panel(0xfff4cc,0xb0adc0,$m,$c,$d,$e);
 panel(0xd3c9b2,0x8a86a5,$b,$m,$e);
 panel(0xfff8de,0xf4b975,$g,$c,$d);
 panel(0xeeb37e,0xb55f49,$d,$e,$g);
 panel($white,0xe4e1cf,$c,$e,$d);
 line(a($white,.83),.89,@$c,@$d,@$g);
}
sub breast {
 my $l=proj(-42,-4,-29,-52,-28.88889);
 my $r=proj(-42,-4,29,52,-28.88889);
 my $b=proj(9,18,-21,-52,28.88889);
 my $d=proj(9,18,21,52,28.88889);
 my $k=proj(-11,36,0,0,28.88889);
 my $t=proj(39,-3,0,0,4);
 my $u=proj(-35,-19,0,0,-28.88889);
 my $middle=[0,0];
 panel(0xf6f4d6,0x95a1c2,$l,$r,$d,$k,$b);
 panel(0xa9b7ca,0xffe9b9,$k,$b,$l,$middle);
 panel(0x7f84a1,0xf4d4a4,$k,$d,$r,$middle);
 panel(0xf0d9be,0xe5c496,$k,$b,$middle,$d);
 panel(0xffedd3,0xd2bda1,$l,$u,$r,$t);

 line(a(0xffffff,.91),1.06,@$l,@$u,@$r);
 edge($r,$d,$middle,5,1,.097);
 edge($b,$l,$middle,5,0,.097);
 edge($d,$b,$t,10,0,.184);
}
sub packet {
 my ($w,$t)=@_;
 at(800,450,0,$w/180);
 my ($a,$b,$c,$d)=([-90,-50],[90,-50],[90,50],[-90,50]);
 my $p=[0,4];
 poly(0x47334a,-88,-48,92,-48,92,52,-88,52);
 box(lg(-86,-44,80,50,0xf5e2bb,0xfff2d7,0xdbc09c),-90,-50,180,100);
 panel(0xf8e8c3,0xf2d3a4,$a,$d,$p);
 panel(0xefe0c9,0xd5bca2,$b,$c,$p);
 panel(0xf5dfbd,0xffefcd,$d,$c,[0,-10]);
 poly(a(0xb46a4e,.28),-90,-48,90,-48,0,13+7*(1-$t));
 panel(0xfffbe9,0xf2d9b1,$a,$b,$p);
 line(a(0x8e735f,.88),.66,@$a,@$p,@$b);
 edge($a,$b,$p,13,1,.145);
 edge($d,$a,$p,7,0,.083);
 edge($b,$c,$p,7,1,.083);
 edge($c,$d,$p,13,0,.149);
 for my $j(0..258){
  my $x=174*rr($j+177)-87;my $y=96*rr(19*$j)-48;
  line(a($j%2?0xffffff:0x6a4b29,.13*rr($j*31)),.41,$x,$y,$x+2.4*rr($j),$y+.81*rr($j*71));
 }
 seal(0,0,11.8,0,1);
 end();
}
sub wake {
 my ($f,$x,$y)=@_;
 # Wind carries away motes at their real release positions.
 for my $j(0..183) {
  my $q=172*$j;
  my $u=frac(rr($q)+$f*.026);
  my $old=$f-$u*24;
  next if $old<32||$old>113;
  my ($x,$y,undef,undef,undef,$s)=pose($old);
  my $dx=($u+.02)*(rr($q+11)-.5)*213;
  my $dy=($u+.01)*(rr($q+4)-.5)*149;
  $x+=$dx; $y+=$dy+83*$u*$u;
  my $o=(1-$u)**1.27*(.59+.39*sin($j+$f*.39));
  my $r=.38+2.5*rr($q+7);
  glow(0xffac55,.53*$o,$x,$y,9*$r);
  ov(a(0xffdf85,.91*$o),$x,$y,$r);
  spark($white,$o,$x,$y,5*$r,.123) if $j%5==0;
 }
 # A tip strikes the silvery path and relights the boats.
 if($f>=57&&$f<=85){
  my $jolt=bump($f,60,4);
  my $h=shore($f)+26;
  glow(0xffe6a3,.91*$jolt,1135,$h,300,98);
  for my $i(0..167){
   my $q=$i*13;
   my $d=($f-57-4*rr($q))/(11+15*rr($q+1));
   next if $d<0||$d>1;
   my $x=1148+($d+.08)*(rr($q+4)-.5)*371;
   my $y=$h-$d*(1-$d)*(126+371*rr($q+5));
   my $a=$d*6.4*(1-$d);my $r=.74+2.1*rr($q+6);
   glow(0xffcf6a,.43*$a,$x,$y,$r*6);
   ov(a(0xffeb9a,1-$d),$x,$y,$r*.81,$r*1.31);
  }
 }
}
sub mist {
 my $f=shift;
 my $v=smooth(116,120,$f)*(1-smooth(122,136,$f));
 return if $v<.01;
 glow(0xffbd71,.9*$v,800,450,918,494);
 glow(0xfff5bf,.84*$v,800,454,581,416);
 glow(0xfff4cf,.72*$v,800,452,656,52,.03);
 for my $j(0..46){
  my $q=41*$j;
  my $x=812+886*(rr($q+6)-.5)+($f-120)*27;
  my $y=447+279*(rr($q+8)-.5)+($f-120)*17;
  my $r=131+172*rr($q+4);
  glow($j%2?$white:0xffde9e,(.072+.134*rr($q))*$v,$x,$y,$r*1.42,$r*.41,.22);
 }
 my $hide=smooth(118,120,$f)*(1-smooth(122,128,$f));
 glow(0xfff9dd,.97*$hide,800,450,908,475);
 glow(0xfff4d4,.96*$hide,800,450,517,341);
}
sub crane {
 $f=shift;
 return if $f<32;
 my ($x,$y,$yaw,$pitch,$roll,$s)=pose($f);
 wake($f,$x,$y);
 if($f<=115){
  ($sy,$cy)=(sin($yaw),cos($yaw));($sp,$cp)=(sin($pitch),cos($pitch));($sb,$cb)=(sin($roll),cos($roll));
  $close=smooth(108,116,$f);
  $inklight=smooth(51,62,$f);
  my $dir=$yaw>0?1:-1;
  my $flare=bump($f,113,2.1);
  shine(0xffb64e,.33+.25*$flare,$x,$y,$s*236,$s*134);
  at($x,$y,0,$s);
  wing($dir,0);
  tail();
  if($f<114){
   breast();
   neck();
   wing(-$dir,1);
   if($f>=111){
    _group();breast();_group(smooth(110,114,$f));
   }
  }else{
   wing(-$dir,1);
   neck();
   breast();
  }
  seal(0,0,8.7-$close*1.8,-.17*$sy,.83+.17*$cy);
  end();
  glow(0xffdca3,.22*$flare,$x,$y,269,106);
  if($f<37){
   my $o=1-smooth(32,36,$f);
   glow(0xfff4c7,$o,$x,$y,180,142);
   glow(0xfffff1,$o,$x,$y,154,92);
   glow(0xfffffe,$o,$x,$y,93,83);
  }
  if($f==115){packet(163,.79)}
 }elsif($f<=120){
  my $w=(184,238.4,304,379.2,464)[$f-116];
  packet($w,1);
 }
 mist($f);
}
1;
