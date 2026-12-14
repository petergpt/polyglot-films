# The Rose Court. Coordinates are world units. The toe of the pivot shoe
# remains at (0,826,0), with a separate mirror projection beneath the water.
use strict;use warnings;
our ($t,$theta,$yaw,$head,$turning,$rise,$reach,$flare,$waist,$hips,$shoulder,$open,$brake);
my (@image,@mirror,@faces);
sub beginmesh {@image=();@mirror=();@faces=()}
sub vert {
    my ($x,$y,$z,$c)=@_;
    my $f=2610/(2610-$z);my $a=960+$x*$f;
    push @image,$a,355+($y-355)*$f,$z,$c;
    push @mirror,$a,355+(1297-$y)*$f,$z,$c;
    return @image/4-1;
}
sub tri {push @faces,@_}
sub face4 {my($a,$b,$c,$d)=@_;push @faces,$a,$b,$c,$c,$d,$a}
sub linker {
    my ($i,$j,$n,$wrap)=@_;
    for my $k(0..$n-2+$wrap){
        my $l=($k+1)%$n;
        push @faces,$i+$k,$i+$l,$j+$l,$j+$l,$j+$k,$i+$k;
    }
}
sub current {@image/4}
sub place {
    my ($x,$y,$z,$a)=@_;
    $a//=$theta;
    return ($x*cos($a)+$z*sin($a),$y,$z*cos($a)-$x*sin($a));
}
sub basept {my ($x,$y,$z,$a)=@_;return [place($x,$y,$z,$a)]}
sub rotate_at {
    my ($base,$a,$x,$y,$z)=@_;
    return ($base->[0]+$x*cos($a)+$z*sin($a),$base->[1]+$y,$base->[2]+$z*cos($a)-$x*sin($a));
}
sub normalise {
    my($x,$y,$z)=@_;my $r=1/sqrt($x*$x+$y*$y+$z*$z+.0000001);
    return ($x*$r,$y*$r,$z*$r)
}
sub cross {
    my ($a,$b,$c,$d,$e,$f)=@_;return ($b*$f-$c*$e,$c*$d-$a*$f,$a*$e-$b*$d)
}
sub difference {my ($p,$q)=@_;return ($p->[0]-$q->[0],$p->[1]-$q->[1],$p->[2]-$q->[2])}
sub offset {
    my($o,$x,$y,$z)=@_;return [$o->[0]+$x,$o->[1]+$y,$o->[2]+$z];
}
sub lerp3 {my($a,$b,$k)=@_;return [map{mix($a->[$_],$b->[$_],$k)}0..2]}
my %mat=(
    skin=>[0x89352a,0xffc18a,0xffe9bf,.22],
    satin=>[0x38051b,0xd10729,0xff7b44,.42],
    wine=>[0x210719,0x9a001f,0xe02728,.29],
    rose=>[0x680426,0xf41e32,0xff9672,.34],
    gild=>[0x843016,0xffbc48,0xfff8c4,1.32],
    shine=>[0x843d1a,0xffd764,0xfff9db,1.14],
    hair=>[0x0b0814,0x321421,0xa85530,.61],
    dark=>[0x160915,0x371224,0x6b3143,.41],
    lips=>[0x670a21,0xe42732,0xf79472,.29],
    shoe=>[0x180d20,0x7c0d21,0xe47546,.52],
    ivory=>[0x724827,0xffeeb4,0xfffaf0,.65]);
