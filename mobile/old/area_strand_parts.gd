extends "res://old/area_country_parts.gd"
# Set pieces of Salt Strand.
const Yards=preload("res://old/area_fill_yards.gd")
const Fill=preload("res://old/area_fill_parts.gd")
const Plots=preload("res://old/area_plots.gd")
const Town=preload("res://old/area_fill_town.gd")
const Dawn=preload("res://old/area_dawn_parts.gd")
const Ships=preload("res://old/landmarks_far.gd")
const BOARD=["8c7a60","9c8a6d","79694f","857259"]
const SALTY="cfcabb"
const PAINT=["8f4a3a","4f6f7a","a5833f","5f7550","8a8578"]

static func furnish(b,plan):
	Dawn.weeds(b)
	plan.relief.dress(b)
	for h in b.arena.get_meta("district").buildings:
		var name=b.area.district(h[0]).name
		if name!="THE DRAINED HARBOUR":Yards.house(b,h,"works" if name=="NET LANE" else ("town" if name=="THE BREACH" else "home"))
	harbour(b,plan)
	# Pans: boards, sluices, crust. The dams between them are the paths.
	for i in plan.PANS.size():pan(b,plan.PANS[i],i)
	Town.windpump(b,Vector2(-122,-58))
	Yards.boundary(b,"rope",[[-124,-60],[-106,-60],[-92,-62]],[[9,2.6],[26,2.2]],.1)
	Yards.boundary(b,"rope",[[-84,-63],[-70,-59.6],[-57,-58]],[[14,2.6]],.1)
	# Net Lane.
	for i in plan.SMOKE.size():
		var v=plan.SMOKE[i]
		if closed(b,"boards",vec(v),deg_to_rad(v[2]),v[3],v[4],v[5],v[6]):vented(b,vec(v),deg_to_rad(v[2]),v[5],i)
	for v in plan.RACKS:rack(b,vec(v),deg_to_rad(v[2]))
	for i in 3:canopy(b,"Net Lane",26.+i*17.,i)
	Yards.slabs(b,[[33,-122],[79,-122],[79,-105],[48,-103.4],[33,-101]],0.,4.2)
	Yards.boundary(b,"board",[[31,-103],[31,-124],[56,-125]],[[9,2.2,"swing"]])
	Yards.boundary(b,"board",[[81,-106],[81,-124]],[[8,2.4,"swing"]])
	words(b,"CANNERY",Vector3(57,4.9,-107.2),0.,.013,"d9cfae")
	# Bay.
	for i in range(1,plan.DECKS.size()):deck(b,plan.DECKS[i],i)
	for i in plan.PILED.size():
		var v=plan.PILED[i]
		closed(b,"boards",vec(v),deg_to_rad(v[2]),v[3],v[4],v[5],v[6])
	table(b,Vector2(29.6,57),0.)
	table(b,Vector2(62,62),.2)
	bar(b)
	# Sea wall, broken where the storm came in, plugged with what had wheels.
	parapet(b,[[146,-22],[133,-6],[118,8.4]],[])
	parapet(b,[[104,17],[95,20],[75,18],[59,25.4]],[[20,2.4],[38,2.2]])
	Plots.coach(b,Vector2(99,10.6),-.9,0,"4f6f7a")
	Plots.coach(b,Vector2(119,2.6),.86,1,"8f4a3a")
	Yards.slabs(b,[[106,-30],[122,-38],[152,-32],[142,-20],[116,-12],[104,-16]],.5,4.4)
	Yards.boundary(b,"rope",[[64,13],[78,11],[92,6]],[[8,2.2],[20,2.4]],.1)
	words(b,"HOLD THE WALL",Vector3(78,.95,17.),0.,.01,"b5452f")
	fair(b,Vector2(70,-27))
	# Huts.
	for i in plan.HUTS.size():hut(b,Vector2(plan.HUTS[i],114.2+.5*sin(i*2.)),.03*sin(i*3.),i)
	for x in range(-48,90,6):walkway(b,Vector2(x+3.,120.2 if x<62 else 120.2-(x-62)*.2))
	Yards.boundary(b,"rope",[[-52,117],[-20,117.4],[20,117.6],[58,117.2],[88,113]],[[12,2.6],[30,2.4],[52,3.],[76,2.6],[104,2.8],[126,2.4]],.15)
	for v in [[-24,128.6,.1,2,4],[24,131,0.,1,5]]:Plots.shroud(b,vec(v),v[2],v[3],v[4])
	watch(b,Vector2(-10,127.4),0.)
	watch(b,Vector2(46,125.4),0.)
	# Lighthouse Point.
	light_(b,Vector2(133,102.6))
	closed(b,"casa",Vector2(149,88),deg_to_rad(-30),7.,5.,3.,2)
	Yards.boundary(b,"stone",[[112,92],[118,86],[130,83],[144,85],[153,96],[154,110],[146,122],[128,121],[114,115]],[[20,2.2,"swing"],[46,2.],[64,2.2],[92,2.4,"swing"]],.08)
	horn(b,Vector2(151,101),1.4)
	# Whales and anchors.
	for v in plan.WHALES:whale(b,vec(v),deg_to_rad(v[2]),v[3])
	for i in plan.ANCHORS.size():anchor(b,vec(plan.ANCHORS[i]),deg_to_rad(plan.ANCHORS[i][2]),i)
	Yards.boundary(b,"pale",[[-38,-74],[-41,-90],[-36,-110],[-22,-117],[-4,-116],[8,-104],[8,-84],[2,-73],[-18,-71],[-36,-73]],[[8,2.,"swing"],[50,2.2],[84,2.,"swing"],[112,2.4,"swing"]],.12)
	stranded(b,"Coast Road",[[40,1.7,6,["car","5b7378"]],[74,-1.7,-4,["hulk"]],[134,1.6,10,["car","a08a5c"]],[176,-1.8,4,["car","7a4438"]],[250,1.7,-8,["hulk"]],[292,-1.6,6,["car","6b7052"]]])
	stranded(b,"Spit Road",[[40,1.2,20,["car","8f5a3c"]],[150,-1.2,8,["hulk"]],[214,1.3,-10,["car","4f6b72"]]])
	for v in plan.SHUT:Fill.gate(b,vec(v))
	for v in plan.DRUMS:Pine.drum(b,vec(v))
	Pine.wires(b,b.area.roads[0],[Vector2(900,900),Vector2(900,900)])

