-- COURSER
-- All dimensions are in the camera's 1920 x 1080 gate. Y increases downwards.
-- A muscle is a sheaf of copper wires. The rails are cubic curves in a
-- bone's local frame. q describes transverse position around the muscle.
CREATE MACRO rnd(k_) AS ((hash(CAST(k_ AS BIGINT), 2825711) % 100003)::DOUBLE/100003.0);
CREATE MACRO tau() AS (2*pi());
CREATE MACRO trim01(a_) AS least(1.,greatest(0.,a_));
CREATE MACRO mix(a_,b_,f_) AS (a_+(b_-a_)*(f_));
CREATE MACRO smooth(a_) AS (trim01(a_)*trim01(a_)*(3-2*trim01(a_)));
CREATE MACRO n(a_) AS CAST(round(a_,1) AS DECIMAL(10,1))::VARCHAR;
CREATE MACRO sn(a_) AS CAST(round(a_,4) AS DECIMAL(10,4))::VARCHAR;
CREATE MACRO pt(x_,y_) AS (n(x_)||' '||n(y_)||' ');
CREATE MACRO v(a_,b_) AS sqrt(a_*a_+b_*b_);
CREATE MACRO path(d_,c_) AS ('<path d="'||d_||'" fill="'||c_||'"/>');
CREATE MACRO stroke_path(d_,c_,w_,o_) AS ('<path d="'||d_||'" fill="none" stroke="'||c_||'" stroke-width="'||sn(w_)||'" opacity="'||sn(o_)||'"/>');
CREATE MACRO dot(x_,y_,r_,c_,o_) AS ('<circle cx="'||n(x_)||'" cy="'||n(y_)||'" r="'||n(r_)||'" fill="'||c_||'" opacity="'||sn(o_)||'"/>');
CREATE MACRO glow(x_,y_,rx_,ry_,c_,o_) AS ('<ellipse cx="'||n(x_)||'" cy="'||n(y_)||'" rx="'||n(rx_)||'" ry="'||n(ry_)||'" fill="url(#'||c_||')" opacity="'||sn(o_)||'"/>');
CREATE MACRO tr(x_,y_) AS ('translate('||pt(x_,y_)||')');
CREATE MACRO rot(a_,x_,y_) AS ('rotate('||n(a_)||' '||pt(x_,y_)||')');
CREATE MACRO group_svg(a_,b_) AS ('<g transform="'||a_||'">'||b_||'</g>');
CREATE MACRO mirror(a_,ox_,oy_,s_) AS ('<g transform="'||tr(ox_,oy_)||'scale(1 '||sn(-s_)||')">'||a_||'</g>');
CREATE MACRO ref(id_) AS ('<use xlink:href="#'||id_||'"/>');

CREATE TABLE enamel AS SELECT '
<radialGradient id="core" cx=".48" cy=".44" r=".67"><stop stop-color="#230e13"/><stop offset=".63" stop-color="#411817"/><stop offset=".85" stop-color="#8d341a"/><stop offset="1" stop-color="#ff9f41"/></radialGradient>
<radialGradient id="bronze" cx=".58" cy=".23" r=".77"><stop stop-color="#aa421e"/><stop offset=".38" stop-color="#601c12"/><stop offset=".8" stop-color="#351418"/><stop offset="1" stop-color="#852b18"/></radialGradient>
<radialGradient id="dim" cx=".5" cy=".45" r=".62"><stop stop-color="#1c0e19"/><stop offset=".72" stop-color="#361113"/><stop offset="1" stop-color="#9f3c1c"/></radialGradient>
<linearGradient id="tendon"><stop stop-color="#f89234"/><stop offset=".13" stop-color="#7b2417"/><stop offset=".43" stop-color="#331013"/><stop offset=".7" stop-color="#521914"/><stop offset=".91" stop-color="#ab421c"/><stop offset="1" stop-color="#ed8938"/></linearGradient>
<linearGradient id="hoof"><stop stop-color="#ec853a"/><stop offset=".28" stop-color="#4b1810"/><stop offset=".58" stop-color="#2b1116"/><stop offset=".77" stop-color="#6b2110"/><stop offset="1" stop-color="#fba74d"/></linearGradient>
<radialGradient id="amber"><stop stop-color="#ffe59a"/><stop offset=".13" stop-color="#ffa02b" stop-opacity=".95"/><stop offset=".47" stop-color="#ff560b" stop-opacity=".4"/><stop offset="1" stop-color="#ff3600" stop-opacity="0"/></radialGradient>
<radialGradient id="fire"><stop stop-color="#fffad3"/><stop offset=".11" stop-color="#ffdb7c" stop-opacity=".99"/><stop offset=".31" stop-color="#ff9e32" stop-opacity=".71"/><stop offset=".61" stop-color="#ff6200" stop-opacity=".29"/><stop offset="1" stop-color="#ff4609" stop-opacity="0"/></radialGradient>
<radialGradient id="heat"><stop stop-color="#ffad34" stop-opacity=".89"/><stop offset=".43" stop-color="#ff670f" stop-opacity=".55"/><stop offset="1" stop-color="#ed4400" stop-opacity="0"/></radialGradient>
<radialGradient id="shade"><stop stop-color="#0b0611"/><stop offset=".51" stop-color="#100612" stop-opacity=".69"/><stop offset="1" stop-color="#1b080e" stop-opacity="0"/></radialGradient>
<radialGradient id="coal"><stop stop-color="#09040a"/><stop offset=".74" stop-color="#160910"/><stop offset="1" stop-color="#572411"/></radialGradient>
' AS xml;

