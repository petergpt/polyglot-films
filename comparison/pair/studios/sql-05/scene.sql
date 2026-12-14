-- La Rosa del Agua
-- Camera points toward a sunlit opening in a hypostyle hall.
CREATE MACRO n(_val) AS CAST(round((_val)::DOUBLE,2) AS VARCHAR);
CREATE MACRO fine(_val) AS CAST(round((_val)::DOUBLE,5) AS VARCHAR);
CREATE MACRO xy(_x,_y) AS n(_x)||' '||n(_y);
CREATE MACRO sat(_val) AS greatest(0.,least(1.,(_val)::DOUBLE));
CREATE MACRO ease(_l,_r,_v) AS (0.5-0.5*cos(pi()*sat(((_v)-(_l))/((_r)-(_l)))));
CREATE MACRO mix(_l,_r,_a) AS ((_l)+((_r)-(_l))*(_a));
CREATE MACRO rnd(_v) AS ((hash((_v)::BIGINT)%10000019)/10000019.0);
CREATE MACRO paint(_name) AS 'url(#'||_name||')';
CREATE MACRO ga(_a) AS '<g opacity="'||fine(_a)||'">';
CREATE MACRO tr(_x,_y) AS 'translate('||xy(_x,_y)||') ';
CREATE MACRO sc(_x,_y) AS 'scale('||fine(_x)||' '||fine(_y)||') ';
CREATE MACRO rot(_a) AS 'rotate('||n(_a)||') ';
CREATE MACRO grp(_val) AS '<g transform="'||_val||'">';
CREATE MACRO atp(_x,_y) AS grp(tr(_x,_y));
CREATE MACRO ref(_name,_tr) AS '<use xlink:href="#'||_name||'" transform="'||_tr||'"/>';
CREATE MACRO fig(_d,_color) AS '<path fill="'||_color||'" d="'||_d||'"/>';
CREATE MACRO stroke(_d,_color,_size) AS '<path fill="none" stroke="'||_color||'" stroke-width="'||n(_size)||'" d="'||_d||'"/>';
CREATE MACRO ell(_x,_y,_rx,_ry,_c) AS '<ellipse cx="'||n(_x)||'" cy="'||n(_y)||'" rx="'||n(_rx)||'" ry="'||n(_ry)||'" fill="'||_c||'"/>';
CREATE MACRO dot(_x,_y,_r,_c) AS ell(_x,_y,_r,_r,_c);
CREATE MACRO box(_x,_y,_w,_h,_c) AS '<rect x="'||n(_x)||'" y="'||n(_y)||'" width="'||n(_w)||'" height="'||n(_h)||'" fill="'||_c||'"/>';
CREATE MACRO spot(_pct,_c) AS '<stop offset="'||_pct||'%" stop-color="'||_c||'"/>';
CREATE MACRO grad(_id,_axis,_val) AS '<linearGradient id="'||_id||'" '||_axis||'>'||_val||'</linearGradient>';
CREATE MACRO vert(_id,_val) AS grad(_id,'x2="0" y2="1"',_val);
CREATE MACRO horiz(_id,_val) AS grad(_id,'',_val);
CREATE MACRO radial(_id,_x,_y,_r,_val) AS '<radialGradient id="'||_id||'" cx="'||_x||'%" cy="'||_y||'%" r="'||_r||'%">'||_val||'</radialGradient>';
CREATE MACRO glow(_id,_col) AS radial(_id,50,50,50,spot(0,_col)||'<stop offset="1" stop-color="'||_col||'" stop-opacity="0"/>');
CREATE MACRO metal(_id,_a,_b,_c,_d) AS horiz(_id,spot(0,_c)||spot(12,_a)||spot(28,_b)||spot(54,_c)||spot(84,_d)||spot(98,_b));
CREATE MACRO stripes(_id,_a,_b,_c,_d) AS vert(_id,spot(0,_a)||spot(15,_b)||spot(52,_c)||spot(100,_d));

CREATE TABLE base AS
SELECT
 vert('sky',spot(0,'#71adb5')||spot(65,'#daece3')||spot(100,'#fff3ca'))||
 vert('water',spot(0,'#d9eddf')||spot(21,'#a4cac2')||spot(53,'#86b0ac')||spot(90,'#517d84')||spot(100,'#2d5364'))||
 grad('light','x1="0" y1="0" x2=".52" y2="1"',spot(0,'#fef6bf')||spot(39,'#ffe5a5')||spot(100,'#c68954'))||
 grad('stone','x1="0" y1=".3" x2="1" y2=".7"',spot(0,'#b97751')||spot(41,'#efc486')||spot(75,'#edcf93')||spot(100,'#ae6d47'))||
 grad('brick','x1="0" y1=".3" x2="1" y2=".7"',spot(0,'#823433')||spot(37,'#9a362a')||spot(71,'#d56a3f')||spot(100,'#ae412d'))||
 vert('vault',spot(0,'#411e26')||spot(80,'#713c34')||spot(100,'#b16a47'))||
 metal('marble','#fff4cd','#f8d597','#b37750','#56332f')||
 metal('gold','#ffffdc','#ffcd60','#c87023','#632a1a')||
 metal('brass','#fff0a4','#d19a4e','#8a4325','#4a2122')||
 metal('jade','#81c4be','#397574','#174651','#102639')||
 stripes('capmetal','#7a3c29','#fff0a3','#cf8e47','#72362b')||
 stripes('stripe','#65262d','#b04d2c','#e38345','#973a29')||
 horiz('cypress',spot(0,'#aaac60')||spot(26,'#6d8e5f')||spot(89,'#274d42')||spot(100,'#2d4b46'))||
 glow('sun','#ffe5a4')||glow('mist','#ffface')||glow('shade','#1f1325')||
 glow('spark','#fff6bb')||glow('redlight','#ff4b26')||
 radial('vign',51,45,68,'<stop offset="38%" stop-color="#14051a" stop-opacity="0"/><stop offset="80%" stop-color="#261127" stop-opacity=".23"/><stop offset="100%" stop-color="#100822" stop-opacity=".56"/>')||
 '<g id="star"><path fill="#eab663" d="M0 -11L4 -9L8 -8L9 -4L11 0L9 4L8 8L4 9L0 11L-4 9L-8 8L-9 4L-11 0L-9 -4L-8 -8L-4 -9Z"/><path fill="#1c4a52" d="M0 -10L3 -6L7 -7L6 -3L10 0L6 3L7 7L3 6L0 10L-3 6L-7 7L-6 3L-10 0L-6 -3L-7 -7L-3 -6Z"/>'||
 fig((SELECT string_agg('M0 0Q'||xy(5*sin(k-.48),5*cos(k-.48))||' '||xy(8*sin(k),8*cos(k))||'Q'||xy(5*sin(k+.48),5*cos(k+.48))||' 0 0','' ORDER BY i) FROM (SELECT i,i*pi()/4 k FROM range(8) r(i))),'#99ccc0')||
 dot(0,0,2,'#e4a454')||'</g>'||
 '<g id="burst">'||
 fig((SELECT string_agg('M0 0L'||xy(7*sin(k-.18),7*cos(k-.18))||' '||xy(17*sin(k),17*cos(k))||' '||xy(7*sin(k+.18),7*cos(k+.18))||'Z','' ORDER BY i) FROM (SELECT i,i*pi()/8 k FROM range(16) r(i))),'#ffd990')||
 dot(0,0,4,'#c48242')||dot(0,0,2,'#fff6bc')||'</g>'||
 '<g id="capital">'||
 box(-42,-5,84,7,paint('capmetal'))||box(-31,1,62,4,paint('brass'))||box(-25,1,50,4,paint('brass'))||
 fig('M-24 4H24L17 23H-17Z',paint('marble'))||
 (SELECT string_agg(grp(tr(i*6,0)||sc(1,1-.015*i*i))||fig('M0 23Q-6 16 -4 9Q-3 6 0 8Q4 7 4 12Q4 16 0 23',paint('brass'))||dot(0,9,1.4,'#f4c974')||'</g>','' ORDER BY i) FROM range(-3,4) r(i))||
 box(-19,22,38,3.5,paint('gold'))||box(-17,25,34,2,paint('brass'))||'</g>'||
 '<g id="col">'||
 box(-14,12,28,196,paint('marble'))||box(-14,22,28,5,'#703a2b')||
 box(-14,29,28,1.5,'#fdd693')||box(-14,32,28,1,paint('brass'))||
 ga(.22)||fig('M-14 26L14 26V154L-14 105Z','#65372f')||'</g>'||
 box(-14,135,28,57,paint('jade'))||
 (SELECT string_agg(box(-15,y,30,2.8,paint('gold'))||box(-14,y+4,28,.8,paint('brass')),'' ORDER BY y) FROM (VALUES(130),(137),(186),(193)) r(y))||
 ref('star',tr(-3,151)||sc(.91,.91))||ref('star',tr(-3,173)||sc(.91,.91))||
 box(-17,200,34,7,paint('brass'))||box(-21,207,42,12,paint('marble'))||
 box(-24,219,48,4,paint('gold'))||box(-25,223,50,5,paint('brass'))||
 ref('capital','')||'</g>'||
 '<g id="lamp">'||
 stroke('M0 -260V-21','#442220',1.8)||dot(0,-27,4,paint('gold'))||
 fig('M-13 -5L0 -23L13 -5L11 17L0 26L-11 17Z',paint('brass'))||
 fig('M-10 -4L-5 -4L-4 13L-9 13Z M-3 -4L4 -4L3 13L-2 13Z M6 -4H10L9 13H5Z','#ffcd67')||
 ell(0,6,42,44,paint('sun'))||dot(0,28,3,paint('gold'))||'</g>'||
 '<g id="cedar">'||
 fig('M-6 0L-3 -24Q-20 -33 -14 -65Q-9 -117 0 -149Q6 -121 10 -95Q23 -31 5 -21L4 0Z',paint('cypress'))||
 (SELECT string_agg(ga(.47)||ell(13*(2*rnd(i+400)-1)*(1-y/155),-y,3.8+5*rnd(i+300),7+rnd(i+500)*8,CASE WHEN rnd(i+400)<.45 THEN '#848d46' ELSE '#334c39' END)||'</g>','' ORDER BY i) FROM (SELECT i,30+104*rnd(i+5000) y FROM range(60) r(i)))||'</g>' g;

