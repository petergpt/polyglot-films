-- Pelican Express • a coast, a crosswind and a very proud passenger
-- Vectors below use a 1920 by 1080 drafting grid in a 3840 by 2160 aperture.
create macro fp(a_) as cast(round(cast(a_ as double),2) as varchar);
create macro pt(a_,b_) as fp(a_)||' '||fp(b_)||' ';
create macro lim(a_) as greatest(0.0,least(1.0,cast(a_ as double)));
create macro ease(a_) as (lim(a_)*lim(a_)*(3.0-2.0*lim(a_)));
create macro mix(a_,b_,f_) as (a_+(b_-a_)*f_);
create macro bell(a_) as exp(-(a_)*(a_));
create macro rnd(a_) as ((hash(a_::bigint)%1000001)::double / 1000001.0);
create macro wrap(a_,p_) as (((a_)%(p_)+(p_))%(p_));
create macro vv(id_) as 'url(#'||id_||')';
create macro ink(d_,c_) as '<path d="'||d_||'" fill="'||c_||'"/>';
create macro pen(d_,c_,a_) as '<path d="'||d_||'" fill="none" stroke="'||c_||'" stroke-width="'||fp(a_)||'"/>';
create macro line(ax_,ay_,bx_,by_,c_,a_) as pen('M'||pt(ax_,ay_)||'L'||pt(bx_,by_),c_,a_);
create macro dot(ax_,ay_,r_,c_) as '<circle cx="'||fp(ax_)||'" cy="'||fp(ay_)||'" r="'||fp(r_)||'" fill="'||c_||'"/>';
create macro hoop(ax_,ay_,r_,c_,sw_) as '<circle cx="'||fp(ax_)||'" cy="'||fp(ay_)||'" r="'||fp(r_)||'" fill="none" stroke="'||c_||'" stroke-width="'||fp(sw_)||'"/>';
create macro egg(ax_,ay_,rx_,ry_,c_) as '<ellipse cx="'||fp(ax_)||'" cy="'||fp(ay_)||'" rx="'||fp(rx_)||'" ry="'||fp(ry_)||'" fill="'||c_||'"/>';
create macro rect(ax_,ay_,rw_,rh_,c_) as '<rect x="'||fp(ax_)||'" y="'||fp(ay_)||'" width="'||fp(rw_)||'" height="'||fp(rh_)||'" fill="'||c_||'"/>';
create macro tr(ax_,ay_) as 'translate('||pt(ax_,ay_)||') ';
create macro rot(deg_) as 'rotate('||fp(deg_)||') ';
create macro sc(ax_,ay_) as 'scale('||cast(round(ax_::double,5) as varchar)||' '||cast(round(ay_::double,5) as varchar)||') ';
create macro grp(tx_) as '<g transform="'||tx_||'">';
create macro alpha(v_) as '<g fill-opacity="'||fp(lim(v_))||'" stroke-opacity="'||fp(lim(v_))||'">';
create macro fin() as '</g>';
create macro paint(a_,g_) as alpha(a_)||g_||fin();
create macro inkdef(c_) as concat('<stop offset="',split_part(c_,' ',1),'%" stop-color="#',split_part(c_,' ',2),'" stop-opacity="',coalesce(nullif(split_part(c_,' ',3),''),'1'),'"/>');
create macro stops(cs_) as array_to_string(list_transform(string_split(cs_,','), a_ -> inkdef(a_)),'');
create macro grad(k_,d_,cs_) as '<linearGradient id="'||k_||'" '||d_||'>'||stops(cs_)||'</linearGradient>';
create macro gy(k_,cs_) as grad(k_,'x1="0" x2="0" y1="0" y2="1"',cs_);
create macro gx(k_,cs_) as grad(k_,'x1="0" x2="1" y1="0" y2="0"',cs_);
create macro rd(k_,cx_,cy_,r_,cs_) as '<radialGradient id="'||k_||'" cx="'||cx_||'" cy="'||cy_||'" r="'||r_||'">'||stops(cs_)||'</radialGradient>';
create macro halo(k_,cs_) as rd(k_,'.5','.5','.5',cs_);
create macro vertical(k_,y1_,y2_,cs_) as grad(k_,'gradientUnits="userSpaceOnUse" x1="0" x2="0" y1="'||y1_||'" y2="'||y2_||'"',cs_);
create macro segment(x1_,y1_,x2_,y2_,width_,mat_) as grp(tr(x1_,y1_)||rot(degrees(atan2((y2_)-(y1_),(x2_)-(x1_)))))||
  rect(0,-(width_)/2,sqrt(((x1_)-(x2_))^2+((y1_)-(y2_))^2),width_,vv(mat_))||fin();
create temp table palette(def varchar);
insert into palette values
(gy('air','0 427f9b,18 7dadbd,43 c5d3c3,65 f4cd97,85 f58b59,100 ffca75')),
(halo('dawn','0 fffdd4,10 fff4b4 .93,26 ffcc77 .79,45 ff9751 .41,77 ffb350 .15,100 ffb965 0')),
(halo('corona','0 fffef0,14 fffff4,21 ffffd9 .95,39 ffeb84 .41,68 ffd778 .16,100 ffc354 0')),
(halo('flare','0 ffffff,12 fffdd9 .86,37 fff0a4 .41,100 ffde8c 0')),
(halo('haze','0 fffcd9 .51,100 ffe6b9 0')),
(gy('cloud','0 fff3d3 .12,45 ffdda7 .66,80 fffbc2 .81,100 fffff2 .18')),
(gy('ridge','0 716471,26 906c70,78 b17a6d,100 d58766')),
(gy('cliff','0 4b5967,51 795358,100 a66358')),
(gy('sea','0 88868a,4 b6867b,12 876e78,21 466e80,49 1d6472,76 267c83,100 123f55')),
(halo('path','0 fffcbe,17 ffd57e .96,37 fa9060 .69,68 f48658 .25,100 d78a61 0')),
(gy('wave','0 acd3b1,15 7cbbab,46 468d87,89 1c666d,100 194657')),
(gy('foam','0 fffff1,15 fffedd .92,55 b7ded5 .82,89 74abaa .9,100 3c8589')),
(gy('plume','0 ffffea,23 fff9cb .92,53 fff4ca .66,78 8dc7bd .58,100 b2ded0 .2')),
(halo('mist','0 ffffe2 .95,43 fffddd .56,100 fffbd7 0')),
(gy('drop','0 fffffe,19 fffff1,49 ffe7a7 .72,78 f0ffff .63,100 ffffff')),
(gy('wall','0 564e5a,7 685961,21 ac8670,67 906e67,100 635467')),
(gy('cap','0 fff8bc,9 f3b66b,18 fbd59a,28 eeac6b,42 e99a60,85 af7158,97 85595b,100 623d4c')),
(gy('road','0 bd8869,24 9b7066,65 775966,100 554964')),
(gx('gold','0 ffa154 0,32 ffba62 .24,49 ffd079 .59,64 ffb555 .41,100 feb36a 0')),
(halo('shade','0 1a1128 .97,64 2f1c37 .73,100 34213b 0')),
(halo('vign','0 070e22 0,64 030d25 0,85 10203b .07,100 0d1833 .29'));

create temp table scene(z int, seq int, art varchar);

-- Cross sections of enamel, trim and rolled steel.
insert into palette values
(gy('ruby','0 ffad5a,7 ff5e2b,18 ff4625,36 e2111e,61 b20d21,82 640b27,94 87112c,100 f03d36')),
(gy('luxe','0 fffca6,4 ffdf75,9 ff5223,24 f32a13,41 dd091c,66 930520,84 4e081c,97 940d27,100 a9142b')),
(gy('chrome','0 fffbaa,8 fffefa,17 f5d5a4,25 9da4ac,39 4e6474,50 243248,54 17162c,64 313545,78 a88d8c,89 e9bea4,96 645157,100 211528')),
(gx('steel','0 394651,9 fff9bf,24 f5faf6,39 a29289,46 616675,61 292a40,76 423d4a,97 e9a277,100 7b5553')),
(gy('bronze','0 ffe491,10 fffed1,24 eca451,49 9e521e,59 622931,78 952f18,92 ffb759,100 ffd177')),
(rd('hub','.29','.2','.74','0 fffff1,14 fff4be,36 cdab89,50 9d8b84,69 5c6071,90 232033,100 161327')),
(gy('rim','0 ffffbf,7 c49b77,15 766078,24 fac794,38 fffff8,49 e2d7c9,51 424452,69 695967,81 afaa9b,96 ffcc8e,100 d77349')),
(gy('rubber','0 6a4d49,8 47323b,19 2f2533,52 151328,82 21182b,100 0b0a1b')),
(gy('ivory','0 fff5bc,18 f4d7a3,39 d3b494,61 dec8b0,79 c58c6d,100 775357')),
(gy('guard','0 ffbe66,4 ff4b20,11 fa1916,29 ca0b21,51 980c28,77 6a0926,100 400d24')),
(gy('leather','0 ffa861,10 df793f,30 b85128,66 7c321f,87 4c1b20,100 2d111e')),
(rd('lamp','.38','.35','.61','0 fffff8,31 fffee6,49 fff6bb,73 ffa847,91 bb4114,100 3c1e28')),
(rd('bead','.3','.22','.89','0 ffffc0,16 fff6aa,26 ff6742,52 fb1515,80 b5081c,100 51091c'));
create macro pin(x_,y_,r_) as dot(x_,y_,r_,'#1b1826')||dot(x_,y_,r_*.79,vv('hub'))||dot(x_,y_,r_*.33,'#241c2b');
create macro tube(x1_,y1_,x2_,y2_,wid_,key_) as
 segment(x1_,y1_,x2_,y2_,wid_+2,'rubber')||segment(x1_,y1_,x2_,y2_,wid_,key_);
create macro guard(pth_) as 
 pen(pth_,'#26172a',22)||pen(pth_,vv('guard'),18)||pen(pth_,vv('rim'),2.54);
create macro collar(xx_,yy_,a_) as grp(tr(xx_,yy_)||rot(a_))||
 rect(-14,-14,28,28,vv('luxe'))||rect(-13,-14,4,28,vv('bronze'))||rect(8,-14,5,28,vv('bronze'))||fin();
create macro wheelclip(cx_) as 'M'||pt(cx_-235,565)||'h470 v443h-470Z';


insert into palette values
(gy('shank','0 8b2f28,10 b64625,29 dc5924,61 f98328,84 ffb62d,95 ffe685,100 fff9be')),
(gy('warmleg','0 6a2731,18 923028,52 c94421,76 dc651d,100 ffaf3f')),
(rd('ankle','.7','.24','.82','0 ffbd37,30 fd9129,56 ed6821,85 bc4222,100 8b2a28')),
(gy('feet','0 ffda60,28 ff9c24,61 ed5420,85 b62426,100 642030')),
(gy('web','0 fff39f,56 ffaa24,84 ff9f23,100 ffd37a')),
(gy('talon','0 c57139,46 8b3932,100 461830')),
(gy('trouser','0 715368,21 998099,43 c1acac,67 e4cbc3,84 ffdfbc,100 fff0c1')),
(gy('shaft','0 96828e,40 d5b7b4,68 f8dbc3,85 f1cba7,100 a77674'));


