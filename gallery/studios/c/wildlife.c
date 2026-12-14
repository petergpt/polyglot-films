#include "field.h"
int W,H,scene;
float T,px;
Pixel *film;
unsigned char *rgb;

void eye_shot(void);
void nectar_shot(void);
void parade_shot(void);

void nocturne_shot(void);
void hart_shot(void);
void garden_shot(void);
void selene_shot(void);
void monsoon_shot(void);
void caravan_shot(void);
void strike_shot(void);
void huddle_shot(void);
void dune_shot(void);
void panther_shot(void);
void duet_shot(void);
void sounding_shot(void);
static void frame(int id,float time){
 scene=id; T=time;
 switch(id){
  case 1: eye_shot(); break;
  case 2: nectar_shot(); break;
  case 3: parade_shot(); break;
  case 4: nocturne_shot(); break;
  case 5: hart_shot(); break;
  case 6: garden_shot(); break;
  case 7: selene_shot(); break;
  case 8: monsoon_shot(); break;
  case 9: caravan_shot(); break;
  case 10: strike_shot(); break;
  case 11: huddle_shot(); break;
  case 12: dune_shot(); break;
  case 13: panther_shot(); break;
  case 14: duet_shot(); break;
  case 15: sounding_shot(); break;
  default: fprintf(stderr,"Unknown shot %d\n",id); exit(2);
 }
}
int main(int argc,char **argv){
 if(argc!=7){fprintf(stderr,"usage: ./render ID WIDTH HEIGHT FIRST COUNT TOTAL\n");return 2;}
 int id=atoi(argv[1]);W=atoi(argv[2]);H=atoi(argv[3]);int first=atoi(argv[4]),count=atoi(argv[5]),total=atoi(argv[6]);
 if(W<1||H<1||W>16384||H>16384||count<0||first<0||total<=0||first+count>total)return 2;
 px=2.f/H;
 rgb=malloc((size_t)W*H*3);film=calloc((size_t)W*H,sizeof(Pixel));if(!rgb||!film)return 1;
 for(int i=first;i<first+count;i++){
  frame(id,(float)i/max(1,total-1));
  if(fwrite(rgb,3,(size_t)W*H,stdout)!=(size_t)W*H)return 1;
 }
 free(rgb);free(film);return 0;
}
