# The train follows the six ranks and the seeded angular spacing of the picture.
# All times in this file are relative to picture frame zero, except hit().
quills <- function(){
    set.seed(993)
    rows <- c(39,34,28,24,19,15)
    rank <- rep(seq_along(rows),rows)
    address <- sequence(rows)
    n <- length(address)
    extent <- c(1.637,1.588,1.644,1.541,1.523,1.473)
    radii <- c(2.93,2.58,2.17,1.813,1.481,1.193)
    angle <- (2*(address-1)/(rows[rank]-1)-1)*extent[rank]+runif(n,-.011,.011)
    len <- radii[rank]*runif(n,.984,1.024)
    scale <- pmin(1,len/2.07)*runif(n,.91,1.06)
    phase <- runif(n,0,tau)
    list(n=n,angle=angle,len=len,scale=scale,phase=phase,
         begin=.024+.057*abs(angle),end=.656+.026*rank)
}
# A short scrape as two quills slip, followed by several smaller catches.
# How fast the feathers slide through each other sets the spacing of the teeth.
brush <- function(duration,size,speed){
    u <- time(duration)
    n <- length(u)
    v <- u/duration
    dry <- resonance(n,3800/size,2300)+.47*resonance(n,6320,2960)
    soft <- resonance(n,1410/size,970)+.69*resonance(n,510/size,487)
    catches <- (1+sin(tau*speed*(u+.47*duration*v^2)+2.8*size))^3/8
    impulse <- smooth(v,0,.145)*smooth(v,1,.36)
    (.61*soft+(.28+.58*catches)*dry)*impulse*(.76+.35*cos(13*v+size*2.7))
}
# A single fibre springs free. The resonant pitch falls with tension.
spring <- function(size,rate){
    u <- time(.094)
    f <- 1160/size
    a <- tau*f*(u+.00146*(1-exp(-u/.005)))
    flex <- sin(a)*exp(-u/.014)+.38*sin(a*2.39)*exp(-u/.0068)
    snap <- resonance(length(u),2700*rate,2800)*exp(-u/.0059)
    (flex+.94*snap)*smooth(u,0,.00081)*smooth(u,.094,.062)
}
# The highlight is heard as a sequence of tiny shell-like rattles.
glint <- function(size,phase){
    u <- time(.195)
    f <- 2530/size
    a <- tau*f*u+.45*sin(104*u+phase)
    ring <- sin(a)+.28*sin(1.552*a+phase)+.14*sin(2.074*a)
    air <- resonance(length(u),f,969)
    env <- smooth(u,0,.0024)*smooth(u,.195,.133)
    (.56*ring*exp(-u/.029)+.56*air*exp(-u/.016))*env
}
# Two off-screen calls, with a falling, wind-roughened end to each syllable.
call <- function(duration,f,bend,pan){
    u <- time(duration)
    v <- u/duration
    freq <- f*(.86+bend*(.84*sin(3.45*v)+.24*sin(7.23*v))+.017*sin(tau*42*u))
    a <- tau*cumsum(freq)/sr
    tone <- sin(a)+.15*sin(2*a+.34)+.07*sin(3*a-.65)
    body <- .96*tone+.115*resonance(length(u),f,.22*f)
    stereo(body*smooth(v,0,.21)*smooth(v,1,.42)*(.78+.22*sin(tau*19*u)),pan)
}
# Aggregate motion is the derivative of the smooth steps in the picture.
# Integrate over ranks and angular bands to make a single large bow of air.
current <- function(q){
    t <- allTime-pre
    u <- t/span
    velocity <- function(x,a,b){v <- sat((x-a)/(b-a));4*v*(1-v)}
    lift <- velocity(u,0,.59)
    spread <- width <- numeric(total)
    for(i in seq(1,q$n,by=9)){
        vel <- velocity(u,q$begin[i],q$end[i])*(.18+abs(q$angle[i]))*q$len[i]
        spread <- spread+vel
        width <- width+vel*smooth(u,q$begin[i],q$end[i])
    }
    width <- width/(spread+1e-6)
    spread <- spread/max(spread)
    wide <- function(f,b,w){
        m <- resonance(total,f,b)
        s <- resonance(total,f*.972,b*.93)*w
        cbind(m+s,m-s)
    }
    # The opening starts close to the chest. As the feathers splay, pressure
    # gives way to sibilance, and the soft turbulence moves out to both sides.
    hush <- wide(409,340,.38)*.026+wide(3020,1820,.67)*.013
    hush <- hush*(.71+.17*sin(t*4.2)+.115*sin(t*7.72))*smooth(t,-.56,-.09)*smooth(t,6.64,5.07)
    thrum <- wide(117,73,.146)*.147+wide(222,178,.243)*.154
    thrum <- thrum*(.46*lift+.68*spread)^2*(.91+.088*sin(7*t)-.065*sin(21*t))
    wash <- wide(622,455,.17+.38*width)*.163+wide(1620,1180,.26+.34*width)*.094
    wash <- wash*(.24*lift+.91*spread)*(.85+.11*sin(t*12.4)+.08*sin(t*26.1+.72))
    air <- wide(3720,2230,.25+.38*width)*.069
    air <- air*(.61*lift+.41*spread)*(.87+.13*cos(t*16.51))
    .74*hush+.81*thrum+.62*wash+.53*air
}
world <- function(){
    q <- quills()
    set.seed(56219)
    air <- current(q)
    voices <- list()
    add <- function(at,audio)voices[[length(voices)+1L]] <<- hit(pre+at,audio)
    # Distant canopy and a closer answering bird, away from the closed bill.
    add(.018,.096*call(.151,2586,.34,-.76))
    add(.219,.076*call(.093,2920,.23,-.73))
    add(.324,.059*call(.172,2290,.39,-.71))
    add(4.972,.067*call(.159,1940,.255,.66))
    add(5.158,.079*call(.131,2130,.314,.64))
    # The crown catches up with the first glance, followed by a softer return.
    for(i in 1:2){
        at <- c(.491,4.128)[i]
        dir <- c(-1,1)[i]
        for(j in 1:7){
            amp <- c(.061,.107,.123,.071,.112,.082,.033)[j]
            sound <- brush(runif(1,.075,.196),runif(1,.71,1.14),runif(1,28,107))
            add(at+.087*j,stereo(sound*amp,dir*(j-4)*.073))
        }
    }
    for(i in seq_len(q$n)){
        angle <- q$angle[i]
        phase <- q$phase[i]
        size <- sqrt(q$len[i]/2.2)*runif(1,.91,1.08)
        strength <- q$scale[i]*runif(1,.63,1.32)
        # A stochastic slip during each shaft's own interval of travel.
        frac <- .06+.88*(runif(1)*.67+runif(1)*.33)
        u <- q$begin[i]+frac*(q$end[i]-q$begin[i])
        pan <- .79*sin(angle*(.119+.881*smooth(frac,0,1)))
        at <- span*u
        scraped <- brush(runif(1,.065,.183),size,runif(1,24,114))
        add(at,stereo(.061*strength*scraped,pan))
        add(at+runif(1,.012,.09),stereo(.143*strength*spring(size,1/size),pan))
        # A fine travelling tremor. Solve the equation for each time the
        # shaft flicks through zero with positive velocity, about 2.22 Hz.
        flash <- .797+angle/8.44
        crossings <- (tau*(4:17)+angle*6.3-phase*.46)/83
        for(v in crossings[crossings>.49 & crossings<1]){
            amp <- smooth(v,.49,.74)*smooth(v,1.025,.929)*strength*(.65+.35*cos(83*v))
            # As the wave of light arrives, foreground the moving quills.
            amp <- amp*(.69+.92*bell(v,flash,.071))
            flutter <- brush(runif(1,.032,.081),size,runif(1,74,184))
            add(span*v,stereo(.049*amp*flutter,.81*sin(angle)))
        }
        # Exact time when the moving specular stripe crosses this shaft.
        amp <- strength*(.45+.55*smooth(flash,.49,.74))*(.58+.42*cos(phase))
        add(span*flash,stereo(.182*amp*glint(size,phase),.882*sin(angle)))
    }
    air+mix(voices)
}
