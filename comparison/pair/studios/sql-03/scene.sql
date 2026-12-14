-- CHITIN / DEW
-- All lengths below are in units of the 1920-wide image. The water and
-- the butterfly share coordinates. Nothing is read back from a renderer.
create macro satp(xx_) as least(1.,greatest(0.,xx_));
create macro easing(xx_) as (satp(xx_)*satp(xx_)*(3.-2.*satp(xx_)));
create macro rndp(ii_,jj_) as (((sin((ii_)*147.118+(jj_)*47.7714)*29342.2936)%1.+1.)%1.);
create macro n1p(xx_) as (round(xx_,1)::varchar);
create macro n2p(xx_) as (round(xx_,2)::varchar);
create macro n3p(xx_) as (round(xx_,3)::varchar);
create macro pointp(xx_,yy_) as (n1p(xx_) || ' ' || n1p(yy_));
create macro bytep(cc_) as lpad(hex(least(255,greatest(0,round(cc_)::int))),2,'0');
create macro tintp(rr_,gg_,bb_) as ('#'||bytep(rr_)||bytep(gg_)||bytep(bb_));

-- Surface waves travel in two directions. Both parked drops ride the
-- membrane, and the free drop's acceleration is measured relative to it.
create macro q1p(xx_,yy_,tt_) as ((xx_)*.00344+(yy_)*.00151-2.53*(tt_)+.25);
create macro q2p(xx_,yy_,tt_) as ((yy_)*.00473-(xx_)*.00214+1.72*(tt_)-.2);
create macro flexxp(xx_,yy_,tt_) as (18*sin(q1p(xx_,yy_,tt_))+8*cos(q2p(xx_,yy_,tt_))+7*cos(1.55*(tt_)));
create macro flexyp(xx_,yy_,tt_) as (-25*cos(q1p(xx_,yy_,tt_))+19*sin(q2p(xx_,yy_,tt_))+7*sin(1.91*(tt_)));
create macro rollxp(tt_) as (282+196*(tt_)+1.72*(tt_)*(tt_)+7.4*sin(4.77*(tt_))+36*easing(((tt_)-2)/.31)+49*easing(((tt_)-3.5)/.32));
create macro rollyp(xx_,tt_) as (249+.419*((xx_)-282)+27*sin(.0046*((xx_)-282))+5*sin(3.13*(tt_)));
create macro radp(rr_,ss_) as cbrt((rr_)^3+(ss_)^3);
create macro squishp() as .925;
create macro ca() as cos(.437);
create macro sa() as sin(.437);
create macro ringingp(dt_) as (easing(((dt_)-.097)/.104)*exp(-greatest(0.,(dt_)-.205)*4.45)*cos(((dt_)-.196)*26.3)*(1.-easing(((dt_)-1.)/.31)));
create macro capillaryp(dt_) as (easing(((dt_)-.146)/.118)*exp(-greatest(0.,(dt_)-.264)*5.05)*sin(((dt_)-.181)*32.3)*(1.-easing(((dt_)-.75)/.3)));
create macro powlens(d2_) as greatest(0.,2.17/sqrt(1.+3.7089*(d2_))-1.);
create macro axisxp(xx_,yy_) as (ca()*(xx_)+sa()*(yy_)/squishp());
create macro axisyp(xx_,yy_) as (ca()*(yy_)/squishp()-sa()*(xx_));
create macro screenxp(xx_,yy_) as (ca()*(xx_)-sa()*(yy_));
create macro screenyp(xx_,yy_) as (squishp()*(sa()*(xx_)+ca()*(yy_)));

create table mergers as
with events as (
 select * from (values (1,2.0::double,198.::double,98.::double),
                       (2,3.5::double,radp(198.,98.),122.::double)) k(eventid,tc,r0,r1)
), contact as (
 select *,rollxp(tc) mx,rollyp(mx,tc) my,
        mx+flexxp(mx,my,tc)+ca()*(r0+r1) px,
        my+flexyp(mx,my,tc)+squishp()*sa()*(r0+r1) py
 from events
)
select *,px-flexxp(px,py,tc) cx0,py-flexyp(px,py,tc) cy0 from contact;