# ---- harbour ------------------------------------------------------------------------
static func harbour(b,plan):
	# The old quay: coping stones over the mud, steps down, chains that hold nothing.
	along(b,[[-42,-22],[-36,-11.6],[-24,-18.4],[2,-19.4],[22,-23]],2.3,[[8,2.],[22,2.6],[40,2.6]],func(p,yaw,k,w):
		var g=wood(b,p,yaw)
		g.box(Vector3(0,.2,0),Vector3(w-.05,.4,.8),["8b8475","958e7e","7f786a"][k%3])
		g.box(Vector3(0,.06,.55),Vector3(w,.12,.5),"5f6547")
		if k%3==1:
			g.solid(Vector3(0,.62,0),Vector3(.4,.5,.4),"33302e",1.3,Vector3.ZERO,8)
			P.tube(g,[Vector3(.1,.6,.2),Vector3(.5,.1,1.3),Vector3(.2,.05,2.6),Vector3(.9,.05,3.6)],.05,P.RUST,5)
		b.low(p,yaw,Vector2(w*.5,.38)))
	for k in 22:
		var p=Vector2(-8,-3)+Vector2(cos(k*2.4)*30.,sin(k*2.4)*13.)*sqrt((k+1)/22.)
		if b.area.road_gap(p)<1.5 or not b.open(p,[1.,.8],0.,.0,true):continue
		var g=earth(b,p,k*1.7)
		g.solid(Vector3(0,.02,0),Vector3(3.2+sin(k),.05,1.8),["4a4641","3b3937","6a6556"][k%3],.8,Vector3.ZERO,9)
		if k%3==0:
			for j in 5:g.solid(Vector3(sin(j*2.4)*1.1,.05,cos(j*2.4)*.6),Vector3(.5,.07,.12),"4f5a34",.6,Vector3(0,j,0),5)
		if k%4==1:P.stain(g,Vector3(.4,.02,0),Vector2(2.4,1.3),"4a5c5e",k)
	# Marks where ships used to lie.
	for v in [[-13,2.5],[4,-10],[21,11.6]]:
		var p=vec(v)
		if not b.open(p,[.3,.3],0.,.05):continue
		var g=wood(b,p)
		g.rod(Vector3(0,0,0),Vector3(.2,3.4,0),.17,"5f5140",.86,8)
		g.solid(Vector3(0,.7,0),Vector3(.5,1.2,.5),"4f5a34",.8,Vector3.ZERO,8)
		g.box(Vector3(.16,2.8,.18),Vector3(.7,.5,.05),SALTY)
		b.wall(p,0.,Vector2(.2,.2))

