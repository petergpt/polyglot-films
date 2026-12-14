# A live field of overlapping lamellae, seen obliquely. Each scale keeps its
# own random stream even when a neighbouring scale leaves the field of view.
use strict;use warnings;
our ($t,$W);my @maps;
sub interference {
    my ($v)=@_;
    my @pig=(0x321d6a,0x1333b9,0x007bea,0x0cc5df,0x03ac81,0x62af37,0xf1a425,0xff7c09);
    my $z=clamp($v*7,0,6.999);return tint($pig[int $z],$pig[1+int $z],frac($z));
}
sub leaf {
    my ($gx,$gy,$row,$j)=@_;
    my $wave=.0062*$gx+.0021*$gy-1.95*$t;
    my $phase=sin($wave)+.40*cos(.011*$gy+.8*$t)+.15*sin(.022*$gx-.47*$t);
    my $x=$gx+16*sin($wave)+11*cos(.004*$gy+1.96*$t);
    my $y=$gy+14*sin($wave+.54)+13*sin(.006*$gy+1.41*$t);
    return if $x<-180 || $x>2100 || $y<-168 || $y>1270;
    my $angle=-.458+.146*cos(.0027*$gx+.004*$gy)+.092*cos($wave)+rand(.255)-.127;
    my $s=.798+rand(.252)+.045*sin($wave);
    my $z=$gx+.28*$gy+89*sin(.005*$gy);
    my $eye=dist(($gx-1759)*.95,($gy+116)*1.28);
    my $orient=.385+.194*cos(.0043*$gx+.0033*$gy)+.162*sin(.0055*$gy-.0031*$gx);
    $orient+=.31*$phase+.145*sin(.014*$gx+.009*$gy)+rand(.18)-.09;
    $orient=mix($orient,.91+.091*sin($wave),.82*ease(230,335,$eye)*ease(560,440,$eye));
    my $melanin=.88*ease(356,288,$eye)+.69*ease(486,548,$eye)*ease(662,556,$eye);
    my $body=interference($orient);
    my $edge=interference($orient+.128);
    my $sat=1-.56*rand()**4;
    my $shine=ease(.26,1,.54+.30*cos(.019*$gx-$t*1.8)+rand(.56)-.28);
    my $deep=tint(0x040e19,$body,.168*$sat);
    $body=tint(0x060b18,$body,(1-$melanin)*$sat);
    $edge=tint(0x051326,$edge,(1-$melanin)*$sat);
    my $top=tint($body,0xeafff5,.10+$shine*.42);
    my $sy=1.205+rand(.273);save();xf($x,$y,$angle,$s,$sy);
    my $teeth=3+int(rand(4));
    my @points=(0,-13,-134,2,-22,-101,-61,-64,-44,12);
    for my $i(1..$teeth){
        my $u=-44+$i*88/$teeth;
        my $v=9+12*(1-($u/44)**2)+rand(7);
        push @points,2,$u-12,34+rand(9),$u-4,$v-10,$u,$v;
    }
    push @points,2,59,-33,29,-96,15,-132,3;
    path(@points);
    col(0x01050b,.4);stroke(8);
    col(0x00030a,.57);stroke(3);
    lin(9,-128,-3,30,0,0x041220,1,.31,$deep,1,.59,$body,1,.81,tint($body,$edge,.65),1,1,$deep,1);
    fill();
    col($top,.57);stroke(.84);

    lin(-46,1,48,-3,0,0x00030a,.77,.21,0x13132a,.13,.45,0xc6ffff,.04+$shine*.12,
        .62,0x071629,.04,.93,0x030b15,.49,1,0x010a12,.91);fill();
    my $curve=int rand(256);my $step=int rand(256);
    if($shine>.06){
        rad(-13,-25,0,-13,-25,34,0,$top,.29*$shine,1,$top,0);
        fill();
    }
    push @maps,[$x,$y,$angle,$s,$sy,($step<<8)+int(255*$shine),($curve<<8)+255,\@points];
    restore();
}
sub detail {
    snap(5);
    for my $slot (6,7){
        erase();
        for my $e(@maps){
            save();xf(@$e[0..4]);path(@{$e->[7]});
            my $c=$e->[$slot-1];
            if($slot==6){lin(-56,0,56,0,0,$c,1,1,$c+0xff0000,1)}
            else{lin(0,-137,0,48,0,$c,1,1,$c+0xff0000,1)}
            fill();restore();
        }
        snap($slot);
    }
    shade(6,0,0,1920,1080,$W/1920);
}
sub membrane {
    @maps=();
    col(0x020c18);wash();
    for my $i(reverse(-18..18)){
        for my $j(-19..19){
            srand(15519+47*($i+23)+$j);
            my $u=69.5*($j+($i%2)*.49)+rand(17)-8.5;
            my $v=79*$i+rand(24)-12;
            my $x=960+.8944*$u+.4472*$v+42*sin(.0032*$u+.0016*$v);
            my $y=540-.4472*$u+.8944*$v+43*cos(.0035*$u-.0026*$v);
            leaf($x,$y,$i,$j);
        }
    }
    detail();
    # Scattered fine sensory hairs grow from the folded membrane.
    srand(379);
    for(1..131){
        my $gx=rand(1920);my $gy=rand(1080);my($dx,$dy)=drift($gx,$gy,$t);
        my ($x,$y)=($gx+$dx,$gy+$dy);my $l=25+rand(142);
        my $off=19*cos(.025*$gx+1.36*$t);
        path(0,$x,$y,2,$x+5,$y+.38*$l,$x+13+$off,$y+.78*$l,$x+39+$off,$y+$l);
        col(0x010315,.33);stroke(2);
        lin($x,$y,$x,$y+$l,0,0x9ee3d7,.13,.62,0xaad7da,.52,1,0xb8edf1,0);
        stroke(.96);
    }
    # Tilted plane of focus following the path of the heavy bead.
    snap(9);blur(9,5,3);
    my ($nx,$ny)=(29,18);my @uv;
    for my $j(0..$ny){
        for my $i(0..$nx){
            my($x,$y)=(1920*$i/$nx,1080*$j/$ny);
            my $f=abs(($y-525)-.44*($x-960)-52*sin(1.7*$t));
            push @uv,$x,$y,.95*ease(187,744,$f);
        }
    }
    grid(9,0,0,1920,1080,$nx,$ny,@uv);
    rad(947,536,141,962,526,1222,0,0x000116,0,.63,0x010716,.14,1,0x000413,.76);wash();
}
sub lens {
    my ($x,$y,$r,$elong,$ax,$ay,$sr,$join,$seed)=@_;
    $ax//=$x;$ay//=$y;$sr//=.1;$join//=.1;$seed//=0;
    snap(1);
    shade(3,min($x-$r*1.87,$ax-$sr*1.73),min($y-$r*1.88,$ay-$sr*1.86),
        max($x+$r*1.98,$ax+$sr*1.91),max($y+$r*1.98,$ay+$sr*1.91),
        $x,$y,$r,$elong,$ax,$ay,$sr,$join,cos(3*$t+$seed),sin(1.83*$t+$seed),$seed);
}
sub roll {
    my $v=shift;
    return (282+221*$v+24*sin(1.41*$v)+7*sin(3.6*$v),
            227+102*$v+24*sin(2.127*$v)+8*sin(4.22*$v))
}
sub drift {
    my ($x,$y,$u)=@_;
    my $wave=.0062*$x+.0021*$y-1.95*$u;
    return (16*sin($wave)+11*cos(.004*$y+1.96*$u),14*sin($wave+.54)+13*sin(.006*$y+1.41*$u));
}
sub draw {
    membrane();snap(0);
    for my $tr ([179,802,26],[229,838,10],[145,739,8],[1125,111,18],[1685,341,33],[1639,293,9],[1478,123,15],[614,799,21],[657,785,8]){
        my ($x,$y,$r)=@$tr;my ($dx,$dy)=drift($x,$y,$t);
        lens($x+$dx,$y+$dy,$r,1,undef,undef,undef,undef,$x);
    }
    my ($x,$y)=roll($t);
    my $R=149;my $stretch=1+.023*sin(7*$t)+.013*cos(13.7*$t);
    my @neck;
    for my $event ([2,86,.31],[3.5,104,.565]){
        my ($when,$r,$angle)=@$event;
        my $age=$t-$when;my $s=ease(0,.46,$age);
        my ($hitx,$hity)=roll($when);
        my $cx=$hitx+($R+$r)*cos($angle);
        my $cy=$hity+($R+$r)*sin($angle);
        my ($ux,$uy)=drift($cx,$cy,$when);
        my ($vx,$vy)=drift($cx,$cy,$t);
        $cx+=$vx-$ux;$cy+=$vy-$uy;
        if($age<-.095){lens($cx,$cy,$r,.996+.014*cos(6*$t),undef,undef,undef,undef,0)}
        elsif($age<.46){
            my $b=ease(.06,.46,$age);
            my $drop=$r*(1-.994*$b**1.18);
            my $link=mix(.5,83,ease(-.09,.17,$age))*(1-.88*$b);
            @neck=(mix($cx,$x,$b),mix($cy,$y,$b),$drop,$link,0);
        }
        $R=($R**3+$r**3*ease(.08,.44,$age))**(1/3);
        $stretch+=.127*exp(-max(0,$age-.25)*3.1)*sin(16.1*($age-.18))*ease(.135,.35,$age);
    }
    lens($x,$y,$R,$stretch,@neck);
}
1;
