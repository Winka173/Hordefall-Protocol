extends RefCounted
# Set pieces of the Weapons Depot. `b` is the builder in area_build.gd. Local x
# runs right and z towards the camera when the yaw is 0, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Parts=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Fort=preload("res://old/area_fort_parts.gd")
const Kit=preload("res://old/area_fort_kit.gd")
const M=preload("res://old/area_modern.gd")
const Own=preload("res://old/area_depot_kit.gd")
# Half the ground each piece needs, for the checks of the plan.
# One can stand in these, so furniture may.
const ROOMY=["barrel","vault","stand","crater","hall"]
const FOOT={"igloo":Vector2(6.,6.8),"vault":Vector2(6.4,7.),"barrel":Vector2(14.,7.),"stand":Vector2(8.6,7.),"needle":Vector2(3.4,3.4),"crater":Vector2(13.,13.),"gantry":Vector2(3.,8.6),"bunker":Vector2(4.2,2.6),"barrack":Vector2(8.,3.4),"post":Vector2(1.7,1.7),"mast":Vector2(.5,.5),"pans":Vector2(5.,2.4),"magazine":Vector2(3.4,3.6),"pumphouse":Vector2(3.,2.4),"washrack":Vector2(4.,3.)}
const DRAB="5f6248"
const OLIVE=["5d6345","666b4b","555a3f"]
const BAND="c2a03c"

# ---- ordnance ----------------------------------------------------------------
# One bomb along x, tail to the left.
static func bomb(g,p,l=2.2,r=.23,tint="5d6345",band=BAND):
	g.rod(p+Vector3(-.3*l,0,0),p+Vector3(.24*l,0,0),r,tint,1.,10)
	g.rod(p+Vector3(.24*l,0,0),p+Vector3(.5*l,0,0),r,tint,.2,10)
	g.rod(p+Vector3(-.3*l,0,0),p+Vector3(-.5*l,0,0),r,tint,.45,10)
	g.rod(p+Vector3(.22*l,0,0),p+Vector3(.26*l,0,0),r*1.03,band,1.,10)
	g.rod(p+Vector3(.5*l,0,0),p+Vector3(.53*l,0,0),r*.24,"8a8678",.7,6)
	for k in 4:
		var a=k*PI*.5+PI*.25
		g.box(p+Vector3(-.45*l,sin(a)*r*.9,cos(a)*r*.9),Vector3(.16*l,.03,r*1.1),Color(tint).darkened(.15),Vector3(-a,0,0))

static func missile(g,p,l=3.8,r=.17,tint="b4b1a3"):
	g.rod(p+Vector3(-.5*l,0,0),p+Vector3(.34*l,0,0),r,tint,1.,9)
	g.rod(p+Vector3(.34*l,0,0),p+Vector3(.5*l,0,0),r,"a34434",.1,9)
	g.rod(p+Vector3(-.1*l,0,0),p+Vector3(-.04*l,0,0),r*1.04,"6b3a30",1.,9)
	g.rod(p+Vector3(.2*l,0,0),p+Vector3(.23*l,0,0),r*1.04,BAND,1.,9)
	for x in [-.46*l,.05*l]:
		for k in 4:
			var a=k*PI*.5+PI*.25
			g.box(p+Vector3(x,sin(a)*r*1.7,cos(a)*r*1.7),Vector3(.09*l,.025,r*1.6),"8d8b80",Vector3(-a,0,0))

