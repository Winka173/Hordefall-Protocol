extends RefCounted
# Set pieces of the Quarantine Zone. `b` is the builder in area_build.gd. Local x
# runs right and z towards the camera at a yaw of 0, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Own=preload("res://old/area_depot_kit.gd")
const Depot=preload("res://old/area_depot_parts.gd")
const Kit=preload("res://old/area_fort_kit.gd")
const Fort=preload("res://old/area_fort_parts.gd")
const M=preload("res://old/area_modern.gd")
const Props=preload("res://old/street_props.gd")
const Plots=preload("res://old/area_plots.gd")
# Half the ground each piece needs, for the checks of the plan. One can stand in
# the roomy ones, so furniture may.
const ROOMY=["dome","queue","portals","wash","pit"]
const FOOT={"dome":Vector2(17.6,17.6),"stands":Vector2(8.6,2.6),"queue":Vector2(6.,4.4),"portals":Vector2(5.,1.),"tower":Vector2(1.7,1.7),"trailer":Vector2(3.6,1.6),"furnace":Vector2(4.4,3.2),"wash":Vector2(3.4,4.6),"names":Vector2(5.4,.8),"drop":Vector2(2.4,2.4),"pit":Vector2(7.,4.6),"ward":Vector2(5.2,2.3),"block":Vector2(7.4,3.6),"bowser":Vector2(1.4,3.4),"checkpoint":Vector2(1.4,1.2),"digger":Vector2(2.2,3.6)}
const SKIN=["d6d6ca","cbccc0","dfdfd4"]
const STEEL="8b9092"
const WHITE="c9cbc4"
const BIO="c39a37"
const RED="a34434"
const BOXES=["8c4a33","3f6a78","6a5a45","7a4636","5b6f74","b1833c"]

static func off(p,yaw,x,z):return Own.off(p,yaw,x,z)
static func light(b,p,tint,high=2.6,reach=4.):Own.light(b,"glow",p,0.,[tint,high,reach])

