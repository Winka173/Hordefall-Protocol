extends RefCounted
# Set pieces of the Missile Complex. `b` is the builder in area_build.gd. Local x
# runs right and z towards the camera at a yaw of 0, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Own=preload("res://old/area_depot_kit.gd")
const Depot=preload("res://old/area_depot_parts.gd")
const Kit=preload("res://old/area_fort_kit.gd")
const Fort=preload("res://old/area_fort_parts.gd")
const M=preload("res://old/area_modern.gd")
# Half the ground each piece needs, for the checks of the plan.
const ROOMY=["hatch","teststand","downed"]
const FOOT={"silo":Vector2(7.4,7.4),"lid":Vector2(5.8,5.8),"clock":Vector2(4.2,1.),"pyramid":Vector2(11.4,11.4),"carrier":Vector2(11.,3.),"hatch":Vector2(4.6,4.6),"dish":Vector2(2.8,2.8),"fallen_dish":Vector2(5.,4.4),"sphere":Vector2(3.8,3.8),"column":Vector2(1.7,1.7),"teststand":Vector2(6.4,5.6),"downed":Vector2(10.6,2.6),"launcher":Vector2(1.6,4.5),"bunker":Vector2(4.2,2.6),"barrack":Vector2(8.,3.4),"igloo":Vector2(6.,6.8),"post":Vector2(1.7,1.7),"mast":Vector2(.5,.5),"gantry":Vector2(3.,8.6),"shield":Vector2(6.4,1.)}
const WHITE="cfccbe"
const INK="33363a"
const RED="a34434"
const YEL="c39a3a"
const STEEL="8b9092"
const FRAME="8a4a36"
const CONC=["99968a","8f8c80","a3a094"]

static func off(p,yaw,x,z):return Own.off(p,yaw,x,z)
static func light(b,p,tint,high=2.6,reach=4.):Own.light(b,"glow",p,0.,[tint,high,reach])

# One missile along the local y axis from `from` to `to`, radius r.
static func body(g,p,from,to,r,nose=true,sides=16):
	var span=to-from
	g.rod(p+Vector3(0,from,0),p+Vector3(0,from+span*.8 if nose else to,0),r,WHITE,1.,sides)
	if nose:
		g.rod(p+Vector3(0,from+span*.8,0),p+Vector3(0,from+span*.93,0),r,WHITE,.62,sides)
		g.rod(p+Vector3(0,from+span*.93,0),p+Vector3(0,to,0),r*.62,RED,.12,sides)
		g.rod(p+Vector3(0,from+span*.77,0),p+Vector3(0,from+span*.8,0),r*1.02,RED,1.,sides)
	for u in [.12,.34,.56]:g.rod(p+Vector3(0,from+span*u,0),p+Vector3(0,from+span*u+.16,0),r*1.03,INK,1.,sides)
	# Black and white quarters, as cameras need them to see it turn.
	for k in 4:
		var a=k*PI*.5+PI*.25
		if k%2:continue
		g.box(p+Vector3(cos(a)*r*.97,from+span*.45,sin(a)*r*.97),Vector3(.12,span*.2,r*.8),INK,Vector3(0,-a,0))
	for k in 6:
		var a=k*TAU/6.
		g.rod(p+Vector3(cos(a)*r,from+span*.05,sin(a)*r),p+Vector3(cos(a)*r,from+span*.74,sin(a)*r),.05,"aaa798",1.,4)

