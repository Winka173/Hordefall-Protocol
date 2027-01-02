extends RefCounted
# Set pieces of Dead Mall. The drawing lies square here, so metres are metres:
# x to the right, z towards the camera. See area_city.gd for what is shared.
const C=preload("res://old/area_city.gd")
const Kit=preload("res://old/area_modern.gd")
const Plots=preload("res://old/area_plots.gd")
const Base=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const P=preload("res://old/landmark_parts.gd")
const STEEL="8b9092"
const DARK="34393b"
const CREAM="d8ccb0"
const AMBER="e6b23a"
const RED="d8422f"
const TEAL="58c0b4"
const PINK="d8639a"
const LEAF=["4f6338","5f7340","3f5534"]
const SHOP=["a69a84","968b78","c6bca4","9c5a34","4a3f36","f0dba4","gg","#w##","dl#c#",0]
const INNER=["b3aa98","a59c8a","c9c0aa","7d5a44","4a3f36","f0dba4","gg","#w##","dl#c#",0]

static func furnish(b,plan):
	C.A=0.
	C.neon.clear()
	Pine.plant(b)
	rotunda(b)
	galleries(b)
	store(b)
	food(b)
	Base.hall(b,Vector2(34,-44),0.,Vector2(14,8))
	Base.hall(b,Vector2(66,-45),0.,Vector2(10.5,7))
	cinema(b)
	deck(b,plan)
	fort(b)
	loading(b)
	garden(b)
	orders(b)
	for v in plan.DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	for v in [[-158,28],[158,26],[-148,-92],[148,-89],[0,106]]:C.checkpoint(b,Vector2(v[0],v[1]),"MALL CLOSED")
	for v in [[0,0,11,11],[0,25,13,5],[-26,62,6,6],[-108,-8,11,6],[-108,19,10,7],[-112,94,5,4],[122,-14,7,4],[0,-94,12,5],[26,60,9,7],[118,22,7,6]]:b.keep(Vector2(v[0],v[1]),Vector2(v[2],v[3]))
	C.light_up(b)

static func put(b,key,draw,p,yaw,room,solid=null,margin=.08):
	if not b.open(p,room,yaw,margin):return false
	C.lay(b,key,draw,p,yaw)
	if solid:b.low(p,yaw,solid)
	return true

# ---- glass hall ------------------------------------------------------------
# Sixteen bays round the relay. The northern half still carries its ribs up to
# nothing, the southern half is broken down to the sill.
static func rotunda(b):
	for i in 32:
		var a=(i+.5)*TAU/32.
		var n=Vector2.from_angle(a)
		var p=n*17.
		var yaw=atan2(n.x,n.y)
		if minf(absf(p.x),absf(p.y))<4.6:continue
		var north=n.y<.15
		var tall=4.4 if n.y<-.3 else (2.6 if north else 1.05)
		var g=Kit.cast(b,p,yaw)
		g.box(Vector3(0,.35,0),Vector3(3.4,.7,.5),"a49a88")
		g.box(Vector3(0,.74,0),Vector3(3.44,.1,.62),"c6bca4")
		if north:
			for k in 2:
				var c=Color(Kit.GLASS[(i+k)%3]).lightened(.08)
				if C.hash_(p,k+2.)>.25:g.box(Vector3((k-.5)*1.6,tall*.5+.4,0),Vector3(1.5,tall-.9,.06),c)
				else:g.solid(Vector3((k-.5)*1.6,1.3,0),Vector3(1.4,1.1,.05),c,.3,Vector3.ZERO,4)
			g.box(Vector3(0,tall,0),Vector3(3.44,.2,.4),"6f7a7c")
		b.wall(p,yaw,Vector2(1.72,.28))
	# Columns and ribs. Local x of a rib points outwards.
	for i in 16:
		var a=i*TAU/16.
		var n=Vector2.from_angle(a)
		var p=n*17.
		if absf(p.x)<3. or absf(p.y)<3.:continue
		var g=Kit.cast(b,p,-a)
		var up=n.y<.1
		g.solid(Vector3(0,.5,0),Vector3(1.1,1.,1.1),"968b78",.9,Vector3.ZERO,10)
		if not up:
			g.solid(Vector3(0,1.3,0),Vector3(.7,1.2,.7),"b3aa98",.9,Vector3(.1,0,.08),10)
			for k in 3:g.rod(Vector3(.1*k-.1,1.8,.1),Vector3(.16*k-.2,2.5,.2*k-.2),.03,C.BAR,1.,4)
			b.wall(p,-a,Vector2(.5,.5))
			continue
		g.solid(Vector3(0,3.6,0),Vector3(.7,6.2,.7),"b3aa98",.92,Vector3.ZERO,10)
		g.box(Vector3(0,6.8,0),Vector3(1.1,.4,1.1),"c6bca4")
		b.wall(p,-a,Vector2(.5,.5))
		var h=Kit.hard(b,p,-a)
		var last=Vector3(0,7.,0)
		var n_=5+(i*3)%4
		for k in n_:
			var u=(k+1)/9.*PI*.5
			var to=Vector3(-17.*(1.-cos(u))*.9,7.+5.4*sin(u),0)
			h.rod(last,to,.13,STEEL,1.,6)
			if k%2:h.rod(to,to+Vector3(0,-.5,.7),.03,STEEL,1.,4)
			last=to
		h.rod(last,last+Vector3(-.5,-.6,.3),.08,"6f4a34",1.,5)
	# Hoops tie the standing ribs together, with the last panes in them.
	for v in [[17.,7.,.12],[16.1,9.2,.08],[14.3,10.7,.08]]:P.ring(Kit.hard(b,Vector2.ZERO),Vector3(0,v[1],0),v[0],v[2],STEEL,14,Vector3.UP,PI*1.04,PI*1.96)
	for i in 9:
		if C.hash_(Vector2(i,31.))<.35:continue
		var a=PI*1.08+i*PI*.105
		var g=Kit.hard(b,Vector2(cos(a),sin(a))*16.5,-a+PI*.5)
		g.box(Vector3(0,8.1,0),Vector3(2.9,2.,.05),Color(Kit.GLASS[i%3]).lightened(.14),Vector3(.4,0,0))
	# The eye of the dome fell flat and stands on its edge against a planter.
	var q=Vector2(-10.8,8.4)
	var g=Kit.hard(b,q,.7)
	var old=P.turn(g,Vector3(0,.65,0),Vector3(.34,0,0))
	P.ring(g,Vector3.ZERO,2.7,.14,STEEL,18)
	P.ring(g,Vector3.ZERO,1.2,.1,STEEL,12)
	for k in 8:g.rod(Vector3(cos(k*PI/4.)*1.2,0,sin(k*PI/4.)*1.2),Vector3(cos(k*PI/4.)*2.7,0,sin(k*PI/4.)*2.7),.06,STEEL,1.,5)
	for k in [1,4,6]:g.solid(Vector3(cos(k*PI/4.+.4)*1.9,.02,sin(k*PI/4.+.4)*1.9),Vector3(1.1,.04,1.2),"8fa8ad",.8,Vector3(0,k,0),4)
	g.frame=old
	b.low(q,.7,Vector2(2.2,1.6))
	# Two stairs that used to move. They end in the air.
	for s in [-1,1]:
		q=Vector2(s*10.6,-12.) if s<0 else Vector2(6.4,-13.6)
		stairs(b,q,PI*.5+.2 if s<0 else .1)
	for i in 26:
		var p=Vector2.from_angle(i*2.4)*(5.+10.*sqrt(i/26.))
		if b.open(p,[.5,.5],0.,.05,true):C.lay(b,"shards %d"%(i%4),func(g2):shards(g2,i%4),p,i*1.7)
	# Names over the ways out.
	for v in [[0,-16.4,"FASHION"],[0,17.6,"CENTRAL MALL"]]:
		if v[1]<0:banner(b,Vector2(v[0],v[1]),0.,v[2],AMBER,8.2,4.6)
	pylons(b,Vector2(-6.4,20.4),"CENTRAL")
	pylons(b,Vector2(6.4,20.4),"MALL")
	Kit.tactile(b,Vector2(-4,19.6),Vector2(4,19.6))
	Kit.zebra(b,Vector2(0,33),0.,7.,4.)

static func shards(g,n):
	for i in 15:
		var a=i*2.4+n
		var d=1.9*sqrt((i+.5)/15.)
		g.solid(Vector3(cos(a)*d,.03+.02*(i%3),sin(a)*d),Vector3(.5+.4*sin(i*3.),.025,.3),["8fa8ad","7f979d","a9bdbf"][(i+n)%3],.4,Vector3(.1*sin(i*2.),i,.12*cos(i)),4 if i%2 else 3)

static func stairs(b,p,yaw):
	var g=Kit.hard(b,p,yaw)
	for k in 9:g.box(Vector3(0,.2+k*.3,1.8-k*.42),Vector3(1.1,.2,.42),["5b6163","6d7577"][k%2])
	for s in [-1,1]:
		g.box(Vector3(s*.7,1.55,.1),Vector3(.1,.8,4.8),STEEL,Vector3(.62,0,0))
		g.box(Vector3(s*.7,2.,.1),Vector3(.18,.12,4.9),"26292a",Vector3(.62,0,0))
	g.box(Vector3(0,1.1,-1.6),Vector3(1.4,2.2,.5),DARK)
	for k in 3:g.rod(Vector3(-.4+k*.4,2.9,-2.),Vector3(-.5+k*.5,2.6-.3*(k%2),-2.8),.04,C.BAR,1.,4)
	b.wall(C.off(p,yaw,0,-.2),yaw,Vector2(.85,2.1))

# A dark board with a lit rim on two posts or hung at a wall.
static func banner(b,p,yaw,text,tint,wide,high):
	var g=Kit.hard(b,p,yaw)
	g.box(Vector3(0,high,0),Vector3(wide,1.1,.24),"23262a")
	for s in [-1,1]:g.rod(Vector3(s*(wide*.5-.1),0,-.05),Vector3(s*(wide*.5-.1),high+.4,-.05),.08,STEEL,1.,6)
	var l=C.glow(p,yaw)
	for s in [-1,1]:l.box(Vector3(0,high+s*.5,.13),Vector3(wide-.1,.05,.04),tint)
	C.plate(b,p,high,text,tint,.0105,yaw,.14)