-- A curved tessellation of the wing. Each scale has a persistent seed,
-- hinge, twist, number of lamellae, and an individual tooth profile.
create table follicles as
with grid as (
 select j::int j,i::int i,((j+37)*73+i+36)::int id,
   104*(i + (j%2)*.48 + .42*(rndp(j,2)-.5) + .26*(rndp(id,1)-.5)) u,
   102*j + 49*(rndp(id,2)-.5) + 22*sin(i*.81+j*.54) v
 from range(-15,16) jj(j),range(-17,18) ii(i)
), curved as (
 select *,
 960+.932*u-.35*v+64*sin(.0021*u+.001*v)+32*sin(.003*v) x0,
 540+.356*u+.837*v+74*sin(.00232*u-.00081*v)+33*sin(.0041*v+.00095*u) y0
 from grid
)
select *, (67.5 + 21*(rndp(id,3)-.5) + 6*cos(.0021*u+.001*v)) hw,
   (236+48*(rndp(id,4)-.5)) len, (15+floor(6*rndp(id,5)))::int nr,
   .40-.096*cos(.003*v)-.07*cos(.0021*u+.001*v)+.33*(rndp(id,6)-.5)+.09*sin(.01*u+.005*v) az,
   21*(rndp(id,7)-.5) bend,6.283*rndp(id,8) phase,
   25*(rndp(id,9)-.5) shear,
   .18*(rndp(id,10)-.5) bias,
   rndp(id,11) height0, rndp(id,12) sheen,
   j*10000 + floor(9900*rndp(id,13))::int sortkey
from curved
where x0 between -367 and 2160 and y0 between -161 and 1490;

-- One sample at every crest and one at every notch. A few scales have
-- an irregular, worn crown.
create table comb as
with teeth as (
 select id,nr,hw,len,bend,shear,phase,k,
 (k+.21*(rndp(id,k+34)-.5)*case when k in (0,nr*2) then 0 else 1 end)/nr-1 a
 from follicles,lateral range(0,nr*2+1) rk(k)
)
select *,
 -10*a*a - 12*a^8 + shear*a + 4.6*sin(10.8*a+phase)
 + 3.5*sin(17*a+1.34*phase) - (k%2)*(1.7+2.45*rndp(id,k+14))
 + 3.1*(rndp(id,k+139)-.5)
 - case when rndp(id,17)<.19 then 14*exp(-((a-rndp(id,18)*1.5+.75)^2)/.012) else 0 end crown
from teeth;

-- The longitudinal ribs and silhouette are made from the same curved
-- surface. Store just these parameters. Scale projection and lens
-- projection are both evaluated anew at every exposure.
create table barbs as
with samples as (
 select *,bv::int pt,bv/24. z from comb,range(0,25) bz(bv)
 where k%2=0 or bv=24
)
select id,k::int k,nr,pt,a,z,
 hw*a*(1.-.525*(1.-z)^2-.025*z^6) + bend*(1.-z)*(1.+2.2*z)
      + (1.8*sin(6.9*z+phase)+.43*sin(12*z+8*a+phase))*sin(3.14159*z)
      + .31*sin(29*z+2*k+phase)*sin(3.14159*z) lx,
 len*(z-1)+crown*z^3-10*a*a*z*(1-z) ly,
 case when k=0 then pt when pt=24 then 24+k when k=2*nr then 24+2*nr+24-pt end edgeix
from samples;

-- Spectral response, sampled in wavelength order. Internal points
-- between knots are linearly interpolated before the light is applied.
create table spectrum as
select p::double p, lead(p) over (order by p)::double pend,
       r,g,b,lead(r) over (order by p) dr,lead(g) over (order by p) dg,lead(b) over (order by p) db
from (values
 (-2.,49,26,112),(-.10,52,31,136),(.06,25,64,195),(.20,0,130,229),
 (.34,0,180,220),(.46,3,212,177),(.56,10,191,113),(.642,83,175,85),
 (.70,244,175,47),(.842,255,124,19),(.99,211,66,12),(1.16,255,195,49),(3.,239,158,49)
) s(p,r,g,b);

-- FRAME

-- A bead is represented in its moving orthonormal frame. During a
-- collision the two spherical caps share a smooth throat. After the
-- bridge collapses the liquid rings in two damped surface modes.
create or replace temp table drops as
with motor as (
 select t,rollxp(t) mx,rollyp(mx,t) my,
 mx+flexxp(mx,my,t) dx,my+flexyp(mx,my,t) dy from shot
), state as (
 select *,t-tc age,easing(age/.28) uptake,
  .104*(ringingp(t-2.)+ringingp(t-3.5)) wave2,
  .032*(capillaryp(t-2.)+capillaryp(t-3.5)) wave3
 from motor,mergers where eventid=case when t<3.5 then 1 else 2 end
), joined as (
 select 0 did,t,dx,dy,
    r0 + (radp(r0,r1)-r0)*uptake rr,
    case when age>=0 and age<.29 then r1*sqrt(1-.86*uptake) else 0 end sr,
    case when age>=0 and age<.29 then (r0+r1)*(1-easing(age/.328))-age*128 else 0 end sep,
    case when age>=0 and age<.29 then 160.+1.72*r1*r1*easing(age/.124) else 1 end fillet,
    1.+wave2+.011*sin(11*t+.5)*(1.-exp(-120*age*age))*(1.-exp(-120*(t-3.5)^2)) longmode,
    wave3 skewmode,(1.-uptake) secondweight,age
 from state
 union all
 select eventid,t,cx0+flexxp(px,py,t),cy0+flexyp(px,py,t),r1,0,0,1,1,0,0,t-tc
 from mergers,shot where t<tc
)
select *,greatest(rr,sr+sep) extent,
       dx+screenxp(sep,0) sdx,dy+screenyp(sep,0) sdy,
       'd'||did dids from joined;

