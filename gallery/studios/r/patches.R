# Index the disconnected parametric patches u, v, sheet in a single draw.
topology <- function(nu,nv,count){
    k <- seq_len(nu*nv*count)
    du <- (k-1L)%%nu; dv <- ((k-1L)%/%nu)%%nv
    j <- k[du<nu-1 & dv<nv-1]
    list(index=as.integer(rbind(j,j+1L,j+nu,j+nu,j+1L,j+nu+1L)),
         right=k+as.integer(du<nu-1),left=k-as.integer(du>0),
         above=k+as.integer(dv<nv-1),below=k-as.integer(dv>0),
         u=du/(nu-1),v=dv/(nv-1),obj=(k-1L)%/%(nu*nv)+1L,
         n=length(k),nu=nu,nv=nv)
}
normalAt <- function(p,g) {
    # Opposite neighbours on the same patch give the tangent plane.
    du <- p[g$right,]-p[g$left,]
    j <- seq_len(g$n)
    dv <- p[j+(g$above-j)*g$nu,]-p[j+(g$below-j)*g$nu,]
    unit(cross(du,dv))
}
patches <- function(g,p,col,mat=flat,smooth=TRUE) {
    triangles(p,g$index,col,mat,if(smooth)normalAt(p,g) else NULL)
}