static func pylons(b,p,text):
	var g=Kit.cast(b,p)
	g.box(Vector3(0,.3,0),Vector3(2.4,.6,1.3),"968b78")
	Kit.hard(b,p).box(Vector3(0,1.6,0),Vector3(2.2,2.,.5),"3a4245")
	C.glow(p).box(Vector3(0,2.64,0),Vector3(2.2,.08,.52),AMBER)
	C.plate(b,p,1.6,text,CREAM,.0078,0.,.26)
	b.wall(p,0.,Vector2(1.2,.65))

# One shop. front: 0 south, 1 east, 2 north, 3 west; the front is a wide door
# between low panes, the back has a service door. Walls south of the middle
# stay low so that one always sees who stands inside.
static func unit(b,p,half,front,last=false):
	var c=[Vector2(-half.x,half.y),half,Vector2(half.x,-half.y),-half]
	for side in 4:
		var a=c[side]
		var e=c[(side+1)%4]
		if side==front:Kit.partition(b,p,0.,a,e,[.5],SHOP,1.1 if side!=0 else 1.05,1.6,"w")
		elif side==(front+2)%4:Kit.partition(b,p,0.,a,e,[.3 if front%2==0 else .7],INNER,3.1,1.3,"#")
		else:
			# Party walls are shared: only the west or north one is built, and
			# the far one of the last shop in the row.
			var first=side==(3 if front%2==0 else 2)
			if first or last:Kit.partition(b,p,0.,a,e,[],INNER,2.9,1.,"#")

static func rack(g,n):
	# Clothes rail, half empty.
	for s in [-1,1]:
		g.rod(Vector3(s*.9,0,0),Vector3(s*.9,1.35,0),.03,STEEL,1.,5)
		g.box(Vector3(s*.9,.04,0),Vector3(.06,.06,.6),STEEL)
	g.rod(Vector3(-.9,1.35,0),Vector3(.9,1.35,0),.03,STEEL,1.,5)
	for k in 9:
		if (k*3+n)%5==0:continue
		g.box(Vector3(k*.2-.8,.92,0),Vector3(.09,.78,.46),[["7d4a42","8f6d45","5d6d74"],["6f7f5a","9a8f76","4d5a64"],["8a5a70","77685c","b09a6a"]][n%3][k%3],Vector3(0,.1*sin(k*2.),0))

static func shelf(g,n):
	# Low gondola with goods on two boards.
	g.box(Vector3(0,.12,0),Vector3(2.1,.24,.8),"5b6163")
	g.box(Vector3(0,.7,0),Vector3(2.1,1.2,.08),"8d8a80")
	for y in [.28,.8]:
		g.box(Vector3(0,y,0),Vector3(2.1,.05,.8),"a59c8a")
		for k in 8:
			if (k*5+n*3+int(y*10.))%4==0:continue
			g.box(Vector3((k%4)*.5-.75,y+.17,-.22 if k<4 else .22),Vector3(.36,.28,.3),["8a4a3a","4f7a78","b09a5a","77685c","6b7052"][(k+n)%5],Vector3(0,.2*sin(k*3.),0))

static func case_(g,n):
	# Counter with a glass top.
	g.box(Vector3(0,.4,0),Vector3(2.,.8,.7),["6f5a48","5b6163"][n%2])
	g.box(Vector3(0,.92,0),Vector3(2.,.24,.7),"6f8c92")
	g.box(Vector3(0,1.05,0),Vector3(2.04,.04,.74),"a9bdbf")
	for k in 4:g.solid(Vector3(k*.4-.6,1.1,.1),Vector3(.2,.03,.2),"8fa8ad",.4,Vector3(0,k,0),3)

# Dressed, posed, and all looking the same way.
static func dummy(g,n):
	var skin="c9bda8"
	var cloth=["7d4a42","5d6d74","b09a6a","4f5a46","8a5a70"][n%5]
	g.solid(Vector3(0,.03,0),Vector3(.5,.05,.5),"4a4c4c",1.,Vector3.ZERO,12)
	for s in [-1,1]:
		g.rod(Vector3(s*.1,.06,.02),Vector3(s*.09,.86,0),.06,"4a4a50" if n%2 else skin,1.2,6)
		var hand=Vector3(s*.36,.86,.16) if (n+int(s>0))%3 else Vector3(s*.42,1.7,.2)
		g.rod(Vector3(s*.21,1.36,0),Vector3(s*.3,1.1 if hand.y<1. else 1.42,.06),.05,cloth,1.,6)
		g.rod(Vector3(s*.3,1.1 if hand.y<1. else 1.42,.06),hand,.045,skin,.8,6)
	g.solid(Vector3(0,1.12,0),Vector3(.38,.62,.24),cloth,1.1,Vector3.ZERO,8)
	if n%2==0:g.solid(Vector3(0,.72,0),Vector3(.56,.5,.42),cloth,.6,Vector3.ZERO,9)
	g.rod(Vector3(0,1.4,0),Vector3(0,1.55,0),.05,skin,1.,6)
	if n!=3:g.solid(Vector3(0,1.7,.01),Vector3(.21,.3,.24),skin,.86,Vector3.ZERO,8)

static func screen(g,n):
	g.box(Vector3(0,.4,0),Vector3(1.7,.8,.5),"5b5048")
	g.box(Vector3(0,1.3,-.05),Vector3(1.5,.9,.1),"17191b")
	g.box(Vector3(0,.84,0),Vector3(.5,.08,.3),"17191b")
	for k in n:g.box(Vector3(-.5+k*.5,.9,.16),Vector3(.3,.12,.2),"2d3133")

static func bed(g,n):
	g.box(Vector3(0,.22,0),Vector3(1.6,.3,2.),"6f5a48")
	g.box(Vector3(0,.48,0),Vector3(1.56,.24,1.94),"c4bda8")
	g.box(Vector3(0,.8,-1.),Vector3(1.7,1.,.1),"6f5a48")
	g.box(Vector3(.02,.62,.3),Vector3(1.64,.1,1.3),["7d4a42","5d6d74"][n%2],Vector3(0,.04,0))
	for s in [-1,1]:g.box(Vector3(s*.38,.66,-.68),Vector3(.6,.14,.36),"d3cbb8")

# What each trade puts on its floor. Half is the inside of the shop.
static func fit(b,p,half,front,kind,n):
	var spots=[]
	for i in 6:spots.append([Vector2((i%3-1)*half.x*.6,(i/3-.5)*half.y*.95),0.])
	var k=0
	for v in spots:
		k+=1
		var q=p+v[0]
		if C.hash_(q)<.2:continue
		match kind:
			"fashion":
				if k%3==0:put(b,"dummy %d"%(k%5),func(g):dummy(g,k%5),q,front*PI*.5,[.3,.3],Vector2(.24,.24),.5)
				else:put(b,"rack %d"%(k%3),func(g):rack(g,k%3),q,.15*sin(k*2.+n),[.95,.32],Vector2(.92,.25),.62)
			"toys","grocer":put(b,"shelf %d"%((k+n)%4),func(g):shelf(g,(k+n)%4),q,.08*sin(k*3.),[1.05,.42],Vector2(1.05,.4),.62)
			"gold":put(b,"case %d"%(k%2),func(g):case_(g,k%2),q,PI*.5*(k%2),[1.,.4],Vector2(1.,.36),.62)
			"video":
				if put(b,"screen %d"%(k%3),func(g):screen(g,k%3),q,0.,[.85,.3],Vector2(.85,.26),.62) and k%3!=1:
					# Still on, tuned to nothing.
					var l=C.glow(q)
					l.box(Vector3(0,1.3,.01),Vector3(1.38,.78,.02),["7f9aa3","55707c","8f9b98"][k%3])
					for j in 6:l.box(Vector3(.5*sin(j*3.+k),1.+j*.11,.025),Vector3(.7+.3*cos(j*2.),.03,.01),"c3cccb")
			"beds":
				if k%2:put(b,"bed %d"%(k%2),func(g):bed(g,k%2),q,.05*sin(k*2.),[.85,1.05],Vector2(.82,1.),.62)

const TRADES=[["fashion","MODA",PINK],["video","VOLT",TEAL],["beds","SLEEPWELL","9fb0d8"],["toys","TOY BOX",AMBER],["gold","GOLDMAN","e8d28a"],["fashion","DENIM CO",TEAL],["grocer","FRESH",  "9cc46a"],["video","PIXEL",RED],["toys","KIDZ",PINK],["fashion","TAILOR","e8d28a"]]
static func galleries(b):
	# West gallery, six on each side, one of them gutted by fire.
	for i in 6:
		for s in 2:
			var p=Vector2(-66.+i*8.7+.35,-8.5 if s==0 else 8.5)
			trade(b,p,Vector2(4.35,4.5),0 if s==0 else 2,i*3+s*5,i==5)
	for i in 3:
		for s in 2:trade(b,Vector2(22.+i*9.,-8.5 if s==0 else 8.5),Vector2(4.5,4.5),0 if s==0 else 2,i*3+s*2+4,i==2)
	for i in 4:
		for s in 2:trade(b,Vector2(-8.5 if s==0 else 8.5,-47.6+i*8.7),Vector2(4.5,4.35),1 if s==0 else 3,i*3+s*4+1,i==3)
	# Ribs of the glass roof over the aisles; the panes lie below.
	for i in 8:arch(b,Vector2(-67.+i*6.9,0),PI*.5,i)
	for i in 4:arch(b,Vector2(20.4+i*7.2,0),PI*.5,i+3)
	for i in 5:arch(b,Vector2(0,-49.+i*7.2),0.,i+1)
	# The staff pushed the dummies out to hold the aisle. They face the gate.
	for i in 14:
		var q=Vector2(-68.4+(i/7)*1.5,-3.+(i%7)*1.)
		if i%7==3:continue
		if C.hash_(q)>.2:put(b,"dummy %d"%(i%5),func(g):dummy(g,i%5),q,-PI*.5+.15*sin(i*3.),[.26,.26],Vector2(.24,.24),.05)
	for v in [[-52,0],[-33,.4],[30,0],[0,-32]]:
		var q=Vector2(v[0],v[1])
		var g=Kit.cast(b,q,0. if v[0] else PI*.5)
		g.box(Vector3(0,.3,0),Vector3(3.4,.6,1.4),"968b78")
		g.box(Vector3(0,.62,0),Vector3(3.1,.08,1.1),"5b4a38")
		for k in 5:g.solid(Vector3(k*.6-1.2,.95,.2*sin(k*2.)),Vector3(.6,.8,.6),LEAF[k%3],.3,Vector3(.2*sin(k*3.),k,0),6)
		for s in [-1,1]:g.box(Vector3(0,.42,s*.95),Vector3(2.6,.08,.44),"8a6a4a")
		b.low(q,0. if v[0] else PI*.5,Vector2(1.7,.95))
	# Kiosks in the aisle.
	for v in [[-43,-.6,"KEYS",AMBER],[39,.4,"PHONES",TEAL]]:
		var q=Vector2(v[0],v[1])
		var g=Kit.hard(b,q)
		g.box(Vector3(0,.55,0),Vector3(2.4,1.1,1.6),"6f5a48")
		g.box(Vector3(0,1.14,0),Vector3(2.6,.08,1.8),"c6bca4")
		C.glow(q).box(Vector3(0,.7,.82),Vector3(1.8,.4,.03),v[3])
		C.plate(b,q,.7,v[2],"23262a",.0055,0.,.85)
		b.low(q,0.,Vector2(1.25,.85))
	# West doors.
	for s in [-1,1]:
		Kit.cast(b,Vector2(-70.6,s*4.3)).box(Vector3(0,2.,0),Vector3(.9,4.,.9),"968b78")
		b.wall(Vector2(-70.6,s*4.3),0.,Vector2(.45,.45))

