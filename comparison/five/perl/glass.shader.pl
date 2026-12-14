# Perl optical model. Pixels in two displaced, anisotropic caps meet on a
# smooth minimum. The minimum's derivative bends a background lookup ray.
use strict;use warnings;use Fields;
sub norm {my($x,$y)=@_;sqrtf($x*$x+$y*$y+.000001)}
sub patch {my ($x,$y,$a,$b,$r,$s)=@_;my $u=($x-$a)/$r;my $v=($y-$b)/$s;return expf(-$u*$u-$v*$v)}
sub optics {
    my ($x,$y)=position();
    my ($cx,$cy,$R,$stretch,$ax,$ay,$r,$join,$spin,$lift,$seed)=params(11);
    my ($u,$v)=($x-$cx,$y-$cy);
    my ($a,$b)=($x-$ax,$y-$ay);
    my $p=(.894427*$u+.447214*$v)/$stretch;
    my $q=(-.447214*$u+.894427*$v)*$stretch;
    my $d1=norm($p,$q)-$R;
    my $d2=norm($a,$b)-$r;
    my $k=unit(.5+.5*($d2-$d1)/$join);
    my $d=composite($d2,$d1,$k)-$join*$k*(1-$k);
    my $rad=composite($r,$R,$k);
    my $nx=composite($a/$r,(.894427*$p-.447214*$q)/$R,$k);
    my $ny=composite($b/$r,(.447214*$p+.894427*$q)/$R,$k);
    my $mag=norm($nx,$ny);
    my $h=sqrtf(hi(.00001,1-$mag*$mag));
    my $edge=unit(1+$d/$rad);
    my $aoi=unit(.54*$nx+.84*$ny);
    my $factor=(.327+.244*(1-$h)+.062*$edge**8)*$rad;
    my $bendx=$x-$factor*$nx+$rad*.023*$h;
    my $bendy=$y-$factor*$ny+$rad*.041*$h;
    my @base=texel(1,$x,$y);
    my @glass=texel(0,$bendx,$bendy);
    my @reflex=texel(0,$x+($rad*.17-$d*.66)*$nx,$y+($rad*.17-$d*.66)*$ny);
    my $fresnel=.04+.90*(1-$h)**3.7;
    my $shadow=ramp(.078+$aoi*.43,-.01,$d/$rad)*(.33+.46*$aoi);
    my $caustic=$aoi**3*(ramp(.32,.86,$edge)-ramp(.83,.978,$edge));
    my $rim=ramp(.83,.983,$edge)-ramp(.983,1,$edge);
    my $reflect=unit((.2-.94*$ny+.24*$nx));
    # Skylight broken by an overhanging bough and three reflected pin lights.
    my $xx=($nx+.042*$spin)*.95+($ny+.07*$lift)*.312;
    my $yy=($ny+.07*$lift)*.95-($nx+.042*$spin)*.312;
    my $sky=ramp(-.02,-.63,$ny)*(.6+.33*$h);
    my $lit=patch($xx,$yy,-.545,-.358,.256,.194);
    my $ribbon=absf($yy+.667-.51*($xx+.17)**2+.018*sinf($xx*17+$seed));
    my $cap=(1-ramp(.01,.105,$ribbon))*ramp(-.95,-.26,$xx)*ramp(.64,.31,$xx);
    my $star=patch($xx,$yy,-.55,-.362,.105,.075);
    my $flare=patch($xx,$yy,-.371,-.394,.037,.032)+patch($xx,$yy,-.62,-.229,.031,.053);
    my $fill=patch($nx,$ny,.65,-.51,.078,.22);
    my $light=$sky*.172+$lit*.63+$star*1.97+$flare*1.72+$cap*.49+$fill*.57;
    my $dark=ramp(.705,.947,$edge)*.84;
    my $line=expf(-(($d+1.75)/1.25)**2)*(.20+.67*$reflect+.23*$aoi);
    my $burn=patch($xx,$yy,.58,.55,.25,.067);
    my @optics;
    for my $i (0..2){
        my $outside=$base[$i]*(1-$shadow);
        my $color=($glass[$i]*(1-$fresnel)+$reflex[$i]*$fresnel)*(1.14-.19*$sky)*(1-$dark);
        $color+=$caustic*(95+.55*$glass[$i])+$burn*85+$rim*(6+25*$reflect);
        $color+=$fresnel*$reflect*(83+46*$i)+$line*(211+20*$i);
        $color+=($light*(214+21*$i)+$sky*$i*12);
        push @optics,composite($outside,$color,ramp(1,-.87,$d));
    }
    return @optics
}
shadebuild(3,\&optics);