CREATE TABLE sheaf(part VARCHAR, z INTEGER, strands INTEGER, skin VARCHAR, fire DOUBLE, a DOUBLE[], b DOUBLE[]);
INSERT INTO sheaf VALUES
-- Back and rib basket
('body',10,67,'core',.95,[-361,-99,-251,-199,-157,-67,65,-119],[-339,30,-247,59,-37,-10,213,-26]),
('body',11,112,'core',.87,[-255,-71,-102,-147,94,-102,212,-84],[-213,38,-91,150,67,145,224,88]),
('body',12,69,'',.88,[-219,-62,-48,-95,104,-18,184,-53],[-137,73,-2,151,106,120,198,102]),
('body',13,47,'',.87,[-218,-115,-121,-69,95,-184,236,-125],[-221,-76,-98,-25,69,-21,254,-65]),
('body',14,22,'',1.08,[-196,17,-76,101,38,117,191,95],[-142,45,-58,117,39,151,207,104]),
('body',15,16,'',.84,[-162,-65,-25,-81,-126,42,78,113],[-22,-66,62,-55,15,90,159,92]),
('body',17,22,'',.9,[-196,-104,-89,-52,27,-102,163,-66],[-169,-84,-101,-35,58,-48,241,1]),
('body',16,23,'',.8,[-204,-119,-120,-70,47,-136,138,-143],[-174,-106,-102,-60,54,-107,163,-135]),
-- Gluteal fold and flank
('body',20,98,'bronze',1.03,[-367,-73,-349,-189,-216,-175,-133,-101],[-367,-20,-314,58,-205,-8,-111,-64]),
('body',21,52,'',1.18,[-384,-63,-368,-164,-272,-196,-160,-112],[-352,-67,-285,-120,-242,-88,-132,-93]),
('body',22,42,'',.95,[-157,-115,-70,-85,-194,-15,-117,72],[-232,-123,-127,-78,-221,-34,-192,61]),
-- Neck crest. The two axes rotate with respect to the withers.
('neck',10,130,'core',1, [103,-102,239,-146,323,-285,492,-282],[209,66,305,57,403,-137,508,-119]),
('neck',11,54,'',1.13,[124,-111,260,-160,341,-291,487,-283],[224,-99,346,-140,378,-256,484,-251]),
('neck',12,30,'',.81,[196,-93,301,-112,331,-250,510,-237],[285,-42,302,-73,421,-217,503,-192]),
('neck',13,41,'',1.04,[198,11,324,1,359,-197,502,-187],[258,27,315,10,444,-133,499,-129]),
('neck',14,24,'',.95,[259,17,373,-49,367,-176,508,-153],[292,15,383,-43,401,-119,513,-128]),
('neck',15,11,'',.85,[254,-120,372,-148,335,-167,421,-181],[270,-67,368,-79,387,-168,462,-146]),
-- Chest, shoulder and scapula
('breast',10,66,'bronze',.88,[132,-113,181,-149,318,-124,327,-35],[135,31,210,188,338,109,327,-35]),
('breast',11,38,'',1.12,[302,-57,350,-43,355,49,260,86],[251,-38,304,-34,317,35,262,78]),
('breast',12,52,'',.98,[56,-113,218,-143,212,-78,308,-27],[73,-70,143,-49,148,87,269,91]),
('breast',13,40,'',1.04,[98,-98,111,-157,275,-156,300,-53],[126,-60,205,-61,225,-41,293,-41]),
('breast',14,36,'',.87,[37,-81,103,-79,144,-1,229,91],[80,-47,96,-6,67,92,219,114]),
-- Head
('head',10,83,'bronze',1.08,[457,-251,511,-320,581,-226,608,-199],[457,-181,499,-68,547,-120,603,-116]),
('head',12,54,'core',1.03,[552,-243,627,-209,622,-168,703,-124],[560,-125,646,-111,631,-64,681,-60]),
('head',13,39,'',1.16,[571,-213,621,-209,655,-150,700,-119],[563,-188,597,-140,651,-136,678,-101]),
('head',14,30,'',.97,[528,-174,575,-158,651,-132,668,-84],[543,-121,611,-117,648,-72,675,-55]),
('head',16,55,'core',1.10,[462,-175,470,-220,509,-205,559,-204],[471,-150,472,-85,557,-92,576,-171]),
('head',17,32,'',1.1,[468,-173,492,-205,531,-174,548,-194],[492,-113,501,-91,544,-126,561,-177]),
('head',18,25,'',1.06,[469,-260,487,-232,461,-236,481,-191],[510,-269,569,-265,558,-211,549,-202]),
('head',19,33,'bronze',1.23,[670,-139,714,-139,725,-87,712,-77],[652,-96,645,-52,700,-31,712,-77]),
('head',20,22,'',.94,[650,-99,667,-77,702,-67,714,-75],[644,-71,663,-46,703,-21,714,-75]),
('ear',10,28,'bronze',1.08,[473,-252,447,-288,454,-297,438,-336],[503,-265,500,-298,466,-319,438,-336]),
('ear2',10,21,'dim',.97,[501,-261,489,-280,506,-318,532,-344],[526,-259,535,-280,524,-312,532,-344]),
-- Forearm, gaskin, shin and suspensory ligaments in their own bone frames
('humerus',10,60,'core',1.0,[-48,-7,-81,17,-46,113,-33,151],[36,-32,94,29,62,107,29,151]),
('humerus',11,35,'',.98,[-43,-38,-40,15,-68,109,-33,152],[16,-27,47,68,-2,119,8,156]),
('radius',10,68,'tendon',1.09,[-32,-4,-64,61,-16,126,-20,181],[31,-4,56,49,25,96,17,177]),
('radius',11,16,'',1.12,[-24,-4,-28,22,-38,67,-13,152],[30,-6,46,64,2,108,-2,161]),
('radius',12,15,'',1.1,[-29,20,-73,42,-33,86,-18,176],[-22,23,-32,69,-13,125,-11,173]),
('thigh',10,112,'bronze',1.09,[-91,-53,-143,53,-115,148,-35,178],[76,-63,101,4,83,106,37,178]),
('thigh',11,62,'',1.08,[-78,-77,-165,-3,-95,129,-53,171],[42,-82,116,31,-31,102,-29,167]),
('thigh',12,46,'',.96,[-16,-74,105,-24,-44,136,-34,166],[84,-72,117,17,60,141,42,156]),
('tibia',10,56,'tendon',1.01,[-38,2,-43,36,-58,150,-22,181],[37,-3,48,69,22,124,21,181]),
('tibia',11,26,'',1.03,[-40,2,-59,58,-42,122,-28,181],[32,-5,7,39,-32,114,-16,164]),
('tibia',12,11,'',.94,[-36,-3,-53,6,-63,100,-27,180],[-35,-5,-39,-7,-36,81,-24,176]),
('cannon',10,32,'tendon',1.05,[-21,0,-7,46,-18,90,-18,134],[19,-1,12,59,15,91,13,136]),
('cannon',11,9,'',.98,[-20,-2,-16,48,-22,93,-18,137],[-12,-1,-8,44,-18,97,-10,133]),
('foot',10,35,'tendon',1.04,[-55,-71,-60,-52,-47,-43,-56,-26],[-20,-72,-26,-54,-15,-33,-8,-27]),
('foot',12,40,'hoof',1.01,[-54,-32,-59,-24,-62,-8,-60,-6],[-11,-36,-6,-30,2,-5,1,-1]);

-- Static lofts. The fibre distribution tightens as the surface turns away.
CREATE MACRO rail(a_,b_,q_,j_) AS pt(mix(a_[j_],b_[j_],q_),mix(a_[j_+1],b_[j_+1],q_));
CREATE MACRO bound(ra_,rb_) AS ('M'||pt(ra_[1],ra_[2])||'C'||pt(ra_[3],ra_[4])||pt(ra_[5],ra_[6])||pt(ra_[7],ra_[8])||'L'||pt(rb_[7],rb_[8])||'C'||pt(rb_[5],rb_[6])||pt(rb_[3],rb_[4])||pt(rb_[1],rb_[2])||'Z');
CREATE MACRO softedge(a_,b_,q_,j_,u_,dy_) AS pt(mix(mix(a_[j_],b_[j_],q_),mix(a_[if(j_=1,3,5)],b_[if(j_=1,3,5)],q_),u_),mix(mix(a_[j_+1],b_[j_+1],q_),mix(a_[if(j_=1,4,6)],b_[if(j_=1,4,6)],q_),u_)+dy_);
CREATE TABLE spun AS
WITH samples AS (
SELECT *, ((hash(part,z)%100000)::BIGINT*733+i) k FROM sheaf,range(strands) idx(i)
), angleq AS (
SELECT *, (i+.85*rnd(k)+.075)/strands AS pos, rnd(k+49121) AS l, rnd(k+11752) AS tex FROM samples
), strands AS (
SELECT *, .49*pos+.255*(1-cos(pi()*pos)) AS q,
   .049*sin(pos*29+z*24)+.1*(rnd(k-61)-.45) AS da, .069*sin(pos*31+z*11)+.13*(rnd(k-119)-.5) AS db,
   abs(2*pos-1) AS edge, exp(-62*pow(pos-.28-.16*sin(z),2.)) AS sheen FROM angleq
), shaded AS (
SELECT *, (fire*(.44+pow(edge,4)*.5+.26*sheen+.07*sin(pos*76+z)+.06*cos(pos*19-z)+.52*l+.15*tex)) intensity,
    'M'||softedge(a,b,q,1, if(part IN ('body','head','breast','neck'),.17*rnd(k+201),0.),CASE WHEN part IN ('tibia','radius') THEN -31*sin(pi()*q)*(.55+.45*l) WHEN part='cannon' THEN -11*sin(pi()*q) ELSE 0 END)||'C'||rail(a,b,q+da,3)||rail(a,b,q+db,5)||softedge(a,b,q,7,if(part IN ('body','head','breast','neck'),.13*rnd(k+232),0.),CASE WHEN part IN ('tibia','radius','cannon','humerus','thigh') THEN 17*sin(pi()*q)*(.41+.59*tex) ELSE 0 END) AS wire
FROM strands
)
SELECT part,z,i,wire,CASE WHEN l<.14 THEN 0 WHEN intensity>1.43 OR l>.988 THEN 6 WHEN intensity>1.28 THEN 5 WHEN intensity>1.13 THEN 4 WHEN intensity>1.01 THEN 3 WHEN intensity>.85 THEN 2 ELSE 1 END band FROM shaded;
CREATE TABLE copper(band INTEGER, paint VARCHAR, size DOUBLE, op DOUBLE);
INSERT INTO copper VALUES(0,'#100619',1.42,.72),(1,'#b23d19',1.02,.61),(2,'#ef5820',1.23,.78),(3,'#ff832f',1.16,.83),(4,'#ffac4c',1.21,.9),(5,'#ffca6f',1.28,.99),(6,'#fff3b0',1.42,.98);
CREATE TABLE fibres AS SELECT part,z,band,string_agg(wire,'' ORDER BY i) d FROM spun GROUP BY part,z,band;
CREATE TABLE plate AS
SELECT part,z,0 AS f,path(bound(a,b),'url(#'||skin||')') AS xml FROM sheaf WHERE skin!=''
UNION ALL SELECT part,z,1,stroke_path(d,'#ff5013',5,.13) FROM fibres WHERE band>3
UNION ALL SELECT part,z,2+band,stroke_path(d,paint,size,op) FROM fibres JOIN copper USING (band)
UNION ALL SELECT part,z,13,'<path d="'||string_agg(wire,'' ORDER BY i)||'" stroke="#fff5c7" fill="none" stroke-width="0.97" stroke-dasharray="2 2 23 96 3 57 11 44" opacity=".65"/>' FROM spun WHERE band>=3 AND i%3=0 GROUP BY part,z;

