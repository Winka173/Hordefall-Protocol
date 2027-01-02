extends "res://old/area_campus_kit.gd"
# The outer districts of Silent Campus: dormitories, the botany house, the
# playing field, the union and the sit-in, then what lies beyond the wall.
const GREENS=["5d7a36","6f8c3f","4a6630","86993f"]
const CLOTHS=["b9b7a8","a8b0b0","c4b9a0","9aa5a0"]

# ---- dormitories -----------------------------------------------------------
# Two blocks face the court. Mattresses lie heaped under the windows people
# jumped from, and knotted sheets hang down to them.
static func dorms(b):
	hall(b,Vector2(-118,-95),0.,Vector2(12.,4.4),3,"NORTH HALL",1)
	hall(b,Vector2(-131.4,-78),PI*.5,Vector2(6.4,3.2),3,"",4)
	# Washing line bridge between the two, from window to window.
	for k in 9:
		var u=(k+.5)/9.
		var q=Vector2(-128.4,-82).lerp(Vector2(-116,-90.4),u)
		var y=6.6-1.5*sin(u*PI)
		var g=Kit.hard(b,q,.59)
		g.box(Vector3(0,y,0),Vector3(1.7,.04,.04),"6c7274",Vector3(0,0,-.32*cos(u*PI)))
		if k%4!=2:g.box(Vector3(0,y-.55,0),Vector3(1.2,1.05,.04),CLOTHS[k%4],Vector3(.08*sin(k*2.),0,.05*sin(k*3.)))
	# The heap.
	var p=Vector2(-115,-87.2)
	for k in 17:
		var q=p+Vector2((k%6-2.5)*1.55+.3*sin(k*2.),.5*sin(k*3.7)+.3*(k/6))
		var g=Kit.cast(b,q,.4*sin(k*2.9))
		g.box(Vector3(0,.16+.3*(k/6),0),Vector3(1.9,.24,1.),["b7b2a0","8f9ba0","a59078"][k%3],Vector3(.14*sin(k*1.7),0,.16*cos(k*2.3)))
		for i in 3:g.box(Vector3((i-1)*.6,.29+.3*(k/6),0),Vector3(.1,.02,.98),"5c7484",Vector3(.14*sin(k*1.7),0,.16*cos(k*2.3)))
	b.low(p,0.,Vector2(5.,.9))
	# What followed them: desks, a television, chairs, a fridge.
	for v in [[-124,-84,.6,0],[-107,-83,1.4,1],[-121,-79,2.2,2],[-103,-76,.4,1]]:
		var q=Vector2(v[0],v[1])
		if not b.open(q,[.7,.5],v[2],.2):continue
		var g=Kit.hard(b,q,v[2])
		var old=P.turn(g,Vector3(0,.36,0),Vector3(1.5,.2,.1*v[3]))
		desk(g,v[3])
		g.frame=old
		b.low(q,v[2],Vector2(.62,.4))
	for v in [[-117,-81,.4],[-110,-80.6,1.8]]:
		var g=Kit.hard(b,Vector2(v[0],v[1]),v[2])
		g.box(Vector3(0,.32,0),Vector3(1.1,.62,.14),"24282a",Vector3(-.5,0,.1))
		g.box(Vector3(0,.35,.08),Vector3(.98,.5,.02),"4a5a62",Vector3(-.5,0,.1))
	for k in 6:lay(b,"stray %d"%(k%4),func(g):
		chair(g,0.,3+(k%4)*7)
		chair(g,.8,1+(k%4)*2),Vector2(-127+k*4.7,-75.5+2.2*sin(k*2.)),k*1.9)
	Kit.palisade(b,[[-93.6,-50],[-92.4,-62],[-91.6,-74],[-91.6,-90],[-93,-103]],[[8,5],[26,5],[42,4]])
	Kit.brick(b,[[-104,-49.6],[-118,-49.4],[-128,-53],[-137,-62],[-139,-70]],[[7,4],[20,5],[38,5]],true,"74604f")
	Kit.words(b,Vector2(-108,-70.4),0.,"JUMP HERE","b0563f",1.7)
	Kit.arrow(b,Vector2(-115,-73),PI)
	Kit.pylon(b,Vector2(-95.6,-66),.4,"RESIDENCES","flats",4.4)
	Kit.manhole(b,Vector2(-121,-65))
	Kit.kerb(b,[[-133,-66],[-112,-64],[-94,-64]],[[20,4]])