# ---- silo one --------------------------------------------------------------------
# An open shaft with the missile half out of it. plan.height() digs the hole, the
# rings here line it. The ground is cast in wedges and blackened on one side.
const BORE=4.5
static func silo(b,p,_yaw):
	var deep=5.2
	var y=-b.area.height(p)
	var g=Own.cast(b,p,0.,y)
	for j in 6:
		var h=.1-j*deep/5.
		for i in 20:
			var a=(i+.5)*TAU/20.
			g.box(Vector3(cos(a)*(BORE+.1),h-.5,sin(a)*(BORE+.1)),Vector3(1.46,1.06,.24),Color(CONC[(i+j)%3]).darkened(.1+.11*j),Vector3(0,PI*.5-a,0))
	g.solid(Vector3(0,-deep-.1,0),Vector3(BORE*2.,.3,BORE*2.),"1d1f20",1.,Vector3.ZERO,20)
	# Collar with a yellow edge, bolts and hose connections.
	for i in 20:
		var a=(i+.5)*TAU/20.
		g.box(Vector3(cos(a)*(BORE+.75),.42,sin(a)*(BORE+.75)),Vector3(1.72,.86,1.4),CONC[i%3],Vector3(0,PI*.5-a,0))
		b.cast.box(Vector3(cos(a)*(BORE+.2),.88,sin(a)*(BORE+.2)),Vector3(1.5,.08,.3),YEL if i%2 else INK,Vector3(0,PI*.5-a,0))
	var m=Own.at(b,p,0.,y)
	body(m,Vector3.ZERO,-deep,8.4,1.55)
	for k in 4:
		var a=k*PI*.5+.4
		m.rod(Vector3(cos(a)*1.5,.2,sin(a)*1.5),Vector3(cos(a)*BORE,.5,sin(a)*BORE),.12,FRAME,1.,6)
	P.ring(m,Vector3(0,.2,0),1.9,.14,FRAME,16)
	P.ring(m,Vector3(0,-2.4,0),BORE-.3,.09,STEEL,20)
	# The service tower stands behind it, two arms still hold on.
	P.truss(m,Vector3(0,0,-6.6),Vector3(0,10.4,-6.6),2.1,6,FRAME,.09)
	for v in [[3.2,0.],[6.6,.5]]:
		P.truss(m,Vector3(v[1],v[0],-5.6),Vector3(v[1],v[0]+.2,-1.9),.7,4,FRAME,.05)
		m.box(Vector3(0,v[0]-.5,-6.6),Vector3(2.9,.1,2.9),"5f5a52")
	m.box(Vector3(0,10.6,-6.6),Vector3(2.7,.3,2.7),"5f5a52")
	m.rod(Vector3(.6,10.6,-6.6),Vector3(.6,13.,-6.6),.05,STEEL,.4,5)
	m.solid(Vector3(.6,13.1,-6.6),Vector3(.3,.3,.3),RED,.8,Vector3.ZERO,7)
	for k in 3:P.tube(m,[Vector3(-.7+k*.5,4.,-5.6),Vector3(-1.1+k*.7,2.4,-4.),Vector3(-.6+k*.5,3.,-1.6)],.07,[RED,"3f6a78",INK][k],5)
	for i in 12:
		var a=i*TAU/12.
		b.wall(p+Vector2(cos(a),sin(a))*(BORE+.75),PI*.5-a,Vector2(1.5,.75))
	b.wall(p,0.,Vector2(3.2,3.2))
	b.wall(p+Vector2(0,-6.6),0.,Vector2(1.3,1.3))
	# Wedges of the apron, scorched towards the east.
	for j in 3:
		for i in 20:
			var a=(i+.5)*TAU/20.
			var r=BORE+2.8+j*2.7
			var q=p+Vector2.from_angle(a)*r
			var h=Own.hash_(q.x,q.y)
			if h<.04 or b.area.road_gap(q)<1.4:continue
			var black=clampf(cos(a-.3)*1.2-.3,0.,.7)
			Own.cast(b,q,PI*.5-a).box(Vector3(0,.012,0),Vector3(r*TAU/20.-.06,.05,2.64),Color(CONC[(i+j)%3]).darkened(h*.1).lerp(Color("3b3733"),black))
	for k in 6:light(b,p+Vector2.from_angle(k*TAU/6.+.2)*7.,"ffd9a0" if k%2 else "ff6a4a",1.4,3.6)

# The lid, rolled back on its two rails: a stepped slab of steel and concrete.
static func lid(b,p,yaw):
	var g=Own.cast(b,p,yaw)
	g.solid(Vector3(0,.9,0),Vector3(11.,1.1,11.),CONC[1],.97,Vector3.ZERO,8)
	g.solid(Vector3(0,1.6,0),Vector3(8.6,.4,8.6),CONC[2],.96,Vector3.ZERO,8)
	var m=Own.at(b,p,yaw)
	m.solid(Vector3(0,.42,0),Vector3(11.3,.3,11.3),"5d6466",1.,Vector3.ZERO,8)
	for k in 8:
		var a=k*TAU/8.+PI/8.
		P.hazard(m,Vector3(cos(a)*4.96,.9,sin(a)*4.96),3.2,.5,7,YEL,INK,Vector3(0,PI*.5-a,0))
	P.ring(m,Vector3(0,1.84,0),2.6,.09,YEL,18)
	for s in [-1,1]:m.solid(Vector3(s*3.2,1.95,0),Vector3(.7,.3,.7),"5d6466",.8,Vector3.ZERO,8)
	var label=Label3D.new()
	b.arena.add_child(label)
	label.font=M.FONT
	label.font_size=120
	label.pixel_size=.026
	label.modulate=Color("3b3c3a")
	label.text="01"
	label.shaded=true
	label.position=Vector3(p.x,1.86,p.y)
	label.rotation=Vector3(-PI*.5,yaw,0)
	for s in [-1,1]:
		for k in 8:
			var q=off(p,yaw,-4.5+k*2.2,s*3.4)
			if b.area.road_gap(q)>.3:Own.at(b,q,yaw).box(Vector3(0,.06,0),Vector3(2.2,.16,.26),"6d5f55")
	b.wall(p,yaw,Vector2(5.,5.2))