-- Tendon tracing and the paper-thin edges of the anatomy, laid over the loft.
INSERT INTO plate VALUES
('body',1,0,'<path fill="url(#core)" stroke="#c9521c" stroke-width="4" d="M-364 -61 C-376 -132 -304 -180 -216 -142 C-82 -89 -56 -107 110 -141 C232 -166 331 -58 308 36 Q274 131 175 112 C9 153 -63 105 -156 76 Q-216 27 -270 16 C-329 5 -367 -12 -364 -61Z"/>'),
('body',30,0,stroke_path('M-380 -85 C-360 -142 -302 -169 -219 -143 C-125 -97 -60 -105 41 -128 M-163 70 Q-111 80 -58 106 Q35 146 169 116','#ffb54c',2.3,.9)),
('body',30,1,stroke_path('M-126 80 Q-69 111 -13 117 M-311 -145 Q-270 -159 -208 -135 M-157 -117 Q-131 -104 -92 -106','#fff2a0',1.9,.98)),
('breast',20,1,stroke_path('M286 -90 C331 -59 353 23 311 57 Q332 10 303 -15 M310 61 Q281 93 247 90','#ffa446',2.4,.93)),
('neck',20,1,stroke_path('M284 12 C339 -13 399 -106 455 -120 M222 -151 C293 -188 367 -276 459 -277','#ffba50',1.9,.78)),
('ear',20,0,path('M449 -318 Q490 -287 482 -264 Q463 -284 449 -318','url(#coal)')||stroke_path('M443 -330 Q454 -303 478 -273 M453 -315 C475 -297 477 -291 480 -282','#ffb345',1.8,.92)),
('ear2',20,0,stroke_path('M519 -270 Q524 -290 530 -335','#ffbd60',2,.96)),
('head',1,0,path('M466 -259 Q516 -309 573 -234 Q614 -199 646 -166 L706 -120 Q736 -77 695 -52 Q667 -48 635 -88 Q600 -113 549 -112 Q466 -79 456 -187Z','url(#core)')),
('head',25,0,stroke_path('M462 -162 C475 -103 522 -96 547 -115 Q596 -123 635 -90 M550 -240 C614 -217 638 -154 699 -131','#ffae4a',2.2,.92)),
('head',26,1,stroke_path('M532 -202 Q553 -229 580 -215 C596 -211 604 -195 612 -185 M541 -182 Q558 -155 594 -182 M480 -207 C494 -245 532 -245 551 -222 M554 -207 Q534 -177 525 -158 M541 -147 Q560 -142 585 -160 M582 -154 Q630 -138 658 -114','#a94014',4,.94)),
('head',27,1,group_svg('translate(569 -205)scale(.72)translate(-569 205)',glow(568,-205,32,23,'coal',.78)||path('M543 -200 Q560 -228 583 -212 Q584 -193 566 -194 Q552 -195 543 -200','#200b0b')||
 stroke_path('M530 -205 Q562 -233 585 -211 M547 -201 Q573 -186 587 -205 M549 -214 Q568 -232 593 -209 M550 -189 Q567 -180 588 -193','#ff9d37',1.58,.9)||
 stroke_path('M545 -203 Q563 -219 581 -209 Q585 -195 565 -195 Q555 -195 545 -202','#f98532',2,.96)||
 dot(569,-205,10,'#f18825',.94)||dot(569,-205,8,'#341213',1)||path('M560 -205 Q572 -211 578 -205 Q573 -199 560 -205','#0c060d')||
 dot(572,-209,3.5,'#fff5c5',1)||dot(566,-206,1.4,'#fff2a4',.89)||stroke_path('M547 -201 Q557 -212 575 -213 M589 -202 Q624 -165 646 -153','#ffdf82',1.8,.92))),
('head',28,1,stroke_path('M680 -126 Q640 -111 665 -86 Q671 -78 680 -81 M677 -121 C698 -130 712 -101 695 -89 M642 -95 Q660 -93 665 -75','#ffb546',2.05,.82)||
 path('M670 -108 C684 -130 707 -106 693 -93 C688 -87 668 -92 673 -81 C665 -83 664 -100 670 -108','url(#coal)')||
 stroke_path('M672 -82 C666 -88 666 -101 672 -109 Q682 -121 693 -109 M685 -91 Q706 -97 692 -111 M693 -112 Q683 -123 673 -114','#ffdc7a',1.75,.99)||
 stroke_path('M655 -78 Q686 -52 712 -73 Q704 -59 693 -58 Q673 -55 655 -78','#190613',3.4,1)||
 stroke_path('M651 -77 Q681 -48 701 -61 M676 -64 Q695 -58 711 -72 M698 -125 Q717 -105 716 -89 M643 -72 Q661 -49 686 -50','#ffcf67',1.68,.92)),
('foot',11,0,path('M-55 -35 Q-35 -40 -11 -36 Q-8 -24 1 -1 Q-40 5 -61 -5 L-55 -35','url(#hoof)')),
('foot',17,0,stroke_path('M-55 -29 Q-28 -39 -11 -33 M-54 -25 Q-28 -32 -10 -29 M-6 -23 L0 -2 Q-28 1 -59 -5 M-52 -49 L-53 -34','#ffbf5f',2,.98)||
 stroke_path('M-6 -23 L-1 -3 M-4 -1 Q-27 2 -51 -4 M-36 -31 Q-24 -35 -12 -32','#fff0a6',1.45,.97)),
('cannon',14,0,stroke_path('M15 1 C9 51 9 87 11 125 M-17 31 Q-13 52 -18 108','#ffcd71',1.3,.92)),
('radius',20,0,stroke_path('M-23 174 Q-14 144 -34 99 M41 16 Q52 63 20 128 M17 157 Q20 176 12 188','#ffbf54',1.86,.93)),
('tibia',20,0,stroke_path('M-48 7 Q-50 159 -25 177 M38 37 Q14 105 18 164','#ffcd71',1.68,.9));
CREATE TABLE art AS SELECT part,string_agg(xml,'' ORDER BY z,f,xml) glyph FROM plate GROUP BY part;


-- Right lead, four independent contacts. Multiplicative lengthening and
-- acceleration have analytic antiderivatives, so there is one ground speed.
CREATE MACRO sigmoid(k_) AS (1/(1+exp(-k_)));
CREATE MACRO soft(k_) AS (ln(1+exp(k_)));
CREATE MACRO turn(sec_) AS (.348+1.030*sec_+.30*.195*soft((sec_-3.02)/.195));
CREATE MACRO sprint(u_) AS sigmoid((u_-3.430)/.22);
CREATE MACRO run(u_) AS (1770*u_+440*.22*soft((u_-3.430)/.22));
CREATE TABLE limb(id VARCHAR, fore BOOLEAN, nearx BOOLEAN, strike DOUBLE, bias DOUBLE);
INSERT INTO limb VALUES ('rf',true,false,.303,-52),('lf',true,true,.467,21),('rh',false,false,0,-36),('lh',false,true,.152,17);
-- Normalized cycle after each contact. Downstage projected toe, subsequent
-- change at top speed, clearance, toe pitch, second joint, knee/hock flexion.
CREATE TABLE pace(fore BOOLEAN, u DOUBLE, x DOUBLE, dx DOUBLE, h DOUBLE, dh DOUBLE, tilt DOUBLE, sx DOUBLE, sy DOUBLE, bend DOUBLE);
INSERT INTO pace VALUES
(true,0,445,35,0,0,0,256,107,8),
(true,.08,303.4,-.2,0,0,0,219,108,4),
(true,.16,161.8,-35.4,0,0,0,176,79,0),
(true,.20,91,-53,0,0,13,164,62,2),
(true,.27,-6,-66,52,13,55,145,44,45),
(true,.36,-26,-42,135,14,91,149,44,90),
(true,.46,43,-18,195,3,105,174,72,129),
(true,.55,120,1,199,8,97,201,87,145),
(true,.64,206,23,174,10,70,234,108,143),
(true,.71,329,36,149,26,35,263,112,135),
(true,.78,493,50,156,46,-2,286,109,112),
(true,.85,564,59,143,40,-27,294,106,65),
(true,.9,569,63,107,37,-24,293,107,31),
(true,.96,514,52,38,11,-11,277,109,10),
(true,1,445,35,0,0,0,256,107,8),
(false,0,-12,36,0,0,0,-140,67,46),
(false,.08,-153.6,.8,0,0,0,-167,90,73),
(false,.16,-295.2,-34.4,0,0,0,-231,123,74),
(false,.2,-366,-52,0,0,18,-268,128,56),
(false,.30,-530,-92,71,28,70,-314,127,34),
(false,.399,-622,-86,122,31,101,-335,115,20),
(false,.485,-613,-74,163,38,115,-315,112,54),
(false,.58,-510,-45,185,31,118,-257,118,93),
(false,.68,-346,-19,161,23,97,-182,94,111),
(false,.77,-170,11,138,19,54,-132,66,121),
(false,.86,-23,31,91,15,22,-118,48,95),
(false,.931,43,51,41,6,-6,-120,49,53),
(false,.967,36,48,14,3,-5,-130,58,47),
(false,1,-12,36,0,0,0,-140,67,46);
CREATE TABLE curves AS
WITH extended AS (
 SELECT * FROM pace
 UNION ALL SELECT fore,u-1,x,dx,h,dh,tilt,sx,sy,bend FROM pace WHERE u>.95 AND u<1
 UNION ALL SELECT fore,u+1,x,dx,h,dh,tilt,sx,sy,bend FROM pace WHERE u=.08
), spans AS (
SELECT *, lead(u) OVER wf AS hi,lag(u) OVER wf AS lo,lead(u,2) OVER wf AS hhi FROM extended WINDOW wf AS (PARTITION BY fore ORDER BY u)
), axes AS (SELECT fore,u,hi,lo,hhi,f,d FROM spans UNPIVOT (d FOR f IN (x,dx,h,dh,tilt,sx,sy,bend))),
segments AS (
SELECT *,lag(d) OVER wf dm,lead(d) OVER wf dd,lead(d,2) OVER wf dp FROM axes WINDOW wf AS (PARTITION BY fore,f ORDER BY u)
)
SELECT fore,u,hi,f,d,dd,(dd-dm)*(hi-u)/(hi-lo) m0,(dp-d)*(hi-u)/(hhi-u) m1 FROM segments WHERE u>=0 AND u<1;
CREATE MACRO hermite(q_,d0_,d1_,m0_,m1_) AS (d0_+q_*(m0_+q_*(3*(d1_-d0_)-2*m0_-m1_+q_*(2*(d0_-d1_)+m0_+m1_))));
CREATE MACRO fx(x_,y_,co_,si_) AS (x_*co_-y_*si_);
CREATE MACRO fy(x_,y_,co_,si_) AS (x_*si_+y_*co_);
CREATE MACRO alignbone(x0_,y0_,x1_,y1_,d_,s_) AS ('matrix('||
sn((y1_-y0_)/v(x1_-x0_,y1_-y0_)*s_)||' '||sn((x0_-x1_)/v(x1_-x0_,y1_-y0_)*s_)||' '||sn((x1_-x0_)/d_)||' '||sn((y1_-y0_)/d_)||' '||pt(x0_,y0_)||')');
CREATE MACRO tracejoint(x_,y_,a_,b_) AS group_svg(tr(x_,y_)||'scale('||sn(a_/21.)||' '||sn(b_/22.)||')','<path d="M-18 -18Q-7 -30 17 -17 Q28 -4 15 19 Q-3 26 -19 15 Q-26 1 -18 -18Z" fill="url(#tendon)"/>'||
stroke_path('M-17 -18Q-8 -28 15 -18 M-17 -17Q-28 -3 -17 16 M-17 -3 Q-4 -18 15 -16 Q24 0 16 11 M-12 -14 Q19 -11 9 17 M-12 -5 Q7 -4 7 17 M-14 3 Q5 19 16 -5 M-11 1 Q-3 -6 11 -2','#ff9431',1.55,.9)||
stroke_path('M-19 -14 Q-25 -2 -17 9 M15 -15 Q23 -3 17 6 M-8 -9 Q5 -14 13 -10','#ffec95',1.66,.97));


