-- MONSOON MATINEE  /  Matinee house, Bombay
-- Coordinates in the artwork are 1600 x 900. The optical centre is above
-- the road at (626,412) with a 1000-unit focal length and 615 mm eye height.
CREATE MACRO num(n0) AS printf('%.2f', n0::DOUBLE);
CREATE MACRO pt(xx,yy) AS (num(xx)||' '||num(yy)||' ');
CREATE MACRO sat(n0) AS least(1.,greatest(0.,n0));
CREATE MACRO rnd(seed0) AS ((hash((seed0)::BIGINT)%16777216)::DOUBLE/16777216);
CREATE MACRO op(aa) AS (' opacity="'||printf('%.3f',sat(aa)::DOUBLE)||'"');
CREATE MACRO fill(cc) AS (' fill="'||cc||'"');
CREATE MACRO edge(cc,sw) AS (' stroke="'||cc||'" stroke-width="'||num(sw)||'"');
CREATE MACRO shape(dd,cc,aa) AS ('<path d="'||dd||'"'||fill(cc)||op(aa)||'/>');
CREATE MACRO pen(dd,cc,sw,aa) AS ('<path d="'||dd||'" fill="none"'||edge(cc,sw)||op(aa)||'/>');
CREATE MACRO seg(xx,yy,ex,ey,cc,sw,aa) AS pen('M'||pt(xx,yy)||'L'||pt(ex,ey),cc,sw,aa);
CREATE MACRO disk(xx,yy,rx,ry,cc,aa) AS ('<ellipse cx="'||num(xx)||'" cy="'||num(yy)||'" rx="'||num(rx)||'" ry="'||num(ry)||'"'||fill(cc)||op(aa)||'/>');
CREATE MACRO box(xx,yy,ww,hh,cc,aa) AS ('<rect x="'||num(xx)||'" y="'||num(yy)||'" width="'||num(ww)||'" height="'||num(hh)||'"'||fill(cc)||op(aa)||'/>');
CREATE MACRO grp(xx,yy,ss) AS ('<g transform="translate('||pt(xx,yy)||') scale('||num(ss)||')">');
CREATE MACRO rot(xx,yy,theta0) AS ('<g transform="rotate('||num(theta0)||' '||pt(xx,yy)||')">');
CREATE MACRO stopc(kk,cc,aa) AS ('<stop offset="'||num(kk)||'" stop-color="'||cc||'" stop-opacity="'||num(aa)||'"/>');
CREATE MACRO grad(gid,pts,stops) AS ('<linearGradient id="'||gid||'" '||pts||'>'||stops||'</linearGradient>');
CREATE MACRO vert(gid,stops) AS grad(gid,'x1="0%" y1="0%" x2="0%" y2="100%"',stops);
CREATE MACRO hor(gid,stops) AS grad(gid,'x1="0%" y1="0%" x2="100%" y2="0%"',stops);
CREATE MACRO glow(gid,cc) AS ('<radialGradient id="'||gid||'">'||stopc(0,cc,.94)||stopc(.13,cc,.66)||stopc(.36,cc,.28)||stopc(.68,cc,.08)||stopc(1,cc,0)||'</radialGradient>');
CREATE MACRO quad2(xa,ya,xb,yb,xc,yc,xd,yd) AS ('M'||pt(xa,ya)||'L'||pt(xb,yb)||pt(xc,yc)||pt(xd,yd)||'Z');
CREATE TABLE shaders AS SELECT
 vert('storm',stopc(0,'#12213f',1)||stopc(.4,'#26608a',1)||stopc(.74,'#74bbcf',1)||stopc(1,'#b6dce0',1))||
 vert('cloud',stopc(0,'#131e38',.9)||stopc(1,'#255375',0))||
 vert('mist',stopc(0,'#71c6e4',0)||stopc(.74,'#72b7db',.23)||stopc(1,'#89cedc',.77))||
 vert('walls',stopc(0,'#0c1324',1)||stopc(.7,'#1e3852',1)||stopc(1,'#0c1425',1))||
 vert('tile',stopc(0,'#0b1a2b',1)||stopc(.45,'#263b4b',1)||stopc(1,'#081527',1))||
 vert('lit',stopc(0,'#a7330a',1)||stopc(.19,'#f98f30',1)||stopc(.64,'#ffcc64',1)||stopc(1,'#af4916',1))||
 vert('lit2',stopc(0,'#fffad4',1)||stopc(.25,'#ffdc81',1)||stopc(.73,'#f58b37',1)||stopc(1,'#a03727',1))||
 vert('portico',stopc(0,'#2b1419',1)||stopc(.5,'#964225',1)||stopc(.9,'#fac360',1)||stopc(1,'#351819',1))||
 hor('pier',stopc(0,'#1e1a25',1)||stopc(.09,'#b16a38',1)||stopc(.17,'#744026',1)||stopc(.36,'#392626',1)||stopc(.7,'#131825',1)||stopc(.94,'#412525',1)||stopc(1,'#e6a455',1))||
 hor('marq',stopc(0,'#531f18',1)||stopc(.045,'#b96423',1)||stopc(.16,'#772717',1)||stopc(.42,'#57201a',1)||stopc(.58,'#451622',1)||stopc(.81,'#9d331e',1)||stopc(1,'#571725',1))||
 vert('tarpR',stopc(0,'#451623',1)||stopc(.19,'#963131',1)||stopc(.6,'#691826',1)||stopc(.85,'#cd4228',1)||stopc(1,'#463038',1))||
 vert('tarpT',stopc(0,'#12202f',1)||stopc(.38,'#105561',1)||stopc(.88,'#198485',1)||stopc(1,'#174554',1))||
 vert('tarpG',stopc(0,'#7a3728',1)||stopc(.28,'#cd6d2b',1)||stopc(.85,'#fb9a3c',1)||stopc(1,'#963822',1))||
 vert('shade',stopc(0,'#090f20',1)||stopc(.6,'#37212c',1)||stopc(1,'#0d1220',1))||
 vert('road',stopc(0,'#4182a1',1)||stopc(.13,'#29536e',1)||stopc(.36,'#142942',1)||stopc(.68,'#0e1c30',1)||stopc(1,'#071222',1))||
 vert('pool',stopc(0,'#145884',.17)||stopc(.6,'#3877aa',.37)||stopc(1,'#265875',.08))||
 vert('shadow',stopc(0,'#040915',.97)||stopc(.36,'#050b16',.82)||stopc(.75,'#071220',.56)||stopc(1,'#020811',0))||
 vert('shine',stopc(0,'#fff6c0',.03)||stopc(.35,'#fff9c7',.5)||stopc(1,'#ffc05e',0))||
 glow('teal','#3fe5f5')||glow('aqua','#74c8ee')||glow('misty','#b6e6ee')||glow('ochre','#ff931b')||glow('amber','#ff5d0a')||glow('gold','#ffbd37')||glow('lemon','#fff194')||glow('pearl','#fffadf')||glow('dark','#030a19')||glow('red','#ff371c')||glow('violet','#8457cb')||
 '<radialGradient id="vin" r=".71"><stop offset=".48" stop-color="#000818" stop-opacity="0"/><stop offset=".82" stop-color="#000716" stop-opacity=".16"/><stop offset="1" stop-color="#000512" stop-opacity=".53"/></radialGradient>'||
 '<radialGradient id="whitebulb"><stop offset=".1" stop-color="#fff"/><stop offset=".69" stop-color="#fffccc"/><stop offset="1" stop-color="#ffb42e"/></radialGradient>' svg;

-- Static backplate and long-lens atmosphere. One table per set and one
-- ordered row per drawable. Depth increases from sky toward the lens.
CREATE TABLE stage(z DOUBLE, svg VARCHAR);
INSERT INTO stage VALUES
 (0,box(0,0,1600,470,'url(#storm)',1)||disk(638,321,351,280,'url(#misty)',.83)||
 shape('M0 0H1600V217Q1002 199 826 118C774 101 738 166 680 143C571 105 495 201 332 193L0 261Z','url(#cloud)',.71));
INSERT INTO stage
SELECT 1+i*.0001,disk(600+540*(rnd(i)-.5),(-20+260*rnd(i+700)),45+210*rnd(i+8),16+55*rnd(i+500),'url(#dark)',.1+.26*rnd(i+39))
FROM range(80) a(i);
INSERT INTO stage
SELECT 2+i*.0001,box(x,hy,b,460-hy,'#315d7c',.37)||box(x+8,hy-10,6,13,'#25425e',.35)||seg(x+14,hy,x+14,hy-32,'#1a3954',.7,.38)
FROM (SELECT i,418+17*i x, 260+rnd(i+557)*111 hy,21+36*rnd(i) b FROM range(28) a(i));
INSERT INTO stage
SELECT 3+i*.0001,box(475+rnd(i+222)*295,345+80*rnd(i),1+rnd(i)*5,3.5,'#ffd581',.18+.43*rnd(i+40)) FROM range(140) a(i);
INSERT INTO stage VALUES(4,box(0,156,1600,285,'url(#mist)',.72));

-- Street elevations. Bounds at left and right correspond to the same
-- coordinates at the horizon. Wet concrete, jalousies, lights and balconies.
CREATE TABLE block AS
SELECT i,j, 626+j*(112*pow(1.56,i)) xa,626+j*(65*pow(1.56,i)) xb,
  (112*pow(1.56,i))/400 s, 0.88+rnd(957+i*j)*.59 ht FROM range(6) a(i), (VALUES(-1),(1)) b(j);
CREATE MACRO byy(x0,k0) AS (412+k0*abs(x0-626));
CREATE MACRO facade(xa0,xb0,k1,k2) AS quad2(xa0,byy(xa0,k1),xb0,byy(xb0,k1),xb0,byy(xb0,k2),xa0,byy(xa0,k2));
INSERT INTO stage
SELECT 7+4*i+j*.01,shape(facade(xa,xb,-ht,.189),'url(#walls)',1)||
 shape(quad2(xb,byy(xb,-ht),xb-41*j*s,byy(xb,-ht)+2*s,xb-41*j*s,433,xb,byy(xb,.18)),'#0d1b31',1)||
 shape(facade(xa,xb,-ht,-ht+.032),'#101526',1)||seg(xb,byy(xb,-ht),xb-43*j*s,byy(xb,-ht)+s,'#171f31',5*s,1)||
 box(xb-27*j*s-11*s,byy(xb,-ht)-19*s,22*s,s*20,'#182838',1)||
 seg(xb-25*j*s,byy(xb,-ht),xb-25*j*s,byy(xb,-ht)-62*s,'#112438',1.4*s,.88)
FROM block;
INSERT INTO stage
SELECT 8+4*i+j*.01+w*.0001+f*.00001,
 shape(facade(a1,b1,ka,kb),'#081222',.86)||
 shape(facade(a2,b2,ka+.019,kb-.008),CASE WHEN r>.87 THEN 'url(#lit)' WHEN r>.65 THEN '#3f768a' ELSE '#142438' END,.39+.55*rnd(numid+13))||
 seg(a2,byy(a2,ka+.007),a2,byy(a2,kb),'#547184',1.2*s,.72)||
 seg((a2+b2)/2,byy((a2+b2)/2,ka),(a2+b2)/2,byy((a2+b2)/2,kb),'#101628',2*s,.9)||
 shape(facade(a1,b1,ka+.06,ka+.068),'#091526',.94)||
 shape(facade(a1,b1,kb,kb+.025),'#0b1528',1)||
 shape(facade(a1,b1,ka-.006,ka+.003),'#47677e',.82)
FROM (SELECT *, -ht+.11+f*.315 ka,-ht+.32+f*.315 kb,
 xa+(xb-xa)*(.04+w*.241) a1,xa+(xb-xa)*(.23+w*.241) b1,
 xa+(xb-xa)*(.057+w*.241) a2,xa+(xb-xa)*(.216+w*.241) b2,
 i*141+j*67+f*19+w numid, rnd(i*141+j*67+f*19+w) r
FROM block,range(4) a(w),range(4) b(f)) WHERE kb<-.08;
INSERT INTO stage
SELECT 9+4*i+f*.0001+j*.01,
 shape(facade(xa-j*12*s,xb-j*12*s,ky,ky+.031),'#0b1425',1)||
 seg(xa-j*12*s,byy(xa-j*12*s,ky),xb-j*12*s,byy(xb-j*12*s,ky),'#5a859a',1.7*s,.9)||
 seg(xa-j*12*s,byy(xa-j*12*s,ky-.08),xb-j*12*s,byy(xb-j*12*s,ky-.08),'#070e1f',2.2*s,.88)||
 string_agg(seg(x,byy(x,ky-.08),x,byy(x,ky),'#0b1730',1.6*s,.93),'' ORDER BY n)
FROM (SELECT *, -ht+.34+f*.315 ky, xa-j*12*s+(xb-xa)*n/20 x FROM block,range(4) b(f),range(21) r(n)) WHERE ky<-.06 GROUP BY i,s,xa,xb,ky,f,j;
INSERT INTO stage
SELECT 10+4*i+j*.01,box(least(xa,xb-j*43*s),-50,abs(xa-xb)+43*s,495,'url(#mist)',greatest(.03,.79-.20*i))
FROM block WHERE i<=3;
-- Fronds and stems seen against the opening in the storm.
CREATE TABLE palms AS SELECT * FROM (VALUES (0,593.,345.,.64,-8.),(1,746.,273.,1.11,18.),(2,547.,213.,1.48,-27.),(3,789.,106.,2.1,24.),(4,405.,66.,2.72,-33.)) t(k,x,y,s,lean);
INSERT INTO stage SELECT 17+k+.01,pen('M'||pt(x+lean,443)||'Q'||pt(x+lean*1.6,y+40*s)||pt(x,y),'#122638',4.9*s,.63)||disk(x,y,9*s,4*s,'#0e273b',.76) FROM palms;
INSERT INTO stage
SELECT 17+k+.02+.0001*i,pen('M'||pt(x,y)||'Q'||pt(cx,cy)||pt(ex,ey),'#112d42',1.4*s,.78)||
 string_agg(shape('M'||pt(wx,wy)||'q'||pt(fx/2,fy/2-3*s)||pt(fx,fy)||'Q'||pt(wx+fx*.5-3*s,wy+fy*.44)||pt(wx,wy),'#0c253b',.52+rnd((k*12+i)*40+n)*.42),'' ORDER BY n)