create or replace temp table contours as
with sample as (
 select did,dids,dx,dy,rr,sr,sep,fillet,longmode,skewmode,j,
  j*2*pi()/384. a, (extent-rr)*.5+(extent+rr)*.5*cos(a) xx,
  rr*rr-xx*xx h1, case when sr>0 then sr*sr-(xx-sep)^2 else -1e6 end h2
 from drops,range(0,384) p(j)
), smoothcap as (
 select *, sign(sin(a))*sqrt(greatest(0.,greatest(h1,h2)+greatest(0.,fillet-abs(h1-h2))^2/(4.*fillet))) yy,
    (1.+skewmode*cos(3*a+.46)) ripple from sample
)
select did,dids,
 'M'||string_agg(pointp(dx+screenxp(xx*longmode*ripple,yy*ripple/longmode),
                         dy+screenyp(xx*longmode*ripple,yy*ripple/longmode)),' ' order by j)||'Z' outline
from smoothcap group by did,dids;

-- Every fan follows the local inclination. The displaced normals drive
-- both the structural colour and the width of the bright return.
create or replace temp table scales as
with slope as (
 select f.*,t,q1p(x0,y0,t) q1,q2p(x0,y0,t) q2,
   x0+flexxp(x0,y0,t) xx,y0+flexyp(x0,y0,t) yy,
   az+.059*sin(q1+.42)+.035*cos(q2+.23)+.026*sin(3.41*t+phase) turn,
   .996+.047*cos(q1)-.026*sin(q2) across,
   .997+.064*cos(q2)+.041*sin(q1) along,
   .286+.17*cos(.0059*x0-.0032*y0+.3)+.158*sin(q1)+.108*cos(q2)
      +.079*sin(.0097*u+.0064*v+2.1*t)
      + .593*exp(-(sin(.00336*u-.00135*v+.39+.246*sin(q1+.85))^2)*7.7) +bias chroma,
   .57*sin(q1+.19)-.36*cos(q2+.18)+.34*cos(.006*u+.004*v-.2)
     +.28*(height0-.5)+.115*sin(phase+2.5*t) delta
 from follicles f,shot
), bend as (
 select *,cos(turn)*across ax,sin(turn)*across ay,
   -sin(turn)*along bx,cos(turn)*along by_,
   .22+.37*sheen+.54*exp(-2.84*delta*delta)+.48*exp(-28*delta*delta) energy,
   exp(-((delta+.03)^2)*51)*(.28+.72*sheen) flash
 from slope
)
select *,xx-bx*len*.45 midx,yy-by_*len*.45 midy
from bend
where midx between -176 and 2096 and midy between -181 and 1261;

-- Reevaluate nearby scales for each interior. A rational radial mapping
-- expands real wing detail near the pole and compresses it at grazing
-- incidence. The satellite contribution decays as its cap empties.
create or replace temp table refractors as
select id,-1 did,0.::double dx,0.::double dy,1.::double rr,0.::double sr,0.::double sep,
 1.::double longmode,0.::double secondweight
from scales
union all
select id,did,dx,dy,rr,sr,sep,longmode,secondweight
from (
 select s.id,d.*,cos(turn) cs,sin(turn) sn,hw*across+23 rw,len*along*.58+24 rh,
   midx-dx du,midy-dy dv,midx-sdx su,midy-sdy sv
 from scales s,drops d
) a
where greatest(0,abs(du*cs+dv*sn)-rw)^2+greatest(0,abs(dv*cs-du*sn)-rh)^2 < (1.126*rr)^2
   or (sr>0 and sep+sr>rr and greatest(0,abs(su*cs+sv*sn)-rw)^2+greatest(0,abs(sv*cs-su*sn)-rh)^2 < (1.13*sr)^2);

