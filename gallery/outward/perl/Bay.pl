use v5.32;
use warnings;
use strict;
my $bone=0xfff4ca;
my $lamp=0xffb955;
my $ember=0xf16c36;
my $slate=0x121532;
my $haze=0x486ac1;
my $silver=0xa8ddff;
sub night {
 sky(0x080e30,0x153670,0x495fa1,0xf1908a,0x331e4f);
 # A diagonal wash of concentrated stars rather than an even field.
 for my $j(0..198) {
  my $x=rng(300,1730);my $y=rng(136,428)-.17*$x;
  my $z=rand();
  glow(pick(0x604697,0x486eb8,0x207893),.044+$z*.031,$x,$y,66+92*$z,21+43*$z,-.31);
 }
 for my $j(0..3252){
  my $x=1600*rand();my $y=624*rand();
  $y=rng(168,420)-.17*$x if $j%3==0;
  my $c=pick($silver,0x94cdea,0xf4eef8,0xfdcdb8);
  my $r=.38+1.34*rand()**7;
  ov(a($c,.22+.69*rand()),$x,$y,$r);
  if($r>1.51){
   glow($c,rand(.54),$x,$y,$r*6);
   spark($c,.66,$x,$y,$r*4,.18);
  }
 }
}
sub orb {
 my ($x,$y,$r,$f)=@_;
 glow(0x3c75ce,.72,$x,$y,$r*4.85);
 glow(0xbcceef,.77,$x,$y,$r*2.7);
 glow(0xffd58c,.83,$x,$y,$r*1.62);
 at($x,$y,.029*sin(.028*$f),$r/240);
 my $rim=smooth(10,33,$f);
 my $c1=blend(0x4087c2,0xfff7ce,$rim);
 my $c2=blend(0x8eebff,0xffdfa4,$rim);
 my $shade=blend(0x315694,0xd6a66c,$rim);
 ov(rg(-52,-68,343,$bone,$c1,$c2,0xfff6cc),0,0,240);
 cut('M0 -240 C132.55 -240 240 -132.55 240 0 C240 132.55 132.55 240 0 240 C-132.55 240 -240 132.55 -240 0 C-240 -132.55 -132.55 -240 0 -240Z');
 # Mare, rings, radial strokes and crater shadows in the moon's paper.
 for my $j(0..17){
  my $x=214*cos($j*21)*(.48+.58*rr(31*$j));
  my $y=206*sin($j*21)*(.46+.54*rr($j+17));
  for my $i(0..46){
   my $q=527*$j+$i*19;
   my $v=rr($q+6);
   my $z=rr($q+1)*TAU;
   my $u=$x+61*$v*cos($z);my $b=$y+49*$v*sin($z);
   my $s=4+39*rr($q+17)**2;
   ov(a($shade,.017+.043*rr($q+2)),$u,$b,$s,$s*(.42+.48*rr($q+12)),.44);
  }
 }
 for my $i(1..947){
  my $q=$i*39;my $p=TAU*rr($q+9);my $d=237*sqrt(rr($q+3));
  my $x=$d*cos($p);my $y=$d*sin($p);
  my $s=.36+18.2*rr($q+11)**9;
  my $b=$s*(1-.63*($d/240)**3);
  my $c=blend($shade,$bone,rr($q+5)*.41);
  ov(a($c,.27),$x,$y,$b,$s,$p);
  ring(a(0xfffddc,.41),.6+.041*$s,$x+.09*$s,$y+.18*$s,$b,$s,$p) if $s>2.9;
  if($s>16){
   for my $k(0..19){
    my $th=$k*7.2;
    fibre(a(0xfff9ca,.31),1.9,$x,$y,$x+28*cos($th),$y+28*sin($th),$x+37*cos($th),$y+37*sin($th),$x+56*cos($th),$y+56*sin($th));
   }
  }
 }
 glow(0xfff8ce,.47,-41,-43,232);
 glow(0xfff4ca,.44,152,148,145);
 end();
 ring(a(0xfffad5,.84),4.3,0,0,237.7);
 ring(a($silver,.48),2.6,0,0,243.5);
 end();
}
sub highwind {
 my ($f,$h,$x,$y,$r)=@_;
 for my $i(0..24){
  my $q=$i*71;
  my $u=-190+2091*rr($q)+.74*$f;
  my $v=$h-37-201*rr($q+2);
  my $bump=bump($u,$x,306)*bump($v,$y+$r*.64,$r);
  my $c=blend(0xb9bce2,0xffdc9c,$bump);
  my $k=rr($q+4);
  cloud($u,$v,101+238*$k,7+18*$k,0x303775,$c,.38+.29*$bump,$q);
 }
 for my $j(0..64){
  my $q=$j*21;my $z=rr($q);
  my $u=rr($q+3)*1843-127+$f*.59;
  my $v=$h-76-277*$z;
  my $d=48+151*rr($q+2);
  fibre(a(0xffd8b1,.27*rr($q+5)),1+6*rr($q+1),$u,$v,$u+$d*.41,$v+2,$u+$d*.59,$v-6,$u+$d,$v-6);
 }
}
sub belltower {
 my ($x,$y,$k,$c,$seed)=@_;
 at($x,$y,0,$k);
 box(hgrad(-41,41,$c,0x2c2446,0x17122c),-39,-145,78,145);
 box(0x100f26,20,-145,19,145);
 for my $i(0..5){
  my $v=-123+$i*21;
  box(0x191431,-19,$v,22,9);box($lamp,-16,$v+1,11,5);
 }
 box(0xa26660,-51,-161,101,12);
 box(0x14112a,-54,-153,108,6);
 box(0x1d1432,-46,-236,92,76);
 for my $i(-1..1){
  at($i*27,-207);
  path(vgrad(-19,41,$ember,$lamp,$bone),'M-9 42 L-9 -7 Q0 -33 9 -7 L9 42Z');
  line(0x612839,2.1,0,-13,0,41);end();
 }
 glow($lamp,.59,0,-197,116);
 box(0x0e112a,-57,-236,114,11);
 for my $i(-6..6){line(0x13102b,2,8*$i,-171,8*$i,-145)}
 line(0xffb765,1.7,-53,-171,53,-171);
 path(lg(-38,-283,53,-246,0x425483,0x182043,0x120d2a),'M-61 -233 Q-14 -267 0 -344 Q19 -259 61 -233Z');
 draw(0xb5c9e7,2,'M-61 -233 Q-14 -267 0 -344');
 for my $j(-6..6){bez(a(0x92acdd,.49),1.2,0,-313,5*$j,-276,5*$j,-254,8*$j,-237)}
 line(0x0d1132,2.8,0,-325,0,-367);
 jewel(0,-349,6,$lamp);
 glow($lamp,.72,0,-349,26);
 end();
}
sub observatory {
 my ($x,$y,$s)=@_;
 at($x,$y,0,$s);
 my $pink=0xff9562;
 box(hgrad(-146,146,0x242043,0x723951,0x201c3b),-135,-87,270,95);
 for my $j(-7..7){
  at(17*$j,-58);
  path(vgrad(0,36,$ember,$bone),'M-4 35 L-4 5 Q0 -9 4 5 L4 35Z');
  end();
 }
 box(0x1a1736,-151,-91,302,14);
 path(vgrad(-166,-82,0x5575ac,0x203360,0x141937),'M-144 -88 Q-109 -95 -82 -158 L82 -158 Q109 -99 144 -88Z');
 line($silver,2,-148,-92,-106,-103,-82,-158,82,-158);
 box(hgrad(-76,76,0x1a1a38,0x674157,0x161531),-76,-228,152,82);
 for my $i(-4..4){
  my $d=$i*.319;
  at(72*sin($d),-222,0,cos($d),1);
  path(vgrad(-11,59,$ember,$lamp,$bone),'M-6 58 L-6 5 Q0 -11 6 5 L6 58Z');
  line(0x732c3a,2,0,1,0,61);
  end();
 }
 box(0x18142e,-97,-233,194,13);
 path(lg(-73,-279,71,-202,0x7370a2,0x2e4576,0x171938),'M-91 -229 C-91 -351 91 -351 91 -229');
 for my $j(-7..7){
  my $w=$j*13;
  bez(a($silver,.56),1.27,0,-320,$w*.61,-320,$w,-285,$w,-231);
 }
 draw(a($silver,.84),2.8,'M-91 -229 C-91 -351 91 -351 91 -229');
 for my $j(-1,1){
  my $x=118*$j;
  box(0x221737,$x-16,-146,32,96);
  box(0xe78747,$x-6,-132,11,43);
  poly(0x241833,$x-23,-143,$x,-207,$x+23,-143);
  line($silver,2,$x-23,-143,$x,-207);
  jewel($x,-209,4,$lamp);
 }
 line(0xd19760,3,0,-318,0,-353);
 jewel(0,-339,11,$lamp);
 glow($lamp,.73,0,-339,41);
 glow($ember,.39,0,-196,147,72);
 end();
}
sub cove {
 my ($f,$h)=@_;
 my $k=1.13/(1+.0027*($f-46));
 my $s=$k*.74;
 glow(0xeb8b95,.82,989,$h-41,1841,187);
 for my $i(0..3){
  my $a=blend(0x474881,0x171738,$i/3);
  at(785,$h,0,$s*(1+.09*$i),$s);
  my @ridge;
  for my $j(-402..402){
   my $x=$j*3.5;
   my $y=-109+30*$i-52*sin($x*.0062+7*$i)*sin($x*.0112+163*$i)-23*sin(.028*$x-13*$i)-18*rr($j+171*$i);
   $y+=84*bump($x,-94,381);
   push @ridge,$x,$y;
  }
  poly(vgrad(-183,0,$a,0x342a56),-1470,52,@ridge,1460,45);
  line(a(0xc5c4e8,.26),1.2,@ridge);
  end();
 }
 glow(0xe7a0b7,.43,856,$h-37,1355,96);
 for my $d(-1,1){
  at(785,$h,0,$k*$d,$k);
  my $town=$d==1?1:.56;
  my $e=$d==1?89:211;
  for my $row(0..2){
   my $c=blend(0x24204c,0x0c1431,.43*$row);
   my @shore;
   for my $j(0..65){
    my $q=$e+89*$j+71*$row;
    my $x=129+$row*38+11*$j+11*rr($q);
    my $p=smooth(102,540,$x);
    my $y=-8-($town*(59-$row*19)+25*sin($x*.021))*$p+rr($q+7)*14;
    push @shore,$x,$y;
   }
   poly($c,@shore,879,24,129,13);
   if($row==0){
    if($d==1){
     belltower(574,-31,.69,$c,$e);
     belltower(302,-24,.26,$c,$e+9);
    }else{
     observatory(476,-33,.469);
    }
   }
   for my $j(0..65){
    my $q=$e+113*$j+317*$row;
    my $x=$shore[$j*2];my $y=$shore[$j*2+1];
    my $s=smooth(102,336,$x);
    my $w=7+12*rr($q)*$s;
    my $v=$y-(7+29*rr($q+7))*$s;
    my $p=blend($c,0x623a4e,rr($q+11)*.49);
    box($p,$x,$v,$w,$y-$v+4);
    poly($c,$x-4,$v+1,$x+$w*.5,$v-$w*.58,$x+$w+4,$v+1);
    line(a($silver,.56),.94,$x-4,$v,$x+$w*.5,$v-$w*.59);
    for my $i(0..3){
     my $m=$i+21*$q;
     my $u=$x+$w*(.2+.59*($i%2));
     my $z=$v+3+8*int($i/2);
     next if $z>$y||rr($m)<.21;
     box(blend($ember,$bone,rr($m+2)),$u,$z,2.43,3.68);
     glow($lamp,.47,$u,$z,9.8) if $i==0;
    }
    pine($x,$y,26+49*$s,0x12152e,$q,a($silver,.43)) if ($j+$row)%11==4;
   }
  }
  for my $j(0..87){
   my $q=$e+41*$j;
   my $x=116+783*rr($q);
   glow($ember,.52,$x,-6,13);
   ov(a($bone,.86),$x,-4,1.79);
  }
  end();
 }
}
sub trail {
 my ($x,$y,$w,$intensity,$f,$seed,$c)=@_;
 return if $intensity<.003||$w<1;
 my $b=clamp($intensity);
 glow($c,.29*$b,$x,$y+$w*.38,$w*1.39,$w*.84);
 for my $i(0..47){
  my $q=$i*53+$seed;
  my $u=rr($q);my $a=$f*.071+$i*13;
  my $px=$x+($u*.59+.11)*$w*(2*rr($q+1)-1)+.16*$w*sin($a);
  my $py=$y+($u*1.79+.039*sin(2*$a))*$w;
  ov(a(blend($c,$bone,rr($q+7)),$b*(1-$u)*(.34+.28*cos($a+.57))),$px,$py,(.064+.19*rr($q+4))*$w,.41+.017*$w);
 }
}
sub sailboat {
 my ($f,$x,$y,$s,$q,$dir,$light,$flag)=@_;
 my $t=$f*.083;
 my $v=$q+$t*(.39+rr($q+7));
 my $k=$s*(.87+.18*cos($v*.44));
 $y+=sin($v)*2.34*$s;
 return if $x<-170*$k||$x>1600+170*$k||$y>1050+211*$k;
 glow(0x040a26,.84,$x,$y,$k*151,$k*25);
 trail($x-23*$dir*$s,$y,76*$s,$light,$f,$q,$lamp);
 at($x,$y,.034*sin($v+.7),$dir*$s,$s);
 for my $i(0..26){
  my $p=$i*53+$q;
  my $u=rr($p+12);my $a=$f*.054+7*$i;
  my $x=164*(rr($p)-.5)+11.2*sin($a);
  my $y=2+63*$u;
  ov(a(0x08112a,(1-$u)*.66),$x,$y,6+21*rr($p+8),.54+2.8*rr($p+4));
 }
 # Ribs carry curved cloth. Tension varies with the wake.
 my $silk=blend(0xffbf4e,0xffedb3,rr(13*$q));
 my $sail=blend(0x285789,$silk,$light);
 my $s2=blend(0x101c44,0xb14329,$light);
 my $peak=$flag?-179:-128;
 at(0,-4,0,1,$flag?1:.68);
 if($flag){
  line(0x0d112c,2.1,-49,-14,-49,-109);
  line(a($silver,.81),1,-47,-16,-47,-109);
  line(0x33213b,1.5,-112,-31,-46,-109,1,-167);
  path(lg(-70,-99,-44,-11,$sail,$s2),'M-53 -107 Q-59 -67 -89 -45 L-53 -36Z');
  draw(a($bone,.58),1,'M-53 -107 Q-59 -67 -89 -45 L-53 -36');
 }
 line(a(0x1b1433,.95),1.46,-99,-24,0,-178,99,-39);
 line(0x0c102b,4,0,-15,0,-185);
 line(a($silver,.82),1,1,-17,1,-182);
 my $bend=67+9*sin($t*.96+$q);
 my $p=3.4*sin($v*1.2);
 form(lg(3,-147,74,-51,$sail,blend($sail,$s2,.19),$s2),5,-168,31,-129,$bend,-81,74,-45,44,-42,23,-35,5,-39);
 bez(a($bone,.84),2,5,-168,31,-129,$bend,-81,74,-45);
 for my $j(1..6){
  my $u=$j/7;my $x=lerp(3,69,$u);
  my $v=-168+123*$u;
  bez(a(0x472a41,.47),1.45,5,$v,8,$v+3,$x-11,$v+.8*$p,$x,$v);
  bez(a(0xffcea1,.4),1,5,$v+1,8,$v+4,$x-11,$v+.8*$p+1,$x,$v+1);
 }
 my $mast=$flag?-44:-61;
 form(lg(-43,-55,-8,-137,$s2,$sail),-4,-159,-21,-126,$mast,-89,$mast,-57,-26,-53,-18,-51,-5,-47);
 line(a($bone,.71),1,-4,-149,-4,-40);
 if($flag){
  line(a(0x0b0e23,.89),1,-96,-34,0,-150);
  line(a($silver,.56),.83,-90,-28,0,-150);
  if($q%3!=1){
   for my $j(0..10){
    my $p=$j/10;
    my $x=101*$p;
    my $y=-154+111*$p+21*$p*(1-$p);
    my $o=clamp($light+.1*sin(.19*$f+$j));
    glow($j%3?$lamp:$ember,.8*$o,$x,$y,9.7);
    ov(blend(0x291328,$j%3?$bone:0xff6428,$o),$x,$y,1.8,2.3);
   }
  }
  if($q%3==1){
   draw(a(0xf4ad5e,.74*$light),1.6,'M-88 -47 L-57 -89 -54 -39');
   for my $k(0..3){line(a($bone,.61),1.25,-53,-39-$k*17,-59-8*$k,-47-$k*11)}
  }
 }
 form(0xe54d39,0,-182,-12,-179+$p,-21,-187-$p,-35,-181+$p,-23,-176-$p,-9,-169+$p,0,-172);
 end();
 my $hull='M-103 -26 Q15 -10 114 -49 Q77 -12 64 -3 Q27 6 -73 0Z';
 path(lg(-55,-29,22,10,0x732034,0x43142d,0x140f27,0x080e28),$hull);
 draw(a(0x9cb4d8,.73),1.4,$hull);
 draw(0x0d1028,4.8,'M-103 -26 Q15 -10 114 -49');
 draw(a($lamp,.73),1.85,'M-103 -26 Q15 -10 114 -49');
 for my $i(0..11){
  my $u=$i/12;
  my $x=-79+177*$u;
  my $y=-27-19*$u*$u;
  line(0x171128,1,$x,$y+7,$x,$y-12);
  if($i%2==1){
   my $g=$light*(.88+.12*cos($i+$v));
   glow($ember,$g,$x,$y-12,18);
   ov(blend(0x24305b,$bone,$g),$x,$y-12,2.9,3.73);
  }
 }
 draw(0x0d1732,1.3,'M-93 -39 Q0 -26 93 -53');
 path(0x16112a,'M-71 -22 L-67 -46 -27 -50 -21 -21Z');
 box(hgrad(-66,-32,blend(0x141d3a,$ember,$light),blend(0x29355f,$bone,$light),blend(0x141d3a,$ember,$light)),-64,-43,35,17);
 line(0x140e28,3,-46,-22,-46,-50);
 line(0x120c28,5,-74,-45,-25,-50);
 for my $i(0..2){
  my $x=-18+18*$i;
  my $y=-24-4*$i;
  line(0x16112a,4.3,$x,$y,$x-1,$y-13);
  ov(0x161126,$x,$y-16,3.8);
  line(a($lamp,$light),1,$x-2,$y-11,$x-2,$y-6);
 }
 my $a=$light*(.91+.09*cos($f*.18+$q));
 if($q%2==0){
  for my $i(0..6){
   my $x=38+$i*6;
   ov(blend(0x281127,$lamp,$light),$x,-18-.1*$i,1.3);
  }
 }
 glow($ember,.78*$a,-48,-33,89,71);
 glow(0xffc76a,.61*$a,-48,-37,36,31);
 glow($lamp,.94*$a,0,$peak-5,26);
 ov(blend(0x352959,$bone,$a),0,$peak-5,3.3);
 for my $j(1..24){
  my $u=frac(rr($q+31*$j)+.029*$f);
  ov(a($silver,.85*(1-$u)),92-211*$u,2+4*sin($j+.17*$f),3+13*rr($j+$q),.24+.98*rr($j*7));
 }
 end();
}
sub fleet {
 my ($f,$h)=@_;
 my @boats;
 for my $j(0..20){
  my $q=62*$j;
  my $distance=124+rr($q)*337;
  my $x=(rr($q+7)-.5)*1664;
  push @boats,[$distance,$x,rr($q+8)>.5?1:-1,$q,.28+rr($q+9)*.34];
 }
 push @boats, [138,668,-1,27,.83],[119,-836,1,68,.69],[96,-328,1,451,.68],[79,224,-1,421,.62],
  [63,541,-1,922,1.12],[52,-703,1,74,1.11],[36,982,-1,24,.83],[65,14,-1,447,.59],
  [41,-183,1,548,.61];
 for my $b(sort {$b->[0]<=>$a->[0]}@boats){
  my ($d,$u,$dir,$q,$k)=@$b;
  my $z=$d+($f-60)*.9;
  next if $z<4;
  my $m=$d/$z;
  my $x=800+$u*$m+$dir*(.42+.22*rr($q+3))*($f-60);
  my $y=$h+9761/$z;
  next if $y>1180;
  my $s=62.5*$k/$z;
  my $l=57+abs($u-338)*.021+rr($q+31)*2.41;
  my $charge=.95*smooth($l,$l+4.84,$f);
  my $glow=.31+.43*rr($q+2);
  $glow=.083 if $d<150;
  my $light=min(1,$glow+$charge);
  sailboat($f,$x,$y,$s,$q,$dir,$light,$k>.69);
  if($d<=150 && $f>$l && $f<$l+15){
   my $p=($f-$l)/15;
   my $a=sin(PI*$p)**2;
   glow(0xffcf67,.56*$a,$x,$y-$s*44,208*$s,113*$s);
   spark($bone,$a,$x,$y-$s*($k>.69?184:132),27*$s,.08);
  }
 }
}
sub sea {
 my ($f,$h,$x,$y,$r)=@_;
 return if $h>=899;
 my $t=$f/143;
 _water($h,.61,19.2,16*$t,0x0b1741,.29,.37);
 box(vgrad($h,914,a(0x1c4f84,.2),a(0x0c2a54,.24),a(0x04113a,.46)),0,$h,1600,900-$h);
 # Long broken moon path, displaced by the passing swells.
 glow(0x5a9fc9,.51,$x,742,530,327);
 glints($t,912,789,947,$h,901-$h,597,0x9bd5ff,.59);
 glints($t,955,$x,197,$h,901-$h,556,0xffdca5,.91);
 glints($t,851,$x,103,$h,901-$h,324,0xfffce1,.98);
 for my $i(0..622){
  my $q=$i*31;
  my $x=rr($q+6)*1715-61;
  my $p=rr($q);
  my $y=$h+(951-$h)*$p;
  my $z=$q+$t*10.2;
  my $k=.28+.76*$p;
  my $a=sin($z)*16;
  my $c=$i%3?0x121838:$silver;
  my $w=9+121*rr($q+4)*$k;
  fibre(a($c,(.22+.16*cos($z))*$k),1.2+3*$k,$x+$a,$y,$x+$w*.37,$y+2,$x+$w*.67+$a,$y-4,$x+$w+$a,$y+1);
 }
 my ($bx,$by)=pose($f);
 my $near=bump($f,60,12);
 trail($bx,$h+11,97+41*$near,.21+.71*$near,$f,321,$bone) if $f>39;
 if($f>=59&&$f<=99){
  for my $j(0..4){
   my $p=($f-59-1.3*$j)/34;
   next unless $p>0&&$p<1;
   my $l=$p*1461;
   my $cx=1158-69*$p;
   my $cy=$h+42+97*$p;
   my $fade=(1-$p)**1.7;
   ring(a(0xffcf6e,.72*$fade),1.6,$cx,$cy,$l,41*$p);
   for my $i(0..96){
    my $q=19*$i+43*$j;
    my $x=$cx+$l*cos($q);
    my $y=$cy+41*$p*sin($q)+13*rr($q+41);
    next if $x<0||$x>1600;
    glow($lamp,.28*$fade,$x,$y,47,13);
    ov(a($bone,.94*$fade),$x,$y,4.6,1.29);
   }
  }
 }
 fleet($f,$h);
}
sub roofs {
 my ($f,$h)=@_;
 for my $layer([111,-695,.95,132],[92,687,1.06,155],[70,-589,.98,96],[48,564,1.19,426],[26,-482,1.15,75],[14,537,1.26,617],[3,-308,1.12,118]){
  my ($d,$x,$k,$q)=@$layer;
  my $z=$d+$f-54;
  next if $z<12;
  my $u=800+($x*($d+42))/$z;
  my $y=$h+(29000+170*$d)/$z;
  my $s=73*$k/$z;
  next if $u+357*$s<0||$u-357*$s>1600||$y-282*$s>905;
  my $side=$x<0?1:-1;
  at($u,$y,0,$side*$s,$s);
  my $c=blend(0x141737,0x602543,rr($q)*.66);
  # A tall flue and its curling chimney smoke.
  my $ch=124+73*rr($q+14);
  for my $i(0..35){
   my $v=frac($i/36+$f*.013);
   my $a=$f*.068+17*$v;
   glow(0x8dbced,.093*(1-$v),-112-$v*71+$v*13*sin($a),-$ch-217*$v,19+45*$v,27+27*$v);
  }
  box(hgrad(-137,-86,$c,0x6b3d51,0x161734),-137,-$ch,51,$ch);
  box(0x0e122c,-141,-$ch-6,61,13);
  line(0x949abe,2,-143,-$ch-5,-79,-$ch-5);
  for my $j(0..8){line(a(0x13142e,.66),1.6,-137,14*$j-$ch,-86,14*$j-$ch)}
  box(hgrad(-281,231,$c,0x542239,0x27122b),-284,-21,528,526);
  my $roof='M-323 -131 L128 -113 283 52 -284 33Z';
  my $r=blend(0x301638,0x8c3541,rr($q+31));
  path(lg(-91,-118,10,37,0x37497c,$r,0x12112d),$roof);
  cut($roof);
  for my $i(0..11){
   for my $j(-17..16){
    my $u=$j*22+$i*9;
    my $v=-151+17*$i+$u*.033;
    my $shade=rr($q+19*$i+81*$j);
    poly(a($shade>.7?0xc67760:0x14112e,.35*$shade),$u,$v,$u+20,$v+.8,$u+31,$v+17,$u+12,$v+16);
    bez(a(0x160f2a,.69),2.3,$u,$v,$u+6,$v+11,$u+7,$v+25,$u+29,$v+16);
    bez(a(0x9db8da,.51),1.1,$u,$v,$u+4,$v+9,$u+9,$v+21,$u+18,$v+17);
   }
  }
  end();
  line($slate,10,-322,-131,128,-113,283,52,-299,34);
  line($silver,1.8,-322,-134,128,-116,283,49);
  for my $j(-1,1){
   at(147*$j-67,114);
   box(0x0a0f2d,-37,-44,74,121);
   box(hgrad(-28,28,0xf27437,0xffdc78,0xff9042),-28,-36,56,103);
   for my $i(-1,1){
    at(0,0,0,$i,1);
    form(0x9d302e,29,-31,29,5,17,35,3,66,21,71,27,63,29,63);
    end();
   }
   line($slate,6,0,-37,0,67);line($slate,4,-29,-7,28,-7);
   glow($lamp,.52,0,16,94);
   end();
  }
  my $dorm=25+83*rr(31*$q);
  at($dorm,-44);
  poly(0x321532,-54,67,-54,-24,0,-73,54,-24,54,67);
  poly(0x111535,-71,-18,0,-92,79,-22,59,-27,0,-69,-52,-21);
  line($silver,2,-68,-20,0,-93,76,-25);
  ring(0xff9353,3,0,-24,9);
  ov($lamp,0,-24,6);
  box(0x130d2a,-35,-6,70,74);
  box(vgrad(-1,65,0xe66432,0xffd774,0xf38535),-29,-1,58,61);
  poly(a(0x7e2935,.72),-29,0,-3,0,-28,49);
  poly(a(0x852537,.77),29,0,12,0,26,46);
  line(0x382137,3,0,-2,0,67);line(0x382137,3,-29,17,29,17);
  glow($ember,.59,0,31,101,94);glow($lamp,.43,0,28,64);
  end();
  end();
 }
}
sub bay {
 my $f=shift;
 my ($x,$y,$r,$hole)=lunar($f);
 my $h=shore($f);
 unless(_cache(0)){srand(1251);night();_cache(0,1)}
 orb($x,$y,$r,$f);
 highwind($f,$h,$x,$y,$r);
 cove($f,$h);
 sea($f,$h,$x,$y,$r);
 roofs($f,$h);
 if($hole>.04){
  _mode(4);
  ov(radial($x,$y,$hole,0,0,1,.86,0,1,.957,0,.97,.99,0,.87,1,0,0),$x,$y,$hole);
  _mode(0);
 }
 my $flash=bump($f,32.7,3.55);
 if($f>=30&&$f<=40){
  my $heat=smooth(30,33,$f)*(1-smooth(36,40,$f));
  glow(0xffe797,$heat,$x,$y,2.86*$hole+151);
  glow(0xfffcd9,$heat,$x,$y,2.85*$hole+112);
 }
 if($flash>.001){
  glow(0xffd482,.91*$flash,$x,$y,317,237);
  glow(0xfff8bc,.99*$flash,$x,$y,176,137);
  glow(0xfff9dd,.94*$flash,$x,$y,116,98);
  glow(0xfff1b8,.71*$flash,$x,$y,693,9,.017);
  spark(0xfffbe1,.94*$flash,$x,$y,206*$flash,.017,.66);
 }
 motes($f/143,161,214,0xffffc6,2.61,201,-182,.73*smooth(33,54,$f),1) if $f>=33;
}
1;
