#include "handoff.hpp"
#include "compiler.hpp"
#include "database.hpp"
#include "cover.hpp"
#ifdef ACTS
#include "findings.hpp"
#endif
void projection(int n){
 if(n<0){poster(-n);return;}
 int i=upper_bound(cuts,cuts+acts+1,n)-cuts-1;
 require(i>=0&&i<acts,"timeline");
 double t=(n-speech[i])/24.;
 int f=n-cuts[i];
 bg(ink);
 switch(i+1){
  case 1:opening(t,f);break;
  case 6:database(t,f);break;
  case 7:handover(t,f);break;
  case 8:compiler(t,f);break;
  case 9:borrowed(t,f);break;
  case 10:web(t,f);break;
  case 11:water(t,f);break;
  case 2:price(t,f);break;
#ifdef ACTS
  case 3:speed(t,f);break;
  case 4:sixScenes(t,f);break;
  case 5:results(t,f);break;
  case 12:returnHome(t,f);break;
#endif
  default:throw runtime_error("missing section");
 }
}
int main(int argc,char**argv){
 if(argc<4)return 1;
 type();
 const int w=atoi(argv[1]),h=w*9/16;
 require(w>=480&&w<=3840&&w%16==0,"size");
 preset=w<=1280?1:0;
 device=w/1920.;
 int from=atoi(argv[2]),cnt=atoi(argv[3]),step=argc>4?atoi(argv[4]):1;
 Pix raster(w,h);
 c=cairo_create(raster.p);
 cairo_set_antialias(c,CAIRO_ANTIALIAS_BEST);cairo_scale(c,device,device);
 cairo_font_options_t* opts=cairo_font_options_create();
 cairo_font_options_set_hint_style(opts,CAIRO_HINT_STYLE_NONE);cairo_font_options_set_hint_metrics(opts,CAIRO_HINT_METRICS_OFF);
 cairo_font_options_set_antialias(opts,CAIRO_ANTIALIAS_GRAY);cairo_set_font_options(c,opts);cairo_font_options_destroy(opts);
 try{
 for(int j=0;j<cnt;++j){
   Save state;
   showFrame=from+j*step;
   projection(showFrame);
   require(cairo_status(c)==CAIRO_STATUS_SUCCESS,"drawing error");
   cairo_surface_flush(raster.p);
   if(fwrite(raster.buf.data(),4,w*h,stdout)!=size_t(w*h))return 4;
  }
 }catch(exception&e){cerr<<showFrame<<"  "<<e.what()<<"\n";return 3;}
 cairo_destroy(c);return 0;
}