FROM (SELECT *,x*(1-u)^2+cx*2*u*(1-u)+ex*u*u wx,y*(1-u)^2+cy*2*u*(1-u)+ey*u*u wy,
 (CASE WHEN n%2=0 THEN 1 ELSE -1 END)*s*(4+12*rnd(n*103+i))*(1-u*.63) fx,
 (3+17*rnd(n*13+k*71+i))*s*(1-u*.52) fy
FROM (SELECT *,n/27. u, x+s*27*cos(i*2.4) cx,y-s*(22+19*sin(i*2.4)) cy,x+s*53*cos(i*2.4) ex,y+s*(11-41*sin(i*2.4)) ey
FROM palms,range(11) f(i),range(27) l(n)))
GROUP BY k,i,x,y,s,cx,cy,ex,ey;
INSERT INTO stage VALUES(22.95,box(0,74,1600,380,'url(#mist)',.43));
-- Telephone and trolley cables.
INSERT INTO stage
SELECT 28+i*.01,pen('M'||pt(xa,ya)||'Q'||pt((xa+xb)/2,(ya+yb)/2+dip)||pt(xb,yb),'#0b182a',wt,.78)
FROM (VALUES (0,112,1,968,93,217,2.1),(1,108,-30,959,97,215,1.3),(2,114,-3,950,70,154,.9),(3,470,206,975,48,151,1.5),(4,470,218,975,94,112,2.3),(5,469,234,780,264,65,1.3),(6,204,112,469,238,60,2.9),(7,202,119,471,240,79,1.1),(8,529,296,810,342,73,1.3),(9,504,264,810,333,93,.95),(10,0,23,469,225,87,1.45),(11,192,85,470,212,112,1.65),(12,491,189,848,179,101,.8)) v(i,xa,ya,xb,yb,dip,wt);
INSERT INTO stage VALUES
(28.7,shape('M467 176L473 177L480 456H470Z M463 190H484V195H463Z M454 219H495V224H454Z M466 236H481V245H466Z','#101b2a',.93)||
 pen('M470 242V228Q469 214 484 213L518 212L532 221M480 214L471 236','#101928',2.7,1)||
 shape('M514 219L531 216L545 222L541 226L512 225Z','#102238',1)||
 disk(528,225,11,2,'#d8fbff',.94)||disk(528,226,92,76,'url(#aqua)',.83)||
 shape('M500 342L520 225L537 225L578 374Z','url(#mist)',.14));
INSERT INTO stage
SELECT 28.8+n*.0001,disk(461+7*n,217,2,4.4,'#0a1321',1)||seg(460+7*n,215,459+7*n,222,'#131829',1.6,1) FROM range(5) t(n);
-- Market under canvas, strings of garlands and brass trays.
CREATE TABLE stall AS
SELECT *, bx-ax len, (626-ax)/560. ss, 412+(626-ax)*.218 ya,412+(626-bx)*.218 yb,
  412-(626-ax)*rat yy, 412-(626-bx)*rat yz
FROM (VALUES (0,510,567,.53,'url(#tarpR)','#83141d','#ffb96b'),
 (1,449,524,.39,'url(#tarpG)','#922c15','#fc7931'),(2,351,465,.35,'url(#tarpR)','#5c1223','#eb6f39'),
 (3,220,378,.27,'url(#tarpT)','#0f3346','#42caca'),(4,-98,259,.242,'url(#tarpR)','#591825','#ff874a')) a(i,ax,bx,rat,fab,trimc,rc);
INSERT INTO stage
SELECT 30+3*i,
 shape(facade(ax,bx,-rat,.212),'url(#shade)',1)||
 shape(facade(ax+3*ss,bx-4*ss,-rat+.018,.066),'url(#lit)',.69)||
 shape(facade(ax+7*ss,bx-9*ss,-rat+.02,.038),'url(#shade)',.89)||
 seg(ax,ya,bx,yb,'#182836',13*ss,1)||seg(ax,ya-2*ss,bx,yb-2*ss,'#5698a1',2*ss,.8)||
 disk((ax+bx)/2,yy+35*ss,210*ss,121*ss,'url(#amber)',.53)
FROM stall;
INSERT INTO stage
SELECT 30.02+3*i+n*.0001,
 seg(x,y,x+ss*2,y+51*ss,'#141321',ss*1.7,1)||
 disk(x,y+54*ss,ss*8,ss*17,cc,.89)||
 disk(x+1.3*ss,y+48*ss,ss*4,ss*8,'#ea712f',.69)
FROM (SELECT *, ax+len*r x,yy+(yz-yy)*r+ss*20 y,CASE WHEN n%5=0 THEN '#ffba32' WHEN n%3=0 THEN '#813d1e' ELSE '#a63818' END cc
FROM stall,(SELECT n,n/21. r FROM range(21) a(n))) WHERE rnd(i*31+n)>.34;
INSERT INTO stage
SELECT 30.05+3*i,
 shape('M'||pt(ax,ya-91*ss)||'L'||pt(bx,yb-58*ss)||pt(bx,yb-5*ss)||pt(ax,ya-5*ss)||'Z','#10101c',1)||
 seg(ax,ya-86*ss,bx,yb-55*ss,'#ea8e44',3*ss,1)||
 seg(ax,ya-66*ss,bx,yb-43*ss,'#f27027',4*ss,.55)||
 seg(ax,ya-24*ss,bx,yb-18*ss,'#a45b25',4*ss,.52)
FROM stall;
INSERT INTO stage
SELECT 30.1+3*i+n*.00001,
 disk(xx,yy,ss*4.5,ss*4.2,cc,.94)||disk(xx+1.4*ss,yy-2*ss,1.8*ss,.95*ss,'#ffd670',.91)
FROM (SELECT n,i,ax+len*p xx,ya+(yb-ya)*p-ss*(90-32*p+17*rnd(n+139)*abs(cos(p*11))) yy, ss,
 CASE WHEN floor(p*8)%3=0 THEN '#ad3314' WHEN n%5=0 THEN '#f8a21d' WHEN floor(p*8)%3=1 THEN '#dd7219' ELSE '#4a531f' END cc
FROM stall,(SELECT n,rnd(n*43+17) p FROM range(172) a(n))) WHERE xx>0;
INSERT INTO stage
SELECT 30.2+3*i+n*.0001,
 seg(xx,y,xx,y+dropy-3*ss,'#131a2a',ss*2,1)||
 shape('M'||pt(xx-12*ss,y+dropy)||'q'||pt(12*ss,-21*ss)||pt(24*ss,0)||'Z','#362126',1)||
 disk(xx,y+dropy,76*ss,67*ss,'url(#amber)',.8)||disk(xx,y+dropy,41*ss,35*ss,'url(#gold)',.9)||
 disk(xx,y+dropy,15*ss,14*ss,'url(#pearl)',.94)||disk(xx,y+dropy,5*ss,6.5*ss,'url(#whitebulb)',1)
FROM (SELECT *,ax+len*r xx,yy+(yz-yy)*r y,(40+24*rnd(n+i*10))*ss dropy
FROM stall,(SELECT n,(n+.45)/4 r FROM range(4) a(n)));
INSERT INTO stage
SELECT 30.3+3*i,
 seg(bx-13*ss,yz-23*ss,bx-10*ss,yb,'#101520',6*ss,1)||
 seg(bx-12*ss,yz-23*ss,bx-8*ss,yb,'#a9b3b4',1.3*ss,.7)||
 shape(quad2(ax-30*ss,yy-112*ss,bx-60*ss,yz-61*ss,bx,yz,ax,yy),fab,1)||
 pen('M'||pt(ax-30*ss,yy-112*ss)||'L'||pt(bx-60*ss,yz-61*ss)||pt(bx,yz),'#83b8cc',2.8*ss,.86)||
 pen('M'||pt(ax,yy)||'Q'||pt(ax+len*.55,(yy+yz)*.5+17*ss)||pt(bx,yz),'#101829',6*ss,1)
FROM stall;
INSERT INTO stage
SELECT 30.4+3*i+n*.0001,
 shape(quad2(xl,yl,xl+len*.054,yl+(yz-yy)*.054,xx+len*.06,y,xx,y),CASE WHEN n%2=0 THEN '#fcbda0' ELSE '#12172a' END,.14+.15*rnd(n+21*i))||
 pen('M'||pt(xl,yl)||'Q'||pt((xl+xx)*.5-7*ss,(yl+y)*.5+1.5*ss)||pt(xx,y),'#b9d4d3',1.1*ss,.57)||
 shape('M'||pt(xx,y-ss*1.5)||'l'||pt(len*.101,(yz-yy)*.101)||'q'||pt(-len*.043,ss*(27+7*rnd(i+n)))||pt(-len*.101,-(yz-yy)*.101)||'Z',trimc,1)||
 seg(xx,y,xx+len*.101,y+(yz-yy)*.101,rc,1.9*ss,.94)
FROM (SELECT *,ax+len*r xx,yy+(yz-yy)*r+sin(r*pi())*6*ss y,ax-30*ss+(len-30*ss)*r xl,yy-111*ss+(yz-yy+50*ss)*r yl
FROM stall,(SELECT n,n*.1 r FROM range(10) a(n)));
-- Wet old picture palace, ribs rising behind the curved marquee.
INSERT INTO stage VALUES(46,
 shape('M851 327V75L876 65V31L901 25V2L929-7H1600V566L875 463Z','url(#tile)',1)||
 shape('M851 324L851 80L896 61L896 255Z','#0b1628',1)||
 shape('M863 228V86L878 81V260Z','#ff882d',.62)||
 seg(852,83,852,245,'#54b6ce',3.2,.81)||seg(857,74,857,236,'#16283c',2.4,1)||
 shape('M885 230V44L914 35V195Z','#18283a',1)||
 seg(888,39,888,215,'#ff983e',3.1,.83)||seg(895,37,895,205,'#f5ca65',1.6,.79));
INSERT INTO stage
SELECT 46.1+i*.0001,
 shape('M'||pt(x,210)||'V'||num(y)||'l13 -5V205Z',CASE WHEN i%3=0 THEN 'url(#lit)' WHEN i%3=1 THEN '#45292c' ELSE '#c0461d' END,.87)||
 seg(x+1,y,x+1,210,'#ffc051',1.5,.85)||seg(x+8,y+1,x+8,210,'#15192b',3.5,.76)||
 seg(x,y,x+14,y-4,'#fadd88',1.5,.84)||disk(x,111,25,161,'url(#amber)',.4)
FROM (SELECT i,913+18*i x,44-12*i+23*(i%3) y FROM range(29) n(i));
-- Cinema entrance: reflections in doors, ticket windows, fluted columns.
INSERT INTO stage VALUES(47,
 shape(facade(865,1620,-.34,.177),'#1e1a28',1)||shape(facade(870,1620,-.29,.146),'url(#lit)',.91));
CREATE TABLE doors AS SELECT i,626+241*pow(1.132,i) xa,626+241*pow(1.132,i+1) xb,241*pow(1.132,i)/606 s FROM range(12) a(i);
INSERT INTO stage
SELECT 47.1+i*.001,
 shape(facade(xa,xb,-.32,.142),'#18151e',1)||
 shape(facade(xa+3*s,xb-4*s,-.299,.119),CASE WHEN i%4=0 THEN 'url(#shade)' ELSE 'url(#lit2)' END,.89)||
 shape(facade(xa+3*s,xb-4*s,-.21,.119),'#431b1b',.52)||
 shape(facade(xa+5*s,xb-6*s,-.19,.105),CASE WHEN i%4=0 THEN '#2a1924' WHEN i%3=0 THEN '#182f44' ELSE 'url(#lit)' END,.81)||
 shape(facade(xa+4*s,xb-5*s,.056,.118),'#281520',.58)||
 seg(xa,byy(xa,-.324),xa,byy(xa,.142),'#fda43e',1.75*s,.93)||
 seg(xb-6*s,byy(xb,-.2),xb-6*s,byy(xb,.111),'#ffbd67',1.4*s,.67)||
 seg(xa+17*s,byy(xa,-.048),xa+17*s,byy(xa,.025),'#57332d',6*s,.9)||
 seg(xa+17*s,byy(xa,-.05),xa+17*s,byy(xa,.025),'#f2b569',2*s,.99)||
 shape(quad2(xa+7*s,byy(xa,-.186),xa+22*s,byy(xa,-.186),xb-11*s,byy(xb,.103),xb-25*s,byy(xb,.103)),'#ffe596',.22)
FROM doors;
INSERT INTO stage
SELECT 47.2+i*.001,shape(facade(xa-20*s,xa+20*s,-.462,.159),'url(#pier)',1)||
 shape(facade(xa-24*s,xa+24*s,-.36,-.34),'#281622',1)||
 shape(facade(xa-28*s,xa+28*s,-.337,-.331),'#fd9434',1)||
 shape(facade(xa-23*s,xa+23*s,.125,.16),'url(#pier)',1)||
 seg(xa-17*s,byy(xa,-.326),xa-17*s,byy(xa,.123),'#ffb54b',2*s,.9)||
 seg(xa-8*s,byy(xa,-.326),xa-8*s,byy(xa,.123),'#fa6a1a',2.6*s,.82)||
 seg(xa+14*s,byy(xa,-.326),xa+14*s,byy(xa,.123),'#ef741a',1.8*s,.91)||
 disk(xa,byy(xa,-.18),69*s,158*s,'url(#amber)',.4)
FROM doors WHERE i%3=0 OR i=11;
INSERT INTO stage VALUES(47.5,shape(facade(817,1620,.158,.28),'#111827',1)||shape(facade(860,1620,.148,.205),'#0e1320',1)||
 shape(facade(860,1620,.148,.156),'#b15b30',1)||shape(facade(860,1620,.17,.179),'#44262a',1)||
 shape(facade(860,1620,.187,.189),'#eb8538',1)||shape(facade(860,1620,.2,.207),'#6d3c30',1));