# The count that stopped seven seconds short.
static func clock(b,p,yaw):
	var g=Own.at(b,p,yaw)
	for s in [-1,1]:P.truss(g,Vector3(s*3.1,0,0),Vector3(s*3.1,2.,0),.6,2,STEEL,.05)
	g.box(Vector3(0,3.1,0),Vector3(8.,2.3,.4),INK)
	g.box(Vector3(0,4.34,0),Vector3(8.2,.16,.6),STEEL)
	for x in 7:g.box(Vector3((x-3)*1.1,1.8,.26),Vector3(.5,.16,.2),"8a4a36")
	b.wall(p,yaw,Vector2(3.6,.5))
	var label=Label3D.new()
	b.arena.add_child(label)
	label.font=M.FONT
	label.font_size=140
	label.pixel_size=.0135
	label.modulate=Color("ff6a3c")
	label.outline_size=0
	label.text="T - 00:07"
	var q=off(p,yaw,0,.24)
	label.position=Vector3(q.x,3.1,q.y)
	label.rotation.y=yaw
	light(b,off(p,yaw,0,1.6),"ff7a4a",1.6,4.6)

# ---- the pyramid -------------------------------------------------------------------
# A blunt pyramid of concrete with an eye in each face, for watching the sky.
static func pyramid(b,p,yaw):
	var lo=11.
	var hi=5.4
	var tall=10.6
	var g=Own.cast(b,p,yaw)
	g.box(Vector3(0,.25,0),Vector3(23.4,.5,23.4),"8a877b")
	var corner=func(u,i):
		var r=lerpf(lo,hi,u)
		return [Vector3(-r,.5+tall*u,r),Vector3(r,.5+tall*u,r),Vector3(r,.5+tall*u,-r),Vector3(-r,.5+tall*u,-r)][i%4]
	for i in 4:
		for j in 6:
			for k in 6:
				var a=corner.call(j/6.,i).lerp(corner.call(j/6.,i+1),k/6.)
				var c=corner.call(j/6.,i).lerp(corner.call(j/6.,i+1),(k+1)/6.)
				var d=corner.call((j+1)/6.,i).lerp(corner.call((j+1)/6.,i+1),(k+1)/6.)
				var e=corner.call((j+1)/6.,i).lerp(corner.call((j+1)/6.,i+1),k/6.)
				Own.quad(g,a,c,d,e,Color(CONC[(j*2+k+i)%3]).darkened(.02+.1*Own.hash_(j+i*3.,k)+(.0 if i==0 else .06)))
	g.box(Vector3(0,.5+tall,0),Vector3(hi*2.+.5,.4,hi*2.+.5),"a3a094")
	g.box(Vector3(-1.6,tall+1.5,-1.),Vector3(4.,1.8,3.4),"97948a")
	var m=Own.at(b,p,yaw)
	var tilt=atan2(lo-hi,tall)
	for i in 2:
		var turn=i*PI*.5
		var mid=Basis(Vector3.UP,turn)*Vector3(0,.5+tall*.5,(lo+hi)*.5+.05)
		var old=m.frame
		m.frame=old*Transform3D(Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,-tilt),mid)
		m.solid(Vector3(0,.2,.04),Vector3(8.6,.4,8.6),"6d7274",.97,Vector3(PI*.5,0,0),24)
		m.solid(Vector3(0,.2,.2),Vector3(7.7,.2,7.7),"2f3639",1.,Vector3(PI*.5,0,0),24)
		# Hundreds of small aerials, thinned to what one sees.
		for x in 11:
			for z in 11:
				var q=Vector2(x-5,z-5)*.64
				if q.length()>3.5 or Own.hash_(x+i*7.,z)<.09:continue
				m.box(Vector3(q.x,.2+q.y,.34),Vector3(.3,.3,.06),"7f8f8e" if (x+z)%2 else "a5a99a")
		m.frame=old
	# Door in the foot, a ramp, lamps, an aerial on the roof.
	m.box(Vector3(-7.4,1.5,lo-.1),Vector3(2.4,2.6,1.2),"3a4042")
	g=Own.cast(b,p,yaw)
	g.box(Vector3(-7.4,2.95,lo+.3),Vector3(3.4,.3,2.2),"8a877b")
	for s in [-1,1]:g.box(Vector3(-7.4+s*1.6,1.4,lo+.3),Vector3(.3,2.8,2.),"97948a")
	m.rod(Vector3(3.,tall+.6,1.),Vector3(3.,tall+4.6,1.),.09,STEEL,.4,6)
	for y in [1.4,2.4,3.4]:m.rod(Vector3(2.2,tall+y,1.),Vector3(3.8,tall+y,1.),.03,STEEL,1.,4)
	m.solid(Vector3(3.,tall+4.7,1.),Vector3(.3,.3,.3),RED,.8,Vector3.ZERO,7)
	P.grime(g,corner.call(.96,0)+Vector3(0,0,.1),corner.call(.96,1)+Vector3(0,0,.1),2.4,12,"6a675e")
	b.wall(p,yaw,Vector2(11.4,11.4))
	b.keep(p-Vector2(0,13.),Vector2(8.,5.))
	light(b,off(p,yaw,-7.4,13.4),"ffd9a0",2.6,4.4)
	light(b,off(p,yaw,2.,13.8),"9fc8ff",2.,5.)