# A block of rooms nobody can enter, three floors, deck access and open windows.
static func hall(b,p,yaw,half,floors,text,seed_):
	var look=Kit.LOOKS.flats
	var g=Kit.cast(b,p,yaw)
	var high=.5+floors*2.9
	g.box(Vector3(0,.25,0),Vector3(half.x*2.+.4,.5,half.y*2.+.4),"7a7871")
	g.box(Vector3(0,high*.5,0),Vector3(half.x*2.-.2,high,half.y*2.-.2),look[1])
	var n=maxi(2,roundi(half.x/3.2))
	for f in floors:
		var low=.5+f*2.9
		for i in n:
			var w=half.x*2./n
			Kit.bays(g,Vector3((i+.5)*w-half.x,0,half.y),0.,w,["wwb","wbw","www"][(f+i+seed_)%3] if f or i!=n/2 else "wdw",look,f*3+i+seed_,low,low+2.8)
			Kit.bays(g,Vector3((i+.5)*w-half.x,0,-half.y),PI,w,"www",look,f+i,low,low+2.8)
		for s in [-1,1]:Kit.bays(g,Vector3(s*half.x,0,0),s*PI*.5,half.y*2.-.2,"#w#" if half.y<4. else "w##w",look,f+s+seed_,low,low+2.8)
		# Balconies with bars, some hung with bedding, one torn off.
		if f:
			for i in n*2:
				var x=(i+.5)*half.x/n-half.x
				if (i*3+f*5+seed_)%7==0:
					g.box(Vector3(x,low-.2,half.y+.5),Vector3(1.9,.14,1.),"8d8a80",Vector3(0,0,.5))
					continue
				g.box(Vector3(x,low+.02,half.y+.55),Vector3(2.,.14,1.1),"a5a296")
				g.box(Vector3(x,low+.95,half.y+1.06),Vector3(2.,.06,.05),"5f6669")
				for k in 6:g.box(Vector3(x+(k-2.5)*.38,low+.5,half.y+1.06),Vector3(.035,.9,.035),"5f6669")
				if (i+f+seed_)%3==0:g.box(Vector3(x+.2,low+.55,half.y+1.12),Vector3(1.1,.85,.05),CLOTHS[(i+f)%4],Vector3(.05,0,.03))
	# Knotted sheets from the top floor.
	for i in 3:
		if half.x<8. and i:break
		var x=-half.x*.55+i*half.x*.5+.6
		for k in int(high/1.1)-1:g.solid(Vector3(x+.12*sin(k*2.+i),high-1.4-k*1.05,half.y+1.2),Vector3(.24,1.1,.16),CLOTHS[(k+i)%4],.6,Vector3(0,0,.12*sin(k*3.)),6)
	g.box(Vector3(0,high+.06,0),Vector3(half.x*2.-.2,.12,half.y*2.-.2),"74756f")
	for s in [-1,1]:
		g.box(Vector3(0,high+.3,s*half.y),Vector3(half.x*2.+.2,.6,.2),look[2])
		g.box(Vector3(s*half.x,high+.3,0),Vector3(.2,.6,half.y*2.),look[2])
	Kit.unit(g,Vector3(-half.x*.4,high+.1,-.6),1.1)
	g.box(Vector3(half.x*.45,high+.9,-.4),Vector3(2.6,1.7,2.2),look[0])
	b.wall(p,yaw,half+Vector2(.15,.15))
	if not text:return
	# One letter on each sheet, painted in a hurry.
	var say="214 ALIVE"
	for i in say.length():
		if say[i]==" ":continue
		var x=(i-4)*1.5
		g.box(Vector3(x,6.2+.1*sin(i*2.),half.y+1.2),Vector3(1.36,1.6,.05),CLOTHS[i%4],Vector3(.04*sin(i*3.),0,.05*sin(i*2.)))
		plate(b,Vector3(p.x+x,6.2+.1*sin(i*2.),p.y+half.y+1.24),say[i],"7a2c24",.018)
	g.box(Vector3(0,3.1,half.y+1.5),Vector3(4.6,.3,3.),look[2])
	plate(b,Vector3(p.x,3.1,p.y+half.y+3.02),text,"4b4f48",.0045)

# ---- botany ----------------------------------------------------------------
# The glass house was too small. Something green pushed through the panes and
# went on across the yard.
static func leaf(g,at,dir,long,tint):
	g.leaf(true)
	# One blade: a broad kite that rises, then droops.
	var side=Vector3(-dir.z,0,dir.x)
	var mid=at+dir*long*.45+Vector3.UP*long*.3
	var tip=at+dir*long+Vector3.DOWN*long*.02
	var c=Color(tint)
	for s in [-1.,1.]:
		var wing=mid+side*s*long*.24-Vector3.UP*long*.07
		var row=[g.frame*at,g.frame*wing,g.frame*mid,g.frame*tip]
		for t in [[0,1,2],[1,3,2],[2,1,0],[2,3,1]]:g.tri(row[t[0]],row[t[1]],row[t[2]],c.darkened(.14 if s>0. else 0.))
	g.rod(at,mid,.03*long,c.lightened(.15),.5,4)
	g.rod(mid,tip,.018*long,c.lightened(.15),.3,4)
	g.leaf(false)

static func plant(g,n,k=1.):
	for i in 9:
		var a=i*2.4+n
		leaf(g,Vector3(0,.1*(i/3),0),Vector3(cos(a),0,sin(a)),(1.5-.1*i)*k,GREENS[(i+n)%4])
	g.solid(Vector3(0,.5*k,0),Vector3(.5,1.,.5)*k,"7a4a5a",.3,Vector3(0,n,0),7)
	for i in 3:g.solid(Vector3(.14*sin(i*2.)*k,(1.+.16*i)*k,.14*cos(i*2.)*k),Vector3(.26,.3,.26)*k,"a8506a",.5,Vector3.ZERO,7)

static func vine(b,points,n):
	var v=Kit.along(points,1.6)
	for i in v.size():
		var q=v[i][0]+Vector2(0,.5*sin(i*1.7+n))
		var g=Pine.earth(b,q,v[i][1])
		var r=.2*(1.-.7*float(i)/v.size())
		g.rod(Vector3(-.9,r+.1*sin(i*2.),.3*sin(i*1.3)),Vector3(.9,r+.1*sin(i*2.+2.),.3*sin(i*1.3+1.3)),r,"55632f",1.,6)
		for k in 3:
			var a=k*2.1+i
			leaf(g,Vector3((k-1)*.5,r,0),Vector3(cos(a),0,sin(a)),.7+.35*sin(i+k),GREENS[(i+k)%4])

