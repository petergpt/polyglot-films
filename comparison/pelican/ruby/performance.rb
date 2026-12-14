# frozen_string_literal: true
class Express
  def scarf
    neckline=grid(:cravat,68,18,true,true) do |u,v|
      a=u*TAU;b=v*TAU
      h=0.071*sin(a+0.4)
      r=0.442+0.051*cos(b)+0.013*cos(b*3+a*2)+0.018*sin(2*a)
      [[0.027+r*cos(a),3.378+0.117*sin(b)+h,r*sin(a)],nil,blend(0xc0091a,0xfc3024,0.68+0.31*cos(b*3+a*2))]
    end
    put(neckline,WHITE,@silk)
    ball([-0.407,3.378,0.191],[0.171,0.149,0.145],@red,@silk,rz(0.498))
    2.times do |k|
      ribbon=grid(nil,13,56,false) do |u,v,i,j|
        w=2*u-1
        a=TAU*(v*1.07-1.347*@t+k*0.41)
        x=-0.434-v*(1.935-k*0.618)+0.087*w*v**6
        y=3.367+v*(0.289+0.169*k+0.361*@gust)+w*(0.103-0.025*k)
        y+=0.117*sin(a)*v**0.74+0.035*v*sin(2.52*a)+0.018*cos(w*PI)
        z=0.16+0.09*v*sin(a-0.56)+0.045*sin(w*PI+a)+0.154*v*k
        base=(j==48 || j==51 || j==50) ? 0xffdb87 : (k==0 ? 0xf92322 : 0xb91620)
        [[x,y,z],nil,mul(color(base),0.955+0.076*sin(w*PI+a))]
      end
      put(ribbon,WHITE,@silk)
    end
  end
  def foot(f,a)
    tip=0.035+0.026*sin(a+0.15)
    # Three load-bearing toes share a flexible membrane.
    web=grid(nil,18,13,false) do |u,v|
      w=u*2-1
      x=-0.119+v*(0.423-0.087*w*w-0.065*sin(w*PI)**2)
      z=(0.042+0.132*v)*w
      y=0.061+0.091*(1-v)**3+0.014*cos(w*TAU)-tip*v**4
      [[x,y,z],nil,blend(0xe85e16,0xffb32e,sat(0.182+0.56*v+0.16*cos(w*TAU)))]
    end
    put(web,WHITE,@web)
    [-1,0,1].each do |j|
      x=0.312-j.abs*0.087
      pipe(nil,[[-0.116,0.163,0.023*j,0.041],[-0.049,0.108,0.061*j,0.036],[0.108,0.082,0.124*j,0.031],[x-0.035,0.063,0.168*j,0.026],[x,0.057-tip,0.177*j,0.019],[x+0.014,0.05-tip,0.177*j,0.002]],@foot,@web,9,15)
    end
    ball([-0.119,0.161,0],[0.071,0.091,0.063],@foot,@web,I,16)
    pipe(:hindtoe,[[-0.12,0.157,0,0.031],[-0.174,0.129,0,0.024],[-0.224,0.069,0,0.008]],@foot,@web,8,12)
  end
  def leg(f)
    center,tilt,a=@pedals[f]
    hip=[-0.425,2.217+@bounce,f*0.407+0.03*sin(@theta)]
    heel=add(center,transform(rz(tilt),[-0.122,0.182,0]))
    axis=sub(heel,hip)
    reach=sqrt([0.01,0.887**2-0.25*dot(axis,axis)].max)
    joint=mad(blend(hip,heel,0.5),nrm([axis[1],-axis[0],0]),reach)
    joint[2]+=0.055*f
    upper=mad(hip,nrm(sub(hip,joint)),0.158)
    upper[2]-=0.037*f
    pipe(nil,[upper+[0.107],hip+[0.094],blend(hip,joint,0.52)+[0.068],joint+[0.058]],0xea731d,@web,16,14)
    ball(joint,[0.082,0.084,0.075],0xe76a1c,@web,I,18)
    pipe(nil,[joint+[0.057],blend(joint,heel,0.176)+[0.047],blend(joint,heel,0.76)+[0.045],heel+[0.059]],0xf98e21,@web,16,15)
    7.times do |i|
      collar(joint,heel,0.665+0.044*i,0.676+0.044*i,0.049+0.001*i,0xd65c16,@web)
    end
    sole=blend(hip,joint,0.492)
    pipe(nil,[upper+[0.213],hip+[0.222],blend(hip,sole,0.52)+[0.184],sole+[0.132],blend(hip,joint,0.579)+[0.047]],@white,@plume,22,16)
    9.times do |i|
      dir=transform(ry(i*TAU/9),Z)
      root=mad(hip,dir,0.19)
      toe=mad(blend(hip,joint,0.537+0.058*sin(i*3.51)),dir,0.124)
      feather(root,toe,0.074,dir,:down)
    end
    group(center,rz(tilt)){foot(f,a)}
  end
  def pelican
    duck=peak(3.031,3.324,3.823,@t)
    glance=peak(0.61,1.115,1.968,@t)
    fluster=peak(2.94,3.213,3.963,@t)
    @bounce=0.013*sin(@theta*2+0.62)-0.015*duck
    @head=[0.528+0.044*sin(@theta+0.45)-0.142*duck-0.069*@pride,
           3.964+0.026*sin(2*@theta-0.46)-0.152*duck+0.092*@pride,0.02*sin(@theta)]
    @breath=0.061*sin(1.75*@theta-1.263)+0.361*fluster+0.066*@open*sin(20*@t)
    @gape=0.104*peak(3.055,3.352,4.127,@t)+0.026*peak(1.026,1.297,1.638,@t)
    @look=0.364-0.756*glance-0.37*fluster+0.09*sin(@t*4.6)
    @gaze=0.081-0.098*sin(@t*3.1)-0.268*fluster-0.114*@pride
    @blink=peak(0.661,0.745,0.871,@t)+peak(3.226,3.302,3.455,@t)+peak(4.686,4.782,4.922,@t)
    @brow=0.092+0.087*sin(@t*4)-0.146*fluster+0.113*@pride
    bill_angle=0.032*sin(@theta+0.39)+0.019*sin(@theta*2)+0.066*glance-0.157*duck+0.161*@pride
    [1,-1].each{|f|leg(f)}
    tilt=0.018*sin(@theta)-0.044*duck+0.021*@pride
    lean=0.038*sin(@theta+0.48)+0.131*fluster*sin(@t*10.51)
    group([-0.576,2.05+@bounce,0],compose(rz(tilt),rx(lean))) do
      group([0.576,-2.05,0]) do
        body
        neck
        scarf
        wing(-1);wing(1)
        group(@head,compose(rz(bill_angle),ry(-0.161*glance-0.101*fluster))) {head}
      end
    end
  end
end