-- Bundles in the slipstream. Each lock has a shared wave plus individual
-- fibrils, and a projected depth which changes as that lock rolls.
CREATE TABLE filament AS
WITH knots AS (
 SELECT *,i//18 AS tuft,if(kind='tail',4390,9230)+i AS k,if(kind='tail',69715,53909)+i//18 AS key FROM (VALUES ('tail',288),('mane',252)) g(kind,cnt),range(cnt) f(i)
), roots AS (
 SELECT *,kind='tail' AS tail, if(kind='tail',rnd(key),(tuft+.124+rnd(k)*.84)/(cnt/18)) AS origin,
 rnd(key+38) AS curl,rnd(key+34) AS reach, rnd(k+84431) AS l,rnd(k+435) AS twist,rnd(k+11111) AS depth,
 rnd(key+77)*tau() AS phi, rnd(k+8590)*tau() AS phi2 FROM knots
)
SELECT *,
 if(tail,-336-18*twist,206+286*origin) AS x0,if(tail,-115+34*origin+14*(twist-.5),-135-147*(origin+.125*sin(pi()*origin))+17*(twist-.35)) AS y0,
 if(tail,292+109*reach+90*depth, (164+126*origin)*(.62+.46*reach+.40*depth)) AS extent,
 if(tail,1.4,1.) AS size FROM roots;


-- Night in the mountain pass. The ridge courses are generated in world space.
CREATE TABLE nocturne AS SELECT '
<linearGradient id="night" x1="0" x2="0" y1="0" y2="1">
<stop stop-color="#020814"/><stop offset=".36" stop-color="#092033"/><stop offset=".64" stop-color="#24465b"/><stop offset=".87" stop-color="#507895"/><stop offset="1" stop-color="#90b3c6"/></linearGradient>
<radialGradient id="luna">
<stop stop-color="#f7ffff"/><stop offset=".13" stop-color="#d3faff" stop-opacity=".8"/><stop offset=".36" stop-color="#8ed6eb" stop-opacity=".41"/><stop offset="1" stop-color="#3e8cab" stop-opacity="0"/></radialGradient>
<radialGradient id="seasmoke">
<stop stop-color="#b0eefd" stop-opacity=".65"/><stop offset=".37" stop-color="#699eb4" stop-opacity=".46"/><stop offset="1" stop-color="#629bb9" stop-opacity="0"/></radialGradient>
<radialGradient id="mist">
<stop stop-color="#8ebacb" stop-opacity=".83"/><stop offset=".53" stop-color="#4b819f" stop-opacity=".57"/><stop offset="1" stop-color="#355b76" stop-opacity="0"/></radialGradient>
<radialGradient id="cloud">
<stop stop-color="#102537" stop-opacity=".72"/><stop offset=".6" stop-color="#07192a" stop-opacity=".51"/><stop offset="1" stop-color="#061528" stop-opacity="0"/></radialGradient>
<linearGradient id="mount1" x1="0" x2="0" y1="0" y2="1">
<stop stop-color="#28475f"/><stop offset=".47" stop-color="#25435b"/><stop offset="1" stop-color="#4f768e"/></linearGradient>
<linearGradient id="mount2" x1="0" x2="0" y1="0" y2="1">
<stop stop-color="#0f233b"/><stop offset=".47" stop-color="#182f45"/><stop offset="1" stop-color="#284761"/></linearGradient>
<linearGradient id="mount3" x1="0" x2="0" y1="0" y2="1">
<stop stop-color="#0b1c2b"/><stop offset=".52" stop-color="#091b2c"/><stop offset="1" stop-color="#1b374b"/></linearGradient>
<linearGradient id="pool" x1="0" x2="0" y1="0" y2="1">
<stop stop-color="#15334b"/><stop offset=".085" stop-color="#38566c"/><stop offset=".2" stop-color="#203747"/><stop offset=".35" stop-color="#0c1c2b"/><stop offset=".52" stop-color="#07111d"/><stop offset=".72" stop-color="#0b1824"/><stop offset="1" stop-color="#040912"/></linearGradient>
<linearGradient id="silver">
<stop stop-color="#acdaec" stop-opacity="0"/><stop offset=".26" stop-color="#6b9ebe" stop-opacity=".7"/><stop offset=".4" stop-color="#c3edf1"/><stop offset=".71" stop-color="#82bccf" stop-opacity=".52"/><stop offset="1" stop-color="#346381" stop-opacity="0"/></linearGradient>
<linearGradient id="sparkref">
<stop stop-color="#da4205" stop-opacity="0"/><stop offset=".47" stop-color="#f6731d"/><stop offset=".61" stop-color="#ffdc7a"/><stop offset="1" stop-color="#f1611a" stop-opacity="0"/></linearGradient>
<radialGradient id="edges" cx=".50" cy=".46" r=".74">
<stop offset=".41" stop-color="#000310" stop-opacity="0"/><stop offset=".8" stop-color="#010617" stop-opacity=".2"/><stop offset="1" stop-color="#000309" stop-opacity=".64"/></radialGradient>
' AS xml;

CREATE MACRO terrain(x_,pitch_,k_) AS mix(rnd(floor(x_/pitch_)+k_),rnd(floor(x_/pitch_)+k_+1),smooth((x_/pitch_)%1));
CREATE TABLE bluffs AS
WITH field AS (
 SELECT lay,sp,xx AS x,lay*1101459 AS key FROM (VALUES (1,.027),(2,.052),(3,.112)) r(lay,sp),range(0,4001,3) t(xx)
), elevation AS (
 SELECT *,
 CASE lay WHEN 1 THEN 413+46*sin(x/168.+4)+21*cos(x/101.+1.2)+38*cos(x/395.+4.2) WHEN 2 THEN 507+66*sin(x/223.+.4)-38*cos(x/154.+1.2)+41*sin(x/481.+3.5)
 ELSE 620+37*sin(x/146.+1.3)-37*cos(x/264.+.4) END AS foot,
 terrain(x,151.,key) AS big,terrain(x,49.,key+12345) AS mid,terrain(x,12.,key+9876) AS fine, rnd(key+17053+x) AS chip
 FROM field
), carved AS (
 SELECT *,foot+(1.21-.19*lay)*(99*(big-.55)+43*(mid-.53)+19*(fine-.48)+6*(chip-.5))+if(lay=3,7*chip,0.) AS y FROM elevation
)
SELECT lay,sp,x,y,chip,key+x AS k,lead(y,3) OVER wl AS to_y,lead(y) OVER wl AS nn, lag(y,7) OVER wl AS from_y FROM carved WINDOW wl AS (PARTITION BY lay ORDER BY x);
CREATE TABLE ranges AS
WITH outline AS (
 SELECT lay,sp,path('M0 770L'||string_agg(pt(x,y),'' ORDER BY x)||'L4000 770Z','url(#mount'||lay||')') AS face FROM bluffs GROUP BY lay,sp
), facets AS (
 SELECT lay, string_agg(path('M'||pt(x,y)||'l'||pt(9,to_y-y)||pt(22+41*chip,(lay=1)::INT*43*chip+19)||pt(8+69*rnd(k+87321),31+59*chip)||'Z',if(to_y>from_y,'#a1c4d1','#07152a')),'' ORDER BY x) AS facets FROM bluffs WHERE lay<3 AND x%9=0 GROUP BY lay
), frost AS (
 SELECT lay, string_agg(stroke_path('M'||pt(x,y+2)||'l'||pt(3,nn-y)||pt(10*rnd(k-12834),8*chip)||pt(16*chip,35*rnd(k+2340)),'#80a1b3',1.9,.15+.28*rnd(k+580)),'' ORDER BY x) AS silver FROM bluffs WHERE lay=1 AND to_y>from_y AND chip>.19 GROUP BY lay
), pine AS (
 SELECT lay,string_agg(path('M'||pt(x-4,y+6)||'l'||pt(4,-10-chip*13)||pt(4,10+chip*13)||'Z','#0d1f2c'),'' ORDER BY x) AS conifers FROM bluffs WHERE lay=3 GROUP BY lay
)
SELECT lay,sp,face||'<g opacity="'||if(lay=1,'.072','.039')||'">'||coalesce(facets,'')||'</g>'||coalesce(silver,'')||coalesce(conifers,'') AS xml
FROM outline LEFT JOIN facets USING(lay) LEFT JOIN frost USING(lay) LEFT JOIN pine USING(lay);

