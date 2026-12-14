args=as.integer(commandArgs(trailingOnly=TRUE))
stopifnot(length(args)==6,args[1]==6,args[2]>0,args[3]>0,args[4]>=0,args[5]>0,args[4]+args[5]<=args[6])
width=args[2];height=args[3]
dyn.load(".work/raster.so")
source("geometry.R")
source("promenade.R")
source("cycle.R")
source("plumage.R")
textures()

# Focal distance in image heights. The camera tracks the crank at the opening,
# eases broadside, and rises and backs out as the wings catch the air.
shoot <- function(t){
  pan=1-ease(-.48,3.31,t)
  flight=ease(2.66,3.59,t)*(1-ease(4.08,5.41,t))
  yaw=.478*pan-.025*flight
  lens=2.55
  distance=lens*(3.58+.134*pan+.68*flight)
  centre=c(.085-.18*pan-.29*flight,1.601+.32*flight,0)
  direction=c(sin(yaw),.010+.026*pan+.016*flight,cos(yaw))
  cam=centre+unit(direction)*distance
  # Shared light rig for ivory, enamel, chrome, stone and glass.
  config=c(width,height,lens,cam,centre,.025,
    -.52,.54,-.83, .57,.52,.62,
    1.62,1.02,.47, .49,.42,.40,
    .52,.65,.91, .33,.25,.28,
    1.32,.83,.42, 1.45,1.18,.76, .83,.88,1.02,
    min(1664,max(720,height)),5.6,0,1.55,0,.008,1.45, .105,1.07)
  invisible(.Call("startcanvas",as.double(config)))
  view=list(lens=lens,eye=cam,dir=unit(centre-cam),right=unit(cross(centre-cam,Y))[1,],distance=distance,
    pan=pan,yaw=yaw,flight=flight,centre=centre)
  view$up=cross(view$right,view$dir)[1,]
  phase=pi2*(.14+.845*t-.036*bell(t,3.53,.38))
  spin=phase*gear
  travel=spin*radius
  vista(t,view,travel)
  spray(t,view)
  ground(t,travel,view)
  pose$bank=.009*sin(phase-.45)-.082*bell(t,3.296,.18)+.061*bell(t,3.73,.21)-.034*bell(t,4.086,.193)+.019*bell(t,4.41,.229)
  bicycle(spin,phase)
  pelican(t,phase,view)
  pose$bank=0
  layer(distance-3.5,distance+2.6)
  invisible(.Call("outputframe",c(.86,.145,.014,.043,.009,.89)))
}
for(frame in seq.int(args[4],length.out=args[5]))shoot(6*frame/args[6])
