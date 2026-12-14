#include "edit.hpp"
void projection(int n){
 if(n<0){poster(-n);return;}
 int i=upper_bound(cuts,cuts+acts+1,n)-cuts-1;
 require(i>=0&&i<acts,"timeline");
 double t=(n-speech[i])/24.;
 int f=n-cuts[i];
 bg(ink);
 screen(i,t,f);
}
int main(int argc,char**argv){
 if(argc==2&&Str(argv[1])=="--measure"){
  type();Pix page(1920,1080);c=cairo_create(page.p);
  cairo_font_options_t* options=cairo_font_options_create();
  cairo_font_options_set_hint_style(options,CAIRO_HINT_STYLE_NONE);
  cairo_font_options_set_hint_metrics(options,CAIRO_HINT_METRICS_OFF);
  cairo_set_font_options(c,options);Charts::measurements();
  cairo_font_options_destroy(options);cairo_destroy(c);return 0;
 }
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
