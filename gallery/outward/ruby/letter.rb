# frozen_string_literal: true
class Atelier
  include Camera
  NAVY='153951'
  RED='bc3326'
  GILT='d99843'
  PAPER='f8e3b8'
  IVORY='fff2ca'

  # The four cut edges are actual semicircular bites. A shadow repeats the
  # same outer path, including every perforation, on the envelope beneath.
  def perforations
    m(-112,-70)
    16.times{|j|arc(-105+j*14,-70,3.73,PI,0)}
    l(112,-70)
    10.times{|j|arc(112,-63+j*14,3.73,-PI/2,-PI*1.5)}
    l(112,70)
    16.times{|j|arc(105-j*14,70,3.73,0,-PI)}
    l(-112,70)
    10.times{|j|arc(-112,63-j*14,3.73,PI/2,-PI/2)}
    z
  end

  def puffin_engraving
    box(-97,-56,194,112,linear(0,-55,0,28,'61869c','f3a16d','ffdf9c'))
    disk(-57,-23,22,'ffdfa1')
    polygon([[-97,-11],[-51,-6],[-24,9],[51,1],[74,-5],[98,-8],[98,37],[-97,37]],'4b7a83')
    box(-97,11,194,45,'107083')
    16.times{|i|segment(-91+9*i,14+i%4*5,-73+9*i,14+i%4*5,'f7cc7d',1.5)}
    # A little basalt sea arch with a stripe of the sunset on its crown.
    shape('304d60') do
      m(46,22);l(51,-3);l(60,-12);l(66,-10);l(73,-20)
      l(84,-16);l(89,4);l(98,15);l(98,22);l(82,22)
      c(81,-5,60,-5,61,22);z
    end
    path([[46,22],[51,-3],[60,-12],[66,-10],[73,-20],[84,-16]],'e8a15b',2.1)
    segment(46,22,62,22,'fff1c5',2.5)
    segment(81,22,95,22,'fff1c5',2.5)
    polygon([[-97,32],[-14,34],[38,31],[97,37],[97,56],[-97,56]],'667640')
    42.times do |j|
      x=-90+4.24*j
      segment(x,53,x-8,24+19*sin(7.3*j)**2,'c6ac57',2.1)
    end
    # Register eye, wing, bill and feet against the incoming coast view.
    at(-9.25,4.6,-0.09,0.612,0.742) do
      shadow='102236'
      [-11,17].each{|x|polygon([[x-4,28],[x+4,25],[x+6,36],[x+18,42],[x-8,40]],'e8541b')}
      shape(shadow) do
        m(-55,27);c(-40,16,-48,-11,-26,-14)
        c(-23,-46,-4,-52,10,-49)
        c(42,-45,34,-30,39,-5)
        c(44,15,28,33,11,35)
        c(-23,34,-31,28,-55,27)
      end
      curve('ffc278',2.4,-26,-14,-23,-46,-4,-52,10,-49)
      shape('fff4cd') do
        m(-6,-14);c(12,-3,23,1,32,-12)
        c(52,18,14,46,-20,32)
      end
      oval(5,-26,24,17,'fff0d1',nil,1,0.24)
      oval(13,-34,6,7,shadow)
      disk(15,-35,1.9,'fff5e2')
      shape('eb541e',shadow,2.3) do
        m(26,-36);c(44,-38,62,-25,63,-14)
        c(48,-8,26,-10,21,-16)
      end
      shape('2b4964') do
        m(27,-37);l(41,-30);l(34,-12);l(22,-17)
      end
      curve('ffc15a',3,48,-26,49,-21,46,-14,42,-11)
      disk(23,-14,4.1,'ec932d')
      4.times{|j|curve('425368',1.9,-12,1+4*j,-13,9+5*j,-28,16+3*j,-45,25+j)}
    end
    26.times do |j|
      x=-91+7.3*j
      y=30+18*sin(j*3.87)**2
      next if x.between?(-29,14) && y<41
      segment(x-3,54,x,y,'98ac55',1.3)
      disk(x,y,2.9,j.even? ? 'fca3aa' : 'd55783')
      disk(x-1,y-1,1.15,'ffe0c2')
    end
  end

  def postage(f,k)
    at(318,-167) do
      at(1.6,2.7){perforations;fill(alpha('452e1f',0.36))}
      perforations
      finish_path(linear(-86,-61,104,66,'fff4cf','f8e5ba','f2d2a1'),'b5966a',0.5)
      box(-102,-60.5,204,121,'244a51')
      box(-100.4,-59,200.8,118,nil,'fadd9a',0.65)
      [-1,1].each do |sign|
        38.times do |i|
          x=i*5.1-94.3
          oval(x,sign*56.96,2.8,1.38,nil,'fdb45d',0.64,sign*0.49)
        end
        21.times do |i|
          y=5*i-50
          oval(sign*98.5,y,1.22,2.71,nil,'eab76d',0.74,0.31)
        end
      end
      box(-96.7,-55.1,193.4,110.2,'f5d99e')
      box(-95.1,-53.8,190.2,107.6,'37616a')
      if f<43
        # Allow for a half pixel diagonal even at the smallest proof size.
        pad=3.2/k
        blend(:clear){box(-96+pad,-54+pad,192-2*pad,108-2*pad,'ffffff')}
      else
        save do
          rect(-94,-52.8,188,105.6);clip
          puffin_engraving
        end
      end
    end
  end

  def ink_mark
    at(251,-149,-0.19) do
      color=alpha('202635',0.83)
      [58,53,38].each_with_index{|r,j|ring(0,0,r,0,TAU,color,j==1 ? 1.5 : 3.1)}
      66.times do |j|
        a=j*TAU/66
        segment(*coords(0,0,42.1,a),*coords(0,0,47.7+1.57*cos(j*PI),a),color,1.72)
      end
      star(0,0,24,0.43,8,color)
      5.times do |j|
        y=-24+12*j
        path(samples(44){|u|[-51-179*u,y+5.6*sin(u*11)]},color,2.87)
      end
    end
  end

  def stem(a,b,v,d,weight)
    c0='215149'
    c1='75a06e'
    curve(c0,4.1*weight,*a,*b,*v,*d)
    11.times do |i|
      t=0.122+i*0.074
      x,y=bez(a,b,v,d,t)
      x2,y2=bez(a,b,v,d,t+0.01)
      side=i.odd? ? 1 : -1
      at(x,y,atan2(y2-y,x2-x)+side*0.72,weight*(1.07-0.46*t)) do
        shape(i%3==0 ? '447666' : c0,'274c43',1.5) do
          m(0,0);c(21,-19,40,-14,69,-3);c(50,6,19,13,0,0)
        end
        curve(c1,2.3,1,0,28,-5,43,-1,64,-3)
        4.times{|j|segment(12+9*j,-2,23+j*9,-10,c1,0.91)}
      end
    end
  end

  def poppy(x,y,k,a,main,shadow)
    at(x,y,a,k) do
      6.times do |i|
        at(0,0,TAU*i/6,1,0.91+0.12*sin(2.6*i)) do
          shape(radial(2,-72,70,main,shadow),'9d3b2e',1.03) do
            m(-1,1);c(-12,-19,-56,-35,-42,-56)
            c(-38,-73,-29,-60,-21,-67)
            c(-8,-81,16,-71,24,-68)
            c(48,-88,56,-46,34,-28)
            c(24,-19,15,-8,-1,1)
          end
          7.times do |j|
            q=(j-3)*9
            curve(alpha('ffca77',0.58),1.1,0,-6,0,-19,q,-28,q,-58)
          end
        end
      end
      disk(0,0,18,'112934','63232c',4.1)
      25.times do |j|
        p=coords(0,0,21+3.4*sin(54*j),TAU*j/25)
        segment(0,0,*p,'df8c3e',1)
        disk(*p,2.5,'feca55')
      end
      disk(0,0,7,'78733e','f6ce4c',2.4)
    end
  end

  def bouquet
    stem([-415,217],[-302,22],[-276,77],[-88,-81],0.77)
    stem([-421,185],[-340,69],[-403,64],[-350,-154],1.04)
    stem([-428,206],[-304,128],[-187,239],[-43,107],0.83)
    stem([-419,204],[-325,191],[-151,95],[89,89],0.74)
    stem([-297,123],[-244,64],[-149,73],[-216,-184],0.92)
    poppy(-335,-112,0.95,-0.11,'ed5233','9f1e20')
    poppy(-129,56,0.91,0.3,'f39127','bc3728')
    poppy(-266,47,1.19,0.12,'fd6648','a21928')
    poppy(-178,-129,0.64,0.7,'e76650','b92c31')
    poppy(-363,125,0.52,0.41,'eeb63b','c55131')
    [32,36,76,87,105,127,135].each_with_index do |u,i|
      oval(-101+u,-84-32*sin(i),4.2,8.2,'d65139',nil,1,0.73+i*0.24)
    end
  end

  def wax(x,y,k)
    at(x,y,0,k) do
      pts=samples(136){|u|coords(0,0,70+3*sin(32*PI*u)+1.7*sin(62*PI*u),TAU*u)}
      at(6,12){polygon(pts,alpha('57221d',0.38))}
      polygon(pts,radial(-23,-46,109,'ff9259','cb241b','7b0e17'),'681621',4)
      disk(0,0,56,linear(-14,-45,9,62,'7c171c','d63917','ff8749'),'fc6d31',4)
      disk(0,0,49,nil,'761923',3)
      16.times do |i|
        at(0,0,i*PI/8) do
          oval(0,-25,4.3,16.4,'ba2917','791623',2.1)
          curve('f9733b',2.1,-5,-31,-3,-41,-1,-43,1,-42)
        end
      end
      disk(0,0,14,'b31515','f45529',3)
      ring(0,0,62,-2.1,-1.42,'ffc27a',3)
    end
  end

  def envelope(f,k,back)
    ink='ba9563'
    box(-478,-269,960,540,'be8559','66422a',3)
    box(-480,-274,960,540,linear(-452,-268,412,337,'ffeabf','fff5dc','f3dba8'),ink,2)
    # Red and Prussian blue strips follow all four edges of the folded paper.
    [[0,-273,0,960],[0,265,PI,960],[479,-4,PI/2,537],[-479,-4,-PI/2,537]].each do |px,py,a,w|
      at(px,py,a) do
        ((w/38).floor-1).times do |j|
          u=-w/2+15+38*j
          polygon([[u,0],[u+24,0],[u+43,21],[u+19,21]],j.even? ? RED : NAVY)
        end
        segment(-w/2+25,25,w/2-25,25,'9b8a68',1.9)
        segment(-w/2+28,29,w/2-28,29,'fff2d4',2.2)
      end
    end
    if back
      polygon([[-451,232],[3,-67],[451,232]],linear(0,-68,0,232,'d6ae75','fff4d4'),'cd9a60',3.7)
      polygon([[-453,-236],[0,93],[453,-236]],linear(0,-236,0,103,'f2d199','ffebc8'),'af8656',4.7)
      segment(-449,-225,0,102,alpha('673d2c',0.36),9)
      segment(0,102,449,-225,alpha('673d2c',0.29),7)
      wax(0,56,1.11)
    else
      bouquet
      postage(f,k)
      ink_mark if f>=43
    end
  end
end