-- A horseshoe arcade. Each block has a separate warm bevel and a dark intrados.
CREATE MACRO ap(_r,_a) AS xy((_r)*sin(_a),21-(_r)*cos(_a));
CREATE MACRO arcseg(_r1,_r2,_a0,_a1) AS
 'M'||ap(_r1,_a0)||'A'||xy(_r1,_r1)||' 0 0 1 '||ap(_r1,_a1)||'L'||ap(_r2,_a1)||'A'||xy(_r2,_r2)||' 0 0 0 '||ap(_r2,_a0)||'Z';
CREATE TABLE arcade AS WITH
 voussoirs AS (SELECT i,i*pi()/29-pi()/2 a0,(i+1)*pi()/29-pi()/2 a1 FROM range(29) r(i)),
 blocks AS (SELECT string_agg(
 fig(arcseg(197,240,a0-.001,a1+.001),CASE WHEN i%2=0 THEN paint('brick') ELSE paint('light') END)||
 stroke('M'||ap(198,a0)||'L'||ap(239,a0),'#783221',.9)||
 stroke('M'||ap(199,a0+.004)||'L'||ap(240,a0+.004),'#efb778',.7)||
 ref('burst',tr(250*sin((a0+a1)/2),21-250*cos((a0+a1)/2))||sc(.68,.68))
 ,' ' ORDER BY i) g FROM voussoirs),
 bezels AS (SELECT string_agg(stroke('M'||xy(-r,21)||'A'||xy(r,r)||' 0 0 1 '||xy(r,21),c,s),'' ORDER BY r) g
 FROM (VALUES (177,'#fac376',3),(183,'#6b3029',9),(188,'#e4a253',1.4),(193,'#61292b',6),(196,'#ffdf9a',2.6),(241,'#f5ba69',2),(244,'#61292b',3),(261,'#8a4729',1.5),(264,'#ffdd87',2)) q(r,c,s)),
 beads AS (SELECT fig(string_agg('M'||xy(191*sin(v),21-191*cos(v))||' l2 2 2 -2 -2 -2Z','' ORDER BY i),'#ffd386') g FROM (SELECT i,i*pi()/94-pi()/2 v FROM range(95) q(i)))
 SELECT '<g id="bay"><clipPath id="cut"><rect x="-218" y="-760" width="436" height="782"/></clipPath><g clip-path="url(#cut)">'||
 fig('M-221 -760H221V22H175A175 175 0 0 0 -175 22H-221Z',paint('stone'))||
 fig('M-199 21 A199 199 0 0 1 199 21H177A177 177 0 0 0 -177 21Z',paint('vault'))||
 box(-218,-292,436,46,paint('vault'))||
 box(-218,-277,436,1.5,'#ffd67c')||
 blocks.g||bezels.g||beads.g||
 '</g></g>' g FROM blocks,bezels,beads;

-- Repeating arcade spans, three diminishing levels and their mirror in the pool.
CREATE TABLE hall AS WITH
 levels AS (SELECT * FROM (VALUES(1,1.,.31),(2,1.745,.1),(3,2.92,.02),(4,4.68,0)) q(layer,k,haze)),
 wall AS (
 SELECT layer,k,haze,360+129*k basey,
  grp(tr(960,360-120*k)||sc(k,k))||
  (SELECT string_agg(ref('bay',tr(j*436,0)),'' ORDER BY j) FROM range(-3,4) r(j) WHERE abs(j)*436*k<973+218*k)||
  (SELECT string_agg(ref('col',tr(j*218,21)),'' ORDER BY j) FROM range(-5,6,2) r(j) WHERE abs(j)*218*k<978+18*k)||
  coalesce((SELECT string_agg(ref('lamp',tr(j*436,-23)),'' ORDER BY j) FROM range(-3,4) r(j) WHERE j!=0 AND abs(j)*436*k<1018),'')||
  '</g>' g FROM levels
 ),
 patio AS (
 SELECT 1 i,box(0,0,1920,520,paint('sky'))||
 ell(801,255,403,386,paint('mist'))||
 fig('M0 354L350 280L480 320L674 271L827 342L985 313L1113 292L1360 320L1770 252L1920 321V480H0Z','#b0c5b1')||
 fig('M0 350L690 324L812 369L1102 327L1428 354L1920 299V490H0Z','#869e94')||
 ga(.6)||ell(1000,367,849,136,paint('mist'))||'</g>'||
 (SELECT string_agg(atp(i*38,365-32*rnd(i+888))||box(0,0,41,113,'#e5bc87')||
 box(10,8,31,100,'#ac8165')||box(0,-2,41,4,'#fff3c4')||box(26,13,4,12,'#644b43')||'</g>','' ORDER BY i) FROM range(51) r(i))||
 box(0,395,1920,86,'#dfb17e')||box(0,400,1920,4,'#7b5340')||
 box(0,404,1920,31,'#286066')||
 (SELECT string_agg(ref('star',tr(i*20,419)||sc(.93,.93)),'' ORDER BY i) FROM range(97) r(i))||
 box(0,435,1920,4,'#f6db91')||box(0,440,1920,3,'#a07346')||
 (SELECT string_agg(ref('cedar',tr(960+s*x,440)||sc(sz,sz)),'' ORDER BY x,s) FROM (VALUES(120,.51),(152,1.05),(193,.71),(291,1.3),(354,1.05),(383,1.45),(564,1.),(635,1.33),(684,1.07),(790,1.25),(848,.85)) q(x,sz), (VALUES(-1),(1)) b(s))||
 ga(.47)||ell(960,409,838,249,paint('mist'))||'</g>' g
 UNION ALL SELECT 10,box(0,442,1920,638,paint('water'))
 UNION ALL SELECT 20+layer,grp(tr(0,2*basey)||sc(1,-1))||ga(.35)||grp(tr(960,360-120*k)||sc(k,k))||
 (SELECT string_agg(ref('col',tr(j*218,21)),'' ORDER BY j) FROM range(-5,6,2) r(j) WHERE abs(j)*218*k<978+18*k)||
 CASE WHEN layer<3 THEN stroke('M-218 21A218 218 0 0 1 218 21','#ffd287',68)||'<path d="M-218 21A218 218 0 0 1 218 21" stroke-dasharray="24 24" fill="none" stroke="#a6532a" stroke-width="43"/>'||stroke('M-175 21A175 175 0 0 1 175 21','#6c3530',16) ELSE '' END||
 '</g></g></g>' FROM wall
 UNION ALL SELECT 100+layer,g||ga(haze)||box(-40,-20,2000,basey+20,'#fff2be')||'</g>' FROM wall
 )
 SELECT string_agg(g,'' ORDER BY i) FILTER (i<100) back, string_agg(g,'' ORDER BY i) FILTER(i>=100) frontg FROM patio;


CREATE MACRO floorpt(_x,_d) AS xy(960+(_x)/(_d),360+470/(_d));
CREATE TABLE tiles AS WITH
 grid AS (SELECT i,j, i*158 xx,.54+j*.106 zz,rnd(i*51+j+5000) u FROM range(-41,42) a(i), range(47) b(j) WHERE abs(i)*158<1040*(.54+j*.106)+178),
 tile AS (SELECT i,j,xx,zz,u,'M'||floorpt(xx,zz)||'L'||floorpt(xx+158,zz)||' '||floorpt(xx+158,zz+.106)||' '||floorpt(xx,zz+.106)||'Z' dd FROM grid)
,mat AS (
 SELECT *,CASE WHEN (i+j)%2=0 THEN CASE WHEN u<.5 THEN '#7bb4a6' ELSE '#559896' END ELSE CASE WHEN u<.3 THEN '#fae1ac' ELSE '#e1d6b2' END END hue FROM tile
), pavers AS (
 SELECT hue, fig(string_agg(dd,'' ORDER BY j,i),hue) paving FROM mat GROUP BY hue
), lines AS (
 SELECT j,stroke(string_agg('M'||floorpt(xx,zz)||'L'||floorpt(xx,zz+.106)||' '||floorpt(xx+158,zz+.106),'' ORDER BY i),'#2c5964',1.3/max(zz))||
 stroke('M'||floorpt(-1040*max(zz),max(zz)+.003)||'L'||floorpt(1040*max(zz),max(zz)+.003),'#fff9bb',1.15/max(zz)) edgeg FROM tile GROUP BY j
), deco AS (
 SELECT string_agg('M'||floorpt(xx+79,zz+.014)||'L'||floorpt(xx+137,zz+.053)||' '||floorpt(xx+79,zz+.092)||' '||floorpt(xx+21,zz+.053)||'Z','' ORDER BY j,i) diamonds,
 string_agg('M'||floorpt(xx+79,zz+.023)||'L'||floorpt(xx+88,zz+.042)||' '||floorpt(xx+121,zz+.053)||' '||floorpt(xx+88,zz+.064)||' '||floorpt(xx+79,zz+.082)||' '||floorpt(xx+70,zz+.064)||' '||floorpt(xx+37,zz+.053)||' '||floorpt(xx+70,zz+.042)||'Z','' ORDER BY j,i) stars
 FROM tile WHERE (i+j)%2=0 AND zz<2.8
)
SELECT (SELECT string_agg(paving,'' ORDER BY hue) FROM pavers)||(SELECT string_agg(edgeg,'' ORDER BY j) FROM lines)||fig(diamonds,'#34737b')||fig(stars,'#d2c38d') g FROM deco;