create or replace temp table projected as
with stage as (
 select id,k,nr,pt,edgeix,did,dx,dy,rr,sr,sep,longmode,secondweight,
        xx+lx*ax+ly*bx wx,yy+lx*ay+ly*by_ wy
 from (select id,k,nr,pt,lx,ly,edgeix from barbs) b
 join (select id,xx,yy,ax,ay,bx,by_ from scales) s using(id)
 join refractors r using(id)
 where (did>=0 and (pt>=5 or pt=0)) or pt%3=0
), polar as (
 select *,axisxp(wx-dx,wy-dy) ux,axisyp(wx-dx,wy-dy) uy from stage
), magnify as (
 select *,
  case when did<0 then 0. else powlens(((ux/longmode)^2+(uy*longmode)^2)/(rr*rr)) end main,
  case when sr<1. then 0. else secondweight*powlens(((ux-sep)^2+uy*uy)/(sr*sr)) end sibling
 from polar
)
select id,did,k,nr,pt,edgeix,
   wx+screenxp(ux*main+(ux-sep)*sibling,uy*(main+sibling)) sx,
   wy+screenyp(ux*main+(ux-sep)*sibling,uy*(main+sibling)) sy
from magnify;

-- Paths for the face, comb teeth, and vein bundle of each scale.
create or replace temp table faces as
with verts as (
 select *,pointp(sx,sy) xy from projected
)
select id,did,'f'||(did+1)||'x'||id sid,
 'M'||string_agg(xy,' ' order by edgeix) filter(where edgeix is not null)||'Z' contour,
 'M'||string_agg(xy,' ' order by k) filter(where pt=24) fringe,
 avg(sx) filter(where pt=0) x1,avg(sy) filter(where pt=0) y1,
 avg(sx) filter(where pt=24) x2,avg(sy) filter(where pt=24) y2,
 avg(sx) filter(where k=0) x3,avg(sy) filter(where k=0) y3,
 avg(sx) filter(where k=nr*2) x4,avg(sy) filter(where k=nr*2) y4
from verts group by id,did;

-- The flanks of the ridges are ribbons on the bent surface. Each
-- crest and its shadow taper independently, even under magnification.
create or replace temp table striae as
with nearpoints as (
 select *,lag(sx) over (partition by id,did,pt order by k)-sx dlx,
          lag(sy) over (partition by id,did,pt order by k)-sy dly,
          lead(sx) over (partition by id,did,pt order by k)-sx drx,
          lead(sy) over (partition by id,did,pt order by k)-sy dry
 from projected where k%2=0 and pt>=6
), ridges as (
 select *, .221+.057*rndp(id,k+301) + .019*sin(.31*pt+.77*k) trench,
      .095+.143*rndp(id,k+319)+.025*cos(.57*pt+k)+.032*sin(.24*pt+.8*k) lip
 from nearpoints where k>0 and k<2*nr
), edges as (
 select id,did,k,
 'M'||string_agg(pointp(sx,sy),' ' order by pt) ribs,
 'M'||string_agg(pointp(sx+trench*dlx,sy+trench*dly),' ' order by pt)||' '||
 string_agg(pointp(sx+.92*trench*drx,sy+.92*trench*dry),' ' order by pt desc)||'Z' groove,
 'M'||string_agg(pointp(sx+(trench-.075)*dlx,sy+(trench-.075)*dly),' ' order by pt)||' '||
 string_agg(pointp(sx+(trench-.075+lip)*dlx,sy+(trench-.075+lip)*dly),' ' order by pt desc)||'Z' ridge,
 'M'||string_agg(pointp(sx+trench*drx,sy+trench*dry),' ' order by pt) silk,
 'M'||string_agg(pointp(sx+.27*dlx,sy+.27*dly),' ' order by pt)
  filter(where pt>=18 and rndp(id,k+127)>.74) hot
 from ridges group by id,did,k
)
select id,did,string_agg(ribs,'' order by k) ribs,string_agg(groove,'' order by k) filter(where did>=0) groove,
       string_agg(ridge,'' order by k) filter(where did>=0) ridge,string_agg(silk,'' order by k) filter(where did>=0) silk,
       coalesce(string_agg(hot,'' order by k),'') hot
from edges group by id,did;

create or replace temp table pigments as
with sites as (
 select id,flash,energy,delta,sv.j,scale_,chroma+shift_*(.75+.42*sin(phase)+delta*.55) hue,
   strength_*energy energy_,gloss_*flash sparkle
 from scales, (values
 (0, 0, -.115,.038,0.),
 (1,36, -.077,.138,0.),
 (2,59, -.043,.542,.03),
 (3,77,  .000,.89,.13),
 (4,91,  .041,.75,.17),
 (5,98,  .084,.42,.085),
 (6,100, .095,.28,.055)
 ) sv(j,scale_,shift_,strength_,gloss_)
), mixes as (
 select *, (hue-p)/(pend-p) blend from sites,spectrum
 where hue>=p and hue<pend
)
select id,string_agg('<stop offset="'||scale_||'%" stop-color="'||
 tintp(3+(r+(dr-r)*blend)*energy_+154*sparkle,
       7+(g+(dg-g)*blend)*energy_+192*sparkle,
       17+(b+(db-b)*blend)*energy_+215*sparkle)||'"/>','' order by j) pigments
from mixes group by id;