static func trade(b,p,half,front,n,last):
	var v=TRADES[n%10]
	unit(b,p,half,front,last)
	fit(b,p,half-Vector2(.7,.7),front,v[0],n)
	# The name hangs on the tall wall, or stands over a low front.
	if front==0:
		var q=p+Vector2(1.6,-half.y+.32)
		C.glow(q).box(Vector3(0,2.5,0),Vector3(3.6,.9,.06),Color(v[2]).darkened(.62))
		for s in [-1,1]:C.glow(q).box(Vector3(0,2.5+s*.46,.03),Vector3(3.7,.05,.05),v[2])
		C.plate(b,q,2.5,v[1],v[2],.0088,0.,.08)
	elif n%2:
		var out=Vector2(sin(front*PI*.5),cos(front*PI*.5))
		var q=p+out*(half.y if front==2 else half.x)-Vector2(3. if front==2 else 0.,3. if front!=2 else 0.)
		Kit.hard(b,q).box(Vector3(0,1.7,0),Vector3(.5 if front!=2 else 2.2,.7,.3),"23262a")
		Kit.hard(b,q).rod(Vector3.ZERO,Vector3(0,1.4,0),.06,STEEL,1.,5)
		if front==2:C.plate(b,q,1.7,v[1],v[2],.0062,0.,.17)

static func arch(b,p,yaw,n):
	var g=Kit.hard(b,p,yaw)
	var r=4.5
	var whole=n%3!=1
	var last=null
	for k in 11:
		if not whole and k in [4,5,6]:
			last=null
			continue
		var a=PI-k*PI/10.
		var to=Vector3(cos(a)*r,3.+sin(a)*2.6,0)
		if last!=null:g.rod(last,to,.08,STEEL,1.,5)
		last=to
	for s in [-1,1]:
		g.rod(Vector3(s*r,0,0),Vector3(s*r,3.,0),.1,STEEL,1.,6)
	if whole:g.rod(Vector3(0,5.6,0),Vector3(0,5.6,3.2),.05,STEEL,1.,5)
	if n%2==0:C.lay(b,"shards %d"%(n%4),func(g2):shards(g2,n%4),p+Vector2(1.2*sin(n*2.),.8*cos(n*3.)),n)

# The department store: rails in blocks, tills, and the queue for the last sale.
static func store(b):
	var p=Vector2(-42,-40)
	var half=Vector2(20,13)
	Kit.partition(b,p,0.,Vector2(-half.x,half.y),half,[.28,.72],SHOP,3.4,1.6,"w#")
	Kit.partition(b,p,0.,Vector2(half.x,-half.y),-half,[.25,.7],SHOP,3.6,1.5,"##w")
	Kit.partition(b,p,0.,-half,Vector2(-half.x,half.y),[.5],SHOP,3.4,1.5,"#w")
	Kit.partition(b,p,0.,half,Vector2(half.x,-half.y),[.5],SHOP,3.4,1.5,"#w")
	for i in 5:
		for j in 3:
			if j==1 and i in [2]:continue
			var q=p+Vector2((i-2)*7.4,(j-1)*7.6)
			for k in 4:
				var v=q+Vector2((k%2-.5)*2.5,(k/2-.5)*2.4)
				if C.hash_(v)<.22:continue
				if j==2:put(b,"shelf %d"%((i+k)%4),func(g):shelf(g,(i+k)%4),v,0.,[1.05,.42],Vector2(1.05,.4),.1)
				else:put(b,"rack %d"%((i+j)%3),func(g):rack(g,(i+j)%3),v,.1*sin(k*2.+i),[.95,.32],Vector2(.92,.25),.1)
	for i in 6:
		for j in 2:
			var q=p+Vector2((i-2.5)*6.6,(j-.5)*8.6)
			var g=Kit.cast(b,q)
			var tall=3.6 if j==0 else 1.6
			g.box(Vector3(0,tall*.5,0),Vector3(.6,tall,.6),"b3aa98")
			g.box(Vector3(0,.5,0),Vector3(.8,1.,.8),"6f7a7c")
			b.wall(q,0.,Vector2(.4,.4))
	# Tills in the middle and a rope queue of dummies with baskets.
	for k in 2:put(b,"case %d"%k,func(g):case_(g,k),p+Vector2(-1.2+k*2.4,0),0.,[1.,.4],Vector2(1.,.36),.05)
	for i in 9:put(b,"dummy %d"%(i%5),func(g):dummy(g,i%5),p+Vector2(-3.4+i*.85,3.9),PI+.1*sin(i*2.),[.26,.26],Vector2(.24,.24),.02)
	var w=p+Vector2(0,-half.y+.36)
	C.glow(w).box(Vector3(0,2.7,0),Vector3(9.,1.2,.06),"5a2620")
	for s in [-1,1]:C.glow(w).box(Vector3(0,2.7+s*.62,.03),Vector3(9.2,.06,.05),RED)
	C.plate(b,w,2.7,"EVERYTHING MUST GO","f0dba4",.0115,0.,.08)
	# Roof edge along the back, bars and two ducts.
	for i in 13:
		var q=p+Vector2(-18.+i*3.,-half.y+.8)
		if C.hash_(q)<.2:continue
		var g=Kit.cast(b,q)
		var deep=1.1+1.2*C.hash_(q,1.3)
		g.box(Vector3(0,3.75,deep*.5-.8),Vector3(3.,.24,deep),"847b6a")
		g.box(Vector3(0,4.05,-.85),Vector3(3.,.4,.2),"a69a84")
		for k in 3:g.rod(Vector3(k-1.,3.7,deep-.85),Vector3(k-1.1,3.4,deep-.3),.022,C.BAR,1.,4)
	for x in [-9.,8.]:Kit.unit(Kit.hard(b,p+Vector2(x,-half.y+1.)),Vector3(0,3.9,0),.9)

# ---- food court ------------------------------------------------------------
# Everybody pushed the tables together once. Sixty plates, sixty chairs, and a
# gap in the middle where one passes between the two heads.
static func seat(g,_n):
	g.box(Vector3(0,.45,0),Vector3(.42,.05,.42),"7d5a44")
	g.box(Vector3(0,.74,-.2),Vector3(.4,.5,.04),"7d5a44",Vector3(-.12,0,0))
	for v in [[-.17,-.17],[.17,-.17],[-.17,.17],[.17,.17]]:g.rod(Vector3(v[0],0,v[1]),Vector3(v[0],.44,v[1]),.018,STEEL,1.,4)

static func laid(g,n):
	g.box(Vector3(0,.74,0),Vector3(2.02,.06,1.1),"cbbfa2")
	g.box(Vector3(0,.6,.56),Vector3(2.02,.3,.02),"bdb193")
	for s in [-1,1]:g.box(Vector3(s*.8,.36,0),Vector3(.07,.72,.8),DARK)
	for k in 6:
		var q=Vector3((k%3-1)*.66,.78,-.34 if k<3 else .34)
		g.solid(q,Vector3(.3,.02,.3),"e0dac9",1.,Vector3.ZERO,12)
		if (k+n)%3:g.solid(q+Vector3(0,.03,0),Vector3(.16,.05,.14),["6b5236","77804a","8a4a3a"][(k+n)%3],.6,Vector3(0,k,0),6)
		for s in [-1,1]:g.box(q+Vector3(s*.2,0,0),Vector3(.02,.01,.2),"a9aaa2")
	if n%2:
		g.rod(Vector3(0,.77,0),Vector3(0,1.02,0),.035,"d8cdb0",1.,6)
		g.solid(Vector3(0,1.08,0),Vector3(.05,.1,.05),"e8a24a",.2,Vector3.ZERO,5)
	else:g.solid(Vector3(.05,.88,0),Vector3(.16,.24,.16),"5d6d74",.6,Vector3.ZERO,8)

