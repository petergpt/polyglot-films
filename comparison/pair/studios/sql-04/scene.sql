-- OFFSHORE WIND
-- Units are picture pixels in a 1920x1080 gate. The lens bobs above the chop.
-- Coordinates, three kinds of easing and a seeded hash for persistent particles.
CREATE MACRO sat(q) AS least(1.,greatest(0.,q));
CREATE MACRO eu(q) AS ((q)*(q)*(3.-2.*(q)));
CREATE MACRO ease(a,b,q) AS eu(sat(((q)-(a))/((b)-(a))));
CREATE MACRO mix(a,b,q) AS ((a)+((b)-(a))*(q));
CREATE MACRO fract(q) AS ((q)-floor(q));
CREATE MACRO n(q) AS (round((q)::double,1)::varchar);
CREATE MACRO op(q) AS (round(sat(q)::double,3)::varchar);
CREATE MACRO pt(xx,yy) AS (n(xx)||' '||n(yy));
CREATE MACRO pm(xx,yy) AS ('M'||pt(xx,yy));
CREATE MACRO pl(xx,yy) AS ('L'||pt(xx,yy));
CREATE MACRO pf(d,col,al) AS ('<path d="'||d||'" fill="'||col||'" fill-opacity="'||op(al)||'"/>');
CREATE MACRO ps(d,col,al,th) AS ('<path d="'||d||'" fill="none" stroke-linecap="round" stroke="'||col||'" stroke-width="'||n(th)||'" stroke-opacity="'||op(al)||'"/>');
CREATE MACRO urlf(s) AS ('url(#'||s||')');
CREATE MACRO el(xx,yy,rx,ry,col,al) AS ('<ellipse cx="'||n(xx)||'" cy="'||n(yy)||'" rx="'||n(rx)||'" ry="'||n(ry)||'" fill="'||col||'" fill-opacity="'||op(al)||'"/>');
CREATE MACRO circ(xx,yy,rr,col,al) AS ('<circle cx="'||n(xx)||'" cy="'||n(yy)||'" r="'||n(rr)||'" fill="'||col||'" fill-opacity="'||op(al)||'"/>');
CREATE MACRO box(x1,y1,ww,hh,col,al) AS ('<rect x="'||n(x1)||'" y="'||n(y1)||'" width="'||n(ww)||'" height="'||n(hh)||'" fill="'||col||'" fill-opacity="'||op(al)||'"/>');
CREATE MACRO clipg(lbl) AS ('<g clip-path="url(#'||lbl||')">');
CREATE MACRO seed01(id,salt) AS ((hash((id)::bigint*1000+(salt)::bigint)%1000003)/1000003.);
CREATE TABLE grain AS SELECT i,seed01(i,1) r1,seed01(i,2) r2,seed01(i,3) r3,seed01(i,4) r4,seed01(i,5) r5,seed01(i,6) r6,seed01(i,7) r7,seed01(i,8) r8,seed01(i,9) r9,seed01(i,10) r10 FROM range(18000) d(i);
-- Arc of a water filament in projection. Bend is strongest close to the open pipe.
CREATE MACRO face_x(xx,bb,vv) AS (xx+bb*((vv)*(1.-(vv))*704.-182.*pow((vv),4)));
CREATE MACRO face_y(yy,hh,vv) AS (yy+hh*(vv));

-- FRAME
CREATE OR REPLACE TEMP TABLE lens AS
SELECT *, 0.177+0.092*t+0.062*greatest(0.,t-3.55) edge,
  16.*sin(1.94*t)+10.*sin(3.6*t+0.15)+5*sin(4.8*t+1.5)+17*sin(8.9*(t-3.75))*ease(3.68,3.93,t)*exp(-1.12*greatest(.0,t-3.94)) heave,
  10.*sin(1.44*t)-11.*sin(t*0.72) drift,
  0.52*sin(2.05*t+.6)+0.35*cos(t*3.22) roll,
  1648 sx,412 sy, 624 hz FROM shot;
CREATE OR REPLACE TEMP TABLE sea AS
WITH sw AS (
  SELECT x, x/1920. u, t,hz,edge FROM lens,range(-768,2641,4) d(x)
), ph AS (
  SELECT *,ease(-0.46,2.01,t-u*0.52) fullness,
    t-3.716-.80*greatest(0.,u) prog,
    pow(1.-ease(edge-.171,edge+.035,u),1.96) hang,
    exp(-pow(greatest(0.,u-(.018+.119*t))/(.470-.017*t),2.4)) falloff,
    exp(-pow((u-edge-.018)/.33,2)) bend,
    13*sin(.008*x+2.1*t)+7*sin(.022*x+3.5*t)+3.3*sin(x*.047-t*3.6)
    +1.75*sin(x*.116+5.8*t)+1.1*cos(.224*x+7.3*t) corr
  FROM sw
), m AS (
  SELECT *,
    1.-(1.-hang)*.08 band,
    ease(.05,.99,hang)*ease(-.11,1.22,prog) wet,
    (300.+229*fullness)*(1.-.076*greatest(u,0.))*falloff mag,
    sat((prog+3.12)/3.12) curl,
    784-69*u+14*sin(.0065*x+t*1.6)+8*cos(.013*x-2.8*t)+5*sin(.032*x+4*t) b
  FROM ph
), f AS (
  SELECT *,
    hz-mag*(1.-wet*.595)+corr*(.16+falloff*.78+wet*.43)
       +35.*sin(.0028*x-1.3*t)*wet c,
    .019+.016*fullness+hang*least(1.14,(.553+.447*curl)*curl+.16*greatest(prog,0.)) drop_ratio
  FROM m
), q AS (
  SELECT *,b-c ht, c+(b-c)*drop_ratio
    + falloff*(6.1*sin(x*.034+t*5.6)+2.7*sin(x*.128-t*9.2)+1.25*sin(x*.36+14*t)) l
  FROM f
)
SELECT *,l-c dh,
 (lead(c) OVER (ORDER BY x)-lag(c) OVER (ORDER BY x))/8. dc,
 (lead(l) OVER (ORDER BY x)-lag(l) OVER (ORDER BY x))/8. dl FROM q;
-- Occlusion of the low solar disc by the right shoulder. The reflected
-- path narrows and cools as the last direct light is lost.
CREATE OR REPLACE TEMP TABLE eclipse AS
SELECT 1.-ease(sy-41.,sy+43.,c) cover FROM sea CROSS JOIN lens WHERE x=1648;