CREATE TABLE specks AS
WITH sky AS (
 SELECT i,2220*rnd(i+2515) AS x,540*rnd(i+55145) AS y,pow(rnd(i+62462),9) AS l FROM range(690) s(i)
) SELECT string_agg(dot(x,y,.43+1.41*l,'#b5daea',.14+.54*l)||if(l>.62,glow(x,y,5,5,'luna',.3*l),''),'' ORDER BY i) AS xml FROM sky;
CREATE TABLE banks AS
WITH clusters AS (
 SELECT ch,par,201*ch+par AS k,2450*rnd(ch+335) AS x,61+422*rnd(ch+95234) AS y FROM range(26) c(ch),range(21) j(par)
), puffs AS (
 SELECT *,x+(rnd(k+11113)-.5)*288 AS xx,y+36*(rnd(k+18627)-.5) AS yy,rnd(k+71098) AS l,rnd(k+42180) AS op FROM clusters
)
SELECT string_agg(glow(xx,yy,37+204*l,2+37*op,if(ch%4=0,'mist','cloud'),.123+.139*l),'' ORDER BY ch,par) AS xml FROM puffs;
CREATE TABLE fog AS
SELECT a, string_agg(glow(2310*rnd(i+2199*a),429+86*a+118*rnd(i+88883*a),126+351*rnd(i+1217*a),9+62*rnd(i+5131*a),if(i%5=0,'seasmoke','mist'),.06+.21*rnd(i+322*a)),'' ORDER BY i) AS xml
FROM range(1,4) g(a),range(48) m(i) GROUP BY a;


CREATE MACRO distant(s_) AS replace(replace(replace(replace(replace(replace(s_,
'#fff3b0','#ffc165'),'#ffca6f','#d78939'),'#ffac4c','#b6582a'),'#ff832f','#95351f'),'#ef5820','#7f2919'),'#ffda78','#ffc578');
CREATE MACRO lightpin(x_,y_,r_,a_) AS (
 glow(x_,y_,3.7*r_,3.3*r_,'heat',a_*.59)||glow(x_,y_,r_,r_*.8,'fire',a_)||
 glow(x_,y_,r_*1.9,2.6,'fire',a_*.65)||dot(x_,y_,1.52,'#fff9c6',a_));
CREATE MACRO cubic(r_,s_,j_) AS
 (r_[j_]*pow(1-s_,3)+3*r_[j_+2]*s_*pow(1-s_,2)+3*r_[j_+4]*s_*s_*(1-s_)+r_[j_+6]*pow(s_,3));
CREATE TABLE dust AS
SELECT part,z,a,b, (hash(part,z)%80001)::INT*200+j AS seed FROM sheaf,range((strands*.39)::INT) d(j)
WHERE part IN ('body','neck','head','breast') AND (part!='body' OR z<20);
CREATE TABLE moon AS
SELECT '<radialGradient id="ivory"><stop stop-color="#d4f7fc"/><stop offset=".87" stop-color="#c6eced"/><stop offset="1" stop-color="#a5cacc"/></radialGradient>
 <clipPath id="disc"><circle cx="0" cy="0" r="53"/></clipPath>' AS defs,
 '<g opacity=".72">'||dot(0,0,53,'url(#ivory)',.88)||
 '<g clip-path="url(#disc)">'||string_agg(dot(101*(rnd(i+921)-.5),102*(rnd(i+651)-.5),1.2+8*pow(rnd(i+811),4),'#4783a3',.065*rnd(i+26)),'' ORDER BY i)||
 '</g></g>' AS xml FROM range(149) s(i);

-- FRAME
CREATE OR REPLACE TEMP TABLE motion AS
WITH timebase AS (SELECT t,w,h,turn(t) AS u FROM shot),
clockface AS (SELECT *,tau()*u AS phase,sprint(u) AS gain,run(u) AS drift FROM timebase),
rig AS (
SELECT *,953+24*sin(t*1.8-.9)+29*gain AS cx,445+23*cos(phase-2.18)+11*cos(2*phase-1.87)-6*gain AS cy,
    -(.059+.016*gain)*cos(phase-.95) AS pitch,
    4.1*sin(phase-1.1)+.5+4.6*gain AS flex, -2+4.1*sin(phase-.2)-2*gain AS nod,
    exp(-pow((t-3.16)/.148,2.)) AS pulse FROM clockface
)
SELECT *,cos(pitch) AS co,sin(pitch) AS si,
 tr(cx,cy)||rot(degrees(pitch),0,0) AS basepose,rot(flex,165,-88) AS neckpose,rot(nod,495,-221)||'translate(490 -214)scale(1.081)translate(-490 214)' AS headpose FROM rig;
CREATE OR REPLACE TEMP TABLE limbs AS
WITH starts AS (
SELECT l.*,m.u-strike-floor(m.u-strike) AS p FROM motion m,limb l
), picked AS (
SELECT id,p,f, hermite((p-u)/(hi-u),d,dd,m0,m1) AS value FROM starts JOIN curves USING(fore) WHERE p>=u AND p<hi
), keys AS (
SELECT * FROM picked PIVOT (first(value) FOR f IN ('x','dx','h','dh','tilt','sx','sy','bend') GROUP BY id,p)
), pad AS (
SELECT l.*,k.p, k.h AS altitude, k.dh,k.x,k.dx,tilt,sx,sy,bend,
 m.u,m.gain,m.drift,m.cx,m.cy,m.co,m.si,m.u-p AS laststep,
 862+if(nearx,7.,-6.) AS ground, 1-if(p<.2,.19*sin(p*5*pi()),0.) AS press
 FROM keys k JOIN limb l USING(id) CROSS JOIN motion m
), joints AS (
SELECT *,cx+bias+CASE WHEN p<.2 THEN (if(fore,445,-12)+if(fore,35,36)*sprint(laststep)+run(laststep)-drift)
 ELSE x+dx*gain + (run(laststep)-run(laststep+.2)+354+88*sprint(laststep+.2)+if(fore,35,36)*(sprint(laststep)-sprint(laststep+.2)))*smooth((.31-p)/.11) END AS toe_x,
 ground-greatest(0.,altitude+dh*gain) AS toe_y,
 cx+fx(if(fore,269.,-262.),if(fore,-9.,-26.),co,si)+.32*bias AS hip_x,cy+fy(if(fore,269.,-262.),if(fore,-9.,-26.),co,si) AS hip_y,
 cx+fx(sx,sy,co,si)+.58*bias AS root_x,cy+fy(sx,sy,co,si) AS root_y
 FROM pad
), ankle AS (
SELECT *,toe_x+fx(-37,-69*press,cos(radians(tilt)),sin(radians(tilt))) AS ax,toe_y+fy(-37,-69*press,cos(radians(tilt)),sin(radians(tilt))) AS ay FROM joints
), chords AS (
SELECT *,v(ax-root_x,ay-root_y) AS dist,if(fore,1.,-1.)*bend AS bow FROM ankle
), offsetband AS (
SELECT *, least(1.45,.5+6375./(dist*dist)) AS jointq FROM chords
)
SELECT *,mix(root_x,ax,jointq)+bow*(ay-root_y)/dist AS kx, mix(root_y,ay,jointq)-bow*(ax-root_x)/dist AS ky FROM offsetband;