-- Lit framed painted panels, with an original profile and a rising moon.
INSERT INTO stage
SELECT 47.7+i*.001,
 shape(facade(xa-39*s,xa+39*s,-.23,.11),'#0d1424',1)||
 shape(facade(xa-35*s,xa+35*s,-.222,.103),'url(#lit2)',1)||
 shape(facade(xa-32*s,xa+32*s,-.211,.094),'#9e291e',1)||
 grp(xa,412,s)||
 '<g transform="scale(.67,1)"><ellipse cx="-8" cy="-50" rx="38" ry="41" fill="#ffc254"/><path d="M-46 49V-23Q-43-89-23-93Q12-103 17-76L15-70L25-54L18-52Q22-36 7-37Q-2-29 10-20L45-4V47Z" fill="#281424"/><path d="M-44 47L-30-7L22 50Z" fill="#da5320"/><path d="M-18-76Q16-80 2-63L10-52L-10-59L1-53L-23-28Z" fill="#763324"/></g></g>'||
 disk(xa,412-65*s,69*s,120*s,'url(#amber)',.46)
FROM doors WHERE i IN (2,5,8);
-- Shoppers in depth, some in saris, some under umbrellas.

CREATE TABLE passers AS SELECT *, (y-412)/66.*height0 s FROM (VALUES
 (0,66,539,'#581b28',.96),(1,102,536,'#142432',1.03),(2,269,499,'#0e2534',1.06),(3,351,495,'#4f1923',.89),(4,390,482,'#252339',1.07),(5,446,473,'#082135',1.02),(6,499,463,'#3e1b28',.94),(7,521,459,'#18192a',.99),(8,550,451,'#2c1721',1.07),(9,561,449,'#132434',.89),(10,579,446,'#19304a',1.04),
 (11,840,453,'#18243a',.92),(12,915,459,'#211b27',1.02),(13,980,471,'#121521',1.07),(14,1031,477,'#201223',.98),(15,1056,478,'#58121b',.93),(16,1176,501,'#180e1a',.97),(17,1226,509,'#381522',1.09),(18,1315,523,'#111626',.97),(19,1462,548,'#241522',.92),(20,1501,552,'#161625',1.03)
 ) v(i,x,y,hue,height0);
UPDATE shaders SET svg=svg||
 hor('wrap',stopc(0,'#cf723d',.88)||stopc(.075,'#593944',.54)||stopc(.25,'#291920',.23)||stopc(.69,'#0b1627',.59)||stopc(.93,'#020918',.88)||stopc(1,'#322335',.78))||
 hor('wrap2',stopc(0,'#070e1c',1)||stopc(.22,'#121727',1)||stopc(.65,'#291820',1)||stopc(.92,'#543029',1)||stopc(1,'#f19848',1))||
 vert('canopy',stopc(0,'#879da3',.98)||stopc(.06,'#34546e',.61)||stopc(.54,'#0e1224',.37)||stopc(1,'#020616',.72));
CREATE VIEW shelter AS
WITH motion AS (
 SELECT *,sin(t*2.1+i*8.1)+.36*sin(t*4.7+i*2.82) breathing,1.4*sin(i*2.23+1.61*t)+.6*sin(t*2.71+i) brolly,
 i IN (0,3,6,9,12,15,16,19) sari,i IN (1,5,7,11,18,20) umb,
 i IN (1,3,8,11,13,15,17,18,19) flip0 FROM passers,shot),
profiles AS (
 SELECT *,CASE WHEN sari THEN 'M-5 -92Q-15 -91 -15 -76L-11 -61L-16 -36Q-18 -14 -20 -6Q-4 -1 17 -7Q11 -34 11 -46L9 -61Q21 -77 14 -84L5 -93Z'
 WHEN i%3=1 THEN 'M-5 -93L-15 -87L-11 -69L-14 -46L16 -46L11 -66L16 -86L6 -93Z'
 ELSE 'M-4 -91Q-16 -90 -16 -83L-14 -66L-14 -46Q-3 -43 12 -46L12 -64L17 -84Q15 -89 6 -91Z' END torso,
 CASE WHEN i%3=0 THEN 'M-13 -51L-10 -28L-12 -6L-20 -2L-18 0H-7L0 -37L7 -28L9 -4L7 -1L19 0L15 -6L13 -49Z'
 WHEN i%3=1 THEN 'M-13 -52L-15 -7L-20 -2L-17 0L-6 0L-4 -25L0 -39L5 -1L17 -1L12 -5L13 -30L13 -50Z'
 ELSE 'M-12 -49L-11 -32L-6 -11L-7 -4L-14 -1L1 0L1 -7L-2 -31L3 -36L10 -29L10 -4L8 -1L22 -1L17 -5L17 -34L13 -50Z' END legs,
 CASE WHEN umb THEN 'M-12 -87Q-18 -88 -20 -72L-22 -54L-19 -42Q-17 -36 -13 -40L-16 -54L-10 -73M12 -87Q19 -87 20 -73L22 -67Q21 -61 17 -60L10 -69L9 -76L14 -74L13 -79Z'
 WHEN i%3=1 THEN 'M-12 -88L-20 -77L-18 -60L-15 -39L-11 -37L-11 -42L-14 -58L-9 -72M11 -87Q19 -84 19 -65L21 -52L25 -48L22 -40L17 -46L12 -57L9 -69Z'
 ELSE 'M-10 -88Q-17 -87 -19 -76L-22 -59L-13 -51L-11 -56L-15 -62L-9 -74M11 -86Q17 -88 20 -72L22 -61L4 -58L-2 -60L1 -64L13 -67L8 -78Z' END arms FROM motion),
actors AS (
 SELECT *,disk(x,y,29*s,4*s,'url(#dark)',.97)||grp(x,y,s)||if(flip0,'<g transform="scale(-1 1)">','<g>')||
 shape(legs,'url(#wrap2)',1)||pen('M-8 -44L-6 -35L-8 -15M9 -36L13 -31L12 -16','#d3a984',.48,.32)||
 rot(0,-42,.9*breathing)||shape(torso,hue,1)||shape(torso,'url(#wrap)',.83)||
 CASE WHEN sari THEN
  shape('M-11 -88Q-9 -84 13 -66L8 -57Q-8 -69 -14 -78Z','#9b412f',.62)||
  pen('M-13 -80Q-3 -64 12 -60M-15 -9Q-4 -6 13 -10','#ffc04c',.68,.78)||
  pen('M-5 -47L-11 -10M2 -36L-1 -11M2 -62L8 -16','#ce5233',.87,.42)
 ELSE
  pen('M-11 -62L1 -53L-7 -57M-10 -50L-1 -49M-14 -81L-10 -73M5 -83L8 -89','#6f7f87',.7,.47)||
  shape('M-12 -86L-3 -93L5 -90L-4 -85Z','#835038',.77)
 END||shape(arms,'url(#wrap2)',1)||
 CASE WHEN i IN (0,2,7,12,14,16,17) THEN
  pen('M-10 -85L10 -48','#cf8256',.98,.65)||
  shape('M7 -50L22 -53L23 -36L10 -34Z','url(#wrap2)',1)||
  pen('M8 -46L21 -48L22 -37','#a15d38',.6,.81) ELSE '' END||
 rot(0,-91,2.14*breathing)||
 shape('M-5 -90L-5 -96Q-9 -100 -8 -105Q-5 -114 5 -110Q10 -106 7 -99L10 -97L7 -96L6 -92L3 -92L3 -89Z','url(#wrap2)',1)||
 shape('M-7 -98Q-13 -107 -5 -111Q4 -115 9 -107L5 -104L2 -105L-1 -101L-4 -101L-4 -95Z','#0a1121',1)||
 pen('M-9 -101Q-10 -111 -3 -111Q4 -112 7 -109M-15 -84L-18 -72','#ffa54f',.92,.79)||
 CASE WHEN sari THEN disk(-8,-100,4.5,5.3,'url(#wrap2)',1)||disk(1,-98,1,1.5,'#ffc15a',.94) ELSE '' END||'</g>'||
 CASE WHEN umb THEN rot(13,-70,brolly)||
 pen('M15 -59L6 -137','#0a1525',1.65,1)||pen('M15 -66L11 -68','#d89753',3.21,.75)||
 shape('M-43 -111Q-38 -134 5 -134Q48 -130 53 -107Q38 -115 24 -109Q4 -117 -7 -110Q-22 -118 -43 -111Z',CASE WHEN i=5 OR i=18 OR i=1 THEN '#862435' ELSE '#142038' END,1)||
 shape('M-43 -111Q-38 -134 5 -134Q48 -130 53 -107Q38 -115 24 -109Q4 -117 -7 -110Q-22 -118 -43 -111Z','url(#canopy)',.97)||
 pen('M-43 -111Q-38 -134 5 -134Q48 -130 53 -107M-8 -112Q-5 -133 5 -134Q25 -123 24 -111M-28 -114Q-17 -131 2 -134','#85c4d2',.77,.89)||
 pen('M-42 -112Q-36 -129 -15 -130M45 -116L51 -107','#ffba5a',.92,.84)||'</g>' ELSE '' END||'</g></g></g>' svg
 FROM profiles)
SELECT string_agg(svg,'' ORDER BY y,i) svg FROM actors;
-- The marquee is a swept band. The front lip folds back sharply at the far
-- corner. Bulb sockets follow the surface rather than a screen-space grid.
CREATE MACRO mx(u0) AS (675 + 1000*u0 + 188*exp(-14*u0));
CREATE MACRO my(u0,v0) AS (212 - 226*u0 + 51*exp(-13*u0)+v0*(63+113*u0));
CREATE TABLE band AS
SELECT ix,iy, string_agg(pt(mx(u),my(u,ix)),'' ORDER BY u)||'L'||string_agg(pt(mx(u),my(u,iy)),'' ORDER BY u DESC) dd, cc FROM
(VALUES (-.105,-.071,'#4fc4c8'),(-.075,-.015,'#131629'),(-.026,1.19,'#3e1820'),(-.002,1.08,'url(#marq)'),(.027,.042,'#ffa825'),(.053,.077,'#ffc154'),(.09,.29,'#261321'),(.186,.191,'#f37816'),(.296,.312,'#ffac41'),(.326,.33,'#f58127'),(.67,.682,'#fe862b'),(.695,.717,'#fbac42'),(.728,.917,'#27101c'),(.817,.821,'#fa801b'),(.94,.965,'#ffbc47'),(.976,.994,'#4b1725'),(1.,1.038,'#fa7b20'),(1.052,1.077,'#ffc14a'),(1.088,1.135,'#191827'),(1.141,1.167,'#f58532')) v(ix,iy,cc),
(SELECT i*.01 u FROM range(101) n(i)) GROUP BY ix,iy,cc;
INSERT INTO stage VALUES (50,
 shape('M816 274L1600 133L1600 237L881 343L826 318Z','url(#portico)',1)||
 shape('M826 289L1600 137L1600 214L882 325Z','#502122',.67)||
 seg(884,330,1602,221,'#fbb95a',3,.89)||seg(866,333,1601,227,'#6a271e',4,.92));
INSERT INTO stage
SELECT 50.1+i*.001,seg(mx(u),my(u,1),xx,yy,'#32141f',3+5*u,.78)||
 seg(mx(u)+4,my(u,1),xx+4,yy,'#f99833',1.5+u,.92)||
 disk(xx-34-22*u,yy-12-7*u,56+74*u,31+58*u,'url(#amber)',.87)||
 disk(xx-34-22*u,yy-12-7*u,18+24*u,12+13*u,'url(#gold)',.9)||
 disk(xx-34-22*u,yy-12-7*u,5.2+7*u,3.4+3*u,'url(#whitebulb)',1)
FROM (SELECT i,u,921+890*u xx,332-138*u yy FROM (SELECT i,.055*i u FROM range(16) t(i)));
INSERT INTO stage SELECT 51+ix*.1,shape('M'||dd||'Z',cc,1) FROM band;
-- Brass flutes along the curved cladding.
INSERT INTO stage
SELECT 51.3+i*.0001,
 seg(mx(u),my(u,.348),mx(u),my(u,.657),CASE WHEN i%5=0 THEN '#ffc65e' ELSE '#ff8531' END,.78+u,.51)||
 seg(mx(u)+1+u,my(u,.348),mx(u)+1+u,my(u,.657),'#250c17',1.+u,.38)
FROM (SELECT i,.068+i*.006 u FROM range(148) n(i));
-- Winged sun. Fluted rays, engraved enamel and small electric mirrors.
INSERT INTO stage
SELECT 51.5+side0*.01,'<g transform="translate(1192 155) skewY(-9.6) scale('||side0||' 1)">'||
 shape('M12 -23L295 -13L278 -8L203 -8L185 -3H240L222 4L164 5L147 10L195 10L170 15L35 22Z','#ffae40',.98)||
 shape('M35 -16L242 -11L156 -11L128 -5L183 -5L126 3L146 3L68 13L42 15Z','#602220',.97)||
 seg(48,-3,230,-4,'#fff09c',2.1,.97)||seg(61,10,178,4,'#ffd872',1.6,.94)||'</g>'
FROM (VALUES (-1),(1)) b(side0);
INSERT INTO stage VALUES(51.7,
 '<g transform="translate(1192 155) skewY(-9.6)">'||
 disk(0,0,71,64,'#281221',1)||disk(0,0,68,61,'#ffbb43',1)||disk(0,0,65,58,'#611e22',1)||
 disk(0,0,62,55,'#ffbc5c',1)||disk(0,0,60,53,'#143844',1)||'</g>');
INSERT INTO stage
SELECT 51.72+i*.0001,'<g transform="translate(1192 155) skewY(-9.6) scale(1.1 1) rotate('||num(i*15)||')">'||
 shape('M-4 0L-2 -33L0 -50L2 -33L4 0Z',CASE WHEN i%2=0 THEN '#ffe88a' ELSE '#de7c22' END,1)||'</g>'
