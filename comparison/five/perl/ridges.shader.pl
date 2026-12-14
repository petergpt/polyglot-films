# Reconstruct local coordinates carried by two vector-painted maps. Spacing,
# shine and curvature belong to individual scales and travel with them.
use strict;use warnings;use Fields;
sub ribs {
    my ($x,$y)=position();my ($density)=params(1);
    my @base=texel(5,$x,$y);
    my ($u,$step,$shine)=texel(6,$x,$y);
    my ($v,$curve,$cover)=texel(7,$x,$y);
    $u=($u-127.5)*112/255;
    $v=$v*185/255-137;
    $shine/=255;$step=3.89+1.35*$step/255;
    my $r=($u+.035*($curve-128)*($v+42)/95)/(1.034-.000084*($v+22)**2);
    my $rib=cosf($r*6.283185/$step+.12*sinf($u*.84));
    my $bridge=cosf(1.71*($v+.00096*$r*$r));
    my $micro=sinFuzz($r,$v);
    my $f=.11+.89*ramp(.19,.92,$density);
    my $k=$f*unit($cover/255);
    my $dark=1-.13*$k+.117*$rib*$k+.052*$bridge*$k;
    my $flash=ramp(.21,1,$rib)*(.404+.169*$micro+.221*$shine)*$k;
    my @c;
    for my $i(0..2){
        push @c,$base[$i]*($dark+.031*$micro)+$flash*(24+5*$i+.206*$base[$i]);
    }
    return @c;
}
sub sinFuzz {my($u,$v)=@_;sinf(.92*$u+.242*$v)*cosf(.58*$u-.092*$v)}
shadebuild(6,\&ribs);