# ---- transport ------------------------------------------------------------------------
# Forty-eight wheels under a missile that never got to its shaft.
static func carrier(b,p,yaw):
	var g=Own.at(b,p,yaw)
	g.box(Vector3(0,1.15,0),Vector3(20.,.5,3.6),"6f6a4c")
	for x in 9:
		for s in [-1,1]:
			g.solid(Vector3(-8.6+x*2.1,.62,s*1.5),Vector3(1.24,.9,1.24),"26272a",1.,Vector3(PI*.5,0,0),12)
			g.solid(Vector3(-8.6+x*2.1,.62,s*1.98),Vector3(.6,.06,.6),"6f6a4c",1.,Vector3(PI*.5,0,0),8)
	for s in [-1,1]:
		g.box(Vector3(10.,1.9,s*1.1),Vector3(1.9,1.7,1.2),"7b7653")
		g.box(Vector3(10.98,2.2,s*1.1),Vector3(.05,.7,1.),"26333a")
	for x in [-7.,-2.,3.,7.]:
		g.box(Vector3(x,1.8,0),Vector3(.5,.9,3.),YEL)
		for s in [-1,1]:g.box(Vector3(x,2.4,s*1.3),Vector3(.5,.7,.3),YEL)
	var old=P.turn(g,Vector3(-9.6,3.1,0),Vector3(0,0,-PI*.5))
	body(g,Vector3.ZERO,0.,19.4,1.35,true,14)
	g.rod(Vector3(0,-.9,0),Vector3(0,0,0),1.1,INK,.8,12)
	g.frame=old
	for x in [-4.5,.6,5.2]:P.ring(g,Vector3(x,3.1,0),1.42,.07,"6d5f3f",16,Vector3.RIGHT)
	b.wall(p,yaw,Vector2(10.9,1.95))

