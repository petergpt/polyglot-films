# Build only the generic indexed, depth-buffered triangle primitive.
use strict;use warnings;
my $dst='.work/filter5.dylib';
exit if -e $dst && -M $dst <= -M 'triangles.c' && -M $dst <= -M $0;
my $out="$dst.$$";
system('clang','-O3','-ffast-math','-std=c11','-dynamiclib','triangles.c','-o',$out)==0 or die $!;
rename $out,$dst or die $!;
