extends "res://old/area_toll_kit.gd"
# Set pieces of the Tollway: the plaza, the queue, the checkpoint, the noise
# wall and the sunken road. The other districts are in area_toll_more.gd. `b` is
# the builder in area_build.gd.
const More=preload("res://old/area_toll_more.gd")
const Plots=preload("res://old/area_plots.gd")
const GATE_X=-18.

static func furnish(b,plan):
	Pine.plant(b)
	plaza(b)
	queue(b)
	checkpoint(b)
	wall(b)
	drop(b,plan)
	for v in plan.HALLS:
		var p=Vector2(v[0],v[1])
		var yaw=deg_to_rad(v[2])
		var half=Vector2(v[3],v[4])
		match v[6]:
			"food":Kit.block(b,p,yaw,half,v[5],"shop",func(b2,r,q,y,h):More.food(b2,r,q,y,h),["a89a84","8c6a58"])
			"search":Kit.block(b,p,yaw,half,v[5],"police",func(b2,r,q,y,h):search(b2,r,q,y,h),["8f9a9a","7f8a8c"])
			"garage":Kit.block(b,p,yaw,half,v[5],"depot",func(b2,r,q,y,h):More.garage(b2,r,q,y,h),["7f8079","75766f"],3.6)
	More.camp(b)
	More.pile(b)
	More.depot(b)
	More.rest(b)
	lines(b)
	for v in plan.DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	for v in plan.SHUT:More.gate(b,Vector2(v[0],v[1]))

static func edge(b):More.edge(b)

# ---- paint on the motorway -------------------------------------------------
# Solid white along the shoulders and a guard rail in the median.
static func lines(b):
	for name in ["Westbound","Eastbound","Westbound East","Eastbound East"]:
		var road=null
		for r in b.area.roads:
			if r.name==name:road=r
		var lane=b.area.Lane.new(road.points)
		var n=int(lane.hi/3.)
		for k in n:
			var x=(k+.5)*lane.hi/n
			for s in [-1,1]:
				var p=lane.at(x,s*(road.half-.3))
				if not b.area.inside(p) or Kit.wear(p,5.)<.06 or absf(p.x-GATE_X)<14. or b.area.roads.any(func(o):return not is_same(o,road) and b.gap_to(o,p)<.4):continue
				Kit.cast(b,p,lane.yaw(x)).box(Vector3(0,.02,0),Vector3(lane.hi/n-.04,.02,.16),Color(Kit.PAINT).darkened(.16*Kit.wear(p)))
	rail(b,[[84,-9],[98,-15.4],[116,-24]],[[8,5],[24,4]])
	rail(b,[[156,-38],[166,-42]])
	rail(b,[[86,-28.6],[96,-32.4]])
	rail(b,[[-168,41],[-146,37]],[[12,5]])
	rail(b,[[-166,3.4],[-148,-.6]])
	rail(b,[[84,7],[104,1]],[[10,4]])
	rail(b,[[134,-11],[152,-17.4]],[[8,4]])

# W beam on short posts, bent where something went through.
static func rail(b,points,gaps=[]):
	for v in Kit.along(points,2.6):
		if Kit.gap(v[2],v[3],gaps) or not b.open(v[0],[v[3]*.45,.15],v[1],.05,true):continue
		var g=Kit.hard(b,v[0],v[1])
		var bent=.24 if Kit.wear(v[0],3.)<.18 else 0.
		g.box(Vector3(-v[3]*.5,.4,-.1),Vector3(.12,.8,.12),"6c7274")
		for y in [.58,.76]:g.solid(Vector3(0,y-bent*.6,.03+bent),Vector3(v[3]+.04,.15,.13),"a3a8a4",.7,Vector3(bent,0,.1*bent),4)
		g.box(Vector3(0,.67-bent*.6,bent),Vector3(v[3]+.04,.3,.05),"8f9592",Vector3(bent,0,.1*bent))
		b.low(v[0],v[1],Vector2(v[3]*.5,.14))