# ---- pans -----------------------------------------------------------------------------
static func pan(b,v,n):
	var p=vec(v)
	var yaw=deg_to_rad(v[4])
	var hx=v[2]
	var hz=v[3]
	var plate=[["d8d4c6","c9c4b4"],["7f9490","98aaa4"],["a5736a","b98a7c"],["6f675a","857c6b"]][v[5]]
	var nx=maxi(2,int(hx*2./2.2))
	var nz=maxi(2,int(hz*2./2.2))
	for i in nx:
		for j in nz:
			var q=off(p,yaw,(i+.5)*hx*2./nx-hx,(j+.5)*hz*2./nz-hz)
			if b.area.road_gap(q)<1.2:continue
			var g=earth(b,q,yaw)
			g.box(Vector3(0,.012,0),Vector3(hx*2./nx+.01,.024,hz*2./nz+.01),Color(plate[0]).lerp(Color(plate[1]),.5+.5*sin(i*2.1+j*1.3+n)))
			if (i*3+j*5+n)%4==0:P.scab(g,Vector3(.2,.03,.1),1.8,.9,SALTY,i+j,n)
			if v[5]!=3 and (i+j*2+n)%5==1:g.solid(Vector3(0,.1,0),Vector3(.9,.24,.8),"dcd8c9",.3,Vector3(0,i,0),8)
	# Frame of tarred boards, open where the rake went in.
	for s in [-1,1]:
		for e in [[Vector2(0,s*hz),hx,0.],[Vector2(s*hx,0),hz,PI*.5]]:
			var m=maxi(2,int(e[1]*2./1.9))
			for k in m:
				if (k*5+n+s)%7==3:continue
				var t=(k+.5)/m*2.-1.
				var q=off(p,yaw,e[0].x+(t*e[1] if e[2]==0. else 0.),e[0].y+(t*e[1] if e[2]!=0. else 0.))
				if b.area.road_gap(q)<1.:continue
				var g=wood(b,q,yaw+e[2])
				g.box(Vector3(0,.13,0),Vector3(e[1]*2./m-.04,.26,.09),["6a5b49","5d4f40","766551"][k%3],Vector3(.04*sin(k*3.),0,0))
				g.box(Vector3(-e[1]/m+.1,.2,0),Vector3(.12,.44,.16),"54483a")
	# Sluice at one corner, a rake and a barrow board.
	var q=off(p,yaw,hx-.2,-hz)
	if b.area.road_gap(q)>1. and b.open(q,[.6,.3],yaw,.0):
		var g=wood(b,q,yaw)
		for s in [-1,1]:g.box(Vector3(s*.5,.7,0),Vector3(.14,1.4,.16),"54483a")
		g.box(Vector3(0,1.36,0),Vector3(1.3,.12,.18),"6a5b49")
		g.box(Vector3(0,.55 if n%2 else .85,0),Vector3(.86,.8,.06),"766551")
		b.low(q,yaw,Vector2(.6,.12))
	if n%3==1:
		var g=wood(b,off(p,yaw,-hx*.3,hz*.4),n)
		g.rod(Vector3(-1.3,.08,0),Vector3(1.2,.2,0),.035,"a08a68",1.,5)
		g.box(Vector3(1.25,.1,0),Vector3(.1,.12,1.1),"8a7450")

# ---- net lane ---------------------------------------------------------------------------
static func vented(b,p,yaw,h,n):
	var g=wood(b,p,yaw)
	g.box(Vector3(.6,h+1.35,0),Vector3(1.1,.7,.9),"6b6458")
	g.box(Vector3(.6,h+1.78,0),Vector3(1.5,.12,1.2),"5d4f40",Vector3(0,0,.12))
	for k in 3:P.grime(g,Vector3(-.6+k*.5,h,1.86),Vector3(-.2+k*.5,h,1.86),1.4,2,"2c2622")
	if n==1:light(b,"chimney",p,yaw)

# Two rows of split fish on poles. They have hung for a year.
static func rack(b,p,yaw):
	if not room(b,p,yaw,3.,.5,.1,"fish rack"):return
	lay(b,"fish",func(g):fish(g),p,yaw,"shells")
	b.low(p,yaw,Vector2(3.,.4))
static func fish(g):
	for x in [-2.8,0.,2.8]:
		for s in [-1,1]:g.rod(Vector3(x,0,s*.6),Vector3(x,2.3,-s*.06),.06,"6a5b49",1.,5)
	for y in [1.3,2.05]:
		for z in ([0.] if y>2. else [-.3,.3]):
			g.rod(Vector3(-3.,y,z),Vector3(3.,y,z),.045,"766551",1.,5)
			for k in 15:
				if (k*3+int(y*4.))%8==1:continue
				g.solid(Vector3(k*.4-2.8,y-.3,z),Vector3(.16,.55,.1),["a58e66","8d7a5c","b59f78"][k%3],.45,Vector3(PI,.3*sin(k*2.),0),5)

# Nets drawn from roof to roof, so the lane is striped with shadow.
static func canopy(b,name,x,n):
	for r in b.area.roads:
		if r.name!=name:continue
		var l=b.area.Lane.new(r.points)
		var ends=[]
		for s in [-1,1]:
			var q=l.at(x,s*(r.half+1.1))
			ends.append(q)
			if b.open(q,[.2,.2],0.,.05):
				var g=wood(b,q)
				g.rod(Vector3.ZERO,Vector3(0,4.6,0),.12,"6a5b49",.8,7)
				b.wall(q,0.,Vector2(.15,.15))
		var mid=l.at(x)
		var yaw=l.yaw(x)
		var g=at(b,mid,yaw)
		var wide=r.half+1.1
		var tint=["5c8272","9a7a4d","7d8a80"][n%3]
		for k in 9:
			var z=(k/8.-.5)*7.
			P.tube(g,[Vector3(z,4.5,-wide),Vector3(z+.1*sin(k),3.9-.2*sin(k*2.),-wide*.4),Vector3(z,3.75,wide*.3),Vector3(z,4.5,wide)],.018,tint,3)
		for k in 7:
			var u=k/6.*2.-1.
			var y=4.5-.75*(1.-u*u)
			g.rod(Vector3(-3.5,y,u*wide),Vector3(3.5,y,u*wide),.016,tint,1.,3)
		for k in 6:g.solid(Vector3(sin(k*2.4)*3.,3.72+.1*(k%3),cos(k*1.9)*wide*.5),Vector3(.24,.24,.24),["b5563c","d8c891","c96a35"][k%3],.8,Vector3.ZERO,7)

