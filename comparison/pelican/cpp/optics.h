#pragma once
// Spatially varying focus on the coast, with edge protection for the rider.
void focus(vector<V>&pixels){
 float px=cam.h/1080.f;
 if(px<.41f)return;
 int w=cam.w,h=cam.h;
 float far=cam.dist+2.49f;
 int width=std::max(1,(int)std::ceil(px*2.058f));
 float kernel[31];width=std::min(29,width);
 for(int i=0;i<=width;++i)kernel[i]=std::exp(-.49f*i*i/(.799f*px*px));
 vector<V> tmp(w*(width+1));
 for(int y=0;y<h;++y){
  int start=y*w;
  V* line=tmp.data();
  for(int i=0;i<w;++i){
   int id=i+start;V sum=pixels[id];float weight=1;
   if(buf.data[id].z>far){
    for(int j=max(-i,-width);j<=min(w-1-i,width);++j)if(j&&buf.data[id+j].z>far){
     float k=kernel[abs(j)];
     sum+=pixels[id+j]*k;
     weight+=k;
    }
   }
   line[i]=sum/weight;
  }
  std::copy(line,line+w,pixels.begin()+start);
 }
 for(int y=0;y<h;++y){
  V* line=tmp.data()+y%(width+1)*w;
  for(int i=0;i<w;++i){
   int id=y*w+i;
   V sum=pixels[id];float weight=1;
   if(buf.data[id].z>far){
    for(int j=max(-y,-width);j<=min(h-1-y,width);++j)if(j&&buf.data[id+j*w].z>far){
     float k=kernel[abs(j)];
     sum+=pixels[id+j*w]*k;
     weight+=k;
    }
   }
   line[i]=sum/weight;
  }
  if(y>=width){
   V* out=tmp.data()+(y-width)%(width+1)*w;
   std::copy(out,out+w,pixels.begin()+(y-width)*w);
  }
 }
 for(int y=max(0,h-width);y<h;++y){
  V* out=tmp.data()+y%(width+1)*w;
  std::copy(out,out+w,pixels.begin()+y*w);
 }
}
// Each stainless spoke has a finite exposure along its circular arc. Wheel centres
// and normals are shared with the hubs, nipples, tyres and mudguards.
void spin(vector<V>&pixels){
 for(auto &s:cycle::wires){
  for(int k=-7;k<=7;++k){
   float exposure=k==0?.379f:.059f*(1-.052f*abs(k));
   float t=k*.00294f;
   auto project=[&](V p){
    V d=p-s.p;
    V turn=d*cos(t)+cross(s.axis,d)*sin(t)+s.axis*dot(s.axis,d)*(1-cos(t));
    return cam.project(s.p+turn);
   };
   V a=project(s.root),b=project(s.end),d=b-a;
   bool swap=abs(d.x)<abs(d.y);
   if(swap){std::swap(a.x,a.y);std::swap(b.x,b.y);std::swap(d.x,d.y);}
   if(a.x>b.x){std::swap(a,b);d=-d;}
   float z=(a.z+b.z)*.5f;
   float r=.00163f*cam.lens/z*sqrt(1+sq(d.y/d.x));
   int w=swap?cam.h:cam.w,h=swap?cam.w:cam.h;
   float highlight=.5f+.5f*cos(7.32f*d.y/d.x+.19f);
   V color=mix(V(38,47,62),V(148,158,170),pow4(highlight)*.674f);
   for(int i=max(0,(int)a.x);i<=min(w-1,(int)b.x);++i){
    float f=(i+.5f-a.x)/d.x;
    float y=a.y+f*d.y;
    for(int j=max(0,(int)(y-r));j<=min(h-1,(int)(y+r));++j){
     int id=swap?i*cam.w+j:i+j*cam.w;
     if(buf.data[id].z<a.z+f*d.z)continue;
     float blend=sat(min(y+r,j+1.f)-max(y-r,float(j)));
     pixels[id]=mix(pixels[id],color,exposure*blend);
    }
   }
  }
 }
}
struct Glare{
 int w,h,step;
 vector<V> sum;
 void bake(const vector<V>&p){
  step=max(2,cam.h/147);
  w=(cam.w+step-1)/step;h=(cam.h+step-1)/step;
  sum.assign(w*h,{});
  for(int y=0;y<cam.h;++y)for(int x=0;x<cam.w;++x){
   V c=p[y*cam.w+x];
   float hi=sstep(184,251,.272f*c.x+.632f*c.y+.096f*c.z);
   sum[(y/step)*w+x/step]+=c*(hi/(step*step));
  }
  vector<V> tmp(w*h);
  for(int pass=0;pass<2;++pass){
   for(int y=0;y<h;++y)for(int x=0;x<w;++x){
    V C;float weight=0;
    for(int i=-8;i<=8;++i){
     int j=pass?x:min(w-1,max(0,x+i));
     int k=pass?min(h-1,max(0,y+i)):y;
     float q=std::exp(-.053f*i*i);weight+=q;
     C+=sum[k*w+j]*q;
    }
    tmp[y*w+x]=C/weight;
   }
   std::swap(tmp,sum);
  }
 }
 V resolve(int x,int y,V color){
  float ux=max(0.f,(x+.5f)/step-.5f),uy=max(0.f,(y+.5f)/step-.5f);
  int a=(int)ux,b=(int)uy;
  V bloom=mix(mix(sum[b*w+a],sum[b*w+min(a+1,w-1)],ux-a),
   mix(sum[min(b+1,h-1)*w+a],sum[min(b+1,h-1)*w+min(a+1,w-1)],ux-a),uy-b);
  float sx=(x+.5f)/cam.w-.5f,sy=(y+.5f)/cam.h-.5f;
  float vignette=1-.421f*sq(sx*sx+sy*sy);
  float lum=dot(color,V(.26f,.622f,.118f));
  V c=(color-V(91,94,98))*V(1.062f,1.053f,1.039f)+V(91,92,99);
  c+=bloom*V(.185f,.157f,.131f)*(1-.74f*sstep(137,243,lum));
  float sunX=(x+.5f-.5f*cam.w)/cam.lens-sea::azSun;
  float sunY=(.5f*cam.h-y-.5f)/cam.lens+cam.fw.y-.076f;
  float sunGlow=1/(1+96*(sunX*sunX+sunY*sunY));
  c+=V(28,16,5)*sunGlow;
  c*=vignette;
  c+=V(1,1,1)*(.53f+randc(x+8597*y)*1.41f);
  return c;
 }
};