# ---- field two --------------------------------------------------------------------------
# A closed shaft: round lid on a slab, vents, a fence with a gap. State 1 stands
# ajar with light under it, 2 has blown.
static func hatch(b,p,yaw,no=2,state=0):
	for i in 3:
		for j in 3:
			var q=off(p,yaw,(i-1)*3.,(j-1)*3.)
			if b.area.road_gap(q)<.6:continue
			var c=Color(CONC[(i+j)%3])
			if state==2:c=c.lerp(Color("3a3632"),.75-.2*Vector2(i-1,j-1).length())
			Own.cast(b,q,yaw).box(Vector3(0,.02,0),Vector3(2.94,.1,2.94),c)
	var g=Own.cast(b,p,yaw)
	var m=Own.at(b,p,yaw)
	if state<2:
		g.solid(Vector3(0,.35,0),Vector3(6.2,.7,6.2),CONC[1],.98,Vector3.ZERO,14)
		var lift=.0 if state==0 else .28
		m.solid(Vector3(0,.86+lift*2.4,-lift*2.),Vector3(5.4,.36,5.4),"6f7672",.96,Vector3(lift,0,0),14)
		if state:
			m.solid(Vector3(0,.74,0),Vector3(5.,.06,5.),"ff8a4a",1.,Vector3.ZERO,14)
			for s in [-1,1]:m.rod(Vector3(s*1.8,.6,1.4),Vector3(s*1.8,1.7,2.),.1,STEEL,1.,6)
			light(b,off(p,yaw,0,3.),"ff8a4a",.8,4.6)
		for k in 6:
			var a=k*TAU/6.
			m.box(Vector3(cos(a)*2.4,1.06+lift*(2.4-sin(a)*2.),sin(a)*2.4),Vector3(.5,.12,.5),YEL if k%2 else INK,Vector3(lift,-a,0))
		b.wall(p,yaw,Vector2(2.9,2.9))
	else:
		m.solid(Vector3(0,.09,0),Vector3(5.4,.1,5.4),"191a1b",1.,Vector3.ZERO,14)
		for k in 11:
			var a=k*TAU/11.
			g.solid(Vector3(cos(a)*3.,.3,sin(a)*3.),Vector3(1.6,.6+.5*absf(sin(k*2.)),1.),Color(CONC[k%3]).darkened(.4),.6,Vector3(.2*sin(k*3.),PI*.5-a,.2),6)
		m.solid(Vector3(5.6,.7,1.4),Vector3(5.2,.34,5.2),"5b5f5c",.96,Vector3(.4,.3,.5),14)
		b.wall(p,yaw,Vector2(2.9,2.9))
		b.low(off(p,yaw,5.6,1.4),yaw,Vector2(1.9,1.9))
		Own.light(b,"embers",off(p,yaw,-1.,3.6),yaw)
	for s in [-1,1]:
		m.box(Vector3(s*3.9,.5,-3.4),Vector3(.9,1.,.9),"6f7672")
		m.box(Vector3(s*3.9,1.08,-3.4),Vector3(1.1,.12,1.1),"4b4f4c")
	var label="%02d"%no
	M.words(b,off(p,yaw,-2.8,3.8),yaw,label,YEL,1.5)
	var e=6.4
	var line=[[-e,e],[-e,-e],[e,-e],[e,e],[-e,e]].map(func(v):return off(p,yaw,v[0],v[1]))
	M.chain(b,line,[[6.4,3.6],[32.,3.6],[44.8,6.]],true,.0)

# ---- the listening field --------------------------------------------------------------------
static func bowl(g,r):
	# A shallow bowl facing +z, twelve petals and ribs behind.
	var n=16
	for j in 3:
		var u=j/3.
		var v=(j+1)/3.
		for i in n:
			if j==2 and i in [5,11]:continue
			var a=i*TAU/n
			var c=(i+1)*TAU/n
			var q=func(k,t):return Vector3(cos(t)*r*k,sin(t)*r*k,r*.36*k*k)
			var tint=Color(WHITE).darkened(.04+.05*((i+j)%2))
			Own.quad(g,q.call(u,a),q.call(v,a),q.call(v,c),q.call(u,c),tint)
			Own.quad(g,q.call(u,c),q.call(v,c),q.call(v,a),q.call(u,a),tint.darkened(.25))
	P.ring(g,Vector3(0,0,r*.36),r,.07,STEEL,n,Vector3.BACK)
	for k in 3:
		var a=k*TAU/3.+.5
		g.rod(Vector3(cos(a)*r*.7,sin(a)*r*.7,r*.18),Vector3(0,0,r*.86),.05,STEEL,1.,5)
	g.solid(Vector3(0,0,r*.86),Vector3(.5,.6,.5),INK,.7,Vector3(PI*.5,0,0),8)