# ---- the dome ------------------------------------------------------------------
# A tent of steel triangles over the middle of a playing field. The skin is gone
# towards the camera, so the wards under it lie open. Four airlocks lead in.
static func dome(b,p,_yaw,r=17.):
	var n=18
	var rows=[[0.,1.],[.34,.94],[.64,.77],[.87,.5],[1.,.0]]
	var at=func(k,i):
		var a=(i+.5*(k%2))*TAU/n
		return Vector3(cos(a)*r*rows[k][1],rows[k][0]*r*.62+.9,sin(a)*r*rows[k][1])
	var doors=[0,4,9,13]
	# Poured floor in rings, stained where the cots stood.
	for j in 5:
		var m=[6,12,18,24,30][j]
		for i in m:
			var a=(i+.5)*TAU/m
			var q=p+Vector2.from_angle(a)*(j+.6)*r*.19
			var h=Own.hash_(q.x,q.y)
			if h<.04:continue
			Own.cast(b,q,-a).box(Vector3(0,.012,0),Vector3(r*.19-.04,.05,(j+.6)*r*.19*TAU/m-.05),Color("a8aaa2" if j%2 else "9b9f99").darkened(h*.14))
	for i in n:
		var a=(i+.5)*TAU/n
		if i in doors:continue
		var q=p+Vector2.from_angle(a)*r*.985
		var g=Own.cast(b,q,-a+PI*.5)
		g.box(Vector3(0,.5,0),Vector3(r*TAU/n-.06,1.,.5),"98988f")
		g.box(Vector3(0,1.02,0),Vector3(r*TAU/n-.02,.1,.6),"adada3")
		b.low(q,-a+PI*.5,Vector2(r*PI/n,.3))
	for k in 4:
		for i in n:
			var top=k==3
			var u=at.call(k,i)
			var v=at.call(k,i+1)
			var w=at.call(k+1,i+(1 if k%2 else 0))
			var mid=(u+v+w)/3.
			var spot=p+Vector2(mid.x,mid.z)*.98
			var g=Own.at(b,p)
			b.own(spot)
			g=b.hard
			g.at(Vector3(p.x,b.area.height(p),p.y))
			g.rod(u,v,.09,STEEL,1.,5)
			# The front ribs are broken off above a man's height.
			var bare=mid.z>r*.12
			if not (bare and k>1 and (i*5+k)%3):
				g.rod(u,w,.075,STEEL,1.,5)
				if not top:g.rod(v,w,.075,STEEL,1.,5)
			g.solid(u,Vector3(.36,.36,.36),"6d7476",.8,Vector3.ZERO,6)
			var h=Own.hash_(i*3.+k,k*7.+i)
			if mid.z>-r*.1 or h<.2:continue
			var c=Color(SKIN[(i+k)%3]).darkened(.03+.1*h)
			var s=b.shells
			s.at(Vector3(p.x,b.area.height(p),p.y))
			Own.quad(s,u,v,w,w,c)
			Own.quad(s,w,v,u,u,c.darkened(.14))
			if not top:
				var x=at.call(k+1,i+1+(1 if k%2 else 0))
				if Own.hash_(i+k*9.,i)>.24:
					Own.quad(s,v,x,w,w,c.darkened(.05))
					Own.quad(s,w,x,v,v,c.darkened(.18))
	# Shreds of skin over the front wall.
	for k in 7:
		var a=PI*.5+(k-3)*.3
		var q=p+Vector2.from_angle(a)*(r+.5)
		if (k+3)%9 in [1,7]:continue
		Own.cast(b,q,-a+PI*.5).solid(Vector3(0,.55,.2),Vector3(2.6,1.1,.5),SKIN[k%3],.5,Vector3(.24,0,.08*sin(k)),7)
	# The airlocks: a short white tunnel through each opening.
	for i in doors:
		var a=(i+.5)*TAU/n
		M.tunnel(b,p+Vector2.from_angle(a)*(r+.6),PI*.5-a,4.6,3.6)
		light(b,p+Vector2.from_angle(a)*(r+2.),"bfe6ff",2.4,3.6)
	cell(b,p)
	# Two rings of cots round the cell, with lanes left open to the doors.
	for ring in [[6.9,13],[11.6,20]]:
		for i in ring[1]:
			var a=(i+.5)*TAU/ring[1]
			if doors.any(func(d):return absf(angle_difference(a,(d+.5)*TAU/n))<1.9/ring[0]):continue
			var q=p+Vector2.from_angle(a)*ring[0]
			if Own.hash_(q.x,q.y)>.16 and b.open(q,[.5,1.],PI*.5-a,.05):Kit.cot(b,q,PI*.5-a,Own.hash_(q.y,q.x))
	for k in 4:light(b,p+Vector2.from_angle(k*PI*.5+.4)*9.,["cfe2ff","cfe2ff","ff6a5a","cfe2ff"][k],4.4,5.)
	b.keep(p,Vector2(r*.5,r*.5))

