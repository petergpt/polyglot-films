#pragma once
#include "riders.hpp"
// A poster made from three different rides on their splash frames.
void poster(int variant){
 bg(por);
 {
  const Str k[]={"rust","arm64","three"};int n[]={77,79,88};
  for(int i=0;i<3;i++){
    Save it;double x=(i-1)*644;
    cairo_move_to(c,i==0?0:698+x,0);cairo_line_to(c,i==2?1920:1333+x,0);cairo_line_to(c,i==2?1920:1223+x,1080);cairo_line_to(c,i==0?0:588+x,1080);cairo_close_path(c);cairo_clip(c);
    crop(k[i],n[i],{565+x,0,802,1080},1.001,i==1?.629:i==2?.625:.638,.46);
  }
  scrim(1080,615,.98,0x180F0A);
  scrim(1010,334,.44,0x180F0A);
  floatTitle("Twenty-Five Ways",960,885,177,1,.5,serif);
  label("6 PROMPTS      /      150 FILMS      /      600 BLIND SCORES",960,965,38,lemon,.5);

 }
}