-- Re-loft the near hindquarter in trunk space. The broad muscle drapes from
-- the sacrum to the moving stifle, continuously changing volume in profile.
CREATE OR REPLACE TEMP TABLE haunch AS
WITH ends AS (
SELECT basepose,sx+10 AS x,sy AS y FROM limbs CROSS JOIN motion WHERE id='lh'
), samples AS (
 SELECT *,i/155. AS pos, rnd(i+449) AS l,sin(i*.138) AS streak FROM ends,range(156) g(i)
), warp AS (
 SELECT *, .19*pos+.405*(1-cos(pos*pi())) AS q, sin(pos*pi()) AS arch, .5+sin(pos*pi()*4+1) AS fold FROM samples
), wires AS (
 SELECT i,
 'M'||pt(-247+78*q+9*streak,-142+38*q-11*arch+11*(l-.5))||
 'C'||pt(-353+228*q-40*arch,-169+108*q-91*arch+24*(l-.5))||pt(-403+264*q+70*arch+7*fold,-96+56*q-23*arch)||
 pt(-378+228*q+6*fold+10*(l-.5),-8-2*q-19*arch+5*streak)||
 'S'||pt(x-75+151*q+11*streak,y+8+11*arch)||pt(x-44+88*q,y+8+23*arch+14*(l-.5)) AS wire,
 CASE WHEN l<.13 THEN 0 ELSE least(6,greatest(1,round(1.35+3.4*l+2.7*pow(abs(2*q-1),9)+.73*streak+.34*fold-1.59*arch)::INTEGER)) END AS band FROM warp
), streaks AS (
 SELECT band,string_agg(wire,'' ORDER BY i) AS d FROM wires GROUP BY band
)
SELECT group_svg(basepose,
 path('M-250 -145 C-347 -175 -400 -94 -371 -5 C-352 41 '||pt(x-66,y+17)||pt(x-8,y+25)||' Q'||pt(x+65,y+27)||'-150 -12 Q-150 -154 -250 -145','url(#bronze)')||
 (SELECT string_agg(stroke_path(d,paint,size,op),'' ORDER BY band) FROM streaks JOIN copper USING (band))||
 stroke_path('M-370 1 C-363 26 '||pt(x-83,y+4)||pt(x-43,y+8)||' M-353 -83 C-399 43 '||pt(x-64,y-11)||pt(x-24,y+18),'#ffce65',1.8,.82)||
 stroke_path('M-270 -141 C-153 -153 -197 -61 -211 -37 Q-222 -3 '||pt(x+21,y-4)||' M-351 -88 C-319 -199 -178 -120 -233 -56','#ffa639',2.02,.94)
 ) AS xml FROM ends;

-- Thin tendons pass in front of the joints, following both adjacent bones.
CREATE OR REPLACE TEMP TABLE tendon AS
WITH links AS (
 SELECT id,0 AS j,hip_x AS px,hip_y AS py,root_x AS bx,root_y AS byy,kx AS nx,ky AS ny,if(fore,39,45) AS w FROM limbs
 UNION ALL SELECT id,1,root_x,root_y,kx,ky,ax,ay,if(fore,20,22) FROM limbs
 UNION ALL SELECT id,2,kx,ky,ax,ay,toe_x,toe_y,17 FROM limbs
), dirs AS (
 SELECT *, (bx-px)/v(bx-px,byy-py) AS ux,(byy-py)/v(bx-px,byy-py) AS uy,(nx-bx)/v(nx-bx,ny-byy) AS vx,(ny-byy)/v(nx-bx,ny-byy) AS vy FROM links
), fibers AS (
 SELECT *,rnd(777*j+202*i) AS r,cos(pi()*i/23.) AS q FROM dirs,range(24) r(i)
), wires AS (
 SELECT *, 'M'||pt(bx+w*(q*.90*uy-(1.12+1.65*r)*ux),byy+w*(-q*.9*ux-(1.12+1.65*r)*uy))||
 'Q'||pt(bx+w*(q*.65*(uy+vy)+.25*r),byy+w*(-q*.65*(ux+vx)-.23*r))||
 pt(bx+w*(q*.85*vy+(1.17+1.48*r)*vx),byy+w*(-q*.85*vx+(1.17+1.48*r)*vy)) AS wire FROM fibers
)
SELECT id, string_agg(stroke_path(wire,if(r>.79,'#ffda78',if(r>.38,'#ff9138','#d03e10')),1.02+.69*r,.32+.45*r),'' ORDER BY j,i) AS jointlight FROM wires GROUP BY id;

CREATE OR REPLACE TEMP TABLE stage AS
WITH legs AS (
 SELECT id,if(nearx,if(fore,540,480),if(fore,75,50)) AS z,
 CASE WHEN fore THEN group_svg(alignbone(hip_x,hip_y,root_x,root_y,157.,1.),(SELECT glyph FROM art WHERE part='humerus')) WHEN nearx THEN (SELECT xml FROM haunch) ELSE group_svg(alignbone(mix(hip_x,root_x,.37),mix(hip_y,root_y,.37),root_x,root_y,174.,.61),(SELECT glyph FROM art WHERE part='thigh')) END AS topbone,
 group_svg(alignbone(root_x,root_y,kx,ky,181.,1.),(SELECT glyph FROM art WHERE part=CASE WHEN fore THEN 'radius' ELSE 'tibia' END)) AS longbone,
 group_svg(alignbone(kx,ky,ax,ay,135.,if(fore,1.,.97)),(SELECT glyph FROM art WHERE part='cannon')) AS shin,
 group_svg(tr(toe_x,toe_y)||rot(tilt,0,0)||'scale(1 '||sn(press)||')',(SELECT glyph FROM art WHERE part='foot')) AS shoe,
 tracejoint(kx,ky,if(fore,21,24),if(fore,25,28)) AS knee,
 tracejoint(ax,ay,20,18) AS fetlock,tracejoint(root_x,root_y,if(fore,36,38),37) AS knuckle,nearx, jointlight
 FROM limbs JOIN tendon USING(id)
), skeleton AS (
SELECT z,id, if(nearx,whole,'<g opacity=".812">'||distant(whole)||'</g>') AS xml FROM (SELECT *,shoe||fetlock||shin||knee||knuckle||longbone||topbone||jointlight AS whole FROM legs)
UNION ALL
SELECT CASE part WHEN 'body' THEN 100 WHEN 'neck' THEN 200 WHEN 'breast' THEN 565 WHEN 'head' THEN 390 WHEN 'ear2' THEN 305 WHEN 'ear' THEN 450 END,part,
 group_svg(basepose || CASE part WHEN 'neck' THEN neckpose WHEN 'head' THEN neckpose||headpose WHEN 'ear' THEN neckpose||headpose||rot(5*cos(phase+.4),493,-268) WHEN 'ear2' THEN neckpose||headpose||rot(-6+6*cos(phase-1.12),511,-263) WHEN 'breast' THEN rot(5*cos(phase-1.89),136,-115) ELSE '' END,glyph)
 FROM motion,art WHERE part IN ('body','neck','breast','head','ear','ear2')
)
SELECT * FROM skeleton;



-- A superficial sheet ties the shoulder to the changing elbow angle.
INSERT INTO stage
WITH anchors AS (
 SELECT basepose,sx+12 AS ex,sy AS ey,p FROM limbs CROSS JOIN motion WHERE id='lf'
), gliss AS (
 SELECT *,rnd(i+775) AS stain,i/42. AS q FROM anchors,range(43) j(i)
)
SELECT 571,'sweep',group_svg(basepose,
 string_agg(stroke_path('M'||pt(82+137*q,-120+75*q+10*stain)||
 'C'||pt(166+127*q,-90+59*q)||pt(ex-57+141*q,ey-32-31*stain)||pt(ex-35+70*q,ey+22*stain),if(stain>.79,'#ffc36a',if(stain>.39,'#ea5c17','#561b12')),1.3,.57+.19*stain),'' ORDER BY i))
FROM gliss GROUP BY basepose;

CREATE OR REPLACE TEMP TABLE stream AS
WITH sequence AS (
SELECT *,j/20. AS s, j*extent*(1+.085*gain)/20 AS len FROM filament,motion,range(21) m(j)
), wind AS (
SELECT *,phase*.82-len*.017+phi*.7 AS a, .027*len-phase*1.14-phi AS b,
 phase*1.49-len*.043+phi2 AS c, 1-exp(-s*9) AS rise,
 exp(-pow((t-if(tail,3.25,2.93+.117*(1-origin))-len*.00122)/.139,2)) AS wave,
 sin(phase*.88-.014*len+.3) AS toss FROM sequence
), flow AS (
SELECT *,x0-len*(.66+.34*s)+rise*(size*7.5*sin(a)+size*5*sin(c)+5*twist) AS px,
 y0+CASE WHEN tail THEN
   -(21+26*curl)*rise+ (131+134*(origin-.5)+54*(twist-.4))*s+23*sin(pi()*s)
   +rise*((23+11*curl)*sin(a)+15*sin(b)+7*sin(c)+36*toss+8*sin(c*1.73-s*5)+27*(depth-.5))
 ELSE -(18+35*origin+14*curl)*rise+(49+44*reach+25*(twist-.5))*s*s+
   rise*((12+9*curl)*sin(a)+10*sin(b)+6*sin(c)+15*toss+12*(depth-.5))
 END AS py,
   l+.19*cos(a+.2)+.088*sin(b)+.067*cos(c)+.078*depth-.20*s+.86*wave AS power FROM wind
), interp AS (
SELECT *,round((j-3)/5.)::INT AS spanid,
 coalesce((px+lag(px) OVER wk)*.5,px) AS xpre,coalesce((py+lag(py) OVER wk)*.5,py) AS ypre,
 coalesce((px+lead(px) OVER wk)*.5,px) AS xnext,coalesce((py+lead(py) OVER wk)*.5,py) AS ynext
 FROM flow WINDOW wk AS (PARTITION BY k ORDER BY j)
)
SELECT * FROM interp;
CREATE OR REPLACE TEMP TABLE ribbon AS
WITH spans AS (
SELECT kind,k,spanid,
 'M'||arg_min(pt(xpre,ypre),j)||'Q'||string_agg(pt(px,py)||pt(xnext,ynext),'' ORDER BY j) AS wire,
 avg(power) AS power,avg(wave) AS energy, avg(depth) AS depth FROM stream WHERE j>0 GROUP BY kind,k,spanid
), shine AS (
 SELECT *,least(6,greatest(0,round(power*5.5)))::INTEGER AS band FROM spans
), streaks AS (
 SELECT kind,band,spanid,string_agg(wire,'' ORDER BY k) AS d,avg(energy) AS e FROM shine GROUP BY kind,band,spanid
)
SELECT kind,
  string_agg(stroke_path(d,'#ff4506',7,if(band>4,.084,.032)),'' ORDER BY band,spanid) ||
  string_agg(stroke_path(d,if(band=0,'#993c1a',paint),size*(1.02-.095*spanid+.19*e),if(band=0,.46,op)*(1-.075*spanid)),'' ORDER BY band,spanid) AS xml FROM streaks JOIN copper USING(band) GROUP BY kind;