# The glass cell of the first patient, broken from the inside.
static func cell(b,p):
	var g=Own.at(b,p)
	Own.cast(b,p).solid(Vector3(0,.1,0),Vector3(6.4,.2,6.4),"8f9794",1.,Vector3.ZERO,6)
	for i in 6:
		var a=i*TAU/6.
		var u=Vector3(cos(a),0,sin(a))*2.9
		var v=Vector3(cos(a+TAU/6.),0,sin(a+TAU/6.))*2.9
		g.rod(u,u+Vector3(0,3.1,0),.09,"5f686a",1.,6)
		g.rod(u+Vector3(0,3.1,0),v+Vector3(0,3.1,0),.08,"5f686a",1.,6)
		g.rod(u+Vector3(0,.3,0),v+Vector3(0,.3,0),.08,"5f686a",1.,6)
		var q=p+Vector2(u.x+v.x,u.z+v.z)*.5
		if i in [1,3]:
			for k in 5:g.solid(Vector3(u.x,.24,u.z).lerp(Vector3(v.x,.24,v.z),(k+.5)/5.)*(1.12+.08*k),Vector3(.5,.06,.3),"8fb0b4",.4,Vector3(.1*k,k*1.3,.2),4)
			continue
		var mid=(u+v)*.5
		var old=P.turn(g,mid,Vector3(0,PI*.5-(a+PI/6.),0))
		g.box(Vector3(0,.95,0),Vector3(2.7,1.25,.05),"54777d")
		for k in 4:g.solid(Vector3((k-1.5)*.6,1.8+.2*sin(k*3.),0),Vector3(.55,.7,.05),"54777d",.15,Vector3(0,0,.2*sin(k*2.)),4)
		g.frame=old
		b.low(q,PI*.5-(a+PI/6.),Vector2(1.4,.12))
	# The chair, its straps and the pipes that fed it.
	g.box(Vector3(0,.55,0),Vector3(.8,.16,1.5),"4a5457",Vector3(-.12,0,0))
	g.box(Vector3(0,1.1,-.75),Vector3(.7,1.1,.14),"4a5457",Vector3(-.3,0,0))
	g.box(Vector3(0,.3,0),Vector3(.3,.5,.5),"33393b")
	for s in [-1,1]:
		g.box(Vector3(s*.5,.8,.1),Vector3(.12,.1,.9),"5d676a")
		P.tube(g,[Vector3(s*.3,1.5,-.8),Vector3(s*.9,2.6,-1.2),Vector3(s*1.4,3.1,-2.2)],.05,RED if s>0 else "b9b59f",5)
	P.stain(Own.cast(b,p),Vector3(.3,.22,1.2),Vector2(2.2,1.4),"4a2624")
	b.low(p,0.,Vector2(.5,.8))
	light(b,p+Vector2(0,-1.),"ff5a4a",3.,5.)

# Terraces of the old playing field, three steps of concrete with seats.
static func stands(b,p,yaw,n=1):
	for k in 6:
		var q=off(p,yaw,(k-2.5)*2.8,0)
		var g=Own.cast(b,q,yaw)
		for j in 3:
			g.box(Vector3(0,.35+.35*j,1.5-j*1.5),Vector3(2.76,.7+.7*j,1.5),Kit.CONC[(k+j)%3])
			for i in 3:
				if (i*3+j*5+k*7+n)%8<6:
					Own.at(b,q,yaw).box(Vector3((i-1)*.86,.9+.7*j,1.5-j*1.5),Vector3(.6,.36,.5),["3f6a78","4a7583","37606d"][(i+j)%3])
		g.box(Vector3(0,1.4,-2.4),Vector3(2.76,2.8,.2),Kit.PANEL[k%3])
	b.wall(p,yaw,Vector2(8.4,2.4))

# ---- queues and gates ------------------------------------------------------------
# A maze of crowd fences: four lanes, openings by turns left and right.
static func queue(b,p,yaw,shoes=true):
	for j in 5:
		var z=(j-2)*2.1
		for i in 5:
			if i==(4 if j%2 else 0) or (i*3+j*7+int(p.x))%11==0:continue
			var q=off(p,yaw,(i-2)*2.3,z)
			if not b.open(q,[1.,.1],yaw,.0,true):continue
			Own.lay(b,"crowd",func(g):
				for s in [-1,1]:
					g.rod(Vector3(s*1.05,0,0),Vector3(s*1.05,1.1,0),.035,STEEL,1.,5)
					g.box(Vector3(s*.8,.03,0),Vector3(.08,.05,.7),"6d7476")
				for y in [.2,1.1]:g.rod(Vector3(-1.05,y,0),Vector3(1.05,y,0),.03,STEEL,1.,5)
				for k in 9:g.rod(Vector3((k-4)*.22,.2,0),Vector3((k-4)*.22,1.1,0),.014,STEEL,1.,3),q,yaw+.03*sin(i*4.+j))
			b.low(q,yaw,Vector2(1.08,.1))
		Kit.paint(b,off(p,yaw,-5.4,z+1.05),off(p,yaw,5.4,z+1.05),.1,Kit.YELLOW)
	if shoes:
		for k in 9:
			var q=off(p,yaw,sin(k*2.3)*4.6,cos(k*3.1)*3.8)
			var g=Own.at(b,q,k)
			if k%3==0:P.suitcase(g,Vector3.ZERO,["7a4b3a","4a5a66","8a7a55"][k/3])
			else:P.bag(g,Vector3.ZERO,["8a5236","5b6f74"][k%2])