create or replace temp table fans as
with expose as (
 select f.*,q.ribs,q.groove,q.ridge,q.silk,q.hot,p.pigments,s.j,s.sortkey,s.flash,s.sheen,s.energy,s.delta,s.phase,s.chroma,
    case when did>=0 then 1 when j>=6 then 3 when j>=4 then 2 when j>=-2 then 1 when j>=-4 then 0 else -1 end plane,
    case when did<0 then 1. else 1.+.88*powlens(((x2-dx)^2+(y2-dy)^2)/(rr*rr)) end zoom,
    easing((chroma-.54)/.22) warm,
    tintp(199+56*warm,247-7*warm,255-76*warm) whitep,
    exp(-65*delta*delta)*easing((sheen-.54)/.46) gleam,
    (x2*.847+x1*.153)+.21*(x4-x3)*sin(phase) lx, (y2*.847+y1*.153)+.21*(y4-y3)*sin(phase) ly,
    n2p(zoom*.90) hair,n2p(zoom*1.45) pen
 from faces f join striae q using(id,did) join pigments p using(id) join scales s using(id) left join drops d using(did)
)
select id,did,plane,sortkey,
 '<defs><linearGradient id="a'||sid||'" gradientUnits="userSpaceOnUse" x1="'||n1p(x1)||'" y1="'||n1p(y1)||'" x2="'||n1p(x2)||'" y2="'||n1p(y2)||'">'||
 pigments||'</linearGradient>'||
 '<linearGradient id="b'||sid||'" gradientUnits="userSpaceOnUse" x1="'||n1p(x3)||'" y1="'||n1p(y3)||'" x2="'||n1p(x4)||'" y2="'||n1p(y4)||'">'||
 '<stop stop-color="#010717" stop-opacity=".74"/><stop offset=".09" stop-color="#02081b" stop-opacity=".28"/>'||
 '<stop offset="'||n3p(.37+.15*sin(phase))||'" stop-color="'||whitep||'" stop-opacity="'||n3p(.028+.28*flash)||'"/>'||
 '<stop offset=".68" stop-color="#020618" stop-opacity=".12"/><stop offset=".94" stop-color="#001122" stop-opacity=".48"/><stop offset="1" stop-color="#02081d" stop-opacity=".88"/></linearGradient>'||
 '<path id="p'||sid||'" d="'||contour||'"/><path id="r'||sid||'" d="'||ribs||'"/></defs>'||
 '<g stroke-linejoin="round"><use xlink:href="#p'||sid||'" transform="translate('||n1p(3.7*zoom)||' '||n1p(12.4*zoom)||')" fill="#010312" fill-opacity=".28"/>'||
 '<use xlink:href="#p'||sid||'" transform="translate(1 6)" fill="#000317" fill-opacity=".59"/>'||
 '<use xlink:href="#p'||sid||'" fill="url(#a'||sid||')" stroke="#03071a" stroke-width="2"/>'||
 case when plane<>1 then
   case when abs(plane-1)=1 then '<use xlink:href="#r'||sid||'" fill="none" stroke="#01051b" stroke-width="3.65" stroke-opacity=".48"/>'||
       '<use xlink:href="#r'||sid||'" transform="translate(-1.8 -.72)" fill="none" stroke="'||whitep||'" stroke-width="1.56" stroke-opacity="'||n3p(.08+.23*energy+.14*flash)||'"/>' else '' end
 else
   case when did>=0 then
    '<use xlink:href="#r'||sid||'" fill="none" stroke="'||whitep||'" stroke-width="'||n1p(6.7*zoom)||'" stroke-dasharray="'||n2p(.82*zoom)||' '||n2p(2.73*zoom)||'" stroke-opacity="'||n2p(.136+.069*energy)||'"/>'||
    '<path d="'||groove||'" fill="#02051a" fill-opacity=".56"/>'||
    '<path d="'||ridge||'" fill="'||whitep||'" fill-opacity="'||n3p(.081+.252*energy+.20*flash)||'"/>'||
    '<path d="'||silk||'" fill="none" stroke="'||whitep||'" stroke-width="'||hair||'" stroke-opacity="'||n3p(.075+.14*energy)||'"/>'
   else
    '<use xlink:href="#r'||sid||'" fill="none" stroke="#02051a" stroke-width="3.96" stroke-opacity=".54"/>'||
    '<use xlink:href="#r'||sid||'" fill="none" transform="translate(-1.84 -.74)" stroke="'||whitep||'" stroke-width="1.52" stroke-opacity="'||n3p(.084+.243*energy+.20*flash)||'"/>'||
    '<use xlink:href="#r'||sid||'" fill="none" transform="translate(1.61 .62)" stroke="'||whitep||'" stroke-width=".82" stroke-opacity="'||n3p(.063+.13*energy)||'"/>' end||
   '<use xlink:href="#r'||sid||'" fill="none" stroke="#000319" stroke-width="'||pen||'" stroke-opacity=".41"/>'||
   case when hot<>'' then '<path d="'||hot||'" fill="none" stroke="#fffedf" stroke-width="'||hair||'" stroke-opacity="'||n3p(.044+.65*flash)||'"/>' else '' end
 end||
 '<use xlink:href="#p'||sid||'" fill="url(#b'||sid||')"/>'||
 '<path d="'||fringe||'" fill="none" stroke="#030318" stroke-width="'||n2p(3.4*zoom)||'" stroke-opacity=".72"/>'||
 '<path d="'||fringe||'" transform="translate(0 -1.2)" fill="none" stroke="'||whitep||'" stroke-width="'||n2p(1.54*zoom)||'" stroke-opacity="'||n3p(.091+.14*energy+.31*flash)||'"/>'||
 case when gleam>.012 then
   '<g transform="translate('||pointp(lx,ly)||') rotate('||n2p(atan2(y4-y3,x4-x3)*180/pi())||') scale('||n2p(zoom)||')">'||
   '<ellipse rx="24" ry="53" fill="url(#glint)" fill-opacity="'||n3p(.70*gleam)||'"/>'||
   '<ellipse rx="1.04" ry="9.4" fill="#fffdf4" fill-opacity="'||n3p(.91*gleam)||'"/></g>'
 else '' end||'</g>' fan