static func draw(g,kind,n):
	match kind:
		"bombs":
			for x in [-.6,.6]:
				g.box(Vector3(x,.09,0),Vector3(.14,.18,1.8),"7a6447")
				g.box(Vector3(x,.66,0),Vector3(.12,.12,1.6),"6d5940")
			for k in 3:bomb(g,Vector3(0,.4,(k-1)*.56),2.2,.23,OLIVE[k])
			for k in 2 if n%3 else 1:bomb(g,Vector3(0,.95,(k-.5)*.56),2.2,.23,OLIVE[(k+n)%3])
			for x in [-.6,.6]:g.rod(Vector3(x,.7,-.86),Vector3(x,.7,.86),.02,"33302e",1.,4)
		"missiles":
			g.box(Vector3(0,.42,0),Vector3(3.,.12,1.1),YEL)
			for x in [-1.,1.]:
				for s in [-1,1]:g.solid(Vector3(x,.24,s*.6),Vector3(.48,.14,.48),"26272a",1.,Vector3(PI*.5,0,0),10)
				g.box(Vector3(x,.6,0),Vector3(.12,.3,1.1),"4b4f45")
			g.rod(Vector3(1.5,.4,0),Vector3(2.5,.5,.1),.04,YEL,1.,5)
			for k in 2:missile(g,Vector3(0,.92,(k-.5)*.56))
			if n%2:missile(g,Vector3(-.1,1.32,0))
		"cradle":
			for x in [-1.1,1.1]:
				g.box(Vector3(x,.3,0),Vector3(.24,.6,1.3),"6d5940")
				g.box(Vector3(x,.05,0),Vector3(.4,.1,1.7),"5d4836")
			bomb(g,Vector3(0,.98,0),4.4,.46,OLIVE[n%3])
			g.box(Vector3(.1,1.45,0),Vector3(.3,.1,.16),"33302e")
		"mines":
			for k in 7:
				var a=k*TAU/6.
				var q=Vector3.ZERO if k==6 else Vector3(cos(a),0,sin(a))*.62
				for j in 2+(k*5+n)%3:g.solid(q+Vector3(0,.12+j*.22,0),Vector3(.56,.19,.56),OLIVE[(k+j)%3],.92,Vector3.ZERO,10)
		"tubes":
			# Launch containers, nine to a stack, one lid open.
			for i in 3:
				for j in 3:
					if i+j*3==8 and n%2:continue
					g.rod(Vector3(-1.7,.3+j*.46,(i-1)*.5),Vector3(1.7,.3+j*.46,(i-1)*.5),.21,OLIVE[(i+j)%3],1.,8)
					g.rod(Vector3(1.7,.3+j*.46,(i-1)*.5),Vector3(1.75,.3+j*.46,(i-1)*.5),.23,"33302e",1.,8)
			for x in [-1.1,1.1]:g.box(Vector3(x,.75,0),Vector3(.1,1.45,1.66),"6d5940")
		"cases":
			for i in 3:
				for j in 2:
					if j and (i+n)%3==0:continue
					g.box(Vector3((i-1)*.92,.28+j*.5,.05*sin(i*3.+j+n)),Vector3(.86,.46,1.1),OLIVE[(i+j+n)%3],Vector3(0,.05*sin(n+i*2.),0))
					g.box(Vector3((i-1)*.92,.28+j*.5,.57),Vector3(.5,.12,.02),"c2b98f")
			if n%2:
				g.box(Vector3(1.5,.24,.3),Vector3(.8,.4,1.05),"77654a",Vector3(0,.5,0))
				for k in 4:g.rod(Vector3(1.28+k*.15,.46,-.1),Vector3(1.4+k*.15,.46,.7),.06,"b59b4a",.6,6)
const YEL="b98f35"
const SIZE={"bombs":Vector2(1.2,.95),"missiles":Vector2(2.,.75),"cradle":Vector2(2.3,.85),"mines":Vector2(.95,.95),"tubes":Vector2(1.8,.85),"cases":Vector2(1.45,.65)}

static func arm(b,kind,p,yaw,margin=.12):
	var s=SIZE[kind]
	if b.area.road_gap(p)<s.y+.3 or not b.open(p,[s.x,s.y],yaw,margin):
		b.missed.append([kind,p.round()])
		return false
	var n=int(absf(p.x*1.7+p.y))%4
	Own.lay(b,"%s %d"%[kind,n],func(g):draw(g,kind,n),p,yaw)
	b.low(p,yaw,s)
	return true

# ---- magazines -----------------------------------------------------------------
# An earth-covered magazine: turf over a concrete vault, blast doors in front.
static func igloo(b,p,yaw,no=1):
	if not b.open(p,[5.,5.6],yaw,.0):b.missed.append(["igloo",p])
	var n=int(absf(p.x+p.y*2.))
	Own.mound(Own.cast(b,p,yaw),6.4,[[-7.4,.0,.5],[-6.2,.5,.82],[-4.2,.93,.98],[-1.5,1.,1.],[1.5,1.,1.],[3.9,.98,.97]],3.5,n)
	front(b,p,yaw,3.9,no,true)
	var g=Own.earth(b,p,yaw)
	for k in 26:
		var x=sin(n+k*2.4)*(3.+k%4)
		P.grass(g,Vector3(x,3.45-.105*pow(absf(x),1.85),cos(k*1.9+n)*4.6-1.5),1.35,(k+n)%3>0)
	if n%2:g.solid(Vector3(-3.4,1.7,-2.),Vector3(1.6,1.2,1.5),"5f6a3c",.6,Vector3(.1,n,0),7)
	var m=Own.at(b,p,yaw)
	for z in [-3.2,1.2]:
		m.rod(Vector3(0,3.3,z),Vector3(0,4.1,z),.2,"8b8d84",1.,8)
		m.solid(Vector3(0,4.2,z),Vector3(.7,.2,.7),"5f625c",.3,Vector3.ZERO,10)
	b.wall(Own.off(p,yaw,0,-1.),yaw,Vector2(5.4,5.2))

