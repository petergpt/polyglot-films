use strict;use warnings;use Fields;
sub water {
    my($x,$y)=position();my($s,$f,$spin)=params(3);
    my @base=texel(0,$x,$y);
    my $dx=$x-960;my $dy=$y-826;
    my $d=sqrtf(.041*$dx*$dx+$dy*$dy+.01);
    my $q=ramp(644,1078,$y);
    my $r=0;
    for my $on (1.29,1.77,2.56,3.29,3.96,4.47,4.78){
        my $a=$s-$on;my $phase=$d-124*$a;
        my $z=$phase/(21+12*hi(0,$a));
        $r+=sinf(.412*$phase)*expf(-$z*$z)*ramp(0,.087,$a)*ramp(2.68,.45,$a);
    }
    my $fine=noise2($x*.037-.61*$s,$y*.48+2*$s);
    my $b=noise2($x*.013+.47*$s,$y*.172-1.36*$s);
    my $ox=(10*$b+6*$fine-8)*$q+$dx*.0027*$r;
    my $oy=(38*$b+17*$fine-27)*$q+11*$r;
    my @m=texel(1,$x+$ox,$y+$oy);
    my $waterline=628+126*(absf($dx)/960)**1.92;my $k=ramp($waterline+1,$waterline+89,$y);
    my @result;
    for my $i(0..2){
        my $c=composite($base[$i],$m[$i],.73)*(.88+.04*$i);
        $c+=ramp(.68,.94,$fine)*31*$q+23*$r;
        push @result,composite($base[$i],$c,$k);
    }
    return @result;
}
shadebuild(8,\&water);