static func food(b):
	var p=Vector2(68,-4)
	var half=Vector2(22,17)
	Kit.partition(b,p,0.,Vector2(-half.x,half.y),half,[.2,.5,.8],SHOP,3.4,1.7,"w")
	Kit.partition(b,p,0.,Vector2(half.x,-half.y),-half,[.2,.5,.8],SHOP,3.8,1.5,"#")
	Kit.partition(b,p,0.,-half,Vector2(-half.x,half.y),[.18,.6176],SHOP,3.4,1.9,"w#")
	Kit.partition(b,p,0.,half,Vector2(half.x,-half.y),[.32,.72],SHOP,3.4,1.7,"w#")
	var menu=[[-18.8,3.6,"NOODLE BAR",AMBER],[-6.6,7.4,"BURGER UNCLE",RED],[6.6,7.4,"PIZZA MIA","9cc46a"],[18.8,3.6,"DONUTS",PINK]]
	for v in menu:
		var q=p+Vector2(v[0],-half.y+3.)
		var g=Kit.hard(b,q)
		var wide=v[1]
		g.box(Vector3(0,.5,0),Vector3(wide,1.,.8),"6f5a48")
		g.box(Vector3(0,1.04,.05),Vector3(wide+.2,.08,1.),"c6bca4")
		g.box(Vector3(0,.5,.42),Vector3(wide,.3,.03),v[3])
		for k in int(wide/1.2):
			g.box(Vector3((k+.5)*1.2-wide*.5,1.2,-.1),Vector3(.8,.24,.5),["8d9294","6f7a7c"][k%2])
			g.box(Vector3((k+.5)*1.2-wide*.5,.6,-2.),Vector3(1.05,1.2,.8),["8d9294","7d8486"][k%2])
		b.low(q,0.,Vector2(wide*.5,.45))
		b.wall(q+Vector2(0,-2.1),0.,Vector2(wide*.5,.45))
		var l=C.glow(q)
		l.box(Vector3(0,2.55,-2.5),Vector3(wide,1.05,.1),"3a3430")
		for k in 3:
			l.box(Vector3((k-1)*wide*.31,2.35,-2.43),Vector3(wide*.27,.5,.03),"cdb98a" if (k+int(wide))%3 else "6d6250")
			for j in 3:l.box(Vector3((k-1)*wide*.31-.1,2.2+j*.14,-2.4),Vector3(wide*.16,.03,.02),"5d4a38")
		C.plate(b,q,2.86,v[2],v[3],.0066 if wide>4. else .0052,0.,-2.4)
		l.box(Vector3(0,3.1,-2.44),Vector3(wide,.06,.05),v[3])
	for i in 16:
		var x=-16.3+i*2.04+(1.6 if i>7 else 0.)
		var q=p+Vector2(x,2.4)
		C.lay(b,"laid %d"%(i%6),func(g):laid(g,i%6),q,0.)
		for k in 2:
			for s in [-1,1]:
				# Four have got up from the table.
				if C.hash_(q+Vector2(k,s))<.08:continue
				C.lay(b,"seat",func(g):seat(g,0),q+Vector2(k-.5,s*.95),(0. if s<0 else PI)+.12*sin(i*3.+k))
		b.low(q,0.,Vector2(1.03,1.))
	# Their own tables stand empty along the windows.
	for i in 12:
		var q=p+Vector2(-18.4+(i%6)*7.3,8.4 if i<6 else 13.4)+Vector2(1.1*sin(i*2.),.5*cos(i*3.))
		if not b.open(q,[1.2,1.2],0.,.3):continue
		var g=Kit.hard(b,q,i*1.3)
		g.solid(Vector3(0,.72,0),Vector3(1.2,.06,1.2),"b5aa92",1.,Vector3.ZERO,14)
		g.rod(Vector3(0,.04,0),Vector3(0,.7,0),.06,DARK,1.,6)
		g.solid(Vector3(0,.04,0),Vector3(.7,.07,.7),DARK,.8,Vector3.ZERO,10)
		g.box(Vector3(.2,.77,.1),Vector3(.42,.03,.3),["8a4a3a","5d6d74"][i%2],Vector3(0,i,0))
		if i%3==0:C.lay(b,"seat",func(g2):seat(g2,0),q+Vector2(1.1,.2),2.)
		b.low(q,0.,Vector2(.55,.55))
	for v in [[-11,-6.4],[11,-6.4],[-11,6.2],[11,6.2]]:
		var q=p+Vector2(v[0],v[1])
		var g=Kit.cast(b,q)
		var tall=4.2 if v[1]<0 else 1.5
		g.solid(Vector3(0,tall*.5,0),Vector3(.8,tall,.8),"b3aa98",.95,Vector3.ZERO,12)
		g.solid(Vector3(0,.5,0),Vector3(1.,1.,1.),"7d5a44",1.,Vector3.ZERO,12)
		b.wall(q,0.,Vector2(.42,.42))
	for i in 12:
		var q=p+Vector2(-20.+i*3.7,-half.y+.7)
		if C.hash_(q)<.25:continue
		var g=Kit.cast(b,q)
		g.box(Vector3(0,3.95,-.1),Vector3(3.7,.24,1.3+.5*C.hash_(q,1.7)),"847b6a")
		g.box(Vector3(0,4.3,-.75),Vector3(3.7,.5,.2),"a69a84")
	# A fork as tall as a house marks the terrace doors.
	var f=p+Vector2(5.4,half.y+2.6)
	if b.open(f,[.6,.6],0.,.05):
		var g=Kit.hard(b,f)
		g.box(Vector3(0,.3,0),Vector3(1.4,.6,1.2),"968b78")
		g.rod(Vector3(0,.5,0),Vector3(0,4.4,0),.16,"a9aaa2",1.4,9)
		g.solid(Vector3(0,4.9,0),Vector3(1.3,1.,.3),"a9aaa2",.9,Vector3(PI,0,0),8)
		for k in 4:g.rod(Vector3(k*.36-.54,5.3,0),Vector3(k*.4-.6,7.1 if k!=2 else 6.,0. if k!=2 else .5),.09,"a9aaa2",.6,7)
		b.wall(f,0.,Vector2(.7,.6))

# ---- cinema ----------------------------------------------------------------
static func sitter(g,n):
	# A tip-up seat, some with somebody still in it.
	g.box(Vector3(0,.42,.02),Vector3(.52,.14,.5),"6d2f2f")
	g.box(Vector3(0,.82,-.24),Vector3(.52,.76,.12),"7d3a36",Vector3(-.14,0,0))
	for s in [-1,1]:g.box(Vector3(s*.29,.46,-.02),Vector3(.06,.6,.5),"3a3034")
	if n==0:return
	var cloth=["","5d6d74","7a6a48","5a5262"][n]
	g.solid(Vector3(0,.78,-.08),Vector3(.42,.58,.28),cloth,.86,Vector3(-.1,0,.12*(n-2)),8)
	for s in [-1,1]:
		g.rod(Vector3(s*.11,.54,0),Vector3(s*.12,.52,.42),.07,"3f4348",1.,6)
		g.rod(Vector3(s*.12,.52,.42),Vector3(s*.12,.08,.46),.055,"3f4348",1.,6)
		g.rod(Vector3(s*.22,.98,-.06),Vector3(s*.27,.68,.14),.05,cloth,1.,6)
	g.solid(Vector3(.05*(n-2),1.2,-.04),Vector3(.2,.26,.22),"8a8468",.86,Vector3(.25,0,.25*(n-2)),8)

