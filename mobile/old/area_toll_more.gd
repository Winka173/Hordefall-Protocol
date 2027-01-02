extends "res://old/area_toll_kit.gd"
# The outer districts of the Tollway: the drivers' ring, the pile-up, the salt
# store and the rest area, then its gates and what lies beyond the fence.
const Plots=preload("res://old/area_plots.gd")
const Campus=preload("res://old/area_campus_life.gd")
const SALT=["dedcd4","d2d0c8","e6e4dd"]

# ---- the ring of trailers --------------------------------------------------
# Eleven trailers nose to tail. Lamps run from the mast to every roof.
static func camp(b):
	var c=Vector2(104,-94)
	var tints=["8a4a3a","4f6a72","a08542","6f7a6c","8d8a7c","5a5f74","7d5a44"]
	var ends=[]
	for k in 14:
		var a=k*TAU/14.
		var p=c+Vector2(cos(a),sin(a))*20.
		ends.append(p)
		# West, east and the way south stay open.
		if k in [0,7,4]:continue
		var yaw=-a-PI*.5
		if not b.open(p,[4.2,1.2],yaw,.0,true) or b.area.road_gap(p)<1.4:continue
		rig(b,p,yaw,tints[k%7],k)
		# Boards close the space under the bed.
		var g=Kit.hard(b,off(p,yaw,0,0),yaw)
		for i in 6:g.box(Vector3((i-2.5)*1.02,.45,-1.1),Vector3(.96,.86,.05),["7a6144","6d5940","857050"][(i+k)%3],Vector3(0,0,.03*sin(i*2.+k)))
	for v in [[126.6,-86.6,1.3,"7a4a3a"],[81.6,-101.4,-1.7,"46566a"],[95.4,-69.4,.2,"8d8a7c"]]:
		var p=Vector2(v[0],v[1])
		if b.open(p,[2.75,1.15],v[2],.0):cab(b,p,v[2],v[3])
	# Mast with strings of bulbs.
	var g=Kit.hard(b,c+Vector2(0,-4))
	g.rod(Vector3.ZERO,Vector3(0,6.2,0),.12,"8d6d49",.7,7)
	for k in 3:g.rod(Vector3(cos(k*2.1)*1.1,0,sin(k*2.1)*1.1),Vector3(0,1.6,0),.06,"8d6d49",1.,5)
	b.wall(c+Vector2(0,-4),0.,Vector2(.3,.3))
	var top=Vector3(0,6.1,0)
	shine(b,c+Vector2(0,-4),0.,func(g2):
		for k in 14:
			if k%2:continue
			var e=ends[k]-(c+Vector2(0,-4))
			var to=Vector3(e.x,3.6,e.y)
			for i in 9:
				var u=(i+.7)/9.6
				var q=top.lerp(to,u)-Vector3.UP*1.5*u*(1.-u)*2.
				g2.solid(q,Vector3(.15,.19,.15),["ffcf86","ffe2ae","ff9e5a"][(i+k)%3],.8,Vector3.ZERO,6))
	for k in 14:
		if k%2:continue
		var e=ends[k]-(c+Vector2(0,-4))
		var to=Vector3(e.x,3.6,e.y)
		var last=top
		g=Kit.hard(b,c+Vector2(0,-4))
		for i in 6:
			var u=(i+1)/6.
			var q=top.lerp(to,u)-Vector3.UP*(3.*u*(1.-u)-.1)
			g.rod(last,q,.018,"34393b",1.,3)
			last=q
	light(b,"flood",c+Vector2(1.2,-3.4),0.)
	# Doors as tables, seats out of the cabs, a stove from a wheel.
	for k in 9:
		var a=k*TAU/9.+.3
		var p=c+Vector2(cos(a)*7.6,3.+sin(a)*5.4)
		if b.area.road_gap(p)<.9 or not b.open(p,[.5,.5],0.,.2):continue
		lay(b,"cab seat %d"%(k%3),func(g2):
			var col=["3f4a55","6a4a3a","4b4e4f"][k%3]
			g2.box(Vector3(0,.42,0),Vector3(.62,.22,.6),col)
			g2.box(Vector3(0,.85,-.28),Vector3(.6,.76,.18),col,Vector3(-.2,0,0))
			g2.box(Vector3(0,1.32,-.38),Vector3(.34,.2,.14),col)
			g2.box(Vector3(0,.16,0),Vector3(.5,.32,.5),"2b2e30"),p,atan2(c.x-p.x,c.y+3.-p.y))
		b.low(p,0.,Vector2(.3,.3))
	for v in [[94,-88.4,.5],[113.4,-87.4,-.6]]:
		var p=Vector2(v[0],v[1])
		if b.open(p,[.9,.5],v[2],.2):
			lay(b,"table",func(g2):Campus.table(g2),p,v[2])
			b.low(p,v[2],Vector2(.85,.5))
	for k in 5:
		var p=c+Vector2(-9.+k*4.4,-12.6)
		if b.open(p,[1.3,1.2],0.,.1):
			lay(b,"dome %d"%k,func(g2):Campus.dome(g2,["7a4a3c","4f6a72","8a7a46","56694c","6a5468"][k],k),p,.2*sin(k*2.))
			b.low(p,0.,Vector2(1.3,1.2))
	Kit.words(b,Vector2(104,-71),0.,"DRIVERS ONLY","b0563f",1.7)
	Kit.jersey(b,[[127,-99],[127,-95.6]])
	for v in [[70,-84,.4,"a08542",3],[118,-118,2.9,"6f7a6c",1]]:
		var p=Vector2(v[0],v[1])
		if b.open(p,[4.2,1.2],v[2],.2) and b.area.road_gap(p)>1.6:rig(b,p,v[2],v[3],v[4])