# A row of scanner arches one walks through, green and red lamps on top.
static func portals(b,p,yaw,n=3,word="SCREENING"):
	for i in n:
		var q=off(p,yaw,(i-(n-1)*.5)*3.1,0)
		var g=Own.at(b,q,yaw)
		for s in [-1,1]:
			g.box(Vector3(s*1.2,1.2,0),Vector3(.3,2.4,.8),WHITE)
			g.box(Vector3(s*1.03,1.2,0),Vector3(.05,2.,.5),"33474a")
			P.hazard(g,Vector3(s*1.2,.4,.42),.3,.7,2)
			b.wall(off(q,yaw,s*1.2,0),yaw,Vector2(.17,.42))
		g.box(Vector3(0,2.5,0),Vector3(2.7,.26,.86),WHITE)
		g.box(Vector3(0,2.72,.1),Vector3(.5,.2,.3),RED if i%2 else "5f9a5a")
		Own.cast(b,q,yaw).box(Vector3(0,.02,.0),Vector3(2.,.04,2.6),"6f7672")
		light(b,off(q,yaw,0,.8),"ff6a5a" if i%2 else "9dffb0",2.2,2.6)
	if word:
		var g=Own.at(b,p,yaw)
		g.box(Vector3(0,3.1,0),Vector3(1.4+word.length()*.38,.8,.12),"2f3a3c")
		for s in [-1,1]:g.rod(Vector3(s*1.55,2.6,0),Vector3(s*1.55,3.1,0),.05,STEEL,1.,5)
		Depot.Country_words(b,p,yaw,Vector3(0,3.1,.08),word,.0092,"e6ddb8")

# Steel legs, a cabin with a parapet, a lamp that has stopped turning.
static func tower(b,p,yaw):
	if not b.open(p,[1.3,1.3],yaw,.05):
		b.missed.append(["tower",p])
		return
	Own.lay(b,"watch",func(g):
		P.truss(g,Vector3.ZERO,Vector3(0,4.4,0),2.3,3,"6d7476",.07)
		g.box(Vector3(0,4.5,0),Vector3(3.,.16,3.),"5b6365")
		for s in [-1,1]:
			g.box(Vector3(s*1.4,5.05,0),Vector3(.1,1.,2.9),"7b8688")
			g.box(Vector3(0,5.05,s*1.4),Vector3(2.9,1.,.1),"7b8688")
			for z in [-1,1]:g.rod(Vector3(s*1.35,5.,z*1.35),Vector3(s*1.35,6.7,z*1.35),.06,"6d7476",1.,5)
		g.solid(Vector3(0,6.95,0),Vector3(3.6,.6,3.6),"5d6b6a",.2,Vector3.ZERO,4)
		P.ladder(g,Vector3(0,.1,1.3),Vector3(0,4.4,1.3),.5,11)
		g.solid(Vector3(1.1,5.9,1.5),Vector3(.6,.4,.6),"d9d0b0",.8,Vector3(1.1,.4,0),9),p,yaw)
	b.wall(p,yaw,Vector2(1.25,1.25))
	Own.light(b,"flood",off(p,yaw,1.,2.),yaw)