static func botany(b):
	var p=Vector2(105,-106)
	var hx=15.
	var hz=6.
	var g
	# Brick foot with doors in the long sides; the short ends stand open.
	for s in [-1,1]:
		for v in Kit.along([p+Vector2(-hx,s*hz),p+Vector2(hx,s*hz)],2.5):
			if Kit.gap(v[2],v[3],[[7.5,3.],[22.5,3.]] if s>0 else [[15,3.]]):continue
			g=shells(b,v[0])
			g.box(Vector3(0,.45,0),Vector3(v[3],.9,.4),BRICK)
			Kit.cast(b,v[0]).box(Vector3(0,.95,0),Vector3(v[3],.12,.56),STONE)
			b.low(v[0],0.,Vector2(v[3]*.5,.22))
	# Ribs of the vault. The ones over the great plant have been forced apart.
	for i in 11:
		var x=-hx+i*3.
		g=Kit.hard(b,p+Vector2(x,0))
		var burst=1.+(.5 if i in [5,6] else 0.)
		var last=null
		for k in 11:
			var a=k*PI/10.
			var q=Vector3(.6*sin(i*3.)*float(burst>1.)*sin(a),.9+4.4*sin(a)*(1.12 if burst>1. else 1.),-cos(a)*hz)
			if last!=null and not (i==7 and k in [6,7,8]):g.rod(last,q,.06,"c6cbc4",1.,4)
			last=q
		if i==10:continue
		for k in 10:
			var a=(k+.5)*PI/10.
			var y=.9+4.4*sin(a)
			g.rod(Vector3(0,.9+4.4*sin(k*PI/10.),-cos(k*PI/10.)*hz),Vector3(3.,.9+4.4*sin(k*PI/10.),-cos(k*PI/10.)*hz),.03,"b4bab3",1.,4)
			# Panes stay mostly on the far side, so one sees who is inside.
			var share=.86 if k<4 else (.1 if k<8 else .3)
			if i in [4,5,6] and k>1:share=.0
			if Kit.wear(Vector2(i*1.3,k*2.1),3.)<share:
				var slope=Vector3(0,4.4*cos(a),hz*sin(a)).normalized()
				g.box(Vector3(1.5,y,-cos(a)*hz),Vector3(2.8,.03,1.5),Color(["6f8f8a","7f9d95","5f807c"][(i+k)%3]),Vector3(-atan2(slope.y,slope.z),0,0))
	# Planting tables in two rows, then the plant.
	for i in 6:
		for s in [-1,1]:
			var q=p+Vector2(-12.6+i*5.,s*2.7)
			if absf(q.x-p.x)<4. or not b.open(q,[1.5,.6],0.,.1):continue
			g=Kit.hard(b,q)
			g.box(Vector3(0,.8,0),Vector3(3.,.12,1.2),"8d8a78")
			for x in [-1.2,1.2]:g.box(Vector3(x,.4,0),Vector3(.1,.8,1.),"6c7274")
			b.low(q,0.,Vector2(1.5,.6))
			g=Pine.earth(b,q)
			for k in 5:
				var old=Kit.turned(g,Vector3((k-2)*.58,.86,.14*sin(k*2.+i)),k*1.3)
				g.solid(Vector3(0,.1,0),Vector3(.34,.22,.34),"8a4f38",1.2,Vector3.ZERO,7)
				for m in 4:leaf(g,Vector3(0,.2,0),Vector3(cos(m*1.6),0,sin(m*1.6)),.34+.06*(k%3),GREENS[(m+k+i)%4])
				g.frame=old
	var core=p+Vector2(1.6,0)
	g=Pine.earth(b,core)
	for k in 7:
		var a=k*TAU/7.
		g.rod(Vector3(cos(a)*1.9,0,sin(a)*1.5),Vector3(.3*cos(a),2.6+.3*(k%2),.3*sin(a)),.42,"5a6330",.55,7)
	g.solid(Vector3(0,3.6,0),Vector3(1.9,2.6,1.9),"6b7436",.6,Vector3(0,0,.1),9)
	for k in 16:
		var a=k*2.4
		leaf(g,Vector3(cos(a)*.6,3.2+.2*k,sin(a)*.6),Vector3(cos(a),.1,sin(a)).normalized(),4.2-.12*k,GREENS[k%4])
	g.solid(Vector3(.2,6.9,0),Vector3(2.2,1.8,2.2),"94455f",.5,Vector3(.2,0,.2),9)
	for k in 7:g.solid(Vector3(.2+cos(k*.9)*1.1,7.3,sin(k*.9)*1.1),Vector3(.9,.2,1.3),"b5607a",.3,Vector3(.5,-k*.9+PI*.5,0),6)
	b.low(core,0.,Vector2(1.6,1.5))
	shine(b,core,0.,func(g2):
		for k in 9:g2.solid(Vector3(cos(k*2.4)*(.5+.16*k),7.2-.1*k,sin(k*2.4)*(.5+.16*k)),Vector3(.18,.24,.18),"d6e27a",.5,Vector3.ZERO,6))
	vine(b,[[104,-100],[101,-96],[93,-92],[86,-91]],1)
	vine(b,[[108,-100],[114,-96],[121,-95],[127,-90]],2)
	vine(b,[[106,-100],[107,-94],[105,-88]],3)
	vine(b,[[90,-107],[84,-109],[80,-106]],4)
	vine(b,[[120,-107],[126,-108],[129,-103]],5)
	for v in [[96,-97.6],[113.6,-93],[100.6,-91.4],[121,-99.4],[84,-95.6],[110,-88.4]]:
		var q=Vector2(v[0],v[1])
		if not b.open(q,[.5,.5],0.,.1):continue
		lay(b,"bloom %d"%(int(v[0])%3),func(g2):plant(g2,int(v[0])%3,1.25),q,v[0],"stock")
		b.low(q,0.,Vector2(.4,.4))
	# The wash-down everybody ran for.
	var w=Vector2(128.6,-94.4)
	g=Kit.hard(b,w)
	for s in [-1,1]:P.tube(g,[Vector3(s*1.,0,0),Vector3(s*1.,2.5,0),Vector3(0,2.7,0)],.06,Kit.YELLOW)
	g.solid(Vector3(0,2.5,0),Vector3(.7,.2,.7),"9aa19f",.4,Vector3(PI,0,0),10)
	g.box(Vector3(0,.04,0),Vector3(2.4,.06,1.8),"5b625f")
	Kit.chain(b,[[79,-89],[77.6,-104],[86,-119],[96,-123]],[[6,5],[24,5]],false,.3)
	Kit.chain(b,[[112,-125],[126,-119],[131,-106],[130,-90]],[[8,4],[24,4],[38,4]],false,.3)
	Kit.hatch(b,Vector2(121,-89.4),0.,Vector2(4.,1.2),Kit.YELLOW)
	Kit.words(b,Vector2(92,-89.4),0.,"DO NOT WATER","b0563f",1.3)
	Kit.tape(b,[[88,-94],[95,-90.6],[104,-86.6]])
	Kit.pylon(b,Vector2(74,-90.6),.2,"BOTANY","lab",4.8)
	Kit.drain(b,Vector2(82,-90.6),Vector2(98,-90.6))

