module clouds
  use brush
  implicit none
  integer,parameter::m=192,nc=12
  real,allocatable::puffs(:,:,:,:)
contains
  ! Eroded depth profiles for suspended materials, with multiscale surface gradients.
  subroutine seed_clouds
    integer::i,j,k
    real::x,y,r,f,q,d,u,v,a,b
    real,save::depth(-16:m+16,-16:m+16)
    if(allocated(puffs))return
    allocate(puffs(4,0:m,0:m,nc))
    do k=1,nc
      do j=-16,m+16
        do i=-16,m+16
          x=(i-.5*m)*2./m;y=(j-.5*m)*2./m
          r=x*x+y*y
          u=x+19*k;v=y+13*k
          a=u*3.9+noise(u*6.1,v*6.1)*.43
          b=v*3.9+noise(u*6.7,v*6.7)*.43
          q=fbm(a,b)
          f=fbm(1.46*u+3.8,1.46*v)
          d=.492-r+.50*(f-.5)+.65*(q-.5)+.39*(ridge(a*1.17,b*1.17)-.25)+.06*(fb3(u*40.,v*40.)-.5)
          depth(i,j)=sqrt(max(.001,d+.05))
          if(i>=0.and.i<=m.and.j>=0.and.j<=m)then
            puffs(1,i,j,k)=ramp(-.115,.18,d)*ramp(1.,.70,r)
            puffs(4,i,j,k)=q*.55+f*.45
          endif
        enddo
      enddo
      do j=0,m
        do i=0,m
          a=(depth(i+2,j)-depth(i-2,j))*.22+(depth(i+6,j)-depth(i-6,j))*.22+(depth(i+16,j)-depth(i-16,j))*.26+.28*(depth(i+1,j)-depth(i-1,j))
          b=(depth(i,j+2)-depth(i,j-2))*.22+(depth(i,j+6)-depth(i,j-6))*.22+(depth(i,j+16)-depth(i,j-16))*.26+.28*(depth(i,j+1)-depth(i,j-1))
          puffs(2:3,i,j,k)= [a,b]*1./sqrt(a*a+b*b+.022)
        enddo
      enddo
    enddo
  endsubroutine
  subroutine billow(x,y,rx,ry,seed,spin,base,sun,opacity,fire,z,softness)
    real,intent(in)::x,y,rx,ry,spin,base(3),sun(3),opacity,fire(3),z
    real,intent(in),optional::softness
    integer,intent(in)::seed
    real :: dx,dy,o,p,sn,cs,sx,sy,alpha,material(4),nx,ny,lit,tx,ty,smokec(3)
    integer::i,j,k,i0,i1,j0,j1,ix,iy
    if(rx<=0 .or. ry<=0 .or. y-ry>=1. .or. y+ry<=0. .or. x+rx<=0. .or. x-rx>=ar)return
    i0=max(1,floor((x-rx)*h));i1=min(w,ceiling((x+rx)*h))
    j0=max(1,floor((y-ry)*h));j1=min(h,ceiling((y+ry)*h))
    k=1+modulo(seed,nc)
    sn=sin(spin);cs=cos(spin)
    sx=px/rx;sy=px/ry
    do j=j0,j1
      dy=(j-.5-y*h)*sy
      do i=i0,i1
        if(dep(i,j)<z)cycle
        dx=(i-.5-x*h)*sx
        if(dx*dx+dy*dy>=.97)cycle
        tx=(1.+cs*dx+sn*dy)*(.5*m);ty=(1.+cs*dy-sn*dx)*(.5*m)
        ix=int(tx);iy=int(ty);o=tx-ix;p=ty-iy
        material=mix(mix(puffs(:,ix,iy,k),puffs(:,ix+1,iy,k),o),mix(puffs(:,ix,iy+1,k),puffs(:,ix+1,iy+1,k),o),p)
        alpha=opacity*material(1)
        if(present(softness))alpha=alpha*ramp(0.,softness,dep(i,j)-z)
        nx=cs*material(2)-sn*material(3)
        ny=cs*material(3)+sn*material(2)
        lit=sat(.19+.54*nx+.54*ny+.19*material(4))
        smokec=base*(.78+.42*material(4))+sun*lit+fire*sat(.44-.54*ny+.55*dy-.2*material(4))
        pic(:,i,j)=mix(pic(:,i,j),smokec,alpha)
      enddo
    enddo
  endsubroutine
end module