-- Porcelain-white plumage picks up peach light from behind, cool sky fill
-- from overhead, and a violet shadow underneath.
insert into palette values
(vertical('body',235,532,'0 fff7ce,11 fffdf2,32 f5e5db,54 dfced1,74 b9acbb,89 877d98,96 716584,100 5d5473')),
(halo('down','0 ffffec .92,36 fff9e7 .75,70 fff5e3 .31,100 fff2e0 0')),
(halo('blush','0 ffb15b .78,53 ffd482 .27,100 ffd493 0')),
(halo('shadow','0 342236 .64,34 422843 .42,100 4f3256 0')),
(rd('head','.32','.26','.73','0 fffff5,36 fffdee,53 fff3db,69 f4dbbc,84 e3bcb0,100 b89aa5')),
(gy('crown','0 fff2ae,32 fffbe1,60 ffeebd,87 ebc9a1,100 c38a75')),
(gy('quill','0 fff5bc,25 fffff2,57 fff6e4,87 dfc3b8,100 a68489')),
(gy('neckline','0 ffd68e,27 fff6ce,62 ffffe9,88 f1e5d8,100 b8a2aa')),
(gx('chinshade','0 63374a 0,44 805368 .51,100 a55e49 .77')),
(gy('hip','0 fff8df,27 fff8e7,64 e3ced2,91 b8a9b6,100 a292a6')),
(gy('tail','0 ffffdc,12 fff9c6,40 f9e9ce,75 bbb1be,92 9a8492,100 856e81')),
(gy('tailblack','0 6b5857,12 473d48,39 323447,67 2b263d,85 161526,100 181524')),
(gy('face','0 fff399,16 ffd562,44 f19c28,73 ea6f22,92 c24324,100 a33e32')),
(rd('skin','.47','.38','.62','0 ffdaa3,42 ffb737,64 ff9b1f,81 f97619,93 d55a24,100 a3452b')),
(gy('eyelid','0 50222c,24 842e1f,45 f39236,65 ffc95e,87 ffeda1,100 a74324')),
(rd('eye','.36','.3','.73','0 fffede,32 ecffed,57 cce5d5,75 6bb3ba,90 377787,100 212335')),
(rd('iris','.58','.62','.67','0 ffe270,34 ab9973,49 377184,72 17455f,89 132339,100 0c0d20')),
(gy('gloss','0 fffffd .94,48 e9ece8 .21,100 97f3ff 0')),
(gy('pouch','0 e95512,23 ff9724,47 ffc42a,62 ffa221,79 ff701a,95 ec4622,100 b72327')),
(rd('pouchlight','.26','.49','.66','0 fff6a5 .92,22 ffd849 .71,53 ffb328 .51,76 ff7229 .11,100 fc421e 0')),
(gy('beak','0 fef2a2,9 ffdf53,19 ffac19,49 ff8113,70 ff7819,88 f86122,100 db3821')),
(gy('nostril','0 802618,40 d33413,79 ff9d2c,100 ffc63c')),
(gy('nail','0 ff9b31,40 ff5e22,66 dc3614,88 a51b1a,100 771321')),
(gy('mouth','0 641c21,46 571426,75 9a2831,100 df4540')),
(gy('tongue','0 ffb87a,16 ff9066,74 d13f40,100 8f2132')),
(gy('mandible','0 962127,42 f97325,71 ffaf32,100 ffd65b'));


-- Directional vane materials. A feather is drafted along +X and bent in
-- its own coordinate frame before being set between two animated anchors.
insert into palette values
(gy('midnight','0 ffc373,4 965f59,12 554151,31 363447,47 202239,61 36405b,78 27334e,95 0c1327,100 414059')),
(gy('indigo','0 c39170,7 6e525c,23 343346,42 232934,54 14192e,71 2c3954,91 101424,100 443546')),
(gy('inkback','0 fcd178,5 935e4c,21 4e3343,48 221c30,68 322441,91 21162c,100 100f21')),
(gy('flight','0 ffefae,9 fffbda,26 ffeccc,43 ead9d1,58 dfced1,72 d6c8cc,89 b4a3b1,97 8c788e,100 655672')),
(gy('flightcool','0 ffdf9f,13 fff0c9,38 ece4df,54 e4dbd8,66 c6bfc6,81 bcb5bf,95 827795,100 695874')),
(gy('flightback','0 ffefa6,13 fff4c5,27 f9dabc,47 ebbaa0,67 cd9690,89 b47f86,100 76536a')),
(gy('silk','0 fff3bd,9 fff5c9,30 fffce8,46 fff2db,72 f4dfd0,91 e0bdb2,100 ae8892')),
(gy('flax','0 fff3ae,8 ffffbf,29 fffee2,50 fff2dc,76 f3dcc7,91 eac1ae,100 c99693')),
(gy('arm','0 fff6ad,7 ffffcc,23 ffffe1,39 fff5d5,55 efd9c9,72 d9bdbe,88 c0a4b4,100 97809d')),
(gy('fararm','0 fff8c8,18 fff9df,50 ffdcac,75 d09a89,100 916b80')),
(rd('shoulder','.38','.18','.84','0 fffef6,29 fff9e5,56 f8e8d7,77 e6d2ca,92 bda9ba,100 99899d')),
(halo('glowwing','0 ffffe6 .78,32 fffff1 .51,59 fff4df .42,100 fffdeb 0')),
(gx('shaftfade','0 685464 0,25 6a5871 .26,62 796775 .59,100 655266 .07'));
create macro darkvane() as 'M-4 -2 C6 -17 28 -22 52 -17 L49 -14 L58 -16 Q78 -17 98 -10 Q104 -7 98 -3 Q93 3 85 7 L75 12 L79 8 Q65 17 51 16 L55 12 Q38 21 21 19 Q-1 13 -4 -2 Z';
create macro wingvane() as 'M-3 -1 C11 -19 36 -23 57 -16 L53 -13 L62 -15 Q87 -16 99 -8 C105 1 95 11 85 13 L80 10 L82 14 Q63 21 43 17 L45 14 Q17 20 -3 -1Z';
create macro downvane() as 'M-2 0Q20 -25 52 -18 Q77 -19 92 -12 Q112 -3 94 8 L85 12 L88 8 Q72 21 50 17 Q17 22 -2 0Z';


-- Barbs are painted inside the stack of each vane, so a quill occludes
-- every barb of the feather beneath it. Batch the fine paths by material.
create temp table filaments as
with stems as (
select i,(i%2)*2-1 k,19+1.69*i u from range(38) p(i)),
ridges as (
select *,k*(13-.0031*(u-38)^2)-.00081*(u-23)^2 v from stems),
combined as (
select string_agg('M'||pt(u,-.00091*(u-26)^2)||'Q'||pt(u+7,v*.69)||pt(u+11,v),'' order by i) tuft from ridges)
select '<path stroke-opacity=".24" stroke="#d8bf9f" fill="none" stroke-width=".49" d="'||tuft||'"/>' charcoal,
 '<path stroke-opacity=".149" stroke="#664256" fill="none" stroke-width=".52" d="'||tuft||'"/>' pearl
from combined;


insert into palette values
(gy('seaglass','0 fffff3 .76,11 c4e8d7 .91,24 69c1b7 .88,54 35959a .97,77 1b8890,100 0f5b74')),
(gy('foamlip','0 fff8ca .9,18 fffffa,46 fefad0 .73,73 c3dad0 .62,100 7cbbb8 .29')),
(gy('wash','0 ffffff .96,25 e1f5df .83,63 8fc6b8 .79,100 50999a .21')),
(halo('breakglow','0 fffbe1 .84,31 fffff1 .68,66 edffef .31,100 ffe5ae 0'));


insert into palette values
(halo('spec','0 ffffff,8 fffffc,15 fffbca .97,25 fff5a7 .47,60 ffcd83 .13,100 ffaf74 0')),
(halo('tint','0 f67a40 .35,46 f76b31 .19,100 e04022 0')),
(gy('undercoat','0 28192c 0,66 422239 .06,88 432039 .15,100 281424 .39')),
(gy('lowerarm','0 66405d 0,61 945366 .062,87 75485d .115,100 552b46 .37'));

-- FRAME
delete from scene;
create or replace temp table clockwork as
with epoch as (select *, 1-ease((t+.24)/3.72) approach,
    2060*t+15*sin(3.5*t)+39*bell((t-3.12)/.32)-92*ease((t-3.12)/.92)+27*ease((t-4.9)/1.05) dist,
    ease((t-3.035)/.596)-ease((t-4.337)/.919) spread,
    bell((t-3.34)/.349)+.45*bell((t-3.94)/.43) gust,
    ease((t-4.68)/.83) pride from shot),
bike as (select *, dist/205 spin, dist/205*21/48+1.138 phase,
    .075+.415*approach+.019*sin(t*1.78) yaw,
    .996+.054*approach-.023*spread+.009*pride cam,
    963-32*approach+12*sin(.98*t)-13*gust cx,
    541-8*approach+1.9*cos(2.9*t)-1.3*sin(t*7) cy,
    342+211*approach-7*t sun,
    465-4*approach+1.4*cos(t*2.9) hor from epoch),
motion as (select *,sin(yaw) sy,cos(yaw) co, .088*sin(yaw) tilt,
    sin(phase*2-.8) bounce,
    .012*dist+210*(1-approach) drift from bike)
select *, grp(tr(cx,cy)||sc(co*cam,cam)||'skewY('||fp(degrees(atan(tilt)))||') '||tr(-960,-540)) camera,
    2.4*bounce-3*gust+1.25*sin(phase) floaty,
    3.4*sin(phase-.45)-17*gust-8*pride lurch
from motion;

insert into scene
select -1000,0, '<svg xmlns="http://www.w3.org/2000/svg" width="'||w||'" height="'||h||'" viewBox="0 0 1920 1080" stroke-linejoin="round" stroke-linecap="round"><defs>'||
(select string_agg(def,'' order by def) from palette)||'</defs>' from clockwork;
insert into scene
select 0,0,rect(0,0,1920,hor+2,vv('air'))||
  egg(sun,hor-132,1149,823,vv('dawn'))||
  egg(sun,hor-126,380,336,vv('corona'))||
  dot(sun,hor-126,63,'#ffffe5')||egg(sun,hor-126,400,22,vv('flare')) from clockwork;

-- Dry high clouds strung out over the channel.
insert into scene
with forms as (select i,wrap(rnd(i*121+55)*2660-.69*drift+6*t,2660)-360 a,
  34+rnd(1777+i)*369 b,22+260*rnd(i+114) rl,
  2+15*rnd(i+23) rh,.09+.34*rnd(i+21) al from range(55) v(i),clockwork)
select 1,i,grp(tr(a,b)||rot(-1.8)||sc(rl/120,rh/10))||
 paint(al,ink('M-146 4 Q-78 1 -67 -2 Q-27 -5 -18 -12 Q-4 -14 14 -9 Q22 -6 49 -5 Q82 -3 87 -1 L138 0 Q100 4 24 4 Q-15 8 -146 4',vv('cloud'))||
 ink('M-111 7 Q-55 3 26 8 L70 9 Q-34 11 -111 7 Z M23 13 L55 12 L100 14 Z','#ffeabd'))||fin() from forms;

-- Receding headlands, skerries and the Fresnel lantern above the roadstead.
insert into scene select 2,0,
grp(tr(-drift,hor))||
ink('M1198 1 Q1282 -5 1339 -24 Q1380 -29 1447 -56 Q1488 -61 1555 -80 Q1588 -85 1614 -74 Q1651 -81 1687 -64 Q1710 -67 1746 -72 L1798 -81 Q1838 -121 1871 -109 L1916 -120 Q1935 -155 1983 -147 L2058 -183 Q2105 -206 2173 -197 L2370 -229 L2365 12 L1202 9Z','#d18773')||
ink('M1408 2 Q1453 -8 1473 -15 L1527 -17 L1566 -34 L1602 -32 L1670 -51 L1715 -38 L1790 -61 L1821 -80 L1867 -97 L1890 -103 L1917 -94 L1943 -80 L2093 -126 L2195 -152 L2400 -145 V11 H1450 Z',vv('ridge'))||
ink('M1601 2 L1654 -16 L1706 -13 L1733 -26 L1786 -37 L1840 -31 L1856 -36 L1956 -51 L1966 -78 L2018 -93 L2072 -95 L2111 -121 L2160 -140 L2188 -125 L2290 -151 L2335 9Z',vv('cliff'))||
ink('M-65 -193 L38 -125 L86 -108 L123 -59 L170 -56 L201 -49 L242 -23 L279 -18 L319 1 L333 12 L-99 8Z',vv('ridge'))||
ink('M-40 -97 L11 -98 L51 -95 L103 -38 L144 -45 L168 -43 L201 -19 L250 -1 L-94 9Z',vv('cliff'))||
grp(tr(155,-42))||
ink('M-13 4L-8 -65H8L14 4Z','#ffdb9d')||ink('M0 -64 H8L14 4H6Z','#945e58')||
ink('M-15 4 L-10 -16 H10 L15 4Z M-10 -39 L-9 -52 H9 L10 -39Z','#b14737')||
rect(-12,-69,24,5,'#743e45')||rect(-8,-81,16,12,'#623a48')||rect(-7,-80,11,10,'#fffced')||
ink('M-13 -81 L0 -92 L13 -81Z','#6f3d47')||line(0,-89,0,-99,'#7f4f53',1.6)||
line(-14,-72,14,-72,'#704450',1)||line(-14,-72,-14,-66,'#704450',1)||line(14,-72,14,-66,'#704450',1)||
rect(-3,-31,4,7,'#633744')||rect(-3,-6,6,10,'#633744')||egg(-2,-73,25,17,vv('flare'))||fin()||
fin()||egg(sun,hor,1650,115,vv('haze')) from clockwork;
insert into scene
select 3,0,rect(0,hor,1920,399,vv('sea'))||egg(sun,hor+134,546,238,vv('path'))||
  rect(0,hor,1920,1.1,'#ffcf8f') from clockwork;

