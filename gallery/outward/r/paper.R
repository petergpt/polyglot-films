# Every paper surface is meshed in a common unbent coordinate system.
# Moving the fibres with the folds keeps their detail fixed to the sheet.
paper <- material(list(lamp(c(-.64,.76,.92),"#fff0c8",1.39,31,.12),
                       lamp(c(1,.05,.38),"#e1ebff",.48,57,.17),
                       lamp(c(-.22,-.81,-.61),"#7493ff",1.33,27,.26)),
                  c(.141,.114,.204),.04,1,.33,1,.23,"#d2f8ff",3)
lacquer <- material(list(lamp(c(-.61,.78,.92),"#ffe6a5",1.82,32,4.16),
                         lamp(c(.71,-.31,.33),"#ff9d85",1.64,33,1.84),
                         lamp(c(-.11,-.38,.63),"#ff726a",.66,92,.68)),
                    c(.235,.021,.022),.22,1,.97,.95,.13,"#ff8563",4)
ivory <- C("#ffeaca");beige <- C("#c9ac93")
# A small printed sheet with long and short fibres, in paper coordinates.
# A second exposure averaged over the texture footprint avoids broken stripes
# on the distant folded pieces.
pulp <- local({
    set.seed(281)
    n <- if(H>1200)1280L else if(H>480)1024L else 640L
    x <- rep(seq(-.9,.9,length.out=n),n)
    y <- rep(seq(-.5,.5,length.out=n),each=n)
    a <- abs(x); b <- abs(y)
    end <- b>.435
    mark <- (.895-a<.061 & b<.429) | (end & a<.861)
    across <- ifelse(end,((x+.864)+(b-.467)*sign(y)*.69)*14/1.728,
                           ((y+.421)-(a-.863)*sign(x)*.67)*7/.842)
    ink <- mark & abs(frac(across)-.5)<.267
    stripe <- (floor(across)+as.integer(ifelse(end,y<0,x>0)))%%2
    raw <- 1+.091*rnorm(n*n)+.049*noise2(x*72,y*79)+.056*noise2(184*x,372*y)
    fibre <- sample.int(n*n-4L,n*n/28)
    val <- runif(length(fibre),.52,1.36)
    for(i in 0:4)raw[fibre+i] <- raw[fibre+i]*(.25+.75*val)
    r <- sqrt((x-.016)^2+(y+.073)^2)
    raw <- raw*(1-.82*smooth(r,.177,.114))*(1-.27*smooth(r,.197,.136))
    rgb <- V(raw,raw,raw)
    rgb[ink,] <- mix(c(1.08,.019,.032),c(.021,.145,1.71),stripe[ink])*raw[ink]
    far <- rgb
    levels <- list(as.double(t(rgb)))
    while(n>81){
        q <- seq(1,n,by=2); k <- as.vector(outer(q,n*(q-1),"+"))
        far <- .25*(far[k,]+far[k+1,]+far[k+n,]+far[k+n+1,]); n <- n/2
        levels[[length(levels)+1]] <- as.double(t(far))
    }
    levels
})
# Disconnected grids can share one batch and one normal calculation.
combine <- function(sheets){
    start <- 0L
    for(i in seq_along(sheets)){
        sheets[[i]]$index <- sheets[[i]]$index+start
        start <- start+nrow(sheets[[i]]$v)
    }
    list(v=do.call(rbind,lapply(sheets,"[[","v")),c=do.call(rbind,lapply(sheets,"[[","c")),
         index=as.integer(unlist(lapply(sheets,"[[","index"))))
}
sheet <- function(g,p,col){
    if(!is.matrix(col)) col <- dye(col,rep(1,g$n))
    list(v=p,c=col,index=g$index)
}
model <- function(hero=TRUE) {
    # The side gussets lie below the folded front and the closing triangle.
    g <- if(hero)topology(121,85,1L) else topology(20,9,1L)
    x <- (g$u-.5)*1.8;y <- g$v-.5
    ridge <- -.134+.704*abs(x)
    seam <- .105-.673*abs(x)
    under <- (1-.608*bell(y,ridge-.019,.057)-.35*bell(y,seam+.003,.023))
    body <- sheet(g,V(x,y,-.016*abs(y)),mix(C("#d5b985"),ivory,.378+.54*g$v)*under)
    q <- -.497+g$v*(seam+.497)
    shadow <- 1-.58*bell(q,ridge-.027,.059)
    front <- sheet(g,V(x,q,.013+.009*g$v),mix(beige,ivory,.72-.48*g$v)*shadow)
    k <- ridge+g$v*(.5-ridge)
    wrinkle <- .016*bell(k,ridge+.021,.042)
    shade <- 1+.11*bell(k,ridge+.032,.053)
    flap <- sheet(g,V(x,k,.043+.012*(1-g$v)+wrinkle),mix(ivory,C("#fff7de"),.32+.58*g$v)*shade)
    # Very narrow returns for the paper thickness.
    g2 <- topology(if(hero)45 else 11,2,2)
    wall <- sheet(g2,V((g2$u-.5)*1.8,g2$obj-1.5,-.012+g2$v*ifelse(g2$obj==1,.026,.055)),beige*.69)
    # Gently scalloped wax, moulded rim and dark contact shadow.
    wax <- function(high){
        q <- if(high)topology(81,33,1) else topology(24,8,1)
        a <- q$u*tau;r <- q$v
        b <- .135*r+(.0038*sin(7*a+.12)+.0042*cos(4*a-.03)+.0014*sin(13*a))*r^4
        u <- b*cos(a);v <- b*sin(a)-.056
        relief <- .022*bell(r,.815,.089)+.006*bell(r,.67,.043)+.0018*sin(5*a)*r^5
        height <- .077+relief+.023*(1-r*r)-.011*smooth(r,.938,1)
        tint <- mix(C("#8d0312"),C("#fa1c16"),sat(.51-.45*r+.61*bell(r,.81,.09)+.08*sin(a*3)*r^2))
        body <- sheet(q,V(u,v,height),tint)
        body$g <- q
        body
    }
    # Thin cream paper edges and shadows trace the four diagonal seams.
    n <- if(hero)31 else 9
    side <- rep(c(-1,1,-1,1),each=n)
    upper <- rep(c(TRUE,FALSE),each=2*n)
    s <- rep(seq(0,1,length.out=n),4)
    rim <- V(s*side*.898,ifelse(upper,-.134+s*.632,.105-s*.604),ifelse(upper,.071,.028))
    list(paper=combine(list(body,front,flap,wall)),
         seal=wax(hero),rim=rim,n=n)
}
lead <- model()
copiesModel <- model(FALSE)
# A flexible sheet. Curvature moves from the leading edge into the tips.
# Its two sides lag the rigid wax button, which follows the main arc.
transform <- function(p,i,flight){
    phase <- flight$beat[i]
    x <- p[,1]; y <- p[,2]; z <- p[,3]
    spread <- x^2
    wing <- sin(phase-1.29*abs(x)+.78*y)
    twist <- sin(phase*.56+.68*x)
    bow <- .293*wing+.146
    dx <- x*(1-.139*bow^2*spread)
    dy <- y+spread*(.127*wing+.061*twist)+.023*x*twist
    dz <- z+spread*bow-.053*y^2+.096*x*y*twist+.023*y*sin(phase+4*x)
    local <- V(dx,dy,dz)*flight$size[i]
    p <- RZ(RY(RX(local,flight$pitch[i]),flight$yaw[i]),flight$roll[i])
    p+flight$pos[i,,drop=FALSE]
}
cards <- function(m,f,hero=FALSE){
    n <- length(f$size)
    surface <- function(b,mat){
        nv <- nrow(b$v)
        id <- rep(seq_len(n),each=nv)
        j <- rep(seq_len(nv),n)
        p <- transform(b$v[j,],id,f)
        index <- as.vector(outer(b$index,nv*(seq_len(n)-1),"+"))
        color <- b$c[j,]*f$light[id,,drop=FALSE]
        if(!is.null(b$g)){
            if(hero){
                normal <- normalAt(p,b$g)
                # The seam and centre of the turned mould share normals.
                first <- b$g$u==0
                last <- b$g$u==1
                seam <- unit(normal[first,]+normal[last,])
                normal[first,] <- normal[last,] <- seam
                center <- unit(colMeans(normal[b$g$v>0 & b$g$v<.1,]))
                weight <- smooth(b$g$v,0,.145)
                normal <- unit(normal*weight+dye(center,1-weight))
                triangles(p,index,color,mat,normal)
            }else triangles(p,index,color,mat)
        }else{
            uv <- cbind(.5+b$v[j,1]/1.8,.5+b$v[j,2])
            edge <- smooth(abs(b$v[j,1]),.33,.88)
            light <- .5+.5*sin(f$beat[id]+3.6*b$v[j,1]-1.6*b$v[j,2])
            tint <- mix(c(.77,.84,1.19),c(1.18,.94,.76),light)
            color <- color*(1+edge*(tint-1))
            # Match the smallest paper fibres to the screen footprint.
            level <- length(pulp)-as.integer(H>=640)-as.integer(H>=1500)
            if(hero){
                level <- length(pulp)
                width <- f$apparentWidth*H
                level <- 1L+as.integer(max(0,min(level-1,round(log2(sqrt(length(pulp[[1]])/3)/(width*1.42))))))
            }
            draw(3,p,color,indices=as.integer(index),mat=mat,
                 texture=pulp[[level]],uv=uv)
        }
    }
    surface(m$paper,paper)
    surface(m$seal,lacquer)
    if(hero){
        p <- transform(m$rim,rep(1,nrow(m$rim)),f)
        lines3(p,.00169*f$size,C("#fff1ca")*1.44,m$n)
    }
}