CREATE OR REPLACE TEMP TABLE outlines AS
SELECT 'M'||string_agg(pt(x,c),' ' ORDER BY x) skyln,
       'M'||string_agg(pt(x,l),' ' ORDER BY x) lipln,
       'M'||string_agg(pt(x,c),' ' ORDER BY x)||'L'||string_agg(pt(x,l),' ' ORDER BY x DESC)||'Z' sheet,
       'M'||string_agg(pt(x,c),' ' ORDER BY x)||'L'||string_agg(pt(x,b+100),' ' ORDER BY x DESC)||'Z' wall,
       arg_min(x,abs(x-1920*(edge+.057))) xt,
       arg_min(c,abs(x-1920*(edge+.057))) yt,
       arg_min(c,abs(x-1920*(edge-.16))) yc,
       arg_min(b,abs(x-1920*(edge-.08))) yb
FROM sea;

CREATE OR REPLACE TEMP TABLE paint(z DOUBLE, mark VARCHAR);
-- Definitions: the long late-afternoon exposure, warm glass and absorbing water.
INSERT INTO paint
SELECT -500,'<defs>
<radialGradient id="day" gradientUnits="userSpaceOnUse" cx="1648" cy="412" r="1665" gradientTransform="translate(0 214.24) scale(1 .48)">
<stop stop-color="#fffddf"/><stop offset=".078" stop-color="#ffefbd"/><stop offset=".177" stop-color="#ffcc8a"/><stop offset=".32" stop-color="#dc9d74"/><stop offset=".49" stop-color="#847c78"/><stop offset=".72" stop-color="#325462"/><stop offset="1" stop-color="#15394c"/>
</radialGradient>
<radialGradient id="flare"><stop stop-color="#ffffe8"/><stop offset=".24" stop-color="#ffface" stop-opacity=".45"/><stop offset="1" stop-color="#fdae58" stop-opacity="0"/></radialGradient>
<radialGradient id="fire"><stop stop-color="#fffcdf"/><stop offset=".12" stop-color="#fff9cf" stop-opacity=".9"/><stop offset=".33" stop-color="#ffdeb0" stop-opacity=".35"/><stop offset="1" stop-color="#ffaf69" stop-opacity="0"/></radialGradient>
<radialGradient id="bluehaze"><stop stop-color="#51879a" stop-opacity=".92"/><stop offset="1" stop-color="#5595b2" stop-opacity="0"/></radialGradient>
<radialGradient id="haze"><stop stop-color="#ffffef"/><stop offset=".47" stop-color="#f5f4df" stop-opacity=".62"/><stop offset="1" stop-color="#d9e0db" stop-opacity="0"/></radialGradient>
<linearGradient id="distant" gradientUnits="userSpaceOnUse" x1="0" x2="0" y1="622" y2="830">
<stop stop-color="#9e8972"/><stop offset=".08" stop-color="#b69474"/><stop offset=".26" stop-color="#3f7777"/><stop offset="1" stop-color="#0f3643"/>
</linearGradient>
<linearGradient id="ocean" gradientUnits="userSpaceOnUse" x1="0" x2="0" y1="50" y2="805">
<stop stop-color="#7aeee0"/><stop offset=".165" stop-color="#149e89"/><stop offset=".42" stop-color="#04625e"/><stop offset=".68" stop-color="#0a3442"/><stop offset=".84" stop-color="#216475"/><stop offset="1" stop-color="#548896"/>
</linearGradient>
<radialGradient id="jade">
<stop stop-color="#fff5a8"/><stop offset=".18" stop-color="#c8f695"/><stop offset=".38" stop-color="#48db86" stop-opacity=".97"/><stop offset=".60" stop-color="#00b784" stop-opacity=".92"/><stop offset=".86" stop-color="#029e80" stop-opacity=".36"/><stop offset="1" stop-color="#108679" stop-opacity="0"/>
</radialGradient>
<radialGradient id="sapph">
<stop stop-color="#020e1d"/><stop offset=".40" stop-color="#021729" stop-opacity=".99"/><stop offset=".62" stop-color="#062231" stop-opacity=".93"/><stop offset=".80" stop-color="#102a38" stop-opacity=".60"/><stop offset=".95" stop-color="#0e3341" stop-opacity=".20"/><stop offset="1" stop-color="#09343e" stop-opacity="0"/>
</radialGradient>
<linearGradient id="glass" x1="0" x2="0" y1="0" y2="1"><stop stop-color="#bdddd6"/><stop offset=".22" stop-color="#4e9e9e"/><stop offset=".45" stop-color="#21616c"/><stop offset=".87" stop-color="#418681"/><stop offset="1" stop-color="#73c7ae"/></linearGradient>
<linearGradient id="tint" x1="0" x2="1" y1="0" y2=".1"><stop stop-color="#2e566b"/><stop offset=".66" stop-color="#65a59a" stop-opacity=".6"/><stop offset="1" stop-color="#fff5ab" stop-opacity=".76"/></linearGradient>
<linearGradient id="skyfilm" x1="0" x2=".1" y1="0" y2="1"><stop stop-color="#fff" stop-opacity="1"/><stop offset=".63" stop-color="#fff" stop-opacity=".2"/><stop offset=".91" stop-color="#fff" stop-opacity=".38"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>
<filter id="air" x="0%" y="0%" width="100%" height="100%" color-interpolation-filters="sRGB">
<feTurbulence type="fractalNoise" baseFrequency=".0033 .017" numOctaves="3" seed="174"/>
<feColorMatrix type="matrix" values="0 0 0 0 .125  0 0 0 0 .19  0 0 0 0 .255  2.84 0 0 0 -1.23"/>
<feComposite in2="SourceGraphic" operator="in"/>
</filter>
<filter id="water" x="-2%" y="-3%" width="104%" height="106%" color-interpolation-filters="sRGB">
<feTurbulence type="fractalNoise" baseFrequency=".010 .057" numOctaves="2" seed="92" result="n"/>
<feGaussianBlur in="SourceGraphic" stdDeviation="2.45 1.4" result="b"/><feDisplacementMap in="b" in2="n" scale="3.05" xChannelSelector="R" yChannelSelector="G"/>
</filter>
<linearGradient id="spark" gradientUnits="userSpaceOnUse" x1="0" x2="2230" y1="640" y2="640"><stop stop-color="#1a5769"/><stop offset=".37" stop-color="#50a6ae"/><stop offset=".56" stop-color="#84c9b8"/><stop offset=".66" stop-color="#ecba83"/><stop offset=".715" stop-color="#fff0c3"/><stop offset=".740" stop-color="#fffeee"/><stop offset=".755" stop-color="#fffeee"/><stop offset=".79" stop-color="#ffd289"/><stop offset=".865" stop-color="#dfaa7b"/><stop offset=".96" stop-color="#84acc6"/>
</linearGradient>
<radialGradient id="spume" cx=".64" cy=".21" r=".82">
<stop stop-color="#fffde9"/><stop offset=".41" stop-color="#dedfd1"/><stop offset=".72" stop-color="#82a4a9"/><stop offset=".92" stop-color="#446b7c"/><stop offset="1" stop-color="#123d50"/>
</radialGradient>
<radialGradient id="pearl" cx=".67" cy=".16" r=".87">
<stop stop-color="#fffce0"/><stop offset=".37" stop-color="#e5efe5"/><stop offset=".66" stop-color="#a4c1ca"/><stop offset=".89" stop-color="#476f84"/><stop offset="1" stop-color="#224557"/>
</radialGradient>
<radialGradient id="silver" cx=".56" cy=".19" r=".76">
<stop stop-color="#ffffeb"/><stop offset=".46" stop-color="#fbfce6"/><stop offset=".77" stop-color="#c7dfd9"/><stop offset="1" stop-color="#7ba1ae" stop-opacity=".52"/>
</radialGradient>
<radialGradient id="dim"><stop stop-color="#041526"/><stop offset="1" stop-color="#0b2943" stop-opacity="0"/></radialGradient>
<linearGradient id="cold" gradientUnits="userSpaceOnUse" x1="0" x2="2120" y1="0" y2="0"><stop stop-color="#35647f"/><stop offset=".43" stop-color="#60a7b7"/><stop offset=".67" stop-color="#a9dcda"/><stop offset="1" stop-color="#92d9bb"/></linearGradient>
<filter id="foam" x="-7%" y="-10%" width="114%" height="122%" color-interpolation-filters="sRGB">
<feTurbulence type="fractalNoise" baseFrequency=".019 .030" numOctaves="3" seed="87" result="n"/>
<feDisplacementMap in="SourceGraphic" in2="n" scale="7.75" xChannelSelector="R" yChannelSelector="G"/>
</filter>
<radialGradient id="milk" cx=".69" cy=".27" r=".69">
<stop stop-color="#ffeec8"/><stop offset=".37" stop-color="#f1fcf6" stop-opacity=".9"/><stop offset=".73" stop-color="#9dbbc4" stop-opacity=".77"/><stop offset="1" stop-color="#5393a6" stop-opacity=".22"/>
</radialGradient>
<radialGradient id="fall" gradientUnits="userSpaceOnUse" cx="1010" cy="530" r="1230" gradientTransform="translate(0 126) scale(1 .73)">
<stop stop-color="#061c31" stop-opacity="0"/><stop offset=".67" stop-color="#001224" stop-opacity="0"/><stop offset="1" stop-color="#011527" stop-opacity=".4"/>
</radialGradient>
<linearGradient id="comber" x1="0" y1="0" x2="0" y2="1">
 <stop stop-color="#fffee8"/><stop offset=".29" stop-color="#dcf4ef"/>
 <stop offset=".46" stop-color="#a8c8c8"/><stop offset=".64" stop-color="#7196a4"/><stop offset="1" stop-color="#2b5c70"/>