# Headwall with wings, a number, sliding doors on a rail, and the loading apron.
static func front(b,p,yaw,z,no,shut):
	var g=Own.cast(b,p,yaw)
	for s in [-1,1]:
		g.box(Vector3(s*3.35,1.9,z),Vector3(3.5,3.8,.5),Own.CONC[0])
		g.box(Vector3(s*5.6,1.15,z+.9),Vector3(.4,2.3,2.8),Own.CONC[1],Vector3(0,s*.42,0))
		g.box(Vector3(s*5.6,2.36,z+.9),Vector3(.5,.12,2.9),Own.CONC[2],Vector3(0,s*.42,0))
		Own.wall(b,p,yaw,s*5.6,z+.9,.35,1.3)
	g.box(Vector3(0,3.3,z),Vector3(3.3,1.,.5),Own.CONC[0])
	g.box(Vector3(0,3.86,z+.05),Vector3(10.4,.16,.8),Own.CONC[2])
	for i in 4:
		for j in 2:
			if (i*3+j+no)%7:g.box(Vector3((i-1.5)*1.9,.02,z+1.5+j*1.9),Vector3(1.86,.07,1.86),Color(Own.CONC[(i+j)%3]).darkened(.12))
	P.grime(g,Vector3(-4.8,3.7,z+.27),Vector3(4.8,3.7,z+.27),1.6,11,"6a675e")
	var m=Own.at(b,p,yaw)
	m.box(Vector3(0,2.86,z+.42),Vector3(6.6,.16,.14),"4b4f4c")
	for s in [-1,1]:
		var x=s*(.82 if shut else 2.5)
		m.box(Vector3(x,1.42,z+.4),Vector3(1.6,2.74,.14),DRAB)
		for y in [.3,1.42,2.5]:m.box(Vector3(x,y,z+.5),Vector3(1.6,.12,.06),"474b39")
		m.box(Vector3(x-s*.5,1.42,z+.5),Vector3(.1,2.7,.06),"474b39")
		m.box(Vector3(x,2.86,z+.5),Vector3(.3,.24,.1),"2f3230")
	P.hazard(m,Vector3(0,3.3,z+.27),3.1,.3,9)
	Country_words(b,p,yaw,Vector3(-3.4,2.5,z+.28),str(no))

static func Country_words(b,p,yaw,q,text,size=.021,tint="d8d2bd"):
	Own.Country.words(b,text,Vector3(p.x,b.area.height(p),p.y)+Basis(Vector3.UP,yaw)*q,yaw,size,tint)

# One of them stands open: the crown of the vault is off and one walks in between
# the racks. The side towards the camera is worn down.
static func vault(b,p,yaw,no=3,what="bombs"):
	var hx=3.7
	Own.floor_(b,Own.off(p,yaw,0,-1.2),yaw,Vector2(hx,5.2),"8b897f",YEL)
	for v in [[-hx-1.2,-1.2,PI*.5,11.],[hx+1.2,-1.2,PI*.5,11.],[0,-7.4,0.,8.6]]:
		var out=(Vector2(v[0],0.) if v[2] else Vector2(0,-1)).rotated(-yaw).normalized()
		var tall=lerpf(3.1,1.15,smoothstep(-.2,.6,out.y))
		var c=Own.off(p,yaw,v[0],v[1])
		var spin=yaw+v[2]
		var way=Vector2.from_angle(-spin)*v[3]*.5
		side(b,c-way,c+way,tall,out)
	# Broken ribs of the vault still reach in from both sides.
	for k in 5:
		var z=-5.8+k*2.2
		for s in [-1,1]:
			var g=Own.cast(b,p,yaw)
			var last=Vector3(s*hx,1.2,z)
			for j in 1+(k*2+no+(1 if s>0 else 0))%3:
				var a=.35+.42*(j+1)
				var q=Vector3(s*hx*cos(a*.9),1.2+2.2*sin(a),z)
				g.rod(last,q,.17,Own.CONC[(k+j)%3],1.,5)
				last=q
			for j in 2:Own.at(b,p,yaw).rod(last,last+Vector3(-s*.4,.1+.2*j,.2*j-.1),.025,P.RUST,1.,4)
	front_open(b,p,yaw,no)
	# What it is named for stands at the back, cases and mines by the door.
	for s in [-1,1]:
		var z=-6.
		for kind in ([what,what] if SIZE[what].x<1.5 else [what])+["cases","mines"]:
			var half=SIZE[kind]
			z+=half.x+.1
			arm(b,kind,Own.off(p,yaw,s*(hx-.12-half.y),z),yaw+PI*.5,-.1)
			z+=half.x+.1
	Own.light(b,"glow",Own.off(p,yaw,0,-2.),yaw,["ffb765",2.6,4.6])
	b.keep(Own.off(p,yaw,0,2.),Vector2(1.6,7.),yaw)