INSERT INTO stage
SELECT if(kind='tail',31,340),kind,group_svg(basepose||if(kind='tail','',neckpose),xml) FROM motion,ribbon;
INSERT INTO stage
WITH motes AS (
 SELECT kind,k,basepose||if(tail,'',neckpose) AS anchor,l,depth,phi2,px,py,wave, pow((t*1.35+rnd(k*141))%1,1.55) AS f,t,power FROM stream WHERE j=20 AND i%2=0
), spray AS (
SELECT *,px-165*f AS x,py+59*f*sin(phi2+1.1*t) AS y,(.44+.41*sin(5*t+phi2)+wave*.68)*trim01(1.-f) AS alpha FROM motes
)
SELECT 500,'hairs'||kind,group_svg(anchor,string_agg(
 if(l>.88,glow(x,y,13,12,'fire',alpha*.7),'')||
 stroke_path('M'||pt(x,y)||'l'||pt(-1.4-depth*8,1.5*sin(phi2)),if(l>.7,'#ffe493','#ff791e'),.82+l*1.82,trim01(alpha)),'' ORDER BY k)) FROM spray GROUP BY kind,anchor;



CREATE OR REPLACE TEMP TABLE landscape AS
WITH layers AS (
 SELECT lay, group_svg(tr(-drift*sp,0),r.xml)||
 group_svg(tr(-drift*.019,0), f.xml) AS xml FROM ranges r CROSS JOIN motion JOIN fog f ON f.a=r.lay
), sky AS (
 SELECT '<rect width="1920" height="775" fill="url(#night)"/>'||
 group_svg(tr(-drift*.004,0),(SELECT xml FROM specks))||
 glow(347-.005*drift,207,737,421,'seasmoke',.43)||
 glow(352-.005*drift,216,273,237,'luna',.52)||
 glow(352-.005*drift,216,162,163,'luna',.53)||group_svg(tr(352-.005*drift,216),(SELECT xml FROM moon))||
 group_svg(tr(-drift*.013,0),(SELECT xml FROM banks))||
 glow(1085,724,1320,103,'seasmoke',.74)||
 (SELECT string_agg(xml,'' ORDER BY lay) FROM layers)||
 glow(540,731,1130,69,'mist',.79)||
 glow(1772,724,905,79,'seasmoke',.42)||
 '<rect y="721" width="1920" height="359" fill="url(#pool)"/>'||
 glow(329-.005*drift,818,211,244,'mist',.27)||glow(350-.005*drift,777,114,121,'seasmoke',.14) AS xml FROM motion
) SELECT xml FROM sky;

-- Ripples glitter only where a narrow patch of water reflects the sky.
CREATE OR REPLACE TEMP TABLE road AS
WITH seeds AS (
 SELECT i, rnd(i+388110) AS u0,rnd(i+38513) AS u1,rnd(i+151224) AS u2,rnd(i+171415) AS u3,rnd(i+31849) AS u4,rnd(i+92390) AS u5
 FROM range(3150) s(i)
), field AS (
 SELECT *,pow(u0,1.64) AS q,717+pow(u0,1.64)*372 AS y,
 ((u1*2600+20800+cx-943-drift*(.49+pow(u0,1.64)*1.2))%2600)-390 AS x,
 (22+u3*u3*193)*(u0+.50) AS len, (.57+u4*u4*1.73)*(.43+u0*1.28) AS thick
 FROM seeds,motion
), spray AS (
 SELECT *,CASE WHEN u2<.58 THEN '#010610' WHEN u2<.68 AND x BETWEEN 470 AND 1487 AND y>792 THEN 'url(#sparkref)' WHEN u2<.73 THEN '#c6eeff' ELSE 'url(#silver)' END AS color,
 if(u2<.58,.24+.5*u5,.045+(.25+.27*(1.-q))*pow(u5,2)) AS op
 FROM field WHERE x BETWEEN -len AND 1920
), ripples AS (
 SELECT *, '<path d="M'||pt(x,y)||'l'||pt(.59*len,-thick*u3)||pt(.41*len,thick*.8)||pt(-.57*len,thick*.93)||'Z" fill="'||color||'" opacity="'||sn(op)||'"/>' AS mark FROM spray
)
SELECT string_agg(mark,'' ORDER BY i) FILTER(i%7>=3) AS backwater,string_agg(mark,'' ORDER BY i) FILTER(i%7<3) AS pools FROM ripples;

-- The low-angle mirror is fractured by shallow facets. Adjacent bands sample
-- two different vertical projections, and the track moves through both.
CREATE OR REPLACE TEMP TABLE fragments AS
WITH blocks AS (
SELECT i,rnd(i+52304) AS l,rnd(i+32114) AS d,rnd(i+3366) AS r,rnd(i+4567) AS k,
 865+((i%83)+.7*rnd(i+16116))*2.6 AS y, ((rnd(i+102010)*2520+24500+cx-953-drift*(1.+(i%83)*.007))%2520)-467 AS x
FROM range(640) m(i),motion
), laps AS (
 SELECT *, 52+482*l AS len,.9+3.4*k AS dy FROM blocks WHERE x BETWEEN -509 AND 1920
)
SELECT '<clipPath id="fracture"><path d="'||string_agg('M'||pt(x,y)||'l'||pt(len*.12,-dy*.52)||pt(len*.42,.17*dy)||pt(len*.46,.4*dy)||pt(-len*.2,.57*dy)||pt(-.61*len,.35*dy)||'Z','' ORDER BY i)||'"/></clipPath>' AS xml FROM laps;



-- Two packets of molten spray on every contact, at the strike and the push.
-- The origin is on the track, and each droplet follows its own ballistic arc.
CREATE OR REPLACE TEMP TABLE airborne AS
WITH spawn AS (
SELECT id,nearx,p,ground,cx,drift,laststep,fore,bias,gain,i,
 cast(hash(id,floor(laststep+.00001))%7000000 AS BIGINT)+i AS k FROM limbs,range(263) s(i) WHERE p<.94
), dice AS (
 SELECT *, rnd(k-2114) AS size,rnd(k+19199) AS charge,rnd(k+78811) AS side,rnd(k+52501) AS jet,rnd(k+7121) AS lift,rnd(k+151212) AS hue,
 if(i%5<3,0.,.161)+.049*pow(rnd(k+71115),2) AS delay FROM spawn
), instant AS (
 SELECT *, (p-delay)/(1.03+.30*gain) AS age,
 cx+bias+if(fore,445.,-12.)+if(fore,35.,36.)*sprint(laststep)+run(laststep)-drift-51*charge AS origin,
 (if(i%5<3,205,-480)+1400*(side-.65)) AS vx, (175+876*lift*lift)*(.47+.65*jet) AS launch,
 (ground+23*(hue-.5)) AS base FROM dice WHERE p>delay
), arcs AS (
 SELECT *,origin+vx*age AS x,age*(launch-1260*age) AS height,2380*age-launch AS vy, 2.2+(.24+.51*size)*jet*26 AS length FROM instant
), heat AS (
 SELECT *,base-height AS y,trim01(1.-1.52*age)*if(nearx,1.,.65) AS e,
 if(hue>.89,'#ffffdc',if(hue>.58,'#ffce69',if(hue>.23,'#ff9534','#ff5712'))) AS color FROM arcs WHERE height>=0 AND x>-25
)
SELECT
  string_agg(
  if(size>.81,glow(x,y,17,12,'amber',e*.75),'')||
  stroke_path('M'||pt(x,y)||'l'||pt(length*(1.-vx/2020.),-vy*length*.0008),color,.95+size*size*2.72,e*(.74+.25*lift)),'' ORDER BY id,i) AS flares,
  string_agg(stroke_path('M'||pt(x,base+.67*height)||'l'||pt(length*1.44,-.85),'url(#sparkref)',.88+size*1.67,e*.67),'' ORDER BY id,i) AS mirrorlight FROM heat;