FROM range(24) a(i);
INSERT INTO stage VALUES(51.8,
 disk(1192,155,32,29,'#301320',1)||disk(1192,155,30,27,'#ffb635',1)||
 disk(1192,155,27,24,'#4b1621',1)||disk(1192,155,24,21,'url(#lit2)',1)||
 shape('M1192 135L1196 149L1214 151L1198 158L1192 174L1187 160L1170 158L1187 151Z','#fff0a7',1)||
 disk(1192,155,184,123,'url(#amber)',.38)||disk(1192,155,43,45,'url(#gold)',.67));
CREATE TABLE bulbs AS
SELECT i,j,mx(u) x,my(u,v) y,(2.1+3.5*u)*sat(1.76-abs(u-.41)*2.2) r
FROM (SELECT i,j,v,.033+i*.0092+i*i*.000082 u FROM range(62) s(i),(VALUES(0,.137),(1,.24),(2,.778),(3,.878)) t(j,v)) WHERE abs(mx(u)-1192)>65;
INSERT INTO stage
SELECT 52+i*.0001+j*.00001,disk(x,y,r*1.45,r*1.47,'#3a1e10',1)||disk(x,y,r*1.24,r*1.24,'#dd7320',.75)||
 disk(x,y,r*.88,r*.88,'#ffb538',.86) FROM bulbs;
INSERT INTO stage
SELECT 52.1+i*.0001,
 disk(mx(u),my(u,.2),109+65*u,86+58*u,'url(#amber)',.36)||
 disk(mx(u),my(u,.835),95+83*u,84+60*u,'url(#amber)',.35)||
 disk(mx(u),my(u,-.095),75+44*u,20+28*u,'url(#teal)',.46)
FROM (SELECT i,.059+i*.067 u FROM range(15) n(i));
INSERT INTO stage VALUES(53,
 disk(1009,247,355,195,'url(#amber)',.21)||disk(1362,208,336,201,'url(#gold)',.17)||
 disk(643,371,248,183,'url(#misty)',.44)||disk(502,418,123,114,'url(#teal)',.28)||
 disk(829,409,126,93,'url(#aqua)',.28)||disk(228,412,190,165,'url(#amber)',.23));
-- A scattering of out-of-focus lights at the end of the street.
INSERT INTO stage
SELECT 54+i*.001, disk(x,y,r*9,r*9,cc,.77)||disk(x,y,r*1.35,r*1.35,cc,.62)||disk(x,y,r,r,'#fff8be',rnd(i*3)*.66+.3)
FROM (SELECT i,546+296*rnd(i*16+57) x,377+65*rnd(i*181+991) y,1.1+3.7*rnd(i+457) r,CASE WHEN i%6=1 THEN 'url(#teal)' WHEN i%5=0 THEN 'url(#red)' ELSE 'url(#amber)' END cc FROM range(37) k(i));
CREATE TABLE background AS SELECT string_agg(svg,'' ORDER BY z,svg) svg FROM stage;
-- Flooded road. Shallow grazing waves modulate both the horizontal
-- deflection of the reflected lights and their apparent brightness.
CREATE MACRO shore(x0) AS (441+abs(x0-626)*.157);
CREATE MACRO tide(x0,y0,t0) AS
 (.47*sin(y0*.21+7*t0+2.4*cos(x0*.022+y0*.053-t0))+
 .26*cos(y0*.089-4.1*t0+2.8*sin(x0*.009+t0*1.7))+
 .18*sin(y0*1.02+11*t0+5*sin(x0*.036+2*t0))+
 .09*cos(y0*1.92-17*t0+x0*.15));

CREATE MACRO crest(x0,y0,t0) AS ((t0-3.98)*893-sqrt(
 ((x0-626)*615/greatest(10,y0-412)+347)^2+(615000/greatest(10,y0-412)-2592)^2));
CREATE MACRO undercurrent(x0,y0,t0) AS (CASE WHEN t0<3.98 THEN 0 ELSE
 sat((t0-3.98)*6)*sat((crest(x0,y0,t0)+171)/278)*sat(1.46-.00083*crest(x0,y0,t0))*
 sin(.059*crest(x0,y0,t0)+1.4*sin(x0*.048+t0)+.8*cos(y0*.16-t0)) END);
CREATE TABLE lightfix AS
SELECT *,shore(cx) sy FROM (VALUES
 (0,-10,115,810,'#991925','#e65d21','#ffbc57','url(#amber)',.83),
 (1,72,37,791,'#bd331a','#e76b21','#ffe592','url(#gold)',.95),
 (2,172,70,720,'#56252b','#b44d21','#e89638','url(#amber)',.75),
 (3,247,30,794,'#283549','#00a3a6','#82fff8','url(#teal)',.74),
 (4,325,59,726,'#154255','#1ca7b0','#7ae5f7','url(#teal)',.91),
 (5,364,17,693,'#992813','#ff931d','#ffde88','url(#gold)',1.0),
 (6,435,51,696,'#932522','#ef5120','#ffbd68','url(#amber)',.84),
 (7,476,22,635,'#af4916','#f69417','#ffe582','url(#gold)',.96),
 (8,528,24,797,'#2f6c8e','#33c7ec','#baf8ff','url(#aqua)',.95),
 (9,587,49,710,'#3486a4','#5ea9c5','#aae9ed','url(#misty)',.78),
 (10,653,71,845,'#306b8d','#51859f','#71becd','url(#aqua)',.68),
 (11,762,34,650,'#21547a','#389fca','#aef1f7','url(#teal)',.84),
 (12,818,27,739,'#1e455e','#2e8daf','#8bdfe9','url(#aqua)',.83),
 (13,885,36,713,'#7f3022','#f66f15','#ffd079','url(#amber)',.89),
 (14,939,22,718,'#983520','#fd8c23','#ffe390','url(#gold)',.96),
 (15,1015,68,769,'#b03613','#ff9725','#ffe075','url(#amber)',.95),
 (16,1078,27,796,'#b44e1a','#ffb02a','#fff3b9','url(#gold)',.89),
 (17,1163,57,827,'#88331b','#f8771c','#ffbe51','url(#amber)',.91),
 (18,1227,26,894,'#b54813','#ff9a21','#ffe19c','url(#gold)',.98),
 (19,1293,49,889,'#ac3711','#ff7618','#ffd763','url(#amber)',.91),
 (20,1366,24,891,'#bd4c12','#ffab26','#ffe79e','url(#gold)',.84),
 (21,1434,51,870,'#942718','#d95419','#ffae40','url(#amber)',.97),
 (22,1513,38,939,'#aa4415','#ef9921','#ffd671','url(#gold)',.9),
 (23,1594,64,966,'#a32911','#ef6519','#ffc662','url(#amber)',.97)
 ) a(i,cx,ww,ey,basec,medc,highlight,halo,gain);
CREATE TABLE bed AS SELECT '<clipPath id="flood"><path d="M0 551L360 492L568 450L626 425L707 438L867 466L1600 594V901H0Z"/></clipPath>' clip,
 '<g clip-path="url(#flood)">'||box(0,425,1600,481,'url(#road)',1)||
 disk(636,544,269,428,'url(#aqua)',.43)||
 disk(1180,688,453,292,'url(#amber)',.20)||
 string_agg(disk(cx,(sy+ey)*.5,ww*2.4,(ey-sy)*.78,halo,gain*.34)||
 disk(cx,(sy+ey)*.5,ww*1.3,(ey-sy)*1.12,halo,.22),'' ORDER BY i)||
 shape('M0 755Q217 626 568 637T1220 728Q1466 780 1600 701V900H0Z','url(#pool)',.79) svg
FROM lightfix;
CREATE TABLE refgrid AS
SELECT *,cx+(r1-.5)*ww*(.55+1.85*r2)*(.7+p)+15*p*sin(i*1.34) x0,sy-26+p*(ey-sy+68) y0,
 .32+.86*p+1.4*r3*r3 wid0,ww*(.25+1.18*r4)*(.56+.91*p) len0,
 CASE WHEN r5<.17 THEN highlight WHEN r5<.56 THEN medc WHEN r5<.89 THEN basec ELSE '#080f1d' END col0,
 (.22+.76*r3)*gain*sat(1.43-p)*CASE WHEN r5<.17 THEN .84 ELSE 1 END a0
FROM (SELECT *,rnd(k+3) p,rnd(k+8) r1,rnd(k+15) r2,rnd(k+18) r3,rnd(k+34) r4,rnd(k+12) r5
FROM (SELECT *,i*4000+n*34+783 k FROM lightfix,range(158) b(n)));
CREATE TABLE grainbed AS SELECT i,1600*rnd(i*10+502) x0,453+452*rnd(i*10+513) y0, rnd(i*10+527) r, rnd(i*10+592) rr, rnd(i*10+517) rn FROM range(3100) n(i);

-- The three-wheeler is modelled in millimetres. +X is the open side
-- nearest the cinema. +Y is up. +Z runs from the contact patch to the rear.
-- Paint gradients include the hot reflected rim from the theatre on +X.
UPDATE shaders SET svg=svg||
 vert('rubber',stopc(0,'#212433',1)||stopc(.42,'#060d18',1)||stopc(.88,'#090c15',1)||stopc(1,'#233040',1))||
 vert('steel',stopc(0,'#e2f4f9',1)||stopc(.13,'#83a6bc',1)||stopc(.39,'#152634',1)||stopc(.52,'#080c19',1)||stopc(.61,'#72412b',1)||stopc(.72,'#ffd386',1)||stopc(.8,'#4a301e',1)||stopc(1,'#080d17',1))||
 hor('bar',stopc(0,'#172130',1)||stopc(.12,'#426385',1)||stopc(.25,'#d9f1ff',1)||stopc(.44,'#284956',1)||stopc(.53,'#070f19',1)||stopc(.72,'#ab5a16',1)||stopc(.84,'#ffd275',1)||stopc(1,'#27222a',1))||
 hor('patent',stopc(0,'#132331',1)||stopc(.04,'#27415a',1)||stopc(.12,'#162437',1)||stopc(.28,'#0b1426',1)||stopc(.61,'#080d18',1)||stopc(.84,'#121a25',1)||stopc(.92,'#372329',1)||stopc(.96,'#965125',1)||stopc(1,'#1b141b',1))||
 vert('vinyl',stopc(0,'#a0dee5',1)||stopc(.025,'#4388ae',1)||stopc(.096,'#22384e',1)||stopc(.32,'#172535',1)||stopc(.66,'#080e17',1)||stopc(1,'#0c111c',1))||
 vert('cab',stopc(0,'#080911',1)||stopc(.29,'#293039',1)||stopc(.53,'#121724',1)||stopc(.9,'#0c0e18',1)||stopc(1,'#644227',1))||
 hor('saffron',stopc(0,'#7e2911',1)||stopc(.07,'#fe9915',1)||stopc(.26,'#ffd647',1)||stopc(.62,'#ffb91e',1)||stopc(.86,'#ffb518',1)||stopc(.96,'#ffd55b',1)||stopc(1,'#a53e09',1))||
 vert('saffron2',stopc(0,'#fff188',1)||stopc(.14,'#ffd22d',1)||stopc(.42,'#ffac09',1)||stopc(.84,'#f27208',1)||stopc(1,'#8a3009',1))||
 vert('sofa',stopc(0,'#ff9356',1)||stopc(.08,'#842924',1)||stopc(.27,'#461323',1)||stopc(.87,'#180b17',1)||stopc(.99,'#090914',1))||
 grad('screen','x2="76%" y2="100%"',stopc(0,'#488193',.82)||stopc(.23,'#153951',.66)||stopc(.59,'#081c2f',.32)||stopc(.81,'#28546a',.55)||stopc(1,'#a87837',.6))||
 hor('khaki',stopc(0,'#372831',1)||stopc(.27,'#483833',1)||stopc(.76,'#725544',1)||stopc(.93,'#c07e44',1)||stopc(1,'#ffc572',1))||
 hor('skin',stopc(0,'#241422',1)||stopc(.42,'#52302c',1)||stopc(.78,'#67352a',1)||stopc(.93,'#b85e35',1)||stopc(1,'#ffc676',1))||
 hor('flame',stopc(0,'#9d3911',1)||stopc(.16,'#ff8010',1)||stopc(.52,'#ffca36',1)||stopc(.84,'#ff6f0b',1)||stopc(1,'#a92f0a',1));
CREATE TABLE body(id DOUBLE,c VARCHAR,sw DOUBLE,a DOUBLE,d VARCHAR);
INSERT INTO body VALUES
-- Rear bulkhead and open passenger bay seen in perspective.
(1,'#070a11',0,1,'M-602 283 833L-604 284 2390L615 289 2398L613 285 788'),
(2,'url(#cab)',0,1,'M-618 268 1440L-603 1578 1835L586 1557 1891L625 272 2226'),
(3,'#081523',0,1,'M-630 292 596L-633 1550 710L-591 1571 2206L-610 288 2200'),
(4,'url(#screen)',0,1,'M-621 755 723L-630 1485 835L-598 1466 2005L-605 826 1997'),
(5,'url(#sofa)',0,1,'M-530 631 1855Q-530 1070 1842 -452 1088 1887L471 1095 1887Q557 1095 1887 549 990 1891L536 572 1850'),
(6,'#ad7548',7,.74,'M502 633 1810L504 1002 1856Q494 1058 1860 378 1061 1872'),
(7,'url(#sofa)',0,1,'M-495 533 1526Q-521 683 1555 -463 686 1596L466 688 1581Q562 690 1631 554 612 1693L537 521 1719'),
(8,'#53221c',7,.97,'M-489 636 1542L468 639 1544Q521 637 1561 549 623 1637'),
(9,'#1d1521',0,1,'M278 302 939L513 448 967L570 728 1591L603 291 1603'),
(10,'url(#steel)',0,1,'M462 295 538L662 288 720L665 277 2331L555 391 2358L556 356 730'),
(11,'url(#patent)',0,1,'M527 285 588L649 283 818L668 272 2362L651 682 2443L607 765 2281L635 773 1335L634 456 1260L592 405 916'),
(12,'url(#sofa)',0,1,'M-440 648 902L393 648 899L413 672 1108L-453 684 1092'),
(13,'#13131b',0,1,'M-416 634 1033L-428 1060 1185L413 1060 1183L424 616 1105'),
(14,'#9c6130',9,.96,'M428 714 1111L441 996 1153Q446 1046 1164 407 1060 1183');


