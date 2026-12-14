module chute
  use terrain
  use clouds
  implicit none
contains
  pure real function course(z)
    real,intent(in)::z
    course=.493-.476*(z-.68)+.354*sin(2.19*z-1.27)
  endfunction
  pure real function advancing(t)
    real,intent(in)::t
    advancing=4.381-1.574*t-2.242*t*t
  endfunction
  subroutine gorge
    integer :: i,j
    real::x,z,u,q,f,dx,dz,alt,crag,channel,spine,slope,shadow,lit,ridge1,tear,edges,rocks,snow,dn(3),light(3)
    call landscape(-5.71,5.82,-.867,6.88,max(.0057,5.62/h))
    do j=1,nz
      z=zbase+(j-1)*du
      do i=1,nx
        x=xbase+(i-1)*du
        q=fbm(1.3*x+.29*z,.813*z)
        f=fbm(12.73*x+4.44*z,7.12*z)
        ridge1=ridge(3.571*x+1.46*z+q*.54,1.816*z)+.132*ridge(15.*x+.91*z+f,11.4*z)
        tear=noise(42.*x+3.44*z,17.15*z)+.43*fb3(96.*x,86.*z)
        u=x-course(z)
        channel=ramp(.281,.708,abs(u)+.133*(q-.52)+.096*(f-.46))
        spine=.297+.574*ramp(.07,.77,noise(1.91*x+.183*z,z*.76))+.53*(q-.42)
        slope=.21+.251*z+.043*z*z
        crag=ramp(.54,1.147,abs(u)*.71+q*.49)*ramp(.179,2.12,z)
        rocks=crag*(.117+.467*spine+.379*(ridge1-.31)+.015*(tear-.57)+.059*(f-.5))
        edges=exp(-sq((x-course(2.483))/.196)-sq((z-2.483)/.364))
        snow=.086*(q-.5)+.011*(f-.5)+.009*(ridge1-.3)
        alt=slope+rocks+snow+.149*channel+.348*edges*(.62+.66*f+.13*tear)
        rel(:,i,j)=[alt,0.,alt,channel+edges,ridge1+.137*tear]
      enddo
    enddo
    light=unit([-.891,.493,-.291])
    do i=2,nx-1
      do j=2,nz-1
        shadow=mix(rel(3,i-1,j),rel(3,i-1,j-1),.302)-.54*du
        rel(3,i,j)=max(shadow,rel(1,i,j))
        dx=rel(1,i+1,j)-rel(1,i-1,j)
        dz=rel(1,i,j+1)-rel(1,i,j-1)
        dn=unit([-dx,2.*du,-dz])
        lit=dot_product(dn,light)
        rel(2,i,j)=lit
        rel(5,i,j)=ramp(.256,.681,.796*dn(2)+.367*(rel(5,i,j)-.316))
      enddo
    enddo
    rel(3,:,:)=rel(3,:,:)-rel(1,:,:)
    call snow_shadows
  endsubroutine
  subroutine snow_shadows
    real::x,z,r,xx,zz,base,dx,dz,lit,q,v,fall,edge
    integer::k,i,j,ia,ib,ja,jb
    rel(4,:,:)=0.
    do k=1,4930
      call tree_pos(k,x,z,r,lit)
      if(r<.001)cycle
      ia=max(1,floor((x-xbase-.08*r)/du));ib=min(nx,ceiling((x-xbase+2.16*r)/du))
      ja=max(1,floor((z-zbase-.246*r)/du));jb=min(nz,ceiling((z-zbase+.734*r)/du))
      base=sample_height(x,z)
      do j=ja,jb
        zz=zbase+(j-1)*du
        do i=ia,ib
          xx=xbase+(i-1)*du
          dx=(xx-x)/r;dz=(zz-z)/r
          q=.55*dx+(rel(1,i,j)-base)/r
          if(q<.0.or.q>1.)cycle
          edge=(.166+.032*sin(31.*q+k)+.032*sin(44.*q))*(1.-q)+.028
          v=abs(dz-.301*dx)
          fall=ramp(edge+.047,edge-.039,v)*ramp(.0,.143,q)*ramp(1.,.849,q)
          rel(4,i,j)=max(rel(4,i,j),fall)
        enddo
      enddo
    enddo
  endsubroutine
  real function sample_height(x,z)
    real,intent(in)::x,z
    real::g(5)
    g=sample_terrain(x,z)
    sample_height=g(1)
  endfunction
  subroutine tree_pos(k,x,z,r,lit)
    integer,intent(in)::k
    real,intent(out)::x,z,r,lit
    real::g(5)
    integer::idx
    idx=23*k
    z=3.51-4.17*real(k)/4930.+.041*rnd(idx)
    x=-3.43+6.42*rnd(idx+1)
    r=0.;lit=0.
    g=sample_terrain(x,z)
    if(abs(x-course(z))<.463+.151*rnd(idx+2))return
    if(g(5)<.56.or.fb3(x*2.49,z*1.52)<.376+.183*rnd(idx+3))return
    r=.067+.148*rnd(idx+4)
    lit=ramp(.121,.026,g(3))*(.53+.36*rnd(idx+7))
  endsubroutine
  subroutine spruce(x,y,d,sz,k,illum)
    real,intent(in)::x,y,d,sz,illum
    integer,intent(in)::k
    real::u,v,a,b,leaf,tot,rad,c(3),snow(3),dark(3),xx,yy,sh,top,span,rt
    integer::i,l,ii,side,rows
    dark=[.031,.053,.104]+[.078,.091,.107]*illum
    snow=mix([.392,.437,.634],[.926,.819,.748],illum)
    rows=13+min(18,int(h*sz*.157))
    span=.74+.47*rnd(k*43)
    call stroke(x,y,x,y-sz,sz*.0081,dark,.95,d)
    do i=1,rows
      a=i/real(rows);yy=y-sz+sz*.795*a
      do side=-1,1,2
        ii=31*k+5*i+side
        u=span*side*sz*(.058+.161*rnd(ii))*a**.642
        v=sz*(.021+.109*rnd(ii+1))*a**.37
        rad=sz*(.006+.014*a)
        xx=x+u
        c=dark*(.88+.37*rnd(ii+2))
        call stroke(x,yy,xx,yy+v,rad,c,.98,d)
        call stroke(x,yy+rad,xx,yy+v*.51,rad*.74,c,.85,d)
        sh=(.37+.51*rnd(ii+3))*(1.-.18*side)
        call stroke(x+.052*u,yy-rad*.62,xx,yy+v-rad*.77,rad*.612,snow,sh,d-.001)
        if(sz*h>22.)then
          do l=1,4
            b=.19*l
            tot=xx-u*(1.-b)
            leaf=yy+v*b
            top=leaf+v*(.76*rnd(ii+l)-.27)
            rt=tot+u*(.17+.46*rnd(17*ii+l))
            call stroke(tot,leaf,rt,top,rad*.53,mix(c,snow,.39*rnd(ii+l)),.93,d-.003)
            call stroke(tot,leaf-rad*.54,rt,top-rad*.36,rad*.32,snow,sh*.78,d-.004)
          enddo
        endif
      enddo
    enddo
  endsubroutine
  subroutine flurry(cam,t)
    type(lens),intent(in)::cam
    real,intent(in)::t
    integer::l,k,idx
    real::birth,age,x,y,z,curve,fac,rad,f,roll,alpha,lit,speed,wing,scud
    real::ambient(3),sun(3),p(3),g(5),c(3)
    do l=1,3
      do k=1,171
        idx=k*39+l*201
        birth=-.128+.721*rnd(idx+1)
        age=t-birth
        if(age<0.)cycle
        speed=.46+.523*rnd(idx+2)
        if(l==3)speed=.871+.138*rnd(idx+2)
        z=advancing(age*speed)+.143*(rnd(idx+3)-.5)
        if(z<-.22)cycle
        wing=rnd(idx+4)-.5
        fac=sat((4.38-z)/3.82)
        x=course(z)+wing*(.39+fac*1.27)
        curve=.247*exp(-sq((z-2.471)/.562))
        x=x+sign(curve,wing)+.074*sin(9.*age+32.*wing)
        g=sample_terrain(x,z)
        scud=.099+.183*fac+.117*rnd(idx+5)
        y=g(1)+scud*(.25+.45*rnd(idx+6))
        if(l==1)y=y+.162*age
        p=project(cam,x,y,z)
        rad=scud*cam%f/p(3)
        alpha=.84*ramp(.0,.128,age)*ramp(1.114,.897,age)
        f=fb3(x*2.1,z*1.94)
        lit=ramp(.259,.699,f-.19*wing+.051)
        ambient=mix([.348,.449,.681],[.971,.851,.776],lit)*(.73+.25*rnd(idx+7))
        sun=mix([.402,.386,.419],[.721,.59,.47],lit)
        if(l==2)then
          rad=rad*1.45;alpha=alpha*.51
        endif
        roll=t*2.13*sign(1.,wing)+tau*rnd(idx+8)
        call billow(p(1),p(2),rad*1.15,rad*.945,k+l,roll,ambient,sun,alpha,black,p(3)-.126,.21)
      enddo
    enddo
    do k=1,11710
      idx=k*11
      age=t-rnd(idx+1)*.386+.117
      if(age<0.)cycle
      z=advancing(age*(.60+.477*rnd(idx+2)))
      if(z<-.403)cycle
      wing=rnd(idx+3)-.5
      x=course(z)+wing*(.551+1.174*age)+sign(.24*exp(-sq((z-2.47)/.521)),wing)
      g=sample_terrain(x,z)
      y=g(1)+.31*abs(sin(19.*age+33.*rnd(idx+4)))*rnd(idx+5)**4
      p=project(cam,x,y,z)
      rad=cam%f/p(3)*(.0013+.0071*rnd(idx+6)**9)
      c=mix([.559,.581,.629],[1.23,1.11,.916],rnd(idx+7))
      call dab(p(1),p(2),rad,rad*.837,c,.594*ramp(0.,.074,age),2,p(3)-.054)
    enddo
  endsubroutine
  subroutine avalanche(t)
    real,intent(in)::t
    type(lens)::cam
    integer::i,j,k
    real::x,z,r,d,shade,lit,shadow,ff,channel,front,snow,phase,noise1,c(3),snowc(3),stone(3),p(3),g(5)
    if(.not.allocated(rel))call gorge
    call seed_clouds
    bloom=.175;vignette=.284
    cam=lens(-.321+.413*t,2.297+.07*t,-2.19-.062*t,1.64+.104*t,cx+.143-.295*t,.172-.137*t)
    call march(cam,1.34,6.69-cam%z,.94)
    front=advancing(t)
    do j=1,h
      do i=1,w
        d=dep(i,j)
        if(d>90.)then
          pic(:,i,j)=[.483,.51,.636]
          cycle
        endif
        x=hit(1,i,j);z=hit(2,i,j)
        shade=hit(3,i,j);shadow=hit(4,i,j);channel=hit(5,i,j);snow=hit(6,i,j)
        ff=fb3(x*21.+z*3.2,z*17.)
        noise1=noise(x*126.,z*117.)
        lit=sat(.048+1.034*shade)*ramp(.071,.001,shadow)
        stone=[.077,.119,.219]+[.259,.175,.116]*lit+.062*(ff-.48)+.067*(noise1-.5)
        snowc=mix([.289,.383,.593],[1.062,.859,.743],ramp(.099,.783,lit)*(1.-.66*channel))
        snowc=snowc*(.893+.071*ff+.039*noise1+.047*shade)
        c=mix(stone,snowc,snow)
        c=c+[.11,.046,.02]*lit*ramp(.27,.791,noise1)*(1.-channel)
        phase=exp(-sq((x-course(z)-.43)/.73))*ramp(front-.56,front+.13,z)*ramp(4.88,4.26,z)
        c=c*(1.-.49*phase)
        c=c*(.848+.18*ramp(-2.,.498,x))
        c=mix(c,[.723,.748,.853],.396*ramp(4.3,8.56,d))
        pic(:,i,j)=c
      enddo
    enddo
    do k=1,4930
      call tree_pos(k,x,z,r,lit)
      if(r<.001)cycle
      g=sample_terrain(x,z)
      p=project(cam,x,g(1),z)
      if(p(1)<-.091.or.p(1)>ar+.091.or.p(2)>1.15)cycle
      call spruce(p(1),p(2),p(3)-.047,r*cam%f/p(3),k,lit)
    enddo
    call flurry(cam,t)
  endsubroutine
end module