# ---- the pile-up -----------------------------------------------------------
# Forty cars became one. What burned is still warm.
static func pile(b):
	var c=Vector2(137,-31.4)
	for k in 22:
		var layer=0 if k<11 else (1 if k<18 else 2)
		var i=[k,k-11,k-18][layer]
		var a=i*2.4+layer
		var r=[1.,.62,.3][layer]
		var p=c+Vector2(cos(a)*6.4*r*sqrt((i+.6)/11.*(1.+layer*.4)),sin(a)*3.*r)
		var g=Kit.hard(b,p,a*1.7)
		var old=P.turn(g,Vector3(0,[.0,.95,1.95][layer],0),Vector3(.34*sin(k*2.1),0,(.3+.3*layer)*sin(k*1.3)))
		wreck(g,k%3)
		g.frame=old
	b.wall(c,.34,Vector2(7.4,3.2))
	var g=Kit.hard(b,c)
	for k in 9:g.rod(Vector3(-5.+k*1.2,1.2+.5*sin(k),2.*sin(k*2.)),Vector3(-5.6+k*1.3,3.+.9*sin(k*1.7),2.6*sin(k*2.+1.)),.06,"7b4a30",1.,5)
	light(b,"hulk",c+Vector2(-2,1),0.)
	# Black shapes strewn over both decks, the middle of each stays open.
	for v in [[92,-28.6,-1.1],[104,-34.4,.5],[113,-28.,1.9],[121,-41.4,.7],[128.6,-34.,2.4],[150,-49.6,.4],[158,-43,2.2],[95,-1.4,.4],[107,-14,1.2],[117,-8.6,.6],[126,-20.6,2.8],[148,-20.4,.2],[158,-32.6,1.],[164,-24,2.6]]:
		var p=Vector2(v[0],v[1])
		if b.open(p,[2.1,.9],v[2],.0) and b.area.inside(p):hulk(b,p,v[2],int(absf(p.x)))
	for v in [[88,-20.4,-.5,3],[90,5.4,-.3,10],[164,-55,-.3,6]]:
		var p=Vector2(v[0],v[1])
		if b.open(p,[2.1,.9],v[2],.0):car(b,p,v[2],v[3])
	# The tanker that began it, split along its belly.
	for s in [-1,1]:
		var p=Vector2(98+s*3.6,-41.6-s*1.4)
		var yaw=.36+s*.18
		g=Kit.hard(b,p,yaw)
		for k in 12:
			var a=k*PI/9.-.5
			if a>PI+.5:continue
			g.box(Vector3(0,1.35+sin(a)*1.25,cos(a)*1.25),Vector3(6.2-.5*absf(sin(k*2.)),.07,.5),["4a4644","5a4a40","3a3533"][k%3],Vector3(-a+PI*.5,0,.04*sin(k*3.)))
		for x in [-2.,0.,2.]:P.ring(g,Vector3(x,1.35,0),1.3,.06,"6b4636",12,Vector3.RIGHT,-.4,PI+.4,4)
		wheels(g,[s*1.4,s*2.4],1.,.42,true)
		b.wall(p,yaw,Vector2(3.,1.2))
	light(b,"embers",Vector2(98,-41),0.)
	for k in 16:
		var p=Vector2(112+k*2.9,-38+13.*absf(sin(k*2.3)))
		if b.open(p,[.3,.3],0.,.0,true):P.flakes(Kit.hard(b,p),Vector3(0,.04,0),Vector2(2.2,1.6),6,"7b4a30")
	Kit.tape(b,[[78,-31],[84,-37],[90,-44]])
	Plots.shroud(b,Vector2(118,-25.2),.3,1,5)

