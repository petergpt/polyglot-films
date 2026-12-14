use strict;use warnings;
our ($t,$theta,$yaw,$head,$turning,$rise,$reach,$flare,$waist,$hips,$shoulder,$open,$brake);
sub legs {
    for my $side(-1,1){
        my $up=$side>0?$rise:0;
        my $toe=$side>0?basept(79-66*$up,824-98*$up,36-16*$up):basept(0,826,0);
        my $axis=$theta+.56*$side;
        my $arch=.26+.57*$rise+.90*$up;
        my $heel=[rotate_at($toe,$axis,0,-59*sin($arch),-59*cos($arch))];
        my $ankle=[rotate_at($toe,$axis,0,-48*sin($arch)-24*cos($arch)-12,-48*cos($arch)+16*sin($arch))];
        my $hip=basept(34*$side,$hips,0);
        my $knee;
        if($side<0){
            $knee=basept(-28,$hips+152,9-23*$rise);
        }else{
            # IK on the free leg. Swing the knee away from the standing calf.
            my @d=difference($ankle,$hip);my $l=sqrt(sum(map{$_**2}@d));
            my $angle=sin($theta);my @q=place(.93,0,.367);
            my $v=($q[0]*$d[0]+$q[1]*$d[1]+$q[2]*$d[2])/($l*$l);
            my @n=normalise(map{$q[$_]-$v*$d[$_]}0..2);
            my $height=sqrt(max(0,161**2-($l*.482)**2));
            $knee=offset(lerp3($hip,$ankle,.482),map{$_*$height}@n);
        }
        tube($hip,$knee,'skin',15,-.03,28,.23,33,.65,23,.94,16,1.03,15);
        ball($knee,16,17,16,$theta,'skin',12,7);
        tube($knee,$ankle,'skin',14,0,15,.19,20,.35,20.5,.62,14,.91,9.4,1.041,10);
        my $p=lerp3($heel,$toe,.35);
        tube($ankle,$p,'skin',13,-.18,9,.4,11,1,13);
        tube($heel,$toe,'shoe',14,-.03,10,.19,13,.52,9,.83,13.2,1.04,9.5);
        ball(offset($toe,0,-5,0),13,8.5,13,$axis,'shoe',14,7);
        tube($ankle,$p,'gild',13,.11,10.9,.22,11.5);
        my $heelend=[rotate_at($heel,$axis,0,13*cos($arch),-13*sin($arch))];
        tube($heel,$heelend,'dark',9,-.1,7,1.1,4.4);
        tube($heel,$toe,'gild',12,.82,13.8,.86,13.6);
    }
}
sub bodice {
    my @profile=(
      [-55,15,17,'skin'],[-38,16,15,'skin'],[-23,22,18,'skin'],
      [-17,44,23,'skin'],[-8,63,29,'skin'],[2,73,34,'skin'],
      [15,68,37,'skin'],[22,61,40,'skin'],[22.1,61.5,40.6,'gild'],
      [26.8,61.8,41.2,'shine'],[27.6,62,41.3,'wine'],
      [32,61,41.4,'satin'],[43,58,42,'satin'],[54,53,37,'wine'],
      [75,46,32,'satin'],[95,41,29,'satin'],[98,42,30,'gild'],
      [101,43,31,'shine'],[104,45,31,'wine'],[110,46,31.5,'wine'],[114,47,32,'gild'],
      [116,48,33,'shine'],[118,49,34,'wine'],[139,60,43,'wine'],[170,69,47,'wine']);
    my $n=68;my $last;
    for my $row(@profile){
        my ($y,$rx,$rz,$m)=@$row;my $l=current();
        my $u=ease(162,33,$y);
        my $a=mix($theta,$yaw,$u);
        for my $i(0..$n-1){
            my $v=TAU*$i/$n;my ($si,$co)=(sin($v),cos($v));
            my $bust=exp(-(($y-37)/24)**2)*max(0,$co)**1.2*(1-.29*exp(-($si/.23)**2));
            my $z=$co*$rz+9*$bust;
            my $line=($y>=15 && $y<=43)?ease(15,21,$y)*ease(47,29,$y):0;
            my $front=13*exp(-($si/.259)**2)*max(0,$co)-3.4*cos(3*$v);
            my $neckline=$line*($front+14*max(0,-$co));
            my $yy=$shoulder+$y+$neckline+5*$si*$turning*ease(99,0,$y)*cos($theta);
            my @n=place(normalise($si,.25*sin(($y-39)/28)-.27*ease(15,-14,$y),$co*1.38),$a);
            my $color=lit($m,@n,.96);
            if($y>=31 && $y<96){
                my $line=sin($v*6.0+.46*$co);
                $color=tint($color,0x380218,.27*($line+.96));
                $color=tint($color,0xf5a53c,.82) if $i%11==0;
            }
            vert(place($si*$rx,$yy,$z,$a),$color);
        }
        linker($last,$l,$n,1) if defined $last;$last=$l;
    }
    # Necklace and suspended drop.
    my @chain;
    for my $i(-9..9){
        my $v=$i/9;
        push @chain,basept(26*$v,$shoulder-13+17*(1-$v*$v),36-16*$v*$v,$yaw);
    }
    curvepaint(\@chain,'shine',1.49);
    ball(basept(0,$shoulder+7,39,$yaw),4.4,7,2.8,$yaw,'gild',9,6);
    ball(basept(0,$shoulder+6,41,$yaw),2.9,4,2,$yaw,'rose',8,6);
}
sub armvec {
    my($side,$angle,$az,$length)=@_;
    return (place($side*$length*cos($angle)*cos($az),-$length*sin($angle),$length*cos($angle)*sin($az),$yaw));
}
sub hands {
    my($wrist,$side,$angle,$az,$high)=@_;
    my $curl=1-$open;
    my $accent=.22*sin(4.82*$t+$side);
    my $a=$angle+.48*$high+.16-.4*$open+$accent;
    my @D=armvec($side,$a,$az,1);
    my @U=armvec($side,$a+1.5707963,$az,1);
    my @V=cross(@D,@U);
    my $twist=1.07*sin($t*3.86+$side*1.32)+.51*$high;
    my @P=map{$U[$_]*cos($twist)+$V[$_]*sin($twist)}0..2;
    my @Q=map{$V[$_]*cos($twist)-$U[$_]*sin($twist)}0..2;
    my $base=offset($wrist,map{$_*20}@D);
    tube($wrist,$base,'skin',9,-.19,7.1,.66,9.1,1.1,7.8);
    for my $i(0..3){
        my $k=$i-1.5;
        my $l=(18.8,21.6,20.4,16.5)[$i];
        my $out=$k*(.077+.154*$open+.046*cos(3.5*$t));
        my $b=.18+.28*$curl+.161*sin(3.04*$t+.65*$i+$side);
        my $p=offset($base,map{$P[$_]*$k*4.1}0..2);
        my $m=offset($p,map{.61*$l*($D[$_]+$out*$P[$_]+$b*.18*$Q[$_])}0..2);
        my $f=offset($m,map{.42*$l*($D[$_]*cos($b)+$P[$_]*$out+$Q[$_]*sin($b))}0..2);
        tube($p,$m,'skin',6,-.21,2.45,1.08,1.93);
        tube($m,$f,'skin',6,-.15,2.09,.77,1.59,1.04,1.12);
        ball($f,1.3,1.5,1.42,0,'rose',5,3);
    }
    my $thumb=offset($base,map{-8*$D[$_]+8*$P[$_]}0..2);
    my $q=offset($thumb,map{9*$D[$_]+6*$P[$_]+6*$Q[$_]}0..2);
    tube($thumb,$q,'skin',7,-.31,3.8,1.05,2.61);
}
sub cuff {
    my ($sh,$el,$side)=@_;
    my @d=normalise(difference($el,$sh));
    my @u=normalise(-$d[1],$d[0],0);
    my @v=cross(@d,@u);
    my $last;my $n=60;
    for my $row([.001,17.4,'skin'],[.019,18.1,'gild'],[.038,18.7,'shine'],
                [.05,19.2,'wine'],[.11,20.6,'satin'],[.23,23.2,'rose'],
                [.31,25.7,'satin'],[.32,26.8,'gild'],[.34,27,'shine']){
        my ($k,$r,$m)=@$row;my $l=current();
        for my $j(0..$n-1){
            my $a=TAU*$j/$n;my $f=cos(6*$a+$side*.72+1.9*$k);
            my $rad=$r+5*$f*$k;my $p=lerp3($sh,$el,$k+.097*$k*$f);
            my @nv=map{$u[$_]*cos($a)+$v[$_]*sin($a)}0..2;
            my @point=map{$p->[$_]+$nv[$_]*$rad}0..2;
            vert(@point,lit($m,@nv,.94+.16*$f));
        }
        linker($last,$l,$n,1) if defined $last;$last=$l;
    }
}
sub arms {
    for my $side(-1,1){
        my $high=($side==1)?$reach:$reach*(.85-.46*$turning*(.6+.4*cos($theta)));
        my $upper=-.97+1.89*$high+.729*$open+
            .15*$turning*sin(1.3*$theta)+.04*sin(3*$t+$side);
        my $fore=-.46+2.49*$high+.904*$open+.24*$turning*sin($theta*1.01+$side);
        my $az=.19+.24*$reach*sin(2.74*$t+$side*.7)-.09*$open;
        my $sh=basept(62*$side,$shoulder+2+5*$side*$turning*cos($theta),0,$yaw);
        my $el=offset($sh,armvec($side,$upper,$az,112));
        my $wr=offset($el,armvec($side,$fore,$az+.17,99));
        ball($sh,18,18,18,$yaw,'skin',14,9);
        tube($sh,$el,'skin',15,-.04,16,.12,18,.38,15.1,.87,11.3,1.01,11.6);
        ball($el,12.6,12.9,12.7,$yaw,'skin',16,9);
        tube($el,$wr,'skin',14,-.024,11.1,.23,13.26,.52,10.4,.94,7.23,1.04,7.3);
        tube($el,$wr,'gild',13,.787,9.4,.84,9.13);
        tube($el,$wr,'shine',13,.874,9.3,.909,9.14);
        tube($el,$wr,'gild',13,.922,8.7,.963,8.25);
        cuff($sh,$el,$side);
        hands($wr,$side,$fore,$az+.17,$high);
    }
}
my $hc;
sub facept {
    my($x,$y,$extra)=@_;$extra//=0;
    my $z=39*sqrt(max(.013,1-($x/(39-4*ease(9,44,$y)))**2-($y/51)**2));
    return [rotate_at($hc,$head,$x,$y,$z+$extra)]
}
sub patchface {
    my ($c,$p,@q)=@_;
    my $i=vert(@$p,$c);
    my $j=0;
    for my $v(@q){vert(@$v,$c);$j++}
    for my $k(1..$j){tri($i,$i+$k,$i+1+$k%$j)}
}
sub portrait {
    $hc=[place(0,$shoulder-81,4,$yaw)];
    my $last;
    for my $j(0..25){
        my $a=PI*($j/25-.5);my $l=current();
        my $y=51*sin($a);
        for my $i(0..43){
            my $v=TAU*$i/44;
            my $x=(39-4*ease(9,44,$y))*cos($a)*sin($v);
            my $z=39*cos($a)*cos($v);
            my @n=place(cos($a)*sin($v),sin($a),cos($a)*cos($v),$head);
            my $c=lit('skin',@n);
            my $blush=exp(-((abs($x)-23)/10)**2-(($y-14)/9)**2);
            $c=tint($c,0xe74936,.38*$blush);
            vert(rotate_at($hc,$head,$x,$y,$z),$c);
        }
        linker($last,$l,44,1) if $j;$last=$l;
    }
    # Sculpted, centre-parted cap. The nape curves down behind the ears.
    for my $j(0..13){
        my $l=current();my $q=$j/13;
        for my $i(0..55){
            my $v=$i*TAU/56;my $front=max(0,cos($v));
            my $a=mix(-1.570796,.53-1.16*$front**1.39+.098*cos($v*7)*$front,$q);
            my $d=1+.022*sin(19*$v+2*$q)*$q;
            my ($nx,$ny,$nz)=(sin($v)*cos($a),sin($a),cos($v)*cos($a));
            my $c=lit('hair',place($nx,$ny,$nz,$head));
            $c=tint($c,0x86382c,.16*(.5+.5*sin(29*$v+3*$q)));
            vert(rotate_at($hc,$head,42*$nx*$d,56*$ny,43*$nz*$d-1),$c);
        }
        linker($last,$l,56,1) if $j;$last=$l;
    }
    my $bun=[rotate_at($hc,$head,0,2,-40)];
    ball($bun,26,28,25,$head,'hair',21,12);
    my $blink=1-.96*(exp(-(($t-.661)/.065)**2)+exp(-(($t-4.78)/.063)**2));
    for my $side(-1,1){
        my $ear=[rotate_at($hc,$head,37*$side,7,-1)];
        ball($ear,6.5,10.1,5.9,$head,'skin',10,6);
        my $post=[rotate_at($hc,$head,41*$side,14,-.5)];
        my $drop=offset($post,place(4*$side+2*sin($t*7+$side),18,4+.93*sin(2*$theta),$head));
        tube($post,$drop,'gild',6,0,1.55,1,1.24);
        ball($post,4,4,4,$head,'shine',9,6);
        ball($drop,4.7,7,4,$head,'gild',12,7);
        ball([rotate_at($drop,$head,0,1,2.8)],3.2,4.7,2.7,$head,'rose',9,6);
        my @brow;
        for my $j(0..6){
            my $v=$j/6;push @brow,facept($side*(6+$v*20),-5.2-3.5*sin(PI*$v)-.73*$v,1.31);
        }
        curvepaint(\@brow,'hair',1.23);
        my (@upper,@lower);
        for my $j(0..7){
            my $v=$j/7;my $x=$side*(6.7+18.2*$v);my $y=4-3.3*$v;
            push @upper,facept($x,$y-3.86*$blink*sin(PI*$v),1.41);
            unshift @lower,facept($x,$y+2.25*$blink*sin(PI*$v),1.34);
        }
        patchface(0xffd3b0,facept(15.6*$side,2.45,1.6),@upper,@lower);
        my $iris=facept(14*$side,2.5,1.97);
        ball($iris,3.2,3.23*$blink,1.68,$head,'hair',11,6);
        ball([rotate_at($iris,$head,-1.1,-1.1*$blink,1.6)],.84,.9*$blink,.64,$head,'ivory',6,4);
        push @upper,facept(27.8*$side,-1.6,1.64);curvepaint(\@upper,'dark',1.09);
    }
    # Nose bridge, cheek side and cupid's bow.
    my $tip=facept(0,16.4,8.7);
    my $p=facept(0,-3,.84);my $left=facept(-5.6,18,1.48);my $right=facept(5.5,18,1.48);
    my $mid=facept(0,19,2.21);
    my $st=current();
    vert(@$p,0xd68458);vert(@$left,0xd77d51);vert(@$tip,0xffbd87);vert(@$right,0xac5037);vert(@$mid,0xa84839);
    tri($st,$st+1,$st+2,$st,$st+2,$st+3,$st+1,$st+4,$st+2,$st+2,$st+4,$st+3);
    my @top=map{facept($_->[0],$_->[1],2.15)}([-11,25.6],[-4,24.7],[0,25.8],[4,24.7],[11,25.6],[2,28.4],[-5,28.1]);
    patchface(0x970c29,facept(0,26.8,3),@top);
    my @bot=map{facept($_->[0],$_->[1],2.14)}([-11,25.6],[0,27.2],[11,25.6],[5,30.3],[0,31.2],[-5,30.2]);
    patchface(0xd82031,facept(0,28.8,3.2),@bot);
    my $r=[rotate_at($hc,$head,-35,-22,-11)];
    ball($r,15,15,14,$head,'wine',11,8);
    for my $i(0..10){
        my $a=2.394*$i;my $d=3.59*sqrt($i);
        my $c=[rotate_at($r,$head,-13+.78*$i,$d*sin($a),$d*cos($a)+4.3)];
        ball($c,8.3,7.6,7.9,$head,$i%3==1?'satin':'rose',10,5);
    }
}
1;