# ---- white boxes -----------------------------------------------------------------
# A laboratory on wheels: window band, filters on the roof, a stair at the door.
static func trailer(b,p,yaw,n=0,word=""):
	if not b.open(p,[3.4,1.35],yaw,.05):
		b.missed.append(["trailer",p])
		return
	Own.lay(b,"lab %d"%(n%3),func(g):
		var k=n%3
		g.box(Vector3(0,.45,0),Vector3(6.4,.2,2.3),"3c4244")
		g.box(Vector3(0,1.85,0),Vector3(6.6,2.6,2.6),WHITE)
		g.box(Vector3(0,.8,0),Vector3(6.64,.3,2.64),["3c8783",BIO,RED][k])
		for i in 9:g.box(Vector3((i-4)*.76,2.,1.32),Vector3(.05,2.1,.04),"a9ada6")
		g.box(Vector3(-1.1,2.2,1.33),Vector3(2.8,.8,.05),"33474a")
		for i in 3:g.box(Vector3(-2.+i*.9,2.2,1.37),Vector3(.06,.84,.04),"8b9092")
		g.box(Vector3(2.,1.7,1.34),Vector3(1.,2.1,.07),"7b8688")
		g.box(Vector3(2.,2.2,1.4),Vector3(.4,.5,.03),"33474a")
		for i in 3:g.box(Vector3(2.,.14+i*.2,2.3-i*.26),Vector3(1.2,.08,.3),"6f7672")
		for x in [-1.9,.4]:
			g.box(Vector3(x,3.4,-.2),Vector3(1.4,.5,1.3),"a9ada6")
			g.solid(Vector3(x,3.7,-.2),Vector3(.9,.12,.9),"3c4244",1.,Vector3.ZERO,10)
		P.tube(g,[Vector3(2.2,3.2,-.6),Vector3(2.2,4.2,-.6),Vector3(2.9,4.5,-.6)],.16,STEEL,7)
		for s in [-1,1]:P.wheel(g,Vector3(-2.2,.36,s*1.05),.36,.24)
		P.trefoil(g,Vector3(.85,2.1,1.36),.42)
		P.grime(g,Vector3(-3.2,3.1,1.35),Vector3(3.2,3.1,1.35),1.1,9),p,yaw)
	b.wall(p,yaw,Vector2(3.35,1.35))
	b.low(off(p,yaw,2.,2.),yaw,Vector2(.6,.5))
	light(b,off(p,yaw,2.,2.4),"cfe2ff",2.4,3.2)
	if word:Depot.Country_words(b,p,yaw,Vector3(-1.2,2.86,1.36),word,.008,"2f3a3c")

# A ward tent, its number on the roof in the colour of the lane.
static func ward(b,p,yaw,no=1,tint=0):
	var c=["c3c6bd","b9bdae","c8c4b2"][tint%3]
	Kit.marquee(b,p,yaw,Vector2(4.6,2.),c,false)
	var g=Own.cast(b,off(p,yaw,0,1.),yaw)
	var band=["5f9a5a",BIO,RED][tint%3]
	g.box(Vector3(-3.4,2.62,.02),Vector3(1.3,.05,1.9),band,Vector3(atan2(1.1,2.),0,0))
	Kit.paint(b,off(p,yaw,-4.8,3.1),off(p,yaw,4.8,3.1),.2,band)
	var label=Label3D.new()
	b.arena.add_child(label)
	label.font=M.FONT
	label.font_size=90
	label.pixel_size=.013
	label.modulate=Color("39403f")
	label.text="%d"%no
	label.shaded=true
	var q=off(p,yaw,1.6,1.1)
	label.position=Vector3(q.x,2.66,q.y)
	label.rotation=Vector3(-PI*.5+atan2(1.1,2.),yaw,0)
	if no%2:light(b,off(p,yaw,4.9,.0),["9dffb0","ffd59a","ff6a5a"][tint%3],1.8,3.4)

# ---- walls of boxes ----------------------------------------------------------------
# Containers end to end. Two high where they stand at the back of the picture.
static func boxes(b,points,gaps=[]):
	for v in M.along(points,6.3):
		var p=v[0]
		if M.gap(v[2],v[3],gaps) or b.area.road_gap(p)<2.2 or not b.open(p,[2.9,1.2],v[1],.0):continue
		var n=int(absf(p.x*3.+p.y*5.))
		var yaw=v[1]+.02*sin(n)
		Own.lay(b,"box %d"%(n%6),func(g):Props.container(g,BOXES[n%6],Vector3.ZERO,0.),p,yaw)
		if n%4!=1 and b.area.road_gap(p-Vector2(0,7.))>.5:
			Own.lay(b,"box %d"%((n+2)%6),func(g):Props.container(g,BOXES[(n+2)%6],Vector3.ZERO,0.),off(p,yaw,.3*sin(n*2.),0),yaw+.03,"hard",2.6)
		b.wall(p,yaw,Vector2(3.1,1.25))
		if n%5==2:Own.cast(b,off(p,yaw,0,1.34),yaw).box(Vector3(0,1.4,0),Vector3(2.4,1.1,.04),BIO)