# ---- bay ----------------------------------------------------------------------------------
# Boards on piles. Rails follow every side that has water behind it.
static func deck(b,poly,n):
	var line=PackedVector2Array(poly.map(func(q):return vec(q)))
	var box=Rect2(line[0],Vector2.ZERO)
	for q in line:box=box.expand(q)
	var along_x=n in [2,3,6]
	var step=2.
	for j in ceili(box.size.y/step):
		for i in ceili(box.size.x/step):
			var p=box.position+Vector2(i+.5,j+.5)*step
			if not Geometry2D.is_point_in_polygon(p,line) or not b.wet(p):continue
			var k=absi(i*5+j*7+n)%4
			lay(b,"deck %d"%k,func(g):planks(g,k),p,PI*.5 if along_x else 0.,"shells")
			if (i+j)%2==0:
				var g=wood(b,p)
				g.rod(Vector3(0,-1.7,0),Vector3(0,-.1,0),.17,"4e4335",.9,7)
				g.solid(Vector3(0,-.95,0),Vector3(.52,.3,.52),"4f5a34",.8,Vector3.ZERO,7)
	for i in line.size():
		var a=line[i]
		var c=line[(i+1)%line.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if Geometry2D.is_point_in_polygon((a+c)*.5+out*.4,line):out=-out
		var m=maxi(1,int(a.distance_to(c)/2.))
		for k in m:
			var w=a.distance_to(c)/m
			var p=a+way*(k+.5)*w
			if b.area.inside(p+out*.7) or not b.wet(p+out*.7):continue
			var g=wood(b,p-out*.12,-way.angle())
			g.box(Vector3(0,-.16,0),Vector3(w,.24,.18),"5d4f40")
			g.rod(Vector3(-w*.5,-1.7,0),Vector3(-w*.5,1.05+.12*sin(k*2.),0),.1,"5d4f40",.92,7)
			if (k*3+i+n)%6!=2:P.tube(g,[Vector3(-w*.5,.95,0),Vector3(0,.74,0),Vector3(w*.5,.95,0)],.032,"b5a071",4)
			if (k+i)%7==3:P.ring(g,Vector3(0,.6,.1),.3,.07,"b5563c",12,Vector3.BACK)
			b.low(p-out*.12,-way.angle(),Vector2(w*.5,.07))

static func planks(g,n):
	for k in 5:
		if n==3 and k==2:continue
		g.box(Vector3(0,-.03+.012*sin(k*3.+n),(k-2)*.4),Vector3(1.98,.09,.36),BOARD[(k+n)%4],Vector3(0,.012*sin(k*5.+n),0))
	for x in [-.8,.8]:g.box(Vector3(x,-.13,0),Vector3(.16,.12,2.),"5d4f40")

static func table(b,p,yaw):
	if not room(b,p,yaw,1.6,.9,.1,"table"):return
	var g=wood(b,p,yaw)
	g.box(Vector3(0,.76,0),Vector3(2.8,.08,1.),"8c7a60")
	for s in [-1,1]:
		g.box(Vector3(s*1.1,.38,0),Vector3(.12,.76,.8),"5d4f40")
		g.box(Vector3(0,.44,s*.95),Vector3(2.6,.07,.3),"79694f")
	for k in 5:g.solid(Vector3(k*.5-1.,.86,.2*sin(k*2.)),Vector3(.22,.1,.22),"b9b3a0" if k%2 else "7a4438",1.,Vector3.ZERO,8)
	g.rod(Vector3(.9,.8,-.2),Vector3(.9,1.1,-.2),.09,"d9b45a",.7,7)
	b.low(p,yaw,Vector2(1.4,1.))

# The sand bar: posts of old groynes and a row of stakes that marks the ford.
static func bar(b):
	for k in 13:
		for s in [-1,1]:
			var t=k/12.
			var p=Vector2(lerpf(110,126,t)+s*(6.6+.8*sin(k*2.)),lerpf(14,76,t))
			if not b.area.inside(p) or not b.open(p,[.2,.2],0.,.1) or (k+s)%3==0:continue
			var g=wood(b,p)
			g.rod(Vector3(0,-.6,0),Vector3(.12*sin(k*3.),1.1+.4*sin(k*2.4+s),0),.13,"5d4f40",.85,7)
			g.solid(Vector3(0,.2,0),Vector3(.4,.4,.4),"4f5a34",.7,Vector3.ZERO,7)
			b.low(p,0.,Vector2(.15,.15))
	for k in 16:
		var t=(k+.5)/16.
		var p=Vector2(lerpf(110,126,t)+4.*sin(k*2.4),lerpf(12,78,t))
		if not b.area.inside(p):continue
		var g=earth(b,p,k)
		g.solid(Vector3(0,.02,0),Vector3(3.4,.05,2.),["93835f","a89670","857656"][k%3],.8,Vector3.ZERO,9)
		if k%3==0:P.stain(g,Vector3(.4,.03,.2),Vector2(2.4,1.2),"4f6a6a",k)
		if k%5==2 and b.open(p,[1.8,.7],k,.2):b.put(["driftwood"],p,float(k))

# ---- the breach ------------------------------------------------------------------------------
# Concrete to the hip, sandbags to the chest, all of it leaning seawards.
static func parapet(b,line,gaps):
	along(b,line,2.6,gaps,func(p,yaw,k,w):
		var g=wood(b,p,yaw)
		g.box(Vector3(0,.55,0),Vector3(w-.05,1.1,.6),["8b867a","948f82","7f7a6e"][k%3],Vector3(.04*sin(k*2.),0,0))
		g.box(Vector3(0,.12,0),Vector3(w,.24,1.2),"77726a")
		g.box(Vector3(0,1.14,0),Vector3(w-.02,.12,.75),"a09a8b")
		if k%2:P.sandbags(g,Vector3(-w*.5,1.18,0),Vector3(w*.5,1.18,0),1)
		if k%4==2:P.hazard(g,Vector3(0,.6,.32),1.4,.3,5)
		for j in 3:P.scab(g,Vector3(-.8+j*.8,1.21,0),.5,.2,"5f6547",j+k)
		b.low(p,yaw,Vector2(w*.5,.35)),.3)

# The summer fair: a big wheel that came off its bearings.
static func fair(b,p):
	if not room(b,p,0.,7.,4.4,.1,"fair"):return
	var g=at(b,p,.2)
	var f=P.turn(g,Vector3(0,1.9,-.4),Vector3(1.22,0,.06))
	for s in [-.6,.6]:
		P.ring(g,Vector3(0,s,0),6.4,.09,"b0a48c",26)
		P.ring(g,Vector3(0,s,0),2.2,.06,"8d8778",16)
	for k in 13:
		var a=k*TAU/13.
		var d=Vector3(cos(a),0,sin(a))
		for s in [-.6,.6]:g.rod(Vector3(0,s,0),d*6.4+Vector3(0,s,0),.05,"9a9382",1.,4)
		g.rod(d*6.4-Vector3(0,.6,0),d*6.4+Vector3(0,.6,0),.07,"b0a48c",1.,5)
		if k%2==0:
			g.solid(d*6.4,Vector3(1.2,1.,1.2),PAINT[k%5],.7,Vector3(0,-a,0),8)
			g.box(d*6.4+Vector3(0,.1,0),Vector3(1.3,.12,1.3),SALTY,Vector3(0,-a,0))
	g.rod(Vector3(0,-1.,0),Vector3(0,1.,0),.34,P.RUST,1.,10)
	g.frame=f
	for s in [-1,1]:
		g.rod(Vector3(s*2.4,0,-2.6),Vector3(s*.3,4.6,-1.9),.13,"8f4a3a",1.,6)
		g.rod(Vector3(s*2.4,0,-1.2),Vector3(s*.3,4.6,-1.9),.13,"8f4a3a",1.,6)
	for v in [[0,1.6,5.4,1.6],[-4.,0,1.6,2.6],[4.,0,1.6,2.6]]:low(b,p,.2,v[0],v[1],v[2],v[3])
	# Ticket booth, striped, and three horses of the carousel.
	var q=p+Vector2(-9.6,4.6)
	if b.open(q,[1.1,1.1],0.,.1):
		var h=wood(b,q)
		for k in 6:h.box(Vector3(k*.34-.85,1.1,0),Vector3(.33,2.2,2.),SALTY if k%2 else "8f4a3a")
		h.solid(Vector3(0,2.7,0),Vector3(2.9,1.,2.9),"8f4a3a",.05,Vector3.ZERO,8)
		h.box(Vector3(0,1.3,1.02),Vector3(1.,.8,.05),"26302f")
		b.wall(q,0.,Vector2(1.,1.))
		words(b,"RIDES 1.00",Vector3(q.x,2.05,q.y+1.06),0.,.007,"e2cf9d")
	for k in 3:
		var r=p+Vector2(8.+k*1.7,3.4-k*2.2)
		if not b.open(r,[.7,.4],0.,.1):continue
		var h=wood(b,r,k*1.3)
		var t=P.turn(h,Vector3(0,.2,0),Vector3(0,0,1.3 if k==1 else .1))
		h.solid(Vector3(0,.8,0),Vector3(1.3,.55,.45),SALTY,.86,Vector3.ZERO,8)
		h.solid(Vector3(.75,1.3,0),Vector3(.35,.9,.3),SALTY,.7,Vector3(0,0,-.5),7)
		h.box(Vector3(0,1.08,0),Vector3(.5,.14,.5),PAINT[k])
		for x in [-.5,.5]:h.rod(Vector3(x,.7,.1),Vector3(x*1.4,.1,.1),.07,SALTY,.8,5)
		h.rod(Vector3(0,0,0),Vector3(0,2.2,0),.04,"b08a3a",1.,6)
		h.frame=t

# ---- huts -------------------------------------------------------------------------------------
# Striped huts for bathers. Every door was nailed shut from the outside, with a
# number, a cross and a count of days.
static func hut(b,p,yaw,n):
	if b.area.road_gap(p)<2.2 or not room(b,p,yaw,1.2,1.3,.0,"hut"):return
	lay(b,"hut %d %d"%[n%5,n%3],func(g):hut_(g,n%5,n%3),p,yaw,"shells")
	b.wall(p,yaw,Vector2(1.2,1.25))
	if n%3!=2:words(b,str(n+1),Vector3(p.x-.62,2.05,p.y+1.38),yaw,.006,"3b3430")
static func hut_(g,c,n):
	for k in 6:g.box(Vector3(k*.4-1.,1.15,0),Vector3(.39,2.1,2.4),SALTY if k%2 else PAINT[c])
	for s in [-1,1]:
		g.box(Vector3(s*.62,2.45,0),Vector3(1.5,.1,2.9),Color(PAINT[c]).darkened(.25),Vector3(0,0,-s*.56))
		Garage.face(g,[Vector3(-1.2,2.18,s*1.2),Vector3(1.2,2.18,s*1.2),Vector3(0,2.92,s*1.2)],SALTY,Vector3(0,0,s))
	g.box(Vector3(0,.1,1.6),Vector3(1.8,.2,.8),"857259")
	if n==2:
		# This one was opened from inside.
		g.box(Vector3(0,1.05,1.21),Vector3(.95,1.9,.04),"1f1c1c")
		g.box(Vector3(.75,.95,1.6),Vector3(.9,1.8,.06),PAINT[(c+2)%5],Vector3(0,-1.1,.12))
		for k in 3:g.box(Vector3(-.5+k*.4,.24,2.1+.3*sin(k*2.)),Vector3(.9,.05,.16),"9c8a6d",Vector3(0,k*.8,.05))
		g.solid(Vector3(.1,.22,1.8),Vector3(.9,.02,1.1),"5a2a22",.7,Vector3.ZERO,8)
	else:
		g.box(Vector3(0,1.05,1.22),Vector3(.95,1.9,.05),PAINT[(c+2)%5])
		for y in [.65,1.45]:g.box(Vector3(0,y,1.28),Vector3(1.5,.18,.06),"9c8a6d",Vector3(0,0,.08 if y<1. else -.06))
		if n==0:
			for s in [-1,1]:g.box(Vector3(.05,1.05,1.27),Vector3(.08,.8,.03),"a5352a",Vector3(0,0,s*.7))
		else:
			for k in 9:g.box(Vector3(-.36+(k%5)*.15,1.25-.34*(k/5),1.26),Vector3(.03,.24,.02),"2b2625",Vector3(0,0,1.2 if k%5==4 else .05*sin(k)))

static func walkway(b,p):
	if not b.area.inside(p):return
	for k in 14:
		var g=wood(b,p+Vector2(k*.43-2.8,.05*sin(k*2.)))
		if (k*7+int(p.x))%17!=5:g.box(Vector3(0,.05,0),Vector3(.39,.08,3.1),BOARD[(k+int(absf(p.x)))%4],Vector3(0,.02*sin(k*3.),0))

# A lifeguard's chair that ended as a guard post.
static func watch(b,p,yaw):
	if not room(b,p,yaw,1.,1.,.1,"chair"):return
	var g=wood(b,p,yaw,b.area.height(p))
	for x in [-.8,.8]:
		g.rod(Vector3(x,0,.9),Vector3(x*.7,2.6,.2),.08,SALTY,1.,6)
		g.rod(Vector3(x,0,-.8),Vector3(x*.7,2.6,-.4),.08,SALTY,1.,6)
	g.box(Vector3(0,2.5,-.1),Vector3(1.5,.1,1.2),"8f4a3a")
	g.box(Vector3(0,3.1,-.6),Vector3(1.4,1.1,.08),"8f4a3a")
	for k in 5:g.box(Vector3(0,.4+k*.45,.95-k*.14),Vector3(1.4,.07,.12),SALTY)
	g.solid(Vector3(0,4.4,-.1),Vector3(2.6,.5,2.6),"b08a3a",.1,Vector3(.1,0,.08),8)
	g.rod(Vector3(0,2.5,-.5),Vector3(0,4.4,-.2),.05,"6d6a64",1.,5)
	b.low(p,yaw,Vector2(.9,.95))

# ---- lighthouse -------------------------------------------------------------------------------
static func light_(b,p):
	var g=at(b,p)
	var f=g.frame
	g.frame=f*Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*1.72),Vector3.ZERO)
	Far.lighthouse(g)
	g.frame=f
	b.wall(p,0.,Vector2(2.7,2.7))
	b.wall(p,PI*.25,Vector2(2.7,2.7))
	light(b,"mast",p,0.,13.)
	if b.arena.night:
		var lamp=SpotLight3D.new()
		b.arena.add_child(lamp)
		lamp.position=Vector3(p.x,12.4,p.y)
		lamp.rotation=Vector3(-.36,.7,0)
		lamp.spot_range=60.
		lamp.spot_angle=16.
		lamp.light_energy=7.
		lamp.light_color=Color("ffe6b0")
		lamp.shadow_enabled=false