CREATE TABLE surfaces AS SELECT
 ga(.39)||tiles.g||'</g>'||
 ga(.5)||fig('M712 433H1061L1920 990V1080H1121Z M1110 459L1622 445L1920 616V865Z M-30 460H316L1058 1080H590Z','#fff2b5')||'</g>'||
 ga(.32)||fig('M265 729L371 728L990 1090H660Z M517 583L608 583L1539 1080H1372Z M720 487L764 487L1920 924V1016Z M1290 582L1380 582L1920 846V897Z','#173448')||'</g>'||
 ga(.58)||ell(804,604,683,274,paint('sun'))||'</g>'||
 ga(.5)||ell(0,886,716,391,paint('shade'))||ell(1920,890,791,570,paint('shade'))||'</g>'||
 ga(.3)||box(0,442,1920,638,paint('water'))||'</g>' g FROM tiles;

CREATE TABLE glints AS
 SELECT i,1920*rnd(i+1000) x,450+680*rnd(i+3000) y,
 4+46*rnd(i+77040)^3 len,1+2*rnd(i+7203) freq,6.28*rnd(i+32072) phi,rnd(i+7688) b FROM range(800) r(i);

CREATE VIEW shimmer AS
 SELECT string_agg(
 ga(.1+.41*(.5+.5*sin(freq*t+phi))^2)||
 ell(x+4*cos(freq*t+phi),y+sin(phi+t),len*(.65+.3*sin(phi+freq*t)),.24+.64*b,CASE WHEN b>.24 THEN '#fffad7' ELSE '#257182' END)||'</g>'||
 CASE WHEN b>.9 THEN ga(.68*pow(.5+.5*sin(phi+freq*t),4))||dot(x,y,1.6, '#fffccf')||dot(x,y,10,paint('spark'))||'</g>' ELSE '' END,''
 ORDER BY i) g FROM glints,shot;


-- Dye concentrations and an occlusion ramp in the upper crease of each flounce.
CREATE MACRO byteHEX(_val) AS lpad(to_hex(cast(greatest(0,least(255,round(_val))) AS INTEGER)),2,'0');
CREATE MACRO colr(_r,_g,_b) AS '#'||byteHEX(_r)||byteHEX(_g)||byteHEX(_b);
CREATE MACRO silk(_lum) AS colr(32+233*sat(_lum)^.82,3+54*sat(_lum)^4+117*sat(((_lum)-.92)*4),19+30*sat(_lum)+42*sat(_lum)^5+59*sat(((_lum)-.94)*4));
CREATE TABLE dye AS
 SELECT string_agg(vert('silk'||i,
 spot(0,silk(.29*c))||spot(39,silk(.81*c))||spot(78,silk(c))||spot(95,silk(.96*c))||spot(100,silk(.68*c)))||
 vert('lining'||i,spot(0,silk(.67*c))||spot(49,silk(.44*c))||spot(100,silk(.1*c))),''
 ORDER BY i) g FROM (SELECT i,i/65.0 c FROM range(81) q(i));
CREATE MACRO px(_x,_z) AS 960+(_x)*1940/(1940-(_z));
CREATE MACRO py(_y,_z) AS 360+((_y)-360)*1940/(1940-(_z));
CREATE MACRO turnx(_x,_z,_yaw) AS (_x)*cos(_yaw)+(_z)*sin(_yaw);
CREATE MACRO turnz(_x,_z,_yaw) AS (_z)*cos(_yaw)-(_x)*sin(_yaw);
CREATE MACRO ramp(_t) AS CASE WHEN (_t)<=0 THEN 0. WHEN (_t)<=.4 THEN (_t)*.5-.2/pi()*sin(pi()*(_t)/.4) ELSE (_t)-.2 END;
CREATE MACRO turn(_t) AS (2*pi()+4*pi()/2.6*(CASE WHEN (_t)<3 THEN ramp((_t)-1.5)-1.3 ELSE 1.3-ramp(4.5-(_t)) END));
CREATE OR REPLACE TEMP TABLE petalsvg AS SELECT
 radial('petalpink',68,8,94,spot(0,'#ffd0a4')||spot(43,'#ff7972')||spot(91,'#d52035')||spot(100,'#a00920'))||
 radial('petalb',62,10,84,spot(0,'#ff7343')||spot(28,'#e51120')||spot(70,'#b90824')||spot(100,'#65081c'))||
 '<g id="petal">'||fig('M-11 -4Q-6 -10 1 -7C5 -6 6 -10 11 -6Q11 3 3 8Q-4 9 -11 -4',paint('petalb'))||
 fig('M-11 -4Q-5 -10 4 -7Q-3 -7 -5 1Z','#ff9764')||
 fig('M10 -4Q12 4 1 8Q7 4 10 -4','#78051c')||'</g>'||
 '<g id="peachpetal">'||
 fig('M-11 -6Q-9 -9 0 -7Q8 -9 10 -2Q6 10 -1 8Q-14 3 -11 -6',paint('petalpink'))||
 stroke('M-6 -6Q-3 4 4 3','#ff9480',1.1)||'</g>'||
 '<g id="claretpetal">'||
 fig('M-12 -3Q-7 -9 1 -7Q10 -13 12 -3Q9 6 -1 8Q-8 3 -12 -3',paint('ruby'))||
 fig('M-11 -4Q-4 4 6 2Q-3 9 -11 -4','#ec2929')||'</g>' g;


CREATE OR REPLACE TEMP TABLE palette AS
SELECT
 horiz('skin',spot(0,'#fff8c9')||spot(10,'#ffc180')||spot(24,'#f2a369')||spot(49,'#d67848')||spot(73,'#b35433')||spot(93,'#7f3027')||spot(100,'#f59758'))||
 horiz('silkshoe',spot(0,'#ff8558')||spot(20,'#db2026')||spot(49,'#a30a20')||spot(84,'#460d1f')||spot(100,'#d4312c'))||
 horiz('leg',spot(0,'#ffb56a')||spot(18,'#d47541')||spot(43,'#b65837')||spot(75,'#64202a')||spot(100,'#d56640'))||
 vert('neck',spot(0,'#55202a')||spot(33,'#8d3a25')||spot(66,'#ce6538')||spot(100,'#ee9b64'))||
 horiz('bodice',spot(0,'#fb7b38')||spot(7,'#d22a22')||spot(18,'#8b0a19')||spot(35,'#d00e23')||spot(53,'#95061a')||spot(78,'#53051b')||spot(93,'#760b1c')||spot(100,'#ef4e2c'))||
 vert('bosom',spot(0,'#ec3130')||spot(31,'#af0a1e')||spot(79,'#630320')||spot(100,'#2a061a'))||
 radial('face',22,36,80,spot(0,'#ffd890')||spot(24,'#f5aa6c')||spot(63,'#dc774b')||spot(93,'#903125')||spot(100,'#e78354'))||
 radial('hair',37,28,72,spot(0,'#613127')||spot(24,'#311a1d')||spot(71,'#190e19')||spot(87,'#0f0914')||spot(100,'#673024'))||
 radial('ruby',29,20,84,spot(0,'#ffb26f')||spot(11,'#ff3726')||spot(42,'#d30c25')||spot(80,'#6a071e')||spot(100,'#2b0615'))||
 radial('rose',35,19,76,spot(0,'#ffa266')||spot(32,'#ff3e2e')||spot(77,'#ac0c1d')||spot(100,'#55071e'))||
 glow('blush','#ce381d')||glow('tan','#fc9951')||glow('ivory','#ffebac')||
 '<g id="gem">'||dot(0,0,6,paint('gold'))||dot(0,0,4.65,paint('ruby'))||dot(-1.3,-2,.85,'#fff2b4')||'</g>'||
 '<g id="flower">'||
 (SELECT string_agg(grp(rot(i*137)||tr(0,-d*.36)||sc(d*.066,d*.064))||
 fig('M0 11Q-13 0 -10 -8C-8 -14 -3 -16 0 -12C5 -17 11 -13 11 -8Q14 -1 0 11',paint('rose'))||
 stroke('M-10 -8Q-6 -17 0 -12Q6 -17 11 -8','#ff8a5a',1.05)||'</g>','' ORDER BY i) FROM (SELECT i,15.5-i*.93 d FROM range(13) r(i)))||
 dot(-1,-1,3.2,paint('ruby'))||'</g>' g;

CREATE OR REPLACE TEMP MACRO length2(_dx,_dy) AS greatest(.2,sqrt((_dx)^2+(_dy)^2));
CREATE OR REPLACE TEMP MACRO segment(_x,_y,_x1,_y1) AS tr(_x,_y)||rot(-degrees(atan2((_x1)-(_x),(_y1)-(_y))));

-- FRAME
CREATE OR REPLACE TEMP TABLE beat AS
WITH b AS (SELECT t,turn(t) a,ease(1.5,1.9,t)-ease(4.1,4.5,t) velocity,
 ease(1.46,2.38,t)-ease(4.25,5.38,t) lift,
 ease(1.1,1.82,t)-ease(4.22,5.02,t) spin,
 ease(1.43,2.04,t)-ease(4.42,5.42,t) trail,
 ease(4.46,5.87,t) bloom,
 ease(0,1.26,t) prep,ease(1.14,1.53,t) release1,ease(4.19,4.83,t) brake,
 greatest(0,t-4.86) stopage FROM shot)
 SELECT *,
  a-.34+.73*prep-.42*release1+.19*sin(a-.14)*spin-.35*brake+.34*bloom body,
  a-.75*sin(a)-.12+.39*prep-.28*release1-.12*brake+.15*bloom headyaw,
  25-25*spin+7*sin(3*t)*(1-spin)+3.2*sin(a+.22)*spin hipx,
  (6*cos(3.3*t)-3)*(1-spin)+spin*(-11+3*sin(2*a-.4))+6*exp(-5*stopage)*sin(stopage*10) bob,
  9*cos(2.6*t)*(1-spin)-4*sin(2*a)*spin lean,
  -.1+.45*prep-.34*release1+.26*brake-.25*bloom+a hipturn,
  .95*lift+.074*sin(2*a-.6)*spin + .085*sin(10*stopage)*exp(-3*stopage) flare,
  (.7+.32*sin(t*4+.7))*spin-1.07*brake+.8*bloom flutter
 FROM b;

