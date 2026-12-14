# frozen_string_literal: true
# Lacquer. A sculpted fox mask lit by a passage of floating lanterns.
class Atelier
  BLOOD='b21321'
  NIGHT='1c0914'
  GILT='e9ae4d'
  BONE='f8e7cb'
  def maple(x,y,r,a,twist,tone)
    at(x,y,a,r/60.0,r/60.0*(0.18+0.82*twist.abs)) do
      high=mix(tone,'ffc04a',0.36)
      dark=mix(tone,'4d0718',0.48)
      (-3..3).each do |j|
        len=81-3.5*j*j
        at(0,0,0.59*j,1,len/75) do
          shape(linear(-22,0,20,-54,dark,tone,high),'761420',1.4) do
            m(0,0);l(-18,-21);l(-10,-24);l(-22,-42)
            l(-12,-39);l(-14,-58);l(-5,-54);l(0,-78)
            l(7,-52);l(14,-56);l(13,-42);l(20,-40)
            l(11,-24);l(15,-18)
          end
          segment(0,0,0,-60,alpha(GILT,0.85),1.3)
        end
      end
      curve(dark,3,0,-6,-6,15,9,26,10,66)
    end
  end
  def cheek_motif(eye)
    # Gilded kiriko contours are painted on the unwrapped surface.
    shape(linear(11,70,161,304,'fceacb','fff3eb','ffe5c6'),'931922',7) do
      m(0,-203)
      c(42,-211,88,-196,125,-198)
      c(198,-253,244,-349,298,-385)
      c(326,-315,312,-144,286,-73)
      c(362,4,312,130,207,188)
      c(138,225,117,285,87,317)
      c(59,356,14,363,0,357)
    end
    # A petal-shaped ear and a crest of cut gold.
    shape(linear(178,-156,278,-324,'ec4f25','ad0c1a','660919'),'c18b37',7) do
      m(165,-169);c(203,-181,263,-308,282,-333)
      c(297,-291,282,-128,253,-92)
      c(229,-143,201,-151,165,-169)
    end
    shape(linear(203,-143,273,-279,'721225','2e0a19','81111b')) do
      m(202,-169);c(235,-209,252,-260,277,-306)
      c(270,-245,279,-208,251,-129)
    end
    9.times do |i|
      curve(i.even? ? 'f9bf38' : BLOOD,2,241-i*4,-142-i*3,249-i*4,-179,270,-244,276,-276)
    end
    shape('b61220') do
      m(21,-6);c(80,-147,217,-52,256,-123)
      c(194,-7,116,-112,21,-6)
    end
    curve(GILT,4,31,-42,99,-152,199,-63,235,-128)
    shape(linear(63,-86,229,71,'760713','d82b20','930d15')) do
      m(39,79);c(104,11,126,-29,222,-34)
      c(247,-35,257,-57,273,-64)
      c(225,27,174,101,98,73)
      c(72,65,52,69,39,79)
    end
    shape('210d16',GILT,5) do
      m(70,52)
      c(129,-8,191,-5,238,-23)
      c(181,56,169,73,70,52)
    end
    if eye>0.003
      shape(radial(142,28,104,alpha('fffad5',eye),alpha('ffa13f',eye),alpha('ad1011',eye)),alpha(GILT,eye),1.25) do
        m(78,50)
        c(129,27-33*eye,199,8-21*eye,226,-15)
        c(176,48,149,59,78,50)
      end
      oval(148,29,6*eye,20*eye,NIGHT,nil,1,0.17)
      disk(155,20,4*eye,'fffbe5')
    end
    shape(BLOOD) do
      m(258,32)
      c(214,99,134,90,72,118)
      c(192,132,257,74,258,32)
    end
    3.times do |j|
      at(146+j*18,117+j*14,-0.46-j*0.13) do
        shape(j==1 ? GILT : BLOOD) do
          m(-51,1)
          c(-17,-3,102,-27,144,-11)
          c(101,13,47,19,-51,1)
        end
      end
    end
    # A gold chrysanthemum on the high cheek.
    at(235,97,0.086) do
      13.times do |j|
        at(0,0,TAU*j/13) do
          oval(0,-19,4.5,15.5,GILT,BONE,1)
        end
      end
      disk(0,0,7.5,'e13622',GILT,2)
    end
    curve(BLOOD,7,260,123,186,213,167,155,91,272)
    curve('d6a04e',4,239,134,169,199,145,174,84,273)
    curve('67202a',5,0,275,34,304,61,282,90,249)
    curve('c62227',1.8,0,285,27,310,48,289,69,272)
    5.times{|j|disk(43+(j%3)*14,224+16*(j/3)+4*sin(j),3,'85504a')}
    # Scarlets at the brow.
    shape(BLOOD,GILT,2.5) do
      m(4,-45)
      c(28,-91,87,-94,91,-182)
      c(82,-138,24,-151,4,-45)
    end
    curve('921124',5,2,161,37,123,42,105,23,71)
  end
  def paint_mask(t)
    layer(1) do
      translate(800,450)
      glow=smooth(0.41,0.59,t)*smooth(0.97,0.87,t)
      [-1,1].each{|v|at(0,0,0,v,1){cheek_motif(glow)}}
      # Unite the ivory halves down the centre, beneath the bridge jewel.
      box(-4.5,-200,9,555,'fff0db')
      [1,-1].each{|v|curve('67202a',5,0,275,34*v,304,61*v,282,90*v,249)}
      disk(0,-132,34,'e63322','b28a36',4)
      disk(0,-132,25,'541128',GILT,3)
      star(0,-132,21,0.46,8,'f9cf66')
      disk(0,-132,6,BONE)
      5.times do |j|
        r=8-j*0.9
        polygon([[0,-77+j*19-r],[r,-77+j*19],[0,-77+j*19+r],[ -r,-77+j*19]],j.even? ? BLOOD : GILT)
      end
      shape(linear(-46,204,7,271,'67202c','28121b','0b0910'),GILT,4.3) do
        m(0,264)
        c(-24,244,-65,232,-42,209)
        c(-29,197,32,198,44,210)
        c(61,231,16,256,0,264)
      end
      curve('fff4cf',4,-26,214,-16,205,23,207,30,215)
      curve(NIGHT,4,0,251,3,263,1,272,0,276)
      shape('b00e1b') do
        m(-43,290);c(-21,305,15,309,40,290)
        c(21,332,-26,327,-43,290)
      end
    end
  end

  # Keep both ear tips clear of the upper edge through the full turn.
  # The mask, tassels and glow share this anchor and keep their original scale.
  def portrait_y(t)
    455+13*cos(t*7.2)
  end

  def mask_lacquer(t)
    ax=-0.338+0.73*smooth(-0.04,0.94,t)-0.184*smooth(0.71,1,t)
    ay=0.061*cos(TAU*t)-0.084
    angle=0.165*cos(t*5.2)-0.037
    shift_x=795+64*sin(t*4.1)
    shift_y=portrait_y(t)
    size=0.92+0.073*sin(t*2.6)
    # An inverse heightfield projection solves the painted coordinates for
    # a rotated surface. We differentiate those same heights for the lights.
    shader(2) do |s|
      x,y=s.xy
      dx=x-shift_x
      dy=y-shift_y
      u0=(dx*cos(angle)+dy*sin(angle))/size
      v0=(dy*cos(angle)-dx*sin(angle))/size
      u=u0
      v=v0
      height=lambda do |a,b|
        q=1-(a/381).sq-(b/487).sq
        face=(0.5*(q+(q.sq+0.028).sqrt)).sqrt
        bridge=(-(a/72).sq-((b-118)/167).sq).exp
        muzzle=(-(a/115).sq-((b-218)/91).sq).exp
        cheek=(-((a.abs-154)/93).sq-((b-96)/88).sq).exp
        eyes=(-((a.abs-148)/81).sq-((b-12)/53).sq).exp
        106*face+57*bridge+103*muzzle+39*cheek-26*eyes
      end
      3.times do
        depth=height.call(u,v)-61
        u=(u0-depth*sin(ax))/cos(ax)
        v=(v0-depth*sin(ay))/cos(ay)
      end
      uv_x=u+800
      uv_y=v+450
      rgb=s.rgb(1,uv_x,uv_y)
      mask=s.pixel(1,3,uv_x,uv_y)
      z=height.call(u,v)
      nx=(z-height.call(u+1.4,v))/1.4+ax
      ny=(z-height.call(u,v+1.4))/1.4+ay
      nz=1/(1+nx.sq+ny.sq).sqrt
      specx=nx*nz+0.43-0.18*t
      specy=ny*nz+0.34
      key=((-nx*0.56-ny*0.423+0.71)*nz).sat
      spec=(1-((specx*1.3).sq+specy.sq)*19).sat.sq
      stripe=(1-((nx*nz-0.59)*9).abs).sat*(1-((ny*nz+0.11)*2.4).abs).sat
      edge=(1-nz).sat.sq
      vals=rgb.map.with_index do |p,i|
        warm=[1.0,0.91,0.873][i]
        satin=(0.54+key*0.54)*p*warm
        hl=spec*0.41+stripe*0.54+0.65*edge
        (satin+mask*(hl*[1.0,0.87,0.66][i]+s.grain*0.018)).min(mask)
      end
      vals+[mask]
    end
  end
  def tassel(x,y,t,k)
    at(x,y,0,k) do
      [-1,1].each do |s|
        rope=lambda do |f|
          [s*(251+127*sin(f*PI*1.25)+22*cos(t*6+3*f)),9+246*f-45*sin(f*TAU+0.1)]
        end
        pts=samples(60){|f|rope.call(f)}
        path(pts,NIGHT,27)
        path(pts,'6d0c17',22)
        path(pts,'d20d19',16)
        path(pts,'f35621',6)
        save do
          cap(0)
          dash([2.7,10],0)
          path(pts,GILT,19)
        end
        path(pts.map{|x0,y0| [x0-3,y0-3]},alpha('ffddb4',0.74),1.8)
        x1,y1=pts.last
        at(x1,y1,0.36*cos(9*t+s)) do
          62.times do |i|
            xx=i-31
            color=['600514','ea3224','a10912','e6a343','9a1c1a'][i%5]
            curve(color,2.4,0,11,xx*0.42,84,xx*1.4+12*sin(i),133,xx*1.3+16*sin(14*t),197+19*sin(i*1.16))
          end
          oval(0,26,22,35,linear(-23,0,23,0,'350811','d60b19','7c1321'),NIGHT,3)
          box(-24,38,48,20,linear(-27,0,29,0,'652c1b','fff4b7','c7762b'),NIGHT,3)
          disk(0,-14,23,radial(-8,-27,32,'fff8b9','e7b144','682719'),NIGHT,3)
        end
      end
    end
  end
  def scene(t,_cycle)
    once(:ink) do
      noise(0,37,5,0.58,173)
      noise(1,7.1,4,0.49,218)
      layer(4) do
        paint(radial(709,348,1001,'c13223','7c161e','3b0a17','0c0914'))
        3.times do |row|
          14.times do |j|
            x=-108+j*167+83*(row%2)
            y=811+83*row
            6.times{|i|ring(x,y,112-i*16,PI,TAU,alpha('eda84c',0.36),1.83)}
          end
        end
        131.times do |i|
          x=51*i%1633
          y=(77.1*i**2+19)%840
          disk(x,y,0.55+i%4,alpha('f9ac44',0.56))
        end
      end
    end
    paint_mask(t)
    mask_lacquer(t)
    layer(0) do
      paste(4)
      blend(:screen) do
        32.times do |j|
          x=(j*473+131*t)%1830-92
          y=(194*j**2-83*t)%993-61
          r=23+21*cos(j*2.318)
          c=j.even? ? 'f06219' : 'edbc64'
          soften(x,y,r*1.8,c,0.33)
          disk(x,y,r,alpha(c,0.19+0.13*cos(t*5+j)))
        end
      end
      11.times do |j|
        phase=0.132*j+t*TAU*0.36
        line(alpha('fab655',j%5==0 ? 0.78 : 0.45),j%5==0 ? 2.3 : 0.98) do
          m(-600,121)
          c(311,423+137*sin(phase),312,-132+181*sin(phase),785,183+j*9)
          c(1312,621+189*cos(phase),1614,110+214*sin(phase),1994,490)
        end
      end
      25.times do |j|
        xx=(j*783+658*t)%2032-182
        yy=(j**2*177+708*t)%1145-117
        maple(xx,yy,17+j%7*4.9,j*4+t*5.3,cos(j*7.1+8*t),j.even? ? 'bd1510' : 'e55111')
      end
      tassel(795+64*sin(t*4.1),portrait_y(t)-34,t,0.92+0.073*sin(t*2.6))
    end
    blur(2,3,16,2)
    layer(0,false) do
      mask(3,alpha('160212',0.86),28,57)
      paste(2)
      blend(:screen) do
        eye=smooth(0.42,0.61,t)*smooth(0.97,0.88,t)
        [-1,1].each do |v|
          x=817+143*v+28*sin(t*4.1)
          y=portrait_y(t)+18+9*cos(t*7.2)+v*(19*cos(t*5.2)-5)
          soften(x,y,101,'ff8a1a',eye*0.54)
        end
      end
      9.times do |j|
        x=(j*547+1138*t)%2280-328+62*sin(j*1.49+t*6.7)
        y=(j*385+671*t)%1332-189+31*sin(j+12*t)
        maple(x,y,51+31*cos(j*2),j*4.1+t*6.6,sin(j+6*t),%w[e23317 e3821e ab1515][j%3])
      end
    end
    shader(5) do |s|
      x,y=s.xy
      grain=s.grain
      n=s.map(0)-0.5
      bloom=(s.map(1)-0.5)*0.08+n*0.12
      dark=(x-804).sq*0.00000059+(y-433).sq*0.00000091
      s.rgb.map{|c|c*(1.037+bloom-dark)+grain*0.031}
    end
    5
  end
end
