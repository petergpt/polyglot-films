use strict;use warnings;use Fields;
sub sheet {
    my ($x,$y)=position();my($age,$wheel,$ground)=params(3);
    my @base=texel(5,$x,$y);
    my $u=($x-$wheel)/(1+2.9*$age);
    my $v=($y-$ground+880*$age*$age)/(1+2.7*$age);
    my $coarse=noise2(.061*$u-3,.042*$v);
    my $medium=noise2(.108*$u+22,.17*$v+1.9*$coarse);
    my $micro=noise2(.29*$u+.53*$coarse,.42*$v);
    my $fine=noise2(.66*$u,.72*$v);
    my $f=($coarse*.51+$medium*.32+$micro*.17)-.5;
    my $a=$x+($medium-.5)*17+($micro-.5)*6;
    my $b=$y+79*$f;
    my ($water)=texel(4,$a,$b);
    $water=$water/255;
    my $q=ramp(.29,.51,$micro*.58+$coarse*.42+.23*$water);
    my $l=($medium*.28+$micro*.42+$fine*.30);
    my $p=ramp(.41,.74,$l)*.95;
    my $dx=24*($micro-.5)+46*$f;
    my $dy=32*($medium-.5)+22*($fine-.5);
    my @behind=texel(5,$x+$dx,$y+$dy);
    my $lamp=expf(-(($x-$wheel)/260)**2);
    return map{
        my $g=$_;my $tint=(119+51*$g)*(.51+.87*$p)+$lamp*(50-20*$g);
        my $color=composite($behind[$g],$tint,.43+.44*$p);
        composite($base[$g],$color,unit($water*(.79+1.09*$q)));
    }0..2
}
shadebuild(7,\&sheet);