-- A sewn skirt in camera space. Five overlapping gores carry independent
-- radial, vertical and azimuthal travelling waves, damped after the turn.
CREATE OR REPLACE TEMP TABLE cloth AS
WITH samples AS (
 SELECT tier,j,m,j*pi()/144-pi()/2 q,
  m/3. v,
  (tier+1)*.2-(1-m/3.)*CASE WHEN tier=0 THEN .2 ELSE .299 END s,
  beat.*
  FROM range(5) i(tier),range(289) t(j),range(4) k(m),beat
), phases AS (
 SELECT *,q-a*(.83-.17*s)+.36*s*flutter+.16*sin(t*2-s*2)*(1-spin)+.05*tier+.08*v-.46*s*ease(4.45,5.86,t) p,
  sin(q*3-1.65*a-4*s+.74*t) bigpleat,cos(q*2-.7*a-t+4*s) swing FROM samples
), waves AS (
 SELECT *, sin(13*p+.6*sin(5*p)+1.6*s) pleat, sin(19*p+1.22*sin(7*p+.66)+1.8*tier-.35*v) curl,
 cos(19*p+1.22*sin(7*p+.66)+1.8*tier-.35*v) curlslope,
 cos(13*p+.6*sin(5*p)+1.6*s) slope,
 cos(5*p-.5*t+1.8*s) wave,
 9*lift*sin(3*t+6*s+q)*s+4*bigpleat nudge
 FROM phases
), fabric AS (
 SELECT *,
  49+22*ease(0,.19,s)+
  (116*s^1.63)*(1-flare)+(324*s^1.14)*flare+
  v^2*(8+11*s+2*flare)-
  pow(cos(q-hipturn),2)*(13+9*ease(0,.2,s))*pow(1-s,2.65)+
  (s^.76+v^2*.35)*(6*wave+10*pleat+7*curl*v+5*swing)+
  s*(14*bigpleat+6*sin(q+4*t)) r,
  414+bob+304*s-flare*(161*s+15*sin(pi()*s))+
  (5+7*lift)*v^3+pow(s,.76)*(
   5*wave+8*pleat+v^1.8*5*curl+nudge+5*swing+
   flare*(29*wave+11*pleat+19*swing+7*curl*v+15*bigpleat)
  )+5*s*sin(6*s+4*t)-.95*v^2*cos(20*p) yy,
  .39+.1*v+.04*tier-.16*sin(q)+
  .24*slope+.1*curlslope+.094*wave+.051*pleat+.043*swing+
  .17*pow(sat(.5+.5*slope),8)+
  .15*pow(sat(.5-.5*sin(q)),7)*(.54+pleat*.46) luma
 FROM waves
), project AS (
 SELECT *,hipx+r*sin(q)+s*5*sin(t*5)*(1-lift) xx,r*cos(q) zz FROM fabric
)
 SELECT tier,j,m,px(xx,zz) x,py(yy,zz) y,zz,luma,slope,curlslope FROM project;

CREATE OR REPLACE TEMP TABLE ruffles AS
WITH chords AS (
 SELECT tier,j,
 max(x) FILTER (m=0) ax,max(y) FILTER (m=0) ay,
 max(x) FILTER (m=1) bx,max(y) FILTER (m=1) byy,
 max(x) FILTER (m=2) cx,max(y) FILTER (m=2) cy,
 max(x) FILTER (m=3) dx,max(y) FILTER (m=3) dy,
 max(zz) FILTER (m=3) depth,
 sum(luma ORDER BY m)*.25 lum
 FROM cloth GROUP BY tier,j
), faces AS (
 SELECT *,lead(ax) OVER ww ex,lead(ay) OVER ww ey,
 lead(bx) OVER ww fx,lead(byy) OVER ww fy,
 lead(cx) OVER ww gx,lead(cy) OVER ww gy,
 lead(dx) OVER ww hx,lead(dy) OVER ww hy,
 lead(depth) OVER ww fardepth,
 lead(lum) OVER ww far_lum FROM chords WINDOW ww AS (PARTITION BY tier ORDER BY j)
), design AS (
 SELECT *,j<144 nearhalf,
 'M'||xy(ax,ay)||'C'||xy(bx,byy)||' '||xy(cx,cy)||' '||xy(dx,dy)||'L'||xy(hx,hy)||'C'||xy(gx,gy)||' '||xy(fx,fy)||' '||xy(ex,ey)||'Z' panel,
 'M'||xy(dx,dy)||'L'||xy(hx,hy) edge,
 'M'||xy(mix(dx,cx,.19),mix(dy,cy,.19))||'L'||xy(mix(hx,gx,.19),mix(hy,gy,.19)) piping,
 (lum+far_lum)*.5 shade,
 (dy+hy)<(ay+ey) reversed
 FROM faces WHERE j<288
), cut AS (
 SELECT *,paint(CASE WHEN reversed THEN 'lining' ELSE 'silk' END||CAST(greatest(1,least(80,round(shade*65))) AS INTEGER)) c,
 CASE WHEN shade>.84 THEN '#fff2a5' WHEN shade>.64 THEN '#ffcf5b' WHEN shade>.37 THEN '#df8430' WHEN shade>.17 THEN '#ad4b20' ELSE '#78282a' END bullion
 FROM design
)
 SELECT nearhalf,string_agg(
 '<path stroke="'||c||'" stroke-width="1.15" fill="'||c||'" d="'||panel||'"/>'||
 stroke(edge,'#570813',4.23)||stroke(edge,bullion,3.14)||
 stroke(piping,bullion,.91)||
 CASE WHEN j%3=0 THEN dot(mix(dx,cx,.32),mix(dy,cy,.32),1.22,bullion) ELSE '' END
 ,''
 ORDER BY tier DESC,depth+fardepth,j) g
 FROM cut GROUP BY nearhalf;


-- The dancer. Moving sections are evaluated as world-space joints and
-- projected before any outline is laid down. Casings taper on either side
-- of the muscle bellies. The ankle of the supporting leg revolves around
-- the same metatarsal contact throughout the phrase.
CREATE OR REPLACE TEMP TABLE legs AS
WITH step AS (
 SELECT *, foot=0 supporting,
 CASE WHEN foot=0 THEN a-.21+.28*prep-.15*release1-.18*brake ELSE a+.69-.46*spin+.28*brake END sole,
 CASE WHEN foot=0 THEN 0 ELSE 87-23*prep+17*bloom-17*spin END footx,
 CASE WHEN foot=0 THEN 0 ELSE -9+23*prep-146*spin-40*brake END footz,
 CASE WHEN foot=0 THEN 827 ELSE 827-66*spin-6*sin(a-.4)*spin END footy
 FROM beat,range(2) r(foot)
), ankle AS (
 SELECT *,CASE WHEN supporting THEN 29+spin*7 ELSE 30+2*sin(2*t) END heelrise,
  turnx(footx,footz,a) tx,turnz(footx,footz,a) tz,
  hipx+turnx(29*(foot*2-1),-7,hipturn) ux,449+bob uy,turnz(29*(foot*2-1),-7,hipturn) uz
 FROM step
), joint AS (
 SELECT *,tx-31*sin(sole) sx,footy-heelrise-10 sy,tz-31*cos(sole) sz,
 turnx(CASE WHEN supporting THEN -5 ELSE 51+20*(1-spin) END,CASE WHEN supporting THEN -2+8*(1-spin) ELSE 24+17*(1-spin) END,a) kx,
 CASE WHEN supporting THEN 616+bob*.53 ELSE 618+bob*.69-49*spin END ky,
 turnz(CASE WHEN supporting THEN -5 ELSE 51+20*(1-spin) END,CASE WHEN supporting THEN -2+8*(1-spin) ELSE 24+17*(1-spin) END,a) kz
 FROM ankle
), screen AS (
 SELECT *,px(tx,tz) x0,py(footy,tz) y0,px(sx,sz) x1,py(sy,sz) y1,px(kx,kz) x2,py(ky,kz) y2,
 px(ux,uz) x3,py(uy,uz) y3,CASE WHEN sin(sole)<0 THEN -1 ELSE 1 END side,
 abs(sin(sole)) outwards,1940/(1940-tz) sf
 FROM joint
), geometry AS (
 SELECT *,length2(x1-x2,y1-y2) calf,length2(x2-x3,y2-y3) thigh,
 greatest(.2,(y0-y1)/sf) heelh,abs(x0-x1)/sf ln,
 13+8*outwards footwide
 FROM screen
)
 SELECT foot,tz,x0,y0,
 grp(segment(x3,y3,x2,y2)||sc(1,thigh/168))||
 fig('M-34 -10C-37 32 -35 85 -21 135Q-20 180 -4 184Q15 186 18 169C19 104 36 75 32 1Z',paint('leg'))||'</g>'||
 grp(segment(x2,y2,x1,y1)||sc(sf,calf/165))||
 fig('M-18 -5C-14 23 -22 32 -19 61C-16 89 -8 116 -10 161Q-10 174 -1 174Q10 176 10 163C9 120 14 107 19 75Q24 39 16 2Q-2 -9 -18 -5',paint('leg'))||
 ga(.44)||fig('M-17 15Q-23 56 -10 101Q-16 41 -9 27Z','#ffd296')||'</g></g>'||
 grp(tr(x0,y0)||sc(side*sf,sf))||
 fig('M'||xy(-ln-11,-heelh+1)||'Q'||xy(-ln-13,-heelh+19)||' '||xy(-12,-9)||'L14 -4Q20 -12 8 -18Q'||xy(-ln+9,-heelh+13)||' '||xy(-ln+10,-heelh-4)||'Z',paint('leg'))||
 fig('M'||xy(-ln-11,-heelh+5)||'Q'||xy(-ln-11,-heelh+21)||' '||xy(-ln-6,-heelh+36)||'l5 1Q'||xy(-ln-6,-heelh+17)||' '||xy(-ln+5,-heelh+13)||'Z','#340e18')||
 fig('M'||xy(-ln-11,-heelh-2)||'q-4 13 4 18Q-6 1 1 1L'||xy(footwide,0)||'q4 -17 -7 -19Q-6 -23 -12 -12Q'||xy(-ln+6,-heelh+14)||' '||xy(-ln+5,-heelh+5)||'Z',paint('silkshoe'))||
 stroke('M-13 -12Q0 -23 11 -18','#feb947',1.65)||
 stroke('M-12 -2Q-1 2 20 -1','#3a0f19',3.35)||
 grp(tr(-ln,-heelh))||stroke('M-10 0Q0 5 11 -1','#780a1d',5.7)||stroke('M-10 -2Q0 2 10 -3','#ed9a3a',1.5)||
 ref('gem',tr(7,0)||sc(.63,.63))||'</g></g>' g
 FROM geometry;