# ---- the plaza -------------------------------------------------------------
# Nine islands under a stripped roof. Eight lanes show a red cross. The ninth
# light is still green and somebody has been paying.
static func pad(g):
	g.box(Vector3(0,.12,0),Vector3(9.4,.26,1.6),"a3a199")
	for s in [-1,1]:
		g.solid(Vector3(s*4.7,.12,0),Vector3(1.6,.26,1.6),"a3a199",1.,Vector3.ZERO,12)
		g.solid(Vector3(s*4.9,.6,0),Vector3(.8,.9,1.1),"c39a37",.85,Vector3.ZERO,10)
		for y in [.4,.8]:g.solid(Vector3(s*4.9,y,0),Vector3(.86,.14,1.16),"34393b",.97,Vector3.ZERO,10)
	for i in 7:
		for s in [-1,1]:g.box(Vector3((i-3)*1.3,.2,s*.8),Vector3(.66,.12,.04),"c39a37" if i%2 else "34393b")

static func cabin(g,n):
	g.box(Vector3(0,.8,0),Vector3(2.5,1.1,1.3),["8f9a94","9a8f7c","7f8d96"][n%3])
	g.box(Vector3(0,.36,0),Vector3(2.56,.2,1.36),"4b4e4f")
	for x in [-1.18,1.18]:
		for s in [-1,1]:g.box(Vector3(x,1.85,s*.58),Vector3(.1,1.1,.1),Kit.STEEL)
	for s in [-1,1]:
		if (n+int(s>0))%3:g.box(Vector3(0,1.85,s*.6),Vector3(2.2,.98,.03),Kit.GLASS[n%3])
		else:
			for k in 3:g.solid(Vector3((k-1)*.8,1.5,s*.6),Vector3(.5,.3+.2*(k%2),.03),Kit.GLASS[1],.2,Vector3.ZERO,4)
		g.box(Vector3(.2,1.34,s*.74),Vector3(.8,.07,.3),"b9bbb4")
	g.box(Vector3(0,2.46,0),Vector3(2.9,.16,1.7),"b4b6ae")
	g.box(Vector3(0,2.6,0),Vector3(2.3,.12,1.2),"6f7a7c")
	g.box(Vector3(-.4,1.3,0),Vector3(.5,.4,.4),"2b2e30")

static func arm(g,up,n):
	# Barrier with its motor box; it bars the lane to the south of it.
	g.box(Vector3(0,.6,0),Vector3(.44,.94,.44),"c39a37")
	var old=P.turn(g,Vector3(0,1.05,.1),Vector3(-up,0,0))
	for k in 7:g.box(Vector3(0,0,.3+k*.6),Vector3(.1,.14,.58),"b23c2c" if (k+n)%2 else "d6d1c0")
	g.frame=old