from expose;

create or replace temp table wing as
with boxes as (
 select did,plane,
 greatest(-28,floor(min(sx)-41))::int fx,greatest(-28,floor(min(sy)-41))::int fy,
 least(1948,ceil(max(sx)+46))::int-fx fw,least(1108,ceil(max(sy)+46))::int-fy fh
 from projected join (select id,did,plane from fans) using(id,did)
 where plane<>1 group by did,plane
), bands as (
 select did,plane,string_agg(fan,'' order by sortkey desc,id) markup
 from fans group by did,plane
)
select did,string_agg(case when plane=1 then markup
 when fw<1 or fh<1 then ''
 else '<defs><filter id="focus'||(plane+1)||'" x="'||fx||'" y="'||fy||'" width="'||fw||'" height="'||fh||
 '" filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB"><feGaussianBlur stdDeviation="'||
 case when abs(plane-1)=1 then '1.89' else '5.51' end||'"/></filter></defs>'||
 '<g filter="url(#focus'||(plane+1)||')">'||markup||'</g>' end,'' order by plane desc) artwork
from bands left join boxes using(did,plane) group by did;

-- The reflected sky is carried separately from the refracted detail.
-- Its moving bright window, second image, shoreline and caustic are
-- all clipped by the actual cap profile.
create or replace temp table glass as
with water as (
 select d.*,c.outline,w.artwork,
 'l'||dids maskid,'e'||dids eid,
 case when sr>1 then easing(age/.089)*(1.-easing((age-.126)/.074)) else 0 end bridge,
 n2p((5.7*sin(q1p(dx,dy,t)) +3*sin(q2p(dx,dy,t)))+47*skewmode) glintangle,
 pointp(3.2*cos(q1p(dx,dy,t)),3.1*sin(q2p(dx,dy,t)+.18)) skyoffset,
 'translate('||pointp(dx,dy)||') scale('||n3p(rr*.010)||' '||n3p(rr*.010*squishp())||
 ') rotate(25.04) scale('||n3p(longmode)||' '||n3p(1./longmode)||') rotate(-25.04)' cap,
 'translate('||pointp(sdx,sdy)||') scale('||n3p(sr*.010)||' '||n3p(sr*.010*squishp())||')' smcap
 from drops d join contours c using(did,dids) join wing w using(did)
)
select did,
 '<defs><clipPath id="'||maskid||'"><path d="'||outline||'"/></clipPath><path id="'||eid||'" d="'||outline||'"/></defs>'||
 '<use xlink:href="#'||eid||'" transform="translate('||pointp(rr*.22,rr*.32)||')" fill="#020416" opacity=".65" filter="url(#umbra)"/>'||
 '<use xlink:href="#'||eid||'" transform="translate('||pointp(rr*.087,rr*.11)||')" fill="#000313" opacity=".84" filter="url(#nearshadow)"/>'||
 '<g transform="'||cap||'"><ellipse cx="63" cy="83" rx="55" ry="29" transform="rotate(-32 63 83)" fill="url(#caustic)"/>'||
 '<path d="M4 105 Q76 108 99 39 Q79 114 4 105" fill="#fffab8" opacity=".89" filter="url(#shine)"/><path d="M28 103 Q80 92 99 42 Q82 94 28 103" fill="#fffdea" opacity=".91"/></g>'||
 '<g clip-path="url(#'||maskid||')"><use xlink:href="#'||eid||'" fill="#021023"/>'||artwork||
 '<use xlink:href="#'||eid||'" fill="none" stroke="#000317" stroke-width="'||n1p(.365*rr)||'" opacity=".11"/>'||
 '<use xlink:href="#'||eid||'" fill="none" stroke="#000818" stroke-width="'||n1p(.179*rr)||'" opacity=".29"/>'||
 case when bridge>0 then '<use xlink:href="#'||eid||'" fill="url(#lens)" fill-opacity="'||n3p(.84*bridge)||'"/>'||
   '<use xlink:href="#'||eid||'" fill="none" stroke="url(#neck)" stroke-width="'||n1p(.125*rr)||'" stroke-opacity="'||n3p(.96*bridge)||'"/>' else '' end||
 '<g transform="'||cap||'"><use xlink:href="#meniscus" opacity="'||n3p(1.-.95*bridge)||'"/><circle r="99" fill="url(#skywash)" fill-opacity="'||n3p(.86*bridge)||'"/><use xlink:href="#sky" transform="rotate('||glintangle||') translate('||skyoffset||')"/></g>'||
 case when sr>1 then '<g transform="'||smcap||'" opacity="'||n3p(1.-easing(age/.155))||'"><use xlink:href="#meniscus"/><use xlink:href="#sky" transform="rotate('||glintangle||') translate('||skyoffset||')"/></g>' else '' end||
 '<use xlink:href="#'||eid||'" fill="none" stroke="url(#fresnel)" stroke-width="'||n1p(.042*rr)||'" opacity=".685"/>'||
 '</g><use xlink:href="#'||eid||'" fill="none" stroke="#030b18" stroke-width="'||n2p(.011*rr)||'" opacity=".76"/>' droplet