-- Sweetheart bodice and its sewn-in collar band.
CREATE OR REPLACE TEMP TABLE figure AS
 SELECT *,
  958+hipx+lean*1.32+4*sin(body) hx,
  201+bob+3.1*sin(t*3.8)-2.6*prep hy,
  960+hipx+lean torso_x,
  63*sqrt(.36+.64*cos(body)^2)+12 shoulders,
  50+12*cos(body)^2 chest,
  36+5*cos(body)^2 waist,
  44+10*cos(hipturn)^2 seat,
  8*sin(body) bustoffset,
  3.2*cos(3.8*t+.2)+3*spin*sin(2*a)+2*bloom cant,
  5.2*sin(2.45*t+.5)+5.5*sin(a-.75)*spin+7*(1-prep)-8*bloom tilt
 FROM beat;

CREATE OR REPLACE TEMP TABLE corset AS
WITH lip AS (
 SELECT *,j,
  j*pi()/84.-pi()/2 theta,
  j*pi()/84.-pi()/2-body rel
 FROM figure,range(85) r(j)
), profile AS (
 SELECT *,
  bustoffset+chest*sin(theta) xx,
  301+3.8*cos(theta)-8.8*pow(cos(rel),2)+13*pow(sat(cos(rel)),44)+24*sat(-cos(rel))^5+4*sin(rel)^2+cant*sin(theta) yy
 FROM lip
), pattern AS (
 SELECT string_agg(xy(xx,yy),' ' ORDER BY j) edge,
  string_agg(dot(xx,yy+3.1,1.6+1.5*abs(cos(theta)),CASE WHEN j%6=0 THEN '#ffe294' ELSE '#480913' END),''
    ORDER BY j) FILTER(j%3=0) lace,
  string_agg(
   stroke('M'||xy(xx,yy+3)||' Q'||xy(xx*.96,341)||' '||xy(-lean*.6+waist*sin(theta),382)||'Q'||xy(-lean*.9+waist*sin(theta),407)||' '||xy(-lean+seat*sin(theta),424),
   CASE WHEN j%14=0 THEN '#f89734' ELSE '#350415' END,CASE WHEN j%14=0 THEN 1.1 ELSE 2.8 END),''
   ORDER BY j) FILTER(j%7=0 AND j>7 AND j<77) stitch,
  string_agg(dot(-lean+seat*sin(theta),411+9*cos(theta),1+1.6*cos(theta),CASE WHEN j%2=0 THEN '#fff3a5' ELSE '#ea7d21' END),''
  ORDER BY j) FILTER(j%3=0) belt
 FROM profile
), cut AS (
 SELECT *,
  'M'||xy(-19,218)||'C-17 246 -13 254 -43 261 Q'||xy(-shoulders,261-cant)||' '||xy(-shoulders,280-cant)||' Q'||xy(-shoulders-2,294-cant)||' '||xy(bustoffset-chest+4,325)||'L'||xy(bustoffset+chest-4,325)||'Q'||xy(shoulders+2,296+cant)||' '||xy(shoulders,279+cant)||'Q'||xy(shoulders,264+cant)||' 41 260 C13 255 18 240 18 220Z' chestpath,
  'M'||edge||' Q'||xy(chest+bustoffset+6,316)||' '||xy(chest+bustoffset-1,332)||'C'||xy(chest+bustoffset-7,349)||' '||xy(waist-lean*.55,361)||' '||xy(waist-lean*.65,385)||' Q'||xy(waist-lean*.89,401)||' '||xy(seat-lean,426)||'Q'||xy(-lean,439)||' '||xy(-seat-lean,426)||' Q'||xy(-waist-lean*.9,402)||' '||xy(-waist-lean*.65,386)||' C'||xy(-waist-lean*.52,361)||' '||xy(bustoffset-chest+7,349)||' '||xy(bustoffset-chest+1,332)||' Q'||xy(bustoffset-chest-5,319)||' '||xy(bustoffset-chest,306)||'Z' bod,
 'M'||xy(-seat-lean+6,406)||' Q'||xy(-lean,421)||' '||xy(seat-lean-6,406)||' L'||xy(seat-lean,427)||' Q'||xy(-lean,443)||' '||xy(-seat-lean,427)||' Z' cinch
 FROM figure,pattern
)
 SELECT
 atp(torso_x,bob)||
 fig(chestpath,paint('skin'))||
 fig('M-18 231Q-16 255 -37 261Q-8 281 33 260Q15 253 18 221Z',paint('neck'))||
 ga(.52)||fig('M-48 267Q-22 267 0 277Q-25 271 -48 267M10 277Q25 266 42 268Z','#ffda93')||'</g>'||
 ga(.51)||fig('M-17 239Q-12 256 -23 260Q-7 262 2 248Z','#ffb176')||'</g>'||
 stroke('M-22 251Q-21 272 0 282Q21 274 23 253','#57211f',2.9)||
 stroke('M-22 251Q-21 271 0 281Q21 273 23 253',paint('gold'),1.87)||
 CASE WHEN cos(body)>0 THEN ref('gem',tr(2*sin(body),282)||sc(.86,.97)) ELSE '' END||
 fig(bod,paint('bodice'))||
 '<clipPath id="emb"><path d="'||bod||'"/></clipPath><g clip-path="url(#emb)">'||
 ga(.51)||fig('M-84 305Q-7 327 79 300Q82 346 10 350Q-58 353 -84 305',paint('bosom'))||'</g>'||
 ga(.52)||stitch||'</g>'||
 ga(.54)||fig('M-83 308Q-14 330 61 307Q-16 338 -83 308M-60 337Q-28 370 54 386Q-24 367 -60 337M-45 350Q-33 379 61 400Q-24 386 -45 350','#48071a')||'</g>'||
 ga(.38)||fig('M-58 332Q-37 359 44 376Q-32 356 -58 332M-60 353Q-35 377 43 390Q-20 383 -60 353','#ec5137')||'</g></g>'||
 stroke('M'||edge,'#52081d',9.7)||lace||stroke('M'||edge,paint('gold'),3.1)||
 fig(cinch,paint('bosom'))||stroke('M'||xy(-seat-lean+6,406)||'Q'||xy(-lean,421)||' '||xy(seat-lean-6,406),paint('gold'),2.25)||
 belt||stroke('M'||xy(-seat-lean,426)||'Q'||xy(-lean,441)||' '||xy(seat-lean,426),paint('gold'),2.8)||
 ref('flower',tr(-lean+seat*sin(hipturn-.72),416+8*cos(hipturn-.72))||sc(.9*sat(cos(hipturn-.72)*2),.81))||
 '</g>' g FROM cut;