-- Wavelets with exponentially increasing separation as the ray approaches shore.
insert into scene
with cells as (
 select i,j, i*37+j k, i/43.0 u,
   hor,sun,dist,t,drift from clockwork,range(44) v(i),range(32) s(j)
), bands as (
 select *,hor+1+288*u*u+u*(rnd(k)*14-9)+1.6*sin(k+t*(1.8+rnd(k)))*u byy,
 wrap(67*j+133*rnd(k+88)-drift-dist*u*u*.37+u*t*48,2224)-145 bxx, 
 (.11+u*u*2.4)*(.15+rnd(k+1377)) amp,
 (11+103*rnd(k+41))*(.31+u) wid from cells
), bars as (
 select *,abs(bxx-sun)<(52+u*361)*rnd(k+291) gold,
  case when rnd(k+290)>.49 then '#0c4560' else '#a8d1be' end sca from bands
)
select 4,k,paint(case when gold then .23+.62*rnd(k+71)+.13*sin(t*10+k) else .09+.44*rnd(k+71) end,
 ink('M'||pt(bxx-wid,byy)||'q'||pt(wid*.5,-amp*.1)||pt(wid*.8,-amp)||'t'||pt(wid*.75,.2*amp)||'l'||pt(.56*wid,.031*amp)||'q'||pt(-wid*.62,amp*.19)||pt(-wid*.96,amp*.95)||'Z',
     case when gold and sin(t*8+k)>.05 then '#fffed5' when gold then '#ffcc78' else sca end)) from bars;
insert into scene
with motes as (select i,sun+(rnd(i+8877)-.5)*624*rnd(i+81) xx,hor+2+220*rnd(i) yy,
  .4+.6*(.5+.5*sin(t*(6+8*rnd(i+628))+i)) vv1, rnd(i+167) ss from range(220)v(i),clockwork)
select 5,i,paint(vv1,egg(xx,yy,.8+ss*12,.3+vv1*1.04,'#fffad3')||
case when ss>.78 then egg(xx,yy,18*vv1,15*vv1,vv('flare')) else '' end) from motes;

-- A little fleet for scale.
insert into scene
select 6,i,grp(tr(xpos-drift*(1+scale1)-dist*.018*scale1,hor+scale1*46+sin(t*3+i)*2.3)||rot(-1+sin(2.1*t+i)*2)||sc(scale1,scale1))||
paint(.84,ink('M-35 0H44 L30 8 H-19Z','#553e54')||
line(2,0,1,-94,'#835d5a',1.8)||ink('M-2 -95 Q-25 -46 -31 -10 L-1 -6Z','#ffdfaa')||
ink('M5 -78 L7 -7 L40 -11Z','#fff3cf')||ink('M-2 -95 Q-17 -42 -12 -9 L-1 -6Z','#e69a6b')||
ink('M-88 12 L24 9 L44 12 L-23 14 Z','#8ac2b3')||
pen('M-14 18L16 17 M-5 25L20 24 M-21 37H-5','#e9be93',1.9))||fin()
from clockwork,(values(1,264,.52),(2,1942,.87),(3,2183,.43),(4,2402,1.1)) b(i,xpos,scale1);
insert into scene
select 7,i,grp(tr(1637+i*42-1.09*drift+31*t,93+i*11+22*sin(.65*i+1.1*t))||sc(.42+.54*rnd(i+44),.51+.51*rnd(i+44))||rot(8*sin(i+t)))||
paint(.73,ink('M-25 '||fp(-9-7*sin(i+6.3*t))||' Q-8 -8 0 -1 Q10 -12 24 '||fp(-8-9*sin(i+6.3*t))||' Q8 -8 1 2 Q-11 -6 -25 '||fp(-9-7*sin(i+6.3*t))||' Z','#554659'))||fin()
from range(6) v(i),clockwork;


-- The wave arrives from offshore. A broad roll of foam hits the wall before
-- a fan of jets rises over it. Droplets have individual launch times and
-- ballistic speeds. Wind takes the finer beads farther down the road.
create or replace temp table breaker as
select *,t-2.93 age, 766-(dist-6060)*.29 org,
 ease((t-2.47)/.52)-ease((t-3.36)/.59) roll
from clockwork;
insert into scene
select 10,0,grp(tr(org,718)||sc(1,roll))||
ink('M-855 14 C-773 -68 -613 -21 -552 -53 C-377 -131 -365 -78 -267 -110 C-121 -166 11 -99 147 -133 Q301 -153 369 -77 C511 -72 575 -92 742 -20 L820 40 H-838Z',vv('wave'))||
ink('M-668 -39 Q-448 -81 -390 -87 Q-237 -105 -106 -73 C-231 -113 -254 -79 -382 -55 L-590 -32 Z M120 -72 Q266 -130 411 -58 Q233 -105 120 -72 Z','#90c1a9')||
ink('M-730 -32 C-491 -74 -439 -133 -303 -111 Q-235 -132 -146 -143 Q-44 -127 53 -137 Q200 -183 297 -135 Q336 -134 401 -75 Q307 -63 274 -104 Q139 -142 69 -108 Q-21 -78 -144 -115 Q-210 -125 -247 -97 Q-342 -72 -398 -88 Q-516 -57 -730 -32 Z',vv('foam'))||
fin() from breaker where t between 2.27 and 4.14;
insert into scene
with crests as (
select i,org+1330*(rnd(i+567)-.5) xx,718-roll*(36+109*bell((rnd(i+567)-.5)*3)+rnd(i)*25+sin(8*t+i)*6) yy,roll
from breaker,range(174) v(i) where roll>.02)
select 11,i,paint(.49*roll,egg(xx,yy,21+25*rnd(i+25),9+13*rnd(i+535),vv('mist'))) from crests;

insert into scene
with jets as (
select *, i, rnd(i+34)*2-1 rad,age+.091-.164*rnd(202+i) a1
from breaker,range(40) r(i) where age between -.3 and 1.56),
points as (
select *, (454+444*rnd(992+i))*(1.1-.35*abs(rad)) vel, 
    org+389*rad x0, 49+134*rnd(i) rr, rad*445-104 dir1,
    .21+.32*rnd(436+i) al
 from jets where a1>0),
curls as (
 select *,least(0,-a1*vel+594*a1*a1) dy,
    dir1*a1 dx,
    least(1,ease(a1*5.3)) rise,
    al*(1-ease((a1-.49)/.64)) opacity1 from points)
select 12,i,grp(tr(x0,677))||
 paint(opacity1,ink('M'||pt(-rr,28)||' Q'||pt(dx*.66-rr*.42,dy*.54)||pt(dx-rr*.14,dy+3)||
 ' q'||pt(rr*.11,-18)||pt(rr*.19,3)||' Q'||pt(dx*.38+rr*.61,dy*.35)||pt(rr,44)||'Z',vv('plume'))||
 egg(dx,dy+23,62*rise,67*rise,vv('mist'))||
 pen('M'||pt(-rr*.4,0)||' Q'||pt(dx*.59-rr*.13,dy*.52)||pt(dx,dy),'#fffee6',1.7))||fin() from curls where dy<-5 and opacity1>.02;
create or replace temp table salt as
with seeds as (
select i,2*rnd(i*37+11)-1 rd1,age+.127-.31*rnd(i+9105) a1,
   org, (1+3.73*rnd(i+37)^4)*(.56+1.48*rnd(i+651)) rad,
   rnd(i+1124) chl
 from breaker,range(1500) r(i) where age between -.195 and 2.25),
flight as (
select *, 366*rd1+184*(rnd(i+800)-.5) rootx,
    (479+596*rnd(i+513))*(1.12-.403*abs(rd1)) vy,
    457*rd1+194*(rnd(132+i)-.5)-66 vx, 459+144*rnd(i+86) grav from seeds
where a1>0),
track as (
 select *,org+rootx+vx*a1-112*a1*a1 px,
 693-vy*a1+grav*a1*a1 py,
   vx-.1*542-224*a1 xv,
   2*grav*a1-vy yv
 from flight)
select * from track where py<687 and py>-45 and px between -65 and 1990;
insert into scene
select 13,i,paint(.36,egg(px,py,rad*12,rad*11,vv('mist'))) from salt where i%6=1;
insert into scene
select 14,i,paint(.39+.57*chl,
 grp(tr(px,py)||rot(degrees(atan2(yv,xv))))||
  egg(0,0,rad+.005*sqrt(xv*xv+yv*yv),rad*.86,vv('drop'))||fin()||
 case when rad>3.8 then dot(px-1.42,py-1.5,rad*.41,'#ffffee')||egg(px,py,rad*3.48,rad*3.18,vv('flare')) else '' end) from salt;

-- Travertine parapet, roll cap and paving. Convergence and texture velocity
-- vary by the distance below the horizon.
insert into scene
select 19,0,grp(tr(960,0)||'skewY('||fp(degrees(atan(.53*tilt)))||') '||tr(-960,0))||
rect(-100,698,2160,206,vv('wall'))||rect(-100,873,2160,258,vv('road')) from clockwork;
insert into scene
with bricks as (
select i+100*j ix,
  294*i+wrap(-.608*dist+101*j,294)-649 xx,730+j*67 yy
 from range(10)v(i),range(2)r(j),clockwork)
select 20,ix,paint(.043+.124*rnd(ix+34),
  ink('M'||pt(xx+1,yy)||'h287l5 8 -2 55h-287Z',case when rnd(ix)>.61 then '#482438' else '#ffc67d' end))||
  paint(.49,ink('M'||pt(xx,yy)||'l3 9 -3 53 -5 2 1 -61Z','#56374b')||
   line(xx+2,yy+9,xx+1,yy+57,'#ffb666',1.8)) from bricks;

insert into scene
with pits as (select i,wrap(rnd(i*135+65)*2130-.608*dist,2130)-86 xx,734+130*rnd(i*6+222) yy from clockwork,range(410) v(i))
select 21,i,paint(.22*rnd(i+21),egg(xx,yy,1+8*rnd(i+875),.25+1.9*rnd(i+178),case when rnd(i)>.56 then '#ffb863' else '#482c44' end)) from pits;
insert into scene
select 22,0,
 rect(-100,790,2150,4,'#78505a')||rect(-100,795,2150,2,'#b98a72')||
 rect(-100,860,2150,13,'#583b4e')||rect(-100,868,2150,5,'#403047')||
 rect(-100,724,2150,12,'#62404c')||rect(-100,691,2150,37,vv('cap'))||
 rect(-100,691,2150,1.74,'#fff9b7')||rect(-100,701,2150,1.23,'#f7cf8d')||
 rect(-100,718,2150,2,'#df9a69')||
 rect(-100,874,2150,6,'#6a4957') from clockwork;
insert into scene
select 23,i,paint(.63,ink('M'||pt(343*i+wrap(-.598*dist,343)-438,691)||'l-10 10 0 26 4 0 0 -26 10 -10Z','#75474a')||
pen('M'||pt(343*i+wrap(-.598*dist,343)-433,692)||'l-9 10 v24','#ffd28a',1.68)) from clockwork,range(9) v(i);
insert into scene
select 24,0,
paint(.82,rect(sun-652,691,1167,392,vv('gold')))||
paint(.48,egg(sun,695,451,26,vv('flare')))||fin() from clockwork;
insert into scene
with flags as (
select i,j,dist,tilt, (884+j*43+j*j*6) y1,884+(j+1)*43+(j+1)*(j+1)*6 y2, 
 (i-7)*419+wrap(-dist+147*j,419) d0 from clockwork,range(4)r(j),range(15)q(i)),