static func dish(b,p,yaw,aim=.8,r=4.2):
	var g=Own.cast(b,p,yaw)
	g.solid(Vector3(0,.3,0),Vector3(5.2,.6,5.2),CONC[1],.94,Vector3.ZERO,8)
	Own.lay(b,"dish %.1f %.1f"%[aim,r],func(m):
		m.rod(Vector3(0,.4,0),Vector3(0,3.,0),.9,"a5a99a",.7,10)
		m.box(Vector3(0,3.3,0),Vector3(2.4,1.,1.7),"7b8688")
		for s in [-1,1]:m.box(Vector3(s*1.2,4.,.1),Vector3(.3,1.7,1.),"7b8688")
		P.ladder(m,Vector3(.95,.6,.3),Vector3(.7,3.,.3),.4,7)
		m.box(Vector3(-1.9,1.,.8),Vector3(.9,1.2,.7),"6f7672")
		var old=P.turn(m,Vector3(0,4.5,.4),Vector3(-aim,0,0))
		bowl(m,r)
		m.solid(Vector3(0,0,-.5),Vector3(1.6,1.,1.6),"6d7274",.7,Vector3(PI*.5,0,0),8)
		m.frame=old,p,yaw)
	b.wall(p,yaw,Vector2(2.3,2.3))
	light(b,off(p,yaw,0,3.2),"ff6a4a",3.4,2.6)

static func fallen_dish(b,p,yaw):
	var g=Own.at(b,p,yaw)
	var old=P.turn(g,Vector3(0,1.1,.4),Vector3(-1.25,.3,.24))
	bowl(g,4.2)
	g.frame=old
	Own.cast(b,off(p,yaw,-.5,-3.),yaw).solid(Vector3(0,.3,0),Vector3(4.,.6,3.4),CONC[1],.9,Vector3.ZERO,8)
	g.rod(Vector3(-.5,.5,-3.),Vector3(.2,1.6,-1.2),.7,"a5a99a",.7,9)
	for k in 5:P.flakes(g,Vector3(sin(k*2.)*4.,.06,3.+cos(k)*1.),Vector2(1.,.6),3,"cfccbe",Vector3.ZERO,.5)
	b.wall(p,yaw,Vector2(3.6,2.6))
	b.low(off(p,yaw,-.5,-3.),yaw,Vector2(1.8,1.5))

# ---- fuel ----------------------------------------------------------------------------------------
static func sphere(b,p,yaw,tint=0):
	Own.lay(b,"sphere %d"%tint,func(g):
		var c=[WHITE,"a8b0a6","b7a58a"][tint%3]
		var rows=[]
		for j in 9:
			var a=-PI*.5+j*PI/8.
			var w=maxf(.05,cos(a)*6.2)
			rows.append([3.9+sin(a)*3.1,w,w,0])
		g.loft(rows,c,16)
		g.rod(Vector3(0,3.8,0),Vector3(0,4.05,0),3.14,[RED,"3f6a78",YEL][tint%3],1.,16)
		for k in 7:
			var a=k*TAU/7.
			g.rod(Vector3(cos(a)*3.1,0,sin(a)*3.1),Vector3(cos(a)*2.9,3.7,sin(a)*2.9),.13,"8d8b80",1.,6)
			g.rod(Vector3(cos(a)*3.1,.4,sin(a)*3.1),Vector3(cos(a+TAU/7.)*2.95,3.,sin(a+TAU/7.)*2.95),.04,"8d8b80",1.,4)
		P.ring(g,Vector3(0,7.3,0),.9,.05,STEEL,10)
		g.box(Vector3(0,7.05,0),Vector3(1.6,.12,1.6),"6f7672")
		P.ladder(g,Vector3(2.4,.2,2.5),Vector3(.8,6.9,.9),.5,16)
		P.tube(g,[Vector3(0,.9,0),Vector3(0,.35,0),Vector3(0,.35,4.2)],.18,[RED,"3f6a78",YEL][tint%3],7),p,yaw)
	b.wall(p,yaw,Vector2(3.,3.))
	b.keep(p-Vector2(0,5.),Vector2(3.,3.))

static func column(b,p,yaw,tint=0):
	Own.lay(b,"column %d"%tint,func(g):
		g.box(Vector3(0,.2,0),Vector3(3.2,.4,3.2),"8a877b")
		g.rod(Vector3(0,.4,0),Vector3(0,6.2,0),1.25,[WHITE,"a8b0a6"][tint%2],1.,14)
		g.solid(Vector3(0,6.5,0),Vector3(2.5,.6,2.5),[WHITE,"a8b0a6"][tint%2],.5,Vector3.ZERO,14)
		for y in [1.6,3.4,5.2]:g.rod(Vector3(0,y,0),Vector3(0,y+.12,0),1.29,"8d8b80",1.,14)
		P.ladder(g,Vector3(.3,.3,1.34),Vector3(.3,6.4,1.34),.4,14)
		P.hazard(g,Vector3(-.5,1.,1.28),.8,.5,4),p,yaw)
	b.wall(p,yaw,Vector2(1.35,1.35))

