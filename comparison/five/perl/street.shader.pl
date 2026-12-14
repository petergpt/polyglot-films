# Shallow water. A field of inclined facets shears the mirror underneath the
# traffic. Propagating circular disturbances cross the stationary rain texture.
use strict;use warnings;use Fields;
sub wet {
    my($x,$y)=position();my($s,$wheel,$ground,$size,$age,$fx,$fy)=params(7);
    my $b=582+absf($x-795)*.065;
    my $h=hi(0,$y-$b);
    my $d=$h/535;my $q=1/(.4+1.9*$d);
    my $px=($x-830)*$q;
    my $py=1280*$q;
    my $r=sqrtf(($x-$fx)**2+($y-$fy)**2*11.6);
    my $a=hi(0,$age);
    my $wake=ramp(.0,.14,$a)*ramp(2.87,.59,$a)*ramp(364,0,absf($r-488*$a));
    my $grain=noise2(.11*$px,.27*$py-4*$s);
    my $long=noise2(.0042*$px+.8*$s,.044*$py+2.33*$s);
    my $short=noise2(.023*$px-.87*$s,.097*$py-4*$s+$long);
    my $sea=noise2(.011*$px+.093*$s,.010*$py-.76*$s);
    my $deform=sinF($r,$a);
    my $drift=(.49*$long+.23*$short+.12*$grain+.16*$sea-.5)+$wake*$deform*.39;
    my $z=$drift*(.095+$d);
    my $u=$x+72*$z+17*($short-.5)+7*($grain-.5);
    my $v=$y+unit($h/20)*(291*$z+61*($short-.5)+14*($grain-.5));
    my @light=texel(1,$u,hi($b+1,$v));
    my @smear=texel(1,$u+3.21,hi($b+1,$v+12+165*$z));
    my @base=texel(0,$x,$y);
    my $lamp=expf(-(($x-$wheel+68*$z)/(7+53*$d+64*$size))**2)*
        ramp($ground-8,$ground+18,$y)*ramp($ground+204+466*$size,$ground+10,$y);
    my $shadow=expf(-(($x-$wheel-61*$size)/(250*$size))**2-(($y-$ground+9*$size)/(29*$size))**2);
    my $spec=ramp(.69,1,$short)*ramp(.39,1,$grain);
    my $k=ramp(.4,3,$h);
    my @out;
    for my $i(0..2){
        my $lit=composite($light[$i],$smear[$i],.19+.24*$d);
        my $l=($lit*(.72-.19*$d)+(.88+.61*$sea)*(5+7.2*$i)+$spec*(45+9*$i))*(1-.87*$shadow);
        $l+=$lamp*(.241+.59*$short+.44*$drift)*(217-35*$i);
        $l+=($grain*.52+.48)*$wake*(37+14*$i)*(.67+.52*$deform);
        push @out,composite($base[$i],$l,$k);
    }
    return @out;
}
sub sinF {my ($r,$v)=@_;sinf(.116*$r-20*$v)+.47*sinf(.161*$r-30*$v)}
shadebuild(2,\&wet);