static func cinema(b):
	var p=Vector2(-106,-38)
	var half=Vector2(12,9.5)
	# The screen is the north wall. It never went dark.
	Kit.partition(b,p,0.,Vector2(half.x,-half.y),-half,[.1,.9],SHOP,4.4,1.3,"#")
	Kit.partition(b,p,0.,-half,Vector2(-half.x,half.y),[.62],INNER,3.4,1.4,"#")
	Kit.partition(b,p,0.,half,Vector2(half.x,-half.y),[.38],INNER,3.4,1.4,"#")
	Kit.partition(b,p,0.,Vector2(-half.x,half.y),half,[.2,.8],INNER,1.2,1.6,"#")
	var w=p+Vector2(0,-half.y+.5)
	var g=Kit.hard(b,w)
	g.box(Vector3(0,3.,0),Vector3(16.4,5.4,.3),"2a2426")
	for s in [-1,1]:
		for k in 5:g.solid(Vector3(s*(8.5+k*.34),2.8,.2+.1*(k%2)),Vector3(.42,5.4,.3),["6d2f2f","5a2628"][k%2],1.,Vector3.ZERO,7)
	var l=C.glow(w)
	l.box(Vector3(0,3.,.18),Vector3(15.4,4.6,.04),"a9b3ad")
	# A seaside road and a couple in a car, stuck on one frame.
	l.box(Vector3(0,1.5,.21),Vector3(15.4,1.6,.02),"6d7a78")
	l.box(Vector3(0,2.5,.21),Vector3(15.4,.5,.02),"7f979d")
	l.solid(Vector3(4.6,4.1,.22),Vector3(1.4,.02,1.4),"e9dfc0",1.,Vector3(PI*.5,0,0),16)
	l.box(Vector3(-2.4,1.75,.23),Vector3(4.4,.8,.02),"4a4c4c")
	l.box(Vector3(-2.6,2.35,.23),Vector3(2.2,.5,.02),"4a4c4c")
	for s in [-1,1]:
		l.solid(Vector3(-2.4+s*1.4,1.35,.24),Vector3(.8,.02,.8),"2a2426",1.,Vector3(PI*.5,0,0),12)
		l.solid(Vector3(-2.6+s*.4,2.7,.24),Vector3(.4,.02,.46),"2a2426",1.,Vector3(PI*.5,0,0),10)
	l.box(Vector3(6.,1.,.24),Vector3(.05,.05,.02),"2a2426")
	C.plate(b,w,1.12,"PLEASE REMAIN SEATED","2a2426",.0074,0.,.25)
	# Two blocks of seats with an aisle between and beside them.
	for j in 5:
		for s in [-1,1]:
			for i in 9:
				var q=p+Vector2(s*(1.7+i*.62+.31),-2.4+j*1.9)
				if i>7:continue
				var u=C.hash_(q)
				var n=0 if u<.42 else 1+int(u*30.)%3
				if u>.95:continue
				C.lay(b,"sitter %d"%n,func(g2):sitter(g2,n),q,PI)
			b.low(p+Vector2(s*4.3,-2.4+j*1.9),0.,Vector2(2.6,.34))
	var q=p+Vector2(0,7.8)
	Kit.hard(b,q).box(Vector3(0,.6,0),Vector3(1.,1.2,.8),"3d4244")
	b.low(q,0.,Vector2(.5,.4))
	# Foyer: sweets on the left, tickets on the right, carpet to both doors.
	var f=Vector2(-106,-22.5)
	Kit.partition(b,f,0.,Vector2(-12,6),Vector2(12,6),[.2,.5,.8],SHOP,1.1,1.7,"w")
	Kit.partition(b,f,0.,Vector2(-12,-6),Vector2(-12,6),[.5],SHOP,3.,1.5,"w#")
	Kit.partition(b,f,0.,Vector2(12,6),Vector2(12,-6),[.5],SHOP,3.,1.5,"w#")
	for v in [[0,-3.4,6.4,"POPCORN",AMBER]]:
		q=f+Vector2(v[0],v[1])
		g=Kit.hard(b,q)
		g.box(Vector3(0,.55,0),Vector3(v[2],1.1,.9),"6d2f2f")
		g.box(Vector3(0,1.13,0),Vector3(v[2]+.2,.08,1.1),"c6bca4")
		for k in 2:
			g.box(Vector3(k*3.-1.5,1.55,0),Vector3(.9,.8,.7),"8fa8ad")
			g.solid(Vector3(k*3.-1.5,1.4,0),Vector3(.8,.4,.6),"d8c98a",.6,Vector3.ZERO,8)
		C.glow(q).box(Vector3(0,.6,.47),Vector3(v[2]-1.,.5,.03),v[4])
		C.plate(b,q,.6,v[3],"2a2426",.0062,0.,.5)
		b.low(q,0.,Vector2(v[2]*.5,.5))
	for s in [-1,1]:
		for k in 4:
			q=f+Vector2(s*(3.6+k*1.6),1.2)
			if not b.open(q,[.15,.15],0.,.05):continue
			g=Kit.hard(b,q)
			g.rod(Vector3.ZERO,Vector3(0,.95,0),.035,"a88a4c",1.,6)
			g.solid(Vector3(0,.04,0),Vector3(.4,.06,.4),"a88a4c",.7,Vector3.ZERO,9)
			if k<3 and k!=1:g.rod(Vector3(0,.86,0),Vector3(s*1.6,.8,0),.04,"7d3a36",1.,5)
	# Marquee on two piers over the south doors, letters missing.
	var m=Vector2(-106,-15.2)
	g=Kit.hard(b,m)
	for s in [-1,1]:
		Kit.cast(b,m+Vector2(s*7.8,0)).box(Vector3(0,1.7,0),Vector3(.8,3.4,.8),"968b78")
		b.wall(m+Vector2(s*7.8,0),0.,Vector2(.42,.42))
	g=Kit.hard(b,m)
	g.box(Vector3(0,4.3,-.2),Vector3(17.,1.9,1.6),"2a2426")
	l=C.glow(m)
	l.box(Vector3(0,4.25,.63),Vector3(16.2,1.3,.05),"cfc39c")
	for k in 28:
		for s in [-1,1]:
			if (k*3+int(s>0))%5:l.solid(Vector3(k*.6-8.1,4.25+s*.8,.66),Vector3(.2,.2,.12),AMBER,.8,Vector3.ZERO,6)
	C.plate(b,m,4.5,"NOW SHOWING","2a2426",.0078,0.,.67)
	C.plate(b,m,3.92,"STAY  IN  IDE   DAY  9 14","2a2426",.0088,0.,.67)
	# The blade: a tall sign on the corner, seen from the boulevard.
	q=Vector2(-92.4,-14.6)
	g=Kit.hard(b,q)
	g.box(Vector3(0,.4,0),Vector3(1.6,.8,1.2),"968b78")
	g.box(Vector3(0,5.4,0),Vector3(1.5,9.2,.6),"3a2a30")
	g.solid(Vector3(0,10.4,0),Vector3(1.9,1.1,1.),"3a2a30",.3,Vector3.ZERO,6)
	l=C.glow(q)
	for s in [-1,1]:l.box(Vector3(s*.7,5.4,.32),Vector3(.09,9.,.05),PINK)
	for k in 5:C.plate(b,q,8.8-k*1.7,"ORION"[k],"f0dba4" if k!=2 else "6d5a48",.021,0.,.33)
	b.wall(q,0.,Vector2(.8,.6))
	# Red carpet out to the kerb, a rope line, stars in the pavement.
	for k in 7:Kit.cast(b,Vector2(-106,-14.4+k*1.9)).box(Vector3(.05*sin(k*3.),.025,0),Vector3(3.4,.04,1.86),"7a2f2c" if k!=4 else "63302c")
	for k in 8:
		q=Vector2(-121.+k*4.2,-3.6)
		if absf(q.x+106.)<2.5:continue
		Kit.cast(b,q).solid(Vector3(0,.02,0),Vector3(1.7,.03,1.7),"a88a4c",1.,Vector3(0,.3,0),5)
	C.bays(b,Vector2(-106,30),0.,7,.5)
	C.bays(b,Vector2(-106,11.5),PI,7,.6)
	Kit.arrow(b,Vector2(-94,20),PI*.5)
	C.bays(b,Vector2(-106,-69.5),0.,7,.6)
	C.bays(b,Vector2(-107,-56.5),PI,7,.5)
	Kit.words(b,Vector2(-106,-63),0.,"PATRONS ONLY",Kit.PAINT,1.4)
	Kit.palisade(b,[Vector2(-119,-50.4),Vector2(-93.4,-50.4)],[[12,6]])
	for v in [[-124,-11,1.6],[-88.6,14,1.4]]:Kit.island(b,Vector2(v[0],v[1]),0.,Vector2(v[2],1.),1)

# ---- sunken deck -----------------------------------------------------------
static func deck(b,plan):
	C.basin(b,plan.PIT,plan.DEPTH,plan.WAYS,"8f8f89","b98a35")
	var y=-plan.DEPTH
	# A plate of the upper deck slid in from the north with three cars on it.
	var p=Vector2(116.4,-55.4)
	var g=Kit.cast(b,p,0.,y)
	var old=P.turn(g,Vector3(0,.95,0),Vector3(.17,0,.02))
	g.box(Vector3(0,0,0),Vector3(12.6,.42,11.4),"8b8a84")
	for k in 4:g.box(Vector3(k*2.9-4.4,.22,1.),Vector3(.12,.02,5.),Kit.PAINT)
	for k in 9:g.solid(Vector3(k*1.5-6.,0,5.7),Vector3(1.6,.44,1.3),"807e77",.7,Vector3(0,k,.1),6)
	g.frame=old
	for k in 6:g.rod(Vector3(k*2.-5.,.5,5.6),Vector3(k*2.1-5.2,.9-.4*(k%2),6.8),.03,C.BAR,1.,4)
	for v in [[-3.,1.2,9],[0.,-.6,4],[3.2,.6,14]]:
		var h=Kit.hard(b,p,0.,y)
		var keep=P.turn(h,Vector3(v[0],1.2-v[1]*.17,v[1]),Vector3(.17,0,0))
		h.frame*=Transform3D(Basis(Vector3.UP,PI*.5+.12*v[0]),Vector3.ZERO)
		C.auto(h,v[2])
		h.frame=keep
	C.mass(b,p,0.,Vector2(6.3,5.3))
	C.heap(b,Vector2(115,-47.6),1.1,"8b8982")
	# Columns with coloured bands, sheared off at street level.
	for i in 4:
		for j in 3:
			var q=Vector2(112.+i*8.,-53.+j*9.6)
			if q.distance_to(p)<8. or not b.open(q,[.4,.4],0.,.05):continue
			g=Kit.cast(b,q,0.,y)
			g.box(Vector3(0,1.1,0),Vector3(.7,2.2,.7),"9a9991")
			g.box(Vector3(0,1.1,0),Vector3(.74,.5,.74),["b98a35","4f7a78","8a4a3a"][j])
			for k in 4:g.rod(Vector3((k%2-.5)*.44,2.2,(k/2-.5)*.44),Vector3((k%2-.5)*.5,2.8+.3*(k%3),(k/2-.5)*.6),.03,C.BAR,1.,4)
			b.wall(q,0.,Vector2(.37,.37))
	# Cars that were left below, in two rows with a lane between.
	for i in 9:
		for v in [[-47.6,0],[-31.4,1]]:
			var q=Vector2(111.+i*2.95,v[0])
			if (v[1]==1 and q.x>114. and q.x<126.5) or C.hash_(q)<.35:continue
			C.parked(b,q,PI*.5*(1 if C.hash_(q)<.7 else -1),-1,.05)
	for i in 10:
		var q=Vector2(110.+i*2.95-.5,-47.6)
		if b.area.inside(q):Kit.cast(b,q,0.,y).box(Vector3(0,.03,0),Vector3(.12,.02,4.6),Kit.PAINT)
	# Water stands in the corner and mirrors the light that still burns.
	Kit.cast(b,Vector2(134,-55),0.,y).solid(Vector3(0,.03,0),Vector3(8.,.02,6.),"3d4c52",1.,Vector3.ZERO,14)
	for v in [[133,-61.4],[112.5,-61.4]]:C.glow(Vector2(v[0],v[1]),0.,y).box(Vector3(0,1.2,.42),Vector3(2.2,.1,.08),"dfe4d6")
	Kit.jersey(b,[Vector2(106.6,-62),Vector2(106.6,-43)],[[4,2.6]])
	Kit.jersey(b,[Vector2(106.6,-30),Vector2(106.6,-27)])
	Kit.tape(b,[Vector2(109,-64),Vector2(116,-64.4),Vector2(123,-64)])
	Kit.palisade(b,[Vector2(128,-26.6),Vector2(141,-26.6)])
	# Height bar over the ramp from the ring.
	var q=Vector2(105.4,-36.5)
	g=Kit.hard(b,q,PI*.5)
	for s in [-1,1]:
		g.rod(Vector3(s*4.3,0,0),Vector3(s*4.3,3.4,0),.1,"b98a35",1.,6)
		b.wall(q+Vector2(0,s*4.3),0.,Vector2(.14,.14))
	g.box(Vector3(0,3.4,0),Vector3(8.8,.4,.2),"b98a35")
	g.box(Vector3(.4,2.7,0),Vector3(3.6,.34,.1),"c9b98a",Vector3(0,0,.16))
	Kit.words(b,Vector2(104.6,-46),0.,"P1",Kit.PAINT,2.)
	stack(b,Vector2(112,-106))
	# Terrace between the deck and the food hall: planters and a dry fountain.
	q=Vector2(118,33)
	if b.open(q,[2.6,2.6],0.,.1):
		g=Kit.cast(b,q)
		P.ring(g,Vector3(0,.3,0),2.4,.3,"a49a88",18)
		g.solid(Vector3(0,.08,0),Vector3(4.6,.1,4.6),"5f777d",1.,Vector3.ZERO,18)
		g.solid(Vector3(0,1.1,0),Vector3(.8,2.,.8),"a49a88",.6,Vector3.ZERO,10)
		g.solid(Vector3(0,2.1,0),Vector3(1.8,.3,1.8),"b3aa98",1.4,Vector3.ZERO,12)
		b.low(q,0.,Vector2(2.3,2.3))
	for v in [[108,2,1.8],[126,30,1.8],[132,-6,1.6]]:Kit.island(b,Vector2(v[0],v[1]),0.,Vector2(v[2],1.),1)