# ---- staff cars ------------------------------------------------------------
static func cars(b):
	for v in [[122,-75.6,0.,7,.5],[126,-62,PI,8,.42],[121,-46,0.,5,.5]]:Kit.parking(b,Vector2(v[0],v[1]),v[2],v[3],v[4])
	for v in [[138,-69,PI*.5],[116,-69,PI*.5],[118,-54,-PI*.5]]:Kit.arrow(b,Vector2(v[0],v[1]),v[2])
	Kit.chain(b,[[111,-81],[111,-62],[112,-42]],[[8,5],[26,5]],false,.2)
	Kit.brick(b,[[113,-40.4],[124,-39.6],[136,-41]],[[14,5]])
	Kit.booth(b,Vector2(109.6,-53.6),-PI*.5,4.4,1.05,"STAFF")
	Kit.island(b,Vector2(138,-55),PI*.5,Vector2(3.,1.1),2)
	Kit.words(b,Vector2(128,-51.6),0.,"PICK UP POINT",Kit.YELLOW,1.7)
	Kit.hatch(b,Vector2(124,-57),0.,Vector2(4.4,2.2),Kit.YELLOW)

# ---- the field -------------------------------------------------------------
# The dead of the first week lie between the yard lines. The board still counts.
static func mound(g,n):
	g.solid(Vector3(0,.14,0),Vector3(.95,.32,2.),["6f563c","63492f","79603f"][n%3],.55,Vector3(0,.06*sin(n*2.),0),8)
	if n%6==5:
		for k in 3:g.box(Vector3(sin(k*3.)*.3,.32,-.4+k*.4),Vector3(.3,.05,.18),"cfc7ae",Vector3(0,k,.1))
	g.box(Vector3(0,.5,-1.08),Vector3(.08,1.02,.06),"b9a27a",Vector3(0,0,.1*sin(n*3.)))
	g.box(Vector3(.02,.74,-1.08),Vector3(.56,.09,.06),"b9a27a",Vector3(0,0,.1*sin(n*3.)))
	if n%4==1:g.solid(Vector3(.0,.98,-1.08),Vector3(.32,.24,.36),["8a4a36","46566a"][n%2],.6,Vector3.ZERO,8)

static func field(b,plan):
	var c=plan.FIELD
	# Lanes of the track.
	for r in [17.,18.7,20.4,21.8]:
		var line=plan.ring(c,20.,r,12)
		line.append(line[0])
		for v in Kit.along(line,2.6):
			if b.area.road_gap(v[0])<.2 or Kit.wear(v[0],7.)<.07:continue
			Kit.cast(b,v[0],v[1]).box(Vector3(0,.02,0),Vector3(v[3]-.05,.02,.09),Color(Kit.PAINT).darkened(.18*Kit.wear(v[0])))
	for i in 11:
		var x=c.x-25.+i*5.
		for j in 6:
			if Kit.wear(Vector2(x,j),3.)<.1:continue
			Kit.cast(b,Vector2(x,c.y-13.5+j*5.4)).box(Vector3(0,.02,0),Vector3(.14,.02,5.3),Color("d8d4c4").darkened(.12*Kit.wear(Vector2(j,x))))
	for s in [-1,1]:
		for v in Kit.along([[c.x-25.,c.y+s*16.2],[c.x+25.,c.y+s*16.2]],2.5):Kit.cast(b,v[0]).box(Vector3(0,.02,0),Vector3(v[3],.02,.14),"d0ccbc")
		# Goal posts, one bent over.
		var q=c+Vector2(s*29.4,0)
		var g=Kit.hard(b,q)
		var lean=.5 if s<0 else 0.
		g.rod(Vector3.ZERO,Vector3(-s*.8,2.6,0),.12,Kit.YELLOW,1.,7)
		g.rod(Vector3(-s*.8,2.6,-2.6),Vector3(-s*.8,2.6,2.6),.08,Kit.YELLOW,1.,6)
		for z in [-2.6,2.6]:g.rod(Vector3(-s*.8,2.6,z),Vector3(-s*.8+lean*2.,6.6-lean*3.*float(z>0.),z),.07,Kit.YELLOW,1.,6)
		b.wall(q,0.,Vector2(.25,.25))
	# Rows between the lines, five yards each. The last ones are still open.
	for i in 6:
		for j in 6:
			var q=Vector2(c.x-27.5+i*5.+.2*sin(j*3.+i),c.y-12.8+j*5.1)
			if i==5 and j>2:continue
			for s in [-1,1]:
				var at=q+Vector2(s*.95,.0)
				if Kit.wear(at,4.1)<.08 or not b.open(at,[.5,1.],0.,.0):continue
				lay(b,"mound %d"%((i*5+j*3+int(s>0))%12),func(g):mound(g,(i*5+j*3+int(s>0))%12),at,0.,"stock")
	for j in 3:
		var q=Vector2(c.x-1.6,c.y+2.6+j*5.1)
		var g=Pine.earth(b,q)
		g.box(Vector3(0,.02,0),Vector3(1.1,.03,2.1),"1f1914")
		for k in 5:g.solid(Vector3(.95,.2,-.8+k*.42),Vector3(.8,.5,.6),["7a5f42","6a4f35"][k%2],.5,Vector3(0,k,0),7)
		if j<2:Kit.cast(b,q+Vector2(2.4,0)).solid(Vector3(0,.2,0),Vector3(.62,.36,1.9),CLOTHS[j],.6,Vector3.ZERO,8)
	# Two stands on the avenue side with a way through between them.
	for s in [-1,1]:stand(b,Vector2(c.x+s*13.6,57.6),10.2,s)
	board(b,Vector2(-137,60.6),.25)
	for v in [[-141,66],[-52,66.6],[-137.6,106.4],[-57,106.6]]:
		var q=Vector2(v[0],v[1])
		if not b.open(q,[.4,.4],0.,.1):continue
		var g=Kit.hard(b,q)
		g.box(Vector3(0,.4,0),Vector3(.9,.8,.9),"8f8e88")
		g.rod(Vector3.ZERO,Vector3(0,9.4,0),.17,"8b9092",.6,8)
		var side=1. if v[0]<c.x else -1.
		for k in 6:g.box(Vector3((k%3-1)*.75,8.9+.6*(k/3),.24),Vector3(.62,.5,.3),"d8d6c4" if (k+int(v[0]))%4 else "2b2e30",Vector3(.4,side*.5,0))
		b.wall(q,0.,Vector2(.45,.45))
		light(b,"flood",q,side*.8 if v[1]<c.y else side*2.4)
	Kit.chain(b,[[-146,56],[-150,80],[-140,104],[-122,116]],[[14,5],[40,5],[62,4]],false,.15)
	Kit.chain(b,[[-74,116.6],[-60,107],[-47,88],[-46,60]],[[10,4],[30,5],[52,5]],false,.15)
	Kit.words(b,Vector2(-97,61.6),0.,"HOME OF THE HERONS",Kit.PAINT,1.4)
	Kit.brick(b,[[-140,41],[-131,41]])
	Kit.brick(b,[[-113,41.4],[-96,41.4]],[[8,4]])
	Kit.parking(b,Vector2(-107,33),0.,4,.5)

