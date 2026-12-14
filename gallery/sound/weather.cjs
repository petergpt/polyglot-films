'use strict';
const {hz,tau,step,rand,rng,noise,smooth,ramp,bell,edge,draw,band,air,rush,grain,tone,choir,chime,drop,drops}=require('./sea.cjs');
const {sin,cos,exp,sqrt,tanh,abs,min,max,pow,PI}=Math;

// Diffuse, countless impacts and individual large drops on the nearest leaves.
function rain(at,d,g,close=false){
 const height=close?9500:6550;
 air(at,d,280,height,g*.74,1.4,1.9,0,.94,.13);
 air(at-.1,d+.2,88,1210,g*.52,.84,1.4,0,.78,.18);
 for(let i=0;i<d*(close?187:85);i++){
  const t=rng(0,d),r=rand(),x=noise()*.96,near=pow(rand(),8);
  const v=g*(.018+.41*near)*edge(t,d,1.3,1.8);
  const f=780+4000*r;
  grain(at+t,.015+r*.046,265+950*r,f*1.7,v,x,.14,.00032);
  if(near>.48)drop(at+t+.00065,f*.60,v*1.33,x,.37,.12);
 }
}
function bolt(at,g,p){
 for(let i=0;i<9;i++){
  const d=rand()*.116,f=rand()*1200;
  grain(at+d,.029+rand()*.07,200+f,10200-f,g*.21,p+noise()*.13,.6,.0006)
 }
 grain(at,.265,46,430,g*.71,p,.58);
 grain(at+.075,.41,42,189,g*.69,-.4*p,.51);
 grain(at+.17,.34,80,670,g*.22,p+.09,.77);
 for(let j=0;j<3;j++){
  const t=at+.043+j*.211,k=g*(1.12-.32*j);
  air(t,2.57-j*.21,28,116,k*.62,.012+.06*j,2,p*.15,.57,.63,.59);
  air(t+.011,1.27,80,342,k*.19,.052,.8,p*.75,.49,.40,.58)
 }
}
function motor(at,d,g,bike){
 const route=bike?((t,u)=>.29*sin(tau*(u-.32))):((t,u)=>.28-.99*ramp(.5,.8,u));
 const rough=band(23,403);
 let ph=0,k=0;
 draw(at,d,g,route,(t,u)=>{
  const shift=ramp(.50,.574,u);
  const rev=bike?56+52*ramp(.07,.53,u)-39*shift+49*ramp(.56,.91,u):48+14*sin(2.41*u)-13*ramp(.55,.77,u);
  ph+=step*rev*(1+.004*sin(82*t)+.0012*noise());
  k+=.41*(rough()-k);
  let bank=bike?(1-.38*bell((u-.535)/.04)):(.19+1.05*bell((u-.642)/.176));
  const voice=.44*sin(ph)+.66*sin(2*ph+.3)+.33*sin(3*ph+.1*sin(ph))+.18*sin(ph*5.004)+.11*sin(8*ph)+.04*sin(13*ph+.18);
  const pipe=voice*(bike?.88:.5)+k*(.13+.11*cos(4*ph));
  return edge(t,d,.28,bike?.43:.27)*tanh(pipe*1.43)*bank
 },.27);
 if(!bike)return;
 for(const u of [.14,.382,.569,.81]){
  const j=u*(d-.16);
  rush(at+j,.42,g*.39,(t,b)=>-.85+1.57*b,.24,3636);
 }
 grain(at+d*.527,.138,216,3200,g*.19,-.15);
 grain(at+d*.526,.13,73,285,g*.32,-.14)
}
function croak(at,d,p,g,f){
 // The throat inflates in silence before each little group of reed pulses.
 const grit=band(310,1800);
 let ph=0,q=0,cycle=0;
 draw(at,d,g,p,(t,u)=>{
  const a=bell((u-.34)/.095),b=bell((u-.62)/.129);
  const form=ramp(.13,.34,u)-.83*ramp(.34,.735,u);
  ph+=step*(f+form*158+9*sin(t*63)+10*noise());
  cycle+=step*(18+13*form+4*sin(t*15));
  q+=step*(792+form*642+63*sin(t*27));
  const pulse=pow(.5+.5*sin(cycle),1.76);
  return (.81*a+b)*(.075+.92*pulse)*(.39*sin(ph)+.41*sin(ph*2+.39*sin(q))+.27*sin(ph*3+.84*sin(q*.5))+.39*sin(q+.68*sin(ph))+.24*grit())
 },.54)
}
function bubbleColumn(at,d,pan,intensity){
 const f=rng(208,385);
 for(let i=0;i<165;i++){
  const u=rand(),g=intensity*bell((u-.43)/.27)*(.22+.78*rand()**6);
  drop(at+d*u, f*rng(.72,2.81)*(.85+.57*u),g,pan+noise()*.23,.27,rng(.12,.6))
 }
}
function front(){
 // Circular storm. Rising wind tips over into the slow mechanism of the clock.
 choir(-.8,9.65,[46.25,92.5,139.05,219.87],.070);
 air(-.65,7.35,32,193,.073,1.15,3.14,0,.68,.44,.45);
 air(.19,5.13,96,615,.084,3.92,1.45,t=>.4*sin(3.03*t),.52,.36);
 air(1.04,3.68,300,2130,.032,2.83,.84,t=>.65*sin(4.37*t),.67,.32);
 for(let n=0;n<5;n++)rush(.78+n*.684,1.13,.026+.007*n,(t,u)=>.86*cos(PI*u+n*PI),.47,1090,.43);
 rush(3.76,.91,.107,(t,u)=>1.54*u-.77,.45,3436,.65);
 grain(4.508,1.61,26,122,.133,.11,.68);
 rain(4.09,13.94,.0267);
 for(let j=0;j<7;j++){
  const at=4.754+.5*j,p=(j%2?-.12:.13);
  grain(at,.056,780,4320,.039,p,.48);
  grain(at+.017,.094,162,1395,.032,-p,.54);
  tone(at,.15,741+(j%2)*195,.024,p,.001,.128,.58)
 }
 chime(8.224,185.0,.139,.23);
 bolt(8.50,.157,-.36);
 rush(8.18,.49,.042,-.22,.45,8452);
 bolt(9.286,.206,.52);
 grain(9.64,.42,71,732,.056,-.33,.39);
 // Wet roads. Wet tyres do most of the work from here.
 motor(10.26,3.5,.112,true);
 air(10.5,3.4,440,5342,.055,.36,.63,0,.8,.25);
 motor(13.39,4.63,.126,false);
 rush(15.37,2.18,.084,(t,u)=>.3-.91*u,.61,8407);
 air(15.81,1.93,354,6745,.071,.32,1.36,-.38,.76,.22);
 drops(16.01,1.93,542,.031,396,3850,-.42,.21);
 // The spray resolves into rain on leaves and then two short calls.
 rain(16.91,8.37,.037,true);
 air(17.1,8.8,200,1170,.017,.64,4.0,.09,.65,.36);
 for(const [start,p] of [[17.68,-.32],[18.04,.23],[18.56,-.11],[19.21,.17],[20.79,.57],[22.10,-.69],[23.25,.64],[24.7,-.20]]){
  const v=ramp(24.7,22.6,start);
  grain(start,.064,1372,8440,.038*v,p,.18);
  drop(start+.001,961+rand()*900,.066*v,p,.31);
  drops(start,.129,17,.018*v,1422,5200,p,.16)
 }
 croak(19.74,1.46,.08,.157,216);
 croak(21.99,1.245,.14,.164,234);
 // Raindrop lens. Below the splash all of the airborne hiss vanishes.
 choir(22.41,6.22,[138.59,277.18,415.3,659.25],.030,-.08);
 for(const [t,f,p] of [[23.6,830.6,-.3],[24.52,1108.73,.26],[25.13,1318.51,.17],[26.73,554.37,.02]]){
  tone(t,2.1,f,.017,p,.029,1.79,.72,.001);
  tone(t+.008,2.1,1.0024*f,.009,-p,.2,1.92,.64,.001)
 }
 rush(27.16,.91,.029,0,.52,1534);
 const hit=27.958;
 drop(hit+.005,221,.24,0,.57,.21);
 drop(hit+.016,459,.129,.1,.51,.28);
 drop(hit+.158,311,.089,-.08,.44,.32);
 grain(hit+.011,.309,107,2197,.038,.09,.34);
 air(hit+.104,.779,230,4931,.035,.132,.59,0,.88,.14,.22);
 drops(hit+.071,1.21,351,.035,595,3962,-.07,.29,u=>ramp(0,.2,u)*exp(-2.61*u));
 grain(28.61,.21,76,483,.074,.18,.39);
 drop(28.696,341,.103,.17,.38);
 bubbleColumn(29.14,1.47,.23,.046);
 rush(29.58,1.38,.067,0,.8,820,.49)
}
module.exports={front,bubbleColumn}