static func front_open(b,p,yaw,no):
	var z=3.9
	var g=Own.cast(b,p,yaw)
	for s in [-1,1]:
		var h=3.4 if s<0 else 2.1
		g.box(Vector3(s*3.35,h*.5,z),Vector3(3.3,h,.5),Own.CONC[0])
		g.box(Vector3(s*3.35-.4*s,h+.2,z),Vector3(1.5,.5,.44),Own.CONC[1],Vector3(0,0,.2*s))
		for k in 3:Own.at(b,p,yaw).rod(Vector3(s*(2.2+k*.7),h,z),Vector3(s*(2.+k*.7),h+.6,z+.2),.025,P.RUST,1.,4)
		Own.wall(b,p,yaw,s*3.35,z,1.65,.3)
	var m=Own.at(b,Own.off(p,yaw,4.6,z+2.2),yaw+.5)
	m.box(Vector3(0,.12,0),Vector3(1.6,.14,2.7),DRAB,Vector3(.05,0,.06))
	for y in [-1.,0.,1.]:m.box(Vector3(0,.22,y),Vector3(1.6,.06,.12),"474b39",Vector3(.05,0,.06))
	Country_words(b,p,yaw,Vector3(-3.4,2.3,z+.28),str(no))
	for k in 6:g.solid(Vector3(sin(k*2.)*3.,.12,z+1.6+k*.5),Vector3(.6,.3,.5),Own.CONC[k%3],.5,Vector3(0,k,0),6)

# Retaining wall inside, turf outside.
static func side(b,a,c,tall,out):
	var way=a.direction_to(c)
	var n=roundi(a.distance_to(c)/2.2)
	var x=a.distance_to(c)/n*.5+.02
	for k in n:
		var q=a+way*(k+.5)*a.distance_to(c)/n
		var yaw=atan2(out.x,out.y)
		var h=tall*(.92+.1*sin(k*2.+a.x))
		var g=Own.cast(b,q,yaw)
		var turf=Own.earth(b,q,yaw)
		var t=Color(Own.TURF[(k+int(absf(a.x)))%4])
		Own.quad(g,Vector3(-x,h,-1.),Vector3(x,h,-1.),Vector3(x,h*.96,.3),Vector3(-x,h*.96,.3),t.lightened(.06))
		Own.quad(g,Vector3(-x,h*.96,.3),Vector3(x,h*.96,.3),Vector3(x,-.05,2.3),Vector3(-x,-.05,2.3),t)
		for s in [-1,1]:
			var e=[Vector3(s*x,h*.96,.3),Vector3(s*x,-.05,.3),Vector3(s*x,-.05,2.3)]
			g.tri(g.frame*e[0],g.frame*e[1 if s>0 else 2],g.frame*e[2 if s>0 else 1],t.darkened(.15))
		for j in 4:P.grass(turf,Vector3((j-1.5)*x*.6,h*[.95,.3,.7,.1][j],[.2,1.4,.8,2.][j]),1.2,k%2==j)
		Own.cast(b,q,yaw).box(Vector3(0,h*.5,-1.05),Vector3(x*2.,h+.1,.34),Color(Own.CONC[k%3]).darkened(.06))
		b.wall(q,yaw,Vector2(x,1.2))

