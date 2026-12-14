# Reusable numeric primitives for the scores. The lattice is deterministic.
noise2 <- local({
    set.seed(941)
    table <- runif(256*256,-1,1)
    function(x,y){
        a <- floor(x); b <- floor(y)
        p <- x-a; q <- y-b; p <- p*p*(3-2*p); q <- q*q*(3-2*q)
        x0 <- a%%256; x1 <- (a+1)%%256
        y0 <- 1+256*(b%%256); y1 <- 1+256*((b+1)%%256)
        (table[x0+y0]*(1-p)+table[x1+y0]*p)*(1-q)+(table[x0+y1]*(1-p)+table[x1+y1]*p)*q
    }
})
noise1 <- local({
    set.seed(473); texture <- runif(65536,-1,1)
    function(x) {
        j <- floor(x); u <- x-j; u <- u*u*(3-2*u)
        texture[1+j%%65536]*(1-u)+texture[1+(j+1)%%65536]*u
    }
})
terrain <- function(x,freq,phase,order=9,atten=.52) {
    result <- 0
    for(j in 0:(order-1L))result <- result+atten^j*noise1(2.053^j*x*freq+phase+j*213)
    result
}
# Interleave matching vertices in a collection of independent segments.
pair <- function(a,b) {
    i <- as.vector(rbind(seq_len(NROW(a)),seq_len(NROW(a))+NROW(a)))
    if(is.matrix(a))rbind(a,b)[i,,drop=FALSE] else c(a,b)[i]
}
segments3 <- function(a,b,r,color,mat=flat,pixel=FALSE,blend=0) {
    if(is.matrix(color)&&nrow(color)==nrow(a))color <- pair(color,color)
    if(length(r)==nrow(a))r <- pair(r,r)
    lines3(pair(a,b),r,color,2L,mat,pixel,blend)
}
# T copies of a triangle index pattern for vertically stacked point arrays.
copies <- function(n,pattern) as.vector(outer((pattern-1)*n,seq_len(n),"+"))
camxyz <- function(cam,p) place(cam,p[,1],p[,2],p[,3])
# Recycle scalar x, y or distance over whole fields.
place <- function(cam,x,y,dist) {
    px <- x/cam$fl*dist; py <- y/cam$fl*dist
    V(cam$eye[1]+cam$x[1]*px+cam$y[1]*py-cam$z[1]*dist,
      cam$eye[2]+cam$x[2]*px+cam$y[2]*py-cam$z[2]*dist,
      cam$eye[3]+cam$x[3]*px+cam$y[3]*py-cam$z[3]*dist)
}