# The upper car deck: three open floors, cars still parked behind the rails.
static func stack(b,p):
	var half=Vector2(20,6.5)
	var g=Kit.cast(b,p)
	g.box(Vector3(0,4.2,-3.4),Vector3(39.6,8.4,6.),"4a4c4c")
	for f in 4:
		var y=f*2.8
		g.box(Vector3(0,y+.1,0),Vector3(40.,.36,13.),"8f8e88")
		if f<3:
			for i in 9:g.box(Vector3((i-4)*4.9,y+1.4,6.2),Vector3(.55,2.6,.55),"9a9991")
		g.box(Vector3(0,y+.65,6.4),Vector3(40.2,.8,.22),["a59c8a","b3aa98"][f%2])
		g.box(Vector3(0,y+.65,6.53),Vector3(40.2,.16,.03),["b98a35","4f7a78","8a4a3a","b98a35"][f])
		for s in [-1,1]:g.box(Vector3(s*20.,y+.65,0),Vector3(.22,.8,13.),"a59c8a")
	for f in 4:
		for i in 12:
			var u=C.hash_(Vector2(f*7.,i))
			if u<.45 or (f==3 and i in [4,5]):continue
			b.own(p)
			var h=Kit.hard(b,p+Vector2(-18.+i*3.2,3. if f else 3.2),PI*.5,f*2.8+.28)
			C.auto(h,int(u*56.))
	# Stair tower with the letter of the deck.
	g=Kit.cast(b,p)
	g.box(Vector3(17.,6.,3.),Vector3(5.4,12.,7.4),"9c5a34")
	g.box(Vector3(17.,12.1,3.),Vector3(5.8,.4,7.8),"c6bca4")
	for k in 3:g.box(Vector3(17.,2.6+k*3.2,6.74),Vector3(1.8,2.,.06),Kit.GLASS[k%3])
	C.plate(b,p+Vector2(17,0),11.,"P2","f0dba4",.02,0.,6.8)
	C.mass(b,p,0.,Vector2(20.1,6.7))

# ---- cart fort -------------------------------------------------------------
static func carts(g,n):
	# Eight trolleys pushed into one another and chained.
	for k in 7:
		var x=k*.42-1.3
		for s in [-1,1]:
			g.rod(Vector3(x-.4,.95,s*.27),Vector3(x+.45,.8,s*.24),.018,STEEL,1.,4)
			g.rod(Vector3(x-.36,.5,s*.24),Vector3(x+.4,.5,s*.2),.018,STEEL,1.,4)
			g.rod(Vector3(x-.4,.12,s*.26),Vector3(x-.4,1.02,s*.27),.018,STEEL,1.,4)
			g.solid(Vector3(x-.36,.08,s*.24),Vector3(.12,.14,.06),"26292a",1.,Vector3.ZERO,6)
		g.box(Vector3(x-.44,1.02,0),Vector3(.05,.05,.56),["a8432f","4f7a78"][n%2])
		g.box(Vector3(x+.43,.65,0),Vector3(.02,.3,.42),"7d8486")
	g.rod(Vector3(-1.8,.6,.32),Vector3(1.7,.68,.32),.035,"5b5048",1.,5)
	# Plates and bags wedged on the outer side.
	if n!=1:g.box(Vector3(-.3,.62,-.4),Vector3(1.9,1.,.06),["7d6a4e","","6f7a7c"][n],Vector3(-.12,0,.05))
	for k in 3:g.solid(Vector3(k*.8-.7,.14,-.55),Vector3(.75,.26,.42),"8a8262",.85,Vector3(0,.2*k,0),7)

static func fort(b):
	var mid=Vector2(-26,62)
	for ring in 2:
		for i in 22:
			var a=(i+.5*ring)*TAU/22.
			# Four ways in: north east, south east, south west, north west.
			if absf(fposmod(a+PI*.25,PI*.5)-PI*.25)>PI*.25-.17:continue
			if ring and i%3==0:continue
			var q=mid+Vector2.from_angle(a)*(11.+ring*1.25)
			if b.area.road_gap(q)<.6:continue
			C.lay(b,"carts %d"%(i%3),func(g):carts(g,i%3),q,-a-PI*.5)
			b.low(q,-a-PI*.5,Vector2(1.6,.5))
	# Inside: a watch platform on trolleys, cots, a fire bin, the count of days.
	var q=mid+Vector2(4.6,-4.6)
	var g=Kit.hard(b,q)
	for v in [[-1.3,-1.3],[1.3,-1.3],[-1.3,1.3],[1.3,1.3]]:g.rod(Vector3(v[0],0,v[1]),Vector3(v[0]*.9,4.6,v[1]*.9),.09,"8a6a4a",1.,6)
	g.box(Vector3(0,3.2,0),Vector3(3.,.16,3.),"8a7452")
	for s in [-1,1]:
		g.box(Vector3(s*1.4,3.8,0),Vector3(.08,.7,2.8),"7d6a4e")
		g.box(Vector3(0,3.8,s*1.4),Vector3(2.8,.7,.08),"6f7a7c")
	g.solid(Vector3(0,5.2,0),Vector3(3.6,1.1,3.6),"8a5a3c",.1,Vector3.ZERO,4)
	P.ladder(g,Vector3(-.6,0,2.1),Vector3(-.6,3.2,1.5),.5,8)
	b.wall(q,0.,Vector2(1.45,1.45))
	for v in [[-5.4,-4.2,.5],[-6.6,-2.,.2],[-6.,2.8,-.2],[4.6,5.2,.8]]:Plots.cot(b,mid+Vector2(v[0],v[1]),v[2],int(absf(v[0])))
	q=mid+Vector2(-1.6,-6.4)
	Kit.hard(b,q).box(Vector3(0,1.,0),Vector3(3.4,1.6,.12),"6d5a44")
	for k in 23:Kit.hard(b,q).box(Vector3(-1.4+(k%12)*.25+.02*(k%3),1.35-.6*(k/12),.08),Vector3(.04,.36,.02),"d6cdb0",Vector3(0,0,.9 if k%6==5 else .04*sin(k*3.)))
	b.low(q,0.,Vector2(1.7,.12))
	# Rows of bays about it, with the few cars nobody moved.
	C.bays(b,Vector2(-26,44.6),PI,8,.4)
	C.bays(b,Vector2(-26,79.6),0.,8,.5)
	C.bays(b,Vector2(-57,56),PI*.5,4,.6)
	C.bays(b,Vector2(24,46),PI,8,.55)
	C.bays(b,Vector2(20,64),0.,6,.6)
	C.bays(b,Vector2(20,70),PI,6,.45)
	C.bays(b,Vector2(62,66),0.,6,.5)
	C.bays(b,Vector2(62,72),PI,6,.4)
	for v in [[-10,54,0],[30,54,PI*.5],[62,58,-PI*.5]]:Kit.arrow(b,Vector2(v[0],v[1]),v[2])
	Kit.words(b,Vector2(26,57),0.,"FREE PARKING",Kit.PAINT,1.6)
	for v in [[-58,72],[-8,72],[34,80],[70,56]]:Plots.strip_light(b,Vector2(v[0],v[1]),PI)
	# Trolley shelters and strays.
	for v in [[12,60],[52,48]]:
		q=Vector2(v[0],v[1])
		if not b.open(q,[2.6,1.1],0.,.1):continue
		g=Kit.hard(b,q)
		for s in [-1,1]:
			g.rod(Vector3(-2.4,.9,s),Vector3(2.4,.9,s),.05,STEEL,1.,5)
			for x in [-2.4,0.,2.4]:g.rod(Vector3(x,0,s),Vector3(x,2.3 if s<0 else .9,s),.05,STEEL,1.,5)
		C.lay(b,"carts 1",func(g2):carts(g2,1),q,0.)
		b.low(q,0.,Vector2(2.5,1.05))
	# The mall's old name board by the main entrance.
	q=Vector2(8.6,84.4)
	if b.open(q,[1.8,.8],0.,.02):
		g=Kit.hard(b,q)
		g.box(Vector3(0,.4,0),Vector3(4.,.8,1.4),"968b78")
		for s in [-1,1]:g.box(Vector3(s*1.5,4.6,0),Vector3(.4,8.4,.5),"9c5a34")
		g.box(Vector3(0,7.8,0),Vector3(4.8,2.,.7),"3a4245")
		var l=C.glow(q)
		for s in [-1,1]:l.box(Vector3(0,7.8+s*.94,.37),Vector3(4.7,.08,.05),AMBER)
		C.plate(b,q,7.8,"MALL",AMBER,.0225,0.,.38)
		for v in [[5.8,"CINEMA",PINK],[4.7,"FOOD COURT",TEAL],[3.6,"GARDEN","9cc46a"]]:
			g=Kit.hard(b,q)
			g.box(Vector3(0,v[0],0),Vector3(2.5,.8,.3),"2a2e30")
			C.plate(b,q,v[0],v[1],v[2],.0062,0.,.17)
		b.wall(q,0.,Vector2(2.,.7))