joints as (
select *,d0*(y1-465)/540 x1,d0*(y2-465)/540 x2 from flags)
select 25,i+j*20,paint(.21,
  pen('M'||pt(960+x1,y1+tilt*x1)||'L'||pt(960+x2,y2+tilt*x2),'#392538',2.45)||
  pen('M'||pt(960+x1+4,y1+tilt*x1+.38)||'L'||pt(960+x2+4,y2+tilt*x2),'#f6b17c',1.38)||
  case when i=1 then line(-50,y1-1010*tilt,1970,y1+1010*tilt,'#4a3044',3.23)||
   line(-50,y1-1010*tilt+2,1970,y1+1010*tilt+2,'#ffc188',1.84) else '' end) from joints;
insert into scene
with spots as (select i, tilt,dist,885+rnd(i*631+182)*259 y0 from clockwork,range(1167) v(i)),
m as (select *,wrap(rnd(i*86+99)*2100-dist*(y0-465)/540,2100)-98 xx from spots)
select 26,i,paint(.043+.193*rnd(i+5),egg(xx,y0+tilt*(xx-960),2.2+19*rnd(i+221)^2,.24+1.31*rnd(i+8719),
  case when rnd(i)>.47 then '#38223c' else '#ffcf83' end)) from m;

insert into scene
select 30,0,camera||
  paint(.35,egg(1174,1023,1008,54,vv('shade'))||egg(1514,1041,694,60,vv('shade'))||
  egg(1812,1071,405,66,vv('shade'))||egg(986,1015,537,25,vv('shade')))||
  egg(574,1009,175,13,vv('shade'))||egg(1378,1009,163,14,vv('shade'))||
  egg(560,1008,62,4,vv('shade'))||egg(1360,1008,62,4,vv('shade')) from clockwork;
insert into scene values (850,0,'</g>');


-- Each wheel has front and back rim lips, crossed wire spokes and a small
-- brass valve. Short arcs of exposure lessen the spoke-wheel alias.
create or replace temp table wheels as
select wi,560+800*wi hx,803 hy,spin,sy,co from clockwork,range(2)v(wi);
insert into scene
select 33,wi,grp(tr(hx+sy*16,hy-2))||
 hoop(0,0,190,'#1b1727',29)||hoop(0,0,201,vv('rubber'),6)||
 hoop(0,0,176.5,vv('rim'),11)||hoop(0,0,171,'#3a3743',1.64)||fin() from wheels;
insert into scene
with endpoints as (
select wi,i,j,hx,hy,sy,
 spin+2*pi()*i/32 +.039*j an,
 (i%2*2-1)k1 from wheels,range(32) b(i),range(-1,2) v(j)
), spots as (
select *, 173*cos(an) xx,173*sin(an) yy,
   18*cos(an+k1*1.18)-k1*sy*26 xh,18*sin(an+k1*1.18) yh from endpoints)
select 34,100*wi+i*3+j, grp(tr(hx,hy))||
 paint(case when j=0 then .53 else .101 end,
   line(xx,yy,xh,yh,'#372f3e',1.48)||
   line(xx-.62,yy-.27,xh-.62,yh-.27,case when k1<0 then '#fff4bc' else '#eceadc' end,.94))||
 case when j=0 then line(xx,yy,xx*.957+xh*.043,yy*.957+yh*.043,'#6c5963',2.56) else '' end||fin() from spots;
insert into scene
select 35,wi,grp(tr(hx,hy))||
 hoop(0,0,192,vv('rubber'),27)||hoop(0,0,202.3,'#1c1829',1.7)||
 hoop(0,0,194.5,'#171329',1.33)||hoop(0,0,188.8,vv('ivory'),8.1)||
 hoop(0,0,182.1,'#1c1829',4.5)||hoop(0,0,177,vv('rim'),8.5)||
 hoop(0,0,179.5,'#48384b',1.62)||hoop(0,0,171.6,vv('rim'),2.3)||
 pen('M-191 66 A202 202 0 0 1 -125 -159','#846258',1.74)||
 pen('M-181 -51 A188 188 0 0 1 -99 -160','#ffe5a2',2.6)||
 grp(rot(degrees(spin)+123*wi))||
 ink('M-3 172V155 H3V172Z',vv('steel'))||rect(-3,155,6,8,'#241828')||
 pen('M-145 103 A178 178 0 0 1 -176 25','#ffe0a5',1.92)||
 pen('M-156 123 A199 199 0 0 1 -196 34','#635051',1.96)||
 pen('M22 188 A189 189 0 0 1 -12 189','#a77669',1.82)||
 fin()||
 dot(0,0,21,'#2e2735')||dot(0,0,19,vv('hub'))||hoop(0,0,15.3,vv('rim'),2.8)||fin() from wheels;
insert into scene
with points as (select i,wi,spin+i*2*pi()/90 a, hx,hy from wheels,range(90) q(i))
select 36,wi*100+i,paint(.31,line(hx+195*cos(a),hy+195*sin(a),hx+201*cos(a+.019),hy+201*sin(a+.019),'#11101c',1.43)) from points;

insert into scene
select 37,0,
 -- stays and mudguards
 tube(560,803,348,778,4,'chrome')||tube(560,803,405,660,4,'chrome')||
 tube(1360,803,1564,721,4,'chrome')||tube(1360,803,1146,818,4,'chrome')||
 guard('M337 813 A223 223 0 0 1 744 677')||
 pen('M345 801 A215 215 0 0 1 734 679','#ff4726',2.5)||
 pen('M337 759 A227 227 0 0 1 525 579','#ffad57',3.52)||
 guard('M1139 843 A225 225 0 0 1 1577 743')||
 pen('M1146 838 A218 218 0 0 1 1547 692','#ef3727',2.3)||
 pen('M1156 697 A225 225 0 0 1 1407 583','#ff9353',3)||
 ink('M326 806 Q342 810 353 801 L352 837 L330 846Z',vv('rubber'))||
 ink('M1128 838 L1150 838 L1164 869 L1140 876Z',vv('rubber'))||
 grp(tr(347,718)||rot(24))||rect(-6,-16,19,32,vv('chrome'))||
 egg(-8,0,11,16,vv('bead'))||fin()||
 tube(560+29*sy,803,800+26*sy,570,10,'ruby')||
 tube(560+25*sy,803,918+33*sy,834,12,'ruby')||
 tube(1264+25*sy,652,1360+23*sy,803,10,'ruby') from clockwork;

-- The double diamond, with pinstripe lugs and enamel laid across the tubes.
insert into scene
select 51,0,
 tube(560,803,918,834,16,'luxe')||
 tube(560,803,800,570,14,'ruby')||
 tube(918,834,1258,648,29,'luxe')||
 tube(800,570,1227,582,24,'ruby')||
 tube(797,570,918,834,25,'luxe')||
 tube(1219,550,1267,665,30,'luxe')||
 tube(1262,655,1311,756,20,'ruby')||
 pen('M1308 751 Q1321 787 1360 803','#3b1522',20)||
 pen('M1308 751 Q1321 787 1360 803','#a00d20',17)||
 pen('M1312 747 Q1326 786 1360 801','#fa2320',9.7)||
 pen('M1315 745 Q1329 784 1362 797','#ff9255',2.37)||
 tube(1307,750,1315,765,21,'chrome')||
 line(820,563,1203,574,'#ffbb67',1.39)||line(966,797,1230,652,'#ffac63',1.8)||
 line(579,778,775,587,'#ffb454',1.45)||
 collar(802,579,65.5)||collar(1230,576,68)||collar(1258,646,68)||
 tube(1235,589,1245,615,33,'bronze')||tube(1238,593,1244,610,34,'ruby')||
 tube(1211,536,1219,555,37,'chrome')||tube(1261,653,1270,672,38,'chrome')||
 grp(tr(1073,749)||rot(-28.55))||
 rect(-77,-14,4,28,vv('bronze'))||rect(-67,-14,1.78,28,vv('bronze'))||
 rect(66,-14,1.78,28,vv('bronze'))||rect(73,-14,4,28,vv('bronze'))||
 ink('M-59 0L-15 -3L0 -10L15 -3L56 0L15 2L0 9L-15 2Z',vv('bronze'))||
 dot(0,-1,5,vv('bead'))||fin()||
 pin(1360,803,13.5)||pin(560,803,12.5)||pin(918,834,24)||
 egg(1323,872,23,12,vv('haze')) from clockwork;

-- The saddle flexes on two visible springs with the rider's cadence.
insert into scene
select 53,0,
 tube(775,520,797,568,18,'chrome')||
 group1||tube(724,525,823,519,7,'chrome')||
 pen('M732 508L762 520L822 491','#302034',9)||
 pen('M732 508L762 520L822 491',vv('rim'),6)||
 ink('M670 473 Q699 454 735 460 L852 481 Q865 489 857 499 Q807 496 754 511 Q694 520 677 500Z',vv('leather'))||
 pen('M673 477Q722 464 796 480L850 486','#ffb565',2.34)||
 pen('M685 496 Q717 507 746 501Q793 490 846 492','#db8c5e',1.27)||
 pin(686,492,3.7)||pin(700,495,3.7)||pin(717,497,3.7)||fin()
from (select *,grp(tr(0,floaty*.55+11)) group1 from clockwork);

insert into scene
select 54,i,grp(tr(-11+i*2,3.47*i+floaty*.55+11))||
 pen('M701 510 l33 3 q8 4 -5 4 l-20 -3 q-12 -3 -4 -6','#251629',4.79)||
 pen('M701 510 l33 3 q8 4 -5 4 l-20 -3 q-12 -3 -4 -6',vv('rim'),3.4)||
 fin() from clockwork,range(4) s(i);

-- Forged stem, swept back steering bar, cables, bell and dynamo lamp.
insert into scene
select 55,0,
 tube(1211,540,1183,468,15,'chrome')||
 tube(1183,468,1266,451,18,'chrome')||
 pen('M1264 452Q1292 415 1229 412L1198 412','#2c2330',14)||
 pen('M1264 452Q1292 415 1229 412L1198 412',vv('rim'),11.5)||
 tube(1157+92*sy,413,1225+25*sy,413,23,'leather')||
 tube(1152+92*sy,413,1163+92*sy,413,25,'chrome')||
 pin(1266,451,15)||
 pen('M1184 486 C1192 546 1437 448 1273 613','#281a28',4.22)||
 pen('M1183 486 C1191 546 1434 447 1272 613','#c98b64',.97)||
 pen('M1208 415 C1348 380 1391 690 1181 584 Q1051 568 792 572','#3f2630',4.16)||
 pen('M1207 414 C1347 379 1390 689 1180 583 Q1051 567 792 571','#ca9870',1.27)||
 tube(1258,623,1291,582,7,'chrome')||pin(1289,585,6)||
 pen('M1268 451Q1264 480 1209 480L1168 478','#2a1827',16)||
 pen('M1268 449Q1264 480 1209 480L1168 478',vv('rim'),13)||
 pen('M1208 478L1172 517Q1158 521 1129 507','#211827',6.4)||
 pen('M1208 478L1172 517Q1158 521 1129 507',vv('rim'),4.3)||
 tube(1121-59*sy,478,1207-20*sy,479,25,'leather')||
 tube(1116-59*sy,478,1127-59*sy,478,26,'chrome')||
 tube(1194-20*sy,479,1206-20*sy,479,27,'bronze')||
 tube(1223,479,1221,450,6,'bronze')||
 grp(tr(1221,450))||ink('M-19 0 C-19 -28 17 -28 19 0Z',vv('hub'))||
 rect(-20,-2,40,4,vv('bronze'))||dot(0,-20,4,vv('hub'))||egg(-9,-14,7,3,'#fffde6')||fin()||
 tube(1231,564,1326,540,6,'chrome')||pin(1326,540,6)||
 grp(tr(1330,514)||rot(4))||
 ink('M-48 1 Q-42 -30 16 -30 L24 -26L24 25 Q-34 30 -48 1Z',vv('chrome'))||
 egg(21,0,13+22*sy,28,'#322230')||egg(22,0,12+22*sy,27,vv('rim'))||
 egg(24,0,8+21*sy,23,vv('lamp'))||
 egg(27,-5,44,26,vv('flare'))||fin() from clockwork;