static func horn(b,p,yaw):
	if not room(b,p,yaw,1.3,1.6,.1,"foghorn"):return
	var g=wood(b,p,yaw)
	g.box(Vector3(0,.7,0),Vector3(2.,1.4,2.4),"8b867a")
	g.box(Vector3(0,1.45,0),Vector3(2.2,.14,2.6),"77726a")
	g=at(b,p,yaw)
	g.rod(Vector3(0,2.,-.8),Vector3(0,2.2,1.),.2,"8f4a3a",2.2,12)
	g.rod(Vector3(0,2.2,1.),Vector3(0,2.24,1.5),.44,"8f4a3a",1.9,12)
	g.rod(Vector3(0,2.25,1.49),Vector3(0,2.25,1.52),.78,"241f1f",1.,12)
	b.wall(p,yaw,Vector2(1.,1.2))

# ---- beach --------------------------------------------------------------------------------------
# Ribs higher than a man. One walks through the whale from tail to jaw.
static func whale(b,p,yaw,k):
	if not room(b,p,yaw,3.*k,1.4*k,.1,"whale"):return
	var g=earth(b,p,yaw)
	var bone="cdc2a4"
	for i in 9:
		for s in [-1,1]:
			if (i*3+s)%8==2:continue
			var x=(-2.+.52*i)*k
			var h=(1.75-.05*(i-3)*(i-3))*k
			var last=Vector3(x,-.1,1.02*s*k)
			for j in 7:
				var a=(j+1)*.23
				var next=Vector3(x+.06*j*k,sin(a)*h,s*cos(a)*1.04*k)
				g.rod(last,next,(.085-.008*j)*k,bone if (i+j)%4 else "a89d80",.92,7)
				last=next
	# The spine lies along one side now, half in the sand, out of the way.
	for i in 13:g.solid(Vector3((-2.3+.4*i)*k,.1*k,-1.45*k),Vector3(.26,.24,.3)*k,"b7ac8f",.8,Vector3(0,i*.4,.1),7)
	g.solid(Vector3(-3.1*k,.3*k,-.5*k),Vector3(1.4,.6,1.)*k,bone,.55,Vector3(0,.3,.1),10)
	for s in [-1,1]:g.rod(Vector3(-3.2*k,.12,s*.7*k),Vector3(-4.6*k,.2,s*.12*k),.13*k,bone,.5,7)
	for i in 12:P.scab(g,Vector3((-2.+.42*i)*k,.03,1.1*k*sin(i*2.)),.9,.4,"5d6c45",i,i)
	for i in 6:g.solid(Vector3((-1.8+.8*i)*k,.05,(1.2 if i%2 else -1.25)*k),Vector3(2.,.4,1.3),"b8a577",.4,Vector3(0,i,0),9)
	for i in [0,2,4,6,8]:
		for s in [-1,1]:
			if (i*3+s)%8!=2:b.low(off(p,yaw,(-2.+.52*i)*k,1.02*s*k),yaw,Vector2(.2,.2))
	b.wall(off(p,yaw,-3.1*k,-.5*k),yaw,Vector2(.6*k,.42*k))

