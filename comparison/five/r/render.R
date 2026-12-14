args <- as.integer(commandArgs(trailingOnly=TRUE))
stopifnot(length(args)==6, all(is.finite(args)), args[1] %in% 1:5, args[2]>0, args[3]>0, args[4]>=0, args[5]>=0, args[6]>0, args[4]+args[5]<=args[6])
width <- args[2]; height <- args[3]; id <- args[1]; total <- args[6]
dyn.load(".work/canvas.so")
invisible(.Call("cvinit",width,height,1920,1080))
source("draw.R",local=TRUE)
set.seed(258+id)
source(c("courser.R","monsoon.R","wing.R","offshore.R","rose.R")[id],local=TRUE)
for (f in args[4]+seq_len(args[5])-1L) {
  set.seed(6849+id)
  canvas(0, TRUE)
  paint(6*f/total)
  invisible(.Call("cvwrite",0L))
}