insert into scene
select 56,i,line(1134-58*sy+i*(5.95+sy*3.4),468,1139-58*sy+i*(5.95+sy*3.4),488,'#632419',1.22) from range(10) q(i),clockwork;

-- Exact exterior tangent path of the 48:21 drivetrain. Chain length and
-- phase are in road units and use the rear sprocket's angular velocity.
create or replace temp table crank as
with geom as (select *,29.4 rr,67.2 cr,atan2(31,358) slope,
  asin(37.8/sqrt(358^2+31^2)) a0,
  sqrt(358^2+31^2-37.8^2) side1 from clockwork)
select *,slope-a0-pi()*.5 a_top,slope+a0+pi()*.5 a_bot,
  cr*(pi()+2*a0) front_arc,rr*(pi()-2*a0) back_arc,
  2*side1+cr*(pi()+2*a0)+rr*(pi()-2*a0) perim
from geom;
insert into scene
select 58,0, dot(560,803,27,vv('hub'))||hoop(560,803,21,'#352037',4)||
  hoop(918,834,60,'#221c2d',13)||hoop(918,834,60,vv('rim'),9.4)||
  hoop(918,834,51,'#29212e',3)||hoop(918,834,56,'#833722',2.7)||
  pen('M'||pt(560+rr*cos(a_top),803+rr*sin(a_top))||'L'||pt(918+cr*cos(a_top),834+cr*sin(a_top))||
  'A67.2 67.2 0 1 1 '||pt(918+cr*cos(a_bot),834+cr*sin(a_bot))||
  'L'||pt(560+rr*cos(a_bot),803+rr*sin(a_bot))||'A29.4 29.4 0 0 1 '||pt(560+rr*cos(a_top),803+rr*sin(a_top))||'Z','#241931',8.66)
from crank;
insert into scene
select 59,i,grp(tr(918,834)||rot(degrees(phase)+72*i))||
  ink('M2 -12Q23 -4 47 -10L58 -15V15L46 10Q23 4 2 12Z',vv('chrome'))||
  pin(49,0,5.4)||fin() from range(5) q(i),clockwork;
insert into scene
with links as (select *,i,wrap((i%116)*perim/116+rr*spin,perim) dis from range(117) q(i),crank),
coords as (
select *,case
when dis<side1 then 560+rr*cos(a_top)-dis*sin(a_top)
when dis<side1+front_arc then 918+cr*cos(a_top+(dis-side1)/cr)
when dis<2*side1+front_arc then 918+cr*cos(a_bot)-(dis-side1-front_arc)*sin(a_bot)
else 560+rr*cos(a_bot+(dis-2*side1-front_arc)/rr) end xx,
case
when dis<side1 then 803+rr*sin(a_top)+dis*cos(a_top)
when dis<side1+front_arc then 834+cr*sin(a_top+(dis-side1)/cr)
when dis<2*side1+front_arc then 834+cr*sin(a_bot)+(dis-side1-front_arc)*cos(a_bot)
else 803+rr*sin(a_bot+(dis-2*side1-front_arc)/rr) end yy from links),
nxt as (select *,lead(xx,1,560+rr*cos(a_top)) over (order by i) nx,lead(yy,1,803+rr*sin(a_top)) over(order by i) ny from coords)
select 60,i,line(xx,yy,nx,ny,case when i%2=0 then '#e6ad66' else '#7f6359' end,5.48)||
 dot(xx,yy,3.48,vv('hub'))||dot(xx,yy,1.91,'#20162a') from nxt where i<116;
insert into scene
select 61,0,pin(560,803,12)||pin(918,834,15.7) from clockwork;


-- Articulated legs. A two-link inverse solve selects the rearward hock,
-- and the ankle rotates with the web so both soles stay on the pedal.
create or replace temp table legs as
with pins as (
select *,p,case when p=1 then 66 else 38 end z1,
   phase+case when p=1 then 0 else pi() end phi,
   918-p*68*sy ax,834+p*6 ay,
   864-p*38-p*63*sy+lurch bx,458+floaty+p*2 byy from clockwork,(values(-1),(1)) s(p)),
pedals as (
select *,ax+92*cos(phi) px,ay+92*sin(phi) py,.016+.121*sin(phi-.86) fa from pins),
ankles as (
select *,px-50*cos(fa)+42*sin(fa) tx,py-42*cos(fa)-50*sin(fa) ty from pedals),
reach as (select *,tx-bx dx,ty-byy dy,sqrt((tx-bx)^2+(ty-byy)^2) len from ankles),
mid as (select *, (len^2+215^2-224^2)/(2*len) ds from reach),
solve as (select *,sqrt(greatest(0,215^2-ds^2)) lever from mid),
joints as (select *,bx+(ds*dx-lever*dy)/len mx,byy+(ds*dy+lever*dx)/len my from solve)
select *, degrees(atan2(ty-my,tx-mx)) lo_a,degrees(atan2(my-byy,mx-bx)) hi_a,
  sqrt((mx-bx)^2+(my-byy)^2) hi_len,sqrt((mx-tx)^2+(my-ty)^2) lo_len from joints;
insert into scene
select z1,0,
 tube(918,834,ax,ay,19,'chrome')||
 grp(tr(ax,ay)||rot(degrees(phi)))||
 ink('M-7 -15Q12 -22 28 -9L90 -10Q108 0 90 10L28 9Q12 22 -7 15Z',vv('chrome'))||
 line(20,-4.8,77,-5.3,'#ffedc1',1.58)||pin(0,0,13.5)||pin(92,0,9.4)||fin()||
 grp(tr(px,py)||rot(degrees(fa)))||
 rect(-38,-10,76,20,'#261927')||rect(-39,-7,78,14,vv('chrome'))||rect(-29,-6,58,11,'#381b22')||
 rect(-22,-4,44,7,vv('lamp'))||pin(-32,0,3.9)||pin(32,0,3.9)||fin()
from legs;
insert into scene
select z1+1,0,
 grp(tr(mx,my)||rot(lo_a)||sc(lo_len/224,1))||
 ink('M-12 -12 C3 -20 33 -14 63 -15 Q164 -17 215 -22 Q235 -23 238 0 Q236 22 215 19 Q105 11 74 16 Q34 15 5 19 Q-24 13 -12 -12Z',
 case when p=1 then vv('shank') else vv('warmleg') end)||
 pen('M6 17 Q87 10 203 16','#ffc353',1.65)||fin()||
 grp(tr(bx,byy)||rot(hi_a)||sc(hi_len/215,1))||
 ink('M-5 -38 C41 -30 86 -19 132 -16 Q196 -15 220 -21 Q237 -17 233 0 Q234 22 214 20 Q96 16 13 36 Q-21 23 -5 -38Z',
   case when p=1 then vv('shank') else vv('warmleg') end)||
 pen('M53 26 Q155 14 211 19','#ffd170',2.18)||fin()||
 dot(mx,my,21.1,vv('ankle'))||
 paint(.5,pen('M'||pt(mx-14,my+8)||'q7 12 19 8','#ffdc72',2.81))||
 paint(.59,pen('M'||pt(mx-11,my+2)||'q-3 -9 9 -13','#9b2f25',2.71)) from legs;
insert into scene
select z1+2,i,grp(tr(mx,my)||rot(lo_a)||tr(12+i*7.93,0))||
 paint(.56,pen('M0 -13Q6 -6 2 7','#a63524',1.12)||
 pen('M2 -12Q8 -5 4 6','#ffaf38',1.34))||fin()||
 grp(tr(bx,byy)||rot(hi_a)||tr(83+i*5.21,0))||
 paint(.41,pen('M0 -13Q5 -6 2 8','#a12b25',1.18)||
 pen('M1 -9 Q5 -6 3 6','#ffbf39',1.12))||fin() from legs,range(23) r(i);
insert into scene
select z1+3,0,
 grp(tr(bx,byy)||rot(hi_a))||
 ink('M-20 -46Q23 -55 88 -26 Q118 -15 128 -3 L100 -3 L121 4 L98 7 Q108 15 116 16 Q114 21 91 20 Q96 26 108 30 C12 44 -29 58 -42 17Z',vv('trouser'))||
 ink('M-18 35 Q67 11 109 16 Q54 23 77 25 Q70 32 -18 35 M14 -23 Q70 -32 100 -11 Q77 -21 72 -12 Q58 -22 14 -23',vv('shaft'))||
 fin() from legs;
insert into scene
select z1+4,0,grp(tr(px,py)||rot(degrees(fa))||sc(1.07,1.12))||
 ink('M-65 -52Q-45 -71 -28 -54 C-9 -50 34 -39 65 -35 C78 -33 87 -26 79 -23 Q66 -20 58 -21 Q88 -21 94 -10 Q95 -4 83 -5 Q57 -3 51 -2 Q65 1 69 8 Q70 14 54 12 Q24 3 6 0 Q-9 -3 -18 -8 Q-55 -12 -66 -24 Q-72 -32 -65 -52Z',vv('feet'))||
 ink('M-39 -44Q4 -33 74 -33 Q59 -23 85 -13 Q49 -16 63 5 Q1 -10 -34 -25Z',vv('web'))||
 ink('M-28 -35Q15 -22 39 -24L66 -23Q37 -22 42 -17 Q4 -17 -28 -35Z','#e96017')||
 ink('M-51 -33 Q-10 -17 48 -4 Q28 -6 52 5 L4 -5Z','#ef741c')||
 pen('M-36 -43Q-17 -42 2 -34Q20 -34 47 -31Q62 -32 75 -28','#efa02d',7.56)||
 pen('M-30 -45Q11 -31 47 -33Q61 -32 76 -29','#ffdb73',2.71)||
 pen('M-35 -35Q-8 -29 11 -24Q27 -17 51 -18Q65 -16 84 -12','#e85b1e',8.26)||
 pen('M-35 -37Q-10 -31 11 -26Q27 -19 51 -21Q65 -19 86 -13','#ffc34e',2.84)||
 pen('M-45 -29Q-19 -20 5 -13Q26 -5 51 0Q60 1 64 7','#df481c',7.17)||
 pen('M-43 -31Q-18 -22 6 -16Q29 -7 48 -3Q61 -1 64 5','#ffaf37',2.66)||
 ink('M77 -31Q87 -29 89 -23L76 -25Z M89 -12 Q100 -10 100 -2 L88 -6 Z M64 5 Q74 6 75 14 L65 11Z',vv('talon'))||
 dot(-48,-42,19.6,vv('ankle'))||
 ink('M-59 -35Q-57 -50 -42 -46 L-16 -34 Q-38 -41 -49 -30Z',vv('web'))||
 pen('M-36 -56Q-20 -47 8 -45','#ffce68',2.14)||
 paint(.65,pen('M-57 -30 Q-50 -17 -31 -17 M-47 -27 Q-33 -20 -25 -22','#c23d21',1.87))||
 fin() from legs;


insert into scene
select z1+5,0,grp(tr(px,py)||rot(degrees(fa)))||
  rect(-34,1,68,11,'#291a28')||rect(-36,1,72,6,vv('chrome'))||
  rect(-24,4,48,6,'#301b20')||rect(-21,5,42,4,vv('lamp'))||pin(-29,6,3.3)||pin(29,6,3.3)||fin() from legs;


create or replace temp table bird as
with react as (select *,bell((t-3.13)/.151) recoil,
  bell((t-3.48)/.227) wonder,
  .57*sin(phase*2+1.9)+.5*sin(7*t) breath,
  greatest(bell((t-1.366)/.050),bell((t-3.091)/.053),bell((t-4.953)/.057)) blink,
  sin(t*34-2)*gust riffle
 from clockwork),