# ---- warehouses ----------------------------------------------------------------
# Barrel-vaulted store. What lies in it: rows along the walls, a lane between.
static func barrel(b,p,yaw,no=1,what=["bombs","cases"]):
	var half=Vector2(14.,7.)
	Own.steel_hall(b,p,yaw,half,["6e7562","656c5a","4d5347","85837a",YEL],func(_b,_p,_y,_h):
		for s in [-1,1]:
			var x=-12.4
			for i in 9:
				var kind=what[(i+int(s>0))%what.size()]
				var own=SIZE[kind]
				x+=own.y+.25+(1.4 if s>0 and i%2 else .15*absf(sin(i*3.)))
				if x+own.y>12.6:break
				arm(b,kind,Own.off(p,yaw,x,s*6.2-s*own.x),yaw+PI*.5,-.05)
				x+=own.y+.25
		,5.4,[.2,.5,.8],true)
	M.words(b,Own.off(p,yaw,-9.4,8.9),yaw,"STORE %d"%no,YEL,1.5)
	for x in [-7.,7.]:Own.light(b,"glow",Own.off(p,yaw,x,.5),yaw,["ffd493",3.6,5.2])

# Open bomb store: a bank on three sides of a slab.
static func stand(b,p,yaw,what=["bombs","bombs","cradle"],net=true):
	Own.floor_(b,p,yaw,Vector2(6.4,4.8),"7f7d74",YEL)
	Own.bank(b,[Own.off(p,yaw,-7.8,5.2),Own.off(p,yaw,-7.8,-6.4),Own.off(p,yaw,7.8,-6.4),Own.off(p,yaw,7.8,5.2)],[],1.9 if cos(yaw)>-.3 else 1.1,2.3)
	for i in 4:
		for j in 2:arm(b,what[(i+j)%what.size()],Own.off(p,yaw,(i-1.5)*3.,j*4.7-2.5),yaw+PI*.5,-.05)
	if not net:return
	# Camouflage net on four poles, sagging, over the back row.
	var g=Own.at(b,p,yaw)
	for x in [-5.6,-1.9,1.9,5.6]:
		g.rod(Vector3(x,0,-4.6),Vector3(x,3.1,-4.6),.06,"5d4836",1.,5)
		g.rod(Vector3(x,0,-1.2),Vector3(x,2.7,-1.2),.06,"5d4836",1.,5)
	var e=Own.shed(b,p,yaw)
	for i in 8:
		for j in 3:
			if (i*5+j*3+int(p.x))%9==0:continue
			var x=(i-3.5)*1.45
			e.box(Vector3(x,3.05-.14*j-.22*sin(i*1.57+.8),-4.3+j*1.2),Vector3(1.42,.05,1.18),["5f6645","6b6a4a","525a3c"][(i+j)%3],Vector3(.11,0,.12*cos(i*1.57)))

# ---- landmarks -------------------------------------------------------------------
# The missile on the roundabout, the first thing one sees from every road.
static func needle(b,p,yaw):
	var g=Own.cast(b,p,yaw)
	for k in 3:g.solid(Vector3(0,.15+k*.3,0),Vector3(6.2-k*1.3,.3,6.2-k*1.3),Own.CONC[k],1.,Vector3.ZERO,12)
	var m=Own.at(b,p,yaw)
	var old=P.turn(m,Vector3(0,.9,0),Vector3(.05,0,-.07))
	for k in 4:
		var a=k*PI*.5+PI*.25
		var d=Vector3(cos(a),0,sin(a))
		m.rod(d*1.25,d*.5+Vector3(0,1.3,0),.1,"4b4f45",1.,6)
		m.box(d*.95+Vector3(0,1.9,0),Vector3(1.1,1.7,.07),"8f3d2c" if k%2 else "c4bfae",Vector3(0,-a,0))
	m.rod(Vector3(0,.5,0),Vector3(0,1.2,0),.42,"33302e",1.3,14)
	for v in [[1.2,2.6,"c4bfae"],[2.6,3.1,"8f3d2c"],[3.1,5.6,"c4bfae"],[5.6,5.9,"3b3f3d"],[5.9,7.2,"c4bfae"]]:m.rod(Vector3(0,v[0],0),Vector3(0,v[1],0),.6,v[2],1.,16)
	m.rod(Vector3(0,7.2,0),Vector3(0,9.6,0),.6,"8f3d2c",.12,16)
	for k in 7:m.box(Vector3(sin(k*.9)*.6,1.6+k*.8,cos(k*.9)*.6),Vector3(.5,.05,.05),"6f7466",Vector3(0,k*.9,0))
	P.grime(m,Vector3(-.5,7.,.4),Vector3(.5,7.,.4),2.6,6,P.RUST)
	m.frame=old
	b.wall(p,yaw,Vector2(1.6,1.6))
	for k in 8:
		var a=k*TAU/8.+.4
		var q=p+Vector2.from_angle(a)*5.
		if k%4 and b.area.road_gap(q)>.7 and b.open(q,[1.2,.5],-a+PI*.5,.0,true):b.put(["bags"],q,-a+PI*.5)