-- Flamenco braceo. The hand follows the elbow, trailing a beat at each
-- extremum. The two wrists have separate carriage and finger articulations.
CREATE OR REPLACE TEMP TABLE arms AS
WITH phases AS (
 SELECT *, CASE WHEN side=-1 THEN ease(.08,1.09,t) ELSE ease(.31,1.46,t) END risea,
 CASE WHEN side=-1 THEN ease(.24,1.32,t) ELSE ease(.48,1.56,t) END riseb,
 CASE WHEN side=-1 THEN ease(3.04,3.94,t) ELSE ease(1.62,2.2,t)-ease(2.39,3.14,t)+ease(4.05,4.87,t) END dropa,
 CASE WHEN side=-1 THEN ease(3.18,4.14,t) ELSE ease(1.75,2.28,t)-ease(2.54,3.21,t)+ease(4.24,5.1,t) END dropb,
  ease(4.95,5.74,t) openhand
 FROM figure,(VALUES(-1),(1)) s(side)
), line AS (
 SELECT *,
 radians((CASE WHEN side=-1 THEN 41+116*risea-67*dropa-23*bloom ELSE 55+90*risea-56*dropa-18*bloom END)+spin*6*sin(t*6+.51*side)) a1,
 radians((CASE WHEN side=-1 THEN 21+197*riseb-107*dropb-18*bloom ELSE 75+130*riseb-90*dropb-15*bloom END)+spin*7*cos(4*t+.61*side)) a2,
 radians(CASE WHEN side=-1 THEN 62+115*riseb-108*dropb+51*openhand ELSE 39+127*riseb-96*dropb+64*openhand END +12*sin(t*7-.3*side)) a3,
 radians((11+6*side)+8*cos(t*4+side)-9*risea+18*dropa-side*20*spin-(CASE WHEN side=1 THEN 31 ELSE 0 END)*(ease(1.72,1.97,t)-ease(2.03,2.42,t))) yaw1,
 radians(12+10*side+14*sin(t*3.7+side)-26*riseb+25*dropb-side*12*spin-(CASE WHEN side=1 THEN 24 ELSE 0 END)*(ease(1.74,1.97,t)-ease(2.04,2.39,t))) yaw2
 FROM phases
), joint AS (
 SELECT *,
  turnx(side*59,0,body) xs,
  280+bob+side*cant-9*risea+7*dropa ys,
  turnz(side*59,0,body) zs,
  turnx(side*110*sin(a1)*cos(yaw1),110*sin(a1)*sin(yaw1),body) ux,110*cos(a1) uy,
  turnz(side*110*sin(a1)*cos(yaw1),110*sin(a1)*sin(yaw1),body) uz,
  turnx(side*99*sin(a2)*cos(yaw2),99*sin(a2)*sin(yaw2),body) vx,99*cos(a2) vy,
  turnz(side*99*sin(a2)*cos(yaw2),99*sin(a2)*sin(yaw2),body) vz
 FROM line
), limb AS (
 SELECT *,
  torso_x+xs*1940/(1940-zs) s0,py(ys,zs) s1,
  torso_x+(xs+ux)*1940/(1940-zs-uz) e0,py(ys+uy,zs+uz) e1,
  torso_x+(xs+ux+vx)*1940/(1940-zs-uz-vz) w0,py(ys+uy+vy,zs+uz+vz) w1,
  atan2(side*sin(a3)*cos(body)+.53*sin(body)*sin(a3),cos(a3)*.93) hang,
  (.17+.43*openhand+.11*sin(t*6.8+side)+.1*cos(t*8.4)) spread
 FROM joint
), fingers AS (
 SELECT side,string_agg(
 grp(tr(k*4.82-7.1,22-(k=3)::INTEGER*3.4)||rot((k-1.5)*(-5-16*spread)+7.7*cos(t*7+side+k*.62)*(1-openhand))||sc(1,CASE k WHEN 0 THEN 1 WHEN 1 THEN 1.08 WHEN 2 THEN .98 ELSE .79 END))||
 fig('M-2.58 -1Q-2.52 13 -4.2 20C-5.5 27 -6.1 30 -4.8 32.3Q-3.5 33.5 -2 30Q1 21 2.5 2L2.6 -2Z',paint('skin'))||
 stroke('M-4.5 30L-3.9 27','#b21223',1.4)||'</g>','' ORDER BY k) digits
 FROM limb,range(4) r(k) GROUP BY side
)
 SELECT side,zs+.28*uz dep, zs+uz+vz foredep, s0,s1,e0,e1,w0,w1,
 grp(segment(s0,s1,e0,e1)||sc(CASE WHEN (e1-s1)-.46*(e0-s0)>0 THEN 1 ELSE -1 END,length2(s0-e0,s1-e1)/110))||
 fig('M-17 4C-19 27 -15 62 -11.6 100Q-11 121 1 122Q13 122 12 99Q11 79 16 62Q22 39 18 18C18 -16 -14 -17 -17 4Z',paint('skin'))||
 ga(.43)||fig('M-15 17Q-15 39 -11 70Q-11 37 -8 17Z','#ffd69a')||'</g>'||
 fig('M-18 6Q-17 -13 0 -13Q19 -12 19 11L18 28Q3 39 -19 28Z',paint('bodice'))||
 fig('M-20 11Q-12 4 -3 12Q7 18 20 8L24 25Q14 34 8 28Q0 40 -9 31Q-21 35 -24 26Z',paint('silkshoe'))||
 stroke('M-24 26Q-21 35 -9 31Q0 40 8 28Q14 34 24 25',paint('gold'),2.3)||
 stroke('M-19 8Q0 20 19 8',paint('gold'),1.4)||stroke('M-20 18Q-14 15 -4 20Q5 24 18 17','#ed8337',1.1)||'</g>' upperg,
 grp(segment(e0,e1,w0,w1)||sc(CASE WHEN (w1-e1)-.46*(w0-e0)>0 THEN 1 ELSE -1 END,length2(e0-w0,e1-w1)/99))||
 fig('M-11 -2Q-15 15 -14 31C-12 54 -7 80 -7 97Q-8 104 0 105Q8 104 7 97Q7 71 12 43Q17 16 11 -3Q0 -12 -11 -2',paint('skin'))||
 ga(.48)||fig('M-12 10Q-14 35 -8 59Q-10 28 -7 16Z','#ffd995')||'</g>'||
 stroke('M-9 78Q0 83 9 79','#652821',3.8)||stroke('M-9 77Q0 82 9 78',paint('gold'),2.7)||
 fig('M-9 83Q0 88 9 83L9 94Q0 99 -9 94Z',paint('gold'))||dot(-1,90,3.1,paint('ruby'))||
 '</g>'||
 grp(tr(w0,w1)||rot(-degrees(hang))||sc(side*(.68+.23*abs(cos(body))+.14*openhand),1))||
 fig('M-7 -4C-8 3 -15 9 -12 18Q-10 30 1 28Q11 27 11 17Q11 9 7 0Q2 -6 -7 -4',paint('skin'))||
 digits||
 grp(tr(-5,6)||rot(18+spread*26))||
 fig('M-4 -2Q-7 9 -6 20Q-5 26 -3 25Q1 23 1 14L4 5Z',paint('skin'))||'</g></g>' lowerg
 FROM limb JOIN fingers USING(side);


-- Portrait. A latitude-dependent skin aperture rotates within the hair.
-- Nose, lips, eyes and temples use their respective longitude and relief.
CREATE OR REPLACE TEMP TABLE portrait AS
SELECT *,
 atan2(sin(headyaw),cos(headyaw)) az,
 1-.99*(ease(.36,.44,t)-ease(.44,.56,t)+ease(2.14,2.21,t)-ease(2.21,2.31,t)+ease(4.33,4.42,t)-ease(4.42,4.56,t)+ease(5.17,5.23,t)-ease(5.23,5.31,t)) lids,
 .2+.8*bloom smile
FROM figure;

CREATE OR REPLACE TEMP TABLE mask AS
WITH slices AS (
 SELECT *,radians(fov) arc
 FROM portrait,(VALUES
 (-38.,9,0,.2),(-36,18,0,.27),(-34,22,0,.42),(-32,25,0,.63),(-30,27,0,1.24),(-28,29,0,1.62),
 (-25,31,0,1.9),(-22,32,0,2.45),(-19,33,0,3.21),(-15,34,0,4.64),
 (-11,34,0,6.8),(-7,34,0,8.1),(-3,34,0,9.2),
 (0,34,0,9.6),(5,34,0,10.4),(10,33.5,1,10.4),(15,32,2,10.8),
 (20,30,3,11.2),(24,28,5,11.3),(29,25,7,11.7),(33,22,10,12.9),
 (36,18,13,13.2),(39,14,17,13.6),(42,9,20,14.2),(43,6,22,15.1),(44,3,23,16.)
 ) v(lat,rr,offz,fov)
), shaped AS (
 SELECT lat,rr,offz,az,least(1.46,arc*8.13) halfspan,
  offz*sin(az) midx FROM slices
), outline AS (
 SELECT lat,midx+rr*sin(greatest(-pi()/2,least(pi()/2,az-halfspan))) xl,
 midx+rr*sin(greatest(-pi()/2,least(pi()/2,az+halfspan))) xr
 FROM shaped WHERE abs(az)<pi()/2+halfspan
)
 SELECT 'M'||string_agg(xy(xl,lat),' ' ORDER BY lat)||' L'||string_agg(xy(xr,lat),' ' ORDER BY lat DESC)||'Z' dd FROM outline;

CREATE OR REPLACE TEMP TABLE pair AS
WITH section AS (
 SELECT *, az+side*.421 cen,az+side*1.41 earang,abs(cos(az)) sym
 FROM portrait,(VALUES(-1),(1)) r(side)
), feature AS (
 SELECT *,33.5*sin(cen) eyex, sat(cos(cen)*1.11) eyescale, 35*sin(earang) earx,
  .72+.37*cos(earang) earscale FROM section
)
 SELECT
 string_agg(
 CASE WHEN cos(cen)>0 THEN
 grp(tr(eyex,1.1)||sc(side*eyescale,1))||
 ga(.52)||ell(2,10,17,10,paint('blush'))||'</g>'||
 fig('M-10 -6Q-3 -18 8 -12Q12 -10 14 -9Q6 -11 2 -10Q-5 -9 -7 -6Z','#3c1718')||
 fig('M-9 .1Q-4 -11 10 -6Q13 -4 14 -3Q5 -5 -9 .1','#ad5337')||
 grp(sc(1,lids))||
 fig('M-9 1Q-2 -5 9 -.8Q2 6 -9 1','#ffe7ca')||
 ell(-.7-.7*side,0,3.9,3.8,'#281111')||dot(-.7-.7*side,0,2.5,'#0f0a10')||dot(-.7-1.95*side,-.9,1.15,'#fff9e4')||
 stroke('M-8 1Q2 6.5 9 -1','#792a29',.83)||'</g>'||
 fig('M-9 1Q-2 -5 7 -3Q11 -2 14 -5Q11 0 8 .3Q-1 -2 -9 1','#1b0b15')||
 stroke('M7 -2L11 -6M9 -1L14 -4','#2e151b',.81)||
 '</g>' ELSE '' END,''
 ORDER BY side) eyesg,
 string_agg(
 CASE WHEN cos(earang)>-.17 THEN
 grp(tr(earx,6)||sc(side*earscale,1))||
 ell(0,0,6.5,10.7,paint('face'))||fig('M-3 -3Q2 -10 4 -3Q4 3 0 5Q2 -1 -3 -3','#9f4a33')||
 ref('gem',tr(0,7)||sc(.73,.73))||
 grp(tr(0,11)||rot(-side*(tilt*.4+6*sin(t*6.2)+spin*14*sin(a+.4))))||
 stroke('M0 -3Q-12 9 -6 17Q0 22 6 17Q12 9 0 -3',paint('gold'),2.4)||
 dot(0,16,3,paint('gold'))||ell(0,21,3.8,5.2,paint('ruby'))||dot(-1.1,19,1,'#fff5ab')||'</g></g>' ELSE '' END,''
 ORDER BY side) earg
 FROM feature;