# ---- the test stand ----------------------------------------------------------------------------------
# Steel over a scorched trench. The engine still hangs in it, nozzle down.
static func teststand(b,p,yaw):
	var g=Own.cast(b,p,yaw)
	for s in [-1,1]:
		g.box(Vector3(s*4.8,2.,-1.),Vector3(1.8,4.,7.),CONC[1])
		g.box(Vector3(s*4.8,4.1,-1.),Vector3(2.1,.24,7.3),CONC[2])
		P.stain(g,Vector3(s*3.86,.1,2.),Vector2(1.,3.),"2f2b28")
		b.wall(off(p,yaw,s*4.8,-1.),yaw,Vector2(.95,3.5))
	g.box(Vector3(0,1.6,-4.2),Vector3(8.,3.2,.7),Color(CONC[0]).darkened(.4),Vector3(.3,0,0))
	b.wall(off(p,yaw,0,-4.2),yaw,Vector2(4.,.5))
	var m=Own.at(b,p,yaw)
	m.box(Vector3(0,4.4,-1.4),Vector3(11.4,.4,4.6),"5f5a52")
	for x in [-1,1]:
		for z in [-3.2,.4]:P.truss(m,Vector3(x*2.8,4.5,z),Vector3(x*2.8,11.,z),.9,4,FRAME,.07)
	for y in [7.2,11.]:
		m.box(Vector3(0,y,-1.4),Vector3(7.4,.24,5.4),"5f5a52")
		for s in [-1,1]:m.rod(Vector3(-3.7,y+1.,-1.4+s*2.7),Vector3(3.7,y+1.,-1.4+s*2.7),.04,YEL,1.,4)
	m.rod(Vector3(0,8.,-1.4),Vector3(0,10.8,-1.4),1.25,WHITE,1.,14)
	m.rod(Vector3(0,5.6,-1.4),Vector3(0,7.,-1.4),.7,INK,1.,12)
	m.rod(Vector3(0,3.1,-1.4),Vector3(0,5.6,-1.4),1.5,"6b5a50",.42,16)
	for k in 5:
		var a=k*TAU/5.
		P.tube(m,[Vector3(cos(a)*1.,8.,-1.4+sin(a)),Vector3(cos(a)*1.3,6.9,-1.4+sin(a)*1.3),Vector3(cos(a)*.7,5.6,-1.4+sin(a)*.7)],.1,"8d8b80",5)
	m.rod(Vector3(2.8,11.,-3.2),Vector3(2.8,14.6,-3.2),.1,STEEL,.5,6)
	m.box(Vector3(1.2,12.2,-3.2),Vector3(5.,.22,.3),YEL)
	for k in 5:Own.cast(b,off(p,yaw,0,k*2.2-1.),yaw).box(Vector3(0,.014,0),Vector3(7.4-.2*k,.05,2.1),Color("2c2927").lightened(.05*k))
	light(b,off(p,yaw,0,1.),"ff8a4a",1.4,5.)

# Blast shield: a thick leaning slab with buttresses.
static func shield(b,p,yaw):
	for k in 3:
		var q=off(p,yaw,(k-1)*4.2,0)
		var g=Own.cast(b,q,yaw)
		g.box(Vector3(0,1.5,0),Vector3(4.1,3.,.7),CONC[k%3],Vector3(-.12,0,0))
		g.box(Vector3(0,.25,0),Vector3(4.1,.5,1.7),CONC[1])
		for s in [-1,1]:g.box(Vector3(s*1.5,.9,-.7),Vector3(.4,1.9,.9),CONC[2],Vector3(.4,0,0))
	b.wall(p,yaw,Vector2(6.3,.8))