CREATE OR REPLACE TEMP TABLE impact AS
WITH beds AS (
SELECT *, (exp(-pow((p-.026)/.06,2))+.69*exp(-pow((p-.181)/.036,2)))*if(nearx,1.,.8) AS flash,trim01(1.-(ground-toe_y)/155.) AS nearfloor FROM limbs
)
SELECT string_agg(
   glow(toe_x-33,ground,319,58,'heat',nearfloor*.38)
   ,'' ORDER BY id) AS low,
 string_agg(
   glow(toe_x-35,ground-2,161,45,'amber',.71*flash)||
   glow(toe_x-30,ground-1,94,10,'fire',trim01(1.13*flash))||
   glow(toe_x-39,ground,296,5,'amber',.77*flash)||
   glow(toe_x-42,ground+17,73,31,'heat',.49*flash)||
   glow(toe_x-25,ground+24,65,4,'amber',.69*flash),'' ORDER BY id) AS high FROM beds;


-- Local lighting: warm spill behind the form, tiny specular events which
-- run along fibres, and a coronal discharge across the back into the tail.
INSERT INTO stage
WITH pigment AS (
 SELECT *, .5-.5*cos(pi()*rnd(seed+306)) AS q,1.-((rnd(seed+672)+t*(.46+.35*rnd(seed+73)))%1.) AS f,
 pow(rnd(seed+303),1.38) AS size,.5+.5*sin(12.4*t+seed) AS strength FROM dust,motion
), sparks AS (
 SELECT part,seed,size, strength,
 mix(cubic(a,f,1),cubic(b,f,1),q) AS x,mix(cubic(a,f,2),cubic(b,f,2),q) AS y,
 basepose||if(part IN ('head','neck'),neckpose,'')||if(part='head',headpose,'') AS anchor,
 trim01(7.*f*(1.-f)) AS fade FROM pigment
)
SELECT 670,'grains'||part, group_svg(anchor,string_agg(
 if(size>.85,glow(x,y,10*size,9*size,'fire',strength*.73*fade),'')||dot(x,y,.51+1.35*size,'#ffeca1',(.23+.76*strength)*fade),'' ORDER BY seed))
 FROM sparks GROUP BY part,anchor;
INSERT INTO stage
WITH aura AS (
 SELECT *, exp(-pow((t-2.988)/.149,2.)) AS startle, exp(-pow((t-3.299)/.183,2.)) AS shock,
 exp(-pow((t-3.509)/.206,2.)) AS afterglow FROM motion
)
SELECT 1,'air', group_svg(basepose,
 glow(-79,-33,787,333,'heat',.27+.23*pulse)||
 glow(-240,-22,338,242,'heat',.27+.39*shock)||
 glow(179,-13,342,265,'heat',.24+.24*startle)||
 glow(-520,-92,404,210,'heat',.21+.44*afterglow)||
 group_svg(neckpose,glow(309,-187,317,251,'heat',.29+.31*startle)||
 glow(512,-191,207,173,'heat',.31+.09*startle)||
 group_svg(headpose,glow(641,-139,176,137,'heat',.24)))) FROM aura;
INSERT INTO stage
SELECT 4,id||'halo',
 group_svg(alignbone(root_x,root_y,kx,ky,180.,1.),glow(0,88,110,200,'heat',if(nearx,.35,.18)))||
 group_svg(alignbone(kx,ky,ax,ay,130.,1.),glow(0,72,79,177,'heat',if(nearx,.28,.13)))||
 glow(toe_x-27,toe_y-36,101,105,'heat',if(nearx,.29,.16)) FROM limbs;
INSERT INTO stage
WITH rays AS (
SELECT *, exp(-pow((t-2.988)/.149,2.)) AS startle, exp(-pow((t-3.299)/.153,2.)) AS shock,
 exp(-pow((t-3.509)/.206,2.)) AS afterglow FROM motion
)
SELECT 703,'rims',group_svg(basepose,
 glow(-48,0,202,109,'shade',.29)||
 glow(-266,-37,135,137,'shade',.29)||
 glow(199,-19,121,107,'shade',.24)||
 lightpin(-274+16*sin(phase),-144,31,.53+.17*cos(phase))||
 lightpin(133,-133,24,.61+.12*cos(phase))||
 lightpin(299,63,19,.51-.29*sin(phase))||
 lightpin(21,122,15,.44-.15*cos(phase))||
 glow(-294,-128,181,127,'amber',shock*.51+.18)||
 lightpin(-338,-103,85,.95*shock)||
 glow(-512,-82,155,129,'amber',.40*afterglow)||
 glow(140,-123,196,144,'amber',.25*startle+.12)||
 group_svg(neckpose,
 glow(325,-168,178,143,'amber',.175+.37*startle)||
 lightpin(382,-253,23,.43+.23*cos(phase))||
 lightpin(317,-212,73,.88*startle)||
 group_svg(headpose,lightpin(567,-207,11,.28+.15*sin(phase))||
 lightpin(653,-153,14,.43+.08*cos(phase))||
 glow(484,-262,85,67,'heat',.22)))) FROM rays;
INSERT INTO stage
SELECT 691,'chase',group_svg(basepose,
 string_agg(lightpin(x,y,19+14*l,energy*(.34+.29*l)),'' ORDER BY i))
FROM (
 SELECT *,i,243-i*15 AS x,-111-27*sin(.22*i+1.33)+13*(rnd(i+71)-.5) AS y,rnd(i+5531) AS l,
 exp(-pow((t-2.98-i*.008)/.064,2.)) AS energy FROM range(42) d(i),motion
) AS q WHERE energy>.027 GROUP BY basepose;
INSERT INTO stage
SELECT 688,id||'glow',lightpin(ax,ay,16,.4+if(nearx,.17,0.))||
 glow(kx,ky,37,28,'amber',.3)||glow(root_x,root_y,82,79,'heat',.21) FROM limbs;


-- Moon glitter is tied to the viewing direction. The set of ripples catching
-- it changes as the camera travels. Keep the central, copper pool dark.
CREATE OR REPLACE TEMP TABLE wintersilver AS
WITH patches AS (
 SELECT i, 729+327*pow(rnd(i+8291),1.7) AS y,
 (rnd(i+6129)-.5)*(162+257*rnd(i+4511)) AS dx,
 12+103*rnd(i+82316) AS breadth,
 .41+1.85*rnd(i+84112) AS weight,
 .5+.5*cos(i+drift*(.011+.004*rnd(i+8838))) AS flash,352-.005*drift AS centre FROM range(247) d(i), motion
), shimmer AS (
 SELECT *,centre+dx-23*flash AS x, .33*pow(flash,2)*exp(-pow(dx/104.,2)-pow((y-770)/169.,2)) AS glitter FROM patches
)
SELECT string_agg('<rect x="'||n(x-.42*breadth)||'" y="'||n(y)||'" height="'||n(weight)||'" width="'||n(breadth)||'" fill="url(#silver)" opacity="'||sn(glitter)||'"/>','' ORDER BY i) AS xml FROM shimmer;
INSERT INTO stage
WITH locks AS (
 SELECT i,rnd(i+182) AS q,rnd(i+3923) AS r,
 phase*.81+rnd(i+975)*1.7 AS phi,basepose||neckpose||headpose AS anchor FROM range(28) a(i),motion
)
SELECT 462,'forelock',group_svg(anchor,string_agg(
 stroke_path('M'||pt(491+25*q,-266-9*r)||'C'||pt(512+14*q,-303-7*cos(phi))||pt(538+16*q,-263-15*sin(phi))||pt(547+29*r,-230-19*q+7*cos(phi)),
 if(r>.79,'#ffe99e',if(r>.42,'#ff9b42','#d9441b')),1.04+.48*r,.69+.24*r),'' ORDER BY i))
 FROM locks GROUP BY anchor;

WITH assembled AS (
SELECT '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="'||w||'" height="'||h||'" viewBox="0 0 1920 1080" stroke-linejoin="round" stroke-linecap="round"><defs>'||
 (SELECT xml FROM enamel)||(SELECT xml FROM nocturne)||(SELECT defs FROM moon)||(SELECT xml FROM fragments)||
 '<g id="steed">'||(SELECT string_agg(xml,'' ORDER BY z,id) FROM stage)||'</g></defs>'||
 (SELECT xml FROM landscape)||(SELECT backwater FROM road)||(SELECT xml FROM wintersilver)||
 glow(cx,900,869,124,'heat',.145)||
 '<g opacity=".67" clip-path="url(#fracture)">'||mirror(ref('steed'),0,862*1.493,.493)||'</g>'||
 (SELECT pools FROM road)||(SELECT low FROM impact)||coalesce((SELECT mirrorlight FROM airborne),'')||
 ref('steed')||(SELECT high FROM impact)||coalesce((SELECT flares FROM airborne),'')||
 '<rect width="1920" height="1080" fill="url(#edges)"/></svg>' AS xml FROM motion
) SELECT xml FROM assembled;

