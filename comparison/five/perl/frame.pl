use strict; use warnings;
use List::Util qw(min max sum);
use constant PI=>3.141592653589793;
use constant TAU=>6.283185307179586;
our ($scene,$W,$H,$first,$count,$total)=@ARGV;
die "render ID WIDTH HEIGHT FIRST COUNT TOTAL\n" unless @ARGV==6 && !grep(!/^\d+$/, @ARGV) && $W && $H && $total && $scene>=1 && $scene<=5 && $first+$count<=$total;
our $t;
my @names=qw(empty courser matinee butterfly offshore court);
require "$names[$scene].pl";
open my $ink,'|-','.work/ink',$W,$H or die $!;
binmode $ink;
my $bytes='';
sub cmd {
    my $op=shift;
    $bytes.=pack('L<f<*',$op+(@_<<8),@_);
    if(length($bytes)>200000){ print $ink $bytes; $bytes=''; }
}
sub flushink {print $ink $bytes; $bytes=''}
sub col {cmd(1,0,$_[0],$_[1]//1)}
sub lin {cmd(1,1,@_)}
sub rad {cmd(1,2,@_)}
sub path {cmd(2,@_)}
sub fill {cmd(3,0)}
sub stroke {cmd(3,$_[0]) if $_[0]>0}
sub save {cmd(4)}
sub restore {cmd(5)}
sub clip {cmd(6)}
sub xf {cmd(7,$_[0],$_[1],$_[2]//0,$_[3]//1,$_[4]//$_[3]//1)}
sub mode {cmd(8,@_)}
sub snap {cmd(9,@_)}
sub blur {cmd(10,$_[0],$_[1],$_[2]//2)}
sub paint {cmd(11,$_[0],$_[1]//1)}
sub erase {cmd(12)}
sub grid {cmd(13,@_)}
sub shade {cmd(14,@_)}
sub wash {cmd(15,$_[0]//1)}
sub dash {cmd(16,@_)}
sub line {cmd(17,@_) if $_[0]>0}
sub poly {cmd(17,0,@_)}
sub box {path(4,@_); fill()}
sub oval {path(5,$_[0],$_[1],$_[2],$_[3]//$_[2],$_[4]//0);fill()}
sub glow {
    my($x,$y,$r,$c,$a,$k,$angle)=@_;
    save();xf($x,$y,$angle,1,$k//1);
    rad(0,0,0,0,0,$r,0,$c,$a,.26,$c,.55*$a,.6,$c,.13*$a,1,$c,0);
    box(-$r,-$r,2*$r,2*$r);restore();
}
sub mix {$_[0]+($_[1]-$_[0])*$_[2]}
sub sat {$_[0]<0?0:$_[0]>1?1:$_[0]}
sub clamp {$_[0]<$_[1]?$_[1]:$_[0]>$_[2]?$_[2]:$_[0]}
sub ease {my $x=sat(($_[2]-$_[0])/($_[1]-$_[0])); $x*$x*(3-2*$x)}
sub frac {my $x=$_[0]-int($_[0]);$x<0?$x+1:$x}
sub dist {sqrt($_[0]*$_[0]+$_[1]*$_[1])}
sub rgb { (int(clamp($_[0]+.5,0,255))<<16)|(int(clamp($_[1]+.5,0,255))<<8)|int(clamp($_[2]+.5,0,255)) }
sub tint {my($a,$b,$k)=@_;$k=sat($k);rgb(mix($a>>16,$b>>16,$k),mix(($a>>8)&255,($b>>8)&255,$k),mix($a&255,$b&255,$k))}
sub cubic {
    my ($u,@p)=@_;my $v=1-$u;
    return map {$v**3*$p[$_]+3*$v*$u*($v*$p[$_+2]+$u*$p[$_+4])+$u**3*$p[$_+6]} 0,1
}
sub cat {my($a,$b,$c,$d,$u)=@_;return $b+.5*$u*($c-$a+$u*(2*$a-5*$b+4*$c-$d+$u*(3*($b-$c)+$d-$a)))}
sub samplecurve {
    my ($u,@p)=@_;my $n=@p/2-1;
    $u=sat($u)*$n;my $i=min(int($u),$n-1);
    return map {cat($p[2*max(0,$i-1)+$_],$p[2*$i+$_],$p[2*($i+1)+$_],$p[2*min($n,$i+2)+$_],$u-$i)} 0,1
}
sub spline {
    my ($closed,@p)=@_;my $n=@p/2;my @a=(0,@p[0,1]);
    for my $i(0..$n-2+$closed){
        my ($l,$r,$s)=($closed?($i+$n-1)%$n:max(0,$i-1),($i+1)%$n,$closed?($i+2)%$n:min($n-1,$i+2));
        push @a,2,(map {$p[2*$i+$_]+($p[2*$r+$_]-$p[2*$l+$_])/6} 0,1),
                  (map {$p[2*$r+$_]-($p[2*$s+$_]-$p[2*$i+$_])/6} 0,1),@p[2*$r,2*$r+1];
    }
    push @a,3 if $closed;
    path(@a);
}
sub blob {spline(1,@_);fill()}
sub bend {my $w=shift;spline(0,@_);stroke($w)}
for my $f ($first..$first+$count-1) {
    $t=6*$f/$total; srand(32819); save();erase(); draw();restore();cmd(0);flushink();
}
close $ink or die "ink failed $! $?";