</linearGradient>
<linearGradient id="fringe" x1="0" y1="0" x2=".23" y2="1">
 <stop stop-color="#ffffff"/><stop offset=".38" stop-color="#dbe7df"/>
 <stop offset=".69" stop-color="#8abdc6"/><stop offset="1" stop-color="#204459"/>
</linearGradient>
<linearGradient id="ebb" gradientUnits="userSpaceOnUse" x1="0" x2="0" y1="180" y2="1090">
 <stop stop-color="#fffff1"/><stop offset=".26" stop-color="#d4e3d8"/>
 <stop offset=".52" stop-color="#8fadb4"/><stop offset=".81" stop-color="#4e7c8b"/><stop offset="1" stop-color="#19394e"/>
</linearGradient>
<linearGradient id="deep" gradientUnits="userSpaceOnUse" x1="0" x2="0" y1="290" y2="1190">
 <stop stop-color="#3b5f63" stop-opacity="0"/><stop offset=".32" stop-color="#214153" stop-opacity=".14"/>
 <stop offset=".83" stop-color="#0a3748" stop-opacity=".54"/><stop offset="1" stop-color="#031426" stop-opacity=".8"/>
</linearGradient>
<filter id="wetskin" filterUnits="userSpaceOnUse" x="-75" y="-61" width="2080" height="933" color-interpolation-filters="sRGB">
<feTurbulence type="fractalNoise" baseFrequency=".019 .036" numOctaves="2" seed="11" result="spat"/>
<feDisplacementMap in="SourceGraphic" in2="spat" scale="4.15" xChannelSelector="R" yChannelSelector="G" result="skin"/>
<feColorMatrix type="matrix" in="spat" values="0 0 0 0 .72 0 0 0 0 .94 0 0 0 0 .93 .18 .12 0 0 -.15" result="spec"/>
<feComposite in="spec" in2="skin" operator="in" result="dust"/>
<feMerge><feMergeNode in="skin"/><feMergeNode in="dust"/></feMerge>
</filter>
<linearGradient id="jet" x1="0" y1="0" x2=".06" y2="1">
 <stop stop-color="#fffce8" stop-opacity=".12"/><stop offset=".21" stop-color="#fffedd" stop-opacity=".65"/>
 <stop offset=".43" stop-color="#e5efe9" stop-opacity=".72"/><stop offset="1" stop-color="#cae1e2" stop-opacity="0"/>
</linearGradient>
<radialGradient id="wash" cx=".48" cy=".29" r=".72">
<stop stop-color="#d2e4da"/><stop offset=".52" stop-color="#97b6b8" stop-opacity=".92"/>
<stop offset=".81" stop-color="#5f9099" stop-opacity=".72"/><stop offset="1" stop-color="#2a6e7f" stop-opacity="0"/>
</radialGradient>
<clipPath id="sea"><path d="'||wall||'"/></clipPath>
<clipPath id="curl"><path d="'||sheet||'"/></clipPath>
</defs>' FROM outlines;
INSERT INTO paint SELECT -200, '<g transform="translate('||pt(drift,heave)||') rotate('||n(roll)||' 960 620)">' FROM lens;
INSERT INTO paint SELECT -190,box(-150,-100,2220,1400,urlf('day'),1);
INSERT INTO paint SELECT -180,'<g transform="translate('||n(-t*4)||' 0)"><rect x="-100" y="-65" width="2210" height="692" fill="url(#skyfilm)" filter="url(#air)"/></g>' FROM lens;
INSERT INTO paint
WITH cloud AS (SELECT i,1760-815*r1-11*t,46+536*r2,4+pow(r3,4)*11,34+236*r4,r5,r6 FROM grain,lens WHERE i<215)
SELECT -170,string_agg(el(x,y,ww,hh,case when r5<.44 then urlf('fire') else urlf('bluehaze') end,.17*r6),' ' ORDER BY i) FROM cloud c(i,x,y,hh,ww,r5,r6);
INSERT INTO paint SELECT -160,el(sx,sy,620,505,urlf('fire'),.92)||circ(sx,sy,169,urlf('flare'),1)||circ(sx,sy,44,'#fffff0',1)||el(sx,sy,495,26,urlf('fire'),.19) FROM lens;
INSERT INTO paint SELECT -120,box(-150,623,2220,650,urlf('distant'),1);
INSERT INTO paint SELECT -110,el(sx,677,572,54,urlf('fire'),.78) FROM lens;
INSERT INTO paint
SELECT -90,'<g filter="url(#wetskin)">'||clipg('sea')||box(-100,-120,2120,1400,urlf('ocean'),1)||
 el(xt+113,yt+85,831,558,urlf('jade'),.83+.17*ease(0.,2.,t))||
 el(sx,sy,475,415,urlf('fire'),.73)||
 el(xt-565,.48*(yb+yc)-3,726,385,urlf('sapph'),.45+.55*ease(.1,2.,t))||
 el(xt-406, .54*(yb+yc)-38,471,320,urlf('sapph'),.86*ease(.1,2.,t))