static func plaza(b):
	for i in 9:
		var y=(i-4)*6.4
		var p=Vector2(GATE_X,y)
		b.low(p,0.,Vector2(5.3,.82))
		if i!=6:
			lay(b,"pad",func(g):pad(g),p,0.,"cast")
			lay(b,"cabin %d"%(i%3),func(g):cabin(g,i%3),p,0.)
			b.wall(p,0.,Vector2(1.3,.68))
		var up=[1.3,1.15,.0,1.35,1.3,1.2,1.3,.9][i%8]
		if i in [1,7]:
			# These arms are down; the lane beside them is the way round.
			lay(b,"arm down",func(g):arm(g,0.,0),p+Vector2(2.4,.3),0.)
			b.low(p+Vector2(2.4,2.6),0.,Vector2(.14,2.))
		elif i<8:lay(b,"arm %d"%i,func(g):arm(g,up,i),p+Vector2(2.4,.3),0.)
		# Posts of the roof stand on the islands.
		var g=Kit.hard(b,p)
		for x in [-3.6,3.6]:
			g.rod(Vector3(x,.2,0),Vector3(x,5.1,0),.15,"7f8a8c",1.,8)
			b.wall(p+Vector2(x,0),0.,Vector2(.18,.18))
		g.box(Vector3(0,5.1,0),Vector3(9.,.24,.22),"7f8a8c")
	# What the wind left of the canopy.
	for i in 8:
		var p=Vector2(GATE_X,(i-3.5)*6.4)
		var g=Kit.hard(b,p)
		for x in [-3.6,3.6]:
			g.box(Vector3(x,5.3,0),Vector3(.2,.3,6.5),"7f8a8c")
			for k in 4:g.rod(Vector3(x,5.2,-2.4+k*1.6),Vector3(x,4.8,-1.6+k*1.6),.04,"6c7577",1.,4)
		for x in [-4.4,-1.4,1.4,4.4]:g.box(Vector3(x,5.5,0),Vector3(.08,.1,6.4),"8a7a6a")
		if i in [0,3,6]:
			g=Kit.cast(b,p+Vector2([-3.,2.9,-2.9][i/3],0))
			g.box(Vector3(0,5.6,0),Vector3(2.8,.06,6.),"a9aaa1",Vector3(0,0,.05*(i-3)))
			for k in 4:g.box(Vector3((k-1.5)*.7,5.65,0),Vector3(.06,.06,6.),"8f9088",Vector3(0,0,.05*(i-3)))
		if i==5:g.box(Vector3(2.6,3.4,-.6),Vector3(2.6,.06,4.6),"a9aaa1",Vector3(.7,.2,.4))
		# Lane lights over the drive: one arrow, seven crosses.
		var open=i==4
		g=Kit.hard(b,p)
		g.box(Vector3(4.6,4.7,0),Vector3(.24,.9,.9),"2b2e30")
		g.box(Vector3(0,4.7,.0),Vector3(.9,.9,.16),"2b2e30")
		shine(b,p,0.,func(g2):
			if open:
				g2.box(Vector3(0,4.78,.1),Vector3(.12,.6,.03),"7be08a")
				for s in [-1,1]:g2.box(Vector3(s*.14,4.56,.1),Vector3(.12,.36,.03),"7be08a",Vector3(0,0,s*-.7))
				g2.box(Vector3(4.74,4.7,0),Vector3(.03,.5,.5),"7be08a")
			else:
				for s in [-1,1]:
					g2.box(Vector3(0,4.7,.1),Vector3(.12,.74,.03),"e0523c",Vector3(0,0,s*.78))
					g2.box(Vector3(4.74,4.7,0),Vector3(.03,.7,.1),"e0523c",Vector3(s*.78,0,0)))
		if i%2==0:Kit.arrow(b,p+Vector2(-9.4,0),-PI*.5)
	# Coins, notes and rings in front of the green lane.
	var q=Vector2(-10.6,3.2)
	var g=Kit.hard(b,q)
	for k in 70:
		var a=k*2.4
		var r=.24*sqrt(k)
		g.rod(Vector3(cos(a)*r*1.5,.02+.012*(k%4),sin(a)*r),Vector3(cos(a)*r*1.5,.04+.012*(k%4),sin(a)*r),.07,["d9b04a","b9bbb4","b8763c"][k%3],1.,7)
	for k in 9:g.box(Vector3(sin(k*2.)*1.8,.03,cos(k*3.)*1.2),Vector3(.3,.012,.14),["7d8f6a","a8947a"][k%2],Vector3(0,k*1.3,0))
	light(b,"flood",Vector2(-23.6,3.2),PI*.5)
	Kit.words(b,Vector2(-6.4,6.),PI*.5,"PAY HERE",Kit.YELLOW,1.3)
	# Low cover around the call post, well off the middle.
	Kit.jersey(b,[[-6.6,-6.6],[-2.2,-7.6]])
	Kit.jersey(b,[[5.6,-5.6],[8.,-2.6]])
	Kit.jersey(b,[[-3.6,8.2],[.8,7.8]])
	Kit.jersey(b,[[8.6,4.2],[9.,8.2]])
	# Cars that were nearly through, and those still waiting to the east.
	for v in [[-31,-16.2,0,3],[-34,-3.6,.05,6],[-31.4,3.2,-.04,1],[-33.6,16.4,.02,8],[-31,-22.6,.0,11],[16,-15.6,PI,4],[23.6,-3.4,PI+.06,9],[30,2.6,PI-.05,2],[36.6,-3.8,PI,13],[15.4,15.8,.1,7],[29,14.6,.0,10],[9.6,-17.4,PI,12]]:
		var p=Vector2(v[0],v[1])
		if b.open(p,[2.1,.85],v[2],.0,true):car(b,p,v[2],v[3])
	Kit.pylon(b,Vector2(3.4,24.4),.0,"TICKETS","office",4.6)
	Kit.hatch(b,Vector2(-6,-22),0.,Vector2(4.,1.6),Kit.PAINT)
	Kit.hatch(b,Vector2(-6,22),0.,Vector2(4.,1.6),Kit.PAINT)
	for y in [-26,26]:Kit.bollards(b,Vector2(-26,y+1.6*signf(y)),Vector2(-10,y+1.6*signf(y)),2.6)
	Kit.brick(b,[[4.6,37.6],[14,37.6],[22,36.4]],[[10,4]],false)
	Kit.palisade(b,[[-46,-20],[-46,-34],[-40,-38]],[[8,5]])
	Kit.palisade(b,[[-72,-37],[-60,-37.4],[-46,-37]],[[16,4]])
	Kit.parking(b,Vector2(-46,-24.6),PI*.5,3,.3)

