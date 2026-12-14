! A depth-buffered turning figure against a drawn arcade.
module scene
  use ink
  implicit none
  real,parameter::silk(3)=[194.,12.,36.],rouge(3)=[128.,5.,32.],gold(3)=[241.,170.,51.],dark(3)=[23.,11.,18.]
  real,parameter::skin(3)=[208.,126.,86.],bronze(3)=[129.,59.,43.],cream(3)=[251.,227.,181.]
  real,parameter::floor_y=859.,hzn=355.
  real,allocatable::zbuf(:,:,:),plate(:,:,:),background(:,:,:)
  real lift,phase,turn,spot,spread,raise,openarms,body_x,body_y,swing,twist,footup,scalez
  integer x0,x1,sy,sw,sh
contains
  pure function unit(v)result(q)
    real,intent(in)::v(3)
    real q(3)
    q=v/max(.00001,norm2(v))
  end function
  pure function cross(a,b)result(q)
    real,intent(in)::a(3),b(3)
    real q(3)
    q=[a(2)*b(3)-a(3)*b(2),a(3)*b(1)-a(1)*b(3),a(1)*b(2)-a(2)*b(1)]
  end function
  pure function yaw(p,theta)result(q)
    real,intent(in)::p(3),theta
    real q(3)
    q=[p(1)*cos(theta)+p(3)*sin(theta),p(2),p(3)*cos(theta)-p(1)*sin(theta)]
  end function
  pure function camera(v)result(p)
    real,intent(in)::v(3)
    real p(3),m
    m=2940./(2940.-v(3))
    p=[((960.+v(1)*m)*px-x0)*sy-.5,(hzn+(v(2)-hzn)*m)*py*sy-.5,v(3)]
  end function
  subroutine triangle(a,b,c,red,green,blue)
    real,intent(in)::a(3),b(3),c(3),red(3),green(3),blue(3)
    real ab(3),ac(3),det,u,v,w,d,x,y,du,dv
    integer i,j,l,r,top,base
    ab=b-a;ac=c-a
    det=ab(1)*ac(2)-ac(1)*ab(2)
    if(abs(det)<.00002)return
    l=max(0,ceiling(min(a(1),b(1),c(1))));r=min(sw-1,floor(max(a(1),b(1),c(1))))
    top=max(0,ceiling(min(a(2),b(2),c(2))));base=min(sh-1,floor(max(a(2),b(2),c(2))))
    du=ac(2)/det;dv=-ab(2)/det
    do j=top,base
      y=j-a(2)
      u=((l-a(1))*ac(2)-y*ac(1))/det
      v=(ab(1)*y-ab(2)*(l-a(1)))/det
      do i=l,r
        w=1.-u-v
        if(min(w,u,v)>=-.00001)then
          d=a(3)+ab(3)*u+ac(3)*v
          if(d>zbuf(4,i,j))then
            zbuf(:3,i,j)=red*w+green*u+blue*v
            zbuf(4,i,j)=d
          endif
        endif
        u=u+du;v=v+dv
      enddo
    enddo
  end subroutine
  pure function shade(v,n,c,k) result(col)
    real,intent(in)::v(3),n(3),c(3)
    integer,intent(in)::k
    real col(3),s,ao,rim,spec,glow,wrap,h,back
    real,parameter::sun(3)=[.662,-.606,.44],source(3)=[.394,-.360,.846]
    s=dot_product(n,sun)
    wrap=sat(.49+.56*s)
    h=max(0.,dot_product(n,source))
    rim=sat(.55*abs(n(1))+.22*(-n(2))+.42)*(1.-abs(n(3)))**3
    back=max(0.,dot_product(n,[-.77,-.35,-.52]))
    select case(k)
      case(1) ! skin
        col=c*[1.07,.98,.94]*(.46+.77*wrap)+[34.,23.,21.]*h**23+cream*(.14*rim+.11*back)
      case(2) ! brocade
        col=c*(.45+.77*wrap)+[111.,53.,22.]*h**11+[68.,43.,61.]*rim+.36*cream*back**7
      case(3) ! gold
        col=c*(.53+.72*wrap)+[230.,216.,141.]*h**12+cream*(.39*rim+.32*back)
      case(4) ! hair
        col=c*(.67+.61*wrap)+[64.,45.,36.]*h**18+cream*(.09*rim+.13*back**5)
      case default
        col=c
    end select
  end function
  subroutine surface(mesh,pigment,material)
    real,intent(in)::mesh(:,0:,0:),pigment(:,0:,0:)
    integer,intent(in)::material
    integer i,j,l,n,m,h
    real nrm(3),du(3),dv(3),p(3,0:size(mesh,2)-1,0:1),c(3,0:size(mesh,2)-1,0:1)
    n=size(mesh,2)-1;m=size(mesh,3)-1
    do j=0,m
      l=mod(j,2);h=1-l
      do i=0,n-1
        du=mesh(:,mod(i+1,n),j)-mesh(:,modulo(i-1,n),j)
        dv=mesh(:,i,min(m,j+1))-mesh(:,i,max(0,j-1))
        nrm=unit(cross(du,dv))
        p(:,i,l)=camera(mesh(:,i,j))
        c(:,i,l)=shade(mesh(:,i,j),nrm,pigment(:,i,j),material)
      enddo
      p(:,n,l)=p(:,0,l);c(:,n,l)=c(:,0,l)
      if(j==0)cycle
      do i=0,n-1
        call triangle(p(:,i,h),p(:,i+1,h),p(:,i+1,l),c(:,i,h),c(:,i+1,h),c(:,i+1,l))
        call triangle(p(:,i,h),p(:,i+1,l),p(:,i,l),c(:,i,h),c(:,i+1,l),c(:,i,l))
      enddo
    enddo
  end subroutine
  subroutine oval(center,radii,ang,c,mat)
    real,intent(in)::center(3),radii(3),ang,c(3)
    integer,intent(in)::mat
    integer,parameter::n=22,m=12
    real p(3,0:n,0:m),co(3,0:n,0:m),a,b,u
    integer i,j
    do j=0,m
      b=pi*((j+.002)/(m+.004)-.5)
      do i=0,n
        a=tau*i/n
        p(:,i,j)=center+yaw([sin(a)*cos(b),sin(b),cos(a)*cos(b)]*radii,ang)
        co(:,i,j)=c
      enddo
    enddo
    call surface(p,co,mat)
  end subroutine
  subroutine tube(nodes,radii,c,mat)
    real,intent(in)::nodes(:,:),radii(:),c(3)
    integer,intent(in)::mat
    integer,parameter::n=16
    integer i,j,m
    real p(3,0:n,0:size(radii)-1),co(3,0:n,0:size(radii)-1),a,z(3),x(3),w(3),ref(3)
    m=size(radii)
    ref=[0.,0.,1.]
    if(abs(unit_z(nodes(:,m)-nodes(:,1)))>.89)ref=[0.,1.,0.]
    do j=1,m
      w=unit(nodes(:,min(m,j+1))-nodes(:,max(1,j-1)))
      x=unit(cross(w,ref));z=unit(cross(x,w))
      do i=0,n
        a=tau*i/n
        p(:,i,j-1)=nodes(:,j)+radii(j)*(x*sin(a)+z*cos(a))
        co(:,i,j-1)=c
      enddo
      ref=z
    enddo
    call surface(p,co,mat)
  end subroutine
  pure real function unit_z(a)
    real,intent(in)::a(3)
    unit_z=a(3)/max(.0001,norm2(a))
  end function
  subroutine wire(a,b,r,d,c,mat)
    real,intent(in)::a(3),b(3),r,d,c(3)
    integer,intent(in)::mat
    call tube(reshape([a,b],[3,2]),[r,d],c,mat)
  end subroutine
  pure function body(v)result(p)
    real,intent(in)::v(3)
    real p(3),bend
    bend=smooth(475.,279.,v(2))
    p=yaw(v,turn+twist*bend)
    p(1)=p(1)+body_x+swing*bend
    p(2)=p(2)+body_y
  end function
  pure function face(v)result(p)
    real,intent(in)::v(3)
    real p(3),root(3),a
    a=.044*sin(t*2.62-.6)-.067*openarms
    p=yaw(v-[0.,251.,0.],spot)
    root=body([0.,251.,1.])
    p(1:2)=rot(p(1:2),a);p=p+root
  end function
  subroutine pose
    real q,a
    ! Accelerate and decelerate for 0.32 s. The integrated angle is exactly 4 pi.
    q=min(3.,max(0.,t-1.5))
    a=.32
    if(q<a)then
      phase=.5*q*q/a
    else if(q>3.-a)then
      phase=3.-a-.5*(3.-q)**2/a
    else
      phase=q-.5*a
    endif
    phase=phase/(3.-a);turn=2.*tau*phase
    spread=smooth(1.41,2.21,t)*(1.-smooth(4.44,5.69,t))
    lift=smooth(1.23,1.65,t)*(1.-smooth(4.41,4.85,t))
    raise=smooth(.08,1.43,t)
    openarms=smooth(4.39,5.79,t)
    footup=smooth(.81,1.53,t)*(1.-smooth(4.47,5.37,t))
    twist=.107*sin(2.81*t)*lift-.32*bell((t-1.3)/.45)+.21*bell((t-4.68)/.38)
    spot=turn-.66*sin(turn)+.095*sin(2.13*t)-.19*bell((t-.38)/.51)
    swing=-8.*sin(t*1.9)*(.6+.4*lift)
    body_x=19.*(1.-footup)+3.*sin(t*2.3)*lift
    body_y=4.+6.*sin(2.24*t)*(1.-lift)-13.*lift+9.*bell((t-4.88)/.22)
  end subroutine
  subroutine legs
    real p(3,11),hip(3),ankle(3),knee(3),toe(3),heel(3),v(3),q(3),x,f,u,r
    integer k
    do k=-1,1,2
      hip=body([33.*k,498.,0.])
      if(k==-1)then
        toe=[0.,floor_y-5.,0.]
        ankle=yaw([-7.,813.-11.*lift,-26.+21.*lift],turn)
        knee=yaw([-16.,649.,13.+7.*(1.-lift)],turn)
      else
        toe=yaw([105.-84.*footup,floor_y-3.-99.*smooth(.0,.87,footup),-13.-32.*footup],turn)
        ankle=toe+yaw([-15.,-43.,-15.],turn)
        knee=yaw([66.+59.*footup*spread,648.-41.*footup,9.+66.*footup*spread],turn)
      endif
      p(:,1)=hip;p(:,2)=hip*.72+knee*.28;p(:,3)=hip*.29+knee*.71;p(:,4)=knee
      p(:,5)=knee*.84+ankle*.16;p(:,6)=knee*.69+ankle*.31;p(:,7)=knee*.46+ankle*.54
      p(:,8)=knee*.21+ankle*.79;p(:,9)=ankle;p(:,10)=ankle*.56+toe*.44;p(:,11)=toe
      call tube(p,[34.,35.,26.,21.,20.,23.,19.,12.,11.,10.,6.],skin*.93,1)
      heel=ankle+yaw([1.,9.,-6.],turn)
      v=toe+yaw([4.*k,-5.,1.],turn)
      call tube(reshape([heel,heel*.46+toe*.54,v,toe+yaw([5.*k,2.,4.],turn)],[3,4]),[12.,14.,14.,9.],rouge,2)
      call oval(v,[14.,11.,14.],turn,rouge,2)
      call oval(heel,[13.,12.,14.],turn,rouge,2)
      call wire(ankle+yaw([-9.,-14.,10.],turn),ankle+yaw([10.,5.,11.],turn),1.8,1.5,gold,3)
      call wire(ankle+yaw([9.,-12.,11.],turn),ankle+yaw([-8.,5.,12.],turn),1.6,1.6,gold,3)
    enddo
  end subroutine
  subroutine arms
    real s(3),e(3),w(3),p(3,9),dir(3),lat(3),normal(3),palm(3),knot(3),a(3),b(3),d(3),fingers(3,4)
    real u,v,theta,alpha,beta,gamma,q,f,hand,armfall,x,span,bend,shift,reach
    integer k,j
    do k=-1,1,2
      armfall=lift*(.49+.52*sin(turn*.64+1.51*k))
      alpha=.75-1.66*raise+.91*openarms+.46*armfall+.074*k*sin(2.2*t)
      beta=.46-2.74*raise+1.95*openarms+.74*armfall+.116*k
      theta=turn+twist
      s=body([k*68.,311.+5.*k*sin(t*2.6),0.])
      q=.13+.30*armfall
      e=s+yaw([k*cos(alpha)*cos(q),sin(alpha),cos(alpha)*sin(q)],theta)*122.
      q=.05+.36*armfall
      w=e+yaw([k*cos(beta)*cos(q),sin(beta),cos(beta)*sin(q)],theta)*111.
      p(:,1)=s;p(:,2)=.82*s+.18*e;p(:,3)=.43*s+.57*e;p(:,4)=.13*s+.87*e;p(:,5)=e
      p(:,6)=.80*e+.20*w;p(:,7)=.59*e+.41*w;p(:,8)=.17*e+.83*w;p(:,9)=w
      call tube(p,[19.,21.,18.,13.6,13.,14.5,13.5,9.3,8.6],skin,1)
      call oval(s,[21.,20.,21.],theta,skin,1)
      call oval(e,[13.,13.,13.],theta,skin,1)
      call oval(w,[8.7,8.6,8.6],theta,skin,1)
      do j=1,3
        f=.82+.06*j
        call wire(e*(1.-f)+w*f,e*(.97-f)+w*(f+.03),11.6,11.5,gold,3)
      enddo
      call wire(.80*s+.20*e,.75*s+.25*e,22.,22.,rouge,2)
      call wire(.75*s+.25*e,.73*s+.27*e,22.,21.3,gold,3)
      hand=smooth(4.94,5.91,t)
      gamma=beta-.24*raise-.36*hand+.17*sin(4.*t+k*.47)
      dir=yaw([k*cos(gamma),sin(gamma),.15*sin(t)],theta);dir=unit(dir)
      lat=yaw([-k*sin(gamma),cos(gamma),0.],theta)
      normal=unit(cross(dir,lat))*k
      palm=w+dir*22.
      call tube(reshape([w,w+dir*11.,palm,palm+dir*6.],[3,4]),[7.4,10.2,10.6,7.9],skin,1)
      call wire(w+dir*9.-lat*5.,w+dir*22.-lat*(15.+5.*hand)+normal*3.,4.1,2.7,skin,1)
      call wire(w+dir*22.-lat*(15.+5.*hand)+normal*3.,w+dir*31.-lat*(16.+6.*hand)+normal*5.,2.7,1.25,skin,1)
      do j=1,4
        x=(j-2.5)
        span=(.51+hand*7.8)*x
        bend=.65*(1.-hand)*sin(t*3.1+j*.44)+1.5*(1.-hand)
        reach=28.-2.31*(j-2.)**2
        knot=palm+dir*(3.-.31*x*x)+lat*(x*4.4)
        a=knot+dir*(.46*reach)+lat*(span*.39)+normal*(1.+1.5*bend)
        b=a+dir*(.33*reach)+lat*(span*.41)+normal*(2.+3.*bend)
        d=b+dir*(.21*reach)+lat*(span*.26)+normal*(2.*bend)
        fingers=reshape([knot,a,b,d],[3,4])
        call tube(fingers,[2.65,2.39,1.87,1.18],skin,1)
        call oval(d,[1.44,1.44,1.44],theta,skin,1)
      enddo
    enddo
  end subroutine
  subroutine top
    integer,parameter::n=82,m=19
    real p(3,0:n,0:m),co(3,0:n,0:m),a,f,r,z,y,u,v,b,h,d,front
    real,parameter::rows(4,0:m)=reshape([ &
       244.,17.,17.,1., 270.,17.,18.,0., 285.,20.,20.,-2., 299.,52.,29.,-3., 307.,68.,34.,-3., &
       316.,74.,36.,-2., 323.,72.,39.,0., 327.,71.,42.,1., 332.,70.,44.,2., 347.,70.,48.,4., &
       360.,67.,45.,6., 380.,58.,38.,3., 403.,51.,34.,1., 427.,48.,33.,0., 436.,48.,33.,0., &
       440.,49.,34.,0., 447.,52.,35.,0., 451.,54.,36.,0., 470.,64.,42.,0., 494.,69.,45.,0.],[4,m+1])
    real q(3),old(3)
    integer i,j,k
    do j=0,m
      do i=0,n
        a=tau*i/n
        r=rows(2,j);z=rows(3,j);y=rows(1,j)
        front=max(0.,cos(a))
        if(j>=4.and.j<=10)y=y+max(0.,1.-.33*abs(j-7))*(8.*front**2+13.*front**19-6.*sin(a)**4)
        if(j>=6.and.j<=12)z=z+6.*bell((abs(sin(a))-.45)/.29)*front
        p(:,i,j)=body([r*sin(a),y,z*cos(a)+rows(4,j)])
        co(:,i,j)=silk*(.95+.045*sin(16.*a))
        if(j<=6)co(:,i,j)=skin
        if(j==7.or.j==15.or.j==16)co(:,i,j)=gold
        if(j>=18)co(:,i,j)=rouge
      enddo
    enddo
    call surface(p,co,2)
    ! Scalloped neckline and embroidered seams.
    do i=1,n
      call wire(p(:,i-1,7),p(:,i,7),2.6,2.6,gold,3)
    enddo
    do k=-1,1,2
      do i=0,25
        f=i/25.
        xseam:block
          real width,zz
          width=34.-16.*f+5.*sin(pi*f)
          zz=51.-19.*f+1.5*cos(f*5.)
          q=body([k*width,355.+76.*f,zz])
          if(i>0)call wire(old,q,.84,.9,gold*.78,3)
          old=q
        end block xseam
      enddo
    enddo
    call oval(body([0.,443.,35.]),[10.,10.,4.],turn,gold,3)
    call oval(body([0.,443.,38.]),[6.,7.,3.],turn,[31.,128.,113.],3)
    do i=-12,12
      a=i*pi/24.
      q=body([48.*sin(a),303.+20.*cos(a),35.*cos(a)+2.])
      call oval(q,[2.3,2.4,2.4],turn,gold,3)
    enddo
    call oval(body([0.,329.,39.]),[4.,6.,4.],turn,gold,3)
  end subroutine
  subroutine head
    integer,parameter::n=82,m=13
    real,parameter::rows(4,0:m)=reshape([ &
     167.,.4,.5,-3., 170.,17.,19.,-4., 178.,29.,33.,-4., 192.,38.,40.,-4., &
     204.,39.,42.,-2., 213.,38.,41.,0., 221.,37.5,40.5,0., 228.,37.,39.,1., &
     235.,35.,37.,2., 244.,31.,34.,3., 253.,26.,29.,5., 260.,18.,19.,12., &
     264.,10.,12.,17., 265.,.4,.4,18.],[4,m+1])
    real p(3,0:n,0:m),co(3,0:n,0:m),a,b,f,x,y,z,nose,d,r,g,ht,q(3),old(3),ear(3),rim(3),o(3)
    integer i,j,k
    do j=0,m
      do i=0,n
        a=tau*i/n
        x=rows(2,j)*sin(a);y=rows(1,j);z=rows(3,j)*cos(a)+rows(4,j)
        nose=bell(x/5.1)*max(0.,cos(a))*bell((y-231.)/11.)
        z=z+9.7*nose
        p(:,i,j)=face([x,y,z])
        co(:,i,j)=mix(skin,[207.,88.,65.],.48*bell((abs(x)-21.)/11.)*bell((y-232.)/9.))
      enddo
    enddo
    call surface(p,co,1)
    do j=0,m
      do i=0,n
        a=tau*i/n
        ht=1.97-.65*cos(a)+.081*sin(3.*a)
        b=(.002+j)*ht/(m+.002)
        f=.81+.16*sin(a*19.+b*3.6)+.12*sin(a*37.-b)
        p(:,i,j)=face([42.*sin(a)*sin(b),213.-52.*cos(b),46.*cos(a)*sin(b)-3.])
        co(:,i,j)=[34.,17.,19.]*f
      enddo
    enddo
    call surface(p,co,4)
    call oval(face([0.,194.,-48.]),[33.,34.,26.],spot,dark,4)
    call oval(face([0.,190.,-57.]),[25.,27.,21.],spot,[44.,21.,24.],4)
    do i=0,33
      a=i*tau/33.
      q=face([31.*cos(a),193.+32.*sin(a),-52.])
      if(i>0)call wire(old,q,2.,2.,gold,3)
      old=q
    enddo
    do i=0,25
      f=i/25.
      q=face([-26.+60.*f,182.+8.*sin(f*pi)+14.*f,26.+14.*sin(pi*f)])
      if(i>0)call wire(old,q,2.1,1.8,dark,4)
      old=q
    enddo
    do k=-1,1,2
      ear=face([k*37.,226.,-1.])
      call oval(ear,[6.,10.,6.],spot,skin,1)
      do i=0,20
        a=tau*i/20.
        q=face([k*(40.+5.*sin(a)),244.+10.*cos(a),1.+3.*cos(a)])
        if(i>0)call wire(old,q,1.38,1.38,gold,3)
        old=q
      enddo
      call oval(face([k*40.,233.,5.]),[3.8,3.8,3.8],spot,gold,3)
      do i=0,10
        f=i/10.;x=k*(6.+21.*f);y=212.-4.*sin(pi*f)-f
        z=42.*sqrt(1.-(x/39.)**2)+1.1
        q=face([x,y,z])
        if(i>0)call wire(old,q,1.81-.81*f,1.63-.98*f,dark,4)
        old=q
      enddo
      do i=0,10
        f=i/10.;x=k*(7.+20.*f);y=221.+2.13*sin(pi*f)-2.3*f
        z=41.5*sqrt(1.-(x/38.)**2)+1.1
        q=face([x,y,z])
        if(i>0)call wire(old,q,1.41,1.27,dark,4)
        old=q
      enddo
      call wire(face([21.*k,220.,35.]),face([28.*k,216.,28.]),1.43,.31,dark,4)
      if(t>5.14)then
        f=smooth(5.14,5.61,t)
        call oval(face([16.*k,220.-1.24*f,38.]),[7.7,3.26*f,1.54],spot+.44*k,[234.,198.,156.],1)
        call oval(face([15.5*k,220.-1.38*f,39.75]),[3.6,3.42*f,1.22],spot+.44*k,dark,4)
        call oval(face([14.5*k,219.-2.1*f,41.]),[.84,.88*f,.6],spot+.44*k,cream,3)
        call wire(face([9.*k,220.-3.41*f,41.]),face([21.*k,219.-3.66*f,35.8]),1.22,1.38,dark,4)
      endif
      call oval(face([4.*k,234.,41.]),[2.1,1.04,1.48],spot,bronze,1)
      call wire(face([0.,245.,39.]),face([k*10.,242.,35.]),2.57,1.,rouge,2)
      call wire(face([k*2.,247.,38.]),face([k*10.,242.,35.]),1.91,.56,silk,2)
    enddo
    do k=0,2
      o=[34.+3.*k,181.+11.*k,-11.+13.*k]
      call oval(face(o),[12.,12.,12.],spot,rouge,2)
      do i=0,9
        a=tau*i/10.
        q=face(o+[6.,8.*sin(a),8.*cos(a)])
        call oval(q,[5.8,5.3,5.3],spot,silk*(.92+.31*sin(2.*a)),2)
      enddo
      call oval(face(o+[11.,0.,1.]),[3.,3.,3.],spot,gold,3)
    enddo
  end subroutine
  subroutine gown
    integer,parameter::n=288,m=23
    real p(3,0:n,0:m),co(3,0:n,0:m),a,u,v,w,g,f,b,st,r,z,x,y,phi,yaw_f,osc,edge,weight,slow
    real height,radius,cut,curls,fold,big,turnlag,air,tail,roll,shadow,hem
    integer i,j,k
    do k=0,5
      do j=0,m
        u=j/real(m)
        if(k==0)then
          v=u*.956
        else
          v=.135+.16*(k-1)+u*.224
        endif
        slow=spread*(.98+.031*sin(7.1*t+v*2.6))+.016*bell((t-5.71)/.24)
        turnlag=turn-.84*v*slow+.16*sin(1.94*t+v*4.31)*(1.-spread)+.34*v*bell((t-4.84)/.36)
        do i=0,n
          a=tau*i/n
          phi=a+turnlag
          big=sin(3.*a+4.27*v-t*2.7)+.61*sin(5.*a-2.26*v+t*2.63)
          fold=sin(10.*a+4.1*v)+.41*sin(16.*a-3.32*v+1.)+.26*cos(24.*a+7.*v)
          roll=sin(16.*a+4.7*k+v*4.+.54*sin(t*3.23-a))+.28*sin(25.*a-v*7.)
          edge=sin(32.*a+3.18*k+v*2.9)
          r=51.+151.*v**1.57+(321.*v+36.*v*v)*slow
          y=442.+349.*v-175.*slow*v**1.43
          r=r+fold*(11.+7.*slow)*v**.68+big*(5.+12.*slow)*v
          y=y+big*(1.5+23.*slow)*v**1.17+fold*(2.+12.*slow)*v
          if(k>0)then
            r=r+5.+(23.+8.*slow)*u**1.46+roll*(10.+1.*slow)*u**1.91
            y=y-5.-slow*15.*u+roll*(4.+6.*slow)*u**2+edge*2.77*u**3
          endif
          y=y+12.*sin(11.2*t-4.*v)*bell((t-4.99)/.68)*v**2
          x=r*sin(phi)+body_x
          z=r*(.79+.21*slow)*cos(phi)
          p(:,i,j)=[x,y+body_y,z]
          shadow=.76+.18*u+.073*big+.049*roll
          if(k==0)then
            co(:,i,j)=mix(silk,rouge,v)*(.86-.38*v+.046*fold)
            if(j==m)co(:,i,j)=rouge
          else
            co(:,i,j)=silk*shadow*(1.-.52*bell((u-.07)/.25))*(.94+.079*sin(44.*a+v))
            if(j==m.or.j==m-1)co(:,i,j)=gold*(.91+.11*sin(9.*a))
            if(j==m-3)co(:,i,j)=mix(silk,gold,.51)
          endif
        enddo
      enddo
      call surface(p,co,2)
    enddo
  end subroutine
  subroutine figure
    integer i,j,k,l,n
    real c(3),z
    sy=merge(2,3,nx>960)
    x0=max(0,floor(287.*px));x1=min(nx-1,ceiling(1633.*px))
    sw=sy*(x1-x0+1);sh=sy*ny
    allocate(zbuf(4,0:sw-1,0:sh-1));zbuf(4,:,:)=-1.e6
    call legs
    call top
    call arms
    call head
    call gown
    do j=0,ny-1
      do i=x0,x1
        c=0.;n=0
        do k=0,sy-1
          do l=0,sy-1
            if(zbuf(4,(i-x0)*sy+l,j*sy+k)<-900.)cycle
            c=c+zbuf(:3,(i-x0)*sy+l,j*sy+k)
            n=n+1
          enddo
        enddo
        if(n>0)screen(:,i,j)=(c+(sy*sy-n)*screen(:,i,j))/(sy*sy)
      enddo
    enddo
    deallocate(zbuf)
  end subroutine
  subroutine shrub(x,y,w,h,c,key,n)
    real,intent(in)::x,y,w,h,c(3)
    integer,intent(in)::key,n
    integer i
    real a,r,p(2),f,light,size
    call dab([x,y],w*.89,h*.86,c*.81)
    do i=1,n
      a=rnd(i,key)*tau;r=sqrt(rnd(i,813+key))
      p=[x+w*cos(a)*r,y+h*sin(a)*r]
      size=min(w,h)*(.06+.16*rnd(i,82+key))
      f=cos(a)-sin(a)
      light=.69+.44*f*r+.32*rnd(i,7+key)
      call dab(p,size*1.4,size*.72,c*light,.65,angle=.81*sin(a+key))
    enddo
  end subroutine
  subroutine roses(x,y,w,key)
    real,intent(in)::x,y,w
    integer,intent(in)::key
    integer i,j
    real p(2),q(2),a,r,b,z,sz,tint(3),col(3)
    do i=1,5
      a=rnd(i,key)*tau
      p=[x+.57*w*cos(a),y+w*.34*sin(a)]
      call shrub(p(1),p(2),.62*w,.53*w,[42.,76.,48.],i*key,114)
    enddo
    do i=1,112
      a=rnd(i,key+13)*tau;r=sqrt(rnd(key,i+15))
      p=[x,y]+w*r*[cos(a),.63*sin(a)]
      tint=mix([117.,14.,37.],[234.,63.,67.],rnd(i,key+72))
      sz=w*(.027+.053*rnd(i,key+71))
      call dab(p,sz*1.4,sz,tint)
      do j=0,4
        b=tau*j/5.+.19*sin(.87*i)
        q=p+sz*[cos(b),.76*sin(b)]
        call dab(q,.63*sz,.72*sz,tint*(1.16-.37*sin(b)),angle=b+.71)
      enddo
      call dab(p,.51*sz,.42*sz,[242.,146.,78.],.63)
    enddo
  end subroutine
  subroutine garden
    integer i,j,k
    real x,y,c(3),p(2),q(2),u,z,h,m,w,f,r
    do j=0,ny-1
      y=(j+.5)*dy
      do i=0,nx-1
        x=(i+.5)*dx
        c=mix([98.,181.,190.],[245.,232.,190.],smooth(85.,481.,y+36.*noise(x*.006,y*.011)))
        c=c+[47.,29.,19.]*bell((x-1200.)/331.)
        screen(:,i,j)=c
      enddo
    enddo
    do i=1,34
      x=311.+i*38.;y=484.+32.*sin(.024*x)+29.*rnd(i,137)
      call rect(x,y,x+62.,611.,[193.,159.,109.])
      call rect(x,y,x+61.,y+7.,[253.,225.,165.])
      call dab([x+24.,y],24.,19.,[196.,145.,81.])
    enddo
    do k=-1,1,2
      do i=1,3
        x=960.+(121.+i*72.)*k
        h=121.+136.*rnd(99+k,i)
        call shrub(x,554.-h*.41,33.,h*.57,[63.,111.,70.],i+29*k,189)
      enddo
    enddo
    do i=0,36
      call shrub(i*51.,553.+12.*rnd(i,911),59.,43.+32.*rnd(34,i),[79.,120.,63.],13+i,77)
    enddo
    call rect(0.,571.,1920.,625.,[202.,166.,118.])
    call rect(0.,566.,1920.,577.,[245.,226.,178.])
    call rect(0.,579.,1920.,591.,[80.,121.,108.])
    call rect(0.,607.,1920.,616.,[103.,87.,71.])
    do i=1,56
      x=i*34.
      call quad([x,578.],[x+9.,585.],[x,592.],[x-9.,585.],cream)
    enddo
    call halo([1190.,303.],517.,[255.,208.,121.],.32)
    do k=-1,1,2
      x=960.+k*655.
      call rect(x-299.,-9.,x+299.,642.,[63.,45.,43.])
      do i=-2,2
        p=[x+i*124.,436.]
        call rect(p(1)-48.,p(2),p(1)+48.,628.,[96.,87.,71.])
        call dab(p,48.,93.,[96.,87.,71.])
        call rect(p(1)-39.,p(2),p(1)+39.,628.,[45.,70.,71.])
        call dab(p,39.,87.,[45.,70.,71.])
        do j=-3,3
          call stroke(p+[j*11.,-38.],p+[j*11.,159.],1.8,[145.,114.,71.])
        enddo
        do j=-1,7
          call stroke(p+[-36.,j*22.],p+[36.,j*22.],1.6,[116.,99.,68.])
        enddo
      enddo
      call rect(x-302.,569.,x+302.,642.,[38.,70.,73.])
      call rect(x-302.,565.,x+302.,571.,[214.,146.,76.])
      call rect(x-302.,582.,x+302.,586.,[124.,128.,98.])
      do j=0,22
        p=[x-291.+j*26.,601.]
        call quad(p+[0.,-15.],p+[13.,0.],p+[0.,15.],p+[-13.,0.],[166.,121.,66.])
        call dab(p,7.,7.,[55.,85.,84.])
      enddo
      call rect(x-302.,621.,x+302.,647.,[113.,84.,57.])
      call stroke([x-303.,644.],[x+302.,644.],3.8,[225.,178.,120.])
    enddo
  end subroutine
  subroutine column(x,cap,foot,w,k)
    real,intent(in)::x,cap,foot,w
    integer,intent(in)::k
    integer i,j,l
    real p(2),q(2),a,b,z,r,u,f,tint(3),sand(3),gilt(3),g
    g=(1.03-.107*k)*(.94+.13*sign(1.,960.-x))
    sand=g*[216.,176.,132.];gilt=g*[189.,123.,65.]
    call rect(x-w*.60,cap,x+w*.60,foot,sand*.72)
    do j=1,48
      u=(j-.5)/48.
      f=.49+.63*bell((u-.72)/.367)+.12*bell((u-.19)/.14)
      tint=sand*f
      call rect(x+w*(u-.515),cap+.41*w,x+w*(u-.48),foot-.31*w,tint)
    enddo
    do j=-3,3
      u=j*.111
      call stroke([x+w*u,cap+.6*w],[x+w*u,foot-.46*w],1.,[138.,100.,77.],.34)
    enddo
    call rect(x-.88*w,cap-.22*w,x+.88*w,cap+.19*w,sand*.53)
    call rect(x-.84*w,cap-.20*w,x+.84*w,cap-.11*w,sand*1.12)
    call rect(x-.79*w,cap-.08*w,x+.79*w,cap+.10*w,gilt*.91)
    call quad([x-.76*w,cap+.12*w],[x+.76*w,cap+.12*w],[x+.49*w,cap+.7*w],[x-.49*w,cap+.7*w],sand*.73)
    do j=-4,4
      p=[x+w*j*.154,cap+.03*w]
      q=[x+w*j*.097,cap+.6*w]
      call dab(p,w*.064,w*.07,gilt*1.31)
      call path(p+[0.,.10*w],p+[.2*w,.31*w],q+[-.1*w,-.13*w],q,w*.062,w*.038,sand,.98)
    enddo
    do j=0,3
      call rect(x-.588*w,cap+w*(.64+j*.08),x+.588*w,cap+w*(.691+j*.08),sand*(.8+.19*mod(j,2)))
    enddo
    do j=0,4
      a=.57+.044*j
      call rect(x-a*w,foot-w*(.49-.103*j),x+a*w,foot-w*(.39-.103*j),sand*(.59+.19*mod(j,2)))
    enddo
    call rect(x-w*.82,foot-.099*w,x+w*.82,foot,sand*.49)
    call rect(x-w*.82,foot-.058*w,x+w*.82,foot-.046*w,gilt)
  end subroutine
  subroutine arcade(r,cy,foot,w,k)
    real,intent(in)::r,cy,foot,w
    integer,intent(in)::k
    integer,parameter::n=240
    real v(2,n+3),p(2),q(2),a,b,u,f,l,shade1,stone(3),c(3),edge(3),old(2),x,y,z
    integer i,j,m,nseg
    f=1.08-.106*k;stone=[235.,195.,147.]*f
    edge=[103.,65.,44.]*f
    nseg=23
    do i=0,n
      a=i*pi/n;v(:,i+1)=[960.-(r+w)*cos(a),cy-(r+w)*sin(a)]
    enddo
    v(:,n+2)=[960.+r+w,-8.];v(:,n+3)=[960.-r-w,-8.]
    call shape(v,stone*.86)
    call rect(-15.,-12.,960.-r-w,cy,stone*.65)
    call rect(960.+r+w,-12.,1940.,cy,stone*.55)
    do i=0,n-1
      a=i*pi/n;b=(i+1)*pi/n
      shade1=.91+.11*cos(a)
      p=[-cos(a),-sin(a)];q=[-cos(b),-sin(b)]
      if(mod(int(i*real(nseg)/n),2)==0)then
        c=[158.,68.,43.]*f
      else
        c=stone*1.08
      endif
      c=c*(shade1+.053*rnd(i*nseg/n,k))
      do j=0,4
        select case(j)
        case(0)
          u=-.16;l=0.;c=edge*.76
        case(1)
          u=0.;l=.075;c=stone
        case(2)
          u=.075;l=.87
          if(mod(int(i*real(nseg)/n),2)==0)then
            c=[159.,65.,42.]*f
          else
            c=stone*1.12
          endif
          c=c*(shade1+.045*rnd(i*nseg/n,k))
        case(3)
          u=.87;l=.947;c=edge
        case(4)
          u=.947;l=1.;c=stone
        end select
        old=[960.,cy]
        call quad(old+(r+w*u)*p,old+(r+w*u)*q,old+(r+w*l)*q,old+(r+w*l)*p,c)
      enddo
      if(mod(i,4)==2)then
        old=[960.,cy]+(r+w*1.11)*p
        call dab(old,3.2,3.2,edge,.76)
        call dab(old+[1.,-1.],1.7,1.7,cream,.81)
      endif
    enddo
    do m=-1,1,2
      x=960.+m*(r+.42*w)
      call column(x,cy,foot,w*.98,k)
    enddo
  end subroutine
  pure real function base_at(x)
    real,intent(in)::x
    real u
    u=abs(x-960.)
    base_at=622.
    if(u>336.)base_at=647.
    if(abs(u-385.46)<50.62)base_at=664.
    if(abs(u-575.22)<73.12)base_at=709.
    if(abs(u-814.34)<102.06)base_at=782.
  end function
  pure logical function on_column(x,y)
    real,intent(in)::x,y
    integer k
    real,parameter::post(3)=[385.46,575.22,814.34],height(3)=[664.,709.,782.],width(3)=[63.,91.,127.]
    real w,h,u
    on_column=.false.
    do k=1,3
      w=width(k)*.98;u=abs(abs(x-960.)-post(k))/w
      h=(height(k)-y)/w
      if(h<0.)cycle
      if(u<.6.or.(h<.50.and.u<.70).or.(h<.19.and.u<.746).or.(h<.099.and.u<.82))on_column=.true.
    enddo
  end function
  subroutine courtyard
    integer i,j,k
    real a,x,y,u,v,w,c(3),s(3),p(2),z,v0,d,light,g,h,level,rough,stone(3),l,angle,f,shade1,xx,yy
    call garden
    call arcade(359.,413.,664.,63.,1)
    call arcade(537.,429.,709.,91.,2)
    call arcade(761.,449.,782.,127.,3)
    do k=-1,1,2
      call roses(960.+k*678.,601.,68.,k+37)
      call roses(960.+k*469.,610.,47.,k+31)
      call roses(960.+k*941.,417.,97.,k+51)
      call roses(960.+k*941.,292.,123.,k+83)
      call roses(960.+k*882.,120.,120.,k+27)
      call roses(960.+k*778.,32.,113.,k+89)
    enddo
    call halo([1319.,150.],633.,[255.,194.,124.],.133)
    call halo([1094.,326.],381.,[255.,212.,152.],.127)
    do j=0,ny-1
      y=(j+.5)*dy
      do i=0,nx-1
        x=(i+.5)*dx
        if(y>base_at(x))cycle
        rough=.062*(noise(.11*x,.14*y)-.5)+.082*(noise(.032*x,.035*y)-.5)
        shade1=1.-.24*smooth(540.,982.,abs(x-960.))+.13*smooth(409.,1505.,x)
        c=screen(:,i,j)*(shade1+rough)
        c=mix(c,[233.,201.,147.],.26*smooth(510.,238.,abs(x-960.)))
        screen(:,i,j)=c
      enddo
    enddo
    plate=screen
    do j=max(0,floor(py*621.)),ny-1
      y=(j+.5)*dy
      do i=0,nx-1
        x=(i+.5)*dx
        level=base_at(x)
        if(y<=level)then
          if(y<622..or.(abs(x-960.)>336..and.y<647.).or.on_column(x,y))cycle
        endif
        d=y-hzn
        u=(x-960.)*3.07/d;v=4260./d
        a=abs(modulo(u+.5,1.)-.5);bTile:block
          real b
          b=abs(modulo(v+.5,1.)-.5)
          if(modulo(floor(u)+floor(v),2)==0)then
            stone=[124.,170.,162.]
          else
            stone=[231.,207.,170.]
          endif
          if(min(a,b)<.014)stone=[78.,105.,100.]
          if(min(a,b)<.03.and.max(a,b)<.095)stone=[195.,142.,76.]
          if(max(a,b)<.131.and.a+b<.186)stone=[65.,102.,102.]
          if(max(a,b)<.061)stone=[211.,157.,76.]
        end block bTile
        h=noise(.025*x,.193*y-t*.67)-.5
        g=noise(.012*x,.081*y+t*.83)-.5
        xx=x+6.*h+7.*g
        yy=base_at(xx)-abs(y-base_at(xx))+22.*h+12.*g
        if(y<=level)yy=647.-abs(y-647.)+12.*g
        c=bilerp(plate,xx*px-.5,yy*py-.5)
        light=.84+.29*smooth(670.,292.,abs(x-1030.))-.24*smooth(619.,923.,abs(x-960.))
        stone=stone*light*(.97+.092*h+.062*g)
        screen(:,i,j)=mix(stone,c,.48+.12*h)+15.*bell((x-1293.)/471.)
      enddo
    enddo
  end subroutine
  subroutine petal(p,size,angle,flip,shade1)
    real,intent(in)::p(2),size,angle,flip,shade1
    real v(2,17),q(2),a,r,u,c(3),w
    integer i
    w=.19+.81*abs(cos(flip))
    c=mix([118.,7.,26.],[241.,52.,65.],shade1)
    do i=0,16
      a=tau*i/16.
      r=(.67+.19*cos(a)-.16*cos(2.*a))
      q=[r*sin(a)*w,.91*cos(a)-.18*cos(2.*a)]
      v(:,i+1)=p+rot(q*size,angle)
    enddo
    call shape(v,c)
    call path(v(:,9),p+rot([-.19*w*size,0.],angle),p,v(:,2),size*.116,size*.031,[255.,121.,113.],.69)
    call stroke(v(:,4),v(:,6),size*.093,[251.,136.,78.],.67)
  end subroutine
  subroutine drift(back)
    logical,intent(in)::back
    integer i,j
    real r,u,a,b,v,w,s,f,tilt1,y,ph,age,life,start,d,rad,xx,yy,fall,z,p(2),alpha
    do i=1,133
      u=rnd(i,62);v=rnd(i,22);w=rnd(i,271)
      start=1.34+2.01*rnd(i,36)
      life=min(5.94-start,1.71+1.52*rnd(i,99))
      f=sat((t-start)/life)
      age=f*life
      a=tau*rnd(i,131)+age*(3.69+.82*v)+.63*sin(3.*age+v)
      rad=188.+584.*u+63.*sin(3.5*age+8.*v)
      z=rad*cos(a)
      if(back.neqv.(z<0.))cycle
      y=839.-(211.+497.*w)*max(0.,sin(pi*f))**.91-51.*sin(6.18*age+4.*u)*sin(pi*f)
      y=y+z*.183
      xx=960.+rad*sin(a)
      s=(4.2+9.8*rnd(i,716))*(1.+z*.00071)
      s=s*(.74+.47*sin(pi*f))
      if(y<358.)s=s*(1.-smooth(358.,295.,y)*smooth(179.,76.,abs(xx-960.)))
      if(s<.17)cycle
      if(z>0.)then
        call dab([xx,min(1058.,858.+z*.18)],s*1.1,s*.23,[113.,41.,52.],.17*sat(1.-abs(y-826.)/311.))
      endif
      call petal([xx,y],s,5.2*age+tau*u,1.3+9.43*age+.88*v,.27+.69*sin(4.2*age+u*4.)**2)
    enddo
  end subroutine
  subroutine mirror
    integer i,j,k
    real x,y,u,v,d,r,h,f,age,glint,a,w,c(3),m(3),s(3),ix,iy,water,g
    real,parameter::beats(5)=[.91,1.51,2.87,4.43,5.18]
    do j=max(0,int((floor_y-91.)*py)),ny-1
      y=(j+.5)*dy
      do i=0,nx-1
        x=(i+.5)*dx
        d=y-floor_y
        r=sqrt((x-960.)**2+(d*3.96)**2)
        wave:block
          real amp
          h=noise(.031*x,.214*y+t*2.2)-.5
          f=noise(.012*x,.088*y-t*.8)-.5
          amp=0.
          do k=1,5
            age=t-beats(k)
            if(age<0.)cycle
            amp=amp+bell((r-361.*age)/104.)*sin(.135*r-48.7*age+.31*f)*exp(-age*.86)*smooth(0.,.1,age)
          enddo
          g=amp
        end block wave
        c=screen(:,i,j)
        if(d>=0.)then
          ix=(x+h*8.+f*6.+7.*g)*px-.5
          iy=(floor_y-abs(d*(1.77+.19*h)+13.*h+24.*g))*py-.5
          s=bilerp(screen,ix,iy)
          m=s-bilerp(plate,ix,iy)
          c=mix(c,s,.76*smooth(.5,34.,maxval(abs(m)))*(1.-.21*smooth(30.,214.,d)))
        endif
        if(d>=0..or.maxval(abs(screen(:,i,j)-plate(:,i,j)))<.1)c=c+g*[48.,53.,48.]+max(0.,g)**6*cream*.19
        screen(:,i,j)=max(c,4.)
      enddo
    enddo
  end subroutine
  subroutine paint
    integer i,j
    real x,y,c(3),g,h,p(2)
    allocate(plate(3,0:nx-1,0:ny-1))
    call pose
    call courtyard
    call dab([827.,860.],351.+206.*spread,54.+54.*spread,[53.,45.,49.],.36,soft=.88,angle=-.054)
    call dab([947.,858.],122.,16.,[72.,44.,53.],.44,soft=.85)
    call drift(.true.)
    plate=screen
    call figure
    call mirror
    call drift(.false.)
    call diffuse(7.7,.21,219.)
    do j=0,ny-1
      y=(j+.5)*dy
      do i=0,nx-1
        x=(i+.5)*dx
        c=screen(:,i,j)
        g=1.-.092*((x-960.)/960.)**2-.069*((y-540.)/540.)**2
        c=c*g+3.4*(rnd(i,j)-.5)
        screen(:,i,j)=c
      enddo
    enddo
    deallocate(plate)
  end subroutine
end module