INSERT INTO body VALUES
-- Driver, leaning over the handlebars. Head and arms are separate groups.
(18,'url(#khaki)',0,1,'M-239 693 782L-244 1096 785Q-236 1149 792 -160 1165 788L-78 1196 744L78 1190 752L191 1151 784Q242 1148 787 253 1096 789L202 704 810'),
(18.1,'#211b22',0,1,'M-110 1185 728L4 1062 705L122 1184 731'),
(18.2,'#986140',0,1,'M-72 1205 731L-132 1184 738L-93 1095 710L-12 1127 694L42 1107 704L95 1068 726L115 1174 735L67 1201 729'),
(18.3,'#33262a',5,.9,'M9 1102 699L14 747 757M72 1004 708L179 1009 732L164 910 743L79 914 725L72 1004 708'),
(18.4,'url(#skin)',0,1,'M-56 1249 741L-66 1158 729L5 1116 710L67 1172 719L42 1281 749'),
(19,'url(#skin)',0,1,'M-77 1395 638Q-130 1299 641 -68 1199 672Q-38 1166 638 1 1172 639Q88 1187 643 97 1300 682L77 1388 685'),
(19.1,'#130f1b',0,1,'M-108 1301 655Q-156 1364 652 -99 1404 681Q-27 1470 674 77 1407 684Q124 1360 683 91 1271 663L70 1260 659L48 1344 641Q-4 1328 637 -68 1359 636L-93 1300 645'),
(19.2,'#1b121d',10,1,'M-86 1290 620Q-61 1304 621 -39 1291 621M-3 1290 620Q33 1304 625 49 1294 629'),
(19.3,'#1e121d',0,1,'M-56 1224 615Q-18 1244 616 26 1225 631L35 1207 639Q-13 1226 616 -59 1210 621'),
(19.4,'#ce7643',4,.91,'M-22 1281 614L-36 1244 590L-18 1241 592M42 1277 625L26 1278 624M-43 1276 619L-61 1278 618M68 1339 660Q107 1297 655 61 1222 643'),
(20,'url(#khaki)',0,1,'M182 1127 711Q258 1144 750 273 1090 734L335 946 588L199 895 595L154 1030 721'),
(20.1,'url(#khaki)',0,1,'M-197 1141 715Q-263 1147 729 -271 1073 705L-338 949 566L-197 912 568L-169 1015 665'),
(21,'url(#skin)',0,1,'M321 952 543L282 888 428Q252 849 409 211 857 383L181 897 395L214 929 441L228 938 571'),
(21.1,'url(#skin)',0,1,'M-320 950 545L-296 896 431Q-253 851 397 -209 866 368L-180 890 389L-219 917 432L-232 941 566'),
(21.2,'#141620',25,1,'M-289 874 332L-124 873 336L6 821 325L157 889 330L281 879 331'),
(21.3,'#efb670',5,.94,'M159 898 327L286 887 329M-288 887 332L-136 888 332'),
-- Roof. The perimeter welt is stitched separately below.
(25,'url(#vinyl)',0,1,'M-610 1457 503Q-628 1656 484 -481 1709 501C-311 1773 591 342 1774 573 481 1731 589Q695 1702 726 646 1464 887L668 1469 1653Q686 1522 2328 600 1613 2358Q506 1767 2303 288 1763 1883L-433 1747 1540'),
(25.1,'url(#patent)',0,1,'M493 1715 592Q647 1674 599 653 1445 719L663 1432 1248Q648 1624 1157 640 1657 1222L620 1447 1809L597 657 1852L640 640 2464Q673 1587 2586 572 1665 2348Q574 1749 1869 493 1715 592'),
(25.3,'#44607a',8,.87,'M341 1743 528Q510 1747 728 534 1737 1111Q609 1716 1679 568 1614 2088'),
(25.4,'#eda246',6,.79,'M568 1685 639Q644 1627 738 648 1505 997L663 1463 1644L624 626 1850'),
(25.5,'#fdd375',5,.85,'M648 1490 1190L630 712 1152M651 1455 1662Q639 1568 894 629 1584 787'),
(25.6,'url(#bar)',0,1,'M582 387 1241L618 389 1275L633 1480 1374L607 1487 1318'),
(25.655,'url(#steel)',0,1,'M612 735 1242L659 725 1737L652 702 1722L604 709 1251'),
(25.8,'url(#saffron2)',0,1,'M617 407 639L665 376 935L678 381 2387L667 414 2451L642 431 873L618 487 637'),
(25.9,'#fbc973',4,.77,'M618 471 632L651 417 1125L661 407 2267'),
(26,'url(#saffron)',0,1,'M-586 1411 433L-582 1532 456Q-557 1665 466 -380 1670 410Q-55 1697 349 394 1662 429Q545 1646 467 587 1540 490L619 1322 541L572 888 443L469 846 333L491 1421 362Q23 1554 285 -467 1451 377L-463 849 313L-557 856 434'),
(26.1,'#ffe983',7,.92,'M-587 1503 454Q-575 1662 464 -372 1664 400Q-48 1696 358 401 1654 408Q559 1626 497 585 1520 485'),
(26.2,'#47272a',12,.9,'M-598 1541 440Q-495 1694 396 -117 1689 369L245 1682 388Q519 1684 426 592 1538 477'),
(26.3,'#c16b0b',5,.92,'M-572 1498 402Q-310 1562 308 -55 1569 294Q384 1560 332 548 1476 412'),
-- Glass, rubber seal and reflected fragments of the street.
(27,'#090e1a',52,1,'M-468 858 246Q-531 865 267 -529 986 288L-490 1389 345Q-487 1491 362 -373 1498 301Q20 1558 234 370 1490 301Q491 1469 364 498 1391 350L540 987 285Q536 863 280 449 858 244L-468 858 246'),
(27.1,'url(#screen)',0,1,'M-468 858 246Q-531 865 267 -529 986 288L-490 1389 345Q-487 1491 362 -373 1498 301Q20 1558 234 370 1490 301Q491 1469 364 498 1391 350L540 987 285Q536 863 280 449 858 244'),
(27.2,'#568da1',10,.81,'M-468 858 246Q-531 865 267 -529 986 288L-490 1389 345Q-487 1491 362 -373 1498 301Q20 1558 234 370 1490 301Q491 1469 364 498 1391 350L540 987 285Q536 863 280 449 858 244L-468 858 246'),
(27.3,'#a3e4ff',5,.88,'M-521 967 278L-484 1388 330Q-484 1452 343 -434 1474 317M-318 1502 282Q-91 1528 255 147 1515 264'),
(27.4,'#081624',0,.52,'M-487 1426 355Q-19 1623 240 495 1385 336L485 1321 328Q142 1410 208 -279 1360 275L-495 1303 332'),
(27.5,'#4e96bb',0,.27,'M-457 1441 310L-245 1502 281L-388 878 205L-498 918 235'),
(27.6,'#a5e9f8',0,.13,'M-293 1487 307L-256 1491 293L-405 898 218L-449 895 229'),
(27.7,'#e3822a',0,.22,'M420 1446 299L463 1420 335L493 1147 306L428 1194 284L356 1308 289L207 1502 300'),
(27.8,'#ffde76',7,.73,'M460 1432 344L238 1490 287M478 1371 344L398 1401 320'),
(27.9,'#223649',7,.86,'M-473 1407 354L-282 1477 312L-168 1463 305L72 1505 316'),
-- Dashboard and shaped steel prow.
(30,'url(#saffron)',0,1,'M-592 951 410Q-555 904 142 -447 893 102Q-20 890 35 464 893 146Q606 911 273 603 1021 433L593 653 501L-569 684 410'),
(30.1,'#3c261a',11,.98,'M-492 886 109Q-25 876 39 483 892 148Q575 918 242 589 951 359'),
(30.2,'#fff19f',6,.85,'M-511 866 143Q-34 850 43 484 870 123M473 860 134Q566 887 254 588 941 334'),
(30.3,'url(#patent)',0,1,'M-617 379 702Q-587 677 352 -556 737 238Q-458 863 55 -212 846 20Q103 855 -23 381 831 66Q548 828 163 585 710 286L624 368 657Q587 285 473 294 294 205L-288 288 193Q-525 298 436 -617 379 702'),
(30.4,'url(#vinyl)',0,.68,'M-565 688 215Q-474 856 74 -206 838 24Q262 860 -26 459 789 147Q141 724 -20 -209 754 29Q-447 747 68 -565 688 215'),
(30.5,'#c6ebff',5,.84,'M-538 747 206Q-440 865 26 -36 832 31M-406 768 91L-270 782 63'),
(30.6,'#41758b',9,.71,'M-513 661 136Q-479 432 195 -348 319 229M-496 693 120Q-431 708 111 -340 712 66'),
(30.7,'#ffba4f',6,.87,'M270 826 16Q551 829 155 565 697 263L618 437 623M412 706 141L518 687 211'),
(30.8,'#f78623',16,.47,'M551 665 272Q501 458 237 462 380 257'),
(30.9,'#2a394a',14,.65,'M-453 547 192L-368 552 144M-421 594 159L-308 599 123M-392 639 124L-328 641 98'),
(31,'url(#saffron2)',0,1,'M-592 457 492Q-416 405 222 -190 396 141Q186 395 136 371 408 174Q532 435 307 607 489 531L600 442 530Q420 349 222 217 347 141L-226 345 132Q-401 359 166 -601 429 498'),
(31.1,'#fff3ae',4,.87,'M-586 467 417Q-424 394 183 -248 396 137M275 393 136Q478 406 231 600 468 483'),
(31.2,'#060c16',46,1,'M-568 357 418Q-337 297 61 0 319 -34Q344 309 72 569 383 413'),
(31.3,'url(#steel)',28,1,'M-568 357 418Q-337 297 61 0 319 -34Q344 309 72 569 383 413'),
(31.4,'#cde6e8',4,.91,'M-568 369 418Q-337 309 61 0 331 -34Q344 321 72 569 395 413'),
(31.5,'#131f2a',11,1,'M-238 320 46L-231 473 -14M233 325 44L251 468 -12'),
(31.6,'#d1e5ef',4,.71,'M-234 317 46L-226 467 -14M237 314 46L255 466 -12');


-- Steering fork, wing mirrors, front mudguard.
INSERT INTO body VALUES
(33,'#060b15',43,1,'M-111 246 8L-98 492 20M104 203 0L111 503 26'),
(33.1,'#f8b660',11,.91,'M112 214 0L116 457 26'),
(33.2,'url(#patent)',0,1,'M-130 271 -142Q-114 518 10 0 518 12Q145 527 -5 129 276 -120Q14 341 -301 -130 271 -142'),
(33.3,'url(#saffron2)',0,1,'M-123 313 -166Q-128 478 -236 -43 488 -123Q14 498 -139 95 479 -156Q128 438 -168 117 313 -195Q13 390 -296 -123 313 -166'),
(33.4,'#fff695',7,.97,'M-98 419 -190Q-66 478 -202 40 465 -227M67 360 -217L116 325 -186'),
(33.5,'#a3ddea',5,.9,'M-122 271 -144Q20 341 -312 129 276 -120'),
(33.6,'#314158',14,.93,'M-69 411 -197L60 413 -228'),
(33.7,'#0b1223',0,.98,'M-92 551 -97Q-30 703 -48 110 581 -103L85 482 -102L-73 482 -110'),
(34,'#0b1420',16,1,'M-533 923 172Q-681 918 189 -669 1060 212L-677 1151 221M549 921 198Q699 938 192 681 1067 190L685 1160 195'),
(34.1,'#e2e8dd',5,.9,'M-535 922 172Q-678 927 187 -662 1060 208L-670 1151 216M544 917 198Q683 929 192 675 1067 190L678 1160 195'),
(34.2,'url(#steel)',0,1,'M-676 1114 210Q-738 1119 217 -729 1227 227Q-708 1319 228 -631 1246 221Q-588 1141 209 -676 1114 210M672 1114 210Q608 1119 217 620 1227 227Q657 1319 228 719 1246 221Q761 1141 209 672 1114 210'),
(34.3,'url(#patent)',0,1,'M-676 1126 203Q-721 1133 204 -719 1221 211Q-707 1296 219 -639 1240 211Q-605 1146 201 -676 1126 203M672 1126 203Q628 1133 204 631 1221 211Q657 1296 219 708 1240 211Q737 1146 201 672 1126 203'),
(34.4,'#ffda7c',6,.92,'M693 1250 215Q737 1219 210 705 1143 205M-711 1219 211L-709 1163 211'),
(34.5,'#08101f',0,1,'M-82 1523 318L88 1521 310L89 1426 282L-87 1424 283'),
(34.6,'url(#steel)',0,1,'M-74 1486 281L79 1486 281L78 1441 274L-74 1440 274'),
(34.7,'#173047',0,1,'M-70 1481 277L69 1481 277L69 1446 270L-69 1446 270');