# ---- the queue -------------------------------------------------------------
# They stayed in line. Row after row, bumper to bumper, doors open.
static func queue(b):
	var west=null
	var east=null
	for r in b.area.roads:
		if r.name=="Westbound":west=b.area.Lane.new(r.points)
		if r.name=="Eastbound":east=b.area.Lane.new(r.points)
	# Two coaches keep their places as well.
	for v in [[-84,-1.6,.16,"6f7f8a"],[-141,31.6,.06,"8a5a44"]]:Plots.coach(b,Vector2(v[0],v[1]),v[2],1,v[3])
	var x=-172.
	var k=0
	while x<-52.:
		k+=1
		var a=null
		var c=null
		for v in [[west,0],[east,1]]:
			for i in v[0].points.size()-1:
				var p=v[0].points[i]
				var q=v[0].points[i+1]
				if p.x<=x and q.x>x:
					var at=p.lerp(q,(x-p.x)/(q.x-p.x))
					if v[1]:c=[at,-(q-p).angle()]
					else:a=[at,-(q-p).angle()]
		if a and c:
			var mid=(a[0]+c[0])*.5
			var wide=c[0].y-a[0].y
			# Every fifth place is a way across, and the line thins out in the west.
			for j in 5:
				var p=[a[0]+Vector2(0,-3.7),Vector2(mid.x,mid.y-wide*.5+5.9),mid,Vector2(mid.x,mid.y+wide*.5-5.9),c[0]+Vector2(0,3.7)][j]
				if j==2 and wide<18.6:continue
				p+=Vector2(1.6*sin(j*2.4),.16*sin(k*2.+j*3.))
				if (k+j/3)%5==0 or Kit.wear(p,2.1)<.12+.3*clampf((-x-130.)/40.,0.,1.):continue
				if Vector2(-151,20).distance_to(p)<6. or not b.area.inside(p) or not b.open(p,[2.2,.9],a[1],.1,true):continue
				var n=(k*5+j*3)%16
				car(b,p,a[1]+.05*sin(k*3.+j)+(PI if n==7 else 0.),n)
		x+=6.6
	# Notes under the wipers, shoes and prams along the verge where they gave up.
	for i in 14:
		var p=Vector2(-160+i*3.4,41.4-i*.62+.8*sin(i*2.))
		var g=Kit.hard(b,p,i*1.3)
		if i%3==0:P.suitcase(g,Vector3.ZERO,["7a4a3a","46606a","6a5a48"][i/3%3],Vector3(0,i,PI*.5*(i%2)))
		elif i%3==1:
			for s in [-1,1]:g.box(Vector3(s*.12,.05,.05*s),Vector3(.11,.1,.28),"3a332f",Vector3(0,s*.2,0))
		else:g.box(Vector3(0,.02,0),Vector3(.4,.02,.3),"cfc7ae")
	Kit.words(b,Vector2(-136,8.),PI*.5,"WAIT",Kit.PAINT,1.7)
	board(b,Vector2(-58,20.6),PI,"WAITING TIME","1,461 DAYS")

