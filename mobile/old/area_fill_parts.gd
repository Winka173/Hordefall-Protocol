extends RefCounted
# Set pieces of Last Fill. `b` is the builder in area_build.gd. With a yaw of 0
# local x runs to the right and z towards the camera, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Base=preload("res://old/area_parts.gd")
const Dawn=preload("res://old/area_dawn_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Props=preload("res://old/street_props.gd")
const Garage=preload("res://old/garage.gd")
const Pump=-.73                 # scenery.gd always lays its pumps this way
const CREAM="c0b79d"
const RED="8f3d2c"
const BLUE="4f6a72"
const COATS=["7a4438","6f7f7c","a08a5c","5b6b52","8c8a7c","4f5f6b"]

static func at(b,p,yaw=0.,y=0.):return Base.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Dawn.earth(b,p,yaw,y)
static func wood(b,p,yaw=0.,y=0.):return Dawn.wood(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func wall(b,p,yaw,x,z,hx,hz):b.wall(off(p,yaw,x,z),yaw,Vector2(hx,hz))
static func light(b,kind,p,yaw,opt=null):b.arena.fixtures.append([kind,p,yaw,opt])

# A piece drawn once per variant and copied from then on.
static func lay(b,key,draw,p,yaw,into="hard"):
	if not b.stamps.has(key):b.stamps[key]=Pine.stamp(draw,[])
	b.own(p)
	b.copy(b.stamps[key],b.arena.stock if into=="stock" else (b.hard if into=="hard" else b.shells),p,yaw)

static func room(b,p,yaw,x,z,margin,what):
	if b.open(p,[x,z],yaw,margin):return true
	b.missed.append([what,p.round()])
	return false

# ---- truck stop --------------------------------------------------------------
# Slab joints run with the pumps, wheel tracks and oil lie over them.
static func apron(b,poly,step=4.4):
	var yaw=Pump
	for j in range(-22,23):
		for i in range(-22,23):
			var p=Vector2(i,j).rotated(-yaw)*step+Vector2(-4,-26)
			if not Geometry2D.is_point_in_polygon(p,poly) or b.area.road_gap(p)<1.2:continue
			var g=earth(b,p,yaw)
			g.box(Vector3(step*.5,.008,0),Vector3(.09,.014,step-.1),"6f6757")
			g.box(Vector3(0,.008,step*.5),Vector3(step-.1,.014,.09),"6f6757")
			var k=absi(i*7+j*13)
			if k%5==2:g.solid(Vector3(sin(k)*1.3,.014,cos(k)*1.1),Vector3(1.4+sin(k*2.)*.6,.012,1.),"4a443e",.6,Vector3(0,k,0),7)
			if k%9==4:
				for s in range(3):g.box(Vector3(-1.2+s*.9,.014,.5*sin(s*2.+k)),Vector3(.95,.012,.05),"5a5348",Vector3(0,.5*sin(k+s),0))

# Pumps under a roof frame. The sheets have gone with the storms except near the
# beams, so nobody is lost from sight below. cols and rows give the islands.
static func canopy(b,mid,cols,rows,half,high,paint,back):
	var yaw=Pump
	for x in cols:
		for z in rows:
			b.put(["pumps"],off(mid,yaw,x,z),yaw)
			for s in [-1,1]:
				var q=off(mid,yaw,x+s*3.5,z)
				var g=at(b,q,yaw)
				g.box(Vector3(0,.16,0),Vector3(1.,.32,1.),"8d8478")
				g.box(Vector3(0,high*.5,0),Vector3(.34,high,.34),CREAM)
				for y in [.75,1.35]:g.box(Vector3(0,y,0),Vector3(.38,.3,.38),paint)
				g.box(Vector3(0,high-.35,0),Vector3(.7,.3,.7),"6d6a64")
				b.wall(q,yaw,Vector2(.42,.42))
			# Hoses torn off, a hopper of squeegees, paper towels.
			var e=earth(b,off(mid,yaw,x,z+1.2),yaw)
			P.tube(e,[Vector3(-1.6,.05,0),Vector3(-.8,.05,.8),Vector3(.3,.05,.5),Vector3(1.1,.05,1.2)],.045,P.RUBBER,5)
			e.solid(Vector3(.4,.02,.8),Vector3(3.2,.014,1.7),"38332f",.7,Vector3(0,x+z,0),9)
			for k in 3:e.box(Vector3(-2.4+k*1.5,.02,1.4+.3*sin(k*3.)),Vector3(.24,.01,.18),"b9b29c",Vector3(0,k*2.,0))
	# Stands clear of the ground, so it is filed with the pumps it covers.
	var g=at(b,mid,yaw)
	for z in [-half.y,half.y]:
		var n=int(half.x/1.05)
		for k in n:
			var w=half.x*2./n
			var x=-half.x+(k+.5)*w
			if back and z>0. and k==n-2:continue
			var sag=.0 if not (back and z>0. and k>n-3) else -.4
			g.box(Vector3(x,high+sag,z),Vector3(w+.01,.78,.14),CREAM if (k*3)%5 else "aaa088",Vector3(0,0,-.2 if sag else 0.))
			g.box(Vector3(x,high-.06+sag,z+.09*signf(z)),Vector3(w+.01,.28,.05),paint,Vector3(0,0,-.2 if sag else 0.))
		P.grime(g,Vector3(-half.x,high+.34,z+.09*signf(z)),Vector3(half.x,high+.34,z+.09*signf(z)),.5,int(half.x*2.),"6d5a46")
	for x in [-half.x,half.x]:
		g.box(Vector3(x,high,0),Vector3(.14,.78,half.y*2.),CREAM)
		g.box(Vector3(x+.09*signf(x),high-.06,0),Vector3(.05,.28,half.y*2.),paint)
	var beams=int(half.x/1.3)
	for k in beams+1:
		var x=lerpf(-half.x,half.x,float(k)/beams)
		g.box(Vector3(x,high-.1,0),Vector3(.13,.26,half.y*2.),"6d6a64")
	for z in rows:
		g.box(Vector3(0,high-.35,z),Vector3(half.x*2.,.24,.2),"5d5b56")
		for x in cols:
			for s in [-1,1]:
				g.box(Vector3(x+s*1.4,high-.55,z+1.4),Vector3(1.2,.1,.34),"d8d2bd" if s<0 else "6b6860")
	# What the roof has left: strips over the rear and one row over the edge.
	var nx=int(half.x*2./1.24)
	for k in nx:
		var x=-half.x+(k+.5)*half.x*2./nx
		if (k*5)%7!=3:g.box(Vector3(x,high+.12+.02*(k%2),-half.y+.95),Vector3(1.18,.05,1.8),["8f8a7c","9a9484","827c6e"][k%3],Vector3(0,0,.04*sin(k*2.)))
		if (k*3)%7<2:g.box(Vector3(x,high+.16,-half.y+2.8),Vector3(1.18,.05,1.8),"7d776b",Vector3(.05,0,.1*sin(k*3.)))
		if (k*5)%9==2:g.box(Vector3(x,high+.14,half.y-1.),Vector3(1.18,.05,1.7),"8f8a7c",Vector3(-.03,0,.05))
	light(b,"flood",off(mid,yaw,half.x-.4,0),yaw)

# The mast one sees from the highway: brand, prices and a dead rope light.
static func totem(b,p,yaw):
	if not room(b,p,yaw,1.7,.7,.2,"totem"):return
	var g=at(b,p,yaw)
	g.box(Vector3(0,.3,0),Vector3(3.6,.6,1.3),"8d8478")
	for s in [-1,1]:
		g.box(Vector3(s*1.3,5.2,0),Vector3(.34,10.2,.34),"6d6a64")
		P.ladder(g,Vector3(1.3,.6,.28),Vector3(1.3,9.6,.28),.34,18) if s>0 else null
	for k in 4:P.truss(g,Vector3(-1.3,1.2+k*1.05,0),Vector3(1.3,1.2+k*1.05,0),.3,3,"5d5b56",.03)
	g.box(Vector3(0,9.2,0),Vector3(4.4,2.4,.6),RED)
	g.box(Vector3(0,9.2,.32),Vector3(4.,2.,.05),CREAM)
	g.solid(Vector3(-1.05,9.2,.38),Vector3(1.5,.06,1.5),"c9a23f",1.,Vector3(PI*.5,0,0),16)
	# A flame out of three plates.
	for v in [[-1.05,9.25,.7,1.1,0.],[-1.25,9.0,.4,.7,.3],[-.85,9.02,.42,.76,-.3]]:g.solid(Vector3(v[0],v[1],.42),Vector3(v[2],v[3],.05),"b8482e",.1,Vector3(0,0,v[4]),4)
	for k in 4:g.box(Vector3(.05+k*.42,9.2,.37),Vector3(.28,1. if k%2 else 1.2,.04),"3b3128")
	for j in 3:
		g.box(Vector3(0,7.4-j*.86,0),Vector3(3.2,.78,.4),"33302f")
		for k in 5:
			if (k+j*2)%5==4:continue
			g.box(Vector3(k*.52-1.04,7.4-j*.86,.22),Vector3(.32,.5,.02),"e6d3a0" if (k+j)%3 else "5b564e",Vector3(0,0,.3 if k==3 and j==1 else 0.))
	for k in 6:P.grime(g,Vector3(k*.7-2.1,8.1,.33),Vector3(k*.7-1.6,8.1,.33),.7,2,P.RUST)
	b.wall(p,yaw,Vector2(1.75,.6))
	light(b,"flood",off(p,yaw,0,1.),yaw)

static func bay(b,p,yaw,n):
	var g=earth(b,p,yaw)
	for s in [-1,1]:
		for k in 4:
			if (k*3+n+s)%5==1:continue
			g.box(Vector3(s*2.2,.016,k*2.6-3.9),Vector3(.16,.012,2.4),"b9ab84")
	g.box(Vector3(0,.2,-6.1),Vector3(2.4,.24,.3),"9a8f7a")

# ---- fuel depot --------------------------------------------------------------
# Low concrete wall around the tanks along a line, with gaps to step through.
static func dyke(b,line,skip):
	var points=PackedVector2Array(line.map(func(q):return Vector2(q[0],q[1])))
	var l=b.area.Lane.new(points)
	var n=int(l.hi/2.)
	for k in n:
		if k%7==skip:continue
		var x=(k+.5)*l.hi/n
		var q=l.at(x)
		var yaw=l.yaw(x)
		if b.area.road_gap(q)<.8 or not b.open(q,[.9,.2],yaw,.05):continue
		var g=wood(b,q,yaw)
		g.box(Vector3(0,.36,0),Vector3(l.hi/n+.02,.72,.3),["8b8475","7d7568","857e70"][k%3])
		g.box(Vector3(0,.74,0),Vector3(l.hi/n+.02,.1,.4),"9a9382")
		if k%2:g.box(Vector3(0,.42,.16),Vector3(l.hi/n*.9,.2,.02),"b1833c" if k%4==1 else "3d3b3a")
		b.low(q,yaw,Vector2(l.hi/n*.5,.18))

# A gas sphere on legs.
static func sphere(b,p,no):
	if not room(b,p,0.,3.,3.,.2,"sphere"):return
	var g=wood(b,p)
	var r=2.9
	var mid=4.4
	var coat=Color(["b3ad9c","a39c89"][no%2])
	for j in 9:
		var a0=-PI*.5+j*PI/9.
		var a1=a0+PI/9.
		for k in 18:
			var c0=k*TAU/18.
			var c1=c0+TAU/18.
			var tint=coat.darkened(.04*((j*2+k)%4))
			if j==4:tint=Color("8f4a34").darkened(.05*(k%3))
			if j>5 and (k*7+j)%11==0:tint=Color("7a5a44")
			var q=[]
			for v in [[a0,c0],[a0,c1],[a1,c1],[a1,c0]]:q.append(Vector3(cos(v[0])*cos(v[1]),sin(v[0]),cos(v[0])*sin(v[1]))*r+Vector3(0,mid,0))
			Garage.face(g,q,tint,(q[0]+q[2])*.5-Vector3(0,mid,0))
	g=at(b,p)
	for k in 7:
		var a=k*TAU/7.
		var d=Vector3(cos(a),0,sin(a))
		g.rod(d*r*.96,d*r*.9+Vector3(0,mid,0),.14,"77736a",1.,7)
		var e=Vector3(cos(a+TAU/7.),0,sin(a+TAU/7.))
		g.rod(d*r*.96+Vector3(0,.3,0),e*r*.92+Vector3(0,3.,0),.035,P.RUST,1.,4)
	P.ring(g,Vector3(0,mid+r-.1,0),.8,.05,"b1833c",12)
	g.rod(Vector3(0,mid+r,0),Vector3(0,mid+r+.7,0),.16,"5d5b56",1.,8)
	P.ladder(g,Vector3(0,.3,r+.35),Vector3(0,mid+1.6,r*.88),.44,14)
	for k in 5:g.rod(Vector3(-.3+k*.14,.3,-r*.2),Vector3(-.3+k*.14,1.7,-r*.2),.04,"8f3d2c",1.,5)
	b.wall(p,0.,Vector2(2.2,2.2))
	b.wall(p,PI*.25,Vector2(2.2,2.2))

# Two lanes under a steel gantry where tankers are filled through swing arms.
static func rack(b,p,yaw):
	for x in [-6.,0.,6.]:
		var q=off(p,yaw,x,0)
		var g=at(b,q,yaw)
		g.box(Vector3(0,.18,0),Vector3(1.6,.36,1.4),"8d8478")
		for z in [-.45,.45]:g.rod(Vector3(0,.3,z),Vector3(0,4.8,z),.11,"b1833c",1.,6)
		P.hazard(g,Vector3(0,.55,.72),1.4,.34,5)
		b.wall(q,yaw,Vector2(.8,.7))
	var g=at(b,p,yaw)
	for z in [-.6,.6]:
		P.truss(g,Vector3(-7.6,4.9,z),Vector3(7.6,4.9,z),.5,12,"8f6a30",.05)
		g.rod(Vector3(-7.6,6.,z),Vector3(7.6,6.,z),.04,"b1833c",1.,5)
	for k in 16:g.box(Vector3(k*.96-7.2,5.2,0),Vector3(.9,.05,1.2),"5d5b56")
	for k in 9:
		for z in [-.6,.6]:g.rod(Vector3(k*1.9-7.6,5.2,z),Vector3(k*1.9-7.6,6.,z),.03,"b1833c",1.,4)
	g.rod(Vector3(-7.6,5.6,-.9),Vector3(7.6,5.6,-.9),.16,RED,1.,8)
	for v in [[-4.4,1.],[-1.8,-1.],[2.,1.],[4.6,-1.]]:
		P.tube(g,[Vector3(v[0],5.5,-.9),Vector3(v[0],5.7,v[1]*1.2),Vector3(v[0]+.3,5.,v[1]*2.5),Vector3(v[0]+.3,3.7,v[1]*2.7)],.09,"8b8678",7)
		P.ring(g,Vector3(v[0],5.75,v[1]*.8),.26,.03,"b1833c",9)
	P.ladder(g,Vector3(7.5,.2,1.1),Vector3(7.5,5.2,.7),.5,13)
	light(b,"flood",off(p,yaw,-7.,1.2),yaw)

# Waste gas still burns at the top of the stack. It is the light one steers by.
static func flare(b,p):
	if not room(b,p,0.,1.2,1.2,.2,"flare"):return
	var g=at(b,p)
	g.solid(Vector3(0,.35,0),Vector3(2.4,.7,2.4),"8d8478",.94,Vector3.ZERO,10)
	g.rod(Vector3(0,.6,0),Vector3(0,11.5,0),.3,"77736a",.8,10)
	for k in 5:g.solid(Vector3(0,2.+k*2.2,0),Vector3(.78,.9,.78),RED if k%2 else CREAM,.97,Vector3.ZERO,10)
	for k in 3:
		var a=k*TAU/3.+.4
		g.rod(Vector3(0,9.,0),Vector3(cos(a)*2.,.1,sin(a)*2.),.025,"4b4a46",1.,3)
	P.ring(g,Vector3(0,11.4,0),.55,.06,"4b4a46",12)
	for k in 7:
		var a=k*2.4
		g.solid(Vector3(cos(a)*.2+.12*k*.3,12.+k*.28,sin(a)*.2),Vector3(.9-.1*k,.9,.8-.09*k),["ffcf6b","ff9a3c","f0702a"][k%3],.15,Vector3(.1,a,-.3),6)
	b.wall(p,0.,Vector2(1.,1.))
	var lamp=OmniLight3D.new()
	lamp.light_color=Color("ff9a48")
	lamp.light_energy=3.4
	lamp.omni_range=30.
	lamp.shadow_enabled=false
	lamp.position=Vector3(p.x,8.,p.y+3.)
	b.arena.add_child(lamp)
	light(b,"embers",p+Vector2(0,1.6),0.)

# ---- drive-in ----------------------------------------------------------------
static func screen(b,p,half,high):
	var g=at(b,p)
	for k in 7:
		var x=(k/6.*2.-1.)*half*.94
		g.rod(Vector3(x,0,-.3),Vector3(x,high,-.3),.13,"5d5b56",1.,6)
		g.rod(Vector3(x,0,-3.4),Vector3(x,high*.72,-.4),.1,"5d5b56",1.,5)
		b.wall(p+Vector2(x,-1.7),0.,Vector2(.3,1.9))
	for y in [1.7,high*.5,high]:g.rod(Vector3(-half,y,-.35),Vector3(half,y,-.35),.09,"5d5b56",1.,5)
	# Panels carry what the weather left of the last film: a sun over a road.
	var nx=16
	var ny=6
	g=wood(b,p)
	for i in nx:
		for j in ny:
			var k=i*7+j*3
			if [3,38,45,52,66,73,80].has(k) or i>13 and j>3:continue
			var c=Vector2((i+.5)/nx*2.-1.,(j+.5)/ny)
			var tint=Color("b9b3a0").darkened(.05*(k%4))
			if c.y<.34:tint=Color("7d6a58").lerp(Color("4f4d59"),.7 if absf(c.x)<.6*(1.-c.y*2.) else 0.)
			elif Vector2(c.x*1.7,(c.y-.4)*1.3).length()<.42:tint=Color("b5683f")
			elif c.y<.7:tint=tint.lerp(Color("a5765a"),.45)
			var bent=Vector3(.12,0,.08) if k%13==6 else Vector3.ZERO
			g.box(Vector3(c.x*half,1.6+c.y*(high-1.6),.05+(.18 if bent.x else 0.)),Vector3(half*2./nx-.03,(high-1.6)/ny-.03,.07),tint,bent)
	for v in [[-6.,1.1,.4],[2.4,1.4,-.7],[5.8,.9,1.2]]:g.box(Vector3(v[0],.1,v[1]+.9),Vector3(half*2./nx,.06,1.1),"a39c89",Vector3(.06,v[2],0))
	g.box(Vector3(0,.7,.1),Vector3(half*2.,1.2,.16),"6d5a48")
	for k in 9:g.box(Vector3((k-4)*half*.22,.7,.2),Vector3(half*.2,1.1,.03),"7a4438" if k%2 else "a89a7a")
	b.wall(p,0.,Vector2(half,.3))

# Curved humps in front of the screen with a speaker post at every place.
static func ramps(b,mid,rows,from,to):
	var n=0
	for r in rows:
		var steps=int((to-from)*r/3.1)
		for k in steps:
			var a=lerpf(from,to,(k+.5)/steps)
			var p=mid+Vector2(cos(a),sin(a))*r
			if not b.area.inside(p) or b.area.room(p)<1.5 or b.area.road_gap(p)<1.5:continue
			n+=1
			var yaw=PI*.5-a
			var g=earth(b,p,yaw)
			g.solid(Vector3(0,.03,0),Vector3(3.1,.2,1.7),"7c7449" if n%3 else "857a50",.62,Vector3.ZERO,4)
			if n%2:continue
			var q=off(p,yaw,1.5,.2)
			if not b.open(q,[.2,.2],yaw,.1):continue
			g=at(b,q,yaw)
			g.box(Vector3(0,.08,0),Vector3(.4,.16,.4),"8d8478")
			if n%14==4:g.rod(Vector3(0,.1,0),Vector3(1.,.25,.3),.045,"77736a",1.,5)
			else:
				g.rod(Vector3(0,.1,0),Vector3(0,1.25,0),.045,"77736a",1.,5)
				for s in [-1,1]:
					g.box(Vector3(s*.16,1.15,.05),Vector3(.2,.28,.16),RED if (n/2)%3 else "a39c89")
				b.low(q,yaw,Vector2(.14,.14))

static func booth(b,p,yaw):
	if not room(b,p,yaw,3.3,2.2,.2,"booth"):return
	var g=wood(b,p,yaw)
	g.box(Vector3(0,.08,0),Vector3(7.,.16,4.8),"857e70")
	g.box(Vector3(0,1.5,0),Vector3(6.4,2.8,4.2),"9a8f78")
	g.box(Vector3(0,.55,0),Vector3(6.46,.9,4.26),RED)
	g.box(Vector3(0,3.,0),Vector3(6.9,.2,4.7),"6b6156")
	g.box(Vector3(-1.3,3.7,-.4),Vector3(2.8,1.4,2.6),"a39880")
	g.box(Vector3(-1.3,4.46,-.4),Vector3(3.1,.14,2.9),"5b524a")
	g.box(Vector3(-1.3,3.8,-1.72),Vector3(1.1,.4,.05),"d9c27a")
	# Counter towards the cars, menu board, popcorn cart gone over.
	g.box(Vector3(.8,1.55,2.12),Vector3(3.,1.1,.05),"241f1f")
	g.box(Vector3(.8,.98,2.35),Vector3(3.3,.1,.6),"b0a589")
	for k in 7:g.box(Vector3(-.6+k*.47,2.45,2.55),Vector3(.46,.05,1.),"9a4636" if k%2 else "cfc6ac",Vector3(.35,0,0))
	g.box(Vector3(-2.1,1.7,2.13),Vector3(1.5,1.4,.05),"33302f")
	for k in 5:g.box(Vector3(-2.2+.1*sin(k*3.),2.2-k*.24,2.17),Vector3(.9-.1*(k%3),.08,.02),"cfc6ac")
	for k in 4:P.grime(g,Vector3(k*1.6-3.1,2.9,2.13),Vector3(k*1.6-2.4,2.9,2.13),.9,3,"5f5344")
	g=at(b,p,yaw)
	g.box(Vector3(1.6,3.6,-.6),Vector3(1.4,.9,1.2),"77736a")
	g.box(Vector3(1.6,3.6,.02),Vector3(1.1,.6,.04),"33302f")
	b.wall(p,yaw,Vector2(3.2,2.1))

# ---- the strip ----------------------------------------------------------------
# A wing of rooms: doors along the front, a covered walk, beds and paper inside.
static func motel(b,p,yaw,rooms,no):
	var w=4.3
	var half=Vector2(rooms*w*.5,2.9)
	b.own(p)
	var tint=Color("8f7f68")
	for i in rooms:
		var x=(i+.5)*w-half.x
		var floor_=earth(b,off(p,yaw,x,0),yaw)
		var c=Color(["6d5a4a","5f6660","74573f","66604f"][(i+no)%4])
		for k in 4:floor_.box(Vector3((k%2-.5)*w*.5,.02,(k/2-.5)*half.y),Vector3(w*.5-.03,.05,half.y-.03),c.darkened(.05*((k+i)%3)))
		floor_.box(Vector3(0,.03,half.y+.95),Vector3(w-.04,.07,1.8),"9a9382" if (i+no)%2 else "8f8878")
		# The rest of a room: bed, side table, telly, curtain, luggage.
		var s=1. if i%2 else -1.
		var g=at(b,off(p,yaw,x,0),yaw)
		if (i*3+no)%5!=1:
			g.box(Vector3(s*.95,.28,-1.35),Vector3(1.5,.4,2.),"6b5640",Vector3(0,.12*sin(i*3.+no),0))
			g.box(Vector3(s*.95,.52,-1.35),Vector3(1.44,.16,1.94),["a6957c","7f6f78","6f7f80"][(i+no)%3],Vector3(0,.12*sin(i*3.+no),0))
			g.box(Vector3(s*.95,.64,-2.),Vector3(1.1,.14,.4),"c2b9a2",Vector3(0,.1,.05))
			b.wall(off(p,yaw,x+s*.95,-1.35),yaw,Vector2(.75,1.))
		g.box(Vector3(-s*1.55,.4,-2.35),Vector3(.8,.8,.5),"5f4a38")
		g.box(Vector3(-s*1.55,1.,-2.35),Vector3(.7,.5,.4),"2b2c2e",Vector3(0,.2,.1 if i%3 else 1.2))
		if i%3==0:P.suitcase(g,Vector3(-s*.8,.05,1.2),"7b4f38",Vector3(0,i,0))
		if i%4==2:P.stain(g,Vector3(0,.06,.4),Vector2(1.6,1.2),"4a2320",i)
	# Front with a door per room, back, ends and party walls.
	var doors=[]
	for i in rooms:doors.append((i+.5-.12*(1 if i%2 else -1))/rooms)
	b.ruin(p,yaw,Vector2(-half.x,half.y),half,doors,tint,2.6,.95)
	b.ruin(p,yaw,Vector2(half.x,-half.y),-half,[(floorf(rooms*.5)+.5)/rooms],tint,2.6,1.)
	b.ruin(p,yaw,-half,Vector2(-half.x,half.y),[],tint,2.6)
	b.ruin(p,yaw,half,Vector2(half.x,-half.y),[],tint,2.6)
	for i in range(1,rooms):
		var x=i*w-half.x
		b.ruin(p,yaw,Vector2(x,-half.y),Vector2(x,half.y),[.62] if (i+no)%3==1 else [],tint.darkened(.08),2.)
	# Posts of the walk and what is left of its roof and of the roof behind.
	for i in rooms+1:
		var q=off(p,yaw,i*w-half.x,half.y+1.75)
		var g=at(b,q,yaw)
		g.rod(Vector3.ZERO,Vector3(0,2.6,0),.07,"8d8d80",1.,6)
		b.wall(q,yaw,Vector2(.12,.12))
	var g=wood(b,p,yaw)
	for i in rooms*2:
		var x=(i+.5)*w*.5-half.x
		if (i*5+no)%7<4:g.box(Vector3(x,2.72,half.y+1.),Vector3(w*.5-.04,.08,1.7),RED if (i+no)%3 else "7a5a4a",Vector3(.1,0,.03*sin(i*2.)))
		if (i*3+no)%5<2:g.box(Vector3(x,2.8,-half.y+.6),Vector3(w*.5-.04,.09,1.3),"6b6156",Vector3(-.06,0,.04*sin(i*3.)))
	b.keep(off(p,yaw,0,half.y+2.),Vector2(half.x,2.2),yaw)

# The pool has gone green. Loungers, a ladder and a shoe on the edge.
static func pool(b,p,yaw):
	var g=earth(b,p,yaw)
	for x in range(-5,6):
		for z in [-3.2,3.2]:g.box(Vector3(x*1.15,.05,z),Vector3(1.1,.1,1.1),"a59d8a" if (x+int(z))%3 else "948c7a")
	for z in range(-2,3):
		for x in [-5.75,5.75]:g.box(Vector3(x,.05,z*1.15),Vector3(1.1,.1,1.1),"a59d8a" if z%2 else "948c7a")
	g.box(Vector3(0,.03,0),Vector3(10.4,.04,5.3),"3f5a4c")
	g.box(Vector3(2.4,.045,.3),Vector3(4.6,.03,3.6),"4d6650")
	for k in 9:g.solid(Vector3(sin(k*2.4)*4.2,.07,cos(k*1.7)*1.9),Vector3(.9,.03,.6),["6d7a3e","7f6b3f","5d7048"][k%3],.8,Vector3(0,k,0),7)
	g=at(b,p,yaw)
	for e in [[0,-2.7,10.6,.2],[0,2.7,10.6,.2],[-5.25,0,.2,5.4],[5.25,0,.2,5.4]]:g.box(Vector3(e[0],.12,e[1]),Vector3(e[2],.2,e[3]),"7fa0a4")
	for s in [-.3,.3]:P.tube(g,[Vector3(4.6,.05,2.3+s*0.),Vector3(4.6+s,.9,2.8),Vector3(4.6+s,.9,3.2),Vector3(4.6+s,.1,3.4)],.04,P.CHROME,5)
	P.ring(g,Vector3(-2.,.14,-.8),.5,.15,"b5563c",12)
	for v in [[-4.,4.6,.1],[-1.6,4.7,-.2],[6.9,-1.,1.5]]:
		g.box(Vector3(v[0],.32,v[1]),Vector3(.7,.08,1.5),"c2bba6",Vector3(0,v[2],0))
		g.box(Vector3(v[0]+sin(v[2])*-.9,.6,v[1]-cos(v[2])*.9),Vector3(.7,.7,.07),"c2bba6",Vector3(-.5,v[2],0))
	b.low(p,yaw,Vector2(5.3,2.75))
	b.keep(p,Vector2(6.8,4.4),yaw)

static func neon(b,p,yaw,text,tint="ff6a4a"):
	if not room(b,p,yaw,1.6,.5,.2,"neon"):return
	var g=at(b,p,yaw)
	g.box(Vector3(0,.25,0),Vector3(2.6,.5,.8),"8d8478")
	for s in [-1,1]:g.rod(Vector3(s*.9,.3,0),Vector3(s*.9,6.4,0),.11,"5d5b56",1.,6)
	g.box(Vector3(0,5.5,0),Vector3(4.6,1.5,.35),"2f3a40")
	g.box(Vector3(0,5.5,.19),Vector3(4.4,1.3,.03),"3f4d54")
	g.solid(Vector3(2.5,6.3,0),Vector3(1.9,.3,.5),"c9a23f",.2,Vector3(0,0,-.5),4)
	g.box(Vector3(0,4.3,0),Vector3(2.8,.6,.25),CREAM)
	for k in 7:g.box(Vector3(k*.36-1.1,4.3,.14),Vector3(.2,.3,.02),"4a4038" if (k*3)%7!=2 else CREAM)
	for k in 12:
		var a=k*TAU/12.
		g.solid(Vector3(cos(a)*2.3,5.5+sin(a)*.75,.22),Vector3(.13,.13,.1),"e8c877" if k%3 else "5b564e",.9,Vector3.ZERO,6)
	b.wall(p,yaw,Vector2(1.3,.4))
	var label=Label3D.new()
	b.arena.add_child(label)
	label.font=preload("res://old/BarlowCondensed-ExtraBold.ttf")
	label.font_size=96
	label.pixel_size=.0125
	label.modulate=Color(tint)
	label.text=text
	label.rotation.y=yaw
	label.position=Vector3(p.x,5.5,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,.24)

# A railcar diner: rounded chrome ends, a red band, stools seen through glass.
static func diner(b,p,yaw):
	if not room(b,p,yaw,6.2,2.2,.2,"diner"):return
	var g=wood(b,p,yaw)
	g.box(Vector3(0,.25,0),Vector3(12.,.5,3.8),"7d776b")
	g.box(Vector3(0,1.05,0),Vector3(11.,1.1,3.7),"a7a79c")
	g.box(Vector3(0,2.5,0),Vector3(11.,.5,3.7),"b3b2a6")
	g.solid(Vector3(0,3.,0),Vector3(11.6,.55,4.),"8f9088",.82,Vector3.ZERO,4)
	for s in [-1,1]:
		g.solid(Vector3(s*5.5,1.5,0),Vector3(1.9,2.5,3.7),"a7a79c",1.,Vector3.ZERO,12)
		g.solid(Vector3(s*5.5,3.,0),Vector3(2.1,.5,4.),"8f9088",.8,Vector3.ZERO,12)
		for y in [.7,1.,1.3]:g.box(Vector3(0,y,s*1.87),Vector3(11.,.09,.04),"d0cfc2" if y!=1. else RED)
		g.box(Vector3(0,2.52,s*1.88),Vector3(11.,.24,.04),RED)
		for k in 8:
			var x=k*1.3-4.55
			if s>0 and k==4:continue
			g.box(Vector3(x,1.95,s*1.82),Vector3(1.12,.72,.05),"3d5359" if (k*3+int(s))%5 else "20282b")
			g.box(Vector3(x+.65,1.95,s*1.86),Vector3(.1,.8,.06),"b3b2a6")
	g.box(Vector3(.65,1.45,1.9),Vector3(1.,2.,.06),"5b3a30")
	g.box(Vector3(.65,.2,2.5),Vector3(1.8,.3,1.),"8d8478")
	# Sign on the roof, one letter plate hanging.
	g=at(b,p,yaw)
	for k in 5:
		g.box(Vector3(k*1.2-2.4,3.9-(.25 if k==3 else 0.),.2),Vector3(1.,1.1,.16),"8f3d2c" if k%2 else "c9a23f",Vector3(0,0,.35 if k==3 else 0.))
		g.rod(Vector3(k*1.2-2.4,3.2,.1),Vector3(k*1.2-2.4,3.7,.1),.05,P.IRON,1.,4)
	g.box(Vector3(-4.,3.6,-.6),Vector3(1.5,.8,1.3),"77736a")
	P.scab(g,Vector3(2.8,3.3,.4),1.6,.5,"6f4a34",3)
	b.wall(p,yaw,Vector2(6.3,1.95))
	b.keep(off(p,yaw,.65,3.4),Vector2(1.6,1.6),yaw)
	light(b,"flood",off(p,yaw,-6.9,1.4),yaw)

# ---- caravans -----------------------------------------------------------------
static func caravan(g,n):
	var coat=Color(["b0a78e","9aa39a","a8937a","8f9a86"][n%4])
	var band=["8f5a3c","5b7378","7a8050","94503c"][n%4]
	g.solid(Vector3(0,1.45,0),Vector3(6.,1.9,2.4),coat,.98,Vector3.ZERO,4)
	g.solid(Vector3(0,2.5,0),Vector3(5.9,.3,2.35),coat.lightened(.08),.86,Vector3.ZERO,4)
	g.box(Vector3(0,1.02,0),Vector3(6.04,.34,2.44),band)
	g.box(Vector3(0,.52,0),Vector3(5.6,.14,2.1),"4b4a46")
	for s in [-1,1]:
		g.rod(Vector3(-.35,.36,s*1.05),Vector3(-.35,.36,s*1.2),.36,"2b292a",1.,12)
		for x in [-2.2,1.9]:
			g.box(Vector3(x,1.72,s*1.21),Vector3(1.1,.6,.04),"2f3d42" if n%3 else "4d4038")
			g.box(Vector3(x,1.72,s*1.23),Vector3(.05,.6,.03),coat)
			g.box(Vector3(x,1.36,s*1.24),Vector3(1.2,.06,.08),"6b6156")
	g.box(Vector3(.4,1.35,1.22),Vector3(.8,1.6,.05),"6b5a48")
	g.box(Vector3(.4,.2,1.6),Vector3(.9,.26,.5),"77736a")
	for s in [-.6,.6]:g.rod(Vector3(3.,.5,s),Vector3(4.2,.45,0),.05,"4b4a46",1.,5)
	g.solid(Vector3(3.6,.75,0),Vector3(.4,.7,.4),"8f3d2c",.95,Vector3.ZERO,9)
	P.ring(g,Vector3(-1.6,2.75,.2),.35,.05,"6b6156",8)
	P.scab(g,Vector3(1.2,2.67,-.2),1.4,.5,"7a5a44",n)
	# Awning on poles, a mat, two chairs.
	if n%2==0:
		for k in 5:g.box(Vector3(-2.3+k*.66,2.24,2.25),Vector3(.64,.04,2.1),band if k%2 else "c2b99f",Vector3(.16,0,.02*sin(k*3.)))
		for x in [-2.6,.65]:g.rod(Vector3(x,0,3.2),Vector3(x,2.1,3.2),.035,"8d8d80",1.,4)
		g.box(Vector3(-1.,.02,2.4),Vector3(3.,.03,1.7),"5d6b52")
	for k in 2:
		g.box(Vector3(-1.7+k*1.3,.4,2.3),Vector3(.5,.05,.5),"7a5a4a",Vector3(0,k*2.,0))
		g.box(Vector3(-1.7+k*1.3,.66,2.05),Vector3(.5,.5,.05),"7a5a4a",Vector3(-.2,k*.4,0))

static func camp(b,v,n):
	var p=Vector2(v[0],v[1])
	var yaw=deg_to_rad(v[2])
	if not room(b,p,yaw,3.2,1.4,.3,"caravan"):return
	lay(b,"caravan %d"%(n%4),func(g):caravan(g,n%4),p,yaw,"shells")
	b.wall(p,yaw,Vector2(3.05,1.25))
	if n%2==0:b.keep(off(p,yaw,-.8,2.6),Vector2(2.2,1.2),yaw)

# ---- scrapyard ------------------------------------------------------------------
# One flattened car.
static func pressed(g,y,k,turn=0.):
	var coat=Color(COATS[k%6]).darkened(.12)
	var h=.62+.1*sin(k*2.)
	g.solid(Vector3(.1*sin(k*3.),y+h*.5,.06*cos(k*5.)),Vector3(4.3,h,1.95),coat,.94,Vector3(.03*sin(k*1.7),turn,.03*sin(k*2.3)),8)
	g.box(Vector3(-.3+.1*sin(k*3.),y+h*.82,0),Vector3(2.1,h*.5,1.7),"1f2426",Vector3(.03*sin(k*1.7),turn,0))
	g.solid(Vector3(-.3,y+h+.1,0),Vector3(1.9,.14,1.55),coat.lightened(.06),.9,Vector3(.05*sin(k*2.),turn,.06),5)
	for s in [-1,1]:
		g.box(Vector3(s*2.12,y+h*.45,0),Vector3(.12,.2,1.8),"77736a",Vector3(0,turn+.05*s,.04))
		if (k+int(s))%3:g.rod(Vector3(s*1.35,y+.25,.98),Vector3(s*1.35,y+.25,1.08),.3,"2b292a",1.,9)
	g.solid(Vector3(1.1*sin(k*4.),y+h*.6,1.),Vector3(1.1,.34,.04),"6f4a34",.7,Vector3(0,turn,0),6)
	return h+.06

static func piled(g,n,k):
	var y=.02
	for i in n:y+=pressed(g,y,k*3+i*2+n,.08*sin(i*3.+k))

static func pile(b,p,yaw,n,k,margin=.05):
	if not b.open(p,[2.2,1.],yaw,margin):return false
	lay(b,"pile %d %d"%[n,k%4],func(g):piled(g,n,k%4),p,yaw)
	b.wall(p,yaw,Vector2(2.25,1.05))
	return true

# A row of piles between two points, with places to slip through.
static func stacks(b,v):
	var a=Vector2(v[0],v[1])
	var c=Vector2(v[2],v[3])
	var way=a.direction_to(c)
	var n=int(a.distance_to(c)/v[4])
	for k in n:
		if k%4==v[5]:continue
		var p=a+way*(k+.5)*a.distance_to(c)/n
		var yaw=-way.angle()+(0. if v[4]>3. else PI*.5)+b.rng.randf_range(-.06,.06)
		# Lower between the camera and the ground behind it.
		pile(b,p,yaw,(1 if k%3 else 2)+int(v[6]),k+int(v[0]))

static func magnet(b,p,yaw):
	if not room(b,p,yaw,2.4,2.8,.1,"magnet"):return
	var g=at(b,p,yaw)
	for s in [-1,1]:
		g.solid(Vector3(s*1.5,.55,0),Vector3(.9,1.1,5.),"33302f",.86,Vector3.ZERO,8)
		for k in 4:g.rod(Vector3(s*1.97,.5,k*1.2-1.8),Vector3(s*2.,.5,k*1.2-1.8),.36,"5d5b56",1.,10)
	g.solid(Vector3(0,1.35,0),Vector3(2.4,.5,2.4),"5d5b56",1.,Vector3.ZERO,14)
	g.box(Vector3(.1,2.4,-1.),Vector3(2.8,1.7,3.2),"b1833c")
	g.box(Vector3(.1,2.5,-2.7),Vector3(2.9,1.4,.5),"4b4a46")
	g.box(Vector3(-.9,2.7,1.2),Vector3(1.1,2.1,1.4),"b1833c")
	g.box(Vector3(-.9,2.95,1.92),Vector3(.9,1.2,.04),"2f3d42")
	P.truss(g,Vector3(.7,2.9,.6),Vector3(.7,9.4,6.6),.8,11,"8f6a30",.06)
	for s in [-.3,.3]:g.rod(Vector3(.7+s,9.4,6.6),Vector3(.1,3.4,-2.2),.025,"232226",1.,3)
	g.rod(Vector3(.7,9.3,6.6),Vector3(.7,5.,6.7),.035,"232226",1.,4)
	g.solid(Vector3(.7,4.8,6.7),Vector3(1.9,.4,1.9),"4b4a46",.9,Vector3(.04,0,.06),14)
	# It still holds the last car.
	var old=P.turn(g,Vector3(.7,3.6,6.7),Vector3(.12,.5,.1))
	pressed(g,0.,4)
	g.frame=old
	P.hazard(g,Vector3(.1,1.7,-2.98),2.6,.3,7)
	b.wall(p,yaw,Vector2(2.,2.6))

static func crusher(b,p,yaw):
	if not room(b,p,yaw,3.9,2.1,.1,"crusher"):return
	var g=at(b,p,yaw)
	g.box(Vector3(0,.5,0),Vector3(7.4,1.,3.6),"5d6b63")
	for x in [-3.4,3.4]:
		for z in [-1.6,1.6]:g.box(Vector3(x,2.,z),Vector3(.4,4.,.4),"4f5c56")
	g.box(Vector3(0,3.2,0),Vector3(7.2,.7,3.6),"b1833c",Vector3(0,0,.03))
	P.hazard(g,Vector3(0,3.2,1.84),6.8,.5,13)
	for x in [-2.6,2.6]:g.rod(Vector3(x,3.4,0),Vector3(x,4.8,0),.22,P.CHROME,1.,9)
	g.box(Vector3(0,4.8,0),Vector3(6.4,.5,1.),"4f5c56")
	g.frame=g.frame*Transform3D(Basis.IDENTITY,Vector3(-.4,1.,0))
	pressed(g,0.,7)
	pressed(g,.7,2,.1)
	b.wall(p,yaw,Vector2(3.8,1.9))
	# Cubes that came out of it.
	for v in [[5.4,.4,0],[5.6,2.,1],[6.9,1.,2],[5.7,1.2,3]]:
		var q=off(p,yaw,v[0],v[1])
		if v[2]<3 and not b.open(q,[.6,.6],yaw,.0):continue
		g=at(b,q,yaw+v[2]*.4)
		var up=1.15 if v[2]==3 else 0.
		g.box(Vector3(0,.55+up,0),Vector3(1.1,1.1,1.1),Color(COATS[v[2]]).darkened(.2))
		for k in 7:g.box(Vector3(.56*sin(k*2.),.2+k*.13+up,.56*cos(k*2.)),Vector3(.5,.09,.3),COATS[(k+v[2])%6],Vector3(.2*k,k,.3))
		if v[2]<3:b.wall(q,yaw+v[2]*.4,Vector2(.6,.6))

# ---- roads ---------------------------------------------------------------------
# Edge lines, a guard rail in the middle with gaps torn into it, and arrows.
static func highway(b,plan):
	for r in b.area.roads.slice(0,2):
		var lane=b.area.Lane.new(r.points)
		var inner=1. if r.name.ends_with("North") else -1.
		var n=int(lane.hi/2.6)
		for k in n:
			var x=(k+.5)*lane.hi/n
			for s in [-1,1]:
				var q=lane.at(x,s*(r.half-.42))
				if (k*5+int(s))%13==0 or b.area.roads.any(func(o):return not is_same(o,r) and b.gap_to(o,q)<.6):continue
				var d=lane.dir(x)*1.3
				var lean=atan2(b.area.height(q+d)-b.area.height(q-d),2.6)
				earth(b,q,lane.yaw(x),b.area.height(q)).box(Vector3(0,.014,0),Vector3(lane.hi/n-.05,.016,.13),"c9a95a" if s==inner else "bdb6a2",Vector3(0,0,lean))
			if inner<0.:continue
			# The rail stands in the middle of the median.
			var q=lane.at(x,inner*(r.half+2.8))
			var yaw=lane.yaw(x)
			if (k%9)>5 or b.area.road_gap(q)<1.6 or not b.open(q,[1.3,.2],yaw,.1):continue
			if b.area.height(q)<-.2:continue
			var bent=.1*sin(k*2.3) if k%5==2 else 0.
			var g=at(b,q,yaw,b.area.height(q))
			g.box(Vector3(-1.2,.35,0),Vector3(.12,.8,.16),"5d5b56")
			for y in [.5,.66]:g.box(Vector3(0,y,.08),Vector3(2.62,.13,.07),"9a978c" if (k+int(y*10.))%4 else "7d6350",Vector3(bent,bent,0))
			b.low(q,yaw,Vector2(1.3,.14))

# The evacuation that never moved again: vehicles pulled over on the shoulders,
# doors open, luggage between them. One lane stays free in both directions.
static func jam(b,r,side,skip):
	var lane=b.area.Lane.new(r.points)
	var x=14.
	var k=0
	while x<lane.hi-10.:
		k+=1
		var p=lane.at(x,side*(r.half-.2))
		var yaw=lane.yaw(x)+b.rng.randf_range(-.09,.09)+(.22 if k%5==3 else 0.)
		x+=b.rng.randf_range(8.5,12.)
		if (k+skip)%4==0 or p.length()<11.:continue
		var row=[["car",COATS[k%6]],["hulk"],["car",COATS[(k+2)%6]],["fleet",[2,4,0][k%3]],["car",COATS[(k+4)%6],true]][(k+skip)%5]
		if not b.add(row,p,yaw,.15):continue
		var q=lane.at(x-4.,side*(r.half+2.2))
		b.add([["bag"],["bodies"],["papers"],["cone"],["bag"]][k%5],q,yaw+k,.1)

# Direction board across one carriageway, on posts beyond the tar.
static func gantry(b,name,x,texts):
	for r in b.area.roads:
		if r.name!=name:continue
		var lane=b.area.Lane.new(r.points)
		var p=lane.at(x)
		var yaw=lane.yaw(x)-PI*.5
		yaw=yaw if cos(yaw)>0. else yaw+PI
		var wide=r.half+1.5
		var g=at(b,p,yaw)
		for s in [-1,1]:
			g.box(Vector3(s*wide,.3,0),Vector3(.9,.6,.9),"8d8478")
			g.rod(Vector3(s*wide,.4,0),Vector3(s*wide,6.4,0),.17,"77736a",1.,8)
			b.wall(off(p,yaw,s*wide,0),yaw,Vector2(.4,.4))
		P.truss(g,Vector3(-wide,6.1,0),Vector3(wide,6.1,0),.6,10,"77736a",.05)
		for i in texts.size():
			var u=(i-(texts.size()-1)*.5)*4.2
			g.box(Vector3(u,6.2,.42),Vector3(3.9,1.7,.08),"4d6a55")
			g.box(Vector3(u,6.2,.47),Vector3(3.7,1.5,.02),"3f5b48")
			var label=Label3D.new()
			b.arena.add_child(label)
			label.font=preload("res://old/BarlowCondensed-ExtraBold.ttf")
			label.font_size=60
			label.pixel_size=.011
			label.modulate=Color("d8d2bd")
			label.text=texts[i]
			label.rotation.y=yaw
			label.position=Vector3(p.x,6.2,p.y)+Basis(Vector3.UP,yaw)*Vector3(u,0,.5)
		return

# Weighbridge: a steel plate in the road, a dial and a bar.
static func scale(b,p,yaw):
	var g=at(b,p,yaw)
	g.box(Vector3(0,.02,0),Vector3(3.4,.05,9.4),"6d6f69")
	for k in 9:g.box(Vector3(0,.05,k*1.1-4.4),Vector3(3.3,.02,.08),"55574f")
	for s in [-1,1]:g.box(Vector3(s*1.8,.05,0),Vector3(.14,.1,9.6),"b1833c")
	var q=off(p,yaw,-5.2,1.)
	if not b.open(q,[.7,.5],yaw,.1):return
	g=at(b,q,yaw)
	g.rod(Vector3.ZERO,Vector3(0,2.5,0),.1,"5d5b56",1.,6)
	g.rod(Vector3(0,2.9,-.08),Vector3(0,2.9,.08),.75,CREAM,1.,18)
	P.ring(g,Vector3(0,2.9,.1),.75,.06,RED,18,Vector3.BACK)
	g.rod(Vector3(0,2.9,.12),Vector3(.4,3.3,.12),.035,"33302f",.4,4)
	b.wall(q,yaw,Vector2(.3,.3))

# A roadblock where a road leaves: concrete blocks, a police sign, flares.
static func gate(b,v):
	var near=b.area.near_road(v,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var wide=near.half+1.
	for s in [-1,1]:
		var q=off(near.p,yaw,s*(wide+.5),0)
		if not b.open(q,[.6,1.6],yaw,.0):continue
		var g=wood(b,q,yaw)
		g.box(Vector3(0,.55,0),Vector3(1.1,1.1,3.2),"8b867a")
		g.box(Vector3(0,.12,0),Vector3(1.5,.24,3.4),"7d776b")
		g=at(b,q,yaw)
		P.hazard(g,Vector3(0,.7,1.63),1.,.5,5)
		g.rod(Vector3(0,1.1,.8),Vector3(0,2.9,.8),.05,"77736a",1.,5)
		g.solid(Vector3(0,2.9,.86),Vector3(1.,.05,1.),RED,1.,Vector3(PI*.5,0,0),8)
		g.box(Vector3(0,2.9,.9),Vector3(.7,.18,.02),"d8d2bd")
		b.wall(q,yaw,Vector2(.7,1.7))
	light(b,"flood",off(near.p,yaw,wide+2.,.6),yaw+PI)

# ---- edges -----------------------------------------------------------------------
# Chain link around the depot and the yard, ranch fence elsewhere. Behind them
# dry fields run on, with hay, poles and the odd tree.
static func edge(b):
	var land=b.area.shapes[0]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if b.area.inside((a+c)*.5+out*2.):out=-out
		var span=a.distance_to(c)
		var name=b.area.district((a+c)*.5-out*3.).name
		var n=maxi(1,roundi(span/2.8))
		for k in n:
			var w=span/n
			var p=a+way*(k+.5)*w+out*.4
			if b.area.road_gap(p)<1.2 or b.area.entries.any(func(e):return e.distance_to(p)<3.6):continue
			var yaw=-way.angle()
			if name=="SCRAPYARD":
				# Sheets of old roofing.
				var g=wood(b,p,yaw)
				var h=(1.3 if out.y>.3 else 2.4)-.25*absf(sin(k*2.1))
				for j in 4:g.box(Vector3((j-1.5)*w*.25,h*.5,.02*(j%2)),Vector3(w*.25-.02,h-.12*((j*3+k)%3),.07),["6b5a4c","7a4a38","66706c","80705a"][(j+k*3)%4],Vector3(0,0,.025*sin(j*2.+k)))
				if k%4==1:g.box(Vector3(.3,h+.1,.1),Vector3(.9,.6,.05),"8f6a30",Vector3(0,0,.3))
			elif name=="TANK FARM":
				var g=at(b,p,yaw)
				g.rod(Vector3(-w*.5,0,0),Vector3(-w*.5,2.4,0),.06,"74776f",1.,5)
				for y in [.12,2.3]:g.rod(Vector3(-w*.5,y,0),Vector3(w*.5,y,0),.035,"8b8d84",1.,4)
				for j in 7:
					var x=(j/7.-.5)*w
					g.rod(Vector3(x,.12,0),Vector3(x+w/7.,2.3,0),.013,"82857c",1.,3)
					g.rod(Vector3(x+w/7.,.12,0),Vector3(x,2.3,0),.013,"82857c",1.,3)
				if k%6==2:
					g.box(Vector3(0,1.5,.06),Vector3(.9,.7,.03),"c9a23f")
					g.solid(Vector3(0,1.5,.09),Vector3(.4,.5,.02),"7a2a1f",.1,Vector3.ZERO,4)
			else:
				var g=wood(b,p,yaw)
				if (k*7+i)%9==4:P.rock(earth(b,p),Vector3.ZERO,Vector3(1.2,.8,1.),"857a68",k)
				else:
					g.box(Vector3(-w*.5,.6,0),Vector3(.16,1.25,.16),"6d5c48")
					for y in [.5,.95]:
						if (k*3+int(y*4.)+i)%7:g.box(Vector3(0,y,.05),Vector3(w,.15,.06),"7f6c54",Vector3(0,0,.03*sin(k*3.+y)))
		for row in 7:
			var m=int(span/(2.3+row*.7))
			for k in m:
				var p=a+way*(k+b.rng.randf_range(.1,.9))*span/maxi(1,m)+out*(2.8+row*4.6+b.rng.randf_range(0.,3.6))
				if b.area.edge_gap(p)<2. or b.area.road_gap(p)<3. or b.area.laid(p):continue
				var h=b.rng.randf()
				if h<(.62 if row<2 else .3):Dawn.shrub(b,p)
				elif h<.66 and h>.62 and row>1:lay(b,"bale %d"%(k%2),func(g):g.rod(Vector3(-.7,.75,0),Vector3(.7,.75,0),.75,"9a854f",1.,12),p,b.rng.randf()*3.)
				elif h<.94 and row>0:Dawn.tree(b,p,b.rng.randf_range(3.,4.6) if out.y<.3 else 2.4)
				elif h>.95 and row==0:P.rock(earth(b,p),Vector3.ZERO,Vector3(1.2,.7,.9),"857a68",k)

static func furnish(b,plan):
	Dawn.weeds(b)
	load("res://old/area_fill_town.gd").furnish(b,plan)
	apron(b,PackedVector2Array(plan.PLAZA.map(func(q):return Vector2(q[0],q[1]))))
	canopy(b,Vector2(12,-24),[-4.1,4.1],[-6.4,0.,6.4],Vector2(8.6,9.),4.7,RED,false)
	canopy(b,Vector2(-20,-27),[0.],[-9.,-3.,3.,9.],Vector2(4.6,11.6),5.6,BLUE,true)
	totem(b,Vector2(39.6,4.4),0.)
	for v in plan.TRUCKS:
		bay(b,Vector2(v[1],v[2]),deg_to_rad(v[3]),int(absf(v[2])))
		Dawn.machine(b,v[0],Vector2(v[1],v[2]),deg_to_rad(v[3]),v[4],v[5])
	for v in plan.TANKS:Dawn.tank(b,Vector2(v[0],v[1]),v[2]==9,v[2]%3)
	for v in plan.SPHERES:sphere(b,Vector2(v[0],v[1]),v[2])
	rack(b,Vector2(plan.RACK[0],plan.RACK[1]),deg_to_rad(plan.RACK[2]))
	flare(b,Vector2(113,-97))
	for v in plan.DYKES:dyke(b,v[1],v[0])
	for v in plan.PIPES:Dawn.pipe(b,Vector2(v[0],v[1]),Vector2(v[2],v[3]))
	plan.relief.dress(b)
	screen(b,Vector2(-80,-102),11.6,8.4)
	booth(b,Vector2(-80,-58.5),PI)
	motel(b,Vector2(-2,78),PI,8,0)
	motel(b,Vector2(-24.4,67.6),PI*.5,4,2)
	pool(b,Vector2(-5,64),0.)
	neon(b,Vector2(-14,32.6),0.,"MOTEL")
	diner(b,Vector2(20,56.4),PI)
	neon(b,Vector2(28,32.4),0.,"DINER","ffc45a")
	for i in plan.CAMPERS.size():camp(b,plan.CAMPERS[i],i)
	magnet(b,Vector2(76,76),.7)
	crusher(b,Vector2(58,76),.12)
	for v in plan.HEAPS:stacks(b,v)
	highway(b,plan)
	jam(b,b.area.roads[0],-1.,1)
	jam(b,b.area.roads[1],1.,2)
	gantry(b,"Interstate North",60.,["LAST FILL","EXIT 9"])
	gantry(b,"Interstate South",236.,["TOLLWAY 40"])
	scale(b,Vector2(6,-84),0.)
	for v in plan.SHUT:gate(b,Vector2(v[0],v[1]))
	for v in plan.DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	Pine.wires(b,b.area.roads[3],[Vector2(900,900),Vector2(900,900)])
	# The film people never saw the end of. Cars stand between the rows.
	for v in plan.CARS:
		var p=Vector2(v[0],v[1])
		if b.open(p,[1.2,2.5],deg_to_rad(v[2]),.2):b.arena.car(p,deg_to_rad(v[2]),v[3]) if v.size()>3 else b.put(["hulk"],p,deg_to_rad(v[2])+PI*.5)
		else:b.missed.append(["car",p])
	ramps(b,Vector2(-80,-102),[17.,24.,31.,38.],PI*.5-.86,PI*.5+.82)
	load("res://old/area_fill_town.gd").finish(b,plan)