FROM outlines,lens;
-- The converging streaks on the glass are material coordinates, carried
-- up the face. Two orthogonal families reveal the changing curvature.
INSERT INTO paint
WITH filament AS (
 SELECT i,4*round(-44+548*r1+12*sin(t*1.15+r2*6)) x,
   fract(r2+2.-t*(.172+.048*r6)) v0,
   .012+.39*pow(r3,2) len,.45+29*pow(r4,6) thick,
   r5,r7,r8 FROM grain,lens WHERE i<2160
), uv AS (
 SELECT *,j/12. k, v0+(j/12.-.5)*len v
 FROM filament,range(13) tab(j)
), verts AS (
 SELECT i,j,r5,r7,thick,v0,face_x(x,bend,v)+(.25+2*r8)*sin(17*v+3*r7+t) xp,face_y(c,ht,v) yp,
   sin(k*pi())*thick*(.8+.2*cos(65*v+r7*7)) rad, u,edge FROM uv JOIN sea USING (x)
), tiles AS (
 SELECT i,max(thick) th,max(r5) light,max(r7) fade,max(v0) vc,max(u-edge) side,
   'M'||string_agg(pt(xp-rad*.5,yp),' ' ORDER BY j)||'L'||string_agg(pt(xp+rad*.5,yp),' ' ORDER BY j DESC)||'Z' dstr FROM verts GROUP BY i
)
SELECT -84,string_agg(pf(dstr,case when light>.72 then '#f8ffda' when light>.49 then '#75ffd8' when light>.28 then '#00545b' else '#032a3c' end,
  (.04+fade*.16)/(1.+th*.053) *(.22+.78*ease(-.25,.10,side))*ease(.0,.09,vc)*(1.-ease(.81,1.,vc))),' ' ORDER BY i)
FROM tiles;
-- Horizontal wavelets squash at the foot of the barrel. Their split glints
-- catch narrow strips of refracted light.
INSERT INTO paint
WITH strips AS (
 SELECT i,-192+2260*r1+34*sin(.8*t+6*r3) xc,
    fract(r2+2.-t*(.132+.079*r5)) v0,6+pow(r3,3)*191 ww,
    .48+pow(r4,3)*13.0 thick,r5,r6,r7,r8,r9,r10
 FROM grain,lens WHERE i BETWEEN 2170 AND 5820
), ha AS (
 SELECT *,j/8. k,
    (round((xc+ww*(j/8.-1))/4.)*4)::int x FROM strips,range(17) ij(j)
), sample AS (
 SELECT *,v0+.019*(k-1.)*sin(.023*x+5*r8+t*1.75)+.009*sin(.12*x+1.9*t+v0*14.)+ .026*sin(.007*x+v0*19.-t*1.6) v
 FROM ha JOIN sea USING(x)
), verts AS (
 SELECT i,j,r5,r6,r7,r8,r9,thick,v0,face_x(x,bend,v) xp,face_y(c,ht,v) yp,
    sin(k*pi()*.5)*thick*(.36+.21*sin(x*.222+v*8+t*2)+.072*sin(.041*x+t*2.3)) rad,
    u-edge side FROM sample
), tile AS (
 SELECT i,max(r5) lit,max(r6) tone,max(r7) val,max(r8) flick,max(r9) rng,max(v0) vc,max(side) lf,max(thick) th,
   'M'||string_agg(pt(xp,yp-rad),' ' ORDER BY j)||'L'||string_agg(pt(xp,yp+rad),' ' ORDER BY j DESC)||'Z' dstr FROM verts GROUP BY i
)
SELECT -76,string_agg(pf(dstr,case when lit<.29 then '#001825' when lit<.46 then '#013637' when lit<.73 then '#5198a1' when lit<.87 then '#71d6bf' else '#efffdc' end,
 (.054+.25*val)*(.52+.90*ease(.38,.89,vc))*ease(.0,.08,vc)*(1.-ease(.91,1.,vc))*
 (.37+.63*ease(-.47,.024,lf))/(1.+th*.045)),' ' ORDER BY i) FROM tile;
-- A few incandescent caustics retain the highlight inside the glass.
INSERT INTO paint
WITH ca AS (
 SELECT i,4*round(-11+488*r1) x, fract(r2-t*.17) v,r3,r5,r6,r7 FROM grain,lens WHERE i BETWEEN 7100 AND 8888
), px AS (
 SELECT *,face_x(x,bend,v) xx,face_y(c,ht,v) yy,
    sat(.23+.56*v+u-edge) br FROM ca JOIN sea USING (x)
)
SELECT -63,string_agg(el(xx,yy,.85+pow(r3,3)*13,.31+1.55*r6,'#e9ffda',br*r5*.71*ease(.0,.05,v)*(1.-ease(.96,1.,v))),' ' ORDER BY i)
FROM px;
-- BODY
INSERT INTO paint SELECT -44,'</g>';
-- Shadow thrown down the inside by the descending lip.
INSERT INTO paint
WITH segments AS (
 SELECT i, 'M'||string_agg(pt(x,l+1.),' ' ORDER BY x)||'L'||string_agg(pt(x+7.*i,l+3.+(17.+dh*.11)*i),' ' ORDER BY x DESC)||'Z' dstr
 FROM sea,range(1,10) dd(i) WHERE x%12=0 GROUP BY i
) SELECT -41,clipg('sea')||string_agg(pf(dstr,'#001925',.14*(1.-i*.094)),'' ORDER BY i)||'</g>' FROM segments;
-- SHADOW
INSERT INTO paint SELECT -35,pf(sheet,urlf('glass'),1)||pf(sheet,urlf('tint'),.64)||clipg('curl') FROM outlines;
-- Compressed specular bands roll over the crown into the curtain.
INSERT INTO paint
WITH s AS (
 SELECT x,c,l,dh,t,i,i/64. v FROM sea,range(65) rr(i) WHERE x%8=0
), place AS (
 SELECT *,c+dh*(v+sin(v*pi())*(.046*sin(.009*x+9*v-1.52*t)+.022*sin(.023*x+16*v+1.4*t)+.013*sin(.087*x-11*v+t*3))) yy
 FROM s
), pv AS (
 SELECT *,lead(yy) OVER (PARTITION BY x ORDER BY i) y2 FROM place
), ribbon AS (
 SELECT i,max(v) vc,'M'||string_agg(pt(x,yy),' ' ORDER BY x)||'L'||string_agg(pt(x,y2+.09),' ' ORDER BY x DESC)||'Z' body
 FROM pv WHERE i<64 GROUP BY i
)
SELECT -34,string_agg(
 pf(body,case when vc<.09 or vc>.86 then '#e8fff0' else '#002339' end,
 case when vc<.09 then .36*exp(-32.*vc) when vc>.86 then .47*exp(-22.*(1.-vc)) else
 .58*exp(-pow((vc-.68)/.22,2))+.31*exp(-pow((vc-.2)/.104,2)) end)
 ,'' ORDER BY i) FROM ribbon;