# ---- the salt store --------------------------------------------------------
# The dome burst under its own load. The ground is white far past the gate.
static func depot(b):
	var c=Vector2(98,36)
	var g
	for k in 16:
		# Ribs and sheets; the front quarter has fallen out towards the yard.
		var a=k*TAU/16.
		var front=sin(a)>.25
		var p=c+Vector2(cos(a),sin(a))*9.
		g=Kit.hard(b,c)
		var last=null
		for i in 6:
			var u=i/6.*PI*.5
			if front and i>1+k%2:break
			var q=Vector3(cos(a)*9.*cos(u),7.*sin(u),sin(a)*9.*cos(u))
			if last!=null:g.rod(last,q,.11,"7a6144",1.,5)
			last=q
		g=Kit.cast(b,p,-a+PI*.5)
		if k in [4,3]:continue
		g.box(Vector3(0,.55,0),Vector3(3.5,1.1,.4),"989791")
		if front:
			b.low(p,-a+PI*.5,Vector2(1.76,.24))
			continue
		b.wall(p,-a+PI*.5,Vector2(1.76,.24))
		g=Kit.cast(b,c)
		for i in 4:
			if Kit.wear(Vector2(k*1.3,i),4.)<.16:continue
			var u=(i+.5)/6.*PI*.5+.06
			var m=a+PI/16.
			g.box(Vector3(cos(m)*8.95*cos(u),7.*sin(u),sin(m)*8.95*cos(u)),Vector3(3.5*cos(u),.08,2.),Color(["6f7f78","7d8c84"][(i+k)%2]),Vector3(PI*.5-u,-m+PI*.5,0))
	# The heap keeps its shape under the open sky.
	g=Pine.earth(b,c)
	g.solid(Vector3(0,1.7,-1.8),Vector3(12.6,3.6,10.),SALT[0],.16,Vector3.ZERO,14)
	g.solid(Vector3(2.4,1.,2.),Vector3(8.,2.,7.),SALT[1],.2,Vector3(0,.4,0),11)
	g.solid(Vector3(-3.,.7,3.2),Vector3(6.,1.4,6.),SALT[2],.25,Vector3(0,.9,0),10)
	b.low(c+Vector2(0,-1.2),0.,Vector2(5.4,4.4))
	for k in 13:
		var q=Vector2(98+cos(k*2.4)*(11.+k*.7),42+sin(k*2.4)*(6.+k*.7))
		if b.area.road_gap(q)<.6 or not b.open(q,[.8,.7],0.,.1):continue
		lay(b,"drift %d"%(k%3),func(g2):g2.solid(Vector3(0,.16,0),Vector3(2.4,.44,1.8),SALT[k%3],.35,Vector3(0,k%3,0),9),q,k*1.3,"stock")
	# A track of bare feet leads out of the salt and stops.
	g=Kit.cast(b,Vector2(104,47))
	for k in 16:g.box(Vector3(-4.+k*.62,.035,.3*sin(k*.6)+.16*(1 if k%2 else -1)),Vector3(.3,.02,.12),"8d8a80",Vector3(0,.25*sin(k*.6),0))
	for v in [[114.6,30,PI*.5],[118.6,30.4,PI*.5],[116,46.4,.25]]:
		var p=Vector2(v[0],v[1])
		if b.open(p,[2.9,1.3],v[2],.0):
			lay(b,"gritter",func(g2):gritter(g2),p,v[2])
			b.wall(p,v[2],Vector2(3.1,1.2))
	Kit.chain(b,[[74,20],[78,42],[86,56]],[[9,5],[28,5]],false,.2)
	Kit.chain(b,[[80,62],[92,61],[104,56],[114,46]],[[8,5],[26,6]],false,.2)
	Kit.words(b,Vector2(84,60.4),0.,"SALT",Kit.PAINT,1.6)
	Kit.pylon(b,Vector2(76,60.8),.2,"HIGHWAY DEPOT","depot",4.8)
	Kit.parking(b,Vector2(86,22.6),0.,3,.4)