# Magazine 9 went up. A black bowl, the vault lying in pieces around it, and what
# it held thrown as far as the wood.
static func crater(b,p,yaw):
	for k in 34:
		var a=k*TAU/34.+.05*sin(k*3.)
		var d=Vector2.from_angle(a)
		var gate=[.35,1.9,3.5,5.1].any(func(v):return absf(angle_difference(a,v))<.21)
		var q=p+d*(12.4+.8*sin(k*2.))
		var g=Own.earth(b,q,PI*.5-a)
		if not gate:
			for j in 3:g.solid(Vector3(sin(k+j*2.)*.9,.3+.12*j,cos(k*2.+j)*.8),Vector3(2.2,.9+.4*sin(k*1.7+j),1.7),["6f5d47","5f5243","7d6a50"][(k+j)%3],.45,Vector3(.1,k+j,0),7)
			if k%2:b.low(q,PI*.5-a,Vector2(1.9,.9))
		# Rays of soot.
		if k%2:
			for j in 3:
				var r=p+d*(15.+j*2.6)
				if b.area.road_gap(r)>.6 and j<1+k%5:
					var x=[1.1,.7,.36,0.]
					Own.quad(Own.cast(b,r,PI*.5-a),Vector3(-x[j],.02,-1.35),Vector3(x[j],.02,-1.35),Vector3(x[j+1],.02,1.35),Vector3(-x[j+1],.02,1.35),"5a5043")
	# Pieces of the vault, standing where they stuck.
	for v in [[-8.6,-6.6,.7,4.4,-.35],[6.4,-9.4,-.5,5.2,.3],[-11.6,3.4,1.7,2.4,.5],[10.6,5.,-1.1,2.6,-.5],[-1.4,-11.6,.1,4.8,-.2]]:
		var q=p+Vector2(v[0],v[1])
		var g=Own.cast(b,q,v[2])
		var last=null
		for j in 6:
			var u=lerpf(-.1,1.25,j/5.)
			var c=Vector3(v[4]*3.*sin(u)*1.2,v[3]*sin(u*1.2),v[4]*1.2*j*.4)
			if last:
				for s in [-1,0,1]:g.rod(last+Vector3(0,0,s*.75),c+Vector3(0,0,s*.75),.42,Own.CONC[(j+s+1)%3],1.,4)
			last=c
		for s in 4:Own.at(b,q,v[2]).rod(last+Vector3(0,0,(s-1.5)*.5),last+Vector3(.3*sin(s*2.),.6+.2*s,(s-1.5)*.7),.03,P.RUST,1.,4)
		b.wall(q,v[2],Vector2(1.2,1.2))
	# The headwall with its number came down on the far side of the road.
	var q=p+Vector2(9.6,-3.4)
	var g=Own.cast(b,q,-.5)
	g.box(Vector3(0,1.2,0),Vector3(4.6,.5,3.4),Own.CONC[0],Vector3(.9,0,.14))
	Own.Country.words(b,"9",Vector3(q.x,2.1,q.y)+Vector3(.3,0,.9),-.3,.03,"3b3734")
	b.wall(q,-.5,Vector2(2.3,1.3))
	var m=Own.at(b,p+Vector2(4.,9.6),.8)
	m.box(Vector3(0,.5,0),Vector3(1.7,.14,2.9),DRAB,Vector3(.3,0,.5))
	for y in [-1.,0.,1.]:m.box(Vector3(0,.6,y),Vector3(1.7,.06,.12),"474b39",Vector3(.3,0,.5))
	# Glass, water and embers in the bowl.
	for k in 5:Own.earth(b,p+Vector2(sin(k*2.4),cos(k*2.4))*1.8).solid(Vector3(0,.03+.004*k,0),Vector3(4.2,.05,3.2),["3a4a4c","2f3c3e","445558"][k%3],.9,Vector3(0,k,0),10)
	for v in [[-6.,1.4],[3.4,-6.4],[6.6,3.2],[-2.6,7.6]]:b.put(["embers"],p+Vector2(v[0],v[1]),v[0])
	for k in 40:
		var a=k*2.4
		var r=p+Vector2.from_angle(a)*(3.+k*.42)
		if b.area.road_gap(r)<.2:continue
		var h=Own.hash_(r.x,r.y)
		if k%4==0:
			var o=Own.at(b,r,a)
			var old=P.turn(o,Vector3(0,.2,0),Vector3(0,0,(h-.5)*.7))
			bomb(o,Vector3.ZERO,1.9,.2,OLIVE[k%3])
			o.frame=old
		elif k%4<3:Own.earth(b,r,a).solid(Vector3(0,.16*h+.05,0),Vector3(.5+h,.3+.5*h,.5+.7*h),Own.CONC[k%3],.6,Vector3(h,k,0),6)
		else:Own.at(b,r,a).rod(Vector3(-.8,.08,0),Vector3(.8,.3*h+.1,.2),.04,P.RUST,1.,4)
	for v in [[-6.,1.4],[3.4,-6.4],[6.6,3.2]]:Own.light(b,"glow",p+Vector2(v[0],v[1]),0.,["ff7a32",.5,3.4])

