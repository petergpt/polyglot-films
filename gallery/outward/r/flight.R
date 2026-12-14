source("paper.R")
flock <- local({
    set.seed(814)
    n <- 23L
    j <- seq_len(n)
    list(n=n,angle=j*2.39996323,offset=runif(n,-1,19),h=runif(n),
         speed=runif(n,.048,.057),z=runif(n,1.57,4.43),
         beat=runif(n,0,tau),scale=runif(n,.104,.217),tiny=runif(n))
})
motes <- local({
    set.seed(554)
    count <- 540
    list(i=sample.int(flock$n,count,replace=TRUE),
         lag=runif(count,0,17),size=runif(count,.00089,.0031),
         wave=runif(count,0,tau),z=runif(count,.88,1.13),shine=runif(count)^4,
         tint=mix(C("#6ac4ff"),C("#ffe396"),runif(count)))
})
# A curl of light suspended in each wake. Its velocity and phase belong
# to that particular envelope, with a slight dispersion behind it.
wake <- function(cam,age,u,phase,cx,cy,exit){
    m <- motes
    i <- m$i
    a <- flock
    time <- pmax(0,u[i]-m$lag)
    p <- phase[i]-m$lag*a$speed[i]
    dist <- (a$z[i]+15*exp(-.098*time)+2.08*exit)*m$z
    r <- pmin((.521+.37*a$h[i])*smooth(time,0,36),cam$fl*1.421/dist)
    f <- r*(.079+.009*m$lag)
    x <- cx+r*cos(p)*(1-.55*exit)+f*sin(m$wave+.13*age)
    y <- cy+r*sin(p)*.621+.41*exit+f*cos(m$wave+.08*age)
    power <- m$shine*(.49+2.11*(.5+.5*sin(m$wave+.16*age))^3)
    lum <- power*smooth(time,0,6)*smooth(m$lag,17,1)
    point <- place(cam,x,y,dist)
    dots(point,pmax(.61,H*m$size),m$tint*lum,pixel=TRUE,blend=1)
    dots(point,H*m$size*5.1,m$tint*(lum*.066),pixel=TRUE,blend=1)
}
flight <- function(cam,f,cx,cy){
    if(f<44)return(invisible(NULL))
    # The lead letter turns once in the throat of the vault and catches up.
    age <- f-44
    approach <- smooth(f,44,65)*(1-smooth(f,64,102))
    exit <- smooth(f,107,143)
    d <- 12.37*exp(-age*.096)+.777+.00179*pmax(0,f-104)^2
    dx <- cx-.316*approach*cos(.108*(f-61))+.058*sin(.101*f)*smooth(f,54,91)
    dy <- cy+.197*approach*sin(.109*(64-f))+.351*exit
    chief <- list(pos=place(cam,dx,dy,d),size=.305*smooth(f,43,49),
                  beat=.194*f-.71,pitch=-.149+.29*sin(.157*f)-.79*exit,
                  yaw=.61*sin(.093*(f-87)),roll=.459*sin(.078*(f-77)+.4)+.093*sin(.16*f),
                  light=matrix(c(1.03,.945,.971),nrow=1))
    chief$apparentWidth <- 1.8*chief$size*cam$fl/d
    a <- flock
    u <- pmax(0,f-43-a$offset)
    sweep <- smooth(u,0,36)
    phase <- a$angle+a$speed*age-.007*a$offset
    dist <- a$z+15*exp(-.098*u)+2.08*exit
    depth <- (.521+.37*a$h)*sweep
    limit <- cam$fl*1.421/dist
    radius <- pmin(depth,limit)-.018*sat(1-abs(depth-limit)/.072)^2
    x <- cx+radius*cos(phase)*(1-.55*exit)
    y <- cy+radius*sin(phase)*.621+.41*exit
    pose <- list(pos=place(cam,x,y,dist),size=a$scale*smooth(u,0,6),
                 beat=.223*f+a$beat,pitch=.72*sin(phase+.3)-.37*exit,
                 yaw=.88*cos(phase*1.321+a$beat),roll=.62*cos(phase+.22)+.42*sin(.139*f+a$angle),
                 light=mix(c(.39,.57,1.19),c(1.19,.92,.74),.52+.47*cos(phase))*(.61+.29*a$tiny))
    wake(cam,age,u,phase,cx,cy,exit)
    cards(copiesModel,pose)
    cards(lead,chief,TRUE)
    # The light from the old projector catches the raised edge of the seal.
    strength <- bell(f,89.3,2.92)
    if(strength>.001){
        tip <- transform(V(-.083,.011,.115),1,chief)
        dx <- tip[,1]*cam$fl/(cam$eye[3]-tip[,3])
        dy <- tip[,2]*cam$fl/(cam$eye[3]-tip[,3])
        flare(cam,dx,dy,.36,.084*strength,C("#ffebc8")*(strength*3.46),-.224)
    }
}