static func garage(b,r,p,yaw,half):
	if r==0:
		# A gritter's engine on trestles.
		var q=off(p,yaw,.6,-.6)
		if b.open(q,[1.2,.8],yaw,.4):
			var g=Kit.hard(b,q,yaw)
			for s in [-1,1]:g.box(Vector3(s*.8,.4,0),Vector3(.12,.8,1.1),"7a6144")
			g.box(Vector3(0,1.1,0),Vector3(1.7,.7,.8),"5b625f")
			for k in 4:g.rod(Vector3(-.6+k*.4,1.45,0),Vector3(-.6+k*.4,1.7,0),.12,"6b4636",1.,7)
			b.low(q,yaw,Vector2(1.,.6))
		return
	for i in 3:
		var q=off(p,yaw,-half.x*.5+i*half.x*.5,-half.y+.9)
		if not b.open(q,[.6,.5],yaw,.1):continue
		lay(b,"tyre pile %d"%(i%2),func(g):
			for k in 3+i%2:P.ring(g,Vector3(.06*sin(k*2.),.16+.26*k,0),.36,.14,"26232a",10),q,yaw)
		b.low(q,yaw,Vector2(.5,.5))

# ---- the rest area ---------------------------------------------------------
static func food(b,r,p,yaw,half):Campus.canteen(b,r,p,yaw,half)

# On the last evening they carried every table outside and laid one for all
# two hundred. The bulbs still burn above it.
static func rest(b):
	for i in 12:
		if i in [3,8]:continue
		var p=Vector2(-79+i*2.7,80+.18*sin(i*2.))
		if not b.open(p,[1.3,.9],0.,.0,true):continue
		lay(b,"feast %d"%(i%4),func(g):feast(g,i%4),p,.0)
		b.low(p,0.,Vector2(1.36,.48))
	for i in 7:
		var x=-81.+i*5.4
		for s in [-1,1]:
			var p=Vector2(x,80+s*3.6)
			if i%2==0 and b.open(p,[.2,.2],0.,.1,true):
				Kit.hard(b,p).rod(Vector3.ZERO,Vector3(0,3.7,0),.06,"8d6d49",1.,6)
				b.wall(p,0.,Vector2(.12,.12))
	shine(b,Vector2(-65,80),0.,func(g):
		for s in [-1,1]:
			for k in 46:
				var x=-16.+k*.72
				var u=fposmod(x+16.,10.8)/10.8
				g.solid(Vector3(x,3.6-3.2*u*(1.-u),s*3.6*(1. if k%4 else .96)),Vector3(.15,.19,.15),["ffcf86","ffe2ae","ff9e5a"][k%3],.8,Vector3.ZERO,6)
		for j in 4:
			for k in 9:
				var u=(k+.5)/9.
				g.solid(Vector3(-16.+j*10.8,3.6-2.6*u*(1.-u),-3.6+7.2*u),Vector3(.15,.19,.15),["ffcf86","ffe2ae"][k%2],.8,Vector3.ZERO,6))
	for x in [-76,-55]:light(b,"flood",Vector2(x,76.6),0.)
	var sheet=Kit.hard(b,Vector2(-65,83.6))
	sheet.box(Vector3(0,2.7,0),Vector3(7.4,1.,.05),"c9c4b2",Vector3(.05,0,.02))
	plate(b,Vector3(-65,2.7,83.68),"EVERYONE EATS","7a2c24",.0125)
	# Coaches in herring-bone, their hatches open.
	for v in [[-99,44.6,.42,"6f7f8a"],[-99,52,.42,"a08542"],[-99,59.4,.42,"8a5a44"]]:Plots.coach(b,Vector2(v[0],v[1]),v[2],int(v[1])%2,v[3])
	for y in [41,48.4,55.8,63]:Kit.hatch(b,Vector2(-99,y),.42,Vector2(4.8,.3),Kit.PAINT)
	Kit.parking(b,Vector2(-51,41),PI*.5,4,.5)
	Kit.words(b,Vector2(-99,66.6),0.,"COACHES",Kit.PAINT,1.3)
	Kit.pylon(b,Vector2(-88,34),.0,"REST AREA","shop",6.)
	Kit.pylon(b,Vector2(-117.6,56),.5,"MOTEL","flats",4.6)
	Kit.kerb(b,[[-106,70],[-90,69],[-48,69]],[[20,5],[44,5]])
	Kit.tactile(b,Vector2(-86,66.6),Vector2(-58,66.6))
	Kit.island(b,Vector2(-79,41.6),0.,Vector2(4.2,1.),2)
	Kit.island(b,Vector2(-61,41.6),0.,Vector2(4.2,1.),2)
	for v in [[-88,76.6,0],[-87,85,1],[-46.4,78,2]]:
		var p=Vector2(v[0],v[1])
		if b.open(p,[.9,.7],0.,.2):
			lay(b,"table",func(g):Campus.table(g),p,v[0])
			lay(b,"umbrella %d"%v[2],func(g):Campus.umbrella(g,v[2]),p,v[0])
			b.low(p,v[0],Vector2(.85,.55))
	Kit.brick(b,[[-108,68],[-108,84],[-98,93]],[[7,5]],false,"7d7064")
	Kit.chain(b,[[-134,70],[-127,64],[-121,60]],[],false)