# ---- drowned yard ---------------------------------------------------------------------------------
# No bodies came back, so every family set an anchor.
static func anchor(b,p,yaw,n):
	if not room(b,p,yaw,.9,.5,.1,"anchor"):return
	lay(b,"anchor %d"%(n%3),func(g):anchor_(g,n%3),p,yaw)
	b.low(p,yaw,Vector2(.7,.3))
static func anchor_(g,n):
	var f=P.turn(g,Vector3(0,0,0),Vector3(-.12*n,0,.16*(n-1)))
	g.rod(Vector3(0,.2,0),Vector3(0,2.5,0),.09,P.RUST,.9,7)
	P.ring(g,Vector3(0,2.7,0),.2,.05,P.RUST,9,Vector3.BACK)
	g.rod(Vector3(-.6,2.15,0),Vector3(.6,2.15,0),.07,"6b4c35",1.,6)
	for s in [-1,1]:
		P.tube(g,[Vector3(0,.3,0),Vector3(s*.5,.45,0),Vector3(s*.85,.95,0)],.09,P.RUST,6)
		g.solid(Vector3(s*.85,1.05,0),Vector3(.4,.5,.1),"6a4230",.1,Vector3(0,0,-s*.5),4)
	g.frame=f
	g.solid(Vector3(0,.08,.7),Vector3(1.,.25,1.8),"6d6048",.6,Vector3.ZERO,9)
	g.box(Vector3(0,.35,.2),Vector3(.7,.4,.05),"8a7450",Vector3(-.2,0,0))
	for k in 3:g.box(Vector3(0,.44-.1*k,.235),Vector3(.44-.1*k,.03,.02),"3b3430",Vector3(-.2,0,0))
	for k in 5:g.solid(Vector3(sin(k*2.4)*.6,.1,.7+cos(k*2.4)*.8),Vector3(.18,.16,.18),SALTY,.7,Vector3.ZERO,6)