-- Threads of water accelerate as the sheet goes over. Their thickness and
-- colour change as they strain, separating into icy slivers near the tip.
INSERT INTO paint
WITH strands AS (
 SELECT i,4*round(-38+533*r1-13*t) x,4*(-38+533*r1-13*t) ax,
    fract(r2+t*(.53+.19*r9)) ph,
    .019+.47*pow(r3,1.51) len,.5+14*pow(r5,4.21) thick,
    r4,r6,r7,r8,r9,r10
 FROM grain,lens WHERE i BETWEEN 0 AND 4250
), sites AS (
 SELECT *,j/10. k,
   greatest(.0,ph+len*(j/10.-.5)) vv FROM strands JOIN sea USING(x),range(11) s(j)
), vert AS (
 SELECT *,ax-127*vv+16*vv*vv+dh*.116*sin(vv*pi())+sin(.014*x+vv*17+t*.7)*(3.4+2.*r8) xx,
     c+(ax-x)*dc+(dh+(ax-x)*(dl-dc))*pow(vv,1.22) yy,
     thick*sin(pi()*k)*(.5+.28*sin(.12*x+vv*13-t*2)+.15*sin(17.*r6+32.*vv+t*3.)) rr
 FROM sites
), dr AS (
 SELECT i,max(ph) p,max(thick) th,max(r4) tone,max(r6) lum,max(r8) gleam,max(dh) h,
  'M'||string_agg(pt(xx-rr,yy),' ' ORDER BY j)||'L'||string_agg(pt(xx+rr,yy),' ' ORDER BY j DESC)||'Z' dstr
 FROM vert GROUP BY i
)
SELECT -32,string_agg(pf(dstr,case when tone>.86 then '#fff6c8' when tone>.70 then '#ecffed' when tone>.536 then '#b3e3e7' when tone>.335 then '#217f89' else '#032334' end,
  (.068+.35*lum)*(.49+.51*ease(15.,172.,h))/(1.+th*.071)*ease(.0,.071,p)*(1.-ease(.934,1.,p))),'' ORDER BY i) FROM dr;
-- Pale curved filaments feather the outflung edge, where the
-- thinnest layer of water is separating from the face beneath.
INSERT INTO paint
WITH knots AS (
 SELECT i,x-44*ag xx,l-ag*ag*least(81.,dh*.20)*r5 yy,
    .2+.8*sat(dh/105.) strength,ag,r4,r5,r6,r7,r8,r10
 FROM (SELECT *,fract(r3+t*.86) ag,4*round(-30+552*r2) x FROM grain,lens WHERE i<3320) k JOIN sea USING(x)
)
SELECT -23,string_agg(ps(pm(xx,yy)||'q'||pt(1-r4*10.,4.+18*r8)||' '||pt(-5.-r5*18,9.+21*r8),
 case when r8>.39 then '#e1fff2' else '#579aa4' end, strength*(.18+.35*r10)*sin(ag*pi()),.71+pow(r7,3)*5.01),' ' ORDER BY i) FROM knots;
-- LIP
INSERT INTO paint SELECT -21,'</g></g>';
-- SPRAY. From weightless spindrift to the heavier falling beads.
-- A repeated packet has zero alpha at both ends of its flight.
CREATE OR REPLACE TEMP TABLE wind AS
WITH loc AS (
 SELECT i,4*round(-24+565*r1) x,fract(r2+t*(.853+.33*r4)) ag,
  r3,r4,r5,r6,r7,r8,r9,r10 FROM grain,lens WHERE i<9800
), jets AS (
 SELECT *,sat(.165+.85*falloff+.28*exp(-pow((u-edge)/.255,2))) lift,
   .37+.25*sin(x*.022+2.4*t)+.24*cos(x*.0105+t*1.12)+.055*sin(x*.081-t*4.08) gust
 FROM loc JOIN sea USING (x)
), swept AS (
 SELECT *,x-(49.+167*r5)*ag-154*ag*ag+27*ag*sin(11*ag+.035*x-1.5*t) xp,
   c-((65+360*pow(r3,1.81)+185*gust)*ag-211*ag*ag)*lift+ag*13*sin(12*r5+t*4.9) yp,
   (1.-ag)*(.5+.5*lift)*(.2+.8*sat(gust+.42))*(.52+.48*fullness) alp
 FROM jets
)
SELECT * FROM swept WHERE xp BETWEEN -253 AND 2194 AND yp BETWEEN -192 AND 784;
INSERT INTO paint
SELECT -97,string_agg(el(xp,yp,44.+125*r7,29+70*r6,case when u>.525 then urlf('fire') else urlf('haze') end,
      alp*.195*r9*ease(.0,.19,ag)),' ' ORDER BY i) FROM wind WHERE i<1010;
INSERT INTO paint
SELECT -96,string_agg(ps(pm(xp,yp)||'q'||pt(-43.*ag-12,-11.*lift)||' '||pt(-67.*ag-31,-21.*lift+8*ag),
   case when u>.42 then '#fffbd2' else '#edf8f1' end,
   .157*alp*r5*ease(0.,.35,ag),1.14+7.6*r10),' ' ORDER BY i) FROM wind WHERE i BETWEEN 1030 AND 2400;