# A block of flats closed for good: boards on the windows, a red cross and a date.
static func block(b,p,yaw,sign="",floors=2):
	Kit.tall(b,p,yaw,Vector2(7.2,3.2),floors,sign)
	var g=Own.at(b,p,yaw)
	for s in [-1,1]:
		for t in [-1,1]:g.box(Vector3(s*4.4,1.5,3.36),Vector3(2.6,.26,.04),RED,Vector3(0,0,t*.72))
	for k in 5:g.box(Vector3(0,.5+k*.5,3.42),Vector3(2.3,.18,.07),"7a6447",Vector3(0,0,.07*sin(k*4.)))

# Forty names a panel. Candles burn along the foot of it.
static func names(b,p,yaw):
	for k in 4:
		var q=off(p,yaw,(k-1.5)*2.5,0)
		var g=Own.cast(b,q,yaw)
		g.box(Vector3(0,1.2,0),Vector3(2.4,2.1,.1),"7a6b52")
		for s in [-1,1]:g.box(Vector3(s*1.16,1.2,0),Vector3(.12,2.4,.14),"5f5340")
		var m=Own.at(b,q,yaw)
		for i in 6:
			for j in 4:
				var h=Own.hash_(i+q.x,j+q.y)
				if h<.14:continue
				m.box(Vector3((i-2.5)*.37,.55+j*.46,.07),Vector3(.27,.34,.02),["d6d1c0","c7c0a8","b8c2c2","d9c79a"][int(h*17.)%4],Vector3(0,0,(h-.5)*.4))
				if h>.7:m.box(Vector3((i-2.5)*.37,.6+j*.46,.085),Vector3(.14,.15,.01),"6b5a4a")
		for i in 7:
			var x=(i-3)*.33
			m.rod(Vector3(x,0,.5+.16*sin(i*3.+k)),Vector3(x,.12+.1*absf(sin(i*2.)),.5+.16*sin(i*3.+k)),.05,"d9d0b0",1.,6)
		if k%2:P.bag(m,Vector3(.6,0,.8),"8a5236",.4)
	b.low(p,yaw,Vector2(5.1,.2))
	light(b,off(p,yaw,-2.6,.9),"ffb765",.6,3.)
	light(b,off(p,yaw,2.6,.9),"ffb765",.6,3.)

# ---- fire and water -----------------------------------------------------------------
# An incinerator: brick box, iron door with fire behind it, a tall stack, a belt.
static func furnace(b,p,yaw):
	var g=Own.shed(b,p,yaw)
	g.box(Vector3(-.6,1.4,-.4),Vector3(5.6,2.8,3.6),"74503f")
	g.box(Vector3(-.6,2.9,-.4),Vector3(5.9,.26,3.9),"5f5a52")
	for k in 4:g.box(Vector3(-3.+k*1.6,1.4,1.44),Vector3(.3,2.8,.2),"644436")
	var m=Own.at(b,p,yaw)
	m.box(Vector3(-.6,1.1,1.44),Vector3(1.9,1.6,.16),"2b2725")
	for s in [-1,1]:m.box(Vector3(-.6+s*1.5,1.1,1.8),Vector3(.1,1.5,.9),"3f3a37",Vector3(0,s*.4,0))
	for k in 5:m.solid(Vector3(-1.2+k*.3,.62+.12*sin(k*2.),1.5),Vector3(.3,.4+.2*(k%2),.2),["e2683c","f0a04a"][k%2],.2,Vector3.ZERO,5)
	m.rod(Vector3(2.4,0,-1.),Vector3(2.4,8.6,-1.),.62,"6a5a50",.7,12)
	for y in [2.,4.6,7.2]:m.rod(Vector3(2.4,y,-1.),Vector3(2.4,y+.2,-1.),.66-.02*y,"4a3f39",1.,12)
	m.rod(Vector3(1.,2.4,-1.),Vector3(2.4,3.2,-1.),.4,"5a4c44",1.,9)
	# Belt with what was still to be burnt.
	m.box(Vector3(-.6,.62,3.3),Vector3(1.2,.16,3.2),"3a3c3b",Vector3(.06,0,0))
	for z in [2.2,3.4,4.6]:m.box(Vector3(-.6,.3,z),Vector3(1.1,.6,.1),"5d6466")
	for k in 2:Plots.lay(b,"shroud %d"%k,func(q):Plots.corpse(q,k),off(p,yaw,-.6,2.8+k*1.6),yaw+PI*(k%2))
	b.wall(off(p,yaw,-.6,-.4),yaw,Vector2(2.9,1.9))
	b.wall(off(p,yaw,2.4,-1.),yaw,Vector2(.7,.7))
	b.low(off(p,yaw,-.6,3.3),yaw,Vector2(.65,1.6))
	Own.light(b,"embers",off(p,yaw,-.6,1.7),yaw)
	light(b,off(p,yaw,-.6,2.),"ff8a4a",1.2,4.4)