# ---- loading street --------------------------------------------------------
static func bear(g,k,tint="9a6f45"):
	# Sits with its legs out. k is its height in metres.
	var pale="c4a274"
	g.solid(Vector3(0,.3,0)*k,Vector3(.5,.52,.44)*k,tint,.72,Vector3.ZERO,12)
	g.solid(Vector3(0,.3,.16)*k,Vector3(.34,.36,.16)*k,pale,.8,Vector3.ZERO,10)
	g.solid(Vector3(0,.7,.02)*k,Vector3(.42,.36,.38)*k,tint,.8,Vector3.ZERO,12)
	g.solid(Vector3(0,.65,.2)*k,Vector3(.2,.15,.14)*k,pale,.8,Vector3.ZERO,9)
	g.box(Vector3(0,.69,.275)*k,Vector3(.07,.05,.03)*k,"3a3034")
	for s in [-1,1]:
		g.solid(Vector3(s*.18,.9,0)*k,Vector3(.15,.15,.08)*k,tint,.8,Vector3.ZERO,9)
		g.box(Vector3(s*.09,.76,.185)*k,Vector3(.04,.05,.03)*k,"2a2426")
		g.rod(Vector3(s*.2,.46,.06)*k,Vector3(s*.36,.22,.22)*k,.085*k,tint,.9,9)
		g.rod(Vector3(s*.14,.1,.12)*k,Vector3(s*.24,.1,.5)*k,.1*k,tint,1.05,9)
		g.solid(Vector3(s*.24,.1,.53)*k,Vector3(.2,.2,.05)*k,pale,1.,Vector3.ZERO,9)

static func toys(g,n):
	for i in 6:
		var a=i*2.4+n
		var old=P.turn(g,Vector3(cos(a)*sqrt(i)*.5,.02,sin(a)*sqrt(i)*.42),Vector3([0.,-1.5,1.4][i%3],a*2.,0))
		if i%3:g.frame*=Transform3D(Basis(),Vector3(0,.12 if i%3==1 else .1,0))
		bear(g,.5,["9a6f45","8a5a3c","b08c62"][(i+n)%3])
		g.frame=old

static func trailer(b,p,yaw,n):
	if not b.open(p,[1.35,6.2],yaw,.05):
		b.missed.append(["trailer",p])
		return
	var g=Kit.hard(b,p,yaw)
	var c=Color(["8d8a7c","68757a","7a4636","a19a88"][n%4])
	g.box(Vector3(0,2.45,0),Vector3(2.5,2.6,12.),c)
	g.box(Vector3(0,3.8,0),Vector3(2.6,.12,12.1),c.darkened(.16))
	g.box(Vector3(0,1.05,0),Vector3(1.1,.3,11.),"33383a")
	for k in 11:
		for s in [-1,1]:g.box(Vector3(s*1.27,2.45,k*1.1-5.5),Vector3(.05,2.4,.12),c.darkened(.08))
	for z in [-4.4,-3.2]:
		for s in [-1,1]:g.rod(Vector3(s*.8,.5,z),Vector3(s*1.2,.5,z),.5,C.RUBBER,1.,12)
	for s in [-1,1]:g.box(Vector3(s*.8,.55,4.2),Vector3(.14,1.1,.14),STEEL)
	g.box(Vector3(0,2.45,6.02),Vector3(2.4,2.5,.05),c.darkened(.1))
	P.flakes(g,Vector3(0,3.87,0),Vector2(2.,10.),9)
	b.wall(p,yaw,Vector2(1.3,6.1))

static func loading(b):
	var p=Vector2(-6,-110)
	C.pile(b,p,0.,Vector2(60,5.2),2,"depot",2,"rrlr")
	for k in 11:
		# Numbers over the doors, lamps that still burn over some of them.
		var q=Vector2(-60.+k*10.8,-104.6)
		C.plate(b,q,4.,str(k+1),CREAM,.012,0.,.12)
		if k%3!=1:C.glow(q).box(Vector3(1.4,4.,.2),Vector3(.8,.2,.3),AMBER if k%2 else "dfe4d6")
		var g=Kit.cast(b,q)
		for s in [-1,1]:g.box(Vector3(s*1.7,.35,.5),Vector3(.4,.7,.5),Kit.YELLOW if s<0 else DARK)
	C.plate(b,p+Vector2(-30,0),5.1,"CENTRAL MALL GOODS IN",CREAM,.0125,0.,5.44)
	# Trailers backed on to the doors, uneven, with walking room between.
	for v in [[-49.2,-97.2,0],[-38.4,-96.6,1],[-16.8,-97.4,2],[-6,-97.,3],[37.2,-97.2,0]]:trailer(b,Vector2(v[0],v[1]),.03*sin(v[0]),v[2])
	# One burst on the apron and gave up its bears.
	var q=Vector2(21,-96)
	var g=Kit.hard(b,q,1.2)
	g.box(Vector3(0,1.5,-3.4),Vector3(2.5,2.5,4.6),"4f7a78",Vector3(0,0,.28))
	g.box(Vector3(.5,1.,2.4),Vector3(2.4,.12,5.4),"5b5f5e",Vector3(0,0,.4))
	for k in 5:g.box(Vector3(-1.2,1.2+.2*sin(k*2.),k*1.1),Vector3(.08,1.4+.6*sin(k*3.),.9),"4f7a78",Vector3(.2*sin(k*4.),0,.5))
	b.wall(C.off(q,1.2,0,-3.4),1.2,Vector2(1.35,2.4))
	b.low(C.off(q,1.2,0,2.),1.2,Vector2(1.2,2.6))
	for i in 40:
		var r=q+Vector2(3.5,4.)+Vector2.from_angle(i*2.4)*(1.2*sqrt(i))
		if b.open(r,[.5,.5],0.,.05,true) and b.area.road_gap(r)>-1.4:C.lay(b,"toys %d"%(i%3),func(g2):toys(g2,i%3),r,i*1.3)
	# The mascot blew off the front roof and sits on the warehouse now.
	var h=Kit.hard(b,Vector2(12,-109.4),-.16,6.2)
	bear(h,8.4)
	h.box(Vector3(0,3.9,1.86),Vector3(2.6,.34,.4),"a8432f",Vector3(.3,0,.06))
	C.plate(b,Vector2(12,-109.4),8.,"SALE","f0dba4",.017,-.16,2.35)
	Kit.chain(b,[Vector2(-72,-104),Vector2(-72,-88)],[[8,6]])
	Kit.jersey(b,[Vector2(66,-104),Vector2(66,-90)],[[7,5]])
	Kit.drain(b,Vector2(-60,-88.6),Vector2(56,-88.6))
	Kit.hatch(b,Vector2(-27.6,-96),0.,Vector2(2.,4.),Kit.YELLOW)
	Kit.hatch(b,Vector2(5,-97),0.,Vector2(2.4,4.),Kit.YELLOW)
	Kit.words(b,Vector2(48,-93),0.,"SOUND HORN",Kit.YELLOW,1.2)
	Kit.booth(b,Vector2(74,-90),0.,5.,.7,"GOODS")
	# Bales of cardboard in the yard behind the galleries.
	for i in 14:
		q=Vector2(-65.+(i%7)*1.5,-20.6 if i<7 else -22.) if i<10 else Vector2(60.+i*1.5,-29.)
		if not b.open(q,[.6,.5],0.,.02):continue
		g=Kit.cast(b,q,.06*sin(i*3.))
		for f in 1+i%2:
			g.box(Vector3(0,.5+f*.98,0),Vector3(1.3,.94,1.05),["9a8058","8a7350","a58b62"][(i+f)%3])
			for s in [-1,1]:g.box(Vector3(s*.35,.5+f*.98,0),Vector3(.04,.96,1.08),"3d4244")
		b.low(q,0.,Vector2(.66,.54))

# ---- garden centre ---------------------------------------------------------
static func gnome(g,n):
	g.solid(Vector3(0,.2,0),Vector3(.34,.4,.3),["5d6d74","6f7f5a","8a6a4a"][n%3],.8,Vector3.ZERO,9)
	g.solid(Vector3(0,.5,.03),Vector3(.24,.22,.22),"b8916e",.9,Vector3.ZERO,8)
	g.solid(Vector3(0,.42,.1),Vector3(.24,.26,.12),"d3cbb8",.5,Vector3(PI,0,0),7)
	g.solid(Vector3(0,.75,0),Vector3(.28,.36,.28),"a8382c",.06,Vector3(.1*sin(n*2.),0,.1*cos(n*3.)),9)
	for s in [-1,1]:
		g.solid(Vector3(s*.08,.04,.08),Vector3(.12,.08,.2),"3a3034",.8,Vector3.ZERO,6)
		g.rod(Vector3(s*.16,.36,.02),Vector3(s*.2,.24,.16),.04,"6d5a48",1.,5)
	# Each has been given something sharp.
	if n%2:g.rod(Vector3(.21,.02,.17),Vector3(.21,.95,.17),.018,"8a6a4a",1.,4)
	if n%2:g.solid(Vector3(.21,1.,.17),Vector3(.09,.2,.03),STEEL,.1,Vector3.ZERO,4)

static func pots(g,n):
	g.box(Vector3(0,.3,0),Vector3(2.4,.08,1.),"8a6a4a")
	for s in [-1,1]:g.box(Vector3(s*1.05,.14,0),Vector3(.08,.28,.9),"6d5940")
	for k in 8:
		var q=Vector3((k%4)*.58-.87,.34,-.24 if k<4 else .24)
		g.solid(q+Vector3(0,.12,0),Vector3(.3,.26,.3),"9a5f3f",1.3,Vector3.ZERO,8)
		if (k*3+n)%7==0:continue
		g.solid(q+Vector3(0,.46,0),Vector3(.44,.5,.44),LEAF[(k+n)%3] if (k+n)%3 else "7d7442",.3,Vector3(.15*sin(k*2.),k,0),6)
		if (k+n)%4==1:g.solid(q+Vector3(.05,.72,.02),Vector3(.16,.12,.16),["a8506a","c99a3a","8f7fb0"][n%3],.7,Vector3.ZERO,6)