INSERT INTO paint SELECT -16,ps(skyln,'#feffd3',.58,2.5)||ps(lipln,'#b8eded',.64,1.34) FROM outlines;
INSERT INTO paint
SELECT -15,string_agg(ps(pm(xp,yp)||'l'||pt(-.7-8*ag*r7,-(1.2+2.88*r4)*lift+3.*ag),
 case when u<.35 then '#ecfffc' else '#fff9cc' end,
 (.19+.76*r6)*alp*ease(.0,.055,ag),.66+pow(r10,4)*2.34),' ' ORDER BY i)
FROM wind WHERE i>1799;
-- Disrupted crest and landing edge. The shadowed side of each bead transitions
-- to sunlit flecks over the heart of the green face.
INSERT INTO paint
WITH beads AS (
 SELECT i,x,c,l,dh,drop_ratio,u,wet,fullness,falloff,ag,r5,r6,r7,r8,r9,r10,
      .20+.80*sat(drop_ratio*4.) sm, .24+.76*falloff strength
 FROM wind WHERE i<9000
)
SELECT -14,string_agg(
 CASE WHEN i%3=0 THEN
  el(x+7*sin(r5*8+9*ag),c+strength*(r8-.52)*25*ag,
  .56+3.8*r7,.48+2.65*r6,case when r5>.4 then '#f4ffdd' else '#e1f3ff' end,
  (.25+.62*r9)*strength*sin(pi()*ag))
 WHEN i%3=1 THEN
  ps(pm(x-28*ag,r5*2+l+sm*(3.4+86*r9)*ag*ag)||'l'||pt(-.76-3*r5,1.+(1.+10*r7)*sm*ag),
     case when r5>.56 then '#fffedc' else '#e0fff4' end,
  (.19+.80*r7)*sm*(1.-ag)*ease(.0,.04,ag),.81+pow(r10,3)*2.7)
 ELSE
  el(x+3.5*sin(r5*8+9*ag),l+sm*(r8-.62)*(24*ag+9*ag*ag),
  .57+3.31*r6,.72+3.23*r9,case when r6>.47 then '#e1fff2' else '#7fb7c7' end,sm*(.40+.59*r7)*sin(pi()*ag))
 END,' ' ORDER BY i) FROM beads;
-- CHOP. Perspective ocean under the lens. Spectral wave packets,
-- short capillary harmonics and reflected bands of light, sorted far to near.
CREATE OR REPLACE TEMP TABLE chop AS
WITH planes AS (
 SELECT d, pow((d+7)/95.,1.54) a,t,sx,cover,
        1.65/(pow((d+7)/95.,1.54)+.12) v FROM range(110) r(d),lens,eclipse
), proj AS (
 SELECT *, (x-972)*v/1260. u,
   626.+533*a-99*ease(960.,1695.,x)*exp(-4.5*(a-.19)) y0
 FROM planes,range(-126,2047,6) w(x)
), spec AS (
 SELECT *,
  1.94*u-5.4*v+3.58*t+4.4+.45*sin(1.26*v+2.7*u-1.1*t) j,
  4.25*u+6.3*v-4.6*t+2.5+.46*sin(2.8*v-2.65*u+1.51*t) k,
  10.95*u-12*v+5.43*t+3.5+.79*sin(4.9*v+1.2*u-2.2*t) l,
  19.*u+8*v-6.9*t+1.1*sin(3.1*u+4.3*v-1.81*t) m,
  32.*u+32.1*v-8.1*t+.75*sin(3.1*u+4*v-2.2*t) p,
  49.1*u-58.9*v+11.5*t+1.5*sin(8.7*v-12.05*u+2.87*t) r
 FROM proj
), projected AS (
 SELECT *, .535*sin(j)+.375*sin(k)+.205*sin(l)+.108*sin(m)+.064*cos(p)+.038*sin(r) vert,
    -2.889*cos(j)+2.36*cos(k)-2.46*cos(l)+.86*cos(m)-2.05*sin(p)-2.24*cos(r) nz,
    1.23*cos(j)+2.21*cos(k)+2.24*cos(l)+2.05*cos(m)-2.04*sin(p)+1.87*cos(r) nx,
    .52+.48*ease(0.,1.,1.-abs(x-sx)/455.) sun
 FROM spec
), pos AS (
 SELECT *,y0-(57*a+5)*vert yy,
    sat(.29+.077*nz-.014*abs(nx)+.09*vert+.045*sin(72*u-13*v-7*t)) refl,
    exp(-pow((x-sx-nx*21)/(45.+a*93),2))*(1.-cover) fire
 FROM projected
)
SELECT d,a,x,y0,yy,lead(yy) OVER (partition by d order by x) yr,
   round(13*refl+sat(.3+nz*.1)*fire*7)::int val,
   vert,fire,nx,nz,refl
FROM pos;
INSERT INTO paint SELECT 24,'<g filter="url(#water)">';
INSERT INTO paint
WITH ridges AS (
 SELECT *, .49*refl+.044*pow(greatest(0.,nz),.73)+fire*.409 spec
 FROM chop WHERE d>=26
), layers AS (
 SELECT d, 'M'||string_agg(pt(x,yy),' ' ORDER BY x) upper,
  'L'||string_agg(pt(x,yy+42),' ' ORDER BY x DESC)||'Z' deep,
  'L'||string_agg(pt(x,yy+3.+sat(spec*1.99)*(26+13*a)),' ' ORDER BY x DESC)||'Z' slope,
  'L'||string_agg(pt(x,yy+sat((spec-.14)*2.04)*(12+8*a)),' ' ORDER BY x DESC)||'Z' middle,
  'L'||string_agg(pt(x,yy+sat((spec-.43)*2.43)*(8+6*a)),' ' ORDER BY x DESC)||'Z' flash
 FROM ridges GROUP BY d
)
SELECT 25+d*.05,pf(upper||deep,'#031b2b',1)||
 pf(upper||slope,'#0e3746',.94)||pf(upper||middle,'#256271',.78)||
 pf(upper||flash,case when cover>=.995 then urlf('cold') else urlf('spark') end,.96)||
 case when cover BETWEEN .003 AND .995 then pf(upper||flash,urlf('cold'),cover) else '' end
FROM layers,eclipse;
INSERT INTO paint SELECT 32,'</g>';
-- MIDSEA. The specular threshold is narrow around the reflected sun.
-- Dawn becomes a green reflection as the crest passes in front.
INSERT INTO paint
WITH shine AS (
 SELECT *,sat((val-9.)*.17)*sat(.42+fire)*sat(1.13-a*.38) glitter
 FROM chop,lens,eclipse WHERE yr IS NOT NULL AND d>=26 AND val>=10 AND (x+13*d)%5=0
)
SELECT 34,string_agg(ps(pm(x,yy)||'l'||pt(3+10*glitter,least(2.,greatest(-2.,.3*(yr-yy)))),
 case when x>1320 AND cover<.6 then '#ffffec' else '#ade6de' end,
 glitter*(.52+.48*fire),.45+1.72*glitter),' ' ORDER BY d,x) FROM shine;
