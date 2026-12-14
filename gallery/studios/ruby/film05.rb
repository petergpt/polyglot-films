# frozen_string_literal: true
# Andamento. Curved courses of lapis, basalt, travertine and gilt tesserae.
class Atelier
  BASALT='0a1730'
  GILT='ffd367'
  STONE='fff2c9'
  def foam_rows(t,row,y,scale0,pal)
    # Curling bands of foam wrap behind the next wave in the row.
    n=(1600/(260*scale0)).ceil
    a=32*sin(t*12+row*0.82)
    at(-300+135*t+a,y,0,scale0) do
      (-2..n+3).each do |i|
        at(i*260,16*sin(i*1.6+9*t+row),0.041*cos(t*6+i),1,1+0.12*sin(i*5+t*9)) do
          shape(linear(0,-92,0,162,*pal),BASALT,6) do
            m(-176,338)
            l(-160,97)
            c(-64,85,-59,-64,39,-95)
            c(101,-115,161,-49,145,18)
            c(131,89,64,95,17,74)
            c(115,94,180,134,207,181)
            l(222,403)
          end
          shape('fcecc3',BASALT,5.2) do
            m(-131,95)
            c(-57,68,-42,-78,44,-96)
            c(124,-113,157,-34,142,3)
            c(129,56,68,64,56,20)
            c(47,-19,92,-40,107,-11)
            c(105,-44,58,-63,36,-46)
            c(-34,-4,-35,93,-131,95)
          end
          disk(84,1,14,'23758a')
          4.times do |j|
            curve(j==0 ? GILT : alpha('bfe3cd',0.92),j==0 ? 5 : 3.6,-100+j*16,119+j*11,
                -32+j*22,94+j*11,3+j*10,42+j*7,12+j*13,-3+j*16)
          end
          disk(40,-6,7.6,STONE,BASALT,2)
          9.times do |j|
            xx=9+110*j/9
            yy=-94-29*sin(PI*j/9+0.3)+14*cos(8*t+i+j*0.87)
            disk(xx,yy,4.6+(j%3)*2.3,STONE,BASALT,2.1)
          end
        end
      end
    end
  end

  def leap(u,k,t,lag)
    # A swept body follows a parabolic breach. The tapering rear travels
    # through the point the head occupied earlier, with a travelling flex.
    phase=PI*2.3*t+lag*2.71
    p=lambda do |a,b|
      r=u+(a*k/1780.0)
      x=6+1780*r
      y=664+36*lag-419*sin(PI*r)+41*lag*sin(PI*r)
      s=clamp(-a/805.0)
      flex=44*s**2*sin(phase*2.74+a*0.013)
      angle=atan2(-PI*(419-41*lag)*cos(PI*r),1780)
      x+=(flex-b)*sin(angle)*k
      y+=(b-flex)*cos(angle)*k
      [x,y]
    end
    # Tail flukes. A projected twist changes their silhouette.
    tip=p.call(-668,0)
    stem=p.call(-630,0)
    spin=atan2(stem[1]-tip[1],stem[0]-tip[0])
    at(*tip,spin+0.17*sin(phase*2.74-1.54),k) do
      [-1,1].each do |s|
        q=s*(0.72+0.21*sin(phase*2.74-2.1)+0.08*s)
        at(0,0,0,1,q) do
          col=linear(-67,23,-55,138,s<0 ? '67c5ce' : '285383','175176',BASALT)
          shape(col,BASALT,6) do
            m(56,6)
            c(4,29,-30,138,-176,170)
            c(-107,112,-144,24,-72,0)
            l(14,-11)
          end
          curve(GILT,3.6,7,26,-38,64,-44,117,-147,153)
        end
      end
      shape('15365d') do
        m(16,-19);l(-67,-29);l(-86,0);l(-51,29);l(23,26)
      end
    end
    # Far flipper and swept dorsal.
    shape('285370',BASALT,7*k) do
      m(*p.call(-215,52));c(*p.call(-222,143),*p.call(-267,231),*p.call(-340,258))
      c(*p.call(-299,205),*p.call(-333,125),*p.call(-318,80))
    end
    shape(linear(*p.call(-415,-216),*p.call(-366,-66),'469cbc','082b4e'),BASALT,8*k) do
      m(*p.call(-309,-79))
      c(*p.call(-389,-94),*p.call(-418,-218),*p.call(-542,-227))
      c(*p.call(-463,-181),*p.call(-489,-90),*p.call(-545,-54))
    end
    curve('99d7d2',4*k,*p.call(-335,-88),*p.call(-401,-111),*p.call(-428,-183),*p.call(-505,-209))
    upper=[[-689,-21],[-557,-45],[-501,-78],[-398,-99],[-305,-128],[-176,-122],[-131,-106],[-92,-97],[-58,-75],[-43,-27]]
    lower=[[-52,28],[-146,89],[-231,114],[-324,101],[-476,82],[-581,32],[-689,21]]
    body=lambda do
      m(*p.call(*upper[0]))
      upper.drop(1).each_slice(3){|a,b,c|c(*p.call(*a),*p.call(*b),*p.call(*c))}
      c(*p.call(21,-20),*p.call(63,-24),*p.call(71,-6))
      c(*p.call(88,19),*p.call(-3,27),*p.call(*lower[0]))
      lower.drop(1).each_slice(3){|a,b,c|c(*p.call(*a),*p.call(*b),*p.call(*c))}
      z
    end
    body.call
    finish_path(linear(*p.call(-220,-114),*p.call(-235,100),'368eae','193c76','11294d','0f2148'),BASALT,9*k)
    save do
      body.call
      clip
      shape(linear(*p.call(-169,16),*p.call(-233,110),'7cc3c5','faebcd',STONE)) do
        m(*p.call(82,3))
        c(*p.call(-56,10),*p.call(-144,6),*p.call(-210,12))
        c(*p.call(-345,9),*p.call(-497,61),*p.call(-733,4))
        l(*p.call(-719,217));l(*p.call(77,210))
      end
      shape('58b8c8') do
        m(*p.call(-678,-11))
        c(*p.call(-397,-83),*p.call(-170,-175),*p.call(-48,-59))
        c(*p.call(-177,-131),*p.call(-274,-38),*p.call(-678,-11))
      end
      curve('a7e2d8',9*k,*p.call(-524,-45),*p.call(-378,-64),*p.call(-214,-125),*p.call(-118,-86))
      curve(GILT,4*k,*p.call(-62,19),*p.call(-333,-26),*p.call(-407,58),*p.call(-623,17))
      15.times do |i|
        disk(*p.call(-279-i*19,-17+8*sin(i*0.45)),k*(5.5-0.22*i),GILT)
      end
    end
    # Near flipper swings out and back as the animal crests the arc.
    h=1+0.29*sin(phase*2)
    shape(linear(*p.call(-242,15),*p.call(-290,163*h),'133c68','216183',BASALT),BASALT,6*k) do
      m(*p.call(-221,7));c(*p.call(-211,57),*p.call(-261,167*h),*p.call(-439,186*h))
      c(*p.call(-354,148*h),*p.call(-338,47),*p.call(-325,20))
    end
    curve('6fc2c6',6*k,*p.call(-256,41),*p.call(-275,80*h),*p.call(-312,112*h),*p.call(-390,162*h))
    curve(BASALT,5.2*k,*p.call(-134,-8),*p.call(-99,16),*p.call(40,6),*p.call(67,0))
    x,y=p.call(-148,-31)
    disk(x,y,k*21,'ddae56',BASALT,6*k)
    disk(x+3*k,y,k*15,'071321')
    disk(x+9*k,y-5*k,k*5.2,STONE)
    curve('0c3048',6*k,*p.call(-186,-100),*p.call(-158,-106),*p.call(-155,-99),*p.call(-146,-98))
  end

  def sunlight(t)
    x=1110-183*t
    y=188+95*t
    at(x,y,t*0.15) do
      37.times do |j|
        at(0,0,TAU*j/37) do
          polygon([[0,-153],[65,-1389],[-13,-1414]],j.even? ? 'e58b3a' : 'e5a039','be5629',3)
        end
      end
      disk(0,0,190,'9d3024','8a2619',9)
      disk(0,0,173,'fab03b','fff0a8',6)
      disk(0,0,155,radial(-22,-37,156,'fff6c2','ffe696','e97e2c'),'ab3f24',4)
      42.times do |j|
        a=j*TAU/42+t*0.39
        disk(*coords(0,0,183,a),4.9,STONE)
      end
    end
  end

  def scene(t,_cycle)
    once(:andamento) do
      noise(0,144,4,0.41,382)
      noise(1,9,3,0.57,635)
      noise(2,4.4,3,0.43,77)
      noise(3,51,3,0.51,41)
    end
    u=0.171+1.18*t
    layer(0) do
      paint(linear(0,31,0,620,'be4223','f1a434','edc369','ae3f32'))
      sunlight(t)
      17.times do |j|
        xx=((j*224.67+794+100*t)%1960)-313
        yy=211+j*12+36*sin(j*1.2)
        curve(alpha('fff0b9',0.72),8,xx,yy,xx+32,yy-10,xx+163,yy+13,xx+256,yy-4)
      end
      5.times do |j|
        xx=493+j*126-443*t
        yy=104+26*sin(j*3.41+t*8.1)+47*cos(j)
        flap=33*cos(31*t+j*7.14)
        at(xx,yy,-0.15+j*0.048,0.94-0.062*j) do
          shape('fcebc5',BASALT,4) do
            m(0,0)
            c(21,-13,37,flap,62,flap-6)
            c(44,flap+13,24,flap+5,0,15)
            c(-25,flap+7,-33,flap+13,-64,flap)
            c(-28,flap,-22,-11,0,0)
          end
        end
      end
      # Thin ranks of distant sea.
      13.times do |j|
        path(samples(151){|v| [1600*v,473+13*j+7*sin(v*47+t*14)+6*sin(v*19-t*8)]},
             %w[0d3260 399295 db8933 124a72 2c6e83 076279 021f3d][j%7],20)
      end
      leap(u-1.014,0.51,t,1.66)
      foam_rows(t,0,582,0.59,%w[2c8d9d 104366 0c2551])
      leap(u-0.59,0.76,t,1)
      foam_rows(t,1,673,0.87,%w[176c86 064f7d 0c2143])
      94.times do |j|
        f=(t*1.46+j*0.618)%1
        x=87+j*192.56%1572+135*f
        y=702-168*(0.74+0.44*sin(j))*sin(PI*f)
        disk(x,y,3+j%7,j.even? ? STONE : '92d2cb',BASALT,2.4)
      end
      leap(u,1.04,t,0)
      foam_rows(t,2,757,1.18,%w[12a3a9 0c768e 133c69])
      foam_rows(t,3,933,1.61,%w[106887 054780 071735])
    end
    shader(1) do |s|
      x,y=s.xy
      n=s.map(0)-0.5
      w=s.map(3)-0.5
      grit=s.map(2)-0.5
      dx=9.3
      dy=8.5
      # The rows follow a shallow S bend in the laying bed. Their rough
      # corners stay put while the animated image travels over the stone.
      b=(y+33*n+6*w+4.4*(x*0.016).sin+0.48*grit)/dy
      a=(x+33*n-7*w+0.42*grit)/dx+b.floor*0.424
      u=a.frac-0.5
      v=b.frac-0.5
      px=x-u*dx
      py=y-v*dy
      chip=s.map(1,px,py)-0.5
      tile=s.rgb(0,px,py)
      cut=u.abs.max(v.abs)
      edge=(0.475-cut)*13
      alpha=edge.sat
      ridges=(u+v)*(1-(0.49-cut)*6.9).sat
      shine=(1-((x-1971*t-244+0.45*y)*0.0021+chip*1.4+n).abs).sat
      luster=(shine**4)*(0.24+0.34*chip)+0.17*chip
      light=0.95+0.57*chip+grit*0.16+n*0.24
      s.rgb.map.with_index do |c,k|
        p=c.mix(tile[k],0.36)*light+0.067*s.grain
        grout=[0.12,0.089,0.067][k]+0.083*grit
        p=p-luster*0.13+luster*(0.39+p)*[1,0.94,0.73][k]-0.36*ridges
        p.mix(grout,(1-alpha)*0.6)
      end
    end
    1
  end
end