# Trench of the dead with lime over it, a ladder and the rows never closed.
static func pit(b,p,yaw):
	Plots.shroud(b,off(p,yaw,-.6,0),yaw,2,6,Vector2(1.6,2.8))
	for k in 14:
		var q=off(p,yaw,sin(k*2.4)*5.6,cos(k*1.7)*3.2)
		Own.earth(b,q,k).solid(Vector3(0,.03,0),Vector3(1.6,.07,1.1),"cfccc0" if k%3 else "b7b3a4",.5,Vector3.ZERO,7)
	for s in [-1,1]:
		for k in 6:
			var q=off(p,yaw,(k-2.5)*2.4,s*4.9)
			if b.area.road_gap(q)<.8 or not b.open(q,[1.,.6],yaw,.0,true):continue
			Own.earth(b,q,yaw).solid(Vector3(0,.22,0),Vector3(2.7,.8+.2*sin(k*2.),1.5),["6f5a43","78634a"][k%2],.5,Vector3(0,k*.3,0),8)
			if k!=2:b.low(q,yaw,Vector2(1.1,.5))

# Drive-through frame that rains on lorries. It still drips.
static func wash(b,p,yaw):
	for k in 3:
		var q=off(p,yaw,0,(k-1)*3.4)
		var g=Own.at(b,q,yaw)
		for s in [-1,1]:
			g.box(Vector3(s*2.7,1.9,0),Vector3(.24,3.8,.24),BIO if k==1 else STEEL)
			g.box(Vector3(s*2.7,.2,0),Vector3(.7,.4,.7),"77756b")
			for y in [.7,1.5,2.3]:g.rod(Vector3(s*2.6,y,0),Vector3(s*2.25,y,0),.05,"33393b",.5,5)
			b.wall(off(q,yaw,s*2.7,0),yaw,Vector2(.36,.36))
		g.box(Vector3(0,3.8,0),Vector3(5.7,.24,.3),STEEL)
		for x in 5:g.rod(Vector3((x-2)*1.,3.7,0),Vector3((x-2)*1.,3.4,0),.05,"33393b",.5,5)
	for s in [-1,1]:Own.at(b,p,yaw).rod(Vector3(s*2.7,3.5,-3.4),Vector3(s*2.7,3.5,3.4),.09,"3f6a78",1.,7)
	M.drain(b,off(p,yaw,-2.2,0),off(p,yaw,2.2,0))
	b.put(["puddle","4a5450",1.3],off(p,yaw,.8,2.),yaw)
	b.put(["puddle","4a5450",1.3],off(p,yaw,-1.,-2.),yaw)
	b.keep(p,Vector2(3.,4.6),yaw)