sub lit {
    my ($m,$x,$y,$z,$occlude)=@_;$occlude//=1;
    my $c=$mat{$m};
    my $lam=sat(-.73*$x-.59*$y+.287*$z);
    my $spec=sat(-.462*$x-.371*$y+.805*$z)**19;
    my $rim=sat(-.96*$x-.32*$y-.19*$z)**3;
    my $k=sat((.32+.68*$lam+.067*$y+.055*$z)*$occlude);
    my $base=tint($c->[0],$c->[1],$k);
    return tint($base,$c->[2],($c->[3]*$spec+.34*$rim)*$occlude)
}
sub ball {
    my ($center,$rx,$ry,$rz,$yaw,$m,$n,$q)=@_;$n//=12;$q//=8;
    my $last;
    for my $j(0..$q){
        my $a=PI*($j/$q-.5);my $l=current();
        for my $i(0..$n-1){
            my $b=$i*TAU/$n;my($x,$y,$z)=(cos($a)*sin($b),sin($a),cos($a)*cos($b));
            my $c=ref($m)?$m->($x,$y,$z):lit($m,place($x,$y,$z,$yaw));
            vert(rotate_at($center,$yaw,$x*$rx,$y*$ry,$z*$rz),$c);
        }
        linker($last,$l,$n,1) if $j;$last=$l;
    }
}
sub tube {
    my ($a,$b,$m,$n,@steps)=@_;my ($dx,$dy,$dz)=normalise(difference($b,$a));
    my @u=abs($dz)<.85?normalise(-$dy,$dx,0):normalise($dz,0,-$dx);
    my @v=cross($dx,$dy,$dz,@u);
    my $last;
    while(@steps){
        my($s,$r)=splice(@steps,0,2);my $l=current();my $p=lerp3($a,$b,$s);
        for my $i(0..$n-1){
            my $angle=$i*TAU/$n;my($co,$si)=(cos($angle),sin($angle));
            my @normal=($u[0]*$co+$v[0]*$si,$u[1]*$co+$v[1]*$si,$u[2]*$co+$v[2]*$si);
            vert($p->[0]+$normal[0]*$r,$p->[1]+$normal[1]*$r,$p->[2]+$normal[2]*$r,lit($m,@normal));
        }
        linker($last,$l,$n,1) if defined $last;$last=$l;
    }
}
sub curvepaint {
    my($points,$m,$width)=@_;
    for my $i(0..$#$points-1){
        tube($points->[$i],$points->[$i+1],$m,5,-.012,$width,1.014,$width);
    }
}
sub turns {
    my $s=clamp(shift()-1.5,0,3);my $a=.346;
    my $r=$s<1.5?$s:3-$s;
    my $q=$r<$a?$r*$r/(2*$a):$r-.5*$a;
    return TAU*2*($s<1.5?$q/(3-$a):1-$q/(3-$a))
}
sub pose {
    $theta=turns($t);
    $turning=sat(($t-1.5)/.346)*sat((4.5-$t)/.346);
    $rise=ease(1.26,1.91,$t)*ease(4.82,4.24,$t);
    $reach=ease(.13,1.49,$t)*ease(5.61,4.3,$t);
    $open=ease(4.68,5.77,$t);
    $brake=max(0,$t-4.49);
    $flare=ease(1.52,2.51,$t)*ease(5.72,4.49,$t);
    $waist=397-13*$rise+3.2*sin(2.76*$t)+2.4*$turning*sin(2*$theta);
    $hips=$waist+52;
    $shoulder=$waist-112;
    $yaw=$theta+.073*sin(2*$theta)+.189*sin(PI*$t/1.5)*ease(1.5,1.1,$t);
    $head=$theta-.78*sin($theta)+.33*ease(0,.73,$t)*ease(1.55,1.11,$t)
                    -.18*ease(4.37,4.68,$t)*ease(5.62,4.66,$t);
}
require 'stone.pl';
require 'cloth.pl';
require 'ballerina.pl';
sub draw {
    pose();court();snap(0);
    beginmesh();legs();bodice();arms();portrait();dress();petals();
    my $n=current();
    shade(5,$n,@mirror,@faces);snap(1);
    shade(8,0,627,1920,1080,$t,$flare,$turning);
    shade(5,$n,@image,@faces);
    rad(931,475,476,927,461,1240,0,0x27081a,0,1,0x1b0e23,.30);wash();
}
1;