# Message sign on two legs; the lamps still count.
static func board(b,p,yaw,top,low_):
	if not b.open(p,[3.,.4],yaw,.0,true):return
	var g=Kit.hard(b,p,yaw+PI)
	for s in [-1,1]:
		g.box(Vector3(s*2.4,1.6,0),Vector3(.2,3.2,.2),"6c7274")
		b.low(p+Vector2(s*2.4,0),0.,Vector2(.2,.2))
	g.box(Vector3(0,3.6,0),Vector3(6.4,1.9,.3),"23282a")
	for v in [[top,4.05,"d8d2bd",.0065],[low_,3.3,"ffb35c",.0105]]:plate(b,Vector3(p.x,v[1],p.y+.17),v[0],v[2],v[3],0.)

# ---- the checkpoint --------------------------------------------------------
# The lorry stopped halfway through the scanner. The screen beside it is still
# on: the load was people.
static func checkpoint(b):
	var p=Vector2(-122,-27)
	var g=Kit.cast(b,p)
	for s in [-1,1]:
		g.box(Vector3(0,2.1,s*2.9),Vector3(2.6,4.2,1.3),"c9ccc6")
		g.box(Vector3(0,.3,s*2.9),Vector3(3.,.6,1.7),"8f8e88")
		b.wall(p+Vector2(0,s*2.9),0.,Vector2(1.5,.8))
	g.box(Vector3(0,4.7,0),Vector3(2.6,1.,7.1),"c9ccc6")
	g=Kit.hard(b,p)
	P.hazard(g,Vector3(0,1.1,3.57),2.4,.5,6)
	g.box(Vector3(0,3.6,3.57),Vector3(1.9,.7,.05),"3c5f8a")
	P.trefoil(g,Vector3(0,2.4,3.6),.42)
	for s in [-1,1]:g.box(Vector3(1.34,2.2,s*2.4),Vector3(.06,3.6,.14),"d9a13f")
	rig(b,p+Vector2(-2.4,0),0.,"7f8d86",2)
	cab(b,p+Vector2(6.,0),0.,"8a4a3a")
	# The screen, big as a wall, on the operators' cabin.
	var q=Vector2(-134,-18.4)
	g=Kit.cast(b,q)
	g.box(Vector3(0,1.5,-1.2),Vector3(7.4,2.8,1.7),"8e969b")
	g.box(Vector3(0,3.,-1.2),Vector3(7.7,.18,2.),"6f7a7c")
	Kit.hard(b,q).box(Vector3(0,1.7,-.32),Vector3(6.6,2.2,.12),"1d2224")
	b.wall(q+Vector2(0,-1.2),0.,Vector2(3.8,.95))
	shine(b,q,0.,func(g2):
		g2.box(Vector3(0,1.7,-.24),Vector3(6.3,1.9,.03),"16343c")
		for y in [.96,2.44]:g2.box(Vector3(0,y,-.2),Vector3(5.6,.05,.02),"6fc6cc")
		for x in [-2.8,2.8]:g2.box(Vector3(x,1.7,-.2),Vector3(.05,1.5,.02),"6fc6cc")
		for k in 11:
			# Standing shoulder to shoulder, some with a child on the arm.
			var x=-2.45+k*.49
			var h=.9+.16*sin(k*2.3)
			g2.solid(Vector3(x,.98+h,-.19),Vector3(.22,.24,.03),"d9f2ee",.9,Vector3.ZERO,8)
			g2.box(Vector3(x,.98+h*.55,-.19),Vector3(.05,h*.62,.02),"d9f2ee")
			for i in 4:g2.box(Vector3(x,.98+h*(.5+.09*i),-.18),Vector3(.3-.03*i,.03,.02),"a9dcd9")
			for s in [-1,1]:g2.box(Vector3(x+s*.07,1.12,-.19),Vector3(.04,.36,.02),"a9dcd9",Vector3(0,0,s*.12))
			if k%4==1:g2.solid(Vector3(x+.2,.98+h*.62,-.17),Vector3(.13,.14,.03),"ffffff",.9,Vector3.ZERO,7))
	light(b,"flood",q+Vector2(0,-.1),0.)
	Kit.words(b,Vector2(-134,-13.6),0.,"STOP ENGINE",Kit.PAINT,1.3)
	Kit.hatch(b,Vector2(-108,-27),0.,Vector2(3.,2.4),Kit.YELLOW)
	Kit.booth(b,Vector2(-103.6,-35.4),PI,4.6,.9,"CONTROL")
	Kit.jersey(b,[[-141,-12],[-134,-11]])
	Kit.jersey(b,[[-116,-14],[-108,-15.6]])
	Kit.chain(b,[[-98.6,-19],[-98.4,-36],[-98,-42]],[[12,5]],true,.2)
	Kit.chain(b,[[-150,-9],[-128,-9.6],[-104,-17]],[[6,5],[24,6],[38,4]],true,.1)
	Kit.jersey(b,[[-143,-40],[-139,-51]])
	for v in [[-114,-36.6,0],[-109.6,-36.6,1]]:Plots.cot(b,Vector2(v[0],v[1]),.1,v[2])
	Plots.shroud(b,Vector2(-146,-45),.2,2,3)

