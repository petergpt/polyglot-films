! Perspective-correct scan conversion for textured surfaces, with a common water datum.
module mesh
  use terrain
  implicit none
contains
  pure function vertex(cam,point,col)result(v)
    type(lens),intent(in)::cam
    real,intent(in)::point(3),col(3)
    real::v(7),z
    z=1./max(.0001,point(3)-cam%z)
    v(1)=cam%xoff+(point(1)-cam%x)*cam%f*z
    v(2)=cam%hor-(point(2)-cam%y)*cam%f*z
    v(3:7)=[1.,col,point(2)]*z
  endfunction
  subroutine triangle(a,b,c,water)
    real,intent(in)::a(7),b(7),c(7)
    logical,intent(in)::water
    integer::i,j,i1,i2,j1,j2
    real::u(7),v(7),p(7),inv,dx,dy,f,g,z
    u=b-a;v=c-a
    inv=u(1)*v(2)-u(2)*v(1)
    if(abs(inv)<1.e-13)return
    inv=1./inv
    i1=max(1,ceiling(min(a(1),b(1),c(1))*h+.5))
    i2=min(w,floor(max(a(1),b(1),c(1))*h+.5))
    j1=max(1,ceiling(min(a(2),b(2),c(2))*h+.5))
    j2=min(h,floor(max(a(2),b(2),c(2))*h+.5))
    do j=j1,j2
      dy=(j-.5)*px-a(2)
      do i=i1,i2
        dx=(i-.5)*px-a(1)
        f=(dx*v(2)-dy*v(1))*inv
        g=(dy*u(1)-dx*u(2))*inv
        if(f<-.00001.or.g<-.00001.or.f+g>1.00001)cycle
        p=a+u*f+v*g
        if(water.and.p(7)<0.)cycle
        z=1./p(3)
        if(z<dep(i,j))then
          dep(i,j)=z
          pic(:,i,j)=p(4:6)*z
        endif
      enddo
    enddo
  endsubroutine
  subroutine sheet(v,water)
    real,intent(in)::v(:,:,:)
    logical,intent(in)::water
    integer::i,j
    do j=2,size(v,3)
      do i=2,size(v,2)
        call triangle(v(:,i-1,j-1),v(:,i,j-1),v(:,i,j),water)
        call triangle(v(:,i-1,j-1),v(:,i-1,j),v(:,i,j),water)
      enddo
    enddo
  endsubroutine
end module
