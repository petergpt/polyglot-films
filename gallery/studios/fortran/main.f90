program weather
  use brush
  use caldera
  use storm
  use glacier
  use desert
  use polar
  use surf
  use chute
  use springs
  use tropic
  use delta
  use alpine
  use bolide
  use cyclone
  use autumn
  use grotto
  implicit none
  integer :: i,arg(6),movie,start,count,total,frame
  character(48) :: v
  real :: t
  if(command_argument_count()/=6) error stop 'Usage: render ID WIDTH HEIGHT FIRST COUNT TOTAL'
  do i=1,6
    call get_command_argument(i,v)
    read(v,*)arg(i)
  end do
  movie=arg(1); start=arg(4); count=arg(5); total=arg(6)
  if(any(arg(2:3)<1) .or. start<0 .or. count<1 .or. start+count>total) error stop 'Invalid frame range'
  call prepare(arg(2),arg(3))
  do frame=start,start+count-1
    t=real(frame)/max(1,total-1)
    call clear
    select case(movie)
    case(1)
      call eruption(t)
    case(2)
      call squall(t)
    case(3)
      call breach(t)
    case(4)
      call slipface(t)
    case(5)
      call aurora(t)
    case(6)
      call breaker(t)
    case(7)
      call avalanche(t)
    case(8)
      call boil(t)
    case(9)
      call cataract(t)
    case(10)
      call flood(t)
    case(11)
      call alpenglow(t)
    case(12)
      call landfall(t)
    case(13)
      call eyewall(t)
    case(14)
      call leafdrift(t)
    case(15)
      call bluehole(t)
    case default
      error stop 'Invalid film ID'
    end select
    call print_frame(frame)
  end do
end program