sway as (select *,1147+5*sin(phase)-50*recoil-26*gust-36*pride hx,
  181+3.1*bounce+3*cos(phase)+22*recoil-16*wonder-18*pride hy,
  1.2+1.42*sin(phase-.84)+.93*cos(2*phase-.46)+5*recoil-7*wonder-14*pride aa,
  2+1.66*breath+63*bell((t-3.476)/.231)+9*bell((t-3.882)/.143) gape,
  6*sin(phase*2+.93)+3*cos(phase)+19*recoil+19*sin((t-3.176)*13)*gust+7*riffle pouchy
 from react)
select *,grp(tr(lurch,floaty)) torso,
  grp(tr(hx,hy)||rot(aa)) facepose,
  hx-lurch ix,hy-floaty iy from sway;

-- The tail is a real stack of vanes, swept aft by the slipstream.
insert into scene
select 79,i,torso||grp(tr(635-i*8,417-i*8)||
 rot(12-i*1.43+1.52*sin(t*6+.43*i)+gust*(9+3.3*sin(t*21+.5*i)))||
 sc(1.19-.03*i,.72+.4*rnd(i)))||
 ink('M9 -17 Q-64 -37 -159 -25 Q-230 -23 -248 -12 Q-261 5 -155 12 Q-32 29 9 -17Z',
  case when i=0 then vv('tailblack') else vv('tail') end)||
 pen('M-21 0 Q-95 -9 -241 -10','#ffedca',1.35)||fin()||fin()
from bird,range(9)v(i);

-- A single changing body contour connects the back, neck, crown and breast.
create or replace temp table shape as
select *, 'M438 328 Q508 286 615 267 C715 246 784 254 878 268 '||
 'C'||pt(970,275)||pt(ix-159,iy+39)||pt(ix-123,iy-9)||
 'C'||pt(ix-91,iy-87)||pt(ix-16,iy-113)||pt(ix+49,iy-82)||
 'Q'||pt(ix+86,iy-66)||pt(ix+95,iy-7)||
 'L'||pt(ix+34,iy+62)||pt(ix-47,iy+81)||
 'C'||pt(ix-76,iy+126)||pt(1116,332)||pt(1100,402)||
 'C1089 474 1030 507 972 518 C877 541 779 522 685 487 Q569 455 528 387 Q465 373 438 328Z' bodyd from bird;
insert into scene
select 100,0,torso||
'<defs><clipPath id="mantle">'||ink(bodyd,'#ffffff')||'</clipPath></defs>'||
 ink(bodyd,vv('body'))||'<g clip-path="url(#mantle)">'||
 egg(1004,347,149,162,vv('down'))||egg(1070,336,116,151,vv('down'))||
 egg(823,447,339,109,vv('shadow'))||
 egg(623,267,269,137,vv('down'))||
 egg(901,272,176,84,vv('blush'))||
 grp(tr(ix,iy))||
 egg(-115,89,114,146,vv('down'))||
 egg(-51,106,105,96,vv('shadow'))||
 egg(-10,59,161,124,vv('shadow'))||
 egg(-67,-60,142,54,vv('blush'))||fin()||
 pen(bodyd,'#ffe5a7',5.61)||
 pen('M657 468Q872 554 983 512Q1054 490 1084 458','#695a73',3.25)
 from shape;
insert into scene
with tufts as (
 select i, i%29 col,floor(i/29) row1,
  (i%29)*18+562+6*rnd(i+31) xx,
  floor(i/29)*13+302+9*rnd(i) yy,
  (i%29)/29.0 n1, rnd(i+78) rng from range(465) r(i))
select 101,i,grp(tr(xx,yy)||rot(3+n1*56+14*rng-row1*3)||sc(.35+.68*rng,.24+.74*rnd(i+96)))||
 paint(.048+.091*rng,
 ink('M15 -6Q-1 3 -34 -3Q-26 2 -21 3L-39 2Q-20 12 15 -6 Z','#845c6b')||
 ink('M15 -7 Q-5 6 -39 1Q-22 0 -16 -6Q-15 -1 15 -7Z','#fff9db'))||fin()
 from tufts;
insert into scene
with tufts as (select *, i, rnd(i+342) k, rnd(i+893) q, rnd(i*51+1) u from range(149) r(i),bird)
select 102,i,grp(tr(ix-119+174*k-78*q,iy+15+202*q)||
 rot(-45+23*k+14*q+4*riffle)||sc(.38+u*.68,.39+u*.66))||
 paint(.09+.1*k,ink('M-57 -3 Q-21 8 0 -3Q-5 7 -24 5 L-20 8 Q-44 3 -57 -3Z','#ad7e7c')||
 ink('M-57 -4Q-15 6 0 -4 Q-19 -2 -37 -8L-35 -3Z','#fffbe7'))||fin() from tufts;
insert into scene
select 103,0,fin()||fin() from bird;

-- Filaments of the nape. Different lengths and natural frequencies keep
-- the ruffle moving after the torso rights itself.
insert into scene
with hackles as (
select *,i,i/21.0 u,rnd(i+2024) ur from bird,range(22) q(i))
select 105,i,grp(tr(hx-67-37*u,hy-49+99*u)||
 rot(-29+14*u+28*gust+7*sin(4*t+u*2)+9*gust*sin(18*t+5*u))||
 sc(.61+ur*.49,.32+ur*.61))||
 ink('M8 -23 Q-54 -12 -109 -27 Q-92 -18 -68 -9L-126 -15 Q-81 2 -70 4 Q-98 7 -115 4 Q-67 22 -37 14 Q-14 9 7 4Z',vv('quill'))||
 pen('M3 -15 Q-43 -1 -94 -9','#fffce5',1.35)||fin() from hackles;
insert into scene
select 106,0,facepose||
 ink('M-146 7 Q-112 -66 -54 -81 C14 -106 94 -81 96 -5 Q85 28 16 44 Q-54 50 -99 92 Q-91 83 -86 75 Q-119 98 -136 95 Q-111 73 -117 53 Q-141 60 -154 56 Q-136 46 -130 26Q-147 32 -161 31Z',vv('head'))||
 ink('M-128 -29 Q-82 -82 -41 -87 Q17 -100 60 -74 Q15 -81 -34 -68 Q-14 -78 -8 -77 Q-59 -77 -128 -29Z',vv('crown'))||
 ink('M-104 62 Q-68 26 -1 24 Q-50 42 -77 76 L-65 56Z',vv('neckline'))||
 egg(27,24,103,91,vv('blush'))||fin() from bird;
insert into scene
with plumes as (select *,i,rnd(i) k from bird,range(18) v(i))
select 107,i,facepose||grp(tr(12-i*4.1,-79+.072*i*i)||
 rot(-8-.73*i+4.7*sin(phase+i*.23)+gust*(15+9*sin(t*22+i*.27)))||
 sc(.92+.62*k,.27+.51*rnd(i+25)))||
 ink('M0 1 Q-41 -32 -116 -12 Q-85 -13 -66 -8L-92 -8 Q-58 -5 -31 6 Q-13 6 0 1Z',vv('crown'))||
 pen('M-5 0 Q-52 -16 -96 -12','#fffadd',1.3)||fin()||fin() from plumes;

-- Gular sac. The upper and lower mandibles share a hinge, but the stretched
-- membrane has its own phase and continues to oscillate after each jolt.
create or replace temp table bill as
select *, 'M-70 31 C-97 '||pt(81+pouchy*.31,-54)||pt(163+pouchy,53)||fp(179+pouchy)||
 ' C'||pt(215,214+pouchy+.31*gape)||pt(370,156+gape*.78)||pt(551,118+gape)||
 ' Q'||pt(280,65+gape*.54)||' -70 31Z' sac,
 'M-58 28 Q10 29 143 47 Q186 53 210 61 Q'||pt(156,55+gape*.24)||pt(247,67+gape*.46)||' Q'||pt(103,44+gape*.22)||'-58 43Z' cavity
from bird;
insert into scene
select 160,0,facepose||
 '<defs><clipPath id="sac">'||ink(sac,'#fff')||'</clipPath></defs>'||
 ink(sac,vv('pouch'))||ink(sac,vv('pouchlight'))||
 '<g clip-path="url(#sac)">'||
 egg(-32,20,156,148,vv('shadow'))||
 egg(55,105,147,85,vv('blush')) from bill;
insert into scene
with folds as (select *,i,i/17.0 u from bill,range(18) q(i))
select 161,i,paint(.06+.114*rnd(i+88),
  pen('M'||pt(-69+u*12,36+u*19)||
  ' C'||pt(12-u*98,79+u*(90+pouchy))||pt(188-u*3,65+u*159+pouchy*.98*u+gape*.39)||pt(530,123+gape),
  '#9e331c',1.3+3.7*rnd(i))||
  pen('M'||pt(-67+u*9,37+u*17)||
  ' C'||pt(10-u*97,73+u*(88+pouchy))||pt(190,61+u*159+pouchy*.98*u+gape*.39)||pt(530,122+gape),
  '#fff2a2',.93+2*rnd(i))) from folds;
insert into scene
with pores as (select i,rnd(i) r1,rnd(7*i+417) r2,rnd(i+714) r3 from range(366) r(i))
select 162,i,paint(.12+.19*r3,egg(412*r1-78,37+r2*154,.68+1.7*r3,.41+.41*r3,case when r3>.53 then '#ffe599' else '#c65016' end)) from pores;
insert into scene
select 163,0,pen(sac,'#a53225',4.86)||fin()||
 ink(cavity,vv('mouth'))||
 ink('M-56 38Q'||pt(132,44+gape*.19)||pt(233,66+gape*.49)||
 'Q'||pt(98,51+gape*.28)||'-37 42Z',vv('tongue'))||
 ink('M-57 41Q'||pt(157,50+gape*.4)||pt(374,94+gape*.7)||'L'||pt(557,115+gape)||
 'Q'||pt(554,128+gape)||pt(543,130+gape)||' Q'||pt(300,86+gape*.6)||'-60 52 Z',vv('mandible'))||
 pen('M-39 46 Q'||pt(210,63+gape*.5)||pt(544,125+gape),'#ffdf67',2.3)||
 -- Bare, warm-coloured skin connects the hinge and orbital ring
 ink('M-76 38 Q-72 5 -32 -18 Q-13 -53 44 -36 Q70 -29 111 -5 L92 35 C43 37 -7 27 -51 41 Q-66 45 -76 38Z',vv('skin'))||
 ink('M-39 37 Q-6 19 31 16 C55 9 62 -12 85 -12 C135 -10 210 18 330 40 Q507 68 548 85 C560 91 566 103 567 122 Q563 141 550 140 Q559 125 539 121 C325 80 197 54 58 45 Q-14 39 -39 37Z',vv('beak'))||
 ink('M49 17Q62 -14 91 -11Q128 -10 195 10 Q390 59 504 72 Q325 51 124 11Q83 1 49 17Z','#ffca28')||
 pen('M73 -6 C118 -20 235 34 395 52 Q489 64 536 82','#fff394',3.4)||
 pen('M86 -3 Q131 1 191 17 M213 24 L292 44','#fffed5',2.1)||
 ink('M56 26 Q111 9 225 38 Q326 62 471 86 Q245 57 115 33 Q83 29 56 26Z','#ef6714')||
 pen('M95 27 Q145 27 269 50 Q437 82 531 96','#ffc134',2.4)||
 pen('M-44 38 Q26 32 117 49 Q302 66 542 119','#81231d',3.76)||
 pen('M-53 34 Q27 26 115 45 Q292 62 539 115','#ffb52a',2.34)||
 ink('M517 74 Q566 80 568 113 Q570 141 548 145 Q558 125 538 118 L480 105 Q502 102 519 99 L504 95 Q528 94 517 74Z',vv('nail'))||
 pen('M523 79 Q557 85 561 108','#ffca68',2.17)||
 ink('M74 15 Q84 7 107 13 Q91 22 74 15Z',vv('nostril'))||
 pen('M75 15Q85 11 97 13','#9a2618',2.14)||
 ink('M-77 34 Q-65 28 -53 31 Q-61 33 -60 42 Q-61 53 -55 58 Q-79 49 -77 34Z',vv('skin'))||
 pen('M-64 39 Q-54 31 -42 36','#6b1c20',3.4) from bill;
insert into scene
with pores as (select i,52+i*5.71 a from range(81) v(i))
select 164,i,paint(.48,egg(a,30+a*.057+.000176*a*a,1.55,.92,'#b84117')||
 egg(a,31.6+a*.057+.000176*a*a,1.7,.68,'#ffce42')) from pores;