# ---- shores ------------------------------------------------------------------------------------------
# Sand slides under the water in three sheets, foam lies on the last. The quay
# side of the breach is a wall instead.
static func shoreline(b,_plan):
	round_(b,2.6,func(p,out,yaw,w,k,i):
		if not b.wet(p+out*2.4):return
		var name=b.area.district(p-out*2.).name
		var y=b.area.height(p-out*.4)
		var g=earth(b,p,yaw,y)
		var o=(Vector3(out.x,0,out.y)*g.frame.basis).normalized()
		var deck_=b.area.shapes.slice(1).any(func(s):return Geometry2D.is_point_in_polygon(p+out*1.,s))
		if name=="THE BREACH" and not deck_:
			g=wood(b,p,yaw)
			g.box(o*.4+Vector3(0,-.6,0),Vector3(w+.04,1.5,.7),"6d685e")
			g.box(o*.4+Vector3(0,.1,0),Vector3(w-.04,.2,.9),"8b867a")
			if k%2:P.rock(g,o*1.7+Vector3(0,-1.1,0),Vector3(1.8,1.1,1.4),"6f6b61",k)
			return
		var wet_=1.+.35*sin(k*1.3+i*2.)
		g.solid(o*.5+Vector3(0,-.13,0),Vector3(w+1.2,.3,2.6*wet_),"a5946e",.8,Vector3(.1*signf(o.z),0,0),8)
		g.solid(o*1.7+Vector3(0,-.36,0),Vector3(w+1.4,.3,3.*wet_),"85775a",.8,Vector3(.13*signf(o.z),0,0),8)
		g.solid(o*3.1+Vector3(0,-.62,0),Vector3(w+1.6,.3,3.2),"6d6852",.8,Vector3(.13*signf(o.z),0,0),8)
		if k%2==0 and y>-.5:g.box(o*(2.7+.3*sin(k*2.))+Vector3(0,-.42,0),Vector3(w*1.2,.03,.3),"c3c8bc",Vector3(0,.12*sin(k*3.),0))
		if deck_:return
		if (k*5+i)%7==2:P.rock(g,o*(1.6+sin(k*3.))+Vector3(0,-.4,0),Vector3(1.3,.8,1.),"77736a",k)
		if (k*3+i)%8==4:
			for j in 3:P.scab(g,o*.3+Vector3(j*.6-.6,.04,0),.9,.25,"4f5a34",j+k,j)
		if (k+i)%13==6 and b.open(p-out*1.6,[1.4,.8],yaw,.1):b.put(["driftwood"],p-out*1.6,yaw+.2)
		# Groynes run out from the open beach.
		if name=="HUT ROW" and k%5==2:
			for j in 7:
				var q=p+out*(j*1.1-.6)
				wood(b,q,j,y).rod(Vector3(0,-1.6,0),Vector3(0,.75-.16*j+.12*sin(j*3.),0),.17,"5d4f40",.9,7))

