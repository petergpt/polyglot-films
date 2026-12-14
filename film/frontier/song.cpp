// Nine measures, one for each stop. Every sound is generated in this translation unit.
#include "instruments.hpp"
int main(int argc,char**argv){
  const double gain=amp(argc>1?atof(argv[1]):0);
  constexpr double beat=2.5/4.;
  // i, mode, open fifth, third, top, turn
  int harmony[9][6]={{38,0,57,66,69,76},{37,1,56,64,71,73},{35,1,54,62,69,74},
    {33,2,52,62,69,71},{31,3,50,59,66,71},{35,1,54,62,69,74},
    {40,1,59,67,71,78},{33,2,52,62,71,73},{38,0,57,66,69,74}};
  for(int i=0;i<9;i++){
    auto a=harmony[i];double t=i*2.5;
    wash(t-.04,i==8?2.46:3.12,-22.5,a[0]+12,a[1]);
    stringTone(t,a[0],-16.2,2.12,.04,.989);
    bead(t+.01,a[0],-23,0,2.72,.001,.17);
    bead(t+.008,a[0]+12,-21,.0,2.08,.001,.19);
    stringTone(t+.026,a[2],-18,1.32,-.27,.991);
    if(i&&i!=3&&i!=5)brush(t-.206,.417,-30-2.0*(i%2),-.48,.48,1450+135*(i%5));
    if(i<8){
      impact(t,-22,.0,88);
      impact(t+beat*2.50,-30,.13,134);
      stringTone(t+beat*.52,a[3],-18.7,1.21,.34,.994);
      stringTone(t+beat*1.48,a[4],-18.65,1.36,-.26,.993);
      stringTone(t+beat*2,a[2],-16,.94,-.17,.993);
      stringTone(t+beat*2.52,a[3],-18.9,1.35,.26,.993);
      if(i%3!=1)stringTone(t+beat*3.5,a[2]+12,-21.8,.72,-.3,.992);
      for(int j=0;j<4;j++){
        brush(t+(j+.51)*beat-.035,.101,-37+2.2*(j%2),.12,.4,3460);
        if(j%2)brush(t+j*beat-.05,.175,-31,-.27,-.19,1670);
      }
    }
    auto key=[&](double start,int note,double vol,double len){
       double p=.236*cos(i*2+start*2);
       bead(t+beat*start,note,vol,p,len,.001,.124);
       bead(t+beat*start+.174,note,vol-17,-p,len*.73,.001,.09);
    };
    switch(i){
      case 0: key(.04,69,-21,1.23);key(1,74,-22,1.34);key(2.5,76,-23,1.67);break;
      case 1: key(.02,76,-22,1.66);key(1.5,71,-22,1.35);break;
      case 2: key(.03,74,-22,1.6);key(2,69,-23,1.55);key(3.5,66,-25,1.4);break;
      case 3: key(.02,64,-22,1.8);key(3,69,-24,1.34);break;
      case 4: key(.03,71,-21,1.35);key(1,74,-23,1.66);key(2.5,78,-23,1.5);break;
      case 5: key(.02,78,-22,1.56);key(1.5,74,-22,1.5);key(3,71,-24,1.35);break;
      case 6: key(.02,67,-22,1.38);key(1,71,-23,1.44);key(2.5,76,-23,1.36);break;
      case 7: key(.02,76,-22,1.67);key(1.52,73,-22,1.43);key(3,69,-22,1.27);break;
      case 8:
        stringTone(t+.103,66,-17,1.9,.16,.996);
        key(.031,74,-21,2.19);key(.5,69,-24,2.32);key(.99,78,-26,1.99);break;
    }
  }
  for(int i=0;i<duration;i++){
    for(int s=0;s<2;s++){
      double v=gain*ease(0,220,i)*ease(duration-1,duration-25330,i)*(fx[i][s]+score[i][s]);
      v=v*.972/(pow(1.+pow(v/.917,6),1./6));
      int16_t a=int16_t(round(32767*v));fwrite(&a,2,1,stdout);
    }
  }
}