static func search(b,r,p,yaw,half):
	# Tables where every bag was opened.
	for i in 2:
		var q=off(p,yaw,(i*2-1)*half.x*.45,-.2)
		if not b.open(q,[1.2,.5],yaw,.5):continue
		lay(b,"counter %d"%((i+r)%2),func(g):
			g.box(Vector3(0,.8,0),Vector3(2.4,.08,.9),"9aa19f")
			for s in [-1,1]:g.box(Vector3(s*1.,.4,0),Vector3(.08,.8,.8),"6c7274")
			P.suitcase(g,Vector3(-.5,.84,0),["7a4a3a","46606a"][(i+r)%2],Vector3(-PI*.5,.2,0))
			for k in 6:g.solid(Vector3(.4+.3*sin(k*2.),.9,.25*cos(k*3.)),Vector3(.3,.12,.24),["8f9ba0","a59078","7a4438"][k%3],.8,Vector3(0,k,0),6),q,yaw)
		b.low(q,yaw,Vector2(1.2,.5))

# ---- the noise wall --------------------------------------------------------
# Built to keep the motorway out. The estate cut three doors in it, hung lamps
# over them and wrote on the outside for whoever was still driving past.
static func wall(b):
	var doors=[[20.,3.8],[62.,3.8],[104.,3.8]]
	for v in Kit.along([[-86,-39.6],[-40,-40],[0,-40],[37,-41]],2.05):
		var w=v[3]
		if Kit.gap(v[2],w,doors) or b.area.road_gap(v[0])<.6 or not b.open(v[0],[w*.5,.2],v[1],.0,true):continue
		var n=int(v[2]/2.05)
		var h=3.7
		var g=Kit.cast(b,v[0],v[1])
		g.box(Vector3(0,.35,0),Vector3(w,.7,.4),"8f8e88")
		for k in 5:g.box(Vector3(0,.95+k*.6,0),Vector3(w-.16,.56,.18),Color(["7d8c74","879678","75846e"][(n/3)%3]).darkened(.05*(k%2)+.06*Kit.wear(v[0])))
		g=Kit.hard(b,v[0],v[1])
		g.box(Vector3(-w*.5,h*.5,0),Vector3(.2,h+.2,.34),"6c7577")
		g.box(Vector3(0,h+.02,0),Vector3(w,.08,.3),"6c7577")
		if Kit.wear(v[0],2.7)<.2:
			for k in 3:g.box(Vector3((k-1)*.5,2.+.3*k,-.14),Vector3(.12,2.2,.05),"7a6144",Vector3(0,0,.5*(k-1)))
		b.wall(v[0],v[1],Vector2(w*.5,.22))
	for v in doors:
		var x=-86.+v[0]
		var p=Vector2(x,-39.8)
		var g=Kit.hard(b,p)
		# Sawn edges, a lintel of road signs, a lamp in a jar.
		for s in [-1,1]:
			g.box(Vector3(s*1.95,1.7,0),Vector3(.18,3.4,.5),"7a6144",Vector3(0,0,.03*s))
			b.wall(p+Vector2(s*2.02,0),0.,Vector2(.14,.26))
		g.box(Vector3(0,3.35,.06),Vector3(4.5,.6,.08),["3c5f8a","4f7a5a","3c5f8a"][int(v[0]/40.)],Vector3(0,0,.03))
		g.box(Vector3(.3,3.35,.12),Vector3(2.8,.12,.02),"d8d2bd",Vector3(0,0,.03))
		g.rod(Vector3(0,3.1,.3),Vector3(0,2.8,.3),.02,"34393b",1.,4)
		shine(b,p,0.,func(g2):g2.solid(Vector3(0,2.66,.3),Vector3(.22,.3,.22),"ffcf86",.8,Vector3.ZERO,8))
		b.keep(p,Vector2(1.8,3.4))
	# One word on each stretch, painted from the hard shoulder.
	for v in [["WE",-73],["ARE",-54],["STILL",-12],["HERE",8]]:
		plate(b,Vector3(v[1],2.2,-39.5),v[0],"d9d4c2",.03)
	plate(b,Vector3(-39,2.,-39.5),"HONK IF ALIVE","c39a37",.012)
	# Behind it: ladders to a look-out plank, rows of beans, water butts.
	for x in [-60.,-14.,16.]:
		var p=Vector2(x,-41.)
		var g=Kit.hard(b,p)
		g.box(Vector3(0,2.5,-.1),Vector3(4.2,.1,.8),"7a6144")
		for s in [-1,1]:g.box(Vector3(s*1.9,1.25,-.4),Vector3(.1,2.5,.1),"6d5940")
		P.ladder(g,Vector3(.8,0,-1.2),Vector3(.8,2.5,-.5),.5,7,"8d6d49")
		b.low(p+Vector2(0,-.4),0.,Vector2(2.1,.5))
	for i in 12:
		var p=Vector2([-65.,-44.,-28.][i%3]+(i/3)*1.1,-46.6+.6*(i/3%2))
		if not b.open(p,[.3,.3],0.,.05):continue
		var g=Pine.earth(b,p)
		for s in [-1,1]:g.rod(Vector3(s*.3,0,0),Vector3(0,1.9,0),.025,"8d6d49",1.,4)
		for k in 6:g.solid(Vector3(.16*sin(k*2.),.3+.26*k,.12*cos(k*2.)),Vector3(.4,.26,.4),["5d7a36","6f8c3f"][k%2],.6,Vector3.ZERO,6)
	for v in [[-84,-52.4,-64,-52.6],[-58,-52.4,-34,-52.4],[-8,-53,12,-54]]:Kit.brick(b,[[v[0],v[1]],[v[2],v[3]]],[[7,3.4],[17,3]],false,"74604f")
	Kit.pylon(b,Vector2(-82,-61),.3,"MILL ESTATE","flats",4.4)
	Kit.zebra(b,Vector2(-23,-55.4),0.,5.,5.)

