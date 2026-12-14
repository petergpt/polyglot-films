# frozen_string_literal: true
class Atelier
  BRONZE='996037'
  BRIGHT='ffe398'
  DARK='231522'

  def brass(x0,y0,x1,y1)
    linear(x0,y0,x1,y1,'723717','f5ba50','ffe292','b77931','754220','efb860','8c4628')
  end
  def bolt(x,y,r,a)
    disk(x+2.2,y+2.9,r*1.16,alpha('180b0e',0.59))
    disk(x,y,r,radial(x-r*0.5,y-r*0.52,1.67*r,'ffe998','bf7d38','682f18'),'4e291d',r*0.14)
    segment(*coords(x,y,r*0.77,a),*coords(x,y,r*0.77,a+PI),'4c2518',r*0.27)
    segment(*coords(x,y+1,r*0.66,a),*coords(x,y+1,r*0.66,a+PI),'ffe49b',r*0.091)
  end

  def wheel(x,y,r,angle)
    at(x,y,angle,r/100.0) do
      disk(0,0,118,'180d19','a25b2d',5)
      24.times do |i|
        at(0,0,i*PI/12){box(-9,-112,18,27,'c48944','613314',1.6)}
      end
      disk(0,0,95,brass(-87,51,97,-25),'3c2021',4.3)
      disk(0,0,74,'21404a','8b4a21',3.8)
      9.times do |i|
        at(0,0,i*TAU/9) do
          polygon([[-14,-83],[14,-83],[8,-19],[-8,-19]],'b3692a','6c3c21',3)
          segment(-8,-74,-6,-23,'ffcf68',3)
          bolt(0,-85,5.6,0.35)
        end
      end
      disk(0,0,32,brass(-17,-17,17,24),'54211b',4)
      bolt(0,0,22,1.5)
    end
  end

  def sliding_panel(f,side)
    gap=924*smooth(52,76,f)
    turn=0.9+gap/79
    at(800+gap*side,450,0,side,1) do
      box(-4,-642,967,1284,'142c34')
      box(7,-603,935,1206,linear(0,-561,0,478,'59291e','a5512c','592615'))
      # The two halves of a slatted sorting hatch slide out on brass runners.
      12.times do |i|
        y=-654+i*112
        box(0,y,993,112,linear(66,y-5,43,y+116,'4d281f','9c522a','62261d','73381c'),'35191c',5)
        segment(0,y+2,880,y+2,'dea256',2.1)
        13.times do |j|
          y0=y+7+7*j+3*sin(i*73+j)
          curve(alpha(j.even? ? '26141c' : 'efb061',0.21),1.1+1.2*sin(j)**2,
                0,y0,176,y0+13*sin(i+0.27*j),550,y0-9*cos(i*j),941,y0)
        end
      end
      [0,636,823].each do |x|
        box(x,-640,38,1292,brass(x,0,x+40,0),'4b241c',5)
        15.times{|j|bolt(x+18,-599+87*j,7.6,j*9)}
      end
      box(674,-653,148,1270,linear(679,0,814,0,'16222a','145052','0f2e33'),'160d1a',4)
      15.times do |i|
        y=-581+i*89
        segment(698,y,801,y,'0f1c27',14)
        segment(699,y+7,802,y+7,'316061',3)
      end
      wheel(743,193,83,turn)
      wheel(740,-174,102,-turn)
      [-1,1].each do |s|
        at(0,s*378,0,1,s) do
          box(0,-39,965,169,linear(0,-52,0,132,'0f252b','315860','173338'),'0e161c',8.5)
          box(0,-35,905,12,brass(0,-38,0,-23))
          box(0,26,905,39,brass(0,26,0,65),'633225',4)
          15.times do |j|
            bolt(36+j*61,-3,9.4,j*0.23)
          end
          4.times{|j|box(88+116*j,14,72,56,brass(0,19,0,73),'43221b',4.1)}
          wheel(674,-3,77,turn*s)
        end
      end
      box(-8,-642,31,1288,brass(-8,0,24,0),'241328',3.7)
      14.times{|i|bolt(7,-527+82*i,5.7,PI/3+i)}
    end
  end

  def stamper(f)
    return if f<29 || f>58
    x,y,z,theta=stamp(f)
    touch=smooth(29,41,f)*smooth(57,46,f)
    # The heavy stamp head leans away from its contact point. The metal
    # fully occludes the old image for several frames before revealing ink.
    x+=(1-touch)*393
    y-=(1-touch)*675
    size=z*1600/192.0*(1.0+0.72*(1-touch))
    a=-0.63+0.09*sin(0.16*f)
    # The small wing of the cancelling head carries the wavy ink die.
    at(x,y,theta,size) do
      at(-67,18,-0.19) do
        box(-243,-30,198,81,alpha('24121b',0.35))
        box(-243,-38,198,79,'261722')
        box(-243,-49,198,79,brass(0,-48,0,34),'451819',3.5)
        box(-235,-39,184,58,nil,'57241a',3.5)
        3.times do |j|
          y0=j*11-21
          path(samples(51){|s|[-219+152*s,y0+4.1*sin(12*s)]},'643219',4.8)
          path(samples(51){|s|[-219+152*s,y0+1.4+4.1*sin(12*s)]},'ffe3a3',1.4)
        end
        [-29,10].each{|v|bolt(-225,v,6,0.6)}
      end
    end
    at(x,y,a,size) do
      soften(0,35,382,'170918',0.71)
      disk(1,14,146,alpha('130a15',0.64))
      [4,-3,-9,-13,-20,-27].each_with_index do |u,i|
        disk(10,u,151-i*2,brass(-91,-138,81,75),'481e17',3)
      end
      at(10,-27) do
        disk(0,0,137,radial(-65,-92,230,'ffed99','d88133','723b20'),'ffeabb',2)
        80.times do |i|
          a0=TAU*i/80
          segment(*coords(0,0,118,a0),*coords(0,0,133,a0),'6d3a1c',4.6)
          segment(*coords(0,0,118,a0+0.021),*coords(0,0,133,a0+0.021),'eeb76c',2.6)
        end
        disk(0,0,115,brass(-89,28,103,78),'5b3517',4.3)
        ring(0,0,101,0,TAU,'743b1b',7)
        ring(0,0,98,0,TAU,'fac465',2.1)
        5.times{|j|bolt(*coords(0,0,83,TAU*j/5),8.2,j+0.76)}
      end
      # Turned rosewood and a brass ferrule.
      at(6,-19,1.06) do
        oval(0,-24,70,62,brass(-53,11,51,-34),'532120',3)
        shape(linear(-90,0,114,0,'451223','900e16','f55028','c41515','64091c','2a1017'),'391019',4) do
          m(-53,-42);c(-31,-175,-71,-165,-111,-222)
          c(-177,-321,-73,-405,0,-405)
          c(105,-406,171,-309,119,-222)
          c(85,-168,38,-133,51,-40)
        end
        oval(-8,-306,129,101,radial(-53,-346,149,'ff9367','d12215','8a0819','3a0d14'))
        curve(alpha('ffc486',0.68),12,-110,-321,-102,-359,-64,-380,-31,-377)
        oval(-36,-344,35,17,alpha('ffce99',0.62),nil,1,-0.61)
        4.times{|i|oval(0,-27-9*i,63-2*i,39,brass(-69,0,56,12),'54201a',3)}
        oval(0,-66,50,31,linear(-51,0,57,0,'a42b17','f85724','670814'))
        ring(0,-54,52,-3.1,-0.14,'dc562b',2)
      end
      glint(-83,-121,66,IVORY,0.63+0.24*cos(0.84*f),0.14)
    end
  end
end