static func stand(b,p,hx,s):
	# Seven steps up towards the avenue, plank seats, a rail at the back.
	var g=Kit.cast(b,p)
	for k in 6:
		g.box(Vector3(0,.22+.21*k,2.2-k*.82),Vector3(hx*2.,.44+.42*k,.84),["97968f","8d8c85"][k%2])
		for i in int(hx/1.3):
			var x=(i+.5)*2.6-hx+.2
			if Kit.wear(Vector2(x+p.x,k),2.)<.14:continue
			g.box(Vector3(x,.52+.42*k,2.1-k*.82),Vector3(2.4,.07,.4),["7e4a3a","39465a","8d8a78"][(i+k)%3])
	var h=Kit.hard(b,p)
	for i in 9:h.rod(Vector3((i-4)*hx*.25,2.6,-2.2),Vector3((i-4)*hx*.25,3.7,-2.2),.04,Kit.STEEL,1.,4)
	for y in [3.1,3.7]:h.rod(Vector3(-hx,y,-2.2),Vector3(hx,y,-2.2),.035,Kit.STEEL,1.,4)
	# A blanket, a drum of the band, somebody's flag.
	g.solid(Vector3(s*4.,1.25,.6),Vector3(1.5,.1,.9),"7a4438",.8,Vector3(0,.3,0),7)
	g.solid(Vector3(-s*3.,1.7,-.4),Vector3(.8,.6,.8),"c9c4b2",1.,Vector3(.4,0,.2),12)
	g.solid(Vector3(-s*3.,1.7,-.4),Vector3(.84,.34,.84),"8a3f34",1.,Vector3(.4,0,.2),12)
	b.wall(p,0.,Vector2(hx,2.65))

static func board(b,p,yaw):
	var g=Kit.hard(b,p,yaw)
	for s in [-1,1]:
		g.box(Vector3(s*3.,2.,0),Vector3(.3,4.,.3),"6c7274")
		b.wall(off(p,yaw,s*3.,0),yaw,Vector2(.2,.2))
	g.box(Vector3(0,4.6,0),Vector3(8.4,3.4,.4),"2e4438")
	g.box(Vector3(0,6.5,0),Vector3(8.4,.5,.5),"c39a37")
	g.box(Vector3(0,3.6,.22),Vector3(8.,.08,.04),"d8d2bd")
	var turn=Basis(Vector3.UP,yaw)
	for v in [["HOME",-2.3,5.7,"d8d2bd",.012],["DEAD",2.2,5.7,"d8d2bd",.012],["00",-2.3,4.5,"ffb35c",.022],["1214",2.2,4.5,"ff7a4a",.022],["4TH  00:00",0.,3.25,"d8d2bd",.007]]:
		plate(b,Vector3(p.x,0,p.y)+turn*Vector3(v[1],v[2],.25),v[0],v[3],v[4],yaw)
	light(b,"flood",off(p,yaw,0,-2.),yaw)

# ---- the union -------------------------------------------------------------
static func bike(g,x,tint,lean=0.,turn=0.,y=0.):
	var old=P.turn(g,Vector3(x,y,0),Vector3(0,turn,lean))
	for z in [-.52,.52]:
		P.ring(g,Vector3(0,.34,z),.32,.035,"26282a",9,Vector3.RIGHT,0.,TAU,3)
		for k in 2:g.box(Vector3(0,.34,z),Vector3(.012,.6,.02),"8b9092",Vector3(k*PI*.5+.4,0,0))
	for v in [[[0,.34,-.52],[0,.78,-.2]],[[0,.34,-.52],[0,.34,-.05]],[[0,.34,-.05],[0,.8,-.2]],[[0,.34,-.05],[0,.8,.34]],[[0,.76,-.18],[0,.82,.34]],[[0,.98,.32],[0,.34,.52]]]:
		g.rod(Vector3(v[0][0],v[0][1],v[0][2]),Vector3(v[1][0],v[1][1],v[1][2]),.028,tint,1.,4)
	g.box(Vector3(0,.86,-.24),Vector3(.13,.06,.27),"26282a")
	g.rod(Vector3(-.24,.99,.32),Vector3(.24,.99,.32),.022,"8b9092",1.,4)
	g.frame=old

const PAINTS=["8a4a3a","46606a","8d8a7c","4f6a52","a08542","5a4f66"]
static func rack(g,n):
	for z in [-.3,.3]:g.rod(Vector3(-1.9,.42,z),Vector3(1.9,.42,z),.03,"8b9092",1.,5)
	for s in [-1,1]:g.box(Vector3(s*1.9,.22,0),Vector3(.06,.44,.7),"8b9092")
	for i in 6:
		if (i*3+n)%5==4:continue
		bike(g,(i-2.5)*.62,PAINTS[(i+n)%6],.08*sin(i*3.+n)+(.9 if (i+n*2)%9==5 else 0.))

# A wall of chained bicycles, two and three high.
static func tangle(g,n):
	for i in 4:bike(g,(i-1.5)*.6,PAINTS[(i*2+n)%6],.35*sin(i*2.+n),PI*.5+.4*sin(i*3.+n),0.)
	for i in 3:bike(g,(i-1)*.7,PAINTS[(i+n+3)%6],.9*sin(i*3.+n),PI*.5+.6*sin(i*2.+n*2.),.62)
	P.tube(g,[Vector3(-1.2,.5,.2),Vector3(-.5,.8,-.2),Vector3(.2,.55,.25),Vector3(.8,.9,-.1),Vector3(1.2,.5,.2)],.03,"c39a37",4)

static func bike_wall(b,points,gaps):
	for v in Kit.along(points,2.3):
		if Kit.gap(v[2],v[3],gaps) or not Kit.fits(b,v[0],v[3]*.42,v[1]):continue
		var n=int(v[2]*1.3)%3
		lay(b,"tangle %d"%n,func(g):tangle(g,n),v[0],v[1])
		b.low(v[0],v[1],Vector2(v[3]*.5,.55))

