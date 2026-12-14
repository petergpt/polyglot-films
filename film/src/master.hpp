void speak(int i){
 string path="build/voice"+to_string(i)+".raw";
 ifstream f(path,ios::binary|ios::ate);
 if(!f)throw runtime_error(path);
 int len=int(f.tellg())/2;f.seekg(0); if(len!=samples[i])throw runtime_error(path);
 vector<int16_t> w(len);
 f.read((char*)w.data(),len*2);
 double ss=0;int count=0;
 for(int p=0;p+240<len;p+=240){
  double power=0;for(int u=0;u<240;u++)power+=double(w[p+u])*w[p+u];power/=240.;
  if(power>280.*280.){ss+=power;count++;}
 }
 double gain=.133/sqrt(ss/count);
 double prev=0,dc=0,env=0;
 int anchor=speech[i]*2000;
 if(anchor+2*len>cuts[i+1]*2000)throw runtime_error("overlapping narration");
 double half[24],norm=0;
 for(int a=0;a<24;a++){
  double z=(a-11.5)*M_PI;
  half[a]=sin(z)/z*(.5+.5*cos(z/12));
  norm+=half[a];
 }
 for(int n=0;n<2*len;n++){
   int p=n>>1;
   double q=w[p];
   if(n&1){
    q=0;
    for(int j=0;j<24;j++)q+=half[j]*w[clamp(p+j-11,0,len-1)];
    q/=norm;
   }
   q*=gain;
   double y=q-prev+.99165*dc;prev=q;dc=y;
   env+=((y*y)>env?.0031:.00021)*(y*y-env);
   y*=min(1.,pow(.034/(.00001+env),.19));
   voice[anchor+n]=y*ease(0,103,n)*ease(2*len-1,2*len-421,n);
 }
}
int main(int argc,char**argv){
 string mode=argc>1?argv[1]:"full";
 for(int j=0;j<acts;j++)if(samples[j])speak(j);
 cue();
 double peak=0,env=0;
 double scale=argc>2?atof(argv[2]):1.;
 for(int i=0;i<duration;i++){
  double t=double(i)/rate,fade=ease(duration/(double)rate-.02,duration/(double)rate-.9,t)*ease(0,.06,t),v=voice[i];
  env+=(abs(v)>env?.0035:.00018)*(abs(v)-env);
  double duck=1.-.38*ease(.015,.125,env);
  for(int k=0;k<2;k++){
    double music=score[i][k]*duck,effect=fx[i][k]*(.85+duck*.15),s=0;
    if(mode=="voice")s=v;else if(mode=="score")s=music;else if(mode=="effects")s=effect;else s=v+music+effect;
    double y=s*scale*fade;
    if(abs(y)>.60)y=copysign(.60+.15*tanh((abs(y)-.60)/.15),y);
    peak=max(peak,abs(y));
    int16_t result=int16_t(round(clamp(y,-1.,1.)*32766));
    fwrite(&result,2,1,stdout);
  }
 }
 cerr<<mode<<" peak "<<20*log10(peak)<<" dBFS"<<endl;
}