CREATE OR REPLACE TEMP TABLE face AS
WITH details AS (
 SELECT *,34.5*sin(az) mid, abs(sin(az)) sn,sign(sin(az)) sgn,
  29*sin(az) lipx, sat(cos(az)*1.12+.12) lipscale
 FROM portrait,mask,pair
), parts AS (
 SELECT *,
 '<g id="hairbun">'||
 ell(0,0,22,24,paint('hair'))||
 (SELECT string_agg(grp(rot(i*30))||stroke('M-3 -21Q9 -15 7 -5','#7f432d',.87)||'</g>','' ORDER BY i) FROM range(12) r(i))||
 ell(-2,1,14,14,paint('hair'))||'</g>' bun,
 tr(-41*sin(az),-33+4*cos(az))||rot(tilt*.31)||sc(1.12,.96) bunpos,
 CASE WHEN abs(az)<1.84 THEN
 grp(tr(mid,0)||sc(sgn,1))||
 fig('M-2 -4 Q'||xy(1.5+1*sn,5)||' '||xy(4.6+1.9*sn,11)||' Q'||xy(6+2*sn,16)||' '||xy(-.4+3*sn,16)||' Q-6 16 -5 12Q-1 13 -2 -4',paint('face'))||
 fig('M-5 13Q-3 11 -1 14Q5 14 5 12Q3 18 -2 16Z','#a8442e')||
 stroke('M-3 13L-1 14','#6e2925',1)||ell(1+2*sn,10,1.75,3.8,paint('ivory'))||'</g>'
 ELSE '' END noseg,
 CASE WHEN lipscale>0 THEN
 grp(tr(lipx,24)||sc(lipscale,1))||
 fig('M-11 '||n(-3*smile)||'Q-5 -1 -3 -2Q0 -.1 3 -2Q7 -1 11 '||n(-3*smile)||'Q7 5 2 5Q-5 6 -11 '||n(-3*smile)||'Z','#a60722')||
 stroke('M-9 '||n(-1.2*smile)||'Q-1 2 9 '||n(-1.2*smile),'#500e20',1.1)||
 stroke('M-4 3Q0 5 5 2','#ff8662',1.25)||'</g>'
 ELSE '' END mouthg
 FROM details
)
 SELECT
  grp(tr(hx,hy)||rot(tilt))||
  '<defs>'||bun||'</defs>'||
  CASE WHEN cos(az)>=0 THEN ref('hairbun',bunpos) ELSE '' END||
  grp(tr(-4*sin(az),-8))||
  ell(0,0,38,44,paint('hair'))||
  ga(.74)||
  (SELECT string_agg(stroke('M'||xy(14-.4*i,-40)||'Q'||xy(-42+2.6*i,-49)||' '||xy(-37+1.7*i,2+2*i),CASE WHEN i%3=0 THEN '#9c5633' ELSE '#5c2a21' END,.88),''
    ORDER BY i) FROM range(12) r(i))||'</g>'||
  fig('M22 -35Q39 -20 36 4Q28 -24 22 -35','#2b171c')||
  '</g>'||
  coalesce(fig(dd,paint('face')),'')||
  eyesg||noseg||mouthg||earg||
  CASE WHEN cos(az)<0 THEN ref('hairbun',bunpos) ELSE '' END||
  CASE WHEN cos(az-1.18)>-.38 THEN
   grp(tr(39*sin(az-1.22),-24+3*sin(az))||sc(.81*sat((cos(az-1.18)+.38)*2.1),.87))||
   ref('flower',tr(-3,-4)||rot(-21))||ref('flower',tr(-8,13)||rot(45)||sc(.62,.62))||
   ref('flower',tr(12,-12)||rot(63)||sc(.57,.57))||
   '</g>' ELSE '' END||
  '</g>' g
 FROM parts;

CREATE OR REPLACE TEMP TABLE dancer AS
WITH layers AS (
 SELECT CASE WHEN nearhalf THEN 50 ELSE -500 END z,g FROM ruffles
 UNION ALL SELECT -270+tz*.3,g FROM legs
 UNION ALL SELECT 100+dep*.4,upperg FROM arms
 UNION ALL SELECT 100+CASE WHEN foredep>0 THEN 25+foredep*.45 ELSE -25+foredep*.45 END,lowerg FROM arms
 UNION ALL SELECT 100,g FROM corset
 UNION ALL SELECT 133,g FROM face
)
SELECT string_agg(g,'' ORDER BY z,g) g FROM layers;

-- Rose petals roll about their narrow axis. The rising vortex catches
-- them at staggered intervals. Angular momentum decays as it spreads.
CREATE OR REPLACE TEMP TABLE roses AS
WITH seeds AS (
 SELECT i,t, i<139 active_petals, i>=186 drifting,
  rnd(i+685) u,rnd(i+440) v, rnd(i+960) w,
  rnd(i+3256) b, rnd(i+2853) m, rnd(i+4865) k, rnd(i+171) d,
  rnd(i+9835) c
 FROM range(207) r(i),shot
), clocks AS (
 SELECT *, 1.31+1.14*w launch, 4.97+1.7*m land,
  CASE WHEN active_petals THEN 180+310*k ELSE 227+782*u END startR,
  2*pi()*b origin,
  CASE WHEN active_petals THEN ease(1.31+1.14*w,2.77+1.04*k,t) ELSE 0. END rising
 FROM seeds
), airborne AS (
 SELECT *,CASE WHEN drifting THEN 1-ease(-2.6+1.41*k,1.36+2.8*m,t)
  ELSE rising*(1-ease(3.48+.93*v,land,t)) END altitude,
  CASE WHEN active_petals THEN 1.0*ease(launch,land,t) ELSE .0 END caught
 FROM clocks
), trajectory AS (
 SELECT *,
  origin+(.015*t*v+.009*sin(2.5*t+m))+(8.5+5.75*d)*caught+.41*altitude*sin(2*t+origin) phi,
  CASE WHEN active_petals THEN startR+250*caught*(.6+u)+92*altitude*sin(t*4+origin)
  ELSE startR+144*altitude*sin(t*2.5+origin) END radius,
  greatest(0,altitude*(230+570*d+67*sin(t*(5+m)+origin))) rise
 FROM airborne
), stage AS (
 SELECT *,radius*cos(phi) zz,radius*sin(phi) xx,
  2.8*origin+(.7+3.2*b)*t+3*altitude*sin(t*5+origin) rollp,
  360*w+580*caught+altitude*270*sin(t*2+m*5)+9*sin(t+origin) rotp
 FROM trajectory
), pos AS (
 SELECT *,px(xx,zz) xxp, py(824-rise,zz) yyp,py(827,zz) floorline,
  (.42+.71*c+sat((zz-260)/480)*.24)*1940/(1940-zz) scaleval, sat(rise/63) upair
 FROM stage
), art AS (
 SELECT *,
  (1-.91*sat((108-abs(xxp-960))/41)*sat((350-yyp)/65)*sat(zz/70)) alpha,
  CASE WHEN i%9=0 THEN 'peachpetal' WHEN i%5=0 THEN 'claretpetal' ELSE 'petal' END pid,
  scaleval*(.15+.85*upair)*(.3+.7*abs(sin(rollp))) syy, rotp*upair+7*sin(t+origin) theta
 FROM pos WHERE xxp BETWEEN -92 AND 2012 AND (yyp BETWEEN -90 AND 1170 OR floorline<1120)
)
 SELECT i,zz,
 CASE WHEN alpha<.99 THEN ga(alpha) ELSE '' END||
 ref(pid,tr(xxp,yyp)||rot(theta)||sc(scaleval,syy))||
 CASE WHEN alpha<.99 THEN '</g>' ELSE '' END g,
 CASE WHEN floorline<1100 THEN
  CASE WHEN rise<64 THEN ell(xxp+rise*.07,floorline,8*scaleval,2.7*scaleval,paint('shade')) ELSE '' END||
  ref(pid,tr(xxp,2*floorline-yyp+1)||rot(-theta)||sc(scaleval,-syy*.71)) ELSE '' END mirror
 FROM art;

CREATE OR REPLACE TEMP TABLE falling AS
 SELECT coalesce(string_agg(g,'' ORDER BY zz,i) FILTER(zz<=0),'') far_petals,
 coalesce(string_agg(g,'' ORDER BY zz,i) FILTER(zz>0),'') near_petals,
 ga(.39)||string_agg(mirror,'' ORDER BY zz,i)||'</g>' waterpetals
 FROM roses;

-- The water is a second, inverted camera. Project the reflected hem from
-- its actual depth, then deflect it with a short wave and the foot pulses.
CREATE OR REPLACE TEMP TABLE mirror AS
WITH virtual AS (
 SELECT j,m,x,zz,360+934*1940/(1940-zz)-(y-360) ym,luma,t FROM cloth,beat WHERE tier=4 AND m=3
), wavy AS (
 SELECT j,zz,luma,ym,x,
 x+6*sin(ym*.094+8*t)+2.5*sin(x*.089-t*4) xm,
 ym+2.4*sin(x*.23+3*t)+3.7*sin(ym*.06+8*t) yh FROM virtual
), silhouette AS (
 SELECT
  fig('M'||string_agg(xy(xm,yh),' ' ORDER BY j DESC) FILTER (j>=144)||'L'||xy(960+(max(x)-960)*.57,1298)||' '||xy(960+(min(x)-960)*.57,1298)||'Z','#480c22') underside
 FROM wavy
), sk AS (
 SELECT *,lead(xm) OVER (ORDER BY j) xe,lead(yh) OVER (ORDER BY j) ye FROM wavy
), clothmirror AS (
 SELECT string_agg(fig('M'||xy(xm,yh)||'L'||xy(xe+1,ye)||' '||xy(960+(xe-960)*.54+1,1252)||' '||xy(960+(xm-960)*.54-1,1252)||'Z',
  silk(.75*luma))||stroke('M'||xy(xm,yh)||'L'||xy(xe,ye),'#ffae59',2.6),''
  ORDER BY zz,j) g
 FROM sk WHERE j<144 AND yh<1120
), castlegs AS (
 SELECT string_agg(grp(tr(0,2*py(827,tz))||sc(1,-1))||g||'</g>','' ORDER BY tz,foot) g FROM legs
)
 SELECT ga(.44)||silhouette.underside||castlegs.g||coalesce(clothmirror.g,'')||'</g>' g
 FROM silhouette,clothmirror,castlegs;