# Observation bunker of the burning ground: slit, turf on the roof.
static func bunker(b,p,yaw):
	var g=Own.cast(b,p,yaw)
	g.box(Vector3(0,.7,0),Vector3(7.6,1.4,4.4),Own.CONC[0])
	g.box(Vector3(0,2.2,-.3),Vector3(7.6,.8,3.8),Own.CONC[1])
	g.box(Vector3(0,2.7,0),Vector3(8.2,.3,4.9),Own.CONC[2])
	for x in [-3.6,-1.2,1.2,3.6]:g.box(Vector3(x,1.6,2.),Vector3(.4,.5,.4),Own.CONC[1])
	Own.at(b,p,yaw).box(Vector3(0,1.6,1.7),Vector3(7.,.42,.1),"1f2526")
	Own.mound(Own.earth(b,p,yaw,2.6),4.,[[-2.6,.1,.9],[-1.,1.,1.],[1.,1.,1.],[2.4,.2,.95]],.6,3)
	P.hazard(Own.at(b,p,yaw),Vector3(0,.9,2.22),7.2,.24,16)
	b.wall(p,yaw,Vector2(3.9,2.3))

# Steel pans in which old powder was burnt.
static func pans(b,p,yaw):
	for k in 3:
		var q=Own.off(p,yaw,(k-1)*3.5,0)
		if not b.open(q,[1.4,1.8],yaw,.05):continue
		var g=Own.at(b,q,yaw)
		g.box(Vector3(0,.34,0),Vector3(2.4,.1,3.4),"3a322c")
		for s in [-1,1]:
			g.box(Vector3(s*1.2,.52,0),Vector3(.1,.44,3.5),"6a4a3a")
			g.box(Vector3(0,.52,s*1.7),Vector3(2.4,.44,.1),"5d4236")
			for z in [-1.2,1.2]:g.box(Vector3(s*.9,.15,z),Vector3(.2,.3,.2),"4b4f45")
		b.low(q,yaw,Vector2(1.25,1.75))
		if k!=1:Own.light(b,"embers",q)
		Own.earth(b,q,k).solid(Vector3(0,.012,0),Vector3(4.6,.014,5.4),"3a342e",.8,Vector3.ZERO,10)

static func barrack(b,p,yaw,sign="",floors=2,long=7.6):Kit.tall(b,p,yaw,Vector2(long,3.2),floors,sign)
static func post(b,p,yaw):Fort.post(b,p,yaw)
static func gantry(b,p,yaw):Parts.gantry(b,p,yaw)

# Lightning mast between the magazines.
static func mast(b,p,_yaw,h=11.):
	if not b.open(p,[.4,.4],0.,.1):return
	Own.lay(b,"lightning",func(g):
		g.box(Vector3(0,.2,0),Vector3(.9,.4,.9),"8f8c80")
		g.rod(Vector3(0,.3,0),Vector3(0,h*.7,0),.12,"8b9092",.7,7)
		g.rod(Vector3(0,h*.7,0),Vector3(0,h,0),.05,"8b9092",.3,5)
		for k in 3:
			var a=k*TAU/3.
			g.rod(Vector3(0,h*.62,0),Vector3(cos(a)*2.6,.05,sin(a)*2.6),.015,"4b4f4c",1.,3),p,0.)
	b.wall(p,0.,Vector2(.3,.3))