static func canteen(b,r,p,yaw,half):
	for i in 2:
		for j in 2:
			var q=off(p,yaw,(i*2-1)*half.x*.48,(j*2-1)*1.35-.3)
			if not b.open(q,[.9,.6],yaw,.6) or Kit.wear(q,3.)<.1:continue
			lay(b,"table",func(g):table(g),q,yaw+.2*sin(i*3.+j*2.+r))
			b.low(q,yaw,Vector2(.85,.5))
	if r!=1:return
	# The counter, with trays still on the rails.
	var c=off(p,yaw,0,-half.y+1.)
	if not b.open(c,[2.,.4],yaw,.1):return
	var g=Kit.hard(b,c,yaw)
	g.box(Vector3(0,.5,0),Vector3(4.2,1.,.7),"9aa19f")
	g.box(Vector3(0,1.04,.1),Vector3(4.4,.08,1.),"b7bbb5")
	for k in 5:g.box(Vector3((k-2)*.8,1.12,.2),Vector3(.5,.04,.36),["8a5a48","46606a"][k%2],Vector3(0,.2*sin(k*3.),0))
	b.low(c,yaw,Vector2(2.1,.4))

static func table(g):
	g.box(Vector3(0,.74,0),Vector3(1.6,.07,.86),"a59c86")
	g.box(Vector3(0,.37,0),Vector3(.16,.74,.5),"565c5e")
	for s in [-1,1]:
		for i in 2:
			g.solid(Vector3((i-.5)*.8,.44,s*.74),Vector3(.38,.06,.38),["8a4a3a","46606a"][i],1.,Vector3.ZERO,8)
			g.rod(Vector3((i-.5)*.8,.42,s*.74),Vector3(0,.12,s*.2),.03,"565c5e",1.,4)
	g.box(Vector3(.3,.8,.1),Vector3(.36,.04,.28),"c9c4b2",Vector3(0,.3,0))
	g.solid(Vector3(-.4,.84,-.1),Vector3(.1,.16,.1),"b0563f",1.,Vector3.ZERO,6)

static func umbrella(g,n):
	g.solid(Vector3(0,.1,0),Vector3(.7,.2,.7),"7a7871",.8,Vector3.ZERO,8)
	var old=P.turn(g,Vector3.ZERO,Vector3(.06*n,0,.1*(n-1)))
	g.rod(Vector3(0,.1,0),Vector3(0,2.5,0),.035,"8b9092",1.,5)
	g.solid(Vector3(0,2.46,0),Vector3(3.,.6,3.),["8a4a3a","46606a","a08542"][n%3],.05,Vector3.ZERO,8)
	g.frame=old

static func union(b):
	# Row upon row, every one still locked.
	for j in 3:
		for i in 4:
			var q=Vector2(20.4+i*4.7,59.+j*4.6)
			if b.area.road_gap(q)<1.2 or not b.open(q,[1.9,.6],0.,.1):continue
			lay(b,"rack %d"%((i+j*2)%4),func(g):rack(g,(i+j*2)%4),q,.0)
			b.low(q,0.,Vector2(1.95,.5))
	bike_wall(b,[[14.6,53.6],[26,53.4],[39,54.4]],[[8,3.4],[20,2.6]])
	bike_wall(b,[[70,56.4],[84,56],[101,55.8]],[[9,3.4],[24,3.4]])
	bike_wall(b,[[101.6,58],[101.6,76]],[[9,4]])
	# Terrace: tables under umbrellas, looking at the avenue.
	for v in [[74,60,0],[79,71.4,1],[93,72.6,2],[97,63.4,0],[74,70,2]]:
		var q=Vector2(v[0],v[1])
		if not b.open(q,[.9,.7],0.,.3):continue
		lay(b,"table",func(g):table(g),q,v[0])
		lay(b,"umbrella %d"%v[2],func(g):umbrella(g,v[2]),q,v[0])
		b.low(q,v[0],Vector2(.85,.55))
	# Advertising column with the timetable and the missing.
	var p=Vector2(66.6,58)
	if b.open(p,[.7,.7],0.,.1):
		var g=Kit.cast(b,p)
		g.solid(Vector3(0,1.5,0),Vector3(1.4,3.,1.4),"6f7a6c",1.,Vector3.ZERO,12)
		g.solid(Vector3(0,3.3,0),Vector3(1.8,.7,1.8),"4a5a52",.2,Vector3.ZERO,12)
		for k in 14:
			var a=k*2.4
			g.box(Vector3(sin(a)*.71,.8+.13*k,cos(a)*.71),Vector3(.42,.52,.02),["cfc7ae","b9b4a0","c4b088"][k%3],Vector3(0,a,.1*sin(k*3.)))
		b.wall(p,0.,Vector2(.7,.7))
	Kit.pylon(b,Vector2(40.4,57.6),-.15,"UNION","office",5.2)
	Kit.tactile(b,Vector2(-12,53.6),Vector2(4,53.6))
	Kit.zebra(b,Vector2(12,49),0.,5.,7.)
	Kit.words(b,Vector2(28,75.6),0.,"CYCLES ONLY",Kit.PAINT,1.2)
	Kit.island(b,Vector2(56,77.6),0.,Vector2(4.4,.9),2)
	Kit.brick(b,[[24,90.4],[44,92.4],[64,95]],[[12,5],[30,4]])
	Kit.bollards(b,Vector2(4,53.6),Vector2(4,53.6),1.7)
	Kit.brick(b,[[-32,54],[-20,54]],[[6,4]])
	Kit.palisade(b,[[-30,58],[-30,84],[-26,100]],[[12,5],[34,5]])