static func feast(g,n):
	# Cloth, plates and bottles; the benches were never pushed back.
	g.box(Vector3(0,.72,0),Vector3(2.7,.08,.94),"8d6d49")
	g.box(Vector3(.0,.77,0),Vector3(2.71,.02,.98),["c9c4b2","c1bba8","b9b4a0","c9c4b2"][n])
	for s in [-1,1]:
		g.box(Vector3(0,.55,s*.49),Vector3(2.71,.42,.02),["c9c4b2","c1bba8","b9b4a0","c9c4b2"][n])
		g.box(Vector3(0,.43,s*.95),Vector3(2.5,.07,.3),"7a6144")
		for x in [-.9,.9]:g.box(Vector3(x,.2,s*.95),Vector3(.08,.4,.26),"6d5940")
		for i in 4:
			var x=(i-1.5)*.66
			g.rod(Vector3(x,.78,s*.3),Vector3(x,.8,s*.3),.13,"d8d6cc",1.,9)
			if (i+n)%3==0:g.solid(Vector3(x,.83,s*.3),Vector3(.16,.07,.14),"7a4c38",.6,Vector3.ZERO,6)
			g.solid(Vector3(x+.22,.85,s*.22),Vector3(.07,.13,.07),"7f9d95",1.1,Vector3.ZERO,6)
	for x in [-.7,.4]:g.solid(Vector3(x+.1*n,.95,.04),Vector3(.1,.34,.1),["4a6630","7a4a3a"][n%2],.4,Vector3.ZERO,7)
	g.solid(Vector3(-.1,.86,0),Vector3(.4,.16,.3),["8a7446","9a7f59"][n%2],.7,Vector3(0,n,0),8)

