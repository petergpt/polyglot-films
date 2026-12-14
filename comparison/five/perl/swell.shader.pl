# Perl field expressions for sky, refracted face, open water and entrained air.
use strict;use warnings;use Fields;
sub octave {
    my ($x,$y,$n)=@_;
    my ($a,$sum,$norm)=(1,0,0);
    for(1..$n){
        $sum+=$a*noise2($x,$y);$norm+=$a;$a*=.52;
        ($x,$y)=($x*1.82+$y*.96-42,$y*1.82-$x*.96+17)
    }
    return $sum/$norm;
}
sub len {sqrtf($_[0]*$_[0]+$_[1]*$_[1]+.001)}
sub bell {my $k=shift;expf(-$k*$k)}
sub rgbf {my $v=shift;return [$v>>16,($v>>8)&255,$v&255]}
sub cmix {
    my ($a,$b,$k)=@_;$a=rgbf($a) unless ref($a);$b=rgbf($b) unless ref($b);
    return [map{composite($a->[$_],$b->[$_],$k)}0..2]
}
sub scale {
    my ($a,$k)=@_;$a=rgbf($a) unless ref($a);return [map{$_*$k}@$a]
}
sub add {
    my ($a,$b)=@_;return [map{$a->[$_]+$b->[$_]}0..2]
}
sub surface {
    my ($x,$y,$s,$cx,$bob)=@_;
    my $depth=hi(12,$y-572-$bob);
    my $z=964/($depth+61);
    my $u=($x-950)*$z*.38;my $v=668*$z;
    my $haze=ramp(0,226,$depth);
    my $m=octave(.0067*$u-1.69*$s,.012*$v-1.37*$s,3);
    my $n=noise2(.0271*$u+.62*$s,.042*$v+4.1*$s);
    my $c=noise2(.08*$u,.139*$v+5.52*$s);
    my $swell=(sinf($v*.0062-$u*.0023+1.91*$s+3*$m)+.74*sinf($u*.0074+$v*.0108+2.6*$s+2*$n))*.40;
    my $fold=($m-.48)*.88+($n-.5)*.33+($c-.5)*.17+$swell*.28;
    my $face=ramp(-.34,.37,$fold);
    my $horizon=cmix(0x517e88,0xffbe72,bell(($x-1614)/355));
    my $deep=cmix(0x021821,0x0e5362,ramp(-.39,.16,$fold));
    $deep=cmix($deep,0x749fa4,ramp(.14,.38,$fold)*.8);
    my $sky=cmix($horizon,$deep,.46+.54*$haze);
    my $light=bell(($x-1644+128*$swell+110*($n-.5))/(92+.63*$depth));
    my $beam=$light**1.42*ramp(-.15,.43,$fold);
    $sky=add($sky,scale(0xff9e3b,$beam*.88));
    $sky=add($sky,scale(0xffefd3,ramp(.237,.471,$fold)*$light**1.98*1.63));
    my $fizz=ramp(.69,.87,.63*$n+.37*$c)*ramp(-.16,.21,$fold);
    return cmix($sky,0xd8f4e9,$fizz*.38);
}
sub shade {
    my ($x,$y)=position();
    my ($s,$cx,$cy,$rx,$ry,$th,$angle,$rise,$age,$bob)=params(10);
    my $horizon=579+$bob;
    my $sun=len($x-1648,$y-439-$bob);
    my $grad=ramp(-44,579,$y);
    my $sky=cmix(0x23516f,0xffc57b,$grad);
    my $cloud=octave(.0022*$x+.053*$s,.0057*$y,5);
    my $wake=ramp(.47,.71,$cloud)*(.88-.55*$grad);
    $sky=cmix($sky,0x414b61,$wake);
    $sky=add($sky,scale(0xffd876,bell($sun/416)*.361+bell($sun/152)*.67+1.64*ramp(65,57,$sun)));
    my $ocean=surface($x,$y,$s,$cx,$bob);
    my $haze=9*noise2(.018*$x,.17*$s)+3*noise2(.071*$x,.63*$s);
    my $bg=cmix($sky,$ocean,ramp(-2,1,$y-$horizon+$haze));
    my $noise=octave(.008*$x+.37*$s,.009*$y-.36*$s,4);
    my $micro=noise2(.113*$x,.124*$y-1.4*$s);
    my $fine=noise2(.41*$x-.73*$s,.45*$y+2.2*$s);
    my $drift=($noise-.5)*63+($micro-.5)*6+($fine-.5)*3;
    my $gx=$x+12*($noise-.5)+4*($micro-.5);my $gy=$y+$drift;
    my ($mask)=texel(0,$gx,$gy);
    my ($lip)=texel(1,$gx,$gy);
    $mask/=255;$lip/=255;
    my $dx=($gx-$cx)/$rx;my $dy=($gy-$cy)/$ry;
    my $rho=len($dx,$dy);
    my $mouth=ramp(-.36,.54,($x-$cx)/$rx);
    my $sunward=ramp(.39,1.71,$dx);
    my $open=ramp(.57,2.06,$s);
    my $hollow=bell((len(.78*$dx,$dy)-.09)/.89)*(1-ramp(.29,1.22,$dx));
    my $curve=$dx+.51*$dy*$dy+.158*$dy+.071*$dy*$dx;
    $curve=composite($dx+.17*$dy,$curve,$open);
    my $tangent=.26*$x+.79*$y-152*$s;
    my $eddy=octave(.0073*$tangent,5.9*$curve-.38*$s,3);
    my $fan=noise2(23*$curve+2.7*$eddy-.19*$s,.0103*$tangent);
    my $fine_lines=noise2(89*$curve+2*$fan,.017*$tangent-.27*$s);
    my $wash=.54*$eddy+.28*$fan+.18*$fine_lines;
    my $inner=ramp(.43,.73,$wash);
    my $ribbon=(($x-$cx)*.81+($y-$cy)*.39+.00167*($y-$cy)**2);
    my $g=octave($ribbon*.018-.7*$s,.004*$y+$s*.76,3);
    my $u=octave($ribbon*.004+.15*$s,$y*.0018+.39*$s,4);
    my $rough=(.38*$g+.24*$u+.26*$wash+.07*$micro+.05*$fine);
    my $arc=($curve-.43*$s)*15+.13*$drift+.92*sinF($x,$y,$s);
    my $bands=sinf($arc)*.52+sinf(2.22*$arc)*.27+sinf(4.5*$arc)*.18;
    my $facets=ramp(.28,.73,$rough+.066*$bands);
    my $emerald=ramp(-.17,.59,($cy-$y)/$ry+.18*$bands);
    my $back=cmix(0x032537,0x087b65,.13+.51*$facets+.32*$inner);
    $back=cmix($back,0x26a281,$sunward*.94);
    $back=cmix($back,0xabde8c,$sunward**2*ramp(.31,.79,$rough)*.71);
    my $vault=cmix(0x041a23,0x0e4856,unit(.62*$inner+.22*$wash));
    $back=cmix($back,$vault,$open*unit(.16+1.24*$hollow)*(1-.81*$sunward));
    my $shine=unit(.98*$inner+.4*$fan)*ramp(.41,1.19,$rho)*(.26+.74*$open);
    $back=add($back,scale(0x84db9a,$shine*(.042+.25*$emerald+.108*$sunward)));
    $back=add($back,scale(0xa3ded5,.34*$shine*ramp(.37,.98,$dy)*$open));
    my $rearline=$horizon-(.76*$ry+55+99*$rise)*bell(($x-$cx-38-172*ramp(3.8,6,$s))/(550+84*$rise))+$drift*.78;
    my $front=cmix(0x021d2d,0x04665f,.19+.74*$facets);
    my $jade=ramp(-1.62,.41,$dx)*(.43+.45*$emerald)+.21*$emerald;
    $jade=unit($jade*(.36+.62*$facets+.26*$wash));
    $front=cmix($front,0x0aa97e,$jade);
    $front=cmix($front,0x98db7e,ramp(.82,1.19,$jade+.21*$rough)*.71);
    $front=add($front,scale(0xc3fff2,ramp(.56,.794,$rough+.052*$bands)*.23));
    $front=scale($front,.72+.38*$emerald+.18*$facets);
    my $lower=bell(($rho-1.03)/.091)*ramp(.39,-.53,$dx);
    $front=add($front,scale(0x86e6c9,$lower*.32*$open));
    my $backAlpha=ramp(-3,4,$y-$rearline);
    my $backlit=cmix($bg,$back,$backAlpha);
    my $opening=ramp(.08,.88,$open+.26);
    my $collapse=ramp(3.78,4.16,$s)*ramp(.31,1.24,$dx)*ramp(.0,.58,$dy);
    my $body=cmix($backlit,$front,($mask*$opening+($mask*(1-$opening)*ramp(.94,1.39,$rho)))*(1-$collapse));
    my $rays=noise2(($x-.71*$y)*.016,.001*$y-.17*$s);
    my $spill=ramp(.07,1.31,$dx)*bell(($y-524)/128)*bell(($x-1369)/417);
    $body=add($body,scale(0xecd868,($rays*.14+.11)*$spill));
    my $q=ramp(-1.25,1.67,$dx);
    my $end=808+$bob+52*($noise-.5)+23*$bands;
    my $fade=ramp($end-96,$end+73,$y)*ramp(.27,1.1,$rho);
    $fade=hi($fade,ramp($cx+379,$cx+923,$x)*ramp($horizon,$horizon+124,$y));
    $fade=hi($fade,ramp(834,916,$y));
    $body=cmix($body,$ocean,$fade);
    my $edge=ramp(.17,.79,$lip)*(.15+.45*$facets)*(.17+.83*$rise)*(1-$collapse);
    $body=cmix($body,0xd4ffe5,$edge*.73);
    my $a=hi(0,$s-3.54);
    my $chop=998+42*sinf(.006*$x-2.43*$s)+21*sinf(.0146*$x+.64*$s)+91*($noise-.52);
    my $crest=ramp($chop-19,$chop+29,$y);
    my $drop=unit(.34*$a);
    my $fu=$x+88*$s-138*$a;
    my $fv=$y+48*$s+149*$a-81*$a*$a;
    my $eddy1=octave($fu*.006,$fv*.005,3);
    my $eddy2=octave($fv*.008+5*$eddy1,.009*$fu+23,3);
    my $vx=$fu+113*$eddy1-43*$eddy2;
    my $vy=$fv+82*$eddy2+34*$eddy1;
    my $vort=octave($vx*.014,$vy*.015,4);
    my $foam=octave(($vx+33*$vort)*.034,($vy-38*$vort)*.034,3);
    my $mist=.22*$eddy1+.15*$eddy2+.32*$vort+.19*$foam+.075*$micro+.045*$fine;
    my ($density)=texel(2,$x+39*($foam-.5),$y+($mist-.49)*223);
    my $thickness=unit(($density/255-.04)*(1+.74*$mist));
    my $fuzz=ramp(.054,.84,$thickness+.37*($mist-.5));
    my $contrast=.7*$mist+.21*$foam+.09*$micro;
    my $aerated=cmix(0x16465d,0xf4ffec,ramp(.29,.64,$contrast));
    my $bright=ramp(.18,.86,$eddy1*.53+.47*$eddy2);
    $aerated=scale($aerated,.64+.39*$bright+.12*ramp(856,234,$y));
    $aerated=add($aerated,scale(0xffd48a,(.07+.22*$mouth)*$bright));
    $body=cmix($body,$aerated,$fuzz*(1-.94*$crest));
    my $lace=bell(($chop-$y+17*$g)/32)*ramp(.33,.78,$mist)*ramp(.23,.84,$thickness);
    $body=cmix($body,0xecffeb,$lace);
    return @$body;
}
sub sinF {my($x,$y,$s)=@_;sinf(.027*$x+.017*$y-1.9*$s)}
sub super {my($x,$s)=@_;114*sinf(.008*$x+2.31*$s)}
shadebuild(4,\&shade);