INSERT INTO paint
SELECT 36,el(sx,702,302,396,urlf('fire'),.33*(1.-cover))||
 el(314+116*t,891,1063,489,urlf('dim'),.32+.29*ease(.12,2.42,t)) FROM lens,eclipse;
INSERT INTO paint
WITH dots AS (
 SELECT *,sat((val-12.)*.21)*fire r FROM chop WHERE yr IS NOT NULL AND d>=26 AND val>=13 AND (x+31*d)%19=0
)
SELECT 37,string_agg(el(x,yy,6+33*r,4+13*r,urlf('flare'),.75*r)||el(x,yy,1+4*r,.45+2*r,'#ffffee',.94*r),' ' ORDER BY d,x)
FROM dots;
-- IMPACT. The keel of the sheet touches the trough on the left first.
-- The transverse propagation speed changes when the curtain catches up
-- with the opening. Lag is local time, in seconds, relative to contact.
CREATE OR REPLACE TEMP TABLE burst AS
WITH birth AS (
 SELECT x,u,t,b, t-greatest(3.657+.79*greatest(.0,u),3.55+(u-.363)/.154) age
 FROM sea WHERE t>=3.62 AND x BETWEEN -610 AND 2020
), local AS (
 SELECT *,1.-exp(-4.55*age) rise, ease(.0,2.85,age) fill,
    48.*sin(.014*x+3.82*age)+29.*cos(.036*x-5.35*t)+12.*sin(.067*x+5.6*t) warp,
    1.+.11*sin(.012*x-4.44*age)+.099*sin(.022*x+2.45*t)+.062*sin(.077*x-3.77*t) swell
 FROM birth WHERE age>=.0
)
SELECT *, b-51. y0,
   b-51.+(86.+153*age+29.*age*age+warp)*rise front,
   b-56.-(352.+46*fill+82*exp(-pow((age-.65)/.54,2)))*swell*rise cap
FROM local;
-- Windrows. A sequence of moving, rolling fronts. The lower bands rush
-- ahead of the wave and stretch laterally into long skeins as they occlude it.
CREATE OR REPLACE TEMP TABLE fan AS
WITH levels AS (
 SELECT *,j/13. dep FROM burst,range(14) tab(j)
), coords AS (
 SELECT *,x+dep*rise*(225+89*dep+52.*sin(.009*x+t*3.1+dep*4.7)) + 48*rise*sin(dep*8.4+x*.008+age*3.6) xx,
   (sin(x*.015+dep*7.1-3.7*t)+.63*cos(.031*x-dep*13.8+5.2*t)+.29*sin(.055*x+dep*33-6.7*t)
    +.22*sin(.094*x+dep*19+7*t)+.13*cos(.178*x-8.9*t+dep*33)) noiseh
 FROM levels
)
SELECT *,cap+dep*(front-cap) + rise*noiseh*(43.-dep*30) yy FROM coords;
-- Lagrangian rollers. A packet is carried through a forward arc and lifted
-- by the first aerated bore. Each successive row runs up towards the camera.
CREATE OR REPLACE TEMP TABLE froth AS
WITH packets AS (
 SELECT i,4*round(-130+585*r1) x,r2,r3,r4,r5,r6,r7,r8,r9,r10
 FROM grain WHERE i<4890
), swirls AS (
 SELECT *, (2.52+1.5*r4)*age+6.283*r3 ang,
   (24+65*r5)*rise radius,
   .36+.70*r7 ar,
   (CASE WHEN i<910 THEN 29+60*r6 WHEN i<1920 THEN 16+32*r6 ELSE 4+20*r6 END)*
    (.76+r2*.48)*pow(rise,.71) rr
 FROM packets JOIN burst USING(x)
)
SELECT i,r2,r3,r4,r5,r6,r7,r8,r9,r10,age,rise,fill,
   x+radius*cos(ang)+rise*24.*sin(.015*x+2.2*age)+age*(41*r2-21)+r2*rise*(225+89*r2+52.*sin(.009*x+t*3.1+r2*4.7)) xp,
   cap+(front-cap)*r2 + radius*sin(ang)*sat(r2*7.) + rise*24*sin(ang*.43+.024*x)+.18*rr yp,
   rr,rr*ar yy,
   floor(5.2*r2) layer
FROM swirls;
-- Shadow of the oncoming white water, followed by a veil of fine backlit spray.
INSERT INTO paint
SELECT 39,string_agg(el(x+254*rise,front,170,85*rise,urlf('dim'),.42*rise)||
 el(x,cap,182,197*rise,urlf('haze'),.18*rise),' ' ORDER BY x)
FROM burst WHERE x%52=0;
INSERT INTO paint
SELECT 39.05,string_agg(el(x+rise*(300+42*sin(.016*x-age*2.8)),front+rise*19.,rise*173.,rise*109.,urlf('wash'),.71*rise),' ' ORDER BY x)
FROM burst WHERE x%28=0;
INSERT INTO paint
SELECT 39.1,'<g filter="url(#foam)">'||
 pf('M'||string_agg(pt(xx,yy),' ' ORDER BY x) FILTER(WHERE j=0)||'L'||
 string_agg(pt(xx,yy),' ' ORDER BY x DESC) FILTER(WHERE j=13)||'Z',urlf('ebb'),1)
FROM fan;
INSERT INTO paint
WITH curl AS (
 SELECT j,'M'||string_agg(pt(xx,yy),' ' ORDER BY x)||'L'||
 string_agg(pt(xx+rise*85,yy+(108+16*noiseh)*rise),' ' ORDER BY x DESC)||'Z' rib
 FROM fan WHERE j<13 GROUP BY j
)
SELECT 39.2+(.065*j),pf(rib,case when j%2=0 then urlf('comber') else urlf('fringe') end,.87) FROM curl;
INSERT INTO paint
SELECT 39.23+.065*floor(r2*12),string_agg(el(xp,yp,rr,yy,case
 when i>=1910 and r8>.39 then urlf('silver')
 when i>=910 and r9>.43 then urlf('milk')
 when r8>.58 then urlf('pearl') else urlf('spume') end,
  ease(.0,.10,age)*case when i<910 then .71 when i<1920 then .75 else .68 end),
 '' ORDER BY i)
FROM froth WHERE xp BETWEEN -198 AND 2090 AND yp BETWEEN -190 AND 1310 AND rr>.16
GROUP BY floor(r2*12);
INSERT INTO paint
SELECT 40.2,pf('M'||string_agg(pt(xx,yy),' ' ORDER BY x) FILTER(WHERE j=0)||'L'||
 string_agg(pt(xx+85*rise,yy+103*rise),' ' ORDER BY x DESC) FILTER(WHERE j=12)||'Z',urlf('deep'),1)||'</g>'