# ---- what came back down --------------------------------------------------------------------------------
static func downed(b,p,yaw):
	for v in [[-6.8,0.,.12,0.,6.4,false],[.6,1.1,-.24,6.6,12.,false],[7.4,-.5,.2,12.4,17.,true]]:
		var q=off(p,yaw,v[0],v[1])
		var g=Own.at(b,q,yaw)
		var half=(v[4]-v[3])*.5
		var old=P.turn(g,Vector3(-half,1.05,0),Vector3(0,v[2],-PI*.5+.05))
		if v[5]:body(g,Vector3.ZERO,0.,half*2.,1.2,true,14)
		else:
			g.rod(Vector3.ZERO,Vector3(0,half*2.,0),1.2,Color(WHITE).darkened(.1),1.,14)
			g.rod(Vector3(0,half,0),Vector3(0,half+.3,0),1.24,RED,1.,14)
		# Torn ends: ribs and black inside.
		g.solid(Vector3(0,.0,0),Vector3(2.2,.1,2.2),"1d1f20",1.,Vector3.ZERO,14)
		for k in 9:
			var a=k*TAU/9.
			g.box(Vector3(cos(a)*1.15,-.25,sin(a)*1.15),Vector3(.5,.8,.06),Color(WHITE).darkened(.35),Vector3(.3*sin(k),PI*.5-a,.3*cos(k*2.)))
		g.frame=old
		b.low(q,yaw+v[2],Vector2(half+.2,1.1))
	for k in 12:
		var q=off(p,yaw,sin(k*2.4)*9.,cos(k*1.7)*4.)
		if b.area.road_gap(q)>.2:Own.earth(b,q,k).solid(Vector3(0,.02,0),Vector3(3.2,.05,2.2),"37322f",.7,Vector3.ZERO,8)
	Own.light(b,"embers",off(p,yaw,-3.4,1.8),yaw)
	Own.light(b,"embers",off(p,yaw,4.,-1.6),yaw)

# ---- borrowed -----------------------------------------------------------------------------------------------
static func launcher(b,p,yaw,up=.7,spent=false):Kit.launcher(b,p,yaw,up,spent)
static func bunker(b,p,yaw):Depot.bunker(b,p,yaw)
static func barrack(b,p,yaw,sign="",floors=2,long=7.6):Depot.barrack(b,p,yaw,sign,floors,long)
static func igloo(b,p,yaw,no=1):Depot.igloo(b,p,yaw,no)
static func post(b,p,yaw):Fort.post(b,p,yaw)
static func mast(b,p,yaw):Depot.mast(b,p,yaw)
static func gantry(b,p,yaw):Depot.gantry(b,p,yaw)

# Stages on cradles under the crane of the assembly hall.
static func fit(b,p,yaw,half):
	for v in [[-.62,-.45,0.],[.0,-.45,1.],[.62,-.45,2.]]:
		var q=off(p,yaw,v[0]*half.x,v[1]*half.y)
		if not b.open(q,[3.8,1.3],yaw,.0):continue
		var g=Own.at(b,q,yaw)
		for s in [-1,1]:
			g.box(Vector3(s*2.2,.5,0),Vector3(.5,1.,2.4),YEL)
			g.solid(Vector3(s*2.2,.18,1.),Vector3(.36,.3,.36),"26272a",1.,Vector3(0,0,PI*.5),8)
		var old=P.turn(g,Vector3(-3.4,1.9,0),Vector3(0,0,-PI*.5))
		if v[2]==1.:
			# One stage lies open, its tank and lines bare.
			g.rod(Vector3(0,0,0),Vector3(0,2.6,0),1.15,WHITE,1.,14)
			g.rod(Vector3(0,2.6,0),Vector3(0,5.6,0),.75,"b08a5a",1.,12)
			for k in 5:P.ring(g,Vector3(0,2.9+k*.7,0),1.1,.05,STEEL,12)
			g.rod(Vector3(0,5.6,0),Vector3(0,6.8,0),1.15,WHITE,1.,14)
		else:body(g,Vector3.ZERO,0.,6.8,1.15,v[2]==2.,14)
		g.frame=old
		b.low(q,yaw,Vector2(3.5,1.2))
	var g=Own.at(b,off(p,yaw,-.3*half.x,-half.y*.5),yaw)
	g.box(Vector3(0,4.7,0),Vector3(.5,.5,half.y),YEL)
	g.box(Vector3(0,4.3,.6),Vector3(.9,.6,.9),INK)
	g.rod(Vector3(0,4.,.6),Vector3(0,2.9,.6),.03,INK,1.,4)
	for v in [[-.8,.5,"crates"],[-.3,.55,"spool"],[.32,.5,"genset"],[.8,.45,"pallets"],[.5,.1,"cable"]]:
		var q=off(p,yaw,v[0]*half.x,v[1]*half.y)
		if b.open(q,[.9,.8],yaw,.2):b.put([v[2]],q,yaw)
	for x in [-.6,0.,.6]:light(b,off(p,yaw,x*half.x,.2*half.y),"dbe8ff",4.2,5.)
