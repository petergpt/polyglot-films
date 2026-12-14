use v5.32;
use strict;
use warnings;
# The distance to the illuminated shell increases through the shot.
# Only the inner pupil contains the previous world. The tracking scale
# leaves safe space for both antialiasing and the paper texture.
sub lunar {
 my $f=shift;
 my $r=126+857/(1+($f/14)**2.64);
 my $x=800-146*smooth(18,44,$f)-125*smooth(42,167,$f);
 my $y=450-242*smooth(18,42,$f)-23*smooth(41,133,$f);
 my $hole=$r*(1-smooth(12,46,$f))*(1-smooth(31,40,$f));
 my $scale=min(1,($hole+9)/424);
 $scale=max($scale,hermite(($f-17)/8,1,.465,0,-.375)) if $f>=17 && $f<=25;
 return ($x,$y,$r,$hole,$scale);
}
sub shore {506+528*exp(-((max(0,$_[0]-3)/23)**2))-.082*max(0,$_[0]-46)}
sub hermite {
 my ($u,$a,$b,$sa,$sb)=@_;
 return $a+$u*($sa+$u*(3*($b-$a)-2*$sa-$sb+$u*(2*($a-$b)+$sa+$sb)));
}
sub pose {
 my $f=shift;
 my ($mx,$my,undef,undef,$s)=lunar(32);
 my @poses=(
 [31,$mx-9,$my-5,1.32,.097,-.115,.264*1600*$s/244],
 [32,$mx,$my,1.32,.097,-.108,.264*1600*$s/244],
 [39,$mx+92,$my+26,1.28,.13,-.19,.578],
 [49,983,376,1.14,.33,-.223,.732],
 [60,1158,553,.298,.034,.24,.927],
 [66,1063,508,-.853,-.236,.47,1.046],
 [79,627,362,-1.008,-.074,.048,1.217],
 [86,571,363,-.19,.021,-.314,1.306],
 [96,707,426,.38,.06,-.16,1.486],
 [106,787,443,.211,.048,.053,1.698],
 [112,800,450,.068,.016,.017,1.762],
 [113,800,450,.018,.007,0,1.763],
 [116,800,450,0,0,0,1.77],
 [145,800,450,0,0,0,1.77]);
 for my $i(0..$#poses-1){
  my ($lo,$a,$b,$hi)=@poses[max($i-1,0),$i,$i+1,min($i+2,$#poses)];
  next if $f>$b->[0];
  my $d=$b->[0]-$a->[0];
  my $u=clamp(($f-$a->[0])/$d);
  my @v;
  for my $k(1..6){
   my $p=($b->[$k]-$lo->[$k])/($b->[0]-$lo->[0]);
   my $q=($hi->[$k]-$a->[$k])/($hi->[0]-$a->[0]);
   $p=0 if ($b->[$k]-$a->[$k])*($a->[$k]-$lo->[$k])<=0;
   $q=0 if ($b->[$k]-$a->[$k])*($hi->[$k]-$b->[$k])<=0;
   push @v,hermite($u,$a->[$k],$b->[$k],$p*$d,$q*$d);
  }
  return @v;
 }
}
1;