# ---- the sunken road -------------------------------------------------------
# Two decks lie on the road they once carried. Walk down one, up the other, or
# pass between them.
static func drop(b,plan):
	var mid=plan.CUT[0]
	for s in [-1,1]:
		var x=mid+s*(plan.CUT[1]+.15)
		var y=plan.CUT[2]+1.
		while y<plan.CUT[3]:
			var p=Vector2(x,y)
			y+=2.
			var deep=-plan.height(Vector2(mid,p.y))
			if deep<.12 or plan.deck(p)<4.9:continue
			var g=Kit.cast(b,p,0.)
			g.box(Vector3(0,-deep*.5-.1,0),Vector3(.5,deep+.3,2.02),["8f8e89","989791","86857f"][int(y)%3])
			g.box(Vector3(0,.12,0),Vector3(.62,.3,1.98),"a5a49b")
			g=Kit.hard(b,p,0.)
			g.rod(Vector3(0,.2,-.9),Vector3(0,1.1,-.9),.04,Kit.STEEL,1.,5)
			for h in [.7,1.1]:
				if Kit.wear(p,4.)>.14:g.rod(Vector3(0,h,-1.),Vector3(0,h,1.),.035,Kit.STEEL,1.,4)
			b.low(p,0.,Vector2(.3,1.02))
		# Cheeks of the fallen decks: broken edge, bars, parapet stones.
		for d in 2:
			for k in 6:
				var far=9.+k*1.9
				var px=mid+s*far
				var middle=(-11.2-(px-44.)*.2444) if d==0 else (8.6-(px-44.)*.2111)
				for e in [-1,1]:
					var p=Vector2(px,middle+e*4.7)
					var down=plan.height(Vector2(px,middle))
					var g=Kit.cast(b,p,.24)
					g.box(Vector3(0,down*.5,0),Vector3(1.94,absf(down)+.5,.5),["8f8e89","86857f"][k%2],Vector3(0,0,.05*s*sin(k*2.)))
					if k%2:g.box(Vector3(0,.42,0),Vector3(1.5,.5,.3),"a2a199",Vector3(0,.1,.12*s))
					g=Kit.hard(b,p,.24)
					for i in 3:g.rod(Vector3((i-1)*.6,-.1,-e*.2),Vector3((i-1)*.7+.1,.3+.3*(i%2),-e*.7),.022,"6b4636",1.,4)
					b.low(p,.24,Vector2(.98,.28))
	# Cracks across the slabs and one car that rode the deck down.
	for v in [[48,-12.4],[53,-13.2],[72,-18.4],[76,-19],[49,7.4],[54,6.6],[71,3.],[75,2.2]]:
		var p=Vector2(v[0],v[1])
		var g=Kit.hard(b,p,.24,plan.height(p))
		for k in 7:g.box(Vector3(.3*sin(k*2.6),.03,(k-3)*1.05),Vector3(.12+.1*(k%2),.03,1.16),"33302e",Vector3(0,.4*sin(k*1.7),0))
	car(b,Vector2(57.2,-9.6),1.3,5)
	hulk(b,Vector2(66.4,9.8),.5,1)
	for v in [[57.4,-26,1.45,2],[66.8,-40,1.6,9],[57.3,18.6,-1.5,14],[66.8,31,1.66,4]]:car(b,Vector2(v[0],v[1]),v[2],v[3])
	# Bare girders still reach over from both sides.
	for v in [[-1,-16.4,3.2],[-1,-9.,4.4],[1,-22.6,3.4],[1,-15.8,2.4],[-1,3.4,4.],[-1,9.8,2.6],[1,-1.6,2.8],[1,4.4,4.2]]:
		var p=Vector2(mid+v[0]*(8.4-v[2]*.5),v[1])
		var g=Kit.hard(b,p,.0)
		for y in [-.1,.4]:g.box(Vector3(0,y,0),Vector3(v[2],.08,.42),"7a5240",Vector3(0,0,v[0]*.1))
		g.box(Vector3(0,.15,0),Vector3(v[2],.46,.08),"6b4636",Vector3(0,0,v[0]*.1))
	for v in [[62,-46],[62,38]]:
		for s in [-1,1]:lay(b,"blinker",func(g):blinker(g),Vector2(v[0]+s*2.7,v[1]),0.)
	Kit.words(b,Vector2(62,-56),0.,"LOW BRIDGE",Kit.PAINT,1.3)
	light(b,"flood",Vector2(52.6,-3.6),1.4)