from water;

select '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="'||w||'" height="'||h||'" viewBox="0 0 1920 1080">
<defs>
<filter id="umbra" x="-50%" y="-50%" width="200%" height="200%" color-interpolation-filters="sRGB"><feGaussianBlur stdDeviation="13"/></filter>
<filter id="nearshadow" x="-40%" y="-40%" width="180%" height="180%" color-interpolation-filters="sRGB"><feGaussianBlur stdDeviation="5"/></filter>
<filter id="shine" x="-65%" y="-90%" width="230%" height="280%" color-interpolation-filters="sRGB"><feGaussianBlur stdDeviation="3.7"/></filter>
<radialGradient id="falloff" cx=".51" cy=".49" r=".675">
<stop stop-color="#041125" stop-opacity="0"/><stop offset=".52" stop-color="#041125" stop-opacity="0"/>
<stop offset=".83" stop-color="#000515" stop-opacity=".25"/><stop offset="1" stop-color="#010617" stop-opacity=".665"/>
</radialGradient>
<linearGradient id="fresnel" x1=".2" y1="0" x2=".88" y2=".95">
<stop stop-color="#ddfffe"/><stop offset=".17" stop-color="#6091a5"/><stop offset=".32" stop-color="#102633"/>
<stop offset=".62" stop-color="#050916"/><stop offset=".8" stop-color="#72cfda"/><stop offset=".94" stop-color="#ffffd1"/><stop offset="1" stop-color="#f9d983"/>
</linearGradient>
<linearGradient id="neck" x1=".27" y1=".31" x2=".71" y2=".98">
<stop stop-color="#031424" stop-opacity=".04"/><stop offset=".56" stop-color="#061736" stop-opacity=".58"/>
<stop offset=".77" stop-color="#297782" stop-opacity=".14"/><stop offset=".89" stop-color="#7ddcff" stop-opacity=".65"/>
<stop offset=".963" stop-color="#fffcc6" stop-opacity=".73"/><stop offset="1" stop-color="#ffbb4b" stop-opacity=".35"/>
</linearGradient>
<radialGradient id="caustic"><stop stop-color="#fffcc0"/><stop offset=".34" stop-color="#ffde67" stop-opacity=".49"/><stop offset="1" stop-color="#ff8f19" stop-opacity="0"/></radialGradient>
<radialGradient id="glint">
<stop stop-color="white"/><stop offset=".17" stop-color="#fafbff" stop-opacity=".88"/><stop offset=".38" stop-color="#c4faff" stop-opacity=".43"/><stop offset="1" stop-color="#97efff" stop-opacity="0"/>
</radialGradient>
<radialGradient id="lens" cx=".49" cy=".515" r=".507">
<stop stop-color="#96eeff" stop-opacity=".016"/><stop offset=".38" stop-color="#aaffff" stop-opacity=".019"/>
<stop offset=".61" stop-color="#1f9bb0" stop-opacity=".039"/><stop offset=".76" stop-color="#133754" stop-opacity=".15"/>
<stop offset=".88" stop-color="#020c1a" stop-opacity=".47"/><stop offset=".952" stop-color="#000b1b" stop-opacity=".73"/>
<stop offset=".99" stop-color="#22474e" stop-opacity=".43"/><stop offset="1" stop-color="#82d5df" stop-opacity=".56"/>
</radialGradient>
<linearGradient id="skywash" x1=".14" y1=".08" x2=".59" y2=".56">
<stop stop-color="#a4e7f2" stop-opacity=".53"/><stop offset=".27" stop-color="#aff5ff" stop-opacity=".26"/>
<stop offset=".68" stop-color="#d3f9fd" stop-opacity=".07"/><stop offset="1" stop-color="#9bebff" stop-opacity="0"/>
</linearGradient>
<linearGradient id="horizon" x1=".14" y1=".44" x2=".88" y2=".12">
<stop stop-color="#d6fdff" stop-opacity=".04"/><stop offset=".35" stop-color="#a6f9ff" stop-opacity=".28"/>
<stop offset=".61" stop-color="#e2fdff" stop-opacity=".46"/><stop offset="1" stop-color="#efffff" stop-opacity=".04"/>
</linearGradient>
<linearGradient id="prism" x1=".19" y1=".82" x2=".83" y2=".1">
<stop stop-color="#125bc2" stop-opacity="0"/><stop offset=".26" stop-color="#33d5e3" stop-opacity=".78"/>
<stop offset=".55" stop-color="#fffbd1" stop-opacity=".89"/><stop offset=".76" stop-color="#f2d065" stop-opacity=".61"/>
<stop offset="1" stop-color="#ff8c1d" stop-opacity="0"/>
</linearGradient>
<g id="meniscus">
<circle r="100" fill="url(#lens)"/>
<circle r="99" fill="url(#skywash)"/>
<path fill="url(#prism)" d="M-17 87 Q48 108 85 28 Q68 93 9 94 Q-3 94 -17 87"/>
<path fill="url(#prism)" d="M23 91 Q84 72 94 4 Q89 77 23 91"/>
<ellipse transform="rotate(-39 52 68)" cx="52" cy="68" rx="31" ry="11" fill="url(#caustic)" opacity=".76"/>
<path d="M25 81 Q50 75 65 52 Q52 78 25 81" fill="#fffbd7" opacity=".85"/>
<path d="M55 78 Q85 58 93 25 Q83 61 55 78" fill="#75eeff" opacity=".86"/>
<path fill="url(#horizon)" d="M-88 -30 Q-49 -110 37 -86 Q-38 -104 -88 -30"/>
<path fill="#b8f4ff" opacity=".58" d="M-98 6 Q-97 -36 -73 -62 Q-93 -34 -98 6"/>
<path fill="#dcffff" opacity=".56" d="M42 -85 Q82 -66 94 -21 Q80 -64 42 -85"/>
</g>
<g id="sky">
<path d="M-86 9 C-88 -51 -36 -92 24 -80 C7 -76 -5 -62 -18 -61 C-31 -60 -33 -48 -38 -48 Q-67 -35 -86 9" fill="url(#horizon)"/>
<path d="M-82 -17 Q-60 -79 9 -79 Q-53 -72 -82 -17" fill="#d1fcff" opacity=".63"/>
<ellipse cx="-48" cy="-57" rx="48" ry="33" transform="rotate(-37 -48 -57)" fill="url(#glint)" opacity=".93"/>
<path d="M-65 -43 Q-53 -65 -31 -68 Q-33 -63 -39 -60 Q-54 -49 -65 -43" fill="#ffffff"/>
<ellipse transform="rotate(-37 -44 -57)" cx="-44" cy="-57" rx="10" ry="4.45" fill="white"/>
<ellipse transform="rotate(-32 -24 -70)" cx="-24" cy="-70" rx="5" ry="2.8" fill="#f5ffff"/>
<ellipse transform="rotate(-59 -69 -37)" cx="-69" cy="-37" rx="5.4" ry="1.84" fill="#e4ffff"/>
<ellipse transform="rotate(33 39 -73)" cx="39" cy="-73" rx="6.9" ry="1.68" fill="#e7ffff" opacity=".71"/>
<circle cx="-77" cy="-6" r="7.6" fill="url(#glint)"/><circle cx="-77" cy="-6" r="1.69" fill="white"/>
<circle cx="49" cy="70" r="7" fill="url(#glint)"/><circle cx="49" cy="70" r="1.7" fill="white"/>
</g>
</defs>
<rect width="1920" height="1080" fill="#041124"/>'||
(select artwork from wing where did=-1)||
'<rect width="1920" height="1080" fill="url(#falloff)"/>'||
(select string_agg(droplet,'' order by did desc) from glass)||
'</svg>' from shot;