# ---- gates and beyond ------------------------------------------------------
static func gate(b,v):
	var near=b.area.near_road(v,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var out=1. if b.area.inside(near.p+Vector2(0,-7).rotated(-yaw)) else -1.
	for s in [-1,1]:
		var q=off(near.p,yaw,s*(near.half*.5+.4),out*(3. if s<0 else 7.))
		Kit.jersey(b,[off(q,yaw,-1.2,0),off(q,yaw,1.2,0)])
		lay(b,"blinker",func(g):blinker(g),off(near.p,yaw,s*(near.half+.7),-out*2.),yaw)
	if near.half<4.:return
	# Gantry over the motorway with its last orders.
	var p=off(near.p,yaw,0,-out*7.)
	var g=Kit.hard(b,p,yaw)
	for s in [-1,1]:
		P.truss(g,Vector3(s*(near.half+2.4),0,0),Vector3(s*(near.half+2.4),5.6,0),.6,5,"7f8a8c",.05)
		b.wall(off(p,yaw,s*(near.half+2.4),0),yaw,Vector2(.4,.4))
	for y in [5.2,5.8]:g.box(Vector3(0,y,0),Vector3(near.half*2.+5.2,.12,.3),"7f8a8c")
	for s in [-1,1]:g.box(Vector3(s*2.3,5.1,.2),Vector3(3.8,1.7,.12),"3c5f8a")
	shine(b,p,yaw,func(g2):
		for s in [-1,1]:
			for z in [-1,1]:g2.box(Vector3(s*2.3,5.1,.2+z*.08),Vector3(.16,1.1,.03),"e0523c",Vector3(0,0,z*.8)))

# Fields, sheds and pylons; the motorway noise fence near the houses.
static func shed(g,n):
	var tint=[Color("7d8488"),Color("8f8a80"),Color("6f7f78")][n%3]
	var w=13.+n%2*3.
	g.box(Vector3(0,2.6,0),Vector3(w,5.2,9.),tint)
	g.solid(Vector3(0,5.9,0),Vector3(w+.5,1.4,9.4),tint.darkened(.15),.4,Vector3.ZERO,4)
	for s in [-1,1]:
		for k in 3:
			g.box(Vector3((k-1)*w*.3,1.7,s*4.53),Vector3(2.8,3.4,.06),"5b625f" if (k+n)%3 else "2b2e30")
			g.box(Vector3((k-1)*w*.3,4.2,s*4.53),Vector3(3.,.7,.05),"2f3d43")
		for k in int(w/1.1):g.box(Vector3((k+.5)*1.1-w*.5,2.6,s*4.52),Vector3(.06,5.1,.05),tint.lightened(.08))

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
		match b.area.district((a+c)*.5-out*4.).name:
			"CHECKPOINT","SALT DEPOT":Kit.chain(b,line,gaps,true,.3)
			"NOISE WALL":Kit.brick(b,line,gaps,false,"74604f")
			"REST AREA":Kit.palisade(b,line,gaps,"5f6a58")
			"RIG CIRCLE":Kit.chain(b,line,gaps,false,.5)
			_:Kit.jersey(b,line,gaps)
		var span=a.distance_to(c)
		# A belt of planted trees, thick where the noise was worst.
		for row in 2:
			for k in int(span/6.5):
				var p=a+way*(k+.5+.3*sin(k*2.+row))*6.5+out*(4.2+row*5.+1.2*sin(k*1.7))
				if b.area.edge_gap(p)<2.6 or Pine.tarred(b,p) or Kit.wear(p,2.1)<.14:continue
				b.put(["oak"] if (k+row)%3 else ["reeds","bush"],p,k*1.7)
		for k in maxi(1,int(span/20.)):
			var p=a+way*(k+.5)*span/maxi(1,int(span/20.))+out*21.
			if b.area.edge_gap(p)<16. or Pine.tarred(b,p) or b.area.road_gap(p)<8. or taken.any(func(v):return v.distance_to(p)<17.):continue
			taken.append(p)
			var n=int(Kit.wear(p,2.7)*9.)
			var turn=-way.angle() if out.y<0. else -way.angle()+PI
			if n%4==3:pole(b,p,turn)
			elif b.area.district(a-out*4.).name=="NOISE WALL":lay(b,"town %d"%(n%5),func(g):Campus.block(g,n%5,2+n%2),p,turn,"cast")
			else:lay(b,"shed %d"%(n%3),func(g):shed(g,n%3),p,turn,"cast")

static func pole(b,p,yaw):
	# High voltage mast.
	lay(b,"high mast",func(g):
		P.truss(g,Vector3.ZERO,Vector3(0,15.,0),2.8,6,"7f8a8c",.07,.25)
		for y in [10.5,13.]:
			P.truss(g,Vector3(-3.4,y,0),Vector3(3.4,y,0),.5,5,"7f8a8c",.05)
			for s in [-1,1]:g.rod(Vector3(s*3.3,y,0),Vector3(s*3.3,y-.9,0),.09,"5a4038",1.,6),p,yaw)
