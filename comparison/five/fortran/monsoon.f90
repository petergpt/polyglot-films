! Drawing the street at a low viewpoint. The chrome and lamps are sampled twice:
! directly through the rain and in the moving surface of the road.
module scene
  use ink
  implicit none
  real,parameter::shade(3)=[8.,15.,26.],amber(3)=[255.,140.,42.],lamp(3)=[255.,214.,134.]
  real,parameter::lime(3)=[226.,172.,32.],tin(3)=[80.,129.,151.]
  real,parameter::waterline=602.
  real sm,ax,ay,rock,turn
  real,allocatable::street(:,:,:)
contains
  subroutine streetlamp(p,r,strength)
    real,intent(in)::p(2),r,strength
    call halo(p,9.*r,amber,.17*strength)
    call halo(p,4.*r,lamp,.46*strength)
    call dab(p,r,r,[255.,224.,153.],strength,.true.)
  end subroutine
  subroutine sky
    integer i,j,k,l,m,q
    real x,y,a,r,s,u,z,p(2),v(2),c(3),h,w,g,base
    screen=0.
    do j=0,min(ny-1,int(688*py))
      y=(j+.5)*dy
      do i=0,nx-1
        x=(i+.5)*dx
        a=noise(x*.002,y*.007+t*.016)+.46*noise(x*.004,y*.022+t*.031)+.19*noise(x*.014,y*.044)
        c=mix([30.,42.,83.],[146.,199.,214.],smooth(-167.,646.,y+53.*(a-.64)))
        c=c+[9.,9.,21.]*(a-.7)+[19.,17.,15.]*bell((x-764.)/277.)*bell((y-439.)/220.)
        screen(:,i,j)=c
      enddo
    enddo
    do k=1,3
      do l=1,26
        x=208.+l*49.+42.*rnd(k,l)
        y=147.+k*69.+rnd(3*k,l)*176.
        w=64.+97.*rnd(811+k,l)
        z=.7+.27*rnd(l,391+k)
        c=([87.,132.,158.]-[16.,25.,25.]*k)*z
        call rect(x,y,x+w,623.,c,.77)
        call rect(x+w*.28,y-19.,x+w*.57,y,c,.8)
        call stroke([x+w*.35,y],[x+w*.35,y-66.],.9,c,.72)
        do m=1,5
          do q=1,8
            if(rnd(m+13*q,l+91*k)>.91)then
              call rect(x+m*w/7.,y+9.+q*20.,x+m*w/7.+w*.094,y+18.+q*20.,lamp,.55,.true.)
            endif
          enddo
        enddo
      enddo
    enddo
    do k=1,5
      x=803.+(k-3)*76.
      y=461.+51.*rnd(k,19)
      call stroke([x,616.],[x,y],1.6,[30.,56.,76.])
      call path([x,y],[x,y-23.],[x+9.,y-18.],[x+21.,y-18.],1.5,1.3,[25.,53.,77.])
      call streetlamp([x+22.,y-18.],3.8,1.2)
    enddo
  end subroutine
  subroutine fan(x,y,w,h,c)
    real,intent(in)::x,y,w,h,c(3)
    integer i
    real p(2),q(2),old(2),r,a
    p=[x,y]
    do i=-8,8
      a=i*pi/16.
      q=p+[w*sin(a),-h*cos(a)]
      if(i>-8)call stroke(old,q,1.45,c,.76)
      call stroke(p,q,.78,c,.83)
      old=q
    enddo
  end subroutine
  subroutine marquee(s,e,ht,he,no)
    real,intent(in)::s(2),e(2),ht,he
    integer,intent(in)::no
    real v(2),p(2),q(2),h,ratio,r,u,g
    integer i,k,n
    v=e-s
    call quad(s,e,e+[0.,he],s+[0.,ht],[54.,27.,28.])
    call quad(s+[0.,ht],e+[0.,he],e+[0.,he+51.],s+[0.,ht+34.],[97.,48.,26.])
    do i=0,11
      r=i/11.
      p=s+[0.,ht*r];q=e+[0.,he*r]
      call stroke(p,q,1.3,[214.,130.,66.],.49)
    enddo
    call quad(s+[0.,ht*.23],e+[0.,he*.23],e+[0.,he*.76],s+[0.,ht*.76],[15.,64.,72.])
    n=max(1,nint(v(1)/71.))
    do k=1,n
      u=(k-.5)/n
      p=s+u*v;h=ht+(he-ht)*u
      call fan(p(1),p(2)+.733*h,v(1)/n*.488,.46*h,[234.,151.,61.])
      call dab(p+[0.,h*.60],4.4,4.4,amber,.80,.true.)
    enddo
    do k=0,1
      h=.095+.794*k
      p=s+[0.,h*ht];q=e+[0.,h*he]
      call stroke(p,q,10.,shade)
      call stroke(p+[0.,10.],q+[0.,10.],1.8,amber,.81)
      call stroke(p-[0.,10.],q-[0.,10.],1.8,lamp,.76)
      n=nint(v(1)/18.)
      do i=0,n-1
        r=(i+.5)/n
        g=.48+1.1*(.5+.5*cos((no+i-15.2*t)*(tau/8.)+pi*k))**4
        call streetlamp(p+(q-p)*r,4.7,g)
      enddo
    enddo
    do k=1,4
      p=s+[0.,ht+8.*k];q=e+[0.,he+11.8*k]
      n=nint(v(1)/26.)
      do i=0,n-1
        r=(i+.5)/n
        call streetlamp(p+(q-p)*r,3.2,.72)
      enddo
    enddo
  end subroutine
  subroutine marquee_house
    integer i,j,k
    real x,h,w,c(3),y,p(2),base,top,f,a,r
    call quad([957.,259.],[1437.,-72.],[1437.,653.],[957.,611.],[29.,38.,55.])
    call rect(1392.,-20.,1920.,655.,[41.,56.,75.])
    do i=1,13
      x=962.+(i-1)*36.;y=264.-(x-956.)*.68
      call rect(x,y,x+27.,431.,[64.,76.,88.],.65)
      call rect(x+4.,y+11.,x+21.,382.,[19.,30.,44.])
      call stroke([x+1.,y],[x+1.,383.],1.,tin)
    enddo
    do i=1,7
      x=1560.+i*53.
      call rect(x,0.,x+44.,311.,[29.,38.,54.])
      call rect(x+7.,0.,x+38.,312.,[20.,27.,42.])
      call rect(x+11.,0.,x+16.,231.,[90.,103.,123.])
      do j=1,4
        call rect(x+23.,j*41.-34.,x+31.,j*41.-11.,[216.,124.,42.],.66)
      enddo
    enddo
    do i=-4,4
      x=1484.+i*39.;y=-20.+19.*abs(i)
      c=[91.,101.,113.]*(1.-.082*abs(i))
      call rect(x-19.,y,x+19.,311.,c)
      call rect(x-12.,y,x+13.,252.,[23.,38.,53.])
      call stroke([x-6.,y],[x-6.,265.],2.4,amber,.87,.true.)
      call stroke([x+9.,y],[x+9.,265.],1.2,lamp,1.16,.true.)
    enddo
    do i=3,1,-1
      call dab([1484.,166.],82.+i*11.,82.+i*11.,amber,.88)
      call dab([1484.,166.],77.+i*11.,77.+i*11.,[24.,44.,55.])
    enddo
    call fan(1484.,165.,82.,82.,lamp)
    call streetlamp([1484.,161.],11.,1.55)
    call rect(966.,404.,1920.,668.,[30.,24.,32.])
    do i=0,12
      f=i/12.;x=980.+1007.*(f*f*.30+f*.70)
      base=611.+42.*smooth(970.,1670.,x)
      h=495.-(base-611.)*1.65
      w=62.+46.*f
      call rect(x,h,x+w,base,[101.,46.,29.])
      call rect(x+4.,h+26.,x+w-4.,base-14.,[244.,156.,72.],.82)
      do k=0,5
        call rect(x+w*.12+k*w*.14,h+30.,x+w*.18+k*w*.14,base-26.,[91.,28.,25.],.62)
      enddo
      call rect(x+7.,h+37.,x+w*.55,base-33.,[255.,191.,97.],.61)
      call rect(x,h,x+8.,base,[45.,22.,23.])
      call rect(x+2.,h,x+4.,base,lamp,.52)
      call stroke([x,h+24.],[x+w,h+24.],3.5,[60.,30.,30.])
      call stroke([x,base-50.],[x+w,base-50.],2.8,[77.,43.,36.])
      call streetlamp([x+w/2.,h+12.],5.,.84)
      if(mod(i,3)==0)then
        call rect(x-19.,h-96.,x+7.,base,[68.,39.,35.])
        call rect(x-15.,h-96.,x,base,[148.,86.,47.])
        call rect(x-5.,h-96.,x+1.,base,[255.,172.,67.])
        call rect(x-25.,base-38.,x+15.,base,[62.,47.,45.])
      endif
    enddo
    call marquee([949.,385.],[1374.,215.],92.,157.,0)
    call marquee([1374.,215.],[1588.,215.],157.,157.,24)
    call marquee([1588.,215.],[2010.,281.],157.,141.,36)
    call quad([940.,608.],[1592.,644.],[1592.,674.],[940.,619.],shade)
    call quad([1592.,644.],[1980.,638.],[1980.,683.],[1592.,674.],shade)
    do i=0,3
      call stroke([948.,609.+i*3.],[1592.,643.+i*8.],2.,[138.,87.,54.])
      call stroke([1592.,643.+i*8.],[1950.,641.+i*11.],2.,[138.,87.,54.])
    enddo
  end subroutine
  subroutine canopy(x,y,w,h,k)
    real,intent(in)::x,y,w,h
    integer,intent(in)::k
    real p(2),q(2),d(2),e(2),u,v,f,z,r,a,col(3),b(2),s(2),top(2)
    integer j,i
    call rect(x,y,x+w,y+h,[15.,28.,39.])
    do i=1,11
      f=real(i)/12.
      call rect(x+w*f,y+.26*h,x+w*f+.04*w,y+.91*h,mix([48.,29.,27.],[123.,58.,24.],rnd(i,k)),.7)
    enddo
    do i=1,4
      u=(i-.5)/4.
      call streetlamp([x+w*u,y+.49*h],.019*w,1.3)
      call halo([x+w*u,y+.66*h],.38*w,[255.,114.,27.],.24)
    enddo
    call rect(x,y+h*.735,x+w,y+h,[26.,25.,29.])
    do i=1,54
      call dab([x+rnd(i,k)*w,y+(.71+.08*rnd(702+i,k))*h],.019*w,.016*w, &
        mix([153.,60.,17.],[255.,176.,47.],rnd(i+29,k)),.75)
    enddo
    do i=0,7
      u=i/8.;v=(i+1)/8.
      p=[x+w*(u-.18),y+.22*h*u]
      q=[x+w*(v-.18),y+.22*h*v]
      d=[x+w*u,y+.335*h+.082*h*u]
      e=[x+w*v,y+.335*h+.082*h*v]
      col=merge([140.,42.,43.],[150.,136.,109.],mod(i,2)==1)*(.50+.38*rnd(i,k))
      call quad(p,q,e,d,col)
      call quad(d,e,e+[0.,h*.072],d+[0.,h*.078],col*.66)
      call stroke(p,d,1.2,tin,.42)
      call stroke(d,e,1.6,[115.,131.,131.])
      call stroke(d+[0.,h*.077],e+[0.,h*.072],1.3,amber,.74)
    enddo
    call stroke([x+w*.03,y+.34*h],[x+w*.03,y+h],2.91,shade)
    call stroke([x+w*.98,y+.42*h],[x+w*.98,y+h],2.8,shade)
    do i=0,17
      u=i/18.
      b=[x+w*u,y+h*(.413+.074*u)]
      r=modulo(t*(4.+rnd(i,k))+rnd(224+i,k),1.)
      call stroke(b,b+[-1.,h*.039],.89,[132.,182.,197.],.51)
      call stroke(b+[-12.*r,174.*r],b+[-12.*r,174.*r+13.],.68,[194.,209.,199.],.44)
    enddo
  end subroutine
  subroutine passer(x,y,h,op)
    real,intent(in)::x,y,h
    logical,intent(in)::op
    real p(2),q(2),f,s,a,c(3),r,z
    integer i
    p=[x,y]
    z=.5+.5*sin(.61*x)
    r=sin(2.02*t+.04*x)
    c=shade
    if(z<.39)c=[54.,27.,38.]
    call dab(p+[.01*h*sin(t*1.87+x),-.84*h],.068*h,.097*h,shade)
    call quad(p+[-.11*h,-.75*h],p+[.085*h,-.75*h],p+[.12*h,-.30*h],p+[-.135*h,-.30*h],shade)
    do i=-1,1,2
      call stroke(p+[i*h*.049,-.45*h],p+[i*h*.064,0.],.045*h,shade)
      call stroke(p+[i*h*.081,-.68*h],p+[i*h*.134,-.43*h],.043*h,shade)
    enddo
    if(z<.39)then
      call quad(p+h*[-.09,-.74],p+h*[.08,-.74],p+h*[.165,-.05],p+h*[-.174,-.05],c)
      call stroke(p+h*[-.065,-.72],p+h*[.12,-.45],.016*h,[186.,89.,51.])
      call stroke(p+h*[-.152,-.079],p+h*[.146,-.077],.018*h,[140.,87.,51.])
      call dab(p+h*[.068,-.84],.055*h,.073*h,shade)
    elseif(z>.75)then
      call stroke(p+h*[-.086,-.68],p+h*[-.186,-.55],.04*h,shade)
      call stroke(p+h*[-.186,-.55],p+h*[-.112,-.69+.04*r],.032*h,shade)
      call dab(p+h*[-.137,-.44],.066*h,.083*h,[48.,35.,32.])
    endif
    call stroke(p+[.079*h,-.726*h],p+[.118*h,-.37*h],.009*h,[216.,130.,63.])
    if(op)then
      p=p+[.044*h*sin(t*2.13+x),.021*h*cos(1.95*t-x)]
      call stroke(p+[.124*h,-.49*h],p+[.12*h,-1.2*h],1.22,shade)
      do i=-18,17
        f=i/18.;s=(i+1)/18.
        call quad(p+h*[.1+.48*f,-.98],p+h*[.1+.48*s,-.98],p+h*[.1+.48*s,-1.21+.21*s*s], &
         p+h*[.1+.48*f,-1.21+.21*f*f],shade)
      enddo
      call path(p+h*[-.38,-.98],p+h*[-.17,-1.3],p+h*[.41,-1.28],p+h*[.58,-.98],1.3,1.3,[120.,132.,135.])
    endif
  end subroutine
  subroutine tree(x,y,h)
    real,intent(in)::x,y,h
    real p(2),q(2),a(2),b(2),endp(2),r,z,f,w,v,l,off,d(2)
    integer i,j
    p=[x,y-h]
    call path([x+25.,y],[x+31.,y-h*.3],[x-27.,y-h*.81],p,h*.023,h*.013,[18.,34.,48.],.95)
    do i=0,13
      r=rnd(i,173+int(x))
      z=sign(1.,sin(i*2.8+4.))
      w=(.4+.67*r)*z
      v=-.31+.63*rnd(i,52)
      a=p+[31.*w,-h*.21]
      b=p+[.43*h*w,h*(v-.31)]
      endp=p+[.46*h*w,h*v+12.*sin(t*3.2+i)]
      call path(p,a,b,endp,2.25,.76,[20.,39.,50.],.8)
      do j=0,31
        l=j/32.
        q=cubic(p,a,b,endp,l)
        off=sin(j*.58+i+t*2.6)
        d=[5.*w+7.*off,h*.10*(1.-.73*l)*(.4+rnd(i,j))]
        call stroke(q,q+d,1.15,[18.,38.,49.],.81)
      enddo
    enddo
  end subroutine
  subroutine market
    integer i,j
    real x,y,z,u,tall,w,h
    call quad([-8.,-109.],[644.,330.],[644.,617.],[-8.,662.],[23.,36.,51.])
    do i=0,6
      x=i*92.;y=90.+x*.47
      call rect(x,y,x+74.,y+131.,[11.,25.,39.])
      call rect(x+11.,y+13.,x+62.,y+118.,[96.,77.,60.],.68)
      do j=1,6
        call rect(x+8.+j*8.,y+15.,x+12.+j*8.,y+103.,[20.,31.,42.])
      enddo
      call stroke([x,y+91.],[x+91.,y+134.],3.87,shade)
      call stroke([x+1.,y+126.],[x+93.,y+168.],3.87,shade)
      call stroke([x+80.,y-26.],[x+80.,y+220.],3.4,tin,.32)
    enddo
    do i=0,7
      call path([-16.,27.+i*17.],[440.,337.+i*32.],[953.,244.+i*36.],[1352.,-76.+i*53.],1.9,.8,shade,.74)
    enddo
    call tree(605.,617.,257.)
    call canopy(518.,410.,171.,204.,3)
    call canopy(322.,354.,214.,279.,2)
    call canopy(-27.,257.,366.,381.,1)
    call quad([-17.,634.],[701.,606.],[698.,624.],[-17.,682.],shade)
    call stroke([0.,642.],[706.,611.],2.1,[176.,106.,71.])
    do i=1,13
      x=1040.+870.*rnd(i,25);z=sat((x-1040.)/512.)
      call passer(x,614.+z*36.,(55.+66.*z)*(.75+.42*rnd(i,13)),mod(i,5)==0)
    enddo
    call passer(152.,637.,138.,.true.);call passer(344.,629.,107.,.false.)
    call passer(514.,624.,93.,.true.)
    call passer(670.,616.,72.,.false.)
  end subroutine
  pure function car(x,y) result(q)
    real,intent(in)::x,y
    real q(2)
    q=[ax,ay]+sm*rot([x+turn*(.83*max(0.,x-114.)-.17*x),y+.058*turn*max(0.,x-124.)],rock)
  end function
  subroutine bar(x1,y1,x2,y2,r,c,op)
    real,intent(in)::x1,y1,x2,y2,r,c(3)
    real,intent(in),optional::op
    call stroke(car(x1,y1),car(x2,y2),sm*r,c,op)
  end subroutine
  subroutine oval(x,y,r,w,c,op)
    real,intent(in)::x,y,r,w,c(3)
    real,intent(in),optional::op
    call dab(car(x,y),sm*r,sm*w,c,op,angle=rock)
  end subroutine
  subroutine panel(v,c,op)
    real,intent(in)::v(:),c(3)
    real,intent(in),optional::op
    real p(2,size(v)/2)
    integer j
    do j=1,size(v)/2
      p(:,j)=car(v(j*2-1),v(j*2))
    enddo
    call shape(p,c,op)
  end subroutine
  subroutine motor
    integer i,k
    real x,y,p(2),q(2),z,r,h,f,a,b,kick
    real,parameter::black(3)=[6.,10.,16.],yellow(3)=[240.,168.,29.],golden(3)=[157.,79.,9.]
    ! Rear axle, vinyl hood and the open passenger compartment.
    call dab(car(81.,-7.),281.*sm,42.*sm,black,.81,soft=1.,angle=rock)
    call oval(65.,-7.,221.,21.,black,.61)
    call oval(221.,-12.,70.,8.,black,.81)
    call oval(218.,-66.,34.,50.,black)
    call oval(230.,-65.,25.,42.,[28.,33.,35.])
    call oval(232.,-65.,17.,28.,[115.,104.,79.])
    call oval(234.,-65.,10.,18.,[12.,18.,22.])
    call oval(-87.,-61.,29.,44.,black)
    call panel([-104.,-114.,-97.,-372.,-85.,-392.,-56.,-433.,-38.,-448.,176.,-429.,229.,-413.,259.,-382.,&
      269.,-343.,274.,-94.,91.,-71.],black)
    call panel([95.,-335.,244.,-341.,253.,-153.,114.,-135.],[24.,30.,35.])
    call panel([163.,-349.,229.,-341.,238.,-216.,154.,-209.],[57.,63.,61.])
    call panel([171.,-331.,226.,-327.,227.,-253.,173.,-245.],[111.,125.,109.])
    call panel([194.,-216.,244.,-219.,248.,-142.,184.,-138.],[63.,35.,24.])
    call bar(210.,-206.,239.,-208.,5.,[135.,61.,24.])
    call bar(190.,-158.,235.,-156.,9.,[133.,72.,36.])
    call bar(207.,-321.,214.,-86.,2.2,[195.,143.,70.])
    call bar(213.,-279.,242.,-271.,1.,tin)
    call panel([191.,-410.,247.,-379.,268.,-330.,274.,-104.,258.,-86.,238.,-119.,229.,-348.],shade)
    do i=1,6
      call bar(229.+i*3.,-349.,235.+i*4.,-124.,1.24,tin,.33)
    enddo
    call panel([101.,-120.,264.,-125.,272.,-85.,99.,-62.],[15.,19.,22.])
    call bar(111.,-89.,265.,-109.,3.,[111.,105.,87.])
    call bar(110.,-78.,264.,-97.,2.5,[178.,98.,33.])
    call bar(105.,-70.,239.,-86.,2.2,tin)
    call panel([-133.,-321.,-117.,-406.,-98.,-439.,-63.,-458.,41.,-469.,166.,-444.,235.,-420.,263.,-374., &
        275.,-333.,141.,-334.],[16.,24.,33.])
    do i=1,7
      y=-441.+7.*i
      call path(car(-110.,y+32.),car(-69.,y-28.),car(56.,y-26.),car(167.,y+1.), &
          1.17*sm,.91*sm,tin,.24)
    enddo
    call path(car(-118.,-408.),car(-64.,-502.),car(98.,-468.),car(217.,-430.), &
      1.67*sm,1.16*sm,[93.,133.,147.],.81)
    call panel([-133.,-363.,-122.,-396.,-80.,-413.,42.,-429.,117.,-428.,147.,-400.,137.,-204.,-144.,-202.],yellow)
    call panel([112.,-428.,255.,-396.,270.,-346.,137.,-351.,124.,-200.,106.,-195.],golden)
    call bar(137.,-402.,260.,-374.,6.4,yellow)
    call bar(-113.,-391.,89.,-411.,2.,lamp)
    call bar(-136.,-352.,-144.,-217.,4.,lamp,.86)
    call panel([-131.,-219.,-123.,-344.,-103.,-374.,-61.,-384.,70.,-394.,100.,-382.,109.,-355.,105.,-215., &
      59.,-208.,-103.,-211.],black)
    call panel([-124.,-224.,-116.,-349.,-95.,-368.,-58.,-376.,66.,-387.,95.,-375.,102.,-355.,98.,-224., &
      74.,-216.,-90.,-216.],[42.,65.,78.])
    call panel([-119.,-249.,-111.,-347.,-54.,-370.,46.,-380.,-36.,-217.,-94.,-218.],[79.,119.,137.],.38)
    call panel([47.,-381.,88.,-372.,96.,-355.,94.,-221.,57.,-220.],[113.,87.,61.],.77)
    ! A driver behind the windscreen and a swept wiper.
    call oval(1.,-300.,26.,31.,[23.,25.,28.])
    call panel([-14.,-288.,9.,-285.,15.,-254.,-11.,-244.],[77.,49.,39.])
    call oval(-9.,-294.,20.,25.,[99.,61.,43.])
    call oval(-13.,-301.,21.,16.,[20.,25.,30.])
    call oval(-14.,-293.,17.,14.,[97.,60.,45.])
    call panel([-29.,-302.,-22.,-310.,-6.,-307.,-1.,-296.,4.,-288.,2.,-275.,-13.,-271.,-25.,-275.,&
      -29.,-287.,-34.,-288.,-29.,-294.],[124.,76.,53.])
    call panel([-8.,-307.,6.,-299.,3.,-282.,-12.,-273.,-9.,-290.],[81.,52.,39.])
    call oval(1.,-291.,4.,6.,[141.,80.,56.])
    call bar(-29.,-298.,-24.,-299.,1.61,[25.,24.,23.])
    call bar(-19.,-300.,-9.,-300.,1.91,[25.,24.,23.])
    call bar(-16.,-295.,-11.,-296.,1.34,[22.,22.,20.])
    call oval(-27.,-295.,1.75,1.,[19.,20.,24.])
    call bar(-28.,-285.,-17.,-284.,2.24,[36.,26.,24.])
    call bar(-24.,-293.,-27.,-288.,1.02,[243.,151.,79.],.68)
    call bar(-23.,-280.,-18.,-280.,.85,[155.,96.,61.])
    call bar(-13.,-311.,2.,-300.,2.5,[33.,27.,26.])
    call bar(-23.,-315.,1.,-307.,2.4,[50.,47.,42.])
    call panel([-45.,-218.,-40.,-259.,-21.,-271.,22.,-273.,56.,-250.,76.,-222.],[25.,32.,42.])
    call bar(-25.,-263.,-2.,-222.,4.,tin,.57)
    call bar(15.,-265.,-1.,-222.,4.,tin,.49)
    call panel([-21.,-271.,-6.,-260.,11.,-272.,-3.,-238.],[88.,55.,44.])
    call panel([-25.,-269.,-15.,-268.,-4.,-251.,-18.,-257.],[128.,145.,141.])
    call panel([14.,-271.,19.,-264.,-3.,-249.,6.,-265.],[96.,118.,120.])
    call bar(50.,-252.,42.,-231.,7.,[36.,43.,48.])
    call bar(39.,-230.,12.,-224.,6.,[95.,58.,36.])
    call bar(-51.,-227.,58.,-231.,3.7,black)
    call bar(-9.,-378.,-8.,-338.,1.2,black)
    call oval(-8.,-337.,6.,6.,amber)
    do i=1,22
      r=(i-.5)/22.
      call oval(-77.+154.*r,-377.+22.*sin(r*pi),3.6,3.8,mix(amber,[170.,35.,22.],mod(i,2)*1.))
    enddo
    do i=1,9
      call bar(-104.+i*19.,-351.-i*2.,-111.+i*19.,-280.-i*3.,1.5,tin,.16)
    enddo
    call panel([-117.,-329.,-109.,-354.,-72.,-372.,-21.,-374.,-106.,-227.,-119.,-226.],[168.,213.,230.],.13)
    a=.08+1.05*sin(6.9*t)
    call bar(-16.,-218.,-16.+85.*sin(a),-218.-85.*cos(a),2.2,black)
    call bar(-16.+54.*sin(a),-218.-54.*cos(a),-16.+127.*sin(a),-218.-127.*cos(a),3.2,shade)
    do k=-1,1,2
      x=130.*k
      call bar(x,-286.,x+24.*k,-307.,3.,[91.,99.,98.])
      call oval(x+27.*k,-311.,12.,21.,black)
      call oval(x+29.*k,-311.,9.,16.,[49.,61.,69.])
      call bar(x+21.*k,-317.,x+23.*k,-307.,1.43,tin)
    enddo
    call panel([-144.,-207.,109.,-211.,123.,-186.,126.,-123.,107.,-81.,70.,-57.,-103.,-87.,-141.,-132.],black)
    call panel([-142.,-204.,111.,-211.,122.,-186.,116.,-169.,-139.,-164.],[212.,125.,16.])
    call bar(-139.,-203.,107.,-208.,3.,lamp)
    call bar(-143.,-160.,115.,-168.,3.,[88.,113.,119.])
    call bar(-118.,-129.,85.,-127.,2.2,tin)
    call bar(-108.,-96.,81.,-87.,4.,[82.,95.,99.])
    do i=0,5
      call bar(121.,-225.-i*22.,132.,-225.-i*22.,1.9,amber)
    enddo
    ! Front fork, tread, chromed mudguard and three running lights.
    call oval(-21.,-54.,29.,56.,black)
    call oval(-13.,-50.,19.,41.,[22.,29.,34.])
    call oval(-6.,-50.,11.,25.,[123.,121.,103.])
    call oval(-7.,-49.,7.,17.,[24.,28.,31.])
    do i=0,10
      y=-8.-modulo(i*6.3+183.*t,69.)
      r=sin((y+8.)/69.*pi)
      call bar(-45.-r*5.,y-3.,-29.,y,1.1,[50.,57.,58.])
    enddo
    call bar(3.,-118.,-8.,-47.,5.5,[101.,106.,99.])
    call oval(-7.,-49.,4.6,4.6,lamp)
    do i=0,5
      a=i*pi/3.+t*13.
      call oval(234.+6.*cos(a),-65.+13.*sin(a),1.5,2.,[146.,145.,137.])
    enddo
    call panel([-62.,-74.,-46.,-110.,-30.,-121.,-8.,-122.,7.,-110.,23.,-83.,15.,-64., &
      2.,-91.,-21.,-93.,-38.,-80.],[27.,37.,44.])
    call bar(-61.,-77.,-41.,-98.,2.7,tin)
    call bar(-40.,-98.,4.,-93.,2.8,[131.,151.,151.])
    call bar(-36.,-114.,2.,-110.,2.7,[224.,151.,74.])
    do k=-1,1,2
      x=-13.+99.*k
      call oval(x,-180.,13.,11.,shade)
      call oval(x,-180.,9.,8.,amber)
      call streetlamp(car(x,-180.),5.4*sm,1.)
    enddo
    p=car(-16.,-160.)
    call oval(-16.,-160.,39.,38.,black)
    call oval(-16.,-160.,33.,33.,tin)
    call oval(-16.,-160.,30.,30.,shade)
    call oval(-16.,-160.,26.,26.,lamp)
    call streetlamp(p,20.*sm,1.41)
    call halo(p,133.*sm,[255.,159.,73.],.23)
    call dab(p,259.*sm,10.*sm,lamp,.42,.true.,1.)
    call dab(p,20.*sm,142.*sm,lamp,.21,.true.,1.)
  end subroutine
  subroutine road
    integer i,j,k,l
    real base,x,y,d,u,v,f,r,q,ca,cb,z,gl,heat,energy,dist,age,ring,c(3),tint(3),p(2),b(2)
    call diffuse(18.,.33,155.)
    call diffuse(47.,.18,158.)
    do j=max(0,floor(599.*py)),ny-1
      y=(j+.5)*dy
      do i=0,nx-1
        x=(i+.5)*dx
        base=603.+75.*abs((x-841.)/1079.)
        if(y<=base)cycle
        d=y-base
        f=noise(x*.023+y*.011,y*.172-t*1.93)-.5
        q=noise(x*.0067+t*.62,y*.064+t*2.54)-.5
        r=noise(x*.11,y*.59-t*5.03)-.5
        z=smooth(0.,45.,d)
        age=max(t-4.,0.)
        dist=sqrt((x-708.)**2+((y-766.)*2.63)**2)
        ring=sin((dist+23.*q+7.*f)*.108-48.*age)*(.68+.24*f)*bell((dist-445.*age)/155.)*smooth(0.,.17,age)
        u=x+(f*32.+q*26.+8.*r+17.*ring)*z
        v=base-abs(d*(.97-.28*q)+z*(61.*f+27.*q+15.*r+65.*ring))
        c=bilerp(screen,u*px-.5,(v-4.)*py-.5)
        tint=[14.,32.,54.]+[17.,24.,36.]*(f+r*.5+q)
        gl=(.55+.26*f+.12*r)*(1.-.25*(d/493.))
        c=tint+gl*c*.84
        c=c+amber*(.09+.103*f+.09*q)*bell((x-1438.)/488.)*exp(-.00071*d)
        c=c+[74.,101.,127.]*bell((x-815.+34.*f)/136.)*(.32+.44*f+.31*q)
        c=c+[35.,56.,64.]*max(.0,ring)
        screen(:,i,j)=c
      enddo
    enddo
    do k=1,1550
      f=modulo(t*(1.76+rnd(k,52))+rnd(k+42,31),1.)
      q=rnd(k+2,43)**1.5
      p=[rnd(k,34)*1920.,626.+468.*q]
      z=(.16+q)*(3.+23.*f)*(.45+rnd(k,19))
      tint=mix([105.,160.,188.],lamp,smooth(870.,1524.,p(1))*.76)
      do l=0,7
        u=l*tau/8.;v=(l+1)*tau/8.
        call stroke(p+z*[sin(u),.145*cos(u)],p+z*[sin(v),.145*cos(v)],.61+.48*q,tint,(1.-f)*.42,.true.)
      enddo
      if(f<.24)call stroke(p,p+[1.,-14.*f*(.7+q)],.86,tint,(1.-f/.24)*.87,.true.)
    enddo
  end subroutine
  subroutine shine
    integer i,j
    real x,y,d,u,v,r,f,q,z,bright,rad,base,bend,light,ring,age,p(2),col(3),under(3),diff(3),sx,sy
    real foil(3),mask
    p=car(-16.,-160.)
    do j=max(0,int(ay*py)),ny-1
      y=(j+.5)*dy
      d=y-ay
      do i=0,nx-1
        x=(i+.5)*dx
        f=noise(x*.022,y*.15+t*2.54)-.5
        q=noise(x*.009,y*.045-t*2.4)-.5
        r=noise(x*.135,y*.43-t*4.)-.5
        z=smooth(0.,44.,d)
        age=max(t-4.,0.)
        ring=sin(.108*sqrt((x-708.)**2+((y-766.)*2.63)**2)-48.*age)*bell((t-4.35)/.33)
        u=x+(f*38.+q*24.+11.*r+12.*ring)*z
        v=ay-abs(d*.96+(53.*f+21.*q+25.*r+39.*ring)*z)
        sx=u*px-.5;sy=v*py-.5
        diff=bilerp(screen,sx,sy)-bilerp(street,sx,sy)
        col=screen(:,i,j)
        foil=max([3.,5.,8.],col+diff*.52)
        screen(:,i,j)=mix(col,foil,.62)
        rad=(19.+33.*sm+.148*d)
        bright=bell((u-p(1)+55.*f+18.*r+21.*ring)/rad)
        light=(.34+.82*bell((d-sm*152.)/(138.+75.*sm)))*smooth(0.,35.*sm,d)
        screen(:,i,j)=screen(:,i,j)+[248.,161.,80.]*(.94+.82*f+.63*r)*bright*light+ &
          [255.,228.,146.]*(.88+1.22*f+1.23*r)*bright**6*light
      enddo
    enddo
  end subroutine
  subroutine splash
    integer k,i,j,m,sgn
    real a,u,h,g,f,r,s,w,vx,vy,x,y,b,rho,age,gl,hi,q,v,z,p(2),corner(2),base(2),start(2),c(3),lit(3),speed
    if(t<4..or.t>5.37)return
    do k=1,2
      sgn=2*k-3
      do m=0,2
        a=t-4.-m*.057
        if(a<=0.)cycle
        g=smooth(0.,.085,a)*(1.-smooth(.35,.75,a))
        do i=0,60
          u=i/60.
          vx=sgn*(168.+1024.*u)-151.
          vy=-sin(pi*u)*(914.+116.*sin(12.*u+m)+123.*rnd(i,99))
          p=[682.+vx*a-41.*m,min(764.+95.*a+18.*rnd(i,m+144),766.+vy*a+1261.*a*a)]
          base=[686.+vx*a*.43-41.*m,774.+98.*a+24.*rnd(i,95)]
          c=mix([56.,128.,159.],[151.,208.,225.],u)
          if(i>0)then
            call quad(start,corner,p,base,c,g*(.047+.17*rnd(i,77)))
            call stroke(corner,p,1.03,lamp,.26*g*rnd(32,i),.true.)
          endif
          start=base;corner=p
        enddo
      enddo
      do i=0,156
        u=i/156.
        r=rnd(i,23*k)
        a=t-4.-.13*rnd(i,k+61)
        if(a<=0.)cycle
        g=1.-smooth(.38,.82,a)
        vx=sgn*(409.+1190.*u)+48.*r-78.
        vy=-(445.+566.*sin(2.38*u)+102.*r)
        p=[703.-128.*(t-4.)*r+vx*a,766.+vy*a+1244.*a*a]
        if(p(2)>793.)cycle
        base=[700.+(vx-77.)*a*.69,775.+41.*a]
        lit=mix([76.,145.,171.],[255.,197.,119.],bell((p(1)-ax)/(208.*sm))*.76)
        call path(base,base+[sgn*45.,-37.],p-[(vx*.094),(-vy*.077)],p,6.,1.12,lit,g*(.007+.018*r),.true.,7)
        call dab(p,4.+6.*r,3.+7.*r,lit,g*.17,.true.,.81)
      enddo
      do i=1,1150
        f=rnd(i,39+k)
        b=rnd(i,680+k)
        u=rnd(i,1177+k)
        a=t-4.-.22*rnd(i,67+k)
        if(a<0.)cycle
        vx=sgn*(320.+1331.*f)+112.*(b-.85)-76.
        vy=-(255.+(.36+.77*b)*(535.+769.*sin(f*2.25)))
        start=[709.-117.*u,761.+36.*u]
        p=start+[vx*a,vy*a+1287.*a*a]
        if(p(2)>818.)cycle
        g=(1.-smooth(.49,1.09,a))*smooth(818.,752.,p(2))
        w=.39+2.55*rnd(i,72+k)**3
        c=mix([137.,191.,237.],lamp,.42*bell((p(1)-ax)/(241.*sm)))
        call stroke(p,p+[vx,vy+2574.*a]*.0053,w,c,g*(.24+.56*u),.true.)
        if(i<221)call halo(p,5.+6.*b,c,g*.18)
      enddo
    enddo
    do i=1,221
      a=t-4.-.17*rnd(i,619)
      if(a<=0.)cycle
      g=1.-smooth(.19,.48,a)
      p=[702.-a*369.+415.*(rnd(i,31)-.5),766.+a*99.+57.*(rnd(i,312)-.5)]
      call dab(p,37.,4.,[195.,221.,230.],g*.094,.true.,1.)
    enddo
  end subroutine
  subroutine wash
    integer i,k
    real p(2),a,z,b,g,x,ub,vel
    if(t>5.4)return
    do i=1,212
      a=modulo(t*(5.+2.*rnd(i,617))+rnd(i,192),1.)
      z=rnd(i,842)
      vel=merge(-1.,1.,mod(i,2)==1)
      p=car(-19.+vel*(24.+a*(25.+52.*z)),a*(a-1.)*(37.+98.*z))
      call stroke(p,p+[vel*3.,(a-.47)*8.]*sm,.98*sm,[177.,211.,218.],(.17+.10*z)*(1.-a),.true.)
      p=car(218.+vel*(17.+a*63.*z),-15.+a*(a-1.)*(44.+53.*z))
      call dab(p,1.37*sm,1.2*sm,[133.,185.,219.],.47*(1.-a),.true.)
    enddo
  end subroutine
  subroutine rainfall
    integer i,k
    real z,x,y,u,v,w,a,d,f,g,ray,c(3)
    do i=1,4850
      z=rnd(i,102)**3
      w=12.+74.*z
      a=1.+z*2.
      x=modulo(2100.*rnd(i,118)-101.*t*a,2100.)-90.
      y=modulo(1330.*rnd(i,119)+(738.+207.*rnd(i,247))*a*t,1330.)-118.
      c=mix([131.,191.,225.],[230.,190.,140.],smooth(945.,1560.,x)*.71)
      ray=.11+.143*rnd(i,37)
      call stroke([x,y],[x-w*(.111+.051*rnd(i,7)),y+w],.48+1.1*z,c,ray,.true.)
    enddo
  end subroutine
  subroutine paint
    integer i,j
    real x,y,v,f,c(3)
    call sky
    call marquee_house
    call market
    call road
    if(t<5.48)then
      turn=smooth(3.78,5.29,t)
      sm=1.90/(5.54-t)
      ax=916.-sm*(123.+221.*max(0.,t-3.78)**2)
      ay=545.+180.*sm
      rock=.0081*sin(t*9.8)-.049*smooth(3.64,4.72,t)+.021*bell((t-4.11)/.11)
      if(ax+405.*sm>0.)then
        allocate(street(3,0:nx-1,0:ny-1));street=screen
        call motor
        call wash
        call shine
        deallocate(street)
      endif
      call splash
    endif
    call rainfall
    call diffuse(6.4,.30,163.)
    do j=0,ny-1
      y=(j+.5)*dy
      do i=0,nx-1
        x=(i+.5)*dx
        c=screen(:,i,j)
        c=c*(1.-.11*((x-960.)/960.)**2-.098*((y-540.)/540.)**2)
        c=c/(1.+.00098*max(0.,c-128.))
        screen(:,i,j)=c*(1.+.075*(noise(.041*x,.024*y)-.5))+6.3*(rnd(i,j)-.5)
      enddo
    enddo
  end subroutine
end module