# ---- the sit-in ------------------------------------------------------------
# Students pulled the founder off his plinth and camped around what was left.
static func dome(g,tint,n):
	var c=Color(tint)
	g.solid(Vector3(0,.5,0),Vector3(2.7,1.,2.5),c,.72,Vector3(0,.2*n,0),8)
	g.solid(Vector3(0,1.15,0),Vector3(1.95,.4,1.8),c.lightened(.07),.5,Vector3(0,.2*n,0),8)
	for k in 2:
		var a=k*PI*.5+.2*n
		P.tube(g,[Vector3(cos(a)*1.4,0,sin(a)*1.3),Vector3(cos(a)*1.05,1.02,sin(a)*.98),Vector3(0,1.42,0),Vector3(-cos(a)*1.05,1.02,-sin(a)*.98),Vector3(-cos(a)*1.4,0,-sin(a)*1.3)],.03,"d0cbbb",4)
	g.solid(Vector3(0,.48,1.18),Vector3(1.1,.9,.24),c.darkened(.55),.4,Vector3(-.2,0,0),6)
	g.solid(Vector3(.7,.45,1.4),Vector3(.6,.8,.05),c.darkened(.15),.4,Vector3(0,.7,0),5)
	g.solid(Vector3(-.3,.08,1.8),Vector3(1.4,.14,.7),["6a5a48","46566a"][n%2],.9,Vector3(0,.3*n,0),7)

static func placard(g,n):
	g.rod(Vector3(0,0,0),Vector3(.1,1.7,0),.03,"8d6d49",1.,4)
	g.box(Vector3(.1,1.75,.04),Vector3(.95,.66,.04),["d0cbbb","c4b088","b9b4a0"][n%3],Vector3(0,0,.1*sin(n*3.)))
	for k in 3:g.box(Vector3(.1,1.92-.18*k,.07),Vector3(.7-.14*((k+n)%3),.08,.01),"7a2c24" if k%2==0 else "33383c",Vector3(0,0,.1*sin(n*3.)))

static func sit_in(b):
	var c=Vector2(129,66)
	var g=Kit.cast(b,c)
	for k in 3:g.box(Vector3(0,.18+.34*k,0),Vector3(5.4-1.*k,.36,5.4-1.*k),["9c968a","a59f92","aea89a"][k])
	g.box(Vector3(0,2.1,0),Vector3(2.2,2.2,2.2),STONE)
	g.box(Vector3(0,3.3,0),Vector3(2.6,.26,2.6),"a59f92")
	g.box(Vector3(0,2.1,1.12),Vector3(1.6,1.,.05),"5f7a6c")
	b.wall(c,0.,Vector2(2.7,2.7))
	# Only the shoes stayed up there.
	g=Kit.hard(b,c)
	for s in [-1,1]:
		g.solid(Vector3(s*.42,3.66,.1),Vector3(.44,.5,.9),"5f7a6c",.8,Vector3(0,s*.2,0),8)
		g.rod(Vector3(s*.42,3.7,-.1),Vector3(s*.42,4.3,-.05),.2,"5f7a6c",.8,8)
		g.solid(Vector3(s*.42,4.3,-.05),Vector3(.34,.1,.34),"7a4c38",.6,Vector3(.2,0,.1),7)
	# The founder himself, face down beside his steps, roped by the neck.
	var p=c+Vector2(-5.6,1.4)
	g=Kit.hard(b,p,.35)
	g.solid(Vector3(0,.5,0),Vector3(1.2,.95,2.4),"5f7a6c",.8,Vector3(0,0,.1),9)
	g.solid(Vector3(0,.42,1.7),Vector3(1.4,.75,1.4),"577265",.85,Vector3(0,.1,0),9)
	g.solid(Vector3(.05,.5,-1.7),Vector3(.62,.66,.68),"688476",.85,Vector3(.3,0,.2),9)
	g.solid(Vector3(.05,.8,-1.95),Vector3(.9,.14,.9),"577265",.9,Vector3(1.1,0,0),10)
	g.rod(Vector3(.6,.7,-1.),Vector3(1.7,.2,-2.1),.17,"5f7a6c",.8,7)
	g.rod(Vector3(-.6,.6,-.8),Vector3(-1.3,.2,.6),.17,"5f7a6c",.8,7)
	P.tube(g,[Vector3(0,.8,-1.35),Vector3(1.2,.1,-2.6),Vector3(2.6,.05,-3.4),Vector3(3.8,.05,-3.2)],.05,"c4b088",5)
	b.low(p,.35,Vector2(.9,2.1))
	# Tents in a ring, doors inwards.
	for k in 9:
		var a=k*TAU/9.+.36
		var q=c+Vector2(cos(a)*12.2,sin(a)*11.4)
		var yaw=atan2(c.x-q.x,c.y-q.y)
		if b.area.road_gap(q)<1.4 or not b.open(q,[1.3,1.3],yaw,.1):continue
		lay(b,"dome %d"%(k%5),func(g2):dome(g2,["7a4a3c","4f6a72","8a7a46","56694c","6a5468"][k%5],k%5),q,yaw)
		b.low(q,yaw,Vector2(1.3,1.2))
	for k in 12:
		var a=k*2.4
		var q=c+Vector2(cos(a),sin(a))*(6.6+1.1*(k%3))
		if b.open(q,[.3,.3],0.,.05):lay(b,"sign %d"%(k%4),func(g2):placard(g2,k%4),q,.4*sin(k*2.))
	# A banner across the south side, read from the drive.
	for v in [[120,86.4,138,86.6,"TELL US THE TRUTH",.02],[115.4,28.6,126.4,33,"NOBODY LEAVES ALONE",.0125]]:
		var a=Vector2(v[0],v[1])
		var e=Vector2(v[2],v[3])
		var yaw=-(e-a).angle()
		for q in [a,e]:
			Kit.hard(b,q).rod(Vector3.ZERO,Vector3(0,3.6,0),.07,"8b9092",1.,6)
			b.wall(q,0.,Vector2(.14,.14))
		var n=8
		for k in n:
			var u=(k+.5)/n
			Kit.cast(b,a.lerp(e,u),yaw).box(Vector3(0,2.75-.3*sin(u*PI),0),Vector3(a.distance_to(e)/n+.01,1.3,.04),["c9c4b2","c1bba8"][k%2],Vector3(.06*sin(k*1.7),0,.12*cos(u*PI)*-1.))
		var mid=(a+e)*.5
		plate(b,Vector3(mid.x,2.5,mid.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,.1),v[4],"7a2c24",v[5],yaw)
	# Barricade of lecture desks across the way in, open in two places.
	for v in Kit.along([[111.6,56],[113,47],[117,40.4],[125,37.6],[134,39.6]],1.35):
		if Kit.gap(v[2],v[3],[[11,3.4],[24,3.2]]) or not Kit.fits(b,v[0],.6,v[1],.3):continue
		var h=Kit.hard(b,v[0],v[1])
		for k in 2:
			var old=P.turn(h,Vector3(.1*sin(v[2]*3.),.08+.72*k,.1*k),Vector3([.0,1.6,3.1][int(v[2]*2.)%3]+.2*sin(v[2]),.3*sin(v[2]*2.+k),.12*cos(v[2]*3.)))
			desk(h,(int(v[2])+k)%3)
			h.frame=old
		b.low(v[0],v[1],Vector2(.7,.42))
	Kit.kerb(b,[[121,60],[121,72],[137,72],[137,60],[121,60]],[[6,4],[20,4],[34,4],[46,4]])
	Kit.words(b,Vector2(129,53.6),0.,"DAY 31","b0563f",2.)
	Kit.palisade(b,[[112.4,18],[126,23.4],[140,30]],[[8,4]])
	light(b,"flood",c+Vector2(9.4,-8.6),-2.4)

