use v5.32;
use strict;
use warnings;
# The tide beneath the sand. The silhouette, pectoral fins and flukes
# share a continuous bend, with gold markings riding on the moving body.
my $gold=0xffdc70;
my $dark=0x26132d;
sub hills {
 my ($base,$amp,$s,$speed,$t,$c,$shade,$lit,$seed,$level)=@_;
 my $y=sub{
  my $u=shift;
  my $x=$u+$speed*$t;
  my $q=$x*.0047*$s+$seed;
  return $base+$amp*(.77*sin($q)+.21*cos(2.28*$q)+.09*cos(4.1*$q));
 };
 my @edge;
 for(0..330){my $x=$_*5-24;push @edge,$x,$y->($x)}
 poly(vgrad($base-$amp,$base+$level,$lit,$c,$shade),-30,950,@edge,1640,950);
 line(a($gold,.76),1.9,@edge);
 for my $i (0..477){
  my $q=$i*37+$seed;my $x=-193+2010*rr($q)-$speed*$t*.74;
  my $u=rr($q+1)*$level*.76+2.7;
  my $p=$y->($x)+$u;my $w=14+rr($q+3)*113;
  my $x2=$x+$w;
  my $p2=$y->($x2)+$u;
  bez(a($lit,.14*rr($q+7)),.41+1.2*rr($q+4),$x,$p,$x+$w*.21,$y->($x+.21*$w)+$u+1,$x+$w*.74,$y->($x+.74*$w)+$u,$x2,$p2);
 }
 for my $i (0..121){
  my $q=$seed+$i*23;
  my $x=1791*rr($q+1)-190-$speed*$t;
  my $p=$y->($x)+4;
  my $w=39+185*rr($q+2);
  poly(a($shade,.18*rr($q+5)),$x,$p,$x+$w*.37,$p+74,$x+$w,$p+172,$x+78,$p+122);
 }
}
sub skyland {
 sky(0x6e1b51,0xce4051,0xff8138,0xffbd45,0xcb4a21);
 heavens(1124,147,0xffd88b,331,.71);
 disc(997,359,281,0xfffcd6,0xffdb6f,0xffc435,1);
 for my $i(0..13){
  cloud(rand(1612),rng(14,423),rng(73,369),rng(12,51),0xd74b45,0xffcb69,.38,$i);
 }
 for my $i(1..263){
  my $x=rand 1600;my $y=rand 622;
  my $w=8+rand(199);my $r=rng(.29,3.68);
  ov(a(0xfdcb74,.13*rr($i)),$x,$y,$w,$r,.05*sin($i));
 }
 mountain(vgrad(323,677,0xb62d43,0xf7a342),558,234,683,.9);
 # Cliffside pyramids and distant needles of eroded stone.
 for my $i(1..11){
  my $x=rr(13*$i)*1750-41;my $h=41+105*rr(31*$i);
  my $y=609+17*rr($i);
  my $c=blend(0x9f2943,0xd4462d,rr($i*43));
  poly($c,$x-$h,$y,$x,$y-$h,$x+$h,$y);
  poly(0xf99a42,$x+$h,$y,$x,$y-$h,$x+.39*$h,$y);
  for my $q(0..18){
   my $v=$q/19;
   line(a(0x7e2842,.38),.81,$x-$h*$v,$y-$h*(1-$v),$x+$h*$v,$y-$h*(1-$v));
  }
 }
 glow(0xff963d,.83,872,586,1214,145);
}
sub whale {
 my ($t,$lift)=@_;
 my $q=sin($t*10-2.1);my $r=cos(7*$t);
 my $y1=61+38*$q;my $y2=21+73*$q;
  my $back="M397 -23 C367 -109 188 -139 37 -121 C-83 -105 -162 -73 -219 -44 C-308 -7 -425 ".($y1-44)." -517 ".($y2-8)." L-517 ".($y2+9)." Q-449 ".($y1+18)." -316 ".($y1+19)." Q-225 71 -91 79 C114 159 373 113 397 -23Z";
 # Blades of the tail and the opposite fin.
 at(-508,$y2,.22*$q+.24);
 path(lg(-41,-90,-51,90,0x70415a,0x150e26,0x190f21,0xbc6c46),'M36 -11 Q-47 -26 -143 -151 Q-144 -53 -54 4 Q-119 41 -106 143 Q-58 44 36 8Z');
 draw(0xf5a357,2.3,'M0 -19 Q-84 -54 -143 -151 M-105 142 Q-52 39 33 8');
 for my $i(0..19){
  my $u=$i/19;
  bez(a($gold,.42),1.2,0,0,-61,$u*38-2,-84-27*$u,56+18*$u,-96,124);
  bez(a(0xffc76c,.31),1.3,-9,0,-68,-25+19*$u,-112,-59+14*$u,-141,-139);
 }
 end();
 at(181,-46,-.3+.28*$r);
 path(lg(0,-153,-80,0,0xc26948,0x2a192e,0x150f24),'M8 38 C7 -23 -94 -99 -151 -165 Q-179 -161 -114 -64 Q-57 8 6 64Z');
 end();
 # The body changes curvature through the peduncle, keeping the head massive.
 path(lg(-71,-118,-28,148,0x934040,0x432241,0x231936,0x160e22,0x492139),$back);
 cut($back);
 for my $i (0..1645){
  my $u=rr(11*$i);my $x=942*rr($i+11)-515;my $y=287*rr(37*$i)-129;
  my $c=rr($i+17)>.7?0xffad5e:0xb4b7ca;
  ov(a($c,.24*$u),$x,$y,.31+3.3*$u**4,.32+2*$u**4);
 }
 for my $j (0..25){
  my $y=22-4.8*$j;
  bez(a(0xffbb84,.12),.72+2*rr($j),-512,$y2+$j*.42,-313,$y1+26,7,$y-14,233,$y);
 }
 # A gold map of stellar currents on the flank.
 for my $i (1..192){
  my $x=-360+691*rr(41*$i);
  my $y=87*rr(61*$i)-79;
  my $c=blend(0xf08238,$gold,rr(31*$i));
  ov(a($c,.61),$x,$y,.88+1.9*rr(29*$i));
  spark($gold,.91,$x,$y,7+5*rr($i),.31) if $i%16==0;
 }
 for my $k (0..5){
  my @xy;
  for my $j(0..66){
   my $u=$j/66;my $x=-316+475*$u;
   my $y=lerp($y1*.61,-81,$u)+18*sin(9*$u+$k*.21)+3*$k;
   push @xy,$x,$y;
  }
  line(a(0xffc76e,.73),$k%3==0?1.8:.82,@xy);
 }
 for my $i(0..16){
  my $x=-171+8*$i;my $y=-52+6.4*$i;
  ov(a($gold,.74),$x,$y,1.8);
 }
 for my $r (19,36,44,52){ring(a($gold,.84),1.1,59,-33,$r,$r*.92,-.11)}
 for(0..19){
  my $a=TAU*$_/20;
  line($gold,1.1,59+24*cos($a),-33+22*sin($a),59+69*cos($a),-33+61*sin($a));
 }
 spark($gold,.92,59,-33,31,.28);
 end();
 # A creased throat with a gleaming lower lip.
 my $chin='M-126 67 Q65 96 231 3 Q304 -25 395 -24 C396 73 281 123 157 124 Q9 121 -126 67Z';
 path(vgrad(-32,139,0xaf5760,0xb95a52,0xfcad5c,0xffdd8a),$chin);
 cut($chin);
 for my $j(0..19){
  my $u=$j/19;
  my $x=177+$u*235;my $v=159*$u;
  bez(a(0x702441,.69),3,$x,-39,$x+19,28,$v-85,114,$v-129,122);
  bez(a(0xfde68c,.61),1.4,$x+2,-39,$x+24,27,$v-71,117,$v-129,124);
 }
 end();
 draw($dark,4.2,'M156 36 C241 13 315 -26 397 -23');
 draw(a(0xdda993,.93),1.6,'M211 15 Q315 -26 389 -21');
 draw(0xffdf8e,2.23,"M-511 $y2 C-426 ".($y1-44)." -302 -7 -219 -44 C-162 -73 -83 -105 37 -121 C188 -139 367 -109 397 -23");
 for(0..18){
  my $u=rr(47*$_);my $x=254+$u*117;my $y=-76+$u*38+11*rr(21*$_);
  ov(0x5f344a,$x,$y,4+rr($_)*4,3);
  ov(0xe9985e,$x-1,$y-2,2+rr($_)*2,1.6);
 }
 glow(0xf99044,.65,220,-22,52,27);
 ov(0x160e26,217,-21,23,13,-.26);
 jewel(222,-22,8.4,0xf6b539,0x672a30,0xffffbf);
 draw(0xd59564,2.2,'M200 -11 Q219 1 243 -21');
 # Pectoral fin follows the rising crest, a soft flex at the tip.
 at(135,29,-.14+.296*$r,.89);
 my $p=148+32*$q;
 my $s="M21 -7 C-15 87 -171 150 -260 $p Q-211 111 -161 88 Q-73 -7 21 -7";
 path(lg(-147,53,-91,179,0x261938,0x160e22,0xd66b46,0xffbd72),$s);
 draw(a($gold,.81),2.5,$s);
 for my $i(0..16){
  my $u=$i/16;
  bez(a(0xffcf87,.29),1.46,-12,13,-76,42+$u*36,-144,82+$u*58,-252,$p);
 }
 for(1..24){ my $u=rr(29*$_);ov(a($gold,.62),-185*$u,21+90*$u+21*rr($_),1+2.2*rr(17*$_)) }
 end();
}
sub palm {
 my ($x,$y,$s,$t,$seed)=@_;
 at($x,$y,0,$s);
 path($dark,'M-8 0 Q7 -116 -57 -273 Q-1 -242 12 0Z');
 for my $i(0..10){
  my $q=$seed*77+$i*13;
  my $u=rr($q);my $l=69+101*rr($q+1);my $d=($i%2?1:-1);
  my $h=171*$u+8;my $bend=28*sin($t*4+$q);
  my @xy;
  for my $j (0..62){
   my $v=$j/62;my $k=$j%2==0?-1:1;
   my $x=-53+$l*$v*$d;
   my $y=-257-$h*2.23*$v+(.73*$h+94+$bend)*$v*$v;
   my $r=$d==1?0:PI;
   my $a=atan2(-$h*2.23+2*(.73*$h+94+$bend)*$v,$d*$l);
   my $s=sin($v*PI);
   blade($dark,$x,$y,$a+$k*.96,9+19*$s+rr($q+$j)*7,1.56+2.64*$s,$d*7);
   push @xy,$x,$y;
  }
  line($dark,3.8,@xy);
 }
 ov($dark,-55,-241,17,29);
 for(1..16){my $x=-57+26*rr($_);ov($dark,$x,-238+24*rr(7*$_),6,9)}
 end();
}
sub caravan {
 my ($x,$y,$s,$t,$p)=@_;
 at($x,$y,0,$s);
 for my $k(0..3){
  my $v=$k%2;my $a=sin(13*$t+PI*$v+2.39*int($k/2)+$p);
  my $x=$k<2?16:-26;
  my $h=-29-3*cos(13*$t+$k*1.3);
  my $d=$x+11*$a;
  line($dark,4,$x,-42,$d,$h,$x+15*$a,-5);
  ov($dark,$x+15*$a,-4,5.6,2.1);
 }
 my $dy=2*sin(23*$t+$p);
 at(0,$dy);
 path($dark,'M-37 -39 Q-40 -75 -24 -71 Q-4 -111 9 -72 Q23 -70 29 -58 Q36 -48 48 -86 Q54 -107 62 -98 L78 -91 75 -84 58 -86 Q52 -29 31 -38 Q-5 -31 -37 -39Z');
 line($dark,2.1,-32,-57,-45,-29);
 path($dark,'M-10 -76 Q-13 -100 0 -107 Q13 -103 13 -67Z');
 ov($dark,2,-109,6.1);
 box(0xcc5833,-19,-69,34,17);
 line($gold,1.21,-18,-55,14,-55);
 end();end();
}
sub paint {
 my $t=shift;
 unless(_cache(0)){srand(389);skyland();_cache(0,1)}
 hills(627,49,1,65,$t,0xd85726,0x91283c,0xffb44d,14,134);
 my $u=smooth(.017,.534,$t);
 my $x=441+685*$t;my $y=708-405*sin(.926*PI*$t+.18);
 my $s=.91+.262*sin(PI*$t);
 my $a=-.46*cos(PI*$t)-.11;
 glow(0xffb352,.51,$x,$y,776,371);
 at($x,$y,$a,$s);
 whale($t,$u);end();
 # Streaming ribbons of sand pour away from the flanks.
 for my $j(0..95){
  my $q=31*$j;
  my $d=-321+451*rr($q);
  my $z=6+66*rr($q+1);
  my $px=$x+$s*($d*cos($a)-$z*sin($a));
  my $py=$y+$s*($d*sin($a)+$z*cos($a));
  my $o=smooth(.09,.36,$t)*smooth(.92,.5,$t)*rr($q+3);
  my $h=83+316*rr($q+4);
  fibre(a(0xffc059,.59*$o),.43+5*rr($q+5),$px,$py,$px-8,$py+$h*.37,$px-47,$py+$h*.74,$px-81,$py+$h);
  for(0..6){
   my $v=frac($t*1.29+rr($q+$_));
   ov(a(0xffe276,$o),$px-$v*$v*109,$py+$v*$h,1.2,1+2.7*$v);
  }
 }
 hills(680,64,.74,131,$t,0xf17d2c,0x942435,0xffce65,5,154);
 # Ballistic grains and suspended plumes from the breach point.
 for my $j(0..1152){
  my $q=47*$j;my $p=$t*2.16-rr($q+2)*.45+.11;next if $p<=0||$p>1;
  my $r=rr($q);
  my $x1=478+(rr($q+4)-.41)*(837+674*$p)-73*$p;
  my $y1=702-1647*$p*(1-$p)*$r**2;
  my $o=sin($p*PI)*.89;
  my $c=blend(0xe35722,0xffdf75,rr($q+7));
  if($j%7==0){glow($c,.19*$o,$x1,$y1,45+33*$r,83)}
  ov(a($c,$o),$x1,$y1,.5+3*$r,1.1+2*rr($q+1));
 }
 # A second shower follows the plunging head.
 for my $j(1..1324){
  my $q=71*$j;my $p=($t-.796)*2.67-.33*rr($q+2);next if $p<=0;
  my $x=1375+($p+.37)*(rr($q+3)-.5)*911;
  my $h=1051*rr($q+5);
  my $y=707-($p*(1-$p))*$h;
  my $c=blend(0xffbf43,0xe0481f,rr($q));
  if($j%9==0){glow($c,.31,$x,$y,59,43)}
  ov(a($gold,.83),$x,$y,1.17+rr($q+4)*3,1.8+4*rr($q+7));
 }
 hills(754,36,.72,222,$t,0xc44323,0x52152e,0xf38428,2,119);
 for my $j(0..6){
  my $x=259+151*$j-122*$t;
  my $q=($x+222*$t)*.0047*.72+2;
  my $y=751+36*(.77*sin($q)+.21*cos(2.28*$q)+.09*cos(4.1*$q));
  ov(a(0x501128,.62),$x-24,$y+5,57,3,-.1);
  caravan($x,$y,.42+.24*rr($j*81),$t,$j*11);
 }
 hills(856,43,.53,361,$t,0x7f1734,0x2e102a,0xae3929,9,158);
 for my $i(0..3){
  my $x=-19+218*rr($i)-156*$t;
  my $y=884+97*rr($i+5);
  palm($x,$y,.73+.97*rr(73*$i),$t,37*$i);
 }
 palm(1835-$t*222,903,1.067,$t,174);
 motes($t,173,42,0xffcd69,2.4,-667,61,.82,0);
 return (.63,1.22,.59,.4,.43);
}
1;
