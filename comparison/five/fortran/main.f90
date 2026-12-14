program cinema
  use optics
  use scene
  implicit none
  integer a(5),i,j,k,n,count,total,first
  integer(c_int8_t),allocatable,target::buf(:,:,:)
  integer(c_long)::written,nbytes,nout
  character(len=32) s
  interface
    function push(fd,ptr,n) bind(c,name='write') result(wr)
      import c_ptr,c_int,c_long
      integer(c_int),value :: fd
      type(c_ptr),value :: ptr
      integer(c_long),value :: n
      integer(c_long) wr
    end function
  end interface
  do i=1,5
    call get_command_argument(i,s);read(s,*)a(i)
  enddo
  nx=a(1);ny=a(2);first=a(3);count=a(4);total=a(5)
  if(nx<2.or.ny<2.or.total<1.or.first<0.or.first+count>total)error stop 'bad request'
  px=nx/1920.;py=ny/1080.;dx=1./px;dy=1./py
  allocate(screen(3,0:nx-1,0:ny-1),buf(3,0:nx-1,0:ny-1))
  nbytes=3_c_long*nx*ny
  do framei=first,first+count-1
    t=6.*framei/total
    call paint
    do j=0,ny-1
      do i=0,nx-1
        do k=1,3
          buf(k,i,j)=int(max(0.,min(255.,screen(k,i,j)+.5)),c_int8_t)
        enddo
      enddo
    enddo
    written=0
    do while(written<nbytes)
      nout=push(1,c_loc(buf(1+int(mod(written,3_c_long)),int(mod(written/3,nx*1_c_long)),int(written/(nx*3)))),nbytes-written)
      if(nout<=0)error stop 'output write'
      written=written+nout
    enddo
  enddo
end program
