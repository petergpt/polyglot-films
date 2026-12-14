use strict;use warnings;
our ($t,$theta,$turning,$rise,$reach,$flare,$waist,$open,$brake);
sub dress {
    my $steps=312;
    my $spin=$theta-turns($t-.20);
    my $settle=sin(10.8*$brake)*exp(-2.31*$brake);
    my $base=49;
    # A smooth underskirt supports five separately fluted, gored tiers. Rotate
    # each row at a delayed phase and recover normals from its two tangents.
    for my $tier(-1..4){
        my @rows;my @starts;
        my @levels=$tier<0?(0,.1,.24,.39,.56,.75,.92,1):
            (0,.20,.39,.56,.72,.82,.915,.924,.941,.954,.958,.973,.988,1.002);
        my @silk=qw(wine wine satin satin satin satin satin gild shine gild wine gild shine gild);
        for my $v(@levels){
            my $s=$tier<0?$v:clamp(($tier-.080+1.093*$v)/5,0,1.01);
            my $heavy=$s**1.42;
            my $a=clamp($flare+.11*$settle*$heavy,0,1.085);
            my $angle=turns($t-.213*$heavy)+.051*sin(2.7*$t-$s*4)+$settle*$s*.13;
            my $gore=($tier<0?0:$v**1.55)*(.57+.55*$s);
            my $rbase=$base+19*ease(0,.26,$s)+109*ease(.30,1.123,$s)+
                     (307*$s**1.08+19*sin(PI*$s*2))*$a;
            my $ybase=$waist+350*$s-$a*(172*$s**1.23);
            my @row;
            for my $i(0..$steps-1){
                my $u=TAU*$i/$steps;
                my $swirl=$angle+$u+.061*$s*sin(7*$u-.62*$t);
                my $pleat=sin(11*$u-.47*$spin+1.21*$s)+.42*cos(18*$u+1.4*$s+.87*$spin);
                my $lace=sin(18*$u+.67*$tier+.91*$v-.79*$spin)+.238*cos(29*$u+3.45*$s+.46*$v);
                my $flutter=sin(5*$u-3.4*$s+1.7*$t)+.56*sin(9*$u+5.1*$s-2.4*$t);
                my $lift=sin(3*$u-4*$s+2.46*$t)+.59*sin(4*$swirl+1.16*$t);
                my $edge=($tier<0?0:2.8+16*$gore);
                my $r=$rbase+$edge+(2.4+10*$s)*$pleat+8*$gore*$lace+
                  $heavy*$a*(18*$flutter+18*$lift)+$heavy*$settle*21;
                my $h=$ybase+($tier<0?7*$s:-4*$gore)+$gore*(9+4*$a)*$lace+
                  (3+5*$s)*$s*$pleat+$heavy*(8+16*$a)*$flutter+
                  $heavy*(27*$a*$lift+17*$a*cos($swirl-.83*$t))-$settle*34*$heavy;
                my $x=$r*sin($swirl);my $z=$r*cos($swirl);
                push @row,[$x,$h,$z,$s,$pleat,$lace];
            }
            push @rows,\@row;
        }
        for my $j(0..$#rows){
            my $l=current();push @starts,$l;
            my $v=$levels[$j];my $m=($tier<0?'wine':$silk[$j]);
            my $oc=($tier<0?.54:.62+.38*ease(.16,.71,$v));
            for my $i(0..$steps-1){
                my($x,$y,$z,$s,$pleat,$lace)=@{$rows[$j][$i]};
                my @u=difference($rows[$j][($i+1)%$steps],$rows[$j][($i+$steps-1)%$steps]);
                my @v=difference($rows[min($j+1,$#rows)][$i],$rows[max($j-1,0)][$i]);
                my @n=normalise(cross(@u,@v));
                my $occ=$oc*(.939+.052*$pleat+.028*$lace);
                if($n[2]<-.08){$occ*=.70 if $m eq 'satin';@n=map{-$_}@n}
                my $c=lit($m,@n,$occ);
                if($m eq 'satin'){
                    my $gleam=.37*sat(-.59*$n[0]-.28*$n[1]+.75*$n[2])**9;
                    $c=tint($c,0xff5536,$gleam);
                }
                vert($x,$y,$z,$c);
            }
            linker($starts[$j-1],$l,$steps,1) if $j;
        }
    }
}
sub petals {
    srand(752491);
    for my $i(0..202){
        my $lift=1.54+rand(2.32);
        my $ttl=1.7+rand(1.15);$ttl=min($ttl,5.96-$lift);
        my $u=$i<158?sat(($t-$lift)/$ttl):0;
        my $r=144+rand(382);
        my $a=rand(TAU)+(.81+.67*rand())*($i<158?(turns(clamp($t,$lift,$lift+$ttl))-turns($lift)):0)+.63*$u;
        my $h=154+rand(564);
        my $s=rand(7.5)+5.8;my $q=rand(TAU);my $freq=rand(14)+4;
        my $d=(1.5*rand()-.51)*$s;
        my $l=rand();
        my $f=sin(PI*$u);my $high=$i<158?$f**.73:0;
        $r*=1.04+.41*$u-.25*$high;
        my $x=$r*sin($a)+66*$high*sin(2.36*$t+$q);
        my $z=$r*cos($a)*.76+183*($l-.5);
        my $y=822-$h*$high+29*$high*sin(2.8*$t+$a);
        my $angle=$q+$u*$freq*.94;
        my $tilt=.06+.93*$high*sin($q+1.91*$freq*$u);
        my $st=current();
        my @points=([0,0],[-.34,.68],[-.91,.14],[-.98,-.29],[-.72,-.66],[-.14,-.86],[.29,-.69],[.69,-.77],[1.1,-.2],[.78,.24]);
        my $id=0;my $hue=$l>.78?0xeb193e:$l>.33?0xbd0826:0x910b29;
        for my $p(@points){
            my ($v,$w)=@$p;
            my $a0=$s*(1+.44*$l)*$v;
            my $b0=$s*$w;
            my $sx=$a0*cos($angle)+$b0*sin($angle);
            my $sy=$a0*sin($angle)-$b0*cos($angle);
            my $col=tint($hue,0xff9660,sat(.08-.27*$v-.22*$w+.19*$tilt));
            $col=tint($col,0x5a1129,.32*(1-$high));
            vert($x+$sx,$y+$sy*$tilt-$s*.28*$v*$v,$z+$sy*sqrt(max(0,1-$tilt*$tilt)),$col);
            $id++;
        }
        for my $j(1..9){tri($st,$st+$j,$st+1+($j%9))}
    }
}
1;
