#!/usr/bin/perl
use v5.20;
use strict;
use warnings;
use POSIX qw(floor);
use Fcntl qw(F_SETFD);
use IO::Handle;
use List::Util qw(max min);
use constant PI => 3.14159265358979323846;
use constant TAU => 6.28318530717958647692;

my ($id,$W,$H,$first,$count,$total)=@ARGV;
die "Usage: ./render 6 WIDTH HEIGHT FIRST COUNT TOTAL\n" unless @ARGV==6 && $id==6 && $W>0 && $H>0 && $first>=0 && $count>0 && $first+$count<=$total;
binmode STDOUT;
# Keep geometry and scan conversion serial, with a one-byte acknowledgement
# on a private descriptor after each complete output frame.
pipe my $ack,my $signal or die $!;
fcntl($signal,F_SETFD,0) or die $!;
open my $out,'|-','.work/prism',$W,$H,fileno($signal) or die $!;
close $signal;
binmode $out;
$out->autoflush(1);
my ($buf,%mat,%rgb);
my ($time,$travel,$spin,$pedal,$bank,$gust,$alarm,$high,$pitch,$stretch,$flick,$headup,$cam,$aim,$focus,$viewport,$azim);
my $X=[1,0,0]; my $Y=[0,1,0]; my $Z=[0,0,1];my $O=[0,0,0];
my $white=[1,1,1];
sub add {[$_[0][0]+$_[1][0],$_[0][1]+$_[1][1],$_[0][2]+$_[1][2]]}
sub subtr {[$_[0][0]-$_[1][0],$_[0][1]-$_[1][1],$_[0][2]-$_[1][2]]}
sub mul {[$_[0][0]*$_[1],$_[0][1]*$_[1],$_[0][2]*$_[1]]}
sub ma {[$_[0][0]+$_[1][0]*$_[2],$_[0][1]+$_[1][1]*$_[2],$_[0][2]+$_[1][2]*$_[2]]}
sub dot {$_[0][0]*$_[1][0]+$_[0][1]*$_[1][1]+$_[0][2]*$_[1][2]}
sub cross {[$_[0][1]*$_[1][2]-$_[0][2]*$_[1][1],$_[0][2]*$_[1][0]-$_[0][0]*$_[1][2],$_[0][0]*$_[1][1]-$_[0][1]*$_[1][0]]}
sub len {sqrt(dot($_[0],$_[0]))}
sub unit {my $a=shift;my $l=len($a);$l<1e-9?$O:mul($a,1/$l)}
sub lerp {$_[0]+($_[1]-$_[0])*$_[2]}
sub between {ma($_[0],subtr($_[1],$_[0]),$_[2])}
sub sat {min(1,max(0,$_[0]))}
sub ease {my $s=sat(($_[2]-$_[0])/($_[1]-$_[0]));$s*$s*(3-2*$s)}
sub bump {my ($t,$center,$width)=@_;exp(-(($t-$center)/$width)**2)}
sub noise {my $v=sin($_[0]*18.483+$_[1]*84.837)*21944.223;$v-floor($v)}
sub rx {my ($p,$a)=@_;my ($c,$s)=(cos($a),sin($a));[$p->[0],$c*$p->[1]-$s*$p->[2],$s*$p->[1]+$c*$p->[2]]}
sub rz {my ($p,$a)=@_;my ($c,$s)=(cos($a),sin($a));[$c*$p->[0]-$s*$p->[1],$s*$p->[0]+$c*$p->[1],$p->[2]]}
sub ry {my ($p,$a)=@_;my ($c,$s)=(cos($a),sin($a));[$c*$p->[0]+$s*$p->[2],$p->[1],$c*$p->[2]-$s*$p->[0]]}
sub orbit {my ($p,$pivot,$a)=@_;add($pivot,rz(subtr($p,$pivot),$a))}
sub radial {my ($c,$r,$a,$z)=@_;[$c->[0]+$r*cos($a),$c->[1]+$r*sin($a),$c->[2]+($z//0)]}
sub col {my ($code)=@_;return $white if !defined $code;return $code if ref $code;return $rgb{$code}//=[map {$_/255} unpack('C3',pack('H6',$code))]}
sub blend {between(col($_[0]),col($_[1]),$_[2])}
sub sendf {$buf.=pack('f*',@_)}
# Material flags 1, 2, 4, 8 and 16 select self-lighting, shadow caster
# exclusion, shadow receiver exclusion, AO exclusion and multiscale noise.
sub material {
    my ($name,$color,$flags,$spec,$power,$metal,$wrap,$rim,$su,$sv,$skew,$str,$bump,$ox,$oy)=@_;
    $mat{$name}=scalar keys %mat;
    sendf(1,$flags,@{mul(col($color),255)},$spec//0,$power//28,$metal//0,$wrap//0,$rim//0,$su//0,$sv//0,$skew//0,$str//0,$bump//0,$ox//0,$oy//0);
}
sub palette {
    %mat=();
    material('cloud','ffffff',15);
    material('mist','ffffff',31,0,0,0,0,0,4,5,0,.025);
    material('chalk','ffffff',0,.035,20,0,.31,.56,14,48,16,.025,0);
    material('silk','ffffff',0,.05,25,0,.29,.67,4,140,-29,.042,0);
    material('down','ffffff',0,.036,22,0,.35,.57,9,110,-16,.023,0);
    material('ink','ffffff',0,.13,23,.025,.16,.62,5,175,-32,.086,0);
    material('quill','ffffff',6,.10,32,0,.27,.53);
    material('keratin','ffffff',0,.30,35,.025,.20,.68,5,75,3,.028,.008);
    material('bag','ffffff',0,.12,19,0,.43,.90,64,5,1,.052,.02);
    material('web','ffffff',0,.15,24,0,.28,.7,35,6,0,.04,.01);
    material('black','11121f',0,.04,15,0,.08,.12);
    material('eye','ffffff',0,.22,75,.08,.17,.15);
    material('glow','ffffff',7);
    material('red','e21b23',0,.83,66,.08,.08,.72);
    material('wine','931321',0,.6,44,.07,.10,.44);
    material('steel','b4c6d8',0,1.15,64,.86,0,.55);
    material('polish','e8f7fb',0,1.55,108,.87,0,.8);
    material('brass','f1ad51',0,.93,68,.72,0,.7);
    material('gold','ffcd72',0,1.2,54,.65,0,.84);
    material('rim','b1c3d1',0,.91,46,.7,.08,.48);
    material('gun','465264',0,.51,34,.46,.11,.4);
    material('rubber','191c27',0,.09,16,.04,.09,.21,5,354,0,.12,.02);
    material('tyre','2b2732',0,.12,29,.025,.09,.36,9,365,0,.11,.02);
    material('whitewall','f5deb7',0,.12,28,0,.18,.21,9,255,0,.045);
    material('leather','773222',0,.45,27,.02,.17,.51,42,94,0,.065,.022);
    material('suede','411e20',0,.28,14,0,.12,.48,28,60,0,.12,.025);
    material('reflect','ff9d21',0,.68,22,.12,.43,1.05,11,16,0,.06,.16);
    material('lamp','ffefcf',0,.88,50,.3,.30,.66,14,1,0,.035,.1);
    material('stone','ffffff',18,.069,14,0,.09,.08,22,23,0,.068,.051);
    material('rock','ffffff',30,.05,14,0,.20,.14,9,8,0,.085,.02);
    material('road','ffffff',18,.11,12,0,.15,.09,56,74,0,.053,.03,$travel*56);
    material('foam','ffffff',14,.32,28,0,.38,.85,8,17,0,.045,.04);
    material('opal','ffffff',14,.92,33,.35,.48,.89);
}
my $roll=0; my $rig;
sub pose {
    my ($p,$alpha,$yaw,$lean,$d)=@_;
    my @axes=map {rx(ry(rz($_,$alpha),$yaw),$lean)} ($X,$Y,$Z);
    return [@axes,subtr(add($p,$d),rx(ry(rz($p,$alpha),$yaw),$lean))];
}
sub rotatepoint {
    my ($a,$r)=@_;
    return [map {$r->[0][$_]*$a->[0]+$r->[1][$_]*$a->[1]+$r->[2][$_]*$a->[2]} (0,1,2)];
}
sub place {
    my ($p,$r)=@_;return $r?add(rotatepoint($p,$r),$r->[3]):$p;
}

sub section { [$_[0],$_[1],$_[2],col($_[3]),$_[4]//0] }
sub loft {
    my ($name,$segments,$steps,@rings)=@_;
    die "undefined mat $name" unless defined $mat{$name};
    sendf(2,$mat{$name},$segments,$steps,scalar @rings);
    my ($c,$s)=(cos($roll),sin($roll));
    for my $r(@rings){
        if($rig){$r=[place($r->[0],$rig),rotatepoint($r->[1],$rig),rotatepoint($r->[2],$rig),$r->[3],$r->[4]];}
        if($roll){
            my ($p,$u,$v)=@$r;
            $buf.=pack('f13',$p->[0],$c*$p->[1]-$s*$p->[2],$s*$p->[1]+$c*$p->[2],
                $u->[0],$c*$u->[1]-$s*$u->[2],$s*$u->[1]+$c*$u->[2],
                $v->[0],$c*$v->[1]-$s*$v->[2],$s*$v->[1]+$c*$v->[2],@{$r->[3]},$r->[4]);
        }else{$buf.=pack('f13',@{$r->[0]},@{$r->[1]},@{$r->[2]},@{$r->[3]},$r->[4])}
    }
}
sub grid {
    my ($name,$w,$h,@verts)=@_;sendf(3,$mat{$name},$w,$h);
    for my $v(@verts){
        my $p=place($v->[0],$rig);$p=rx($p,$roll) if $roll;
        $buf.=pack('f8',@$p,@{col($v->[1])},$v->[2]//$p->[0],$v->[3]//$p->[2]);
    }
}
sub quad {my ($mat,$c,@p)=@_;grid($mat,2,2,map {[$_,$c]} @p)}
sub glow {my ($p,$w,$h,$a,$e,$c)=@_;sendf(4,@{$roll?rx($p,$roll):$p},$w,$h,$a,$e,@$c)}
sub egg {
    my ($name,$p,$x,$y,$z,$color,$k)=@_; $k//=20;
    $x=mul($X,$x) unless ref $x;$y=mul($Y,$y) unless ref $y;$z=mul($Z,$z) unless ref $z;
    my $n=$k>=24?10:($k>=14?7:4);
    my @rings;
    for my $i(0..$n){
        my $a=PI*($i/$n-.5);
        my $q=max(.0001,cos($a));
        push @rings,section(ma($p,$y,sin($a)),mul($x,$q),mul($z,$q),$color);
    }
    loft($name,$k,($k>=24?3:($k>=14?2:1)),@rings);
}
sub bead {my ($mat,$p,$r,$c,$k)=@_;egg($mat,$p,$r,$r,$r,$c,$k//12)}
sub tube {
    my ($mat,$rad,$k,$smooth,$axis,$color,@path)=@_;
    my @rings;my $hint=$axis;
    for my $i(0..$#path){
        my $v=unit(subtr($path[min($#path,$i+1)],$path[max(0,$i-1)]));
        $hint//=abs($v->[2])<.8?$Z:$X;
        my $n=unit(cross($v,$hint));$n=unit(cross($v,$Y)) if len($n)<.1;
        $hint=cross($n,$v);
        my $r=ref($rad)?$rad->[$i]:$rad;
        push @rings,section($path[$i],mul($hint,$r),mul($n,$r),$color);
    }
    loft($mat,$k,$smooth,@rings);
}
sub rod {my ($mat,$r,$a,$b,$c,$k)=@_;tube($mat,$r,$k//10,1,undef,$c,$a,$b)}
sub cap {
    my ($mat,$r,$a,$b,$c,$k)=@_;
    my $q=min(.15,.002/max(.00001,len(subtr($a,$b))));
    tube($mat,[$r*.001,$r*.94,$r,$r,$r*.94,$r*.001],$k//16,1,undef,$c,$a,between($a,$b,$q*.3),between($a,$b,$q),between($a,$b,1-$q),between($a,$b,1-$q*.3),$b);
}
sub hoop {
    my ($name,$ctr,$r,$thick,$side,$a,$b,$k,$slices,$color)=@_;
    my @rings;
    for my $i(0..$k){
        my $theta=lerp($a,$b,$i/$k);
        my $n=[cos($theta),sin($theta),0];
        push @rings,section(ma($ctr,$n,$r),mul($n,$thick),mul($Z,$side),$color);
    }
    loft($name,$slices,1,@rings);
}
sub ring {
    my ($mat,$ctr,$r,$width,$depth,$n,$k,$color)=@_;
    hoop($mat,$ctr,$r,$width,$depth,0,TAU,$n//64,$k//10,$color);
}
sub lens_and_light {
    my $sample=4;
    my $shadow=$W>=2560 ? 2816 : ($W>850?1792:1152);
    sendf($sample,$shadow,@$cam,@$aim,.007*sin(2.7*$time)*$gust,$viewport,$focus,.0022,
        -.66,.48,-.61, -.24,1.37,0,5.35,.005,
        .80,.595,.314, .49,.37,.94, .402,.376,.34, .58,.70,.86, .339,.267,.355, 198,127,65,
        395,323,236, 213,227,248, .60,.55,.45,
        .079,1.36,205,.15,2,219,3.4,.24);
    palette();
}

# Enamel roadster. All measurements are in metres, with Z towards the lens.
my $R=.456;
my $rear=[-.899,$R,0];my $front=[.899,$R,0];my $bb=[-.048,.461,0];
my $seat=[-.346,1.220,0];my $bar=[.568,1.026,0];
my $teeth=40;my $sprocket=18;my $rg=.149;my $rs=$rg*$sprocket/$teeth;
sub cycle {
    my ($p,$radius,$t,$depth)=@_;
    ring('steel',$p,$radius,$t,$depth,144,14);
}
sub wheel {
    my ($p,$back)=@_;
    ring('rubber',$p,.42,.036,.036,184,22);
    for my $s(-1,1){
        ring('tyre',ma($p,$Z,$s*.019),.443,.009,.009,164,10);
        ring('whitewall',ma($p,$Z,$s*.029),.415,.021,.0097,164,14);
        ring('tyre',ma($p,$Z,$s*.031),.405,.0024,.0045,154,8);
        ring('brass',ma($p,$Z,$s*.023),.39,.0038,.003,144,8);
        ring('gun',ma($p,$Z,.018*$s),.382,.004,.005,144,8);
        cap('steel',.046,ma($p,$Z,.049*$s),ma($p,$Z,.060*$s));
        ring('brass',ma($p,$Z,.058*$s),.035,.008,.005,40,8);
    }
    cycle($p,.389,.010,.025);
    ring('polish',$p,.379,.005,.018,154,8);
    cap('gun',.022,ma($p,$Z,-.068),ma($p,$Z,.068));
    cap('brass',.031,ma($p,$Z,-.025),ma($p,$Z,.025));
    for my $i(0..23){
        my $s=$i%2?1:-1;
        my $a=TAU*$i/24-$spin+.10*$back;
        my $u=radial($p,.041,$a+($i%4<2?.59:-.59),.055*$s);
        my $v=radial($p,.38,$a,.012*$s);
        rod('rim',.00184,$u,$v,undef,6);
        rod('steel',.003,between($u,$v,.937),$v,undef,6);
    }
    # An amber cat's-eye between a pair of spokes makes the forward
    # rotation legible even as the evenly spaced wires change places.
    my $marker=TAU*($back?13.5:4.5)/24-$spin+.10*$back;
    my $mid=radial($p,.285,$marker,.026);
    my $tangent=[-sin($marker),cos($marker),0];my $ray=[cos($marker),sin($marker),0];
    egg('gun',$mid,mul($tangent,.055),mul($ray,.020),.009,undef,16);
    egg('reflect',ma($mid,$Z,.006),mul($tangent,.049),mul($ray,.0155),.008,undef,18);
    for my $q(-1,1){
        bead('gold',ma(ma($mid,$Z,.012),$tangent,.036*$q),.0038,undef,7);
    }
    my $a=.34+1.3*$back-$spin;
    rod('gun',.004,radial($p,.354,$a),radial($p,.38,$a));
    rod('gold',.005,radial($p,.35,$a),radial($p,.361,$a));
    my ($start,$stop)=$back?(.43,3.135):(.42,2.87);
    hoop('wine',$p,.486,.008,.052,$start,$stop,89,16);
    hoop('red',$p,.490,.009,.051,$start,$stop,89,16);
    for my $s(-1,1){
        hoop('gold',ma($p,$Z,.047*$s),.488,.0027,.004,$start,$stop,93,8);
        rod('steel',.0046,ma($p,$Z,.076*$s),radial($p,.49,$back?2.89:.65,.043*$s));
        bead('brass',radial($p,.49,$back?2.89:.65,.048*$s),.009);
    }
    hoop('brass',$p,.489,.010,.052,$stop-.012,$stop+.007,3,12);
    hoop('brass',$p,.489,.010,.052,$start-.01,$start+.009,3,12);
    if($back){
        egg('gun',radial($p,.493,2.64),.029,.04,.035);
        egg('red',radial($p,.516,2.64),.021,.025,.025);
    }
}
sub chain {
    my $cc=ma($bb,$Z,.118);my $rc=ma($rear,$Z,.118);
    my $D=len(subtr($cc,$rc));
    my $angle=atan2($cc->[1]-$rc->[1],$cc->[0]-$rc->[0]);
    my $ds=($rg-$rs)/$D;my $alpha=PI*.5+atan2($ds,sqrt(1-$ds*$ds));
    my $sl=sqrt($D**2-($rg-$rs)**2);
    my $big=2*$alpha*$rg;my $small=(TAU-2*$alpha)*$rs;
    my $C=$big+$small+2*$sl;
    my ($A,$B,$D1,$E)=(radial($cc,$rg,$angle+$alpha),radial($cc,$rg,$angle-$alpha),radial($rc,$rs,$angle-$alpha),radial($rc,$rs,$angle+$alpha));
    my $point=sub {
        my ($v)=@_;$v-=$C*floor($v/$C);
        if($v<$big){return radial($cc,$rg,$angle+$alpha-$v/$rg)} $v-=$big;
        if($v<$sl){return between($B,$D1,$v/$sl)} $v-=$sl;
        if($v<$small){return radial($rc,$rs,$angle-$alpha-$v/$rs)} $v-=$small;
        return between($E,$A,$v/$sl);
    };
    ring('brass',$cc,$rg-.013,.012,.007,80,12);
    ring('gold',$cc,$rg-.019,.0028,.009,76,8);
    ring('gun',$cc,.041,.012,.012,40,10);
    for my $i(0..4){
        my $a=TAU*$i/5-$pedal;
        tube('brass',[.021,.014,.012,.02],10,3,$Z,undef,map {radial($cc,$_->[0],$a+$_->[1])}([.026,0],[.061,.03],[.11,.18],[.13,.21]));
        bead('steel',radial($cc,.118,$a+.2,.012),.006);
    }
    cap('gun',$rs-.005,ma($rc,$Z,-.008),ma($rc,$Z,.008),undef,30);
    ring('brass',ma($rc,$Z,.008),.047,.004,.005,44,8);
    for my $set ([$cc,$rg,$teeth,$pedal],[$rc,$rs,$sprocket,$spin]){
        my ($p,$r,$n,$phase)=@$set;
        for my $i(0..$n-1){my $a=TAU*$i/$n-$phase;
            rod('steel',.0055,radial($p,$r-.015,$a),radial($p,$r+.002,$a),undef,7);
        }
    }
    my $num=2*int(.5*$C*$teeth/(TAU*$rg)+.5);my $step=$C/$num;
    my $offset=$pedal*$rg;
    my $a=$point->($offset);
    for my $i(1..$num){
        my $b=$point->($offset+$i*$step);
        rod($i==2||$i==3?'brass':$i%2?'gun':'steel',.008,$a,$b,undef,8);
        bead('gold',ma($b,$Z,.005),.0053,undef,8);
        $a=$b;
    }
}
sub crankpos {
    my $s=shift;
    my $a=-$pedal+($s>0?0:PI);
    radial($bb,.223,$a,$s*.213);
}
sub anklepitch {my $s=shift;-.08-.22*$s*cos($pedal+.33)}
sub pedals {
    for my $s(-1,1){
        my $p=ma($bb,$Z,.148*$s);my $tip=crankpos($s);
        my $shaft=[$tip->[0],$tip->[1],$p->[2]];
        my $a=anklepitch($s);
        tube('polish',[.026,.021,.014,.018],14,3,$Z,undef,$p,between($p,$shaft,.2),between($p,$shaft,.79),$shaft);
        for my $p1($p,$shaft){
            cap('brass',.022,ma($p1,$Z,-.008*$s),ma($p1,$Z,.013*$s));
            cap('steel',.013,ma($p1,$Z,.013*$s),ma($p1,$Z,.02*$s),undef,6);
        }
        cap('gun',.012,$shaft,ma($tip,$Z,.086*$s));
        egg('gun',$tip,rz([.082,0,0],$a),rz([0,.017,0],$a),.081);
        for my $side(-1,1){
            my $foot=add($tip,rz([.054*$side,0,0],$a));
            cap('rubber',.019,ma($foot,$Z,-.079),ma($foot,$Z,.079));
            cap('brass',.012,ma($foot,$Z,.076*$s),ma($foot,$Z,.082*$s));
            rod('steel',.007,ma($foot,$Z,.078*$s),ma($tip,$Z,.078*$s));
        }
    }
}
sub frame {
    my $seatlug=between($bb,$seat,.782);my $crown=[.639,.778,0];
    my $head=between($bar,$crown,.119);my $foot=between($bar,$crown,.859);
    my $brace=between($seatlug,$bb,.084);
    rod('red',.034,$bb,$seatlug);rod('red',.038,$bb,$foot);
    tube('red',.031,18,4,$Z,undef,$seatlug,add($seatlug,[.26,.006,0]),add($head,[-.24,.003,0]),$head);
    cap('red',.046,$bar,$crown);
    rod('polish',.023,between($bb,$seat,.74),$seat);
    cap('red',.049,ma($bb,$Z,-.085),ma($bb,$Z,.085));
    cap('gun',.034,ma($bb,$Z,-.115),ma($bb,$Z,.115));
    for my $edge ([$bb,$foot,.038],[$seatlug,$head,.031],[$bb,$seatlug,.034],[$bar,$crown,.046]){
        my ($u,$v,$r)=@$edge;
        for my $x(.068,.095,.917,.94){
            cap($x==.068||$x==.94?'wine':'gold',$r+.002,between($u,$v,$x),between($u,$v,$x+.009));
        }
        for my $s(-1,1){
            rod('gold',.0018,ma(between($u,$v,.147),$Z,$s*$r),ma(between($u,$v,.856),$Z,$s*$r),undef,6);
        }
    }
    for my $s(-1,1){
        my $o=[0,0,.082*$s];my $a=add($rear,$o);my $b=add($front,$o);
        tube('red',[.011,.015,.013,.017],12,3,$Z,undef,$a,between($a,ma($seatlug,$Z,.067*$s),.45),ma(between($rear,$seatlug,.88),$Z,.053*$s),ma($seatlug,$Z,.019*$s));
        tube('red',[.015,.017,.019,.02],12,3,$Z,undef,$a,ma(between($rear,$bb,.48),$Z,.074*$s),ma(between($rear,$bb,.81),$Z,.069*$s),ma($bb,$Z,.05*$s));
        tube('red',[.031,.027,.024,.019,.014],15,5,$Z,undef,$crown,add($crown,[.026,-.032,.071*$s]),[.71,.594,.08*$s],[.783,.498,.082*$s],$b);
        for my $p ($a,$b){
            my $extra=($p==$a && $s>0)?.053:0;
            cap('wine',.026,ma($p,$Z,-.009*$s),ma($p,$Z,.009*$s));
            cap('polish',.021,ma($p,$Z,$extra*$s),ma($p,$Z,($extra+.015)*$s),undef,8);
            cap('brass',.015,ma($p,$Z,($extra+.014)*$s),ma($p,$Z,($extra+.027)*$s),undef,6);
        }
    }
    for my $p ($seatlug,$bar,$crown){
        my $dir=unit(subtr($p==$seatlug?$seat:$bar,$p==$seatlug?$bb:$crown));
        cap('steel',.047,ma($p,$dir,-.014),ma($p,$dir,.02));
        cap('brass',.048,ma($p,$dir,-.003),ma($p,$dir,.005));
    }
}
sub saddle {
    for my $s(-1,1){
        my $x=$seat->[0]-.108;
        tube('gun',.008,10,5,$Z,undef,[$x,1.095,.063*$s],[-.328,1.107,.037*$s],[-.23,1.15,.029*$s],[-.18,1.174,.036*$s]);
        my @pts;
        for my $i(0..38){
            my $a=TAU*3.4*$i/38;
            push @pts,[$x+.026*cos($a),1.095+.09*$i/38,.068*$s+.026*sin($a)];
        }
        tube('steel',.0054,7,1,$Y,undef,@pts);
    }
    my @profile=([-.532,1.206,.002,.003],[-.519,1.203,.023,.087],[-.461,1.197,.039,.132],[-.37,1.187,.035,.12],[-.25,1.185,.027,.067],[-.156,1.19,.026,.053],[-.135,1.192,.004,.006]);
    loft('leather',26,5,map {section([$_->[0],$_->[1],0],[0,$_->[2],0],[0,0,$_->[3]])} @profile);
    for my $s(-1,1){
        tube('gold',.003,7,5,$Y,undef,map {[$_->[0],$_->[1],$_->[3]*$s]} @profile);
        bead('brass',[-.465,1.194,.132*$s],.008);
    }
}
sub stem {
    my $p=[.619,1.271,0];
    tube('polish',.020,16,6,$Z,undef,$bar,[.548,1.173,0],[.554,1.233,0],$p);
    cap('gun',.032,ma($p,$Z,-.032),ma($p,$Z,.032));
    for my $s(-1,1){
        my $g=[.483,1.351,.281*$s];my $h=[.324,1.36,.321*$s];
        tube('polish',.015,14,6,$Y,undef,$p,ma($p,$Z,.118*$s),[.622,1.30,.213*$s],[.575,1.335,.257*$s],$g);
        cap('brass',.018,ma($p,$Z,.084*$s),ma($p,$Z,.098*$s));
        cap('leather',.027,$g,$h,undef,22);
        for my $i(0..8){
            my $u=between($g,$h,$i/8);
            my $a=unit(subtr($h,$g));
            cap(($i==0||$i==8)?'brass':'suede',.028,ma($u,$a,-.002),ma($u,$a,.002));
        }
        tube('gun',.005,7,7,$Y,undef,$g,[.58,1.27,.19*$s],[.688,1.139,.117*$s],[.705,.945,.09*$s],[.656,.843,.031*$s]);
        tube('steel',[.009,.009,.005],10,4,$Y,undef,$g,[.446,1.292,.255*$s],[.372,1.28,.267*$s]);
    }
    my $d=[.62,1.36,.151];
    cap('gun',.015,ma($d,$Y,-.073),$d);
    egg('gold',$d,.048,.032,.048);
    cap('brass',.049,ma($d,$Y,-.018),ma($d,$Y,-.008));
    bead('steel',ma($d,$Y,.031),.009);
    my $light=[.817,1.08,0];
    tube('steel',.009,10,4,$Z,undef,$bar,[.695,1.014,0],ma($light,$Y,-.046));
    egg('wine',ma($light,$X,-.026),.089,.067,.065);
    cap('brass',.066,ma($light,$X,.011),ma($light,$X,.039));
    egg('lamp',ma($light,$X,.039),.026,.057,.058);
}
sub bike {
    wheel($rear,1);wheel($front,0);
    frame();chain();pedals();saddle();stem();
}

sub timing {
    my $t=shift;
    $time=$t;
    $pedal=TAU*(.721*$t+.018*sin(4.3*$t)-.086*ease(3.02,3.72,$t)+.027*ease(4.52,5.4,$t))+.28;
    $spin=$pedal*$teeth/$sprocket;
    $travel=$spin*$R;
    $gust=ease(2.88,3.28,$t)*(1-ease(3.8,4.84,$t));
    $alarm=ease(2.895,3.28,$t)*(1-ease(3.66,4.49,$t));
    $flick=sin(14*$t)*$gust;
    $bank=.013*sin($pedal-.69)+.061*bump($t,3.24,.16)-.043*bump($t,3.62,.24)+.026*bump($t,4.12,.21);
    $high=ease(4.46,5.29,$t);
    $stretch=.011*sin(2*$pedal-.8)-.08*bump($t,3.14,.134)+.057*$alarm+.048*$high;
    $headup=.022*sin($time*4.6)+.046*sin($time*2.1)-.15*bump($t,3.14,.166)+.115*$alarm+.154*$high;
    $pitch=.009*sin($pedal*2)-.074*bump($t,3.16,.2)+.048*$alarm+.039*$high;
    $azim=.407-.325*ease(-.43,3.44,$t)-.065*ease(3.54,6.63,$t);
    my $pull=ease(2.43,3.72,$t)*(1-ease(4.02,5.34,$t));
    $focus=6.17+.67*ease(0,3.64,$t)+.84*$pull;
    $viewport=3.06+.082*ease(0,3.56,$t)+.752*$pull;
    $aim=[.014-.1*$pull,1.353+.338*$pull+.044*ease(3.73,6,$t)+.009*sin($t*2.91),0];
    my $Y=1.56+.107*ease(0,3,$t)+.167*$pull;
    my $D=sqrt($focus**2-($Y-$aim->[1])**2);
    $cam=[$aim->[0]+$D*sin($azim),$Y,$D*cos($azim)];
}
sub glaze {
    my ($name,$c,$u,$v,$x,$y,$lo,$hi,$value,$warp)=@_;
    sendf(5,$mat{$name},@$c,$u,$v,$x,$y,$lo,$hi,$value,$warp);
}
sub swatch {
    my ($v,@pairs)=@_;my $a=shift @pairs;
    for my $p(@pairs){return blend($a->[1],$p->[1],sat(($v-$a->[0])/($p->[0]-$a->[0]))) if $v<=$p->[0];$a=$p}
    return col($a->[1]);
}
my $sun=-.318;
sub sky {
    my $D=440;my @sky;
    for my $r ([-.11,'e89a82'],[-.005,'ffb580'],[.012,'ffca8e'],[.036,'f4b694'],[.071,'cb9ca0'],[.119,'799bae'],[.175,'4089aa'],[.26,'19658c'],[.44,'0a385c']){
        for my $i(0..34){
            my $u=-1.34+$i*.069;
            my $f=exp(-(($u-$sun)/.37)**2)*exp(-(($r->[0]-.04)/.115)**2);
            my $rgb=blend($r->[1],'ffde9b',$f*.90);
            push @sky,[ma($cam,[$u,$r->[0],-1],$D),$rgb,$u,$r->[0]];
        }
    }
    grid('cloud',35,9,@sky);
    my $p=ma($cam,[$sun,.061,-1],$D*.411);
    glow($p,48,41,0,3,[71,46,17]);glow($p,20.6,20.6,0,2,[107,78,37]);
    glow($p,8.4,8.4,0,1,[91,66,45]);glow($p,6.35,6.35,0,.039,[230,249,221]);
    glow($p,83,11.8,0,3,[43,25,6]);
    # Wind-sheared banks. Their wisps stretch along the horizon.
    for my $bank(0..23){
        my $x=-1.16+1.97*noise($bank,2.32);
        my $d=215+152*noise($bank,96);
        my $height=.008+.135*noise($bank,84)**2;
        my $base=.002+.155*noise($bank,36);
        my $length=.081+.222*noise($bank,72);
        my $q=($base<.029?.39:($base<.102?.72:.34));
        $height=min($length*.097,$height*.43*$q);
        my $center=[$d*$x+27-$travel-.18*$time,$d*$base,-$d];
        my $C=(abs($x-$sun)<.33)?0:1;
        my $low=$C?'de9889':'fda071';my $hi=$C?'ffcf94':'ffde96';
        if($base>.12){$low='9e98a3';$hi='ffce9a'}
        my @q;
        for my $j(0..3){
            for my $i(0..39){
                my $u=$i/39;
                my $b=sin(PI*$u)**.81;
                my $c=.67+.21*sin(17*$u+$bank*2)+.1*sin(39*$u+1.2*$bank)+.05*cos(72*$u+$bank);
                my $yy=$base+.004*($u-.5)*sin($bank*7.4)+$height*$b*($j==0?-.168:$j==1?0:$j==2?$c*.84:$c);
                my $x=$center->[0]+$d*$length*($u-.5);
                my $rgb=($j==0?$hi:$j==1?$low:$j==2?blend($low,$hi,.53):$hi);
                push @q,[[$x,$d*$yy,-$d],$rgb,$u,$j*.03];
            }
        }
        grid('mist',40,4,@q);
    }
}
sub ocean {
    material('sea','ffffff',31,0,0,0,0,0,.651,3.43,0,.128,0,.18*$time,.92*$time);
    glaze('sea',[3,7,9],1.28,5.25,.2*$time,.8*$time,.03,.71,.122,.56);
    glaze('sea',[1,1,5],.297,1.76,.24*$time,.6*$time,-.37,-.79,-.13,.22);
    glaze('sea',[16,21,15],3.7,12.7,.027*$time,1.5*$time,.36,.71,.16,.75);
    my @p;
    for my $i(0..65){
        my $v=$i/65;my $D=1/lerp(1/8,1/248,$v);
        my $hue=swatch($v,[0,'126a74'],[.31,'098a97'],[.57,'1d919d'],[.72,'3290a1'],[.87,'3a7897'],[.96,'697e99'],[1,'c99895']);
        for my $j(0..46){
            my $s=-1.29+.046*$j;
            my $x=$cam->[0]+$s*$D;my $z=$cam->[2]-$D;
            my $a=$s-$sun;
            my $f=exp(-($a/(.174-.087*$v))**2);
            my $k=exp(-($a/(.083-.05*$v))**2);
            my $rgb=blend($hue,'f8b45e',$f*(.23+.62*$v));
            $rgb=blend($rgb,'ffe495',$k*(.24+.57*$v));
            my $u=($x+$travel)*min(1,25/$D);
            my $V=($z+3)*min(1,21/$D)**.7;
            push @p,[[$x,-.11,$z],$rgb,$u,$V];
        }
    }
    grid('sea',47,66,@p);
    # Long highlights crossing the slopes of the swells, with shorter
    # golden facets in the direct reflection of the sun.
    for my $i(0..1759){
        my $h=noise($i,86.31);
        my $D=1/lerp(1/10.6,1/153,$h);
        my $u=1.65*noise($i,84.1)-1.021;
        $u-=($travel-$time*.22)/$D;
        $u+=2.06*floor((.74-$u)/2.06);
        my $q=$u-$sun;
        my $k=exp(-($q/(.157-.068*$h))**2);
        my $sunlit=$k>.154;
        my $lum=.5+.5*sin(6*$time+7.737*$i);
        my $j=noise($i,91);
        my $w=(.0018+.020*$j**2)*$D;
        my $v=(.00022+.0006*noise($i,17)**2)*$D;
        my $x=$cam->[0]+$D*$u;my $z=$cam->[2]-$D+.28*sin(1.3*$time+$i*3);
        my $p=[$x,-.062+.027*sin($i*1.24+$time*3),$z];
        my $b=.3+.48*$lum+.35*noise($i,2.713);
        my $rgb=blend([57,78,66],[305,208,95],$k);
        glow($p,$w,$v,.026*sin($i*9),1.47,mul($rgb,$b*$b));
        glow($p,$w*1.2,$v*5,0,2,mul($rgb,.23*$b*$b)) if $sunlit;
    }
}
sub island {
    my ($center,$z,$width,$height,$seed,$color,$atmos)=@_;
    my @land;
    for my $v(0,.28,.74,.912,1){
        for my $i(0..97){
            my $u=$i/97;
            my $a=sin($u*PI)**.7;
            my $r=.66+.15*sin(18*$u+$seed)+.109*cos(37*$u+1.3*$seed)+.043*sin(91*$u+6*$seed)+.02*noise($i,$seed);
            my $h=$height*$a*$r;
            my $x=$center-$travel+$width*($u-.5);
            my $j=$z+.15*$height*(1-$v)+.29*sin(4.3*$seed+$u*40);
            my $c=blend($atmos,$color,sat($v*1.08));
            $c=blend($c,'eaa08b',.2*sat(cos(21*$u+$seed))+.047*noise($i,24));
            push @land,[[$x,$v*$h-.14,$j],$c,$u,$v];
        }
    }
    grid('mist',98,5,@land);
}
sub beacon {
    my $p=[45.7-$travel,1.43,-73];
    my $t=sub {add($p,[@_])};
    island(46.7,-73.6,14.3,2.59,1.347,'424969','996f70');
    loft('cloud',30,1,map {section($t->(0,$_->[0],0),[$_->[1],0,0],[0,0,$_->[1]],$_->[2])}
        ([-.86,.84,'938182'],[.14,.74,'ffdab2'],[.24,.625,'f3c7a6'],[3.61,.405,'ffe6bd'],[3.8,.642,'f3b290'],[3.88,.637,'633e49']));
    for my $i(1..3){
        my $r=.628-.0557*$i;
        egg('cloud',$t->(.093,$i*.89,$r),.052,.166,.054,'67424a',9);
    }
    my $a=$t->(0,4.13,0);
    cap('cloud',.36,$t->(0,3.89,0),$t->(0,4.54,0), '8b4e46');
    cap('glow',.363,$t->(0,4.04,0),$t->(0,4.46,0),'ffedab');
    loft('cloud',13,1,section($t->(0,4.47,0),[.58,0,0],[0,0,.58],'583349'),section($t->(0,4.833,0),[.04,0,0],[0,0,.04],'d8412f'));
    rod('cloud',.027,$a,$t->(0,5.11,0),'453247');
    glow($t->(0,4.29,.39),.84,.78,0,2,[122,95,43]);
    glow($t->(0,4.29,.42),2.4,.066,0,2,[126,87,45]);
    egg('cloud',$t->(1.44,.03,.946),.92,.39,.55,'f7c192',9);
    egg('cloud',$t->(1.37,.33,1.02),1.01,.21,.57,'a53d28',9);
}
sub sails {
    my ($n,$x,$z,$scale)=@_;
    my $p=[$x-$travel+.334*$time,-.03,$z];
    my $at=sub {add($p,mul([@_],$scale))};
    my $a=$at->(0,3.26,0);
    tube('cloud',[.001,.109,.131,.005],8,3,$Z,'6b4a55',$at->(-1.21,.221,0),$at->(-.56,.12,0),$at->(.61,.12,0),$at->(1.26,.231,0));
    rod('cloud',.016,$p,$a,'704a53');
    for my $s(-1,1){
        my @v;
        for my $j(0..6){
            for my $i(0..5){
                my $u=$i/5;my $v=$j/6;
                my $q=.063+$u*(1-$v)*($s<0?1.04:.869);
                push @v,[$at->($s*$q,.42+($s>0?2.07:2.77)*$v+.142*$u*(1-$v),.19*sin($u*PI)*(1-$v)),
                    $n&&$s==1?'ffb174':blend('ffcf99','fff5ce',.5*sin(PI*$u)+.43*$v)];
            }
        }
        grid('cloud',6,7,@v);
    }
}
sub distance {
    island(-91,-173,185,11.92,.28,'7a6d90','d9a090');
    island(94,-192,145,10.9,2.97,'806588','da9b86');
    island(-72,-114,69,7.34,1.7,'495478','af8585');
    island(88,-113,71,9.67,.3,'4e5475','b88480');
    island(60,-81,24,3.93,2.4,'444669','996576');
    beacon();
    sails(1,-25,-36,1.006);sails(0,-26,-48,.63);sails(0,24,-46,.89);
}
sub masonry {
    # Integrate a short portion of the passing stonework's screen motion.
    my $v=$R*TAU*$teeth/$sprocket*(.721+.0774*cos(4.3*$time));
    sendf(6,$mat{road},-.0112*$v,0,0);
    sendf(6,$mat{stone},-.0087*$v,0,0);
    glaze('stone',[8,5,2],82,72,2,1,.41,.73,-.15,.4);
    glaze('road',[12,8,6],6.7,10,$travel*6.7,1,.04,.83,-.067,.4);
    my $start=-$travel+1.241*floor($travel/1.241);
    for my $j(0..5){
        my $z=-1.444+.69*$j;my $dz=.69;
        for my $i(-6..6){
            my $x=$start+$i*1.241-.48*($j%2);my $l=1.241;
            my $c=blend('b9826e','cf9676',noise($i+floor($travel/1.241),$j+6));
            quad('road',$c,[$x,0,$z],[$x+$l,0,$z],[$x,0,$z+$dz],[$x+$l,0,$z+$dz]);
            quad('stone','8a6057',[$x,.0002,$z],[$x+.006,.0002,$z],[$x,.0002,$z+$dz],[$x+.006,.0002,$z+$dz]);
        }
        quad('road','885558',[-8,.0003,$z],[7,.0003,$z],[-8,.0003,$z+.006],[7,.0003,$z+.006]);
    }
    my $front=-1.32;my $width=1.378;my $k=floor($travel/$width);
    my $startx=$width*$k-$travel;
    for my $i(-8..6){
        my $x=$startx+$i*$width;
        my $a=$x+.006;my $b=$x+$width;
        my $c=blend('cb9173','edb989',noise($k+$i,23));
        my @q;
        for my $r ([0,.003,'78575b'],[.038,.038,'82615d'],[.084,.038,'bea177'],[.106,.015,'ac8066'],[.122,.003,$c],[.349,.003,$c],[.37,.024,'7f595c'],[.384,.033,'e6ad77'],[.405,.042,'cf9976'],[.465,.042,'e4ae7b'],[.48,.027,'ffcc8c'],[.48,-.394,'ffd796']){
            my ($y,$z,$col)=@$r;
            for my $xx($a-.004,$a+.009,$b-.011,$b+.002){
                my $d=$xx<$a||$xx>$b?.014:0;
                my $f=mul(col($col),$d?.68:1);
                push @q,[[$xx,$y,$front+$z-$d],$f,$xx+$travel,$y+$z*.1];
            }
        }
        grid('stone',4,12,@q);
    }
    quad('cloud','59404d',[-11,0,-1.394],[10,0,-1.394],[-11,.471,-1.394],[10,.471,-1.394]);
}
# The swell steepens towards the parapet. Foam runs out along the crest,
# then several sheets break free. Mist and heavier drops have separate paths.
sub swell {
    my $t=$time-3;return if $t<-.95||$t>.57;
    my $x0=12.973-$travel;
    my $a=ease(-.94,-.18,$t)*(1-ease(.043,.4,$t));
    my $z=-1.76+min(0,$t)*9.3;
    my @g;
    for my $row ([-.33,-.035,'167583'],[-.01,.26,'057b86'],[.149,.59,'199da5'],[.27,.819,'4fc0c3'],[.35,.897,'a7e7de'],[.24,.964,'ffefd1'],[.08,1.0,'ffffe1'],[-.065,.967,'bae5de'],[-.43,.76,'53acb2'],[-1.31,.31,'288d9b'],[-2.43,.0,'2a8e9c']){
        for my $i(0..96){
            my $u=$i/96;my $v=$u-.434;
            my $f=sin(PI*$u)**.76;
            my $phi=54*$u+5*$t;my $ripple=.058*sin($phi)+.029*sin(2.34*$phi)+.046*noise($i,38);
            my $height=$a*$f*(1.14+.107*sin(20*$u)+$ripple);
            my $y=$height*$row->[1]-.076;
            my $x=$x0+6.68*$v;
            my $d=$z+$row->[0]-3.57*$v**2+.40*sin(7*$u+2.1)+$ripple*.54;
            my $c=blend('138499',$row->[2],sat(1.47*$height));
            push @g,[[$x,$y,$d],$c,$u*3.1,$row->[1]];
        }
    }
    grid('mist',97,11,@g);
    for my $i(0..135){
        my $u=noise($i,7.49);my $v=$u-.434;
        my $h=$a*sin(PI*$u)**.76;
        my $x=$x0+6.68*$v;my $d=$z+.12-3.57*$v**2+.4*sin(7*$u+2.1);
        my $y=$h*(1.14+.107*sin(20*$u)+.206*noise($i,1.913)*(.63+.37*sin(14*$t+$i)))-.062;
        my $r=.007+.038*noise($i,37.3)**2;
        next if $y<.235;
        egg('foam',[$x,$y,$d],$r*1.58,$r,$r,'fffff3',8);
    }
}
sub burst {
    my $t=$time-3;return if $t<-.074||$t>1.57;
    my $x0=12.62-$travel;
    material('surf','ffffff',31,0,0,0,0,0,8,10,0,.056,0,-.4*$t,-.56*$t);
    glaze('surf',[26,28,24],5.82,7.54,.33*$time,-1.03*$time,.10,.72,.077,.89);
    glaze('surf',[11,21,26],14,21,.7*$time,-1.69*$time,.32,.66,.064,1.22);
    for my $i(0..21){
        my $u=$i/21;
        my $delay=-.051+.127*$u+.066*noise($i,2.122);
        my $age=$t-$delay;
        next if $age<=0||$age>1.183;
        my $x=$x0+3.575*($u-.43);
        my $z=-2.055+.26*noise($i,4.876);
        my $vx=3.61*($u-.56)+1.475*(noise($i,5.819)-.5);
        my $vy=3.51+1.74*noise($i,44.8)+.83*sin($u*PI);
        my $vz=.293+1.64*noise($i,7.224);
        my $width=(.147+.297*noise($i,52.9))*(1+.69*$age);
        my $ttl=1-ease(.363,.692,$age);
        next if $ttl<.019;
        my @water;my @lip;
        for my $j(0..13){
            my $v=$j/13;
            for my $k(0..12){
                my $r=$k/6-1;
                my $rag=.27*sin(17*$r+8*$t+11*$i)+.29*sin(9*$r+6*$i)+.226*cos($r*21+13*$t);
                my $d=max(0,$age-$v*(.009*$rag+.012*$r**2));
                my $fade=sin(PI*.5*$v);
                my $wave=$vx*$d*$fade;
                my $height=.421+$v**.873*($vy*$d-5.48*$d*$d+.09*sin(PI*$v))*$ttl;
                my $a=$x+$wave+$width*$r*(1-.126*$v+.134*$rag+.112*sin($t*14+6*$v));
                my $b=$height+$d*$v**2*(.34*$rag-.304*$r**2+.14*sin(4*$r+$i));
                my $c=$z+$vz*$d*$fade-.266*$v+.12*sin(3*$r+3*$v+$i);
                $c=min(-1.67,$c) if $b<.514;
                my $light=sat(.137+.193*$r+$v**1.4+.245*$rag+.193*sin($i*3+$v*7));
                my $hue=swatch($light,[0,'2b91a3'],[.22,'55bbbd'],[.44,'98e1dc'],[.73,'d3f4e8'],[1,'fffae5']);
                $hue=blend($hue,'ffefd2',sat(($v-.71)*2.3));
                my $p=[$a,$b,$c];
                push @water,[$p,$hue,$r*.57,$v];
                push @lip,$p if $j==13;
            }
        }
        grid('surf',13,14,@water);
        if($ttl>.12){
            for my $k(0..$#lip){
                my $n=noise($k,$i+.441);my $r=(.031+.057*$n**2)*$ttl;
                my $p=$lip[$k];next if $p->[1]<.443;
                egg('mist',$p,$r*1.35,$r*.86,$r,'eef5e0',10);
                glow(ma($p,$Z,$r*.97),$r*3.49,$r*3.49,0,2,[17,14,10]);
                for my $m(0..1){
                    my $off=(.17+.21*$n)*(.38+.53*sin(18*$time+$k*3+$i*7+$m*6));
                    my $q=add($p,[.082*sin($k*15+$m*7+$age),$off,.036*cos($i*7+$m)]);
                    my $j=$r*(.13+noise($i*7+$k,$m+.98)*.36);
                    egg('mist',$q,$j*1.19,$j,$j,'e9fffa',7);
                }
            }
        }
    }
    # Fast leading filaments peel off the backlit fan.
    for my $i(0..33){
        my $u=noise($i,9.62);my $d=$t+.014-.132*$u-.069*noise($i,13.95);
        next if $d<0||$d>1.072;
        my $vx=4.7*($u-.54)+2.2*(noise($i,14.92)-.5);
        my $vy=3.77+3.2*noise($i,41.67);
        my $vz=.55+1.48*noise($i,42.326);
        my $x=$x0+3.6*($u-.43);my $z=-1.97;
        my @f;
        for my $q(0..6){
            my $s=$q/6;my $a=lerp(max(0,$d-.303),$d,$s);
            push @f,[$x+$vx*$a+.018*sin($q*.7+$i+5*$d),.43+$vy*$a-5.88*$a*$a,$z+$vz*$a];
        }
        my $w=.013+.016*noise($i,8.85);
        my @r=map {$w*$_*(1-ease(.25,.56,$d))+.0003} (1.1,.92,.77,.497,.289,.236,.435);
        tube('mist',\@r,7,3,$Z,'e8fff6',@f) if $d<.56;
        bead('mist',$f[-1],$w*.62,'fffdde',9) if $f[-1][1]>.55;
    }
    for my $i(0..1243){
        my $u=noise($i,26.6);
        my $d=$t+.033-.137*$u-.228*noise($i,31.02)**2;
        next if $d<0;
        my $vel=noise($i,96.1);
        my $vx=3.5*($u-.54)+4.82*(noise($i,32.97)-.5);
        my $vy=2.21+6.083*$vel;
        my $vz=.7+2.43*noise($i,41.6);
        my $x=$x0+3.648*($u-.443)+$vx*$d;
        my $y=.39+$d*$vy-5.17*$d**2;
        my $z=-1.918+$vz*$d;
        next if $y<.532||$x< -4.69||$x>4.47;
        my $p=[$x,$y,$z];
        my $r=.0037+.016*noise($i,64.9)**5;my $f=.51+.42*sin(13*$time+7.11*$i);
        my $v=[$vx,$vy-10.34*$d,$vz];my $a=-atan2($v->[1],$v->[0]);
        my $tint=blend([158,200,233],[329,234,132],sat($y*.35+noise($i,78.45)*.4));
        if($r>.010){
            my $ax=unit($v);my $by=unit(cross($Z,$ax));
            egg('foam',$p,mul($ax,$r*(1+.099*len($v))),mul($by,$r*.83),mul(cross($ax,$by),$r*.92),'d6fcfd',8);
        }
        glow(ma($p,$Z,$r),$r*1.29+.0021*len($v),$r*1.17,$a,1.28,mul($tint,.53+.71*$f));
        glow($p,$r*3.66,$r*3.66,0,2,mul($tint,.066+.139*$f));
        if($f>.84&&$r>.009){
            glow($p,$r*5.3,$r*.21,-.25,2,[189,153,81]);
            glow($p,$r*.21,$r*4.15,-.25,2,[162,141,73]);
        }
    }
}

sub setting {
    sky();ocean();distance();masonry();swell();burst();
}

# Feather controls are two endpoints, the bending point, a surface normal,
# breadth, thickness and colours at the calamus, vane and tip.
sub curve {
    my ($a,$b,$c,$u)=@_;
    return between(between($a,$b,$u),between($b,$c,$u),$u);
}
sub plume {
    my ($mat,$a,$b,$c,$up,$width,$thick,$ca,$cb,$cc,$shaft,$shape)=@_;
    $shape//=0;
    my @r;my @line;
    for my $q ([0,.28,.55],[.16,.72,.97],[.37,1,1],[.58,.96,.9],[.77,.755,.69],[.915,.417,.5],[1,.015,.065]){
        my ($t,$w,$h)=@$q;$w*=(1+$shape*($t-.4));
        my $cent=curve($a,$b,$c,$t);
        my $dir=unit(between(subtr($b,$a),subtr($c,$b),$t));
        my $wide=unit(cross($dir,$up));my $n=cross($wide,$dir);
        my $rgb=$t<.4?blend($ca,$cb,$t/.4):blend($cb,$cc,($t-.4)/.6);
        push @r,section($cent,mul($wide,$width*$w),mul($n,$thick*$h),$rgb,-.76*$w);
        push @line,ma($cent,$n,$thick*$h*.995);
    }
    loft($mat,$shaft?16:12,3,@r);
    if($shaft){
        my $rad=min(.0027,$width*.052);
        tube('quill',[map {$rad*$_} (1,.94,.85,.67,.47,.21,.05)],5,2,undef,$shaft,@line);
    }
}
sub feet {
    for my $s(-1,1){
        my $p=crankpos($s);
        my $a=anklepitch($s);
        my $heel=add($p,rx(rz([-.094,.070,.016*$s],$a),.32*$s));
        my $knee=[-.116+.038*cos($pedal)*$s,1.29+.018*sin($pedal)*$s,.241*$s];
        my $delta=subtr($heel,$knee);my $l=len($delta);my $unit=mul($delta,1/$l);
        my ($fem,$shin)=(.469,.541);
        my $xo=($l**2+$fem**2-$shin**2)/(2*$l);
        my $yo=sqrt(max(.0001,$fem**2-$xo**2));
        my $joint=ma(ma($knee,$unit,$xo),unit(cross($unit,$Z)),$yo);
        $joint->[2]+=.021*$s;
        my $outer=mul($Z,$s);my $n=unit(cross(subtr($heel,$joint),$Z));
        my $seg=sub {
            my ($t,$w,$h,$col)=@_;section(between($joint,$heel,$t),mul($n,$w),mul($outer,$h),$col);
        };
        loft('web',16,4,map {$seg->(@$_)} ([0,.047,.044,'d36230'],[.125,.036,.041,'e06c25'],[.58,.028,.035,'f8a031'],[.83,.029,.03,'fcb349'],[1,.048,.043,'e97527']));
        egg('web',$joint,.059,.054,.048,'e9852d');
        egg('web',$heel,.056,.054,.051,'f69125');
        for my $i(0..11){
            my $t=.202+.049*$i;
            my $r=.03+.004*(1-$t);
            my $axis=unit(subtr($heel,$joint));
            my $p=between($joint,$heel,$t);
            loft('web',12,1,map {section(ma($p,$axis,.002*$_),mul($n,$r*(1-.07*$_*$_)),mul($outer,$r*1.16*(1-.07*$_*$_)),'f5a344')} (-1,0,1));
        }
        my $hip=[-.243,1.468,.189*$s];
        my $u=unit(cross($Z,subtr($joint,$knee)));
        loft('down',24,4,section($hip,[.072,0,0],mul($outer,.079),'c4b6b1'),
            section($knee,[.145,0,0],mul($outer,.135),'f9e9d8'),
            section(between($knee,$joint,.48),mul($u,.106),mul($outer,.106),'efe4d7'),
            section(between($knee,$joint,.78),mul($u,.071),mul($outer,.076),'d2c8c7'),
            section($joint,mul($u,.023),mul($outer,.032),'a59087'));
        for my $i(-2..2){
            my $d=$i/2;
            my $dr=add(mul($u,$d),mul($outer,sqrt(1-$d*$d)));
            my $a=ma($knee,$dr,.105);
            my $b=ma(between($knee,$joint,.50),$dr,.126);
            my $c=ma(between($knee,$joint,.82+.04*sin($i*7)),$dr,.071);
            plume('down',$a,$b,$c,unit(ma($dr,$outer,.24)),.053,.022,'d0c4bd','f8eee0','f0e0cc');
        }
        # Membrane stretches between three rounded toes. The ankle rocks
        # about the pedal axle, which is shared with the radial crank.
        $rig=pose($O,$a,-.096*$s,.327*$s,ma($p,$Y,.010));
        my @web;
        for my $i(0..11){
            my $t=$i/11;
            for my $j(-10..10){
                my $v=$j/10;my $curve=sin(PI*abs($v));
                my $x=-.092+$t*(.309-.031*$v*$v-.05*$curve*$t*$t);
                my $y=.028+.031*(1-$t)**4+.018*$t**3-.008*$curve*$t;
                my $z=.016*$s*(1-$t)+$v*(.033+.084*$t);
                my $c=blend('d94c1d','ff9829',sat(1.19*$t-.36*$curve));
                push @web,[[$x,$y,$z],$c,$v,$t];
            }
        }
        grid('web',21,12,@web);
        for my $v(-1,0,1){
            my $L=.216-.031*$v*$v;
            tube('web',[.028,.020,.015,.012,.009,.001],12,4,$Z,'ffaf38',
                 [-.089,.061,.016*$s+.027*$v],[-.043,.041,.043*$v+.006*$s],[.047,.032,.074*$v],
                 [$L-.039,.038,.111*$v],[$L,.047,.117*$v],[$L+.011,.043,.12*$v]);
        }
        tube('web',[.031,.023,.001],9,3,$Z,'f68524',[-.094,.062,.01*$s],[-.128,.044,.017*$s],[-.151,.034,.006*$s]);
        $rig=undef;
    }
}
my ($bodyPose,$headPose);
sub body {
    my @body=(
      [-1.196,1.70,.024,.04,'bfaeac'],[-1.08,1.696,.138,.211,'ddd8d6'],
      [-.873,1.681,.272,.312,'f5edde'],[-.594,1.63,.384,.378,'fff8e8'],
      [-.335,1.614,.425,.404,'fff7e9'],[-.103,1.603,.461,.409,'f7eee4'],
      [.139,1.586,.426,.349,'fff8ee'],[.319,1.595,.307,.276,'fff7e8'],
      [.433,1.657,.155,.155,'f9efe7'],[.477,1.70,.005,.005,'e1d5cb']);
    loft('chalk',52,6,map {section([$_->[0],$_->[1],0],[0,$_->[2],0],[0,0,$_->[3]],$_->[4])} @body);
    for my $i(-5..5){
        my $s=$i/5;
        my $x=-1.592+.206*abs($s)**1.74+.037*sin($i*1.75)+.034*$gust;
        my $y=1.795+.06*$s+.054*$s**2+.035*sin($pedal-$s)+.096*$gust+.044*sin($i*1.9+16*$time)*$gust;
        plume('silk',[-.822,1.685,.17*$s],[-1.22,1.736,.284*$s],[$x,$y,.381*$s],[0,.94,.19*$s],
            .091,.034,'b7a7ac','ebeaeb','fff3d9','e8d6bc',-.39);
    }
}
sub neck {
    my @rings;
    my @spine=([.061,1.423,.199,.194,0,'cbbba7'],
       [.119,1.61,.320,.295,0,'f8ecdd'],[.15,1.78,.302,.264,.04,'fff7e7'],
       [.115,1.939,.254,.211,.21,'fff8ee'],[.042,2.091,.188,.173,.46,'fff8ed'],
       [-.005,2.208,.164,.155,.64,'fff3dc'],[-.007,2.327,.151,.149,.81,'fff5e3'],
       [.037,2.438,.17,.173,.96,'fff3da'],[.098,2.506,.151,.165,1,'faeccc'],
       [.171,2.536,.084,.105,1,'eed7b4']);
    for my $q(@spine){
        my ($x,$y,$w,$d,$t,$col)=@$q;
        my $p=[$x,$y,0];
        my $c=between(place($p,$bodyPose),place($p,$headPose),$t);
        my $b=between(rotatepoint($X,$bodyPose),rotatepoint($X,$headPose),$t);
        my $z=between(rotatepoint($Z,$bodyPose),rotatepoint($Z,$headPose),$t);
        push @rings,section($c,mul($b,$w),mul($z,$d),$col);
    }
    loft('down',46,6,@rings);
    # Slender mantle plumes break the back of the S-curve.
    for my $s(-1,1){
        for my $i(0..8){
            my $t=$i/8;
            my $j=4+$i*.34;
            my $k=int($j);my $p=between($rings[$k][0],$rings[$k+1][0],$j-$k);
            my $r=$rings[$k][1][0];
            my $a=add($p,[-$r*.63,0,$s*.080]);my $b=add($p,[-$r*.83-.035,-.097,$s*.094]);
            my $c=add($p,[-$r*.91-.028-.078*$gust-.017*sin($i*7),-.184+.021*sin($time*4+$i)+.074*$gust,$s*(.074+.012*sin($i*7))]);
            plume('down',$a,$b,$c,[-.62,.26,$s*.62],.043,.012,'d9c9b4','fff7dc','f9e5c2');
        }
    }
}
sub head {
    my @head=(
        [-.17,2.472,.013,.008,'eacfa8'],[-.119,2.476,.137,.121,'ffe6b2'],
        [-.012,2.50,.195,.181,'fff2d5'],[.112,2.50,.231,.219,'fff5dd'],
        [.237,2.494,.222,.226,'fff4db'],[.362,2.483,.168,.186,'ffeed1'],
        [.442,2.47,.108,.132,'ffdbaa'],[.492,2.47,.032,.066,'ffdb93']);
    loft('down',52,5,map {section([$_->[0],$_->[1],0],[0,$_->[2],0],[0,0,$_->[3]],$_->[4])} @head);
    my $rf=1.23*$alarm+.27*$flick+.19*sin(6.6*$time);
    for my $i(-5..5){
        my $s=$i/5;my $q=abs($s);
        my $tipx=-.323+.121*$q+.036*sin(9*$i)+.02*cos(5*$time+3*$s);
        my $lift=.082*$rf+.037*sin(2.43*$i)+.026*sin(7*$time+2*$s);
        my $ty=2.663-.124*$q+$lift+.091*$high;
        plume('silk',[.232,2.634-.068*$q,.10*$s],[.007,2.802-.07*$q+.051*$rf,.188*$s],[$tipx,$ty,.195*$s],[0,1,.48*$s],
           .062,.028,'f9dcb3','fff1c6','ffdf95',$i%2?'ffeac1':undef);
    }
    for my $s(-1,1){
        for my $i(0..7){
            my $t=$i/7;my $y=2.56-.17*$t;my $z=.207-.044*$t;
            my $tail=[-.162-.052*$t-.042*sin($i*8.7),2.49-.203*$t+.018*sin(2.87*$i)+.061*$rf,$s*(.123-.024*$t)];
            plume('silk',[.235,$y,$s*($z-.016)],[.011,$y+.039-.024*$t,$s*($z+.024)],$tail,[-.25,.11,$s],.047,.012,'feeccb','fff4db','ffdfae');
        }
    }
}
sub eye {
    my ($s)=@_;
    my $blink=max(map {bump($time,$_,.057)} (.696,2.202,3.107,4.41,5.652));
    $blink=sat(($blink-.11)*1.32);
    my $twitch=bump($time,1.501,.34);
    my $eye=[.303,2.566,.18*$s];
    my $out=[.276,.11,.955*$s];my $right=unit([.961,0,-.276*$s]);my $up=mul(unit(cross($out,$right)),$s);
    my $at=sub {ma(ma(ma($eye,$right,$_[0]),$up,$_[1]),$out,$_[2])};
    my $fac=.91+.108*$alarm;
    egg('keratin',$at->(.026,-.003,-.009),mul($right,.126),mul($up,.094),mul($out,.029),'f0a338',32);
    egg('web',$at->(.011,-.005,.008),mul($right,.093),mul($up,.087),mul($out,.025),'e27024',30);
    my ($rx,$ry,$depth)=(.068,.082*$fac,.05);
    egg('black',$at->(0,0,.014),mul($right,$rx+.004),mul($up,$ry+.004),mul($out,$depth),undef,32);
    egg('eye',$at->(0,0,.021),mul($right,$rx),mul($up,$ry),mul($out,$depth),'fff4c5',36);
    my $on=sub {
        my ($x,$y,$z)=@_;$at->($rx*$x,$ry*$y,.021+$depth*sqrt(max(.0,1-$x*$x-$y*$y))+$z);
    };
    my $gx=.206-.211*$twitch-.39*bump($time,3.56,.25)+.046*$high;
    my $gy=-.062-.12*bump($time,1.054,.25)+.093*$alarm-.12*$high;
    my $k=.935-.090*$alarm+.012*$twitch;
    my @iris;
    for my $b ([.0001,'0b0d17'],[.484,'151424'],[.494,'132638'],[.562,'6ad7cf'],[.662,'29a6ad'],[.729,'18647d'],[.761,'192535']){
        my ($r,$col)=@$b;
        for my $i(0..48){
            my $a=TAU*$i/48;my $x=$gx+$k*$r*cos($a);my $y=$gy+$k*$r*($rx/$ry)*sin($a);
            my $c=mul(col($col),1-(.18+.10*sin($i*4.61))*sin($a));
            push @iris,[$on->($x,$y,.0016+.003*(.76-$r)),$c];
        }
    }
    grid('eye',49,7,@iris);
    my $lid=$blink*1.23;
    for my $q ([-.18,.235,.0125],[.19,-.12,.0046]){
        my $xx=$gx+$q->[0];my $yy=$gy+$q->[1];my $rr=$q->[2];
        if(1-$lid>$yy+.06){
            egg('glow',$on->($xx,$yy,.0055),mul($right,$rr),mul($up,$rr),mul($out,.0045),$rr>.01?'ffffed':'baeaff',16);
        }
    }
    for my $dir(-1,1){
        my $cover=($dir==1?(.111+.127*$high-.087*$alarm):.052);
        my $stop=lerp(1-$cover,$dir>0?-.25:.25,$blink);
        my (@skin,@lash);
        for my $j(0..12){
            my $r=$j/12;my $b=lerp(asin($stop),PI*.5,$r);
            my $y=$dir*sin($b);my $a=cos($b);
            for my $i(0..22){
                my $th=PI*$i/22;
                my $x=-cos($th)*$a;
                my $p=$on->($x,$y,.008);
                push @skin,[$p,blend('9f3515','ffb944',sat($r*3.6))];
                push @lash,$p if !$j;
            }
        }
        grid('keratin',23,13,@skin);
        tube('black',$dir==1?.0038:.0025,7,1,$out,undef,@lash);
    }
    my $rise=.017*$alarm-.012*$high+.006*sin(4.3*$time);
    for my $i(0..8){
        my $a=-.47+.225*$i;
        my $p=$at->(.077*sin($a),-.086*cos($a),.023);
        bead('web',$p,.0016+.0013*sin(1.224*$i)**2,'eea431',8);
    }
    my $a=$at->(-.091,.064+$rise,-.001);
    my $b=$at->(-.047,.111+$rise,.025);
    my $c=$at->(.056,.083+.024*$alarm,.009);
    plume('down',$c,$b,$a,$out,.023,.012,'dca14e','fff6cd','ffd88c');
    tube('keratin',[.001,.006,.004,.001],9,6,$out,'944425',$at->(-.086,.056+$rise,.009),$at->(-.029,.092+$rise,.022),$at->(.046,.075+.023*$alarm,.013),$at->(.072,.035,.009));
}
sub asin {atan2($_[0],sqrt(max(0,1-$_[0]**2)))}
sub bill {
    my $open=.004+.003*sin(6.4*$time)+.014*bump($time,1.37,.15)+.142*bump($time,3.435,.223)+.044*bump($time,3.92,.174)+.021*bump($time,5.015,.18);
    my $breath=.014*sin(6*$time-.13)+.04*$gust+.036*sin(21*$time)*$alarm;
    # Dorsal ridge, nail, oral slit and the edge of the lower mandible.
    my @bill=([.273,2.455,.159,.089,'e98127'],[.374,2.467,.166,.110,'ffa52f'],
        [.506,2.466,.138,.115,'ffc04d'],[.682,2.442,.125,.096,'ffc65c'],
        [.928,2.407,.106,.077,'ffb444'],[1.222,2.362,.099,.066,'ffa436'],
        [1.514,2.324,.083,.060,'ff9f28'],[1.70,2.302,.071,.057,'fe8725'],
        [1.783,2.292,.061,.055,'f26222'],[1.817,2.276,.042,.047,'dc451e'],
        [1.82,2.246,.011,.016,'ac321d']);
    my (@top,@ridge);
    for my $q(@bill){
        my ($x,$y,$r,$h,$color)=@$q;
        push @top,section([$x,$y+.37*$h,0],[0,0,$r],[0,.72*$h,0],$color,-.13);
        push @ridge,[$x,$y+1.07*$h,0];
    }
    loft('keratin',32,6,@top);
    tube('keratin',[.001,.011,.014,.011,.008,.006,.005,.005,.006,.004,.001],9,6,$Z,'ffda75',@ridge);
    my @skin=([.174,2.41,.143,.051],[.265,2.431,.174,.203],[.39,2.447,.177,.306],[.573,2.435,.17,.364],
        [.756,2.409,.16,.349],[.993,2.371,.142,.30],[1.236,2.335,.123,.234],[1.477,2.304,.108,.167],[1.62,2.282,.087,.115],
        [1.72,2.269,.063,.06],[1.773,2.265,.027,.014],[1.78,2.264,.003,.002]);
    my (@pouch,@flat);
    
    for my $i(0..$#skin-1){
        for my $j(0..5){
            my $t=$j/6;my @q;
            for my $d(0..3){
                my ($a,$b,$c,$e)=map {$skin[min($#skin,max(0,$i+$_))][$d]} (-1,0,1,2);
                push @q,$b+.5*$t*(($c-$a)+$t*((2*$a-5*$b+4*$c-$e)+$t*(3*($b-$c)+$e-$a)));
            }
            push @flat,\@q;
        }
    }
    push @flat,$skin[-1];
    my (@lipA,@lipB,@lower,@upper);
    for my $i(0..$#flat){
        my ($x,$y,$w,$h)=@{$flat[$i]};my $v=($x-.17)/1.61;
        my $d=$open*$v;my $f=$breath*sin(PI*$v);
        my $r=$w*(1+.36*$f);
        for my $j(0..48){
            my $a=PI*$j/48;my $q=sin($a);
            my $z=$r*cos($a)*(1+.053*$q);
            my $u=$y-$d-($h+$f)*$q;
            $u+=.0035*sin($a*19+3*$v+.5*sin($time*11)*$gust)*$q*sin(PI*$v);
            my $rgb=blend('ffb82c','ed4a20',sat($q*.79+.13*$v));
            $rgb=blend('be4319',$rgb,ease(0,.19,$q));
            $rgb=blend('fbc78d',$rgb,ease(.017,.197,$v));
            push @pouch,[[$x,$u,$z],$rgb,$a*.67,$v];
        }
        push @lipA,[$x,$y-$d,$w];push @lipB,[$x,$y-$d,-$w];
        my $fold=1-ease(.093,.46,$v);
        my $top=.021+.33*$d*$fold;
        my $low=.011+.65*$d*$fold;
        push @upper,section([$x,$y+.011,0],[0,0,$w*.976],[0,$top,0],'86311e');
        push @lower,section([$x,$y-$d+.006,0],[0,0,$w*.979],[0,$low,0],blend('80262d','dd6034',1-$fold));
    }
    loft('web',18,1,@upper);
    loft('web',18,1,@lower);
    grid('bag',49,scalar @flat,@pouch);
    for my $s(-1,1){
        my @rib=map {[$_->[0],$_->[1]+.025*$_->[3],$s*.976*$_->[2]]} @bill;
        tube('keratin',[.001,.008,.008,.007,.006,.005,.005,.005,.004,.003,.001],9,6,undef,'fd781e',@rib);
        my @low=($s>0?@lipA:@lipB);
        my @rad=map {.001+.012*(sin(PI*$_/$#low)**.41)} (0..$#low);
        tube('web',\@rad,10,1,undef,'ffc34a',@low);
        tube('keratin',[.004,.013,.009,.001],10,5,$Z,'c46a27',[.357,2.552,.134*$s],[.43,2.562,.098*$s],[.526,2.551,.09*$s],[.628,2.522,.079*$s]);
        tube('keratin',[.001,.006,.001],8,4,$Z,'843827',[.409,2.559,.114*$s],[.459,2.561,.106*$s],[.508,2.551,.099*$s]);
        for my $i(0..15){
            my $u=$i/15;my $p=between($rib[2],$rib[6],$u);
            bead('web',add($p,[0,.004+.006*sin(2.5*$i),.002*$s]),.0026+.0008*sin(7*$i),'b94d1e',7);
        }
    }
}
# Wing station curves run along the leading and trailing edges. The wrist
# swings out of the body, the primaries lag the wrist, then the coverts settle.
sub spline {
    my ($q,$t)=@_;$t=sat($t)*$#$q;
    my $i=min($#$q-1,int($t));$t-=$i;
    my ($a,$b,$c,$d)=@$q[max(0,$i-1),$i,$i+1,min($#$q,$i+2)];
    return [map {$b->[$_]+.5*$t*(($c->[$_]-$a->[$_])+$t*((2*$a->[$_]-5*$b->[$_]+4*$c->[$_]-$d->[$_])+$t*(3*($b->[$_]-$c->[$_])+$d->[$_]-$a->[$_]))) } 0..2];
}
sub wing {
    my ($s)=@_;my $near=$s>0;
    my $clock=$time+($near?0:.094);
    my $phase=sub {my $q=$clock-$_[0];ease(3.00,3.60,$q)*(1-ease(4.01,4.87,$q))};
    my $e=$phase->(0);
    my $shake=$gust*(.056*sin(12*$clock+.91*$s)+.022*sin(27*$clock));
    my $rest=.013*sin($pedal+.7*$s)+.009*sin(7*$time);
    my $elbowOpen=$near?[[.11,1.816,.21],[-.157,1.893,.588],[-.406,2.095,.882],[-.54,2.292,1.093],[-.66,2.415,1.212]]:
                         [[.11,1.816,.21],[.04,2.017,.523],[-.077,2.289,.831],[-.058,2.605,1.026],[.016,2.779,1.139]];
    my $restL=[[.142,1.769,.243],[-.024,1.888,.309],[-.371,1.946,.312],[-.754,1.894,.239],[-1.043,1.786,.146]];
    my $restT=[[-.132,1.418,.311],[-.35,1.366,.345],[-.576,1.355,.337],[-.82,1.367,.297],[-1.015,1.395,.25],[-1.211,1.442,.205],[-1.378,1.495,.159],[-1.511,1.55,.129],[-1.581,1.629,.096],[-1.589,1.704,.077],[-1.529,1.787,.052]];
    my $tips=$near?[[-.254,1.414,.316],[-.567,1.365,.501],[-.884,1.352,.729],[-1.105,1.432,.908],[-1.305,1.514,1.084],
                    [-1.578,1.669,1.237],[-1.812,1.959,1.364],[-1.951,2.303,1.469],[-1.809,2.585,1.542],[-1.487,2.821,1.53],[-1.028,3.008,1.41]]:
                  [[-.297,1.458,.323],[-.616,1.528,.563],[-.859,1.646,.669],[-1.049,1.792,.84],[-1.21,2.034,.993],
                    [-1.305,2.266,1.124],[-1.28,2.649,1.273],[-1.101,3.011,1.425],[-.769,3.306,1.51],[-.336,3.537,1.527],[.136,3.619,1.409]];
    my $shape=sub {
        my ($u,$v,$layer)=@_;
        my $sweep=$phase->(.088*$u+.149*$v-.053);
        my $a=between(spline($restL,$u),spline($elbowOpen,$u),$phase->(.096*$u-.063));
        my $b=between(spline($restT,$u),spline($tips,$u),$sweep);
        my $q=between($a,$b,$v);my $amp=.41+.59*$u;
        my $delay=.038*sin(18*$clock+8*$u)*$gust;
        my $ruffle=.051*bump($clock,3.102+.08*$u,.091)+.024*bump($clock,4.975+.06*$u,.124);
        $q->[1]+=($rest+$shake*$sweep+($delay+$ruffle)*($v*.9+.19))*$amp+.023*sin(PI*$v);
        $q->[0]-=$sweep*.047*sin(9*$time+3*$u)*$v;
        my $sag=sin(PI*$v)*(.105+.064*sin(PI*$u))*($near?1:1-1.59*$sweep);
        $q->[2]=$s*($q->[2]+$sag+.24*$amp*sin(PI*$sweep)+$ruffle)+$layer;
        return $q;
    };
    my $normal=$near?[.24,.30,1]:[-.07,.08,1];
    # Upper arm and carpal joint under the feather tracts.
    my @root;
    for my $i(0..12){
        my $u=$i/12;my $a=$shape->($u,.012,0);my $b=$shape->($u,.65,0);
        my $r=(.023+.051*sin(PI*$u))*(1-.88*$u);
        my $p=$shape->($u,.308,0);
        $p->[2]-=.061;
        push @root,section($p,mul(subtr($b,$a),.43*(1-.48*$u)),[0,0,$r],blend('e7cfb2','d0cfdb',$u));
    }
    loft('chalk',26,3,@root);
    for my $row(0..3){
        my $n=(23,24,21,19)[$row];
        my $end=(1,.623,.401,.223)[$row];
        my $thick=(.018,.017,.017,.019)[$row];
        my $z=(0,.031,.052,.067)[$row];
        for my $i(reverse 0..$n-1){
            my $u=($i+.45)/$n;
            my $t=$end-.047*$row*$u+.026*sin($i*4.784+$row);
            my $v0=(.16,.072,.009,-.025)[$row];
            my $u0=max(0,$u-(.089+.022*$row)*sin(PI*$u));
            my $u1=$u-(.004+.024*$row)*sin(PI*$u);
            my $a=$shape->($u0,$v0,$z-.056);
            my $b=$shape->($u1,$v0+($t-$v0)*.475,$z+.034);
            my $c=$shape->($u,$t,$z+.006*sin($i*1.85));
            my $width=.94*len(subtr($shape->($u+.5/$n,.81*$t,0),$shape->($u-.5/$n,.81*$t,0)));
            $width=min(.167,max(.041,$width));
            $width*=1.04-.024*$row;
            my $last=$row==0&&$u>.49;
            if(!$row){
                $c->[1]+=.015*sin($i*8.67)+$e*.038*sin($clock*13-$i*1.42);
                $c->[0]+=$e*.024*cos($clock*11-$i*1.67);
            }
            my $tip=blend('fff4dc','e3e2e6',.5+.46*sin(3.1*$i+1.17*$row));
            if($last){
                $width*=.778-.105*$e;
                $c=ma($c,unit(subtr($c,$a)),(.042+.161*$e)*(1-.49*$u));
                $b->[1]+=.048*$e;
                $b->[2]+=.052*sin($i*2.43)*$e;
                plume('ink',$a,$b,$c,$normal,$width,$thick,'c9ced2','253446',blend('10192e','303950',.42+.35*cos($i*3.33)),'526071',-.14);
            }elsif($row==0&&$u>.405){
                plume('ink',$a,$b,$c,$normal,$width,$thick,'e4dad4','afb5c0','465360','c4cbd3',.54);
            }else{
                my $color=blend('fffbe9','f5f8ff',.45+.39*sin(5.1*$i));
                plume('silk',$a,$b,$c,$normal,$width,$thick,'dfd4c8',$color,$tip,$row<2?'ede1d2':undef,.42-.116*$row);
            }
        }
    }
    # A rounded row of marginal feathers follows the bones.
    my @rim;
    for my $i(0..16){
        my $u=$i/16;my $r=.037+.035*sin(PI*$u)**.6-.036*$u;
        my $p=$shape->($u,.034,.024);
        push @rim,section($p,mul(unit(subtr($shape->($u,.9,0),$shape->($u,0,0))),$r),
              [0,0,1.25*$r],blend('fff0ce','fff6ea',$u));
    }
    loft('down',22,3,@rim);
    for my $i(0..22){
        my $u=($i+.6)/24;
        my $a=$shape->(max(0,$u-.112),.067,.014);
        my $b=$shape->($u-.032,-.065,.093-.043*$u);
        my $c=$shape->($u+.037,.085+.017*sin($i*1.45),.088-.031*$u);
        plume('down',$a,$b,$c,$normal,.041,.013,'f0dcc2','fff9e9','faefde');
    }
}
sub wings {wing(-1);wing(1)}

sub rider {
    my $drift=[.018*sin($pedal),.006*sin(2*$pedal+.22),.016*sin($pedal+.89)];
    $bodyPose=pose($seat,$pitch,0,-.51*$bank,$drift);
    my $yaw=-.045-.157*bump($time,1.52,.4)-.10*$alarm+.042*$high;
    my $p=[.067,2.433,0];
    my $move=add(subtr(place($p,$bodyPose),$p),[.026*sin(4*$time)-.06*$alarm-.036*$high,$stretch,-.026*$alarm]);
    $headPose=pose($p,$headup,$yaw,-.54*$bank,$move);
    feet();
    $rig=$bodyPose;body();wings();$rig=undef;
    neck();
    $rig=$headPose;head();bill();eye(-1);eye(1);
    $rig=undef;
}
for my $f ($first..$first+$count-1){
    $buf='';$roll=0;
    timing(6*$f/$total);lens_and_light();setting();
    $roll=$bank;bike();rider();
    print $out pack('L',length($buf)/4),$buf or die $!;
    read($ack,my $token,1)==1 or die "Incomplete frame $f";
}
close $out or die "Rasterizer failed";