insert into scene values (165,0,'</g>');

-- Clear cornea, coloured iris and a brief blink under the brow.
create or replace temp table gaze as
select *,3.7-9.2*recoil-5.3*wonder+1*sin(t*3.33) dx, 
    -.1-4*wonder+1.23*cos(3.71*t) dy,
    1-.986*blink open1,
    1-.047*sin(t*2)+.15*wonder eye_s from bird;
insert into scene
select 172,0,facepose||grp(tr(12,-10)||sc(eye_s,eye_s))||
 egg(0,2,36,31,vv('eyelid'))||
 pen('M-39 6Q-33 -20 -24 -24 Q-7 -38 24 -24','#ffe086',3.61)||
 pen('M-33 -4 Q-34 -14 -18 -23 Q-2 -31 20 -22','#d65f23',2.88)||
 pen('M-36 6 Q-18 37 11 27 Q27 23 31 8','#fff182',3.1)||
 grp(sc(1,open1))||
 egg(0,0,31,26.5,'#69312c')||egg(0,0,28.2,24.8,vv('eye'))||
 dot(dx,dy,21.1,vv('iris')) from gaze;
insert into scene
select 173,i,paint(.49,line(dx+18*cos(i*.128),dy+18*sin(i*.128),dx+21*cos(i*.128),dy+21*sin(i*.128),case when i%2=0 then '#46b3b8' else '#ffe178' end,.94))
from gaze,range(49)v(i);
insert into scene
select 174,0,dot(dx,dy,15.7+1.47*wonder,'#080e1b')||
 egg(-3,-8,22,10.6,vv('gloss'))||
 dot(-5+dx*.72,-8+dy*.67,5.7,'#ffffed')||
 dot(7+dx*.67,-12+dy*.64,2.54,'#fffeef')||
 egg(dx+8,dy+8,4.36,1.88,'#458294')||
 pen('M-29 -2 Q-19 -29 1 -25 Q18 -25 30 -6','#361c22',3.97)||fin()||
 pen('M-29 0Q-8 '||fp(-49*open1+6*blink)||' 29 -3','#61251f',2.68)||
 grp(tr(-9,-35-5*wonder)||rot(-4+17*recoil-4*pride))||
 ink('M-57 19Q-42 -6 -5 -9 Q19 -13 38 -1 Q12 -4 -6 3 L9 2Q-8 12 -34 8L-30 12Q-43 11 -57 19Z',vv('quill'))||
 fin()||fin()||fin() from gaze;


-- Two folding wings. Shoulder, elbow and carpus precede the long fingers.
-- The stagger is reversed as the wings tuck back in against the body.
create or replace temp table wings as
with action as (
select *,p,case when p=1 then 120 else 80 end z1,
  ease((t-2.998+.023*p)/.515)-ease((t-4.398+.021*p)/.77) s1,
  ease((t-3.045+.026*p)/.568)-ease((t-4.332+.026*p)/.857) s2,
  ease((t-3.098+.032*p)/.642)-ease((t-4.244+.015*p)/1.014) s3
 from bird,(values(1),(-1)) v(p)),
arcs as (
select *,sin(pi()*s1) e1, sin(pi()*s2) e2,sin(pi()*s3) e3,
  sin(6.62*(t-3.635)+.53*p)*s1 f1,
  sin(6.62*(t-3.712)+.53*p)*s2 f2,
  sin(6.62*(t-3.798)+.53*p)*s3 f3 from action)
select *,
 case when p=1 then 920-sy*72-11*s1 else 891+sy*49 end sx,
  339+p*10-35*s1+7*f1 by1,
 case when p=1 then 735-sy*74-91*s1-32*e1 else 860+sy*29+236*s1 end ex,
 case when p=1 then 261-123*s1-39*e1+14*f1 else 327-164*s1-33*e1+18*f1 end ey,
 case when p=1 then 598-sy*70-154*s2-32*e2 else 834+511*s2 end wx,
 case when p=1 then 307-167*s2-52*e2+18*f2 else 348-222*s2-58*e2+16*f2 end wy
from arcs;
create or replace temp table vanes as
with field as (
 select *,which=0 primary1,
    case when which=0 then i/10.0 else i/16.0 end u,
    rnd(i*3+173+which*7) rv,
    (gust+.12)*sin(22*t+.8*i+.4*p)*7 ruff
 from wings,range(2) q(which),range(17)v(i) where i<11 or which=1),
root as (
 select *,
   case when primary1 then wx+(ex-wx)*(.18+.2*u) else wx*(1-u)^2+2*ex*u*(1-u)+sx*u*u end rx,
   case when primary1 then wy+(ey-wy)*.14+8+43*u else wy*(1-u)^2+2*ey*u*(1-u)+by1*u*u+3 end ry,
   case when primary1 then
        case when p=1 then mix(358+162*u-46*sy,136+173*u^1.46-136*sin(pi()*u)^1.21+12*sin(i*1.77),s3)
             else mix(722+106*u,1741-144*u^1.46+143*sin(pi()*u)^1.32+8*sin(i*1.09),s3) end
    else case when p=1 then mix(491+318*u-57*sy,291+523*u,s3)
              else mix(734+114*u,1616-562*u,s3) end end tx,
   case when primary1 then
       case when p=1 then mix(341+86*u,93+329*u^.78,s3)-71*e3+(24+24*u)*f3
            else mix(351+48*u,89+306*u^.82,s3)-72*e3+(24+24*u)*f3 end
      else case when p=1 then mix(417+48*sin(pi()*.93*u)-21*u,418+32*sin(pi()*u)-41*u,s3)-40*e3+17*f3*(1-u)
                else mix(402+28*sin(pi()*u),389+28*sin(pi()*u)-65*u,s3)-72*e3+13*f3*(1-u) end end ty
 from field)
select *,tx+rv*10-6+ruff tx1,ty+rv*9-3+ruff ty1 from root;

-- Contact shadow and down under the lifting shoulder.
insert into scene
select 110,0,torso||'<g clip-path="url(#mantle)">'||
 paint(.94-.73*s2,egg(694,405,321,112,vv('shadow'))||
 egg(859,402,168,94,vv('shadow')))||fin()||fin() from wings where p=1;
insert into scene
select z1,0,torso||
 ink('M'||pt(sx,by1)||'Q'||pt(ex,ey-29)||pt(wx,wy)||'Q'||pt(wx,wy+89)||pt(wx+p*(s3*61+15),wy+126+52*s3)||
 ' Q'||pt(ex,422-42*e2)||pt(sx-34*p,by1+62)||'Z',case when p=1 then vv('flightcool') else vv('flightback') end)
from wings;

-- One row of dark primaries, a second fan of secondaries, then a
-- staggered field of greater, median and lesser coverts.
create or replace temp table feathers as
with sets as (
 select *, layer1,
    case layer1 when 0 then 1 when 1 then .64+rv*.097 when 2 then .436+rv*.104 when 3 then .289+rv*.103 else .151+rv*.057 end reach1,
    case when primary1 then (1.27+1.1*s3)*(.73+.49*u) else (1.72+.79*s3)*(.89+.27*u) end wide1
 from vanes,range(5) c(layer1)),
ends as (
select *, rx+(tx1-rx)*reach1+.31*layer1*(sx-rx)/5 ex1,
 ry+(ty1-ry)*reach1-5*layer1+.39*ruff*layer1 ey1,
 rx+(sx-rx)*layer1*.032-(i%2)*layer1*1.25*p rx1,
 ry-layer1*6.57-(i%2)*layer1*1.63 ry1
 from sets),
geo as (
select *, degrees(atan2(ey1-ry1,ex1-rx1)) angle1,
   sqrt((ey1-ry1)^2+(ex1-rx1)^2) lend,
   case when p=1 then -1 else 1 end *wide1*
   (case layer1 when 0 then 1 when 1 then .94 when 2 then .84 when 3 then .68 else .55 end) thick
from ends)
select *,grp(tr(rx1,ry1)||rot(angle1)||sc(lend/100.0,thick)) trans1 from geo;
insert into scene
select z1+1,i, trans1||
 ink(darkvane(),case when p=-1 then vv('inkback') when i%3=0 then vv('indigo') else vv('midnight') end)||
 (select charcoal from filaments)||paint(.86,ink('M-4 -1 Q18 1 96 -5 Q79 -3 71 -2 Q48 0 -4 1Z','#9f9189'))||
 pen('M5 -12Q26 -22 51 -17M58 -16Q79 -16 95 -9','#d5a480',.59)||
 pen('M68 0Q80 -1 93 -4','#b0a191',.54)||fin()
from feathers where layer1=0 and primary1;
insert into scene
select z1+2,i,trans1||
 ink(wingvane(),case when p=-1 then vv('flightback') when i<5 then vv('flightcool') else vv('flight') end)||
 (select pearl from filaments)||paint(.62,ink('M7 -2 Q50 -1 97 -3 Q82 0 7 1Z',vv('shaftfade')))||
 pen('M38 -1 Q67 0 94 -3','#fff8d8',.69)||
 pen('M49 -17Q72 -17 86 -13 M93 -12Q101 -10 99 -5','#fff1ce',.66)||
 case when i<5 then paint((5-i)/6.0,ink('M67 -15 Q96 -17 99 -8 Q104 0 95 9 Q83 16 72 15 Q89 4 67 -15Z',vv('midnight'))) else '' end||
 fin() from feathers where layer1=0 and not primary1;

insert into scene
select z1+4,0,
 ink('M'||pt(wx-15*p,wy+21)||'Q'||pt(wx-12*p,wy-16)||pt(ex,ey-7)||
 ' C'||pt(ex+53*p,ey-19)||pt(sx+28*p,by1-64)||pt(sx+36*p,by1-12)||
 ' Q'||pt(sx+57*p,by1+47)||pt(sx-24*p,by1+58)||
 ' Q'||pt(ex,ey+78+67*s2)||pt(wx-15*p,wy+21)||'Z',case when p=1 then vv('arm') else vv('fararm') end)
 from wings;
insert into scene
select z1+4+layer1,which*31+i,trans1||
 ink(case when layer1=1 then wingvane() else downvane() end,
   case when p=-1 then vv('flightback')
    when layer1=1 and primary1 and i<5 then vv('flightcool')
    when layer1=1 then vv('flight')
    when layer1=2 then vv('silk')
    when layer1=3 and i%2=0 then vv('flax') else vv('silk') end)||
 paint(.63,ink('M16 0Q38 2 94 -2Q59 4 16 0Z','#fffbdc'))||
 paint(.42,ink('M31 2Q72 2 86 0Q72 5 31 2Z',vv('shaftfade')))||fin()
 from feathers where layer1>0;

-- Proximal muscles form a soft, bright leading edge above the feather roots.
insert into scene
select z1+9,0,
 ink('M'||pt(wx-29*p,wy+2)||'C'||pt(wx-6*p,wy-51)||pt(ex-96*p,ey-16)||pt(ex,ey-15)||
 ' C'||pt(ex+64*p,ey-24)||pt(sx+58*p,by1-60)||pt(sx+58*p,by1-1)||
 ' Q'||pt(sx+61*p,by1+30)||pt(sx+24*p,by1+36)||
 ' Q'||pt(sx-19*p,by1+47)||pt(sx-94*p,by1+3)||
 ' Q'||pt(ex,ey+15)||pt(wx-29*p,wy+2)||'Z',
  case when p=1 then vv('arm') else vv('fararm') end)||
 pen('M'||pt(wx-29*p,wy+2)||'C'||pt(wx-6*p,wy-51)||pt(ex-96*p,ey-16)||pt(ex,ey-15)||' C'||pt(ex+64*p,ey-24)||pt(sx+58*p,by1-60)||pt(sx+58*p,by1-1),'#fff4c6',2.21)||
 case when p=1 then egg(sx-3,by1-2,66,66,vv('glowwing'))||
 egg(sx-22,by1+7,98,99,vv('glowwing')) else '' end from wings;