-- Side sill, rear quarter cover, arch and stitched canvas. These surfaces
-- stay visible after the front has already travelled past the lens.
INSERT INTO body VALUES
(11.1,'url(#vinyl)',0,.91,'M643 289 1383L649 728 1392L659 742 2436L660 282 2469L664 265 2261Q655 530 2027 664 277 1798'),
(11.2,'#d88737',5,.92,'M645 705 1376L652 684 1715L651 714 2423M649 686 1389L651 671 1766L660 699 2429'),
(11.3,'url(#bar)',0,.77,'M651 601 1970L661 594 2395L664 618 2407L652 626 1985'),
(11.4,'#ffb555',5,.71,'M659 608 1992L661 613 2409'),
(25.55,'#0b1222',8,1,'M626 688 1810L644 1426 1791Q642 1552 1812 626 1673 1711M656 724 1889L655 1442 1948'),
(25.56,'#f1b061',4,.91,'M626 673 1874L651 1259 1881L651 1446 1923M648 820 2346L649 1493 2321'),
(25.57,'#0c1726',36,.82,'M624 742 1569L638 752 1894'),
(25.58,'#ded7bf',5,.81,'M626 751 1511L638 762 1883'),
(25.662,'#050913',0,1,'M598 158 1771Q629 500 1705 659 477 2027Q677 483 2316 670 174 2323L632 120 2267L611 123 1814'),
(25.91,'#131e2d',0,1,'M646 240 1730Q671 471 1729 680 486 2054Q674 490 2266 676 233 2325L643 206 2263Q669 457 2042 643 202 1831'),
(25.92,'#ffbd4c',9,.95,'M654 247 1763Q674 468 1780 683 465 2053Q683 478 2277 678 224 2308'),
(25.93,'#577599',7,.88,'M650 261 1781Q672 437 1802 683 444 2041Q677 448 2236 679 242 2279'),
(25.94,'url(#steel)',0,1,'M645 318 820L689 330 954L690 326 1702L677 303 1738L681 304 947L636 304 795'),
(25.95,'url(#patent)',0,1,'M655 277 723L686 305 904L689 316 1720L652 196 1751L646 188 961'),
(25.96,'#60bdd3',7,.88,'M660 259 878L673 234 982L658 226 1696'),
(25.97,'url(#steel)',0,1,'M667 490 2394L667 679 2372L675 677 2456L678 504 2465'),
(25.98,'#db2c14',0,1,'M668 563 2405L667 665 2390L678 663 2446L678 564 2458'),
(25.99,'#ffb84a',7,.94,'M669 599 2400L678 602 2451M666 639 2407L674 648 2446'),
(26.4,'url(#bar)',0,1,'M586 677 430L616 638 558L624 1472 691L607 1493 650'),
(26.5,'#10121f',12,.95,'M607 705 498L596 1374 566'),
(26.6,'#f1b560',5,.89,'M617 691 527L612 1456 632'),
(30.35,'url(#patent)',0,1,'M548 780 216L607 803 465L630 279 688L657 253 783L604 272 497L531 327 298'),
(30.36,'#e98934',5,.92,'M598 805 466L625 451 603L614 328 617'),
(31.06,'url(#saffron2)',0,1,'M606 489 531L622 492 655L652 432 876L651 384 878L620 433 657L600 442 530'),
(31.07,'#ffe485',6,.96,'M587 470 483L618 483 638L647 421 894'),
(31.08,'#3f241b',7,.83,'M585 418 456L608 439 553L630 401 774'),
(31.7,'url(#steel)',0,1,'M616 335 570L645 337 849L674 323 941L685 316 1467L667 308 1488L651 309 1015L616 312 625');
-- Quasi-periodic ribs of rubber on the quarter panel.
INSERT INTO body
SELECT 25.61+i*.001,'#08101c',12,1,
 'M658 '||(481+22*i)||' 2098L672 '||(487+22*i)||' 2331' FROM range(5) q(i);
INSERT INTO body
SELECT 25.615+i*.001,'#e8a54d',3,.82,
 'M659 '||(475+22*i)||' 2101L673 '||(482+22*i)||' 2328' FROM range(5) q(i);
-- Quadratic and cubic paths are stored as runs of 3D control points.
CREATE TABLE vertices AS
SELECT id,c,sw,a,b.ord iv,left(rawpt,1) cmd,
 regexp_extract(rawpt,'(-?[0-9]+) (-?[0-9]+) (-?[0-9]+)',1)::DOUBLE x,
 regexp_extract(rawpt,'(-?[0-9]+) (-?[0-9]+) (-?[0-9]+)',2)::DOUBLE y,
 regexp_extract(rawpt,'(-?[0-9]+) (-?[0-9]+) (-?[0-9]+)',3)::DOUBLE z
FROM body, unnest(regexp_extract_all(d,'[MLQC ]-?[0-9]+ -?[0-9]+ -?[0-9]+')) WITH ORDINALITY b(rawpt,ord);
-- Three rubber tyres, sidewalls, rims, hubcaps. Treads and spokes use
-- distance travelled, so the rotation slows with the approaching vehicle.
CREATE TABLE wheels AS
SELECT *,CASE WHEN k=2 THEN 32. WHEN k=1 THEN 25.67 ELSE .1 END baseid
FROM (VALUES(0,-537.,2034.),(1,537.,2034.),(2,0.,0.)) d(k,xc,zc);
CREATE TABLE circles AS
SELECT baseid+ord*.01 id,c,sw,1. a,i iv,if(i=0,'M','L') cmd,xc+xp x,220+rr*cos(i*pi()/24) y,zc+rr*sin(i*pi()/24) z
FROM wheels,range(49) n(i),
 (VALUES (0,-60,218,'#070913',0),(1,58,220,'url(#rubber)',0),(2,59,205,'#243447',6),(3,61,163,'#232837',4),
 (4,65,143,'url(#steel)',0),(5,68,124,'#141622',0),(6,70,113,'#66452f',6),(7,71,106,'#281a1e',0),
 (8,72,98,'#100e17',0),(9,74,48,'url(#steel)',0),(10,78,37,'url(#bar)',0),(11,79,18,'#090f1c',0)) b(ord,xp,rr,c,sw);
INSERT INTO vertices SELECT * FROM circles;
-- A full tread surface viewed obliquely, in strips from rear to front.
INSERT INTO vertices
SELECT baseid+.001+.00001*i,CASE WHEN i%3=0 THEN '#0f1621' ELSE '#090d16' END,0,1,j,if(j=0,'M','L'),xc+xp,220+220*cos((i+du)*pi()/24),zc+220*sin((i+du)*pi()/24)
FROM wheels,range(24,48) n(i),(VALUES(0,-60,0.),(1,-60,1.03),(2,59,1.03),(3,59,0.)) b(j,xp,du);
CREATE MACRO approach(tt) AS (2600+3260*(4-tt)+230*(4-tt)^2);
CREATE MACRO route(zz) AS (655-122*(greatest(0,(6670-zz)*.001)^1.5));
CREATE MACRO xp3(wx0,wz0) AS (626+1000*wx0/greatest(330.,wz0));
CREATE MACRO yp3(wy0,wz0) AS (412+1000*(615-wy0)/greatest(330.,wz0));
CREATE VIEW rig AS
WITH motion AS (SELECT *,approach(t) zf,route(approach(t)) xf,
 7*sin(14*t)+4*sin(28*t)-30*exp(-1*((t-4.073)*14)^2)+18*exp(-1*((t-4.24)*10)^2) dh,
 .007*sin(7*t)+.004*sin(18*t)+.017*exp(-1*((t-4.15)*5)^2) roll,
 atan(.183*sqrt(greatest(0,(6670-approach(t))*.001)))+.005*sin(7*t) yaw FROM shot)
SELECT *,cos(yaw) co,sin(yaw) si,xp3(xf,zf) fx,yp3(0,zf) fy,1000/greatest(330.,zf) sc,
 xp3(xf-142*sin(yaw),zf-142*cos(yaw)) lx,yp3(644+dh,zf-142*cos(yaw)) ly,1000/greatest(330.,zf-142*cos(yaw)) ls
FROM motion;
CREATE MACRO carx(rr,x0,z0) AS xp3(rr.xf+rr.co*x0+rr.si*z0,rr.zf+rr.co*z0-rr.si*x0);
CREATE MACRO cary(rr,x0,y0,z0) AS yp3(y0+rr.dh+x0*rr.roll,rr.zf+rr.co*z0-rr.si*x0);
-- Seeded decorative details: water beads, lights behind the clearcoat,
-- bright rivets, the perimeter seam and the garland beside the mirror.
CREATE TABLE cartrim AS
SELECT 27.91+i*.000001 id,x,y,188.+x*x*.000265+(y-890)*.185 z,.8+4.5*rnd(i+729) r,
 CASE WHEN i%5=0 THEN '#ffdf7c' ELSE '#a2ddf7' END col0,.17+.57*rnd(i*35) a
FROM (SELECT i,935*(rnd(i+921)-.5) x,917+524*rnd(i+899) y FROM range(320) b(i))
UNION ALL SELECT 27.94+i*.0001,244+32*(i%7),1393-14*(i%7)-32*floor(i/7),271.,6.,'#ffc65f',.54 FROM range(14) b(i)
UNION ALL SELECT 26.33+i*.0001,x,1617-84*(x/540)^2,360+x*x*.000218,4.,'#603115',.74 FROM (SELECT i,-540+36*i x FROM range(31) n(i))
UNION ALL SELECT 30.93+i*.0001,i*301,504+52*k,132-k*12,7.,'#b1cdd7',1 FROM (VALUES (-1),(1)) b(i),range(4) h(k);


CREATE VIEW rolling AS
SELECT baseid+.0801+i*.00001 id, CASE WHEN i%2=0 THEN '#de9d51' ELSE '#82796c' END c, 10. sw,.93 a,iv,
 if(iv=0,'M','L') cmd,xc+77 x,220+radius*cos(ang) y,zc+radius*sin(ang) z
FROM (SELECT *,(zf-2600)/220+2*pi()*i/9+iv*.14 ang FROM wheels,range(9) n(i),(VALUES(0,40),(1,106)) b(iv,radius),rig)
UNION ALL
SELECT baseid+.002+i*.000001 id,'#31404b',4.,.8,iv,if(iv=0,'M','L'),xc+offset0,220+222*cos(ang),zc+222*sin(ang)
FROM (SELECT *,(zf-2600)/220+2*pi()*i/42+.048*abs(iv-1) ang FROM wheels,range(42) n(i),(VALUES(0,-56),(1,0),(2,57)) b(iv,offset0),rig) WHERE sin(ang)<0;
CREATE VIEW wiper AS
SELECT id,c,sw,1 a,iv,if(iv=0,'M','L') cmd,
 len*sin(alpha)+offs*cos(alpha) x,905+len*cos(alpha)-offs*sin(alpha) y,140+len*.166*cos(alpha) z
FROM (SELECT *,.965*sin(7.22*t+.37) alpha FROM rig,
 (VALUES (28.,'#070b15',16,0,0,0),(28.,'#070b15',16,1,365,0),
 (28.1,'#859399',4,0,0,4),(28.1,'#859399',4,1,365,4),
 (28.2,'#0b101b',20,0,144,-33),(28.2,'#0b101b',20,1,487,20),
 (28.3,'#475766',5,0,144,-24),(28.3,'#475766',5,1,487,29))
 k(id,c,sw,iv,len,offs));
CREATE VIEW coachwork AS
WITH allv AS (SELECT * FROM vertices UNION ALL SELECT * FROM rolling UNION ALL SELECT * FROM wiper),
film AS (
SELECT *,1000/greatest(330.,zf+z*co-x*si) scale3,
 CASE WHEN (id<1 OR id BETWEEN 25.67 AND 25.79 OR id>=32 AND id<33.21) THEN 0 ELSE dh+x*roll END bob
FROM allv,rig WHERE t<5.49),
pr AS (
SELECT *,626+(xf+x*co+z*si+CASE WHEN id>=19 AND id<20 THEN sin(t*6)*9-11 ELSE 0 END)*scale3 px,
 412+(615-y-bob)*scale3 py FROM film),
outlines AS (
SELECT id,c,sw,a,avg(scale3) scale3,string_agg(cmd||pt(px,py),'' ORDER BY iv) dd
FROM pr GROUP BY id,c,sw,a HAVING max(px)>-20 AND min(py)<940 AND max(py)>-40)
SELECT id,CASE WHEN sw>0 THEN pen(dd,c,sw*scale3,a) ELSE shape(dd,c,a) END svg FROM outlines;
CREATE VIEW details AS
SELECT id,disk(carx(m,x,z),cary(m,x,y,z),r*sc,r*sc*1.26,col0,if(id BETWEEN 27.939 AND 27.96,a*(.61+.36*cos((id-27.94)*7314-9.42*m.t)),a)) svg
FROM cartrim,rig m WHERE t<4.72 AND
 (id<27 OR id>27.94 OR (x*x+(y-900)^2>215000) OR abs(atan2(x,y-900)-sin(7.22*t+.37)*.965)>.34)
UNION ALL
SELECT 28.7+i*.0001, disk(px,py,sc*(16+rnd(i)*4),sc*16,'#491c18',.94)||
 disk(px-sc*2,py-sc*3,sc*13,sc*14,CASE WHEN i%4=1 THEN '#fff199' WHEN i%3=1 THEN '#e84411' ELSE '#f9970b' END,1)||
 disk(px-sc*5,py-sc*8,sc*7,sc*6,'#ffe976',.8)
FROM (SELECT *,carx(m,x,z) px,cary(m,x,y,z) py FROM (
 SELECT i, t, 1.-i/23. u, 185+19*sin(12*t)*i/23 x,
 1427-23*i y,402+i*5 z FROM range(15) n(i),shot) a,rig m WHERE m.t<4.7)
UNION ALL
SELECT 34.91+i*.0001,disk(xx,yy,54*ss,54*ss,'url(#steel)',1)||disk(xx,yy,46*ss,46*ss,'#29131c',1)||
 disk(xx,yy,38*ss,38*ss,'url(#flame)',1)||disk(xx,yy,23*ss,23*ss,'#ffd143',.91)||
 disk(xx,yy,130*ss,136*ss,'url(#amber)',.91)||disk(xx-5*ss,yy-6*ss,14*ss,13*ss,'url(#whitebulb)',.93)
FROM (SELECT *,carx(m,423*i,147) xx,cary(m,423*i,645,147) yy,1000/greatest(330.,zf-423*i*si+147*co) ss
FROM rig m,(VALUES(-1),(1)) b(i) WHERE t<4.78);
CREATE VIEW headlamp AS SELECT 36. id,
 disk(lx+6*ls,ly+3*ls,152*ls,147*ls,'#080d16',1)||
 disk(lx+4*ls,ly,143*ls,143*ls,'url(#steel)',1)||disk(lx,ly,131*ls,132*ls,'#182332',1)||
 disk(lx,ly,124*ls,124*ls,'url(#steel)',1)||disk(lx,ly,112*ls,112*ls,'#fee979',1)||
 disk(lx,ly,103*ls,102*ls,'url(#whitebulb)',1)||
 disk(lx,ly,ls*488+54,ls*454+43,'url(#amber)',.55)||
 disk(lx,ly,ls*315,ls*315,'url(#gold)',.78)||
 disk(lx,ly,ls*670,ls*31,'url(#lemon)',.6)||
 disk(lx,ly,ls*162,ls*165,'url(#pearl)',.95)||
 disk(lx,ly,ls*62,ls*61,'#fff',.93) svg FROM rig WHERE t<4.55 AND lx+ls*640>0;