# Landwards a bank of dunes closes the map, with a storm fence that the sand has
# half swallowed.
static func edge(b,_plan):
	round_(b,2.8,func(p,out,yaw,w,k,i):
		if b.wet(p+out*2.4) or gated(b,p):return
		var low_=out.y>.3
		var g=earth(b,p+out*1.6,yaw)
		var h=(.9 if low_ else 1.7)*(1.+.3*sin(k*1.7+i))
		g.solid(Vector3(0,h*.35,0),Vector3(w+2.2,h,4.2),"a5946e" if k%2 else "998863",.42,Vector3(0,.2*sin(k),0),9)
		g=wood(b,p+out*.3,yaw)
		if k%5!=3:
			for j in 6:g.box(Vector3((j-2.5)*w/6.,.6,0),Vector3(.1,1.2-.1*(j*k%3),.04),"857259" if j%2 else "9c8a6d",Vector3(.05*sin(j+k),0,.05*sin(j*3.+k)))
			for y in [.35,.9]:g.rod(Vector3(-w*.5,y,.03),Vector3(w*.5,y,.03),.015,"4b4a46",1.,3)
		if k%2:b.vista("coast",true,p+out*(3.+sin(k*2.)),k*1.3)
		for row in 2:
			var q=p+out*(9.+row*8.+2.*sin(k*2.+row))
			if k%3==row and b.area.edge_gap(q)>5. and b.area.road_gap(q)>4. and not b.wet(q):b.vista("coast",false,q,k*1.7))