static func pumphouse(b,p,yaw):
	var g=Own.cast(b,p,yaw)
	g.box(Vector3(0,1.3,0),Vector3(5.,2.6,3.6),"9a978a")
	g.box(Vector3(0,2.7,0),Vector3(5.5,.24,4.1),"77756b")
	var m=Own.at(b,p,yaw)
	m.box(Vector3(-1.2,1.1,1.83),Vector3(1.1,2.1,.08),"4f6a66")
	m.box(Vector3(1.,1.5,1.83),Vector3(1.6,.7,.08),"33474a")
	for k in 2:
		P.tube(m,[Vector3(1.4-k*.8,.7,-1.8),Vector3(1.4-k*.8,.7,-3.4),Vector3(1.4-k*.8,-.8,-4.4)],.2,"8f3d2c",8)
		P.ring(m,Vector3(1.4-k*.8,1.,-2.5),.3,.04,"c9c3ae",10)
	b.wall(p,yaw,Vector2(2.6,1.9))
	Own.light(b,"flood",Own.off(p,yaw,0,2.4),yaw)

# ---- rail ------------------------------------------------------------------------
# Loading dock beside a track: raised slab, rubber edge, posts of a canopy that
# kept half its sheets.
static func dock(b,line,from,to,s):
	var n=roundi((to-from)/2.6)
	for k in n:
		var x=from+(k+.5)*(to-from)/n
		var p=line.at(x,s*4.4)
		var yaw=line.yaw(x)
		if not b.open(p,[1.2,1.8],yaw,-.1,true):continue
		var w=(to-from)/n
		var g=Own.cast(b,p,yaw)
		g.box(Vector3(0,.06,0),Vector3(w-.04,.16,4.),Color(Own.CONC[k%3]).darkened(.05))
		g.box(Vector3(0,.15,-s*1.8),Vector3(w,.03,.24),YEL)
		var m=Own.at(b,p,yaw)
		m.box(Vector3(0,.02,-s*2.05),Vector3(w,.2,.12),"26272a")
		if k%3==1:
			m.rod(Vector3(0,0,s*1.6),Vector3(0,3.4,s*1.6),.1,"5d6b63",1.,6)
			m.rod(Vector3(0,3.4,s*1.8),Vector3(0,3.7,-s*1.2),.08,"5d6b63",1.,5)
			b.wall(Own.off(p,yaw,0,s*1.6),yaw,Vector2(.16,.16))
		if k%5<3:Own.shed(b,p,yaw).box(Vector3(0,3.62,s*.4),Vector3(w-.02,.07,2.9),["5d6b63","6b5a48"][k%2],Vector3(-s*.1,0,.02*sin(k*2.)))

# Flat wagon under a load.
static func flat(b,p,yaw,load):
	if not b.open(p,[4.2,1.3],yaw,.05):
		b.missed.append(["flat",p])
		return
	var g=Own.at(b,p,yaw)
	g.box(Vector3(0,.95,0),Vector3(8.8,.24,2.4),"3b3a38")
	g.box(Vector3(0,1.09,0),Vector3(8.6,.06,2.3),"6d5940")
	for x in [-3.2,-2.2,2.2,3.2]:
		for s in [-1,1]:g.solid(Vector3(x,.48,s*.76),Vector3(.8,.16,.8),"55504a",1.,Vector3(PI*.5,0,0),12)
	for s in [-1,1]:
		for z in [-.8,.8]:g.rod(Vector3(s*4.3,.95,z),Vector3(s*4.75,.95,z),.14,"4b4a46",1.3,8)
		for x in [-3.6,-1.2,1.2,3.6]:g.box(Vector3(x,1.4,s*1.16),Vector3(.1,.7,.08),"4b4a46")
	var old=P.turn(g,Vector3(0,1.1,0))
	var kind=load
	for x in {"cradle":[-2.,2.4],"tubes":[-2.1,2.1],"bombs":[-3.,-.4,2.4],"missiles":[-2.2,2.2]}[kind]:
		var q=P.turn(g,Vector3(x,0,0))
		draw(g,kind,int(x+4.))
		g.frame=q
	g.frame=old
	b.wall(p,yaw,Vector2(4.6,1.3))