insert into scene
with coverts as (
select *, i,i/22.0 u,round(rnd(766+i)*13) j1 from wings,range(23) q(i)),
pos as (
select *,wx*(1-u)^2+2*ex*u*(1-u)+sx*u^2 xx,
 wy*(1-u)^2+2*ey*u*(1-u)+by1*u^2 yy from coverts)
select z1+10,i,grp(tr(xx,yy+2-j1)||rot(case when p=1 then 168-40*s2+u*31 else 19+51*s2-34*u end+5*riffle)||
 sc(.35+.41*rnd(249+i),-.53*p))||
 paint(.53,ink(downvane(),case when p=1 then vv('silk') else vv('flightback') end))||fin()
 from pos;
insert into scene
select z1+11,0,fin() from wings;


-- The impact throws curling sheets back up into the air. Fine beads break
-- free ahead of the lip, and a little water clears the coping stones.
create or replace temp table sheets as
with impulses as (
select *, i, rnd(319+i) rk,
   age+.092-.161*rnd(i*73+734) a, 
   org-312+704*rnd(i*51+434) foot,
   (rnd(i*51+434)-.69)*(634+262*rnd(i+1180)) sidevel
 from breaker,range(18) v(i) where age between -.13 and 1.04),
path1 as (
select *,(1071+676*rk-185*abs(foot-org)/465)*a-1771*a*a height1,
 sidevel*a*1.01 jetx,sign(sidevel) dr,
 61+126*rnd(i+382) ew from impulses)
select *,grp(tr(foot,704)||'skewX('||fp(degrees(atan(-jetx/greatest(20,height1))))||') '||
 sc(-dr*ew/142,height1/300.0)) sprayg from path1 where height1>13;
insert into scene
select 15,i,sprayg||
 paint(.52+.36*rk,
  ink('M-147 30 Q-116 -16 -70 -69 C-33 -130 -31 -200 -59 -241 Q-74 -273 -120 -240 Q-108 -295 -70 -299 Q-46 -300 -25 -273 L-33 -297 Q3 -284 6 -251 L13 -274 C48 -194 16 -118 72 -59 Q82 -128 66 -144 Q123 -83 106 -13 L155 27Z',vv('seaglass'))||
  ink('M-95 8 Q-3 -108 -27 -237 Q-19 -122 -53 -35 Q-2 -118 0 -189 Q24 -37 -36 5Z','#75bdb0')||
  ink('M14 -183 Q58 -95 56 -28 Q36 -68 24 -76 Q53 -61 14 -183Z','#acedcd'))||
  paint(.78,ink('M-125 -225 C-106 -293 -94 -264 -76 -304 Q-50 -328 -26 -276 L-25 -293 Q-8 -285 -3 -269 Q-7 -300 11 -292 Q19 -286 11 -264 Q36 -231 22 -159 Q8 -209 -8 -202 Q-14 -225 -34 -217 C-36 -251 -61 -265 -88 -250 L-104 -257Z',vv('foamlip'))||
  ink('M-103 -36Q-58 -97 -52 -132 Q-68 -75 -25 -115 Q-44 -68 -63 -61 L-88 -15Z M17 -49Q42 -71 68 -77 Q83 -126 66 -152 Q117 -114 105 -38 L63 -24Z',vv('wash'))||
  pen('M-121 -245Q-94 -312 -73 -297 Q-47 -318 -26 -274 M-29 -280Q-9 -249 -9 -223','#fffbd6',4.5))||fin()
from sheets;
insert into scene
with flecks as (
select i,j,foot,jetx,height1,ew,rk,
   (rnd(i*727+j)-.5)*ew*1.89 off1,
   rnd(i*1337+j+98) rv,rnd(i*155+j+701) rv2,a
from sheets,range(39) q(j)),
lips as (
select *,foot+jetx+off1+19*sin(j+a*8) xx,
  704-height1*(.964+.15*rv2)+off1*off1/ew*.68+13*cos(i+j+a*7) yy from flecks)
select 16,i*41+j,paint(.29+rv*.61,egg(xx,yy,3+rv2*20,6+rv*31,vv('breakglow'))||
 egg(xx,yy-7*rv,1+1.6*rv2,.8+2.5*rv,'#ffffe5')) from lips;

insert into scene
with falls as (
select i,org-401+rnd(i*10+472)*708 xx,age-.13-.37*rnd(i+991) a,rnd(i+73) r1 from breaker,range(121)v(i)
where age between .10 and 1.1)
select 27,i,paint(.68*(1-ease((a-.16)/.36)),grp(tr(xx-233*a,693))||
 ink('M-14 -4Q3 -14 16 5 Q12 4 9 9 Q4 13 1 '||fp(8+a*a*(234+348*r1))||' Q-2 15 -14 -4Z',vv('wash'))||
 egg(-2,1,8+26*r1,9+13*r1,vv('breakglow'))||fin())
from falls where a>0 and a<.52;
insert into scene
with beads as (
select i,org-247+434*(rnd(i+233)-.5) xx,
 age-.127-.317*rnd(i+345) a,rnd(i+92) k
from breaker,range(95) v(i) where age between .08 and 1.78),
air as (select *,xx-(130+215*k)*a x0,680-(407+534*rnd(i+421))*a+1030*a*a y0 from beads where a>0)
select 855,i,paint(.29+.59*k,egg(x0,y0,1+2.7*k,1.6+3.27*k,vv('drop'))||
 case when k>.74 then egg(x0,y0-1,19,18,vv('flare')) else '' end) from air where y0<866;


-- Low sun projects moving contact shadows across the paving.
insert into scene
select 31,wi,
 grp(tr(hx+257,1034)||'matrix(1 0 -1.253 -.126 0 0)')||
 paint(.145,hoop(0,0,191,'#241931',39))||
 paint(.087,hoop(0,0,186,'#261732',61))||
 paint(.087,hoop(0,0,142,'#261732',94))||
 grp(rot(degrees(spin)))||
 paint(.126,pen('M-193 0H193M0 -193V193M-164 -96L164 96M164 -96L-164 96M96 -164L-96 164M96 164L-96 -164','#29132f',4))||fin()||fin()||
 egg(hx+32,1007,201,15,vv('tint')) from wheels;
insert into scene
select 32,0,grp(tr(0,1008)||'matrix(1 0 -1.253 -.126 0 0)'||tr(0,-1008))||
 paint(.214,pen('M560 803L798 562L1223 572L1360 803 M798 562L918 834L560 803 M918 834 L1258 648','#26162e',33))||
 paint(.21,hoop(918,834,63,'#22112f',36))||
 paint(.24,line(918-92*cos(phase),834-92*sin(phase),918+92*cos(phase),834+92*sin(phase),'#28142f',29))||
 egg(844,382,445,258,vv('shade'))||fin()
from clockwork;

-- A distant fishing village gives the cove a human scale.
insert into scene
with houses as (
select i,1848+161*rnd(i+121) ax,hor,drift,3.8+5*rnd(i+94) bw
from clockwork,range(29) r(i)),
place as (
select *,hor-12-.13*(ax-1848)-18*rnd(99+i) ay from houses)
select 2,100+i,paint(.43,grp(tr(ax-drift,ay))||
 rect(0,0,bw,bw*.75,'#fce8b5')||rect(bw*.61,0,bw*.45,bw*.75,'#af7766')||
 ink('M-1 0L'||pt(bw*.47,-bw*.4)||'L'||pt(bw+2,0)||'Z','#b94e34')||
 rect(.71,bw*.29,1.28,bw*.45,'#8e5a56')||fin()) from place;
insert into scene
select 2,310+i,paint(.51,ink('M'||pt(ax-drift,ay)||'q'||pt(-3,-4)||pt(0,-(7+12*rnd(i)))||'q'||pt(4,6)||pt(0,7+12*rnd(i))||'Z','#65434a'))
from (select i,1860+168*rnd(i+635) ax,hor-16-.09*168*rnd(i+635)-17*rnd(i*6+2) ay,drift from range(11)r(i),clockwork);
insert into scene
select 4,1900+i,paint(.38,egg(xx-drift,yy,14*rnd(i*7+22),.56+.61*rnd(i*8+18),'#f2b177'))
from (select i,1621+650*rnd(i+881) xx,hor+2+12*rnd(i+77) yy,drift from range(83)r(i),clockwork);

-- Feather-scale shading along the arm's leading edge and the lower breast.
insert into scene
select 111,0,torso||'<g clip-path="url(#mantle)">'||
 ink(bodyd,vv('undercoat'))||egg(1062,388,113,92,vv('glowwing'))||
 paint(.62,egg(902,499,207,68,vv('shadow')))||fin()||fin() from shape;
insert into scene select 112,-1,torso||'<g clip-path="url(#mantle)">' from shape;
insert into scene select 112,40,'</g></g>';
insert into scene
with down1 as (select i, (i%6)*63+614+27*rnd(i) xx, 406+floor(i/6)*19 yy from range(35)r(i))
select 112,i,
  grp(tr(xx,yy)||rot(-153-.17*(xx-812))||sc(.48+rnd(i+312)*.34,.61))||
  paint(.157,ink('M0 -2Q27 -13 73 -8L66 -2L87 -4Q73 2 61 3 L76 6Q38 11 0 -2Z',vv('hip')))||fin() from down1;
insert into scene
select z1+9,1,
 paint(.78,ink('M'||pt(wx-29*p,wy+2)||'C'||pt(wx-6*p,wy-51)||pt(ex-96*p,ey-16)||pt(ex,ey-15)||
 ' C'||pt(ex+64*p,ey-24)||pt(sx+58*p,by1-60)||pt(sx+58*p,by1-1)||
 ' Q'||pt(sx+61*p,by1+30)||pt(sx+24*p,by1+36)||
 ' Q'||pt(sx-19*p,by1+47)||pt(sx-94*p,by1+3)||
 ' Q'||pt(ex,ey+15)||pt(wx-29*p,wy+2)||'Z',vv('lowerarm'))) from wings;
-- Sun pinpoints skim the fittings as the shooting angle changes.
insert into scene
with gleam as (
 select *, .22+.75*bell((t-start1)/.28)+.17*sin(4*t+ii) lit from clockwork,
 (values(0,1212,537,1.12,22),(1,1355,505,1.76,32),(2,462,612,2.74,53),
 (3,551,798,4.6,31),(4,1222,447,5.15,27),(5,1320,592,3.38,38),
 (6,1031,754,5.59,20),(7,797,569,.12,28)) f(ii,xx,yy,start1,rad))
select 186,ii,paint(lit,egg(xx,yy,rad,rad,vv('spec'))||
 egg(xx,yy,rad*1.8,1.75,vv('spec'))) from gleam;
insert into scene
select 187,0,facepose||
 paint(.68+.24*sin(phase),egg(96+56*co,5.3+14*co,59,19,vv('flare')))||
 paint(.31+.28*sin(phase*2),egg(80,149+pouchy,118,42,vv('flare')))||fin() from bird;


-- A milled bevel on each chainwheel tooth and a glint on the passing
-- valve stems give the rotation an unambiguous reference point.
insert into scene
select 58,1+i,grp(tr(918,834)||rot(degrees(phase)+7.5*i))||
  ink('M58 -4L65 -3L65 3L58 4Z',vv('bronze'))||fin()
from clockwork,range(48) r(i);
insert into scene
select 35,12+wi,grp(tr(hx,hy)||rot(degrees(spin)+123*wi))||
  rect(-4,154,8,7,vv('bronze'))||
  paint(.37+.43*bell((cos(spin+wi*2.15)-.55)*4),egg(0,158,18,12,vv('spec')))||
  pen('M-21 177 A178 178 0 0 1 5 177','#ffe4a6',1.58)||fin() from wheels;
insert into scene
select z1+4,4+j,
 grp(tr(px,py)||rot(degrees(fa))||sc(1.07,1.12))||
 paint(.61,pen('M'||pt(17+7*j,-21+.74*j)||'q-3 -4 2 -7','#ffed91',.87)||
 pen('M'||pt(15+5*j,-8+1.22*j)||'q-3 -5 2 -8','#ffea7e',.87))||fin()
from legs,range(7) r(j);

-- Resolve layers just once, after all depth sorts within each relation.
insert into scene select 990,0,rect(0,0,1920,1080,vv('vign'));
select string_agg(art,'' order by z,seq)||'</svg>' from scene;