CREATE VIEW carshade AS SELECT CASE WHEN t<5.32 THEN
 disk(carx(m,0,1204),cary(m,0,5,1100),814*1000/greatest(410,zf+1050),164*1000/greatest(410,zf+1160),'url(#dark)',.87)||
 disk(carx(m,-210,830),cary(m,0,17,1100),890*1000/greatest(390,zf+1150),225*1000/greatest(390,zf+1090),'url(#dark)',.95)||
 disk(carx(m,547,2034),yp3(0,zf+2034*co-547*si),225*1000/greatest(390,zf+1810),50*1000/greatest(390,zf+1810),'url(#dark)',.93)||
 disk(carx(m,-539,2034),yp3(0,zf+2034*co+539*si),222*1000/greatest(390,zf+1810),54*1000/greatest(390,zf+1810),'url(#dark)',.91)||
 disk(carx(m,0,660),cary(m,0,-320,800),776*sc,561*sc,'url(#dark)',.83)||
 disk(carx(m,0,1139),cary(m,0,-832,900),784*sc,1139*sc,'url(#dark)',.72)||
 disk(fx,fy,sc*361,sc*92,'url(#dark)',.94)||
 disk(lx,fy+273*ls,ls*361+21,ls*1002+80,'url(#amber)',.57)||
 disk(lx,fy+529*ls,ls*183+9,ls*858+101,'url(#gold)',.68)||
 disk(lx,fy+559*ls,ls*88+7,ls*687+97,'url(#lemon)',.83)
 ELSE '' END svg FROM rig m;
CREATE TABLE lampgrid AS
SELECT i,rnd(i+3851) r,rnd(i+3797) s,rnd(i+1342) b,rnd(i+1435) p FROM range(540) b(i);
CREATE VIEW lightrun AS
SELECT coalesce(string_agg(seg(xx-len*.5,yy,xx+len*.5,yy+d*1.4,
 CASE WHEN r<.33 THEN '#fffef3' WHEN r<.73 THEN '#fff6b0' ELSE '#ffb133' END,
 (.43+b*b*1.75)*(1+ls),(.36+.64*s)*sat(1.2-p)*(.96-.28*d)),'' ORDER BY i),'') svg FROM
 (SELECT *,lx+(s-.5+d*.72)*(38+194*ls)*(p+.21) xx,(6+ls*96)*(b+.63)*(p+.3) len
 FROM (SELECT *,tide(lx,yy,t) d FROM (SELECT *,fy+(p*(1034*ls+266))-8 yy FROM rig,lampgrid WHERE t<4.45) WHERE yy<907));


CREATE VIEW motormirror AS
WITH base AS (
 SELECT t,sc,carx(m,-569,285) left0,carx(m,633,2160) right0,
 yp3(32,zf+2154*co-635*si) back0,yp3(0,zf+181) front0,fx
 FROM rig m WHERE t<5.37),
wave AS (
 SELECT *,tide((left0+right0)*.5,yy,t) dw,tide(left0,yy,t+.16) dw2 FROM
 (SELECT *,back0+i*2.8 yy,rnd(i+231) v FROM base,range(175) k(i)) WHERE yy<908),
stretch AS (
 SELECT *,sat((yy-back0)/(front0-back0+4)) g,sat(1-(yy-back0)/(121+1852*sc)) f FROM wave),
patches AS (
 SELECT *,left0+dw2*(6+134*sc)+(v-.5)*(16+189*sc)+(1-g)*(right0-left0)*.63 l,
 right0+(dw-.26)*(7+164*sc)+(v-.5)*(16+144*sc) r FROM stretch)
SELECT coalesce(string_agg(seg(l,yy,r,yy+.81*dw,'#050a15',2.3+v*3.2,f*(.42+.31*v))||
 CASE WHEN v<.54 THEN seg(l,yy,l+(r-l)*(.09+.43*v),yy+.5,CASE WHEN v<.13 THEN '#f69721' ELSE '#315778' END,1.2+v*2.4,.37*f) ELSE '' END||
 CASE WHEN v>.38 THEN seg(r-(r-l)*(.02+.07*dw),yy,r,yy+dw*.61,CASE WHEN v>.79 THEN '#ffbe41' ELSE '#9e4d17' END,1.2+v*.9,.54*f) ELSE '' END,
 '' ORDER BY i),'') svg FROM patches;


-- Four rain depths. Each moving thread retains its world identity until it
-- crosses the frame. The shallow streak angle comes from the crosswind.
CREATE TABLE rainfall AS
SELECT i,layer0,1880*rnd(i*17+2737) x0,1070*rnd(i*17+2404) y0,
 (730+depth0^2*3710)*(.84+.39*rnd(i*17+3715)) spd,
 .5+rnd(i*17+5164)*.82 len0,.094+.057*rnd(i*17+4632) wind0,
 i%5 shade0,depth0
 FROM (SELECT i,CASE WHEN i<1250 THEN 0 WHEN i<1920 THEN 1 WHEN i<2280 THEN 2 ELSE 3 END layer0,
 CASE WHEN i<1250 THEN .21 WHEN i<1920 THEN .48 WHEN i<2280 THEN .75 ELSE 1.11 END depth0 FROM range(2352) n(i));
CREATE VIEW downpour AS
WITH drift AS (
 SELECT *,((x0+5400-t*spd*wind0+4*sin(1.47*t+i))%1880)-140 px,((y0+t*spd)%1070)-89 py,
 spd*(.017+depth0*.002)*len0 len FROM rainfall,shot),
lines AS (
 SELECT *,CASE WHEN px>880 AND py<672 THEN 0 WHEN px<469 AND py>238 AND py<531 THEN 0 WHEN px>lx-ls*283 AND px<lx+ls*284 AND py>ly-ls*230 AND py<ly+ls*440 THEN 2 ELSE 1 END warmth
 FROM drift,rig WHERE px>-5 AND px<1638 AND py<914)
SELECT layer0,shade0,warmth,
 pen(string_agg('M'||pt(px,py)||'l'||pt(-len*wind0,len),'' ORDER BY i),CASE warmth WHEN 1 THEN '#b8e9ff' WHEN 2 THEN '#fffcd5' ELSE '#ffde9c' END,
 .68+depth0^3*1.61,(.102+.057*shade0)*CASE WHEN warmth=2 THEN 1.44 WHEN layer0=3 THEN .62 WHEN layer0=0 THEN .73 ELSE 1 END) svg
FROM lines GROUP BY layer0,shade0,warmth,depth0;
CREATE TABLE runnel AS
SELECT i,mx(u) x,my(u,-.065) y,1.17+rnd(i+1329) ss FROM
 (SELECT i,.075+rnd(i+487)*.91 u FROM range(96) n(i))
UNION ALL SELECT i+200,x,y,.8+rnd(n+798) ss FROM
 (SELECT stall.i,n,ax+len*u x,yy+(yz-yy)*u+17*ss y FROM stall,(SELECT n,rnd(n+819) u FROM range(27) g(n))) WHERE x>0;
CREATE VIEW spouts AS
SELECT string_agg(seg(x-5*drop0,y+drop0^2*181,x-drop0*5.3,y+drop0^2*181+9*ss*drop0,CASE WHEN x>860 THEN '#ffd18b' ELSE '#b4e4ee' END,ss*.83,.68-.61*drop0),
 '' ORDER BY i,x) svg FROM (SELECT *,((rnd(i+218)+t*(1.48+rnd(i)*.64))%1) drop0 FROM runnel,shot);
-- Road impacts: stretched rings seen at a grazing angle, with a crown
-- and two satellite beads near their birth. Radii scale with inverse depth.
CREATE TABLE impacts AS
SELECT i,x,shore(x)+4+(902-shore(x))*rnd(i*17+892) y,
 rnd(i*17+307) phase0,.99+rnd(i*17+419)*1.12 rate0,
 .48+1.3*rnd(i*17+712) scale0,rnd(i*17+798) tint
 FROM (SELECT i,rnd(i*17+29)*1600 x FROM range(540) n(i));
CREATE VIEW rings AS
WITH ring0 AS (
 SELECT *,((phase0+t*rate0)%1) f,(y-407)/362. size0,
 CASE WHEN x>889 OR x<199 OR abs(x-430)<27 THEN '#ffd27d' WHEN tint<.23 THEN '#ebf9ff' ELSE '#8bdaf5' END col0
 FROM impacts,shot),
ring1 AS (
 SELECT *,size0*scale0*(.92+24*sqrt(f)) rx,size0*size0*scale0*(.38+3.74*sqrt(f)) ry,
 sat(1-f)*(.44+.43*tint) alp FROM ring0),
ripples AS (
 SELECT *,'M'||pt(x-rx,y)||'q'||pt(rx,-2*ry)||pt(2*rx,0)||'q'||pt(-rx,2*ry)||pt(-2*rx,0) circ,
 'M'||pt(x-rx*.74,y+ry*.72)||'q'||pt(rx*.61,ry*1.03)||pt(rx*1.49,-.09*ry) arc0 FROM ring1)
SELECT string_agg(
 pen(circ,'#071223',.83+size0*1.84,alp*.84)||
 pen(circ,col0,.4+size0*.79,alp*.65)||
 pen(arc0,col0,.66+size0*.89,alp*.89)||
 CASE WHEN f<.215 THEN
   pen('M'||pt(x-rx*.63,y-ry*.52)||'Q'||pt(x-rx*.3,y-ry*1.72)||pt(x-rx*(.19+tint*.63),y-size0*9*scale0*(1-f*4.4)),
    col0,.65+size0*.84,alp*.7)||
   pen('M'||pt(x+rx*.64,y+ry*.31)||'Q'||pt(x+rx*.11,y-ry*2.1)||pt(x+rx*(.31+.65*tint),y-size0*6*scale0*(1-f*4.4)),
    col0,.48+size0*.87,alp*.74)||
   disk(x+rx*.24,y-size0*16*scale0*(1-f*4.4),size0*1.06,size0*1.19,col0,alp*.83)||
   disk(x-rx*.7,y-size0*12*scale0*(1-f*4.4),size0*.76,size0*1.03,col0,alp*.72)
 ELSE '' END,'' ORDER BY y,i) svg FROM ripples;
CREATE VIEW curtain AS SELECT
 string_agg(svg,'' ORDER BY layer0,shade0,warmth) FILTER (layer0<2) far0,
 string_agg(svg,'' ORDER BY layer0,shade0,warmth) FILTER (layer0>=2) near0 FROM downpour;


-- Puddle. A bead's birth is tied to the point the wheel occupied at that
-- instant. Thereafter it evolves independently under gravity. The same
-- flow defines a folded two-parameter water sheet and its atomised rim.
CREATE MACRO arch(u0) AS (1.68+3.6*sqrt(u0)-2.36*(u0^4));
CREATE TABLE sheet AS
WITH samples AS (
 SELECT side0,k,n,g,n/44. uu,k/16. vv,side0*115114+g*8303+k*117+n seed0
 FROM (VALUES(-1),(1)) a(side0),range(17) b(k),range(45) c(n),range(2) j(g)),
flow AS (
 SELECT *,3.987+vv*.359+.008*sin(17*uu+vv*9)+.026*g birth,
 .17*sin(51*uu+vv*15)+.082*sin(uu*97+vv*22)+.24*(rnd(seed0)-.5) ripple0
 FROM samples)
SELECT *,approach(birth)-131 z0,route(approach(birth))+side0*62 x0,
 side0*(552+3650*uu+239*ripple0+188*g) vx,
 (arch(uu)+ripple0-.37*g+.24*sin(vv*7+uu*5))*if(side0>0,1027,660) vy,
 -1571+1590*uu+682*g+380*sin(uu*6-vv*4)+289*ripple0 vz
FROM flow;
CREATE VIEW sail AS
WITH flight AS (
 SELECT *,t-birth age0 FROM sheet,shot WHERE t BETWEEN 3.98 AND 5.32),
points AS (
 SELECT *,x0+vx*age0 wx,z0+vz*age0 wz,57+vy*age0-4905*age0^2 wy FROM flight),
proj AS (
 SELECT *,xp3(wx,wz) px,yp3(greatest(0,wy),wz) py FROM points),
corners AS (
 SELECT *,lead(px) OVER step0 nx,lead(py) OVER step0 ny FROM proj
 WINDOW step0 AS (PARTITION BY side0,g,k ORDER BY n)),
quads AS (
 SELECT a.*,b.px px2,b.py py2,b.nx nx2,b.ny ny2,rnd(a.seed0+841) q,
 sat(1.4-a.age0*1.82)*sat(a.age0*33)*sat((a.wy+19)/99.)*(1-a.g*.53)*if(a.side0<0,.47,.89) alpha0
 FROM corners a INNER JOIN corners b ON a.n=b.n AND a.k=b.k+1 AND a.side0=b.side0 AND a.g=b.g
 WHERE a.wy>-17 AND a.age0>0 AND a.wz>830 AND a.n<44 AND a.px BETWEEN -115 AND 1716),
paint AS (
 SELECT *,quad2(px,py,nx,ny,nx2,ny2,px2,py2) dd,
 CASE WHEN q<.09 THEN '#0c2741' WHEN q<.36 THEN '#22597b' WHEN q<.62 THEN '#65acc3'
 WHEN px>819 AND q<.82 THEN '#ffcb75' ELSE '#cbefff' END cc,
 CASE WHEN px>800 AND q>.3 THEN '#ffe5ad' WHEN px<432 THEN '#acebfe' ELSE '#dbf6ff' END rim0
 FROM quads)
