program tide
 use optics
 use tower
 use air
 use shoal
 implicit none
 character(len=32)::arg
 integer::iw,ih,start,count,frame
 call get_command_argument(1,arg)
 if(trim(arg)=='track')then
   call records
   stop
 endif
 read(arg,*)iw
 call get_command_argument(2,arg);read(arg,*)ih
 call get_command_argument(3,arg);read(arg,*)start
 call get_command_argument(4,arg);read(arg,*)count
 if(start<0.or.count<1.or.start+count>144.or.iw<=0.or.ih<=0)error stop "Invalid frame request"
 call prepare(iw,ih)
 do frame=start,start+count-1
   call clear
   call position(frame)
   if(frame>0)then
    if(frame>=10)call weather
    call sound
    call phare
    call breaking
    call beacon
    call flight
   else
    rgb(4,:,:)=0_int8
   endif
   bloom=.242+.09*ramp(32.,64.,t)
   vignette=.346
   call print_frame(frame)
 enddo
end program