# A tank lorry with chlorine, a hose down its side.
static func bowser(b,p,yaw):
	if not b.open(p,[1.3,3.2],yaw,.05):
		b.missed.append(["bowser",p])
		return
	Own.lay(b,"bowser",func(g):
		g.box(Vector3(0,.8,0),Vector3(2.1,.3,6.4),"33393b")
		g.box(Vector3(0,1.6,2.5),Vector3(2.3,1.7,1.5),WHITE)
		g.box(Vector3(0,1.95,3.27),Vector3(2.,.8,.05),"26333a")
		var old=P.turn(g,Vector3(0,1.9,-.9),Vector3(PI*.5,0,0))
		g.solid(Vector3.ZERO,Vector3(2.3,4.4,2.),WHITE,1.,Vector3.ZERO,12)
		for y in [-1.6,0.,1.6]:g.solid(Vector3(0,y,0),Vector3(2.36,.14,2.06),"5f9a8e",1.,Vector3.ZERO,12)
		g.frame=old
		for z in [2.4,-.9,-2.2]:
			for s in [-1,1]:P.wheel(g,Vector3(s*.95,.48,z),.48,.32)
		P.tube(g,[Vector3(1.2,1.2,-2.4),Vector3(1.6,.2,-1.6),Vector3(1.9,.08,.4),Vector3(2.4,.08,1.6)],.07,"5f9a8e",6),p,yaw)
	b.wall(p,yaw,Vector2(1.2,3.25))

# ---- the park ------------------------------------------------------------------------
# A crate from the sky, half opened, its chute spread over the grass.
static func drop(b,p,yaw,n=0):
	var c=["c8652f","d6d1c0"]
	var q=off(p,yaw,3.4,-2.2)
	for k in 10:
		var a=k*TAU/10.
		var g=Own.earth(b,q+Vector2.from_angle(a)*1.9,-a)
		g.solid(Vector3(0,.09+.05*sin(k*3.+n),0),Vector3(3.4,.18,1.5),c[k%2],.3,Vector3(.06*sin(k),0,.07),6)
	var m=Own.at(b,p,yaw)
	for k in 5:m.rod(Vector3(.8,1.2,-.4),Vector3(2.4+k*.3,.2,-3.2+k*.6),.018,"3a3836",1.,3)
	m.box(Vector3(0,.12,0),Vector3(2.4,.24,2.),"6d5940")
	m.box(Vector3(0,.8,0),Vector3(2.1,1.2,1.7),"77715c")
	for x in [-.7,0.,.7]:m.box(Vector3(x,.82,0),Vector3(.12,1.26,1.76),"5d4836")
	m.box(Vector3(.2,1.5,1.1),Vector3(2.1,.1,1.6),"6d5940",Vector3(.9,0,0))
	for v in [Vector3(1.,.12,.32),Vector3(.32,.12,1.)]:m.box(Vector3(0,1.42,0),v,RED)
	b.low(p,yaw,Vector2(1.2,1.))

# ---- small ------------------------------------------------------------------------------
static func checkpoint(b,p,yaw,word="ZONE A"):M.booth(b,p,yaw,4.4,.9,word)
static func post(b,p,yaw):Fort.post(b,p,yaw)
static func mast(b,p,yaw):Depot.mast(b,p,yaw)

# The bulldozer that went at the wall from inside.
static func digger(b,p,yaw):
	if not b.open(p,[1.7,2.8],yaw,.05):
		b.missed.append(["digger",p])
		return
	var g=Own.at(b,p,yaw)
	for s in [-1,1]:
		g.solid(Vector3(s*1.15,.55,-.3),Vector3(.7,1.1,4.),"2b2c2a",.9,Vector3.ZERO,8)
		for k in 5:g.rod(Vector3(s*1.2,.5,-1.7+k*.7),Vector3(s*1.54,.5,-1.7+k*.7),.24,"6d5a2e",1.,8)
	g.box(Vector3(0,1.3,.2),Vector3(1.8,1.1,2.8),"b98f35")
	g.box(Vector3(0,2.2,-.9),Vector3(1.7,1.4,1.3),"33474a")
	g.box(Vector3(0,2.95,-.9),Vector3(1.95,.14,1.6),"9c7a30")
	g.rod(Vector3(.5,1.8,1.1),Vector3(.5,2.7,1.1),.09,"3a3836",1.,6)
	g.box(Vector3(0,.85,2.6),Vector3(3.7,1.5,.2),"8a8474",Vector3(-.16,0,0))
	for s in [-1,1]:g.rod(Vector3(s*1.2,.6,.6),Vector3(s*1.3,.7,2.5),.1,"6d5a2e",1.,6)
	P.grime(g,Vector3(-1.7,1.5,2.74),Vector3(1.7,1.5,2.74),.9,7)
	b.wall(p,yaw,Vector2(1.6,2.7))