CREATE OR REPLACE TEMP TABLE shadows AS
 SELECT
 ga(.66)||grp(tr(960,827)||'matrix(1 .21 -.39 1 0 0)')||
 ell(318,69,332+flare*116,59+52*flare,paint('shade'))||ell(110,7,142,27,paint('shade'))||'</g></g>'||
 ga(.68)||ell(964,828,128+flare*180,28+36*flare,paint('shade'))||'</g>'||
 ell(960,828,51,12,paint('shade'))||
 (SELECT ell(x0,y0,46*(1-spin*.73),8*(1-spin*.78),paint('shade')) FROM legs WHERE foot=1) g
 FROM beat;

CREATE OR REPLACE TEMP TABLE ripples AS
WITH impulses AS (
 SELECT i,t,spin,
  CASE WHEN i<0 THEN .54*i WHEN i<10 THEN 1.24+i*.34 ELSE 4.47+(i-10)*.72 END kick,
  CASE WHEN i=-1 THEN .32 WHEN i<0 THEN .58 WHEN i BETWEEN 1 AND 10 THEN 1. ELSE .63 END strength
 FROM range(-4,13) q(i),beat
), dist AS (
 SELECT *,t-kick age, 10+(t-kick)*(223+13*sin(i*7.)) r FROM impulses WHERE t-kick BETWEEN 0 AND 2.34
), waves AS (
 SELECT *,r*1940^2/(1940^2-r^2) rx,r*1940*467/(1940^2-r^2) ry,
  827+467*r^2/(1940^2-r^2) my,strength*pow(1-age/2.34,1.1) amp
 FROM dist
), crest AS (
 SELECT i,my,amp,rx,ry,
  string_agg(xy((rx+2.6*sin(j*.91+7*t)+2.1*sin(j*.31+i))*cos(theta),
  (ry+1.1*sin(j*.59+3*t)+1.1*sin(.27*j-i))*sin(theta)),' ' ORDER BY j) pathd
 FROM waves,(SELECT j,j*pi()/68 theta FROM range(136) q(j))
 GROUP BY i,my,amp,rx,ry
), surface AS (
 SELECT string_agg(
 ga(amp*.91)||grp(tr(960,my))||
 stroke('M'||pathd||'Z','#326371',1.7+amp*5.4)||
 atp(0,-.8-amp*1.5)||stroke('M'||pathd||'Z','#fcf4d3',.71+amp*2.4)||'</g>'||
 atp(0,amp*3.3)||stroke('M'||pathd||'Z','#b6e4d9',1.15)||'</g>'||
 '<path d="M'||pathd||'Z" stroke="#fffde9" stroke-width="'||n(1.3+2.6*amp)||'" stroke-dasharray="5 9 27 132 4 8 2 117" fill="none"/>'||
 '</g></g>','' ORDER BY i) g FROM crest
), drops AS (
 SELECT string_agg(
 ell(960+vx*u,827+vz*u-4*u*(1-u)*height,rp*1.5,rp*2.3,'#fffbe1')||
 ell(960+vx*u+rp*.8,827+vz*u-4*u*(1-u)*height+.5,rp*.75,rp*1.2,'#85b2b3'),''
 ORDER BY i) g FROM (
 SELECT i, (t*2.7+rnd(i+4089))%1. u, rnd(i+4069)*153-76 vx, 26*rnd(i+4748)-13 vz, (7+36*rnd(i+980))*spin height,
  (.65+1.1*rnd(i+7607))*spin rp FROM range(28) q(i),beat WHERE spin>.01
 )
)
 SELECT surface.g||coalesce(drops.g,'') g FROM surface,drops;


-- Break the lower silhouette with thin streaks of crosslight.
CREATE OR REPLACE TEMP TABLE waterlight AS
WITH flecks AS (
 SELECT i,827+265*rnd(i+1553) y,t,12+44*rnd(i+3635) radius,
  970+601*(rnd(i+999)-.5)+7*sin(t*4+i) x,
  .17+.11*cos(i+t*5) intensity
 FROM range(102) q(i),beat
)
SELECT string_agg('<path fill="'||CASE WHEN i%4=1 THEN '#eff9f5' ELSE '#699794' END||'" fill-opacity="'||n(intensity)||'" d="M'||
 xy(x-radius,y)||' q'||xy(.38*radius,-2)||' '||xy(radius,0)||' t'||xy(radius,0)||' q'||xy(-.4*radius,3.3)||' '||xy(-radius,.6)||'Z"/>',''
 ORDER BY i) g FROM flecks;

-- Vines at the near edges of the courtyard. Each leaf is carried by
-- its own branch, which rocks a few degrees in the breeze.
CREATE OR REPLACE TEMP TABLE garden AS
WITH branches AS (
 SELECT *,2.6*sin(t*2.14+phase) breeze
 FROM (VALUES (1,-1,62,310,1.),(2,-1,228,120,3.),(3,-1,309,56,2.1),
 (4,1,95,112,.3),(5,1,263,83,2.),(6,1,18,258,5.1),(7,-1,120,136,1.2),(8,1,162,141,4.2),(9,-1,0,204,2.2),(10,1,344,89,2.65)) q(i,side,bx,ln,phase),beat
), foliage AS (
 SELECT *,j/24. v, j*31+i*281 seed,
 CASE WHEN j%2=0 THEN 1 ELSE -1 END alt
 FROM branches,range(25) q(j)
), draw AS (
 SELECT *,
   15*sin(8*v+phase)+25*v*sin(phase*.45) dx,
   -31+v*ln dy,
   (.65+rnd(seed+830)*.84)*(1.28-.67*v) sz
 FROM foliage
), spray AS (
 SELECT side,i,bx,phase,breeze,
 stroke('M'||string_agg(xy(dx,dy),' ' ORDER BY j),'#321725',3.4)||
 string_agg(grp(tr(dx,dy)||rot(alt*(45+66*rnd(seed+625))+breeze*1.5)||sc(sz,sz))||
 fig('M0 0Q19 -14 39 3Q17 14 0 0',CASE WHEN rnd(seed)<.5 THEN '#142c34' ELSE '#244032' END)||
 fig('M1 0Q17 -14 39 3Q16 -4 1 0',CASE WHEN rnd(seed+777)<.42 THEN '#5f7040' ELSE '#375445' END)||'</g>'||
 CASE WHEN j%5=1 AND v<.95 THEN
  grp(tr(dx+alt*11,dy+5)||rot(36*alt)||sc(sz,sz))||
  ell(0,0,13,11,paint('ruby'))||ell(9,3,9,11,paint('ruby'))||
  fig('M-7 -5Q1 -10 7 -3Q2 -6 -7 -5M2 7Q13 2 8 -2Q17 2 2 7','#ff7f53')||
  dot(2,0,2.6,'#ffd892')||'</g>' ELSE '' END,''
  ORDER BY j) leaves
 FROM draw GROUP BY side,i,bx,phase,breeze
)
 SELECT string_agg(grp(tr(CASE WHEN side=-1 THEN bx ELSE 1920-bx END,0)||sc(-side,1)||rot(breeze))||leaves||'</g>','' ORDER BY i) g FROM spray;

CREATE OR REPLACE TEMP TABLE airmotes AS
 SELECT string_agg(
 '<circle cx="'||n(240+1380*rnd(i+241)+17*cos(t*1.73+6*i))||'" cy="'||n(15+616*rnd(i+899)-18*t*rnd(i+682))||'" r="'||n(.55+rnd(i+922)*1.39)||'" fill="#fff1b6" fill-opacity="'||n(.36+.36*sin(5.5*t+i*2.4))||'"/>','' ORDER BY i) g
 FROM range(124) q(i),beat;

-- The hem catches the late sun at the crest of its folds.
CREATE OR REPLACE TEMP TABLE fire AS
WITH lit AS (
 SELECT x,y,j,tier, sat((luma-.84)*4.9)^4*(.5+.5*sin(7*t+3*j))^4 str
 FROM cloth,beat WHERE m=3 AND j<138 AND j%3=1
)
SELECT coalesce(string_agg(grp(tr(x,y)||sc(str,str))||
 dot(0,0,22,paint('spark'))||fig('M-7 0L-1 -1L0 -8L1 -1L7 0L1 1L0 8L-1 1Z','#fffbcd')||'</g>','' ORDER BY tier,j),'') g
 FROM lit WHERE str>.12;
SELECT '<svg stroke-linecap="round" stroke-linejoin="round" width="'||w||'" height="'||h||'" viewBox="0 0 1920 1080" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink"><defs>'||
 base.g||arcade.g||dye.g||palette.g||petalsvg.g||'</defs>'||
 hall.back||surfaces.g||shadows.g||mirror.g||waterlight.g||falling.waterpetals||shimmer.g||hall.frontg||
 ga(.68)||ell(739,171,585,524,paint('sun'))||'</g>'||
 ga(.25)||fig('M290 0H493L1463 823L1300 768Z M515 0H560L1690 871Z',paint('mist'))||'</g>'||
 airmotes.g||
 ripples.g||falling.far_petals||dancer.g||fire.g||falling.near_petals||garden.g||
 box(0,0,1920,1080,paint('vign'))||
 '</svg>'
 FROM shot,base,arcade,hall,surfaces,shimmer,dye,palette,dancer,petalsvg,shadows,mirror,falling,ripples,waterlight,garden,airmotes,fire;