# ---- edges -----------------------------------------------------------------
# Where a road leaves: brick piers, a boom, and what was parked across it.
static func gate(b,v):
	var near=b.area.near_road(v,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var out=1. if b.area.inside(near.p+Vector2(0,-7).rotated(-yaw)) else -1.
	for s in [-1,1]:
		var q=off(near.p,yaw,s*(near.half+1.4),0)
		if b.open(q,[.8,.8],yaw,.0):
			shells(b,q,yaw).box(Vector3(0,1.7,0),Vector3(1.4,3.4,1.4),BRICK)
			var g=Kit.cast(b,q,yaw)
			g.box(Vector3(0,.25,0),Vector3(1.7,.5,1.7),STONE)
			g.box(Vector3(0,3.5,0),Vector3(1.8,.26,1.8),STONE)
			g.solid(Vector3(0,4.,0),Vector3(.9,.8,.9),STONE,.2,Vector3.ZERO,8)
			b.wall(q,yaw,Vector2(.75,.75))
		Kit.jersey(b,[off(near.p,yaw,s*1.9-1.2,out*(3.6 if s<0 else 7.)),off(near.p,yaw,s*1.9+1.2,out*(3.6 if s<0 else 7.))])
	var q=off(near.p,yaw,near.half+3.6,-out*3.)
	if b.open(q,[1.2,1.1],yaw,.2):Kit.booth(b,q,yaw+(PI if out>0 else 0.),4.,1.05,"VISITORS")
	Kit.hatch(b,off(near.p,yaw,0,-out*5.),yaw,Vector2(near.half-.4,1.2),Kit.PAINT)

# The town around the college: terraces of brick and flat blocks, low towards
# the camera.
static func block(g,n,floors):
	var tint=[Color("85604f"),Color("8f8a80"),Color("7a6a5e"),Color("7d8488"),Color("93806a")][n%5]
	var w=8.6+n%3*1.6
	var h=floors*2.9+.5
	g.box(Vector3(0,h*.5,0),Vector3(w,h,7.6),tint)
	for f in floors:
		var y=f*2.9+1.8
		for k in int(w/1.8):
			var x=(k+.5)*1.8-w*.5+.2
			for s in [-1,1]:
				g.box(Vector3(x,y,s*3.83),Vector3(1.,1.4,.06),"a7834f" if (k*3+f*5+n)%8==0 and s>0 else ("7a5a3a" if (k+f*3+n)%6==1 else "2f3d43"))
				g.box(Vector3(x,y-.78,s*3.88),Vector3(1.16,.1,.12),tint.lightened(.16))
		g.box(Vector3(0,f*2.9+2.95,0),Vector3(w+.08,.14,7.72),tint.lightened(.1))
		for s in [-1,1]:g.box(Vector3(s*w*.5,y,0),Vector3(.06,1.3,1.2),"2f3d43")
	if n%2:
		g.solid(Vector3(0,h+.8,0),Vector3(w+.5,1.6,8.),"5a5552",.5,Vector3.ZERO,4)
		g.box(Vector3(w*.3,h+1.4,0),Vector3(.9,1.7,.8),"7a4c3e")
	else:
		g.box(Vector3(0,h+.05,0),Vector3(w-.4,.12,7.2),"74756f")
		for s in [-1,1]:g.box(Vector3(0,h+.25,s*3.8),Vector3(w,.5,.2),tint.lightened(.08))
		Kit.unit(g,Vector3(-w*.2,h+.1,-1.),1.2)

static func edge(b):
	var land=b.area.shapes[0]
	var taken=[]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if b.area.inside((a+c)*.5+out*2.):out=-out
		var line=[a+out*.4,c+out*.4]
		var gaps=[]
		for e in b.area.entries:
			var u=(e-a).dot(way)
			if (e-a-way*u).length()<9.:gaps.append([u,6.])
		var name=b.area.district((a+c)*.5-out*4.).name
		match name:
			"COLLEGE FIELD","THE SIT-IN":Kit.brick(b,line,gaps,true)
			"BOTANY LABS":Kit.chain(b,line,gaps,true,.5)
			"DORM COURT":Kit.palisade(b,line,gaps,"4f5a58")
			_:Kit.brick(b,line,gaps,name!="UNION ROW","74604f")
		# A row of street trees, then two rows of town.
		var span=a.distance_to(c)
		for k in int(span/9.):
			var p=a+way*(k+.5)*9.+out*4.4
			if b.area.edge_gap(p)>3. and not Pine.tarred(b,p):b.put(["oak"],p,k*1.7)
		for row in 2:
			var n=maxi(1,int(span/12.))
			for k in n:
				var p=a+way*(k+.5)*span/n+out*(12.6+row*12.6)
				if b.area.edge_gap(p)<9.+row*9. or Pine.tarred(b,p) or b.area.road_gap(p)<6. or taken.any(func(v):return v.distance_to(p)<11.6):continue
				taken.append(p)
				var v=int(Kit.wear(p,2.7)*9.)
				var floors=1+row if out.y>.25 else 2+(v+row)%3
				lay(b,"town %d %d"%[v%5,floors],func(g):block(g,v%5,floors),p,-way.angle() if out.y<0. else -way.angle()+PI,"cast")