# Panes on a steel frame, tall at the back, doors at both ends.
static func glasshouse(b,p,half,n):
	var look=["6f8c92","7f979d","d6dad6","3c8783","dfe8e4","2f7672","gs","#s#l","dllcs#",0]
	Kit.partition(b,p,0.,Vector2(-half.x,half.y),half,[.3,.72],look,3.,1.5,"#")
	Kit.partition(b,p,0.,Vector2(half.x,-half.y),-half,[.5],look,3.,1.4,"w")
	Kit.partition(b,p,0.,-half,Vector2(-half.x,half.y),[.5],look,2.8,1.5,"w")
	Kit.partition(b,p,0.,half,Vector2(half.x,-half.y),[.5],look,2.8,1.5,"w")
	var bays=int(half.x/1.6)
	for i in bays+1:
		var g=Kit.hard(b,p+Vector2((float(i)/bays*2.-1.)*half.x,0))
		g.rod(Vector3(0,2.9,-half.y),Vector3(0,4.5,0),.05,"d6dad6",1.,5)
		if (i+n)%3:g.rod(Vector3(0,4.5,0),Vector3(0,2.9,half.y),.05,"d6dad6",1.,5)
		if (i+n)%4:g.rod(Vector3(0,1.1,half.y),Vector3(0,2.9,half.y),.05,"d6dad6",1.,5)
		if i<bays and (i*3+n)%5:g.box(Vector3(half.x/bays,3.7,-half.y*.5),Vector3(half.x*2./bays-.12,.04,half.y*1.02),Color("7f979d").lightened(.05*(i%3)),Vector3(-atan2(1.6,half.y),0,0))
	Kit.hard(b,p).rod(Vector3(-half.x,4.5,0),Vector3(half.x,4.5,0),.06,"d6dad6",1.,5)
	for i in int(half.x/1.7):
		for s in [-1,1]:
			var q=p+Vector2((i+.5)*3.4-half.x+.2,s*half.y*.52)
			if q.x<p.x+half.x-1.2:put(b,"pots %d"%((i+int(s>0))%5),func(g):pots(g,(i+int(s>0))%5),q,0.,[1.2,.5],Vector2(1.2,.45),.35)

static func garden(b):
	glasshouse(b,Vector2(-135,79),Vector2(9.5,5.5),0)
	glasshouse(b,Vector2(-118,106.5),Vector2(11.5,5.),1)
	# The army: four ranks in two wings, all looking up at the gate, and their
	# general, two and a half metres of concrete, behind them.
	for j in 4:
		for s in [-1,1]:
			var mid=Vector2(-129.,92.6).lerp(Vector2(-126.6,95.4),j/3.)+Vector2(s*3.4,0)+Vector2(-.6,1.)*j*1.1
			for i in 6:
				var q=mid+Vector2((i-2.5)*.8,.12*sin(i*3.+j))
				if C.hash_(q)<.07:continue
				C.lay(b,"gnome %d"%((i+j*3)%6),func(g):gnome(g,(i+j*3)%6),q,PI*.8+.1*sin(i*5.))
			b.low(mid,0.,Vector2(2.3,.22))
	var q=Vector2(-138.6,101.)
	if b.open(q,[1.2,1.2],0.,.05):
		var g=Kit.cast(b,q,PI*.75)
		g.solid(Vector3(0,.3,0),Vector3(3.,.6,3.),"968b78",.95,Vector3.ZERO,12)
		var old=g.frame
		g.frame=old*Transform3D(Basis().scaled(Vector3.ONE*4.6),Vector3(0,.6,0))
		gnome(g,1)
		g.frame=old
		b.wall(q,0.,Vector2(1.3,1.3))
	# Benches of seedlings in rows on the dark beds.
	for i in 9:
		q=Vector2(-105.+(i%3)*4.4,78.+(i/3)*3.6)
		put(b,"pots %d"%(i%5),func(g):pots(g,i%5),q,0.,[1.2,.5],Vector2(1.2,.45),.3)
	for i in 12:
		q=Vector2(-152.+(i%3)*2.4,64.+(i/3)*2.6)
		if b.open(q,[.7,.7],0.,.1):
			b.put(["planter"],q,0.)
	# Gate from the boulevard: two trellis towers and a board.
	q=Vector2(-115.4,63.6)
	for s in [-1,1]:
		var r=q+Vector2(s*4.6,0)
		if not b.open(r,[.5,.5],0.,.02):continue
		P.truss(Kit.hard(b,r),Vector3.ZERO,Vector3(0,4.4,0),.8,5,"8a6a4a",.06)
		var g=Kit.cast(b,r)
		for k in 9:g.solid(Vector3(.4*sin(k*2.),.3+k*.46,.4*cos(k*2.)),Vector3(.7,.5,.6),LEAF[k%3],.4,Vector3(0,k,.2),6)
		b.wall(r,0.,Vector2(.45,.45))
	Kit.hard(b,q).box(Vector3(0,4.2,0),Vector3(9.4,1.,.2),"5b4a38")
	C.plate(b,q,4.2,"GREEN THUMB","c9c08a",.0125,0.,.12)
	for v in [[-100,68,1.6],[-86,76,1.4]]:Kit.island(b,Vector2(v[0],v[1]),0.,Vector2(v[2],1.),1)
	Kit.chain(b,[Vector2(-90,94),Vector2(-90,108)],[[7,5]],false)

# ---- last orders -----------------------------------------------------------
# Nine cars wait round the kitchen, doors shut, in a perfect line. The board
# still shows the first order.
static func orders(b):
	var mid=Vector2(112,77)
	for i in 9:
		var a=-.5+i*.6
		if i==4:continue
		var q=mid+Vector2.from_angle(a)*11.6
		C.parked(b,q,-a-PI*.5,i*5+1,.02)
	for i in 30:
		var a=-.8+i*.19
		for r in [9.9,13.2]:Kit.cast(b,mid+Vector2.from_angle(a)*r,-a-PI*.5).box(Vector3(0,.02,0),Vector3(1.3,.02,.12),Kit.YELLOW)
	# Menu board and speaker post beside the queue.
	var q=Vector2(97.2,86.4)
	if b.open(q,[1.6,.5],0.,.02):
		var g=Kit.hard(b,q,.3)
		g.box(Vector3(0,.3,0),Vector3(3.4,.6,.7),"7d5a44")
		g.box(Vector3(0,1.9,0),Vector3(3.6,2.5,.4),"2a2426")
		var l=C.glow(q,.3)
		for k in 3:
			l.box(Vector3((k-1)*1.14,1.8,.22),Vector3(1.04,1.9,.03),["cfc39c","c9a878","cfc39c"][k])
			for j in 4:l.box(Vector3((k-1)*1.14,1.2+j*.4,.24),Vector3(.7-.1*(j%2),.07,.02),"5d4a38")
		l.box(Vector3(0,3.,.22),Vector3(3.5,.28,.03),RED)
		C.plate(b,q,3.,"ORDER HERE",CREAM,.0036,.3,.25)
		b.wall(q,.3,Vector2(1.8,.35))
	# A slice as large as a car on a pole ten metres up.
	q=Vector2(131.4,92.6)
	if b.open(q,[.8,.8],0.,.02):
		var g=Kit.hard(b,q,-.2)
		g.box(Vector3(0,.4,0),Vector3(1.8,.8,1.8),"968b78")
		g.rod(Vector3(0,.6,0),Vector3(0,6.2,0),.24,"7d8486",.9,9)
		var old=P.turn(g,Vector3(0,7.6,0),Vector3(0,0,-.12))
		g.tri(g.frame*Vector3(-2.4,1.7,.2),g.frame*Vector3(2.4,1.7,.2),g.frame*Vector3(0,-2.2,.2),Color("d0a24a"))
		g.tri(g.frame*Vector3(2.4,1.7,-.2),g.frame*Vector3(-2.4,1.7,-.2),g.frame*Vector3(0,-2.2,-.2),Color("a8773a"))
		g.rod(Vector3(-2.5,1.8,0),Vector3(2.5,1.8,0),.36,"a8773a",1.,9)
		for s in [-1,1]:g.rod(Vector3(s*2.4,1.6,0),Vector3(0,-2.2,0),.16,"b98a4a",1.,7)
		for v in [[-1.,.9],[.9,1.],[0.,-.1],[.3,-1.1]]:g.solid(Vector3(v[0],v[1],.24),Vector3(.7,.08,.7),"a8382c",.9,Vector3(PI*.5,0,0),11)
		g.box(Vector3(0,-3.,0),Vector3(5.6,1.1,.5),"2a2426")
		g.frame=old
		var l=C.glow(q,-.2)
		for s in [-1,1]:l.box(Vector3(.05,4.6+s*.5,.3),Vector3(5.4,.07,.05),RED,Vector3(0,0,-.12))
		C.plate(b,q,4.58,"LAST ORDERS",AMBER,.0118,-.2,.28)
		b.wall(q,0.,Vector2(.9,.9))
	# Tables of the terrace, two rows of bays, and the drive-in's empty screen.
	C.bays(b,Vector2(116,115),0.,7,.5)
	Kit.arrow(b,Vector2(99,77),0.)
	Kit.words(b,Vector2(112,92.6),0.,"DRIVE THRU",Kit.PAINT,1.5)
	q=Vector2(56,120)
	if b.open(q,[5.4,.8],0.,.05):
		var g=Kit.hard(b,q)
		for k in 4:P.truss(g,Vector3(k*3.4-5.1,0,-.8),Vector3(k*3.4-5.1,6.6,-.2),.6,6,STEEL,.045)
		g.box(Vector3(0,4.4,.2),Vector3(11.4,5.2,.2),"b9b5a6")
		for k in 5:g.box(Vector3(k*2.2-4.4,4.4,.32),Vector3(.04,5.2,.02),"8f8c80")
		g.box(Vector3(3.2,5.4,.33),Vector3(1.9,1.6,.03),"3d3a38",Vector3(0,0,.4))
		b.wall(q+Vector2(0,-.5),0.,Vector2(5.6,.5))
	for v in [[72,108,1.6],[150,92,1.4]]:Kit.island(b,Vector2(v[0],v[1]),0.,Vector2(v[2],1.),1)