FROM fan;
-- Splintering plumes lead the pale water. New jets leave the rising cap
-- and trail down to the mass of water.
INSERT INTO paint
WITH origin AS (
 SELECT 4*round(-38+474*r1) x,i,r2,r3,r4,r5,r6,r7,r8 FROM grain WHERE i BETWEEN 15412 AND 15920
), flight AS (
 SELECT *,age-pow(r2,1.17)*2.11 dt,(r3-.52)*265. vx
 FROM origin JOIN burst USING(x)
), tip AS (
 SELECT *,x+vx*dt-121*dt*dt tx,cap+35-(153+284*r4)*dt+320*dt*dt ty,
    .5+pow(r7,2)*19*rise wd
 FROM flight WHERE dt BETWEEN .001 AND .93
)
SELECT 41,string_agg(pf(pm(x-2*wd,cap+172)||'Q'||pt(tx+21*dt-wd,ty+39)||' '||pt(tx,ty)||
  'Q'||pt(tx+14*dt+wd,ty+59)||' '||pt(x+wd*3,cap+195)||'Z',urlf('jet'),
  (.10+.27*r8)*sin(dt/.93*pi())*rise),' ' ORDER BY i)
FROM tip;
-- Torn ribbons and ballistic spray thrown straight up at the foot of the
-- falling sheet. Subsequent smaller jets are advected towards the lens.
CREATE OR REPLACE TEMP TABLE jets AS
WITH drops AS (
 SELECT i,4*round(-114+580*r1) x,
    pow(r2,2.62)*2.42 lag,r3,r4,r5,r6,r7,r8,r9,r10
 FROM grain
), active AS (
 SELECT *,age-lag dt, (1.-exp(-4.96*lag)) vent,
    ease(.0,1.91,lag) linger, 1.27+.68*r9 life,
    860.+500*r5+106.*sin(.030*x+3.5*lag) speed,
    534*(r3-.25)+57.*sin(.031*x+6.1*r5) vx
 FROM drops JOIN burst USING(x) WHERE age>lag AND age-lag<1.96
), traj AS (
 SELECT *,x+dt*vx-115*dt*dt+linger*216+13*sin(.023*x+9.4*dt)*dt xp,
  y0-(y0-cap)*vent*r8+(145*lag)*r4 -dt*speed*(1.-.20*linger)+720*dt*dt yp,
  (vx-230*dt)/56. dx,
  (1440*dt-speed*(1.-.2*linger))/68. dy,
  ease(.0,.093,dt)*(1.-ease(.42,1.0,dt/life)) alpha
 FROM active
)
SELECT * FROM traj WHERE xp BETWEEN -200 AND 2010 AND yp BETWEEN -140 AND 1220 AND alpha>.005;
INSERT INTO paint
SELECT 42,string_agg(
 CASE WHEN i<830 THEN
    el(xp,yp,22+102*r6,27.+117*r7,urlf('haze'),alpha*(.021+.084*r10))
 WHEN i<2950 THEN
    ps(pm(xp,yp)||'l'||pt(dx*3*r4,dy*3*r4),case when r9>.51 then '#f3fff7' else '#a8c4cb' end,
    alpha*(.071+.28*r7),1.+12.6*pow(r10,2))
 ELSE
   ps(pm(xp,yp)||'l'||pt(dx*r6,dy*r6),case when r9>.28 then '#fffde9' else '#b7e3f2' end,
    alpha*(.26+.71*r7),.66+3.04*pow(r10,4))
 END,' ' ORDER BY i) FROM jets;
-- Small whorls shedding pearls at the front of each moving foam cell.
INSERT INTO paint
SELECT 44,string_agg(el(xp+rr*.37,yp-yy*.61,rr*.83,yy*.66,urlf('haze'),rise*(.085+.21*r4)),' ' ORDER BY i)
FROM froth WHERE i BETWEEN 910 AND 3820;
INSERT INTO paint
WITH bits AS (
 SELECT i,j,age,rise,r7,r8,r9,r10,
    xp+rr*(.41+.64*sin(j*6.*r7+age*3.1)) xx,
    yp-yy*(.71+.45*cos(j*5.*r8+age*3.1)) yh
 FROM froth,range(3) g(j) WHERE i>1810 AND rr>1
)
SELECT 46,string_agg(el(xx,yh,.69+3.01*r9,.67+2.57*r10,case when r10>.37 then '#f8ffef' else '#8caeb7' end,
 (.28+r7*.57)*rise),' ' ORDER BY i,j)
FROM bits;
-- Skeins run ahead along the foot. The last ripples are still visible beneath them.
INSERT INTO paint
WITH loc AS (
 SELECT 4*round(-140+590*r1) x,i,r3,r4,r5,r6,r7,r8,r9,r10
 FROM grain WHERE i BETWEEN 3000 AND 11900
), pulse AS (
 SELECT *,fract(age*(.68+r8*.47)+r3) ph
 FROM loc JOIN burst USING(x)
), wash AS (
 SELECT *,x+(242+r5*179+ph*85)*rise xx,front+(35.+327.*(r4-.5)+109*ph)*rise yy,
   rise*sin(ph*pi())*r7 rr
 FROM pulse
)
SELECT 48,string_agg(
 CASE WHEN i<4510 THEN el(xx,yy,12.+61*rr,6.+30*rr,urlf('haze'),rr*.19)
 WHEN i<5570 THEN
  ps(pm(xx,yy)||'q'||pt(11+16*rr,-7*r9)||' '||pt(22+47*rr,5*r5),'#cce6e3',rr*.39,.67+r6*2.15)
 ELSE
  el(xx,yy,.78+3.29*r9,.51+2.27*r6,case when r10>.37 then '#f1fff3' else '#aadfff' end,.85*rr) END,
 ' ' ORDER BY i) FROM wash WHERE yy<1180;
-- IMPACT
-- FOREGROUND
-- GLARE. Sunshine skirts the ridge, then drops out of sight.
INSERT INTO paint SELECT 112,el(sx,sy,393,373,urlf('fire'),.42*(1.-cover))||
 el(sx-235,sy-78,719,494,urlf('flare'),.21*(1.-ease(3.67,5.22,t)))||
 box(-140,-130,2200,1380,urlf('fall'),.86) FROM lens,eclipse;
-- GLARE
INSERT INTO paint SELECT 200,'</g>';
SELECT '<svg xmlns="http://www.w3.org/2000/svg" width="'||w||'" height="'||h||'" viewBox="0 0 1920 1080">'||coalesce((SELECT string_agg(mark,'' ORDER BY z) FROM paint),'')||'</svg>' FROM lens;
