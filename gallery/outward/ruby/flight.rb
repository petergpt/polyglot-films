# frozen_string_literal: true
class Atelier
  def contact_shadow(f)
    fade=1-smooth(54,65,f)
    10.times do |i|
      box(-469-i*3,-251-i*3,956+i*6,532+i*6,alpha(DARK,fade*0.116))
    end
  end

  def letter(f)
    x,y,k,a,pitch=card(f)
    if f<=57
      at(x,y,a,k){contact_shadow(f);envelope(f,k,false)}
    else
      at(x,y,a,k){contact_shadow(f)} if f<65
      paste(19)
    end
  end

  def lift(f)
    # After release the paper pitches and yaws in three dimensions. Project
    # the ray into paper space twice, first through the nominal plane, then
    # onto the shallow bend made by the air flowing past the long edges.
    x,y,k,a,pitch=card(f)
    bend=smooth(57,71,f)
    yaw=0.371*sin((f-57)*0.091)*bend
    cp,sp=cos(pitch),sin(pitch)
    cy,sy=cos(yaw),sin(yaw)
    flip=cp<0 ? -1 : 1
    cp=0.024*flip if cp.abs<0.024
    # Keep the ink resolution close to the projected footprint when the
    # thin edge turns towards the viewer, so the airmail stripes do not shimmer.
    source=17
    sx=(k*1.19).clamp(0.081,1.46)
    tex_y=sx*(0.187+0.813*cp.abs)
    layer(source){at(800,450,0,sx,tex_y){envelope(65,sx,cp<0)}}
    depth=1550.0/k
    shader(19) do |s|
      xx=s.x-x
      yy=s.y-y
      dx=(xx*cos(a)+yy*sin(a))/k
      dy=(-xx*sin(a)+yy*cos(a))/k
      den=(((depth*cy+dx*sy)*cp-dy*sp)*flip).max(0.023)*flip
      q=depth*cy*cp/den
      u=(dx*cy-depth*sy)*q+depth*sy
      bow=(1-(u/478).sq).sat*47.0*sin(0.198*f)*bend*sqrt(cp.abs)
      q=(depth*cy*cp+bow)/den
      u=(dx*cy-depth*sy)*q+depth*sy
      v=dy*q*cp+sp*((dx*sy+depth*cy)*q-depth*cy)
      su=u*sx+800
      sv=v*tex_y+450
      alpha=s.pixel(source,3,su,sv)
      value=0.987+0.13*sin(pitch)*u/480+0.061*bow/47-0.183*sp.abs
      s.rgb(source,su,sv).map{|ch|(ch*value).min(alpha)}+[alpha]
    end
  end

  def paper_bird(x,y,k,a,roll,seed)
    v=cos(roll)
    at(x,y,a,k) do
      transform(1,0.14*sin(roll*1.25),0.39*sin(roll),v.abs<0.018 ? 0.018 : v)
      curve_y=0.13*sin(roll+seed)
      p=lambda do |u,h|
        [u,h+curve_y*(1-u*u/10404.0)*78]
      end
      upper=samples(16){|u|p.call(-101+202*u,-55)}
      lower=samples(16){|u|p.call(-101+202*u,55)}
      polygon(upper+lower.reverse,linear(-94,-35,95,51,'f4c484','fff6dc','f8d398'),'884830',3.2)
      13.times do |j|
        [-54,47].each do |h|
          u=j*15-98
          polygon([p.call(u,h),p.call(u+9,h),p.call(u+13,h+7),p.call(u+4,h+7)],j.even? ? NAVY : RED)
        end
      end
      if v>0
        path([p.call(-98,51),p.call(0,-4),p.call(98,51)],'ac7042',3)
        polygon(upper+[p.call(2,15)],'f7d8a1','975732',2.1)
        disk(*p.call(1,14),12,RED,'7d2920',2)
        disk(*p.call(-2,12),5.3,'ee5e32')
      else
        polygon([p.call(47,-39),p.call(90,-39),p.call(89,-12),p.call(47,-12)],NAVY,PAPER,4)
        disk(*p.call(68,-24),8.3,GILT)
        oval(*p.call(43,-14),17,15,nil,alpha('281520',0.81),2.56)
        3.times{|j|segment(*p.call(-1,-20+6*j),*p.call(37,-20+6*j),NAVY,1.37)}
      end
    end
  end

  def post(f,close)
    25.times do |i|
      u=(f-48-i*3.54)/56.0
      next unless u>0 && u<1.46
      # Every letter originates beyond the edge of the camera. Three of the
      # nearer envelopes skim the glass before they are caught in the wake.
      side=i.even? ? -1 : 1
      foreground=[1,8,16].include?(i)
      next if close!=foreground
      angle=2.41*i+5.3*u
      radius=1094-811*smooth(-0.16,1.16,u)
      sweep=1+0.179*sin(angle)*smooth(0,0.41,u)
      x=805+side*radius*sweep+94*sin(angle+1.43)*u
      y=581+250*cos(angle)-289*u+133*sin(i)
      k=(0.47+0.68*exp(-1.69*u))*(1+0.39*sin(1.83*i))
      if foreground
        x+=side*(72+131*sin(4*u))
        y+=191
        k*=1.23
      end
      k*=smooth(1.46,0.89,u)
      next if k<=0.004
      paper_bird(x,y,k,0.59*sin(angle)+i*0.24,4.98*u+i*0.81,i)
    end
  end

  def draw(f)
    if f==0
      layer(0){}
      return 0
    end
    once(:noise) do
      noise(0,19,4,0.52,549)
      noise(1,4.5,3,0.52,492,0.49,0.19)
    end
    if f>52
      once(:coast){paint_channel}
      mist(f)
      lift(f) if f>57
    end
    layer(0) do
      if f>52
        paint('416e85')
        coast(f)
        post(f,false)
        letter(f) if f>=98
        biplane(f)
      else
        paint('352020')
      end
      if f<76
        [-1,1].each{|side|sliding_panel(f,side)}
      end
      letter(f) if f<98
      stamper(f)
      post(f,true) if f>60
    end
    shader(6) do |s|
      x,y=s.xy
      opacity=s.pixel(0,3)
      n=s.map(0)-0.5
      fine=s.map(1)-0.5
      grain=s.grain
      vignette=(x-756).sq*0.00000024+(y-396).sq*0.00000039
      glow=1.024+0.108*n+0.105*fine-vignette
      rgb=s.rgb.map{|p|(p*glow+0.044*grain*opacity).min(opacity)}
      rgb+[opacity]
    end
    6
  end
end