SELECT coalesce(string_agg(
 disk(px,py,(17+q*23)*(1+age0),(13+q*21)*(1+age0),
 CASE WHEN px>843 AND q>.52 THEN 'url(#gold)' WHEN q>.51 THEN 'url(#misty)' WHEN q>.2 THEN 'url(#aqua)' ELSE 'url(#dark)' END,
 alpha0*(.28+q*.48))||
 CASE WHEN q>.39 THEN
 pen('M'||pt(px,py)||'q'||pt((px2-px)*.15,(py2-py)*.4)||pt((px2-px)*.57,(py2-py)*.5),
 if(q>.67,rim0,cc),.85+3.3*q,alpha0*(q*.47+.16)) ELSE '' END,
 '' ORDER BY g DESC,side0,k,n),'') svg FROM paint;
-- Mist and shattering drops. A fraction of these travel beyond the sheet.
CREATE TABLE atom AS
WITH seeds AS (
 SELECT i,if(rnd(i*59+164)>.199,1,-1) side0,rnd(i*59+191) u,rnd(i*59+234) v,
 rnd(i*59+183) p,rnd(i*59+394) q,rnd(i*59+122) r,rnd(i*59+482) s,rnd(i*59+276) l,
 rnd(i*59+199) m FROM range(4920) n(i)),
initial AS (
 SELECT *,3.981+.45*v^1.47 birth FROM seeds)
SELECT *,approach(birth)-164+q*170 z0,route(approach(birth))+side0*58 x0,
 side0*(312+4284*u+706*(q-.5))*(.82+.39*l) vx,
 arch(u)*(.19+p*.97+.28*q)*if(side0>0,1033,717) vy,
 -2420+1766*u+2098*r vz,1.23+7.2*s^3 rad0 FROM initial;
CREATE VIEW powder AS
WITH air AS (
 SELECT *,t-birth age0 FROM atom,shot WHERE t BETWEEN 3.98 AND 5.64),
particle AS (
 SELECT *,x0+vx*age0 wx,z0+vz*age0 wz,37+vy*age0-4905*age0^2 wy,
 .0028+m*.0043 dt FROM air WHERE age0>=0),
proj AS (
 SELECT *,xp3(wx,wz) px,yp3(wy,wz) py,xp3(wx-vx*dt,wz-vz*dt) qx,
 yp3(wy-(vy-9810*age0)*dt,wz-vz*dt) qy,
 rad0*1000/wz rr,sat(wy/73)*sat(1.56-age0*1.54)*(.56+.41*m)*if(side0<0,.84,.98) a0
 FROM particle WHERE wy>-6 AND wz>750),
paint AS (
 SELECT *,CASE WHEN m<.1 THEN '#266688' WHEN px>862 OR (px<360 AND m<.47) THEN '#ffdfa4' WHEN l>.47 THEN '#e6faff' ELSE '#89d4f2' END cc
 FROM proj WHERE px BETWEEN -28 AND 1625 AND py BETWEEN -31 AND 927)
SELECT coalesce(string_agg(
 CASE WHEN s>.78 THEN
 disk(px,py,rr*1.54,rr*1.54,if(px>841,'url(#gold)','url(#aqua)'),a0*.59)||
 disk(px,py,rr*.84,rr*.97,'#20536a',a0*.51) ELSE '' END||
 seg(px,py,qx,qy,cc,rr,a0)||
 CASE WHEN s>.68 THEN disk(px,py,rr*.52,rr*.52,'#fffbe9',a0) ELSE '' END,
 '' ORDER BY wz DESC,i),'') svg FROM paint;


-- Thin persistent bow sprays at all three contacts. The rear wheel
-- crosses the deeper water after the main plume has lifted.
CREATE TABLE skims AS
SELECT *,if(rnd(i*27+626)>.5,1,-1) side0,
 rnd(i*27+702) phase0,rnd(i*27+715) h0,rnd(i*27+723) w0,rnd(i*27+551) r0
FROM wheels,range(154) a(i);
CREATE VIEW skimming AS
WITH batch AS (
 SELECT *,((phase0+t*(2.72+1.53*h0))%1) f,
 (1+if(k=1,2.22*exp(-1*((t-4.81)*5.3)^2),if(k=2,1.95*exp(-1*((t-4.23)*7)^2),0.))) thrust,
 xf+xc*co+zc*si wx0,zf+zc*co-xc*si wz0 FROM skims,rig WHERE t<5.39),
arc AS (
 SELECT *,wx0+side0*(56+f*(78+322*w0)*thrust) wx,wz0+f*(71+382*h0) wz,
 thrust*(9+(9+82*h0)*4*f*(1-f)) wy FROM batch WHERE wz0>510),
point AS (
 SELECT *,xp3(wx,wz) px,yp3(wy,wz) py,1000/wz ss FROM arc)
SELECT coalesce(string_agg(seg(px,py,px-side0*ss*(4+23*w0),py+ss*20*(.46-f)*thrust,
 CASE WHEN r0<.24 THEN '#316b83' WHEN k=1 AND r0<.72 THEN '#ffdc99' ELSE '#caf5ff' END,
 ss*(1.55+6.91*r0),(.37+.61*r0)*sat((1-f)*1.7)),'' ORDER BY k,i),'') svg FROM point WHERE px BETWEEN -32 AND 1632 AND py BETWEEN -20 AND 926;
-- Perspective rings radiating from the first impact, the wake and the
-- shower landing on either side. The phase disperses after the auto leaves.
CREATE TABLE sources AS SELECT * FROM (VALUES
 (0,3.986,-347,2592,893,.92),
 (1,4.17,-584,2041,776,.86),
 (2,4.38,-1025,1432,826,.72),
 (3,4.683,543,2079,786,.68),
 (4,4.849,1211,2512,765,.68),
 (5,4.602,283,2341,859,.93),
 (6,4.921,134,1742,604,.77),
 (7,5.023,1568,2402,647,.54)
 ) v(k,t0,wx0,wz0,speed0,force0);
CREATE VIEW aftermath AS
WITH wavefront AS (
 SELECT *,n*pi()/82 theta,(t-t0) age0,
 89+(t-t0)*speed0-(j*74+j*j*2.5)*(1+.055*(t-t0)) rad0
 FROM sources,shot,range(165) a(n),range(5) b(j) WHERE t>t0 AND (k<3 OR j<3)),
front AS (
 SELECT *,rad0+7*sin(theta*9+j+age0*4)+8*cos(theta*16+age0*5)+6*sin(theta*29+age0*4+j) rr,
 force0*sat(age0*6)*sat(1.22-.36*age0)*sat(rad0/114.)*(1-.133*j)*sat(.72+.37*cos(theta*6+age0*4.4+j*.84)+.21*sin(theta*14-age0*4+j*3.8)) aa
 FROM wavefront WHERE rad0>20),
projection AS (
 SELECT *,wz0+rr*sin(theta) wz,wx0+rr*cos(theta) wx FROM front),
bounds AS (
 SELECT *,xp3(wx,wz) px,yp3(0,wz) py FROM projection),
linework AS (
 SELECT *,lead(px) OVER wnx qx,lead(py) OVER wnx qy FROM bounds
 WINDOW wnx AS (PARTITION BY k,j ORDER BY n)),
outlines AS (
 SELECT *,CASE WHEN px>886 THEN '#ffd57d' ELSE '#80d8f1' END rim,
 rnd(k*4586+n*47+j*19) v FROM linework
 WHERE py<970 AND px>-122 AND px<1722 AND qx IS NOT NULL AND aa>.065)
SELECT coalesce(string_agg(
 seg(px,py,qx,qy,'#030918',1.94+15677/wz,aa*(.41+.20*v))||
 seg(px,py-2764/wz,qx,qy-2641/wz,rim,.72+5732/wz,aa*(.30+.67*v))||
 CASE WHEN v>.55 THEN seg(px,py-3948/wz,qx,qy-4116/wz,CASE WHEN px>838 THEN '#fff5ca' ELSE '#e4faff' END,.31+2211/wz,.81*aa) ELSE '' END,
 '' ORDER BY k,j,n),'') svg FROM outlines;

CREATE VIEW shadows AS
SELECT string_agg(seg(x+dd-ww,y+len0,x+dd+ww,y+len0-.21,'#050a18',4.2,.52*sat(1.09-u)),''
 ORDER BY i,n) svg FROM (
 SELECT *,n*3.3 len0, n*3.3/(128*s) u,tide(x,y+n*3.3,t)*(5+n*.38) dd,(13+3*cos(n*.32)+4*rnd(i*97+n))*s ww
 FROM passers,shot,range(86) n(n)) WHERE u<1;


-- Slender rivulets cling to lacquer, glass and rear vinyl. The smaller
-- droplets remain pinned and the larger ones slide under their own weight.
CREATE TABLE patina AS
SELECT i,j,rnd(seed0+67) u,rnd(seed0+47) v,rnd(seed0+74) q,
 rnd(seed0+91) r,1.1+3.3*rnd(seed0+135)^2 rad0
FROM (SELECT i,j,i*941+157*j seed0 FROM range(124) n(i),range(4) l(j));
CREATE VIEW rivulets AS
WITH tracks AS (
 SELECT *,((v+t*.016*(1+q^4*7))%1) dv FROM patina,rig WHERE t BETWEEN 1.8 AND 5.37),
localspace AS (
 SELECT *,
 CASE j WHEN 0 THEN 866*(u-.5) WHEN 1 THEN 1021*(u-.5) WHEN 2 THEN 662 ELSE 650 END x,
 CASE j WHEN 0 THEN 1430-487*dv WHEN 1 THEN 786-341*dv WHEN 2 THEN 1425-690*dv ELSE 680-212*dv END y,
 CASE j WHEN 0 THEN 311.-121*dv+.00033*(870*(u-.5))^2 WHEN 1 THEN 12+459*(u-.5)^2+85*dv WHEN 2 THEN 1911+444*u ELSE 1419+911*u END z,
 CASE j WHEN 0 THEN 27.95 WHEN 1 THEN 31.84 ELSE 25.997 END id0
 FROM tracks WHERE j>0 OR abs(atan2(866*(u-.5),530-487*dv)-.965*sin(7.22*t+.37))>.5),
beads AS (
 SELECT *,carx(m,x,z) px,cary(m,x,y,z) py,
 1000/greatest(330,zf+z*co-x*si) ss,CASE WHEN j>1 OR x>305 THEN '#ffd58c' ELSE '#a1ddef' END col0
 FROM localspace m WHERE j<>1 OR abs(x)>123)
SELECT id0 id,string_agg(
 seg(px,py,px-ss*q*1.74,py+ss*(1.91+q^7*42),col0,ss*rad0*.82,(.16+r*.46)*sat(ss*5))||
 CASE WHEN q>.71 THEN disk(px,py+ss*(2+q^7*42),rad0*ss,rad0*ss*1.24,col0,.47) ELSE '' END,'' ORDER BY j,i) svg
FROM beads WHERE px BETWEEN -7 AND 1610 AND py BETWEEN -20 AND 920 AND ss>.099 GROUP BY id0;
CREATE VIEW halation AS SELECT
 disk(619+13*sin(t*1.66),383,241,172,'url(#misty)',.31+.047*sin(t*1.31))||
 disk(379,440,263,144,'url(#aqua)',.18)||
 disk(936,454,172,124,'url(#gold)',.21)||
 disk(1331,303,384,202,'url(#amber)',.17+.017*sin(t*5.71))||
 disk(156,397,175,201,'url(#amber)',.24)||
 disk(1052,532,591,89,'url(#aqua)',.11)||
 disk(299,485,612,89,'url(#misty)',.13) svg FROM shot;

CREATE VIEW bodygroup AS
SELECT coalesce(string_agg(svg,'' ORDER BY id,svg),'') svg FROM
 (SELECT * FROM coachwork UNION ALL SELECT * FROM details UNION ALL SELECT * FROM rivulets UNION ALL SELECT * FROM headlamp);
-- FRAME
WITH
chase AS (
 SELECT 2 z,string_agg(
 disk(x,y,7*r,7*r,'url(#gold)',power0*.65)||
 disk(x,y,2.4*r,2.4*r,'url(#lemon)',power0*.96)||
 disk(x,y,r,r,'url(#whitebulb)',power0),'' ORDER BY i,j) svg FROM
 (SELECT *,sat(.48+.87*cos((i*CASE WHEN j<2 THEN 1 ELSE -1 END-12*t+j*1.5)*pi()/4)) power0 FROM bulbs,shot)
),
shimmer AS (
 SELECT 4 z,string_agg(seg(xx-len0*.5,y0,xx+len0*.5,y0+1.2*wave0,col0,wid0,a0*(.78+wave0*.36)*if(i>12,1+.23*sin(x0*.071-9.42*t),1.)),'' ORDER BY n,i) svg FROM
 (SELECT *,x0+wave0*(5+ww*.41+28*p) xx FROM
 (SELECT *,tide(x0,y0,t)+.93*undercurrent(x0,y0,t) wave0 FROM refgrid,shot))
),
texture AS (
 SELECT 5 z,string_agg(seg(x0+d*14,y0,x0+d*14+4+rr*rr*69*(y0-394)/390.,y0+d*.96,
 CASE WHEN rn<.6 THEN '#050b18' ELSE '#79cbea' END,.3+1.86*r*r,(.1+abs(d)*.55)*CASE WHEN rn<.6 THEN 1 ELSE .49 END),'' ORDER BY i) svg FROM
 (SELECT *,tide(x0,y0,t)+.51*undercurrent(x0,y0,t) d FROM grainbed,shot)
)
SELECT '<svg width="'||w||'" height="'||h||'" viewBox="0 0 1600 900" xmlns="http://www.w3.org/2000/svg"><defs>'||shaders.svg||bed.clip||'</defs><g stroke-linecap="round" stroke-linejoin="round">'||
 background.svg||shelter.svg||chase.svg||bed.svg||shadows.svg||shimmer.svg||carshade.svg||motormirror.svg||texture.svg||lightrun.svg||rings.svg||aftermath.svg||'</g>'||spouts.svg||halation.svg||curtain.far0||bodygroup.svg||skimming.svg||sail.svg||powder.svg||curtain.near0||'</g>'||box(0,0,1600,900,'url(#vin)',1)||'</svg>' FROM shot,shaders,background,chase,bed,shimmer,texture,carshade,lightrun,bodygroup,motormirror,rings,spouts,curtain,sail,powder,skimming,aftermath,shelter,shadows,halation;
