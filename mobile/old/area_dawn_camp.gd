extends RefCounted
# The outer plots of Dawn Field: terminal, missile battery, triage track and
# barracks, with the kerbs, fences and paint that bound every hard surface.
# With a yaw of 0 local x runs to the right and z towards the camera.
const D=preload("res://old/area_dawn_parts.gd")
const P=preload("res://old/landmark_parts.gd")
const Garage=preload("res://old/garage.gd")
const K=preload("res://old/area_modern.gd")
const Geo=preload("res://old/geometry.gd")
const STEEL="6d7472"
const WHITE="cfcbbd"
const AMBER="ffb23e"
const CASES=["7d3b34","2f4a5c","3b3d40","8a6a3a","4d5e4a","6b4a66","a08a62"]
const DIGITS={"0":[0,1,2,4,5,6],"1":[2,5],"2":[0,2,3,4,6],"3":[0,2,3,5,6],"4":[1,2,3,5],"5":[0,1,3,5,6],"6":[0,1,3,4,5,6],"8":[0,1,2,3,4,5,6],"9":[0,1,2,3,5,6]}

# ---- edges of plots --------------------------------------------------------
# What a floor list says at a point. Later entries lie on top of earlier ones.
class Floors:
	var rows=[]
	func _init(list):
		for d in list:
			var poly=PackedVector2Array(d.poly.map(func(q):return Vector2(q[0],q[1])))
			var box=Rect2(poly[0],Vector2.ZERO)
			for p in poly:box=box.expand(p)
			rows.append([box,poly,d.pattern])
	func soft(p):
		var out=0
		for r in rows:
			if r[0].has_point(p) and Geometry2D.is_point_in_polygon(p,r[1]):out=r[2]
		return out in [0,5]

# Concrete kerb stones wherever a paved plot ends at grass or gravel.
static func curbs(b,list,all_):
	var floors=Floors.new(all_)
	for d in list:
		var poly=PackedVector2Array(d.poly.map(func(q):return Vector2(q[0],q[1])))
		for i in poly.size():
			var a=poly[i]
			var c=poly[(i+1)%poly.size()]
			var way=a.direction_to(c)
			var n=maxi(1,roundi(a.distance_to(c)/1.8))
			var w=a.distance_to(c)/n
			for k in n:
				var p=a+way*(k+.5)*w
				if b.area.road_gap(p)<.3 or not b.area.inside(p) or b.area.height(p)!=0. or b.rng.randf()<.05:continue
				var o=way.orthogonal()*.7
				if Geometry2D.is_point_in_polygon(p+o,poly):o=-o
				if not floors.soft(p+o):continue
				var g=D.earth(b,p,-way.angle()+b.rng.randf_range(-.02,.02))
				g.box(Vector3(0,.05,0),Vector3(w-.05,.15,.24),Color("a59f90").darkened(b.rng.randf()*.22))

# Fences and barriers along a line. Panels near a gap point, at a road or run
# down by the horde are left out, so no plot is ever shut.
static func bound(b,kind,line,gaps):
	var wide={"palisade":2.6,"mesh":3.,"jersey":2.5,"rail":3.,"tape":3.}[kind]
	for i in line.size()-1:
		var a=Vector2(line[i][0],line[i][1])
		var c=Vector2(line[i+1][0],line[i+1][1])
		var n=maxi(1,roundi(a.distance_to(c)/wide))
		var w=a.distance_to(c)/n
		var yaw=-(c-a).angle()
		for k in n:
			var p=a.lerp(c,(k+.5)/n)
			if b.area.road_gap(p)<1.3 or not b.area.inside(p):continue
			if gaps.any(func(q):return Vector2(q[0],q[1]).distance_to(p)<2.9):continue
			if not b.open(p,[w*.5-.25,.15],yaw,.02):continue
			panel(b,kind,p,yaw,w,b.rng.randf()<.06)

static func panel(b,kind,p,yaw,w,down):
	var g=D.at(b,p,yaw)
	match kind:
		"palisade":
			if down:
				g.box(Vector3(0,.09,1.),Vector3(w,.05,2.1),STEEL,Vector3(.04,.1,0))
				for j in 6:g.box(Vector3((j-2.5)*w/6.,.14,1.),Vector3(.12,.05,2.2),"596160",Vector3(.04,.1,0))
				return
			g.box(Vector3(-w*.5,1.25,0),Vector3(.13,2.5,.13),"4e5554")
			for y in [.45,1.95]:g.box(Vector3(0,y,0),Vector3(w,.08,.06),"4e5554")
			var n=int(w/.33)
			for j in n:
				var x=((j+.5)/n-.5)*w
				g.box(Vector3(x,1.2,.05),Vector3(.13,2.2,.035),STEEL if j%2 else "79807b")
				g.rod(Vector3(x,2.3,.05),Vector3(x,2.55,.1),.05,"79807b",.2,3)
			b.wall(p,yaw,Vector2(w*.5,.16))
		"mesh":
			if down:
				g.box(Vector3(0,.1,.9),Vector3(w,.04,1.8),"6d6f68",Vector3(.05,.06,0))
				return
			g.rod(Vector3(-w*.5,0,0),Vector3(-w*.5,2.2,0),.055,"74776f",1.,5)
			for y in [.1,2.15]:g.rod(Vector3(-w*.5,y,0),Vector3(w*.5,y,0),.03,"8b8d84",1.,3)
			for j in 7:
				var x=(j/7.-.5)*w
				g.rod(Vector3(x,.1,0),Vector3(x+w/7.,2.15,0),.013,"82857c",1.,3)
				g.rod(Vector3(x+w/7.,.1,0),Vector3(x,2.15,0),.013,"82857c",1.,3)
			b.wall(p,yaw,Vector2(w*.5,.14))
		"jersey":
			var s=K.cast(b,p,yaw+(.35 if down else 0.))
			s.box(Vector3(0,.14,0),Vector3(w-.08,.28,.62),"8b867a")
			s.box(Vector3(0,.55,0),Vector3(w-.08,.62,.26),"969085")
			s.box(Vector3(0,.72,.14),Vector3(w*.4,.16,.02),"b1833c")
			b.low(p,yaw,Vector2(w*.5,.3))
		"rail":
			g.rod(Vector3(-w*.5,0,0),Vector3(-w*.5,.95,0),.05,WHITE,1.,5)
			if down:return
			for y in [.5,.95]:g.rod(Vector3(-w*.5,y,0),Vector3(w*.5,y,0),.045,WHITE,1.,5)
			b.low(p,yaw,Vector2(w*.5,.1))
		"tape":
			g.rod(Vector3(-w*.5,0,0),Vector3(-w*.5,1.1,0),.04,"b1833c",1.,4)
			if down:return
			for j in 6:g.box(Vector3(((j+.5)/6.-.5)*w,.92-.05*sin((j+.5)*PI/6.),0),Vector3(w/6.,.09,.015),"d1b03a" if j%2 else "2b2a28")

# ---- paint and drains --------------------------------------------------------
static func bays(b,p,yaw,n,wide=3.,deep=5.2):
	for k in n+1:D.stripe(b,D.off(p,yaw,(k-n*.5)*wide,0),yaw+PI*.5,deep*.5,.08,D.PAINT,.12)
	D.stripe(b,D.off(p,yaw,0,-deep*.5),yaw,n*wide*.5,.08,D.PAINT,.12)

static func hatch(b,p,yaw,hx,hz,tint="b99a3f"):
	for s in [-1,1]:
		D.stripe(b,D.off(p,yaw,0,s*hz),yaw,hx,.08,tint,.08)
		D.stripe(b,D.off(p,yaw,s*hx,0),yaw+PI*.5,hz,.08,tint,.08)
	var n=int(hx*2./1.5)
	for k in n:D.stripe(b,D.off(p,yaw,((k+.5)/n-.5)*hx*2.,0),yaw+PI*.25,hz*1.05,.09,tint,.1)

static func arrow(b,p,yaw):
	D.stripe(b,D.off(p,yaw,0,-.5),yaw+PI*.5,1.3,.12,D.PAINT,.05)
	for s in [-1,1]:D.stripe(b,D.off(p,yaw,s*.42,.95),yaw+PI*.5-s*.75,.62,.12,D.PAINT,0.)

static func drain(b,p,yaw,long):
	var g=D.at(b,p,yaw)
	var n=int(long/1.2)
	for k in n:
		var x=((k+.5)/n-.5)*long
		g.box(Vector3(x,.02,0),Vector3(1.14,.03,.42),"5a5852")
		for j in 5:g.box(Vector3(x+(j-2)*.21,.04,0),Vector3(.09,.02,.34),"2b2a2b")

static func manhole(b,p):
	var g=D.at(b,p)
	g.solid(Vector3(0,.02,0),Vector3(1.05,.04,1.05),"57544e",1.,Vector3.ZERO,12)
	g.solid(Vector3(0,.04,0),Vector3(.86,.03,.86),"3f3d3c",1.,Vector3.ZERO,12)

static func glyphs(g,text,at_,s,tint):
	for i in text.length():
		if not DIGITS.has(text[i]):continue
		for v in DIGITS[text[i]]:
			var q=[[0,.5,.6,.14],[-.24,.25,.14,.6],[.24,.25,.14,.6],[0,0,.6,.14],[-.24,-.25,.14,.6],[.24,-.25,.14,.6],[0,-.5,.6,.14]][v]
			g.box(at_+Vector3((i-(text.length()-1)*.5)*s*.95+q[0]*s,q[1]*s,0),Vector3(q[2]*s,q[3]*s,.05),tint)

# ---- passenger terminal --------------------------------------------------------
static func suitcase(g,p,yaw,k,lying=false):
	var c=Color(CASES[k%7])
	var s=Vector3(.62,.44,.26) if not lying else Vector3(.62,.24,.44)
	g.box(p+Vector3(0,s.y*.5,0),s,c,Vector3(0,yaw,0))
	g.box(p+Vector3(0,s.y+.03,0),Vector3(.2,.05,.05),"26252a",Vector3(0,yaw,0))

# A long glass hall without its roof: counters, belt, seats, departure board.
# Doors stand open on both sides, so it is a way through and not a dead end.
static func terminal(b,p,yaw,half):
	var bay=half.x*2./8.
	for s in [-1,1]:
		for i in 8:
			var x=-half.x+bay*(i+.5)
			var gate=i in ([2,5] if s<0 else [1,3,6])
			var q=D.off(p,yaw,x,s*half.y)
			var g=K.cast(b,q,yaw)
			if gate:
				g.box(Vector3(0,3.45,0),Vector3(bay,.34,.4),"4d5a5e")
				g.box(Vector3(0,3.45,.22),Vector3(1.7,.24,.03),"b99a3f")
				for t in [-1,1]:
					g.box(Vector3(t*bay*.36,1.6,0),Vector3(bay*.22,3.2,.1),"8fa5a3" if (i+t)%2 else "59696c")
					D.wall(b,q,yaw,t*bay*.4,0,bay*.1,.2)
				continue
			g.box(Vector3(0,.42,0),Vector3(bay,.84,.34),"b3ada0" if i%2 else "a9a395")
			g.box(Vector3(0,.88,0),Vector3(bay,.09,.44),"6d6a64")
			g.box(Vector3(0,3.5,0),Vector3(bay,.26,.3),"4d5a5e")
			var m=D.at(b,q,yaw)
			for j in 4:m.box(Vector3((j/4.-.5)*bay,2.15,0),Vector3(.08,2.5,.12),"565f60")
			for j in 4:
				# Panes: whole, broken to a shard, or gone.
				var h=b.rng.randf()
				if h>(.62 if s<0 else .34):continue
				var u=((j+.5)/4.-.5)*bay
				var t=1. if h<.3 else .45
				Garage.face(m,[Vector3(u-.7,.95,0),Vector3(u+.7,.95,0),Vector3(u+.7,.95+2.4*t,0),Vector3(u-.7,.95+2.4*t*(1. if h<.3 else .6),0)],"7d9a99" if h<.15 else "66807f",Vector3(0,0,1))
			b.wall(q,yaw,Vector2(bay*.5,.22))
			for j in 5:m.solid(Vector3(b.rng.randf_range(-.5,.5)*bay,.03,b.rng.randf_range(.3,.9)*-s),Vector3(.24,.05,.18),"9db4b0",.6,Vector3(0,j,0),4)
	for i in 9:
		var x=-half.x+bay*i
		var g=D.at(b,D.off(p,yaw,x,0),yaw)
		for s in [-1,1]:g.box(Vector3(0,1.8,s*half.y),Vector3(.42,3.6,.42),"8f8a7e")
		if i in [3,6]:
			# Two roof beams came down across the floor.
			P.truss(g,Vector3(0,3.6,-half.y),Vector3(.8,.5,half.y*.35),.5,8,STEEL,.05)
			continue
		P.truss(g,Vector3(0,3.75,-half.y),Vector3(0,3.75,half.y),.5,10,STEEL,.045)
	# End walls with one door each.
	for s in [-1,1]:
		for t in [-1,1]:
			var q=D.off(p,yaw,s*half.x,t*half.y*.62)
			var g=K.cast(b,q,yaw)
			g.box(Vector3(0,1.7,0),Vector3(.3,3.4,half.y*.76),"a59f92")
			g.box(Vector3(s*.17,1.2,0),Vector3(.03,.5,half.y*.76),"4f6f78")
			b.wall(q,yaw,Vector2(.2,half.y*.38))
	# Check-in: six desks with a belt behind them.
	for k in 6:
		var q=D.off(p,yaw,(k-2.5)*4.,-2.2)
		var g=D.at(b,q,yaw)
		g.box(Vector3(0,.55,0),Vector3(2.2,1.1,.7),"5f7270" if k%2 else "667a78")
		g.box(Vector3(0,1.13,0),Vector3(2.4,.08,.86),WHITE)
		g.box(Vector3(-.5,1.45,-.1),Vector3(.6,.45,.08),"26282b",Vector3(-.15,.2,0))
		g.box(Vector3(1.6,.14,.1),Vector3(.95,.24,.8),"4b4e4b")
		if k%2:suitcase(g,Vector3(1.6,.26,.1),k*.7,k)
		g.box(Vector3(0,2.5,-.2),Vector3(1.4,.42,.08),"2f3a3d")
		glyphs(g,str(k+1),Vector3(0,2.5,-.13),.3,AMBER if k in [1,4] else "8f8a7e")
	b.wall(D.off(p,yaw,0,-3.),yaw,Vector2(12.,1.1))
	for k in 12:
		var g=D.at(b,D.off(p,yaw,(k-5.5)*2.,-3.7),yaw)
		g.box(Vector3(0,.26,0),Vector3(1.96,.5,1.),"4b4e4b")
		g.box(Vector3(0,.53,0),Vector3(1.96,.05,.8),"232427")
		if k%3!=1:suitcase(g,Vector3(b.rng.randf_range(-.4,.4),.56,0),k*1.3,k*5+2,k%2==0)
	# Rows of seats, some thrown over.
	for v in [[-21,1.6,0],[-21,4.2,0],[-11.5,4.2,0],[10.5,1.6,.12],[18.6,1.8,0],[10.4,4.4,0],[21,4.6,-.5]]:
		var q=D.off(p,yaw,v[0],v[1])
		var g=D.at(b,q,yaw+v[2])
		g.box(Vector3(0,.36,0),Vector3(3.6,.08,.1),"3d3b3a")
		for j in 5:
			g.box(Vector3((j-2)*.72,.45,.05),Vector3(.62,.09,.56),"2f4a5c" if j%4 else "7d3b34")
			g.box(Vector3((j-2)*.72,.8,-.22),Vector3(.62,.6,.08),"37546a",Vector3(-.15,0,0))
		for t in [-1,1]:g.box(Vector3(t*1.4,.18,0),Vector3(.08,.36,.5),"3d3b3a")
		b.low(q,yaw+v[2],Vector2(1.8,.35))
	# The last wave built a wall of luggage inside the middle door.
	var pile=D.at(b,D.off(p,yaw,-3.25,half.y-2.),yaw)
	for k in 26:suitcase(pile,Vector3((k%9-4)*.62+.2*sin(k*3.),.27*(k/9),(sin(k*5.)*.35)),.2*sin(k*7.),k,true)
	b.low(D.off(p,yaw,-3.25,half.y-2.),yaw,Vector2(2.6,.5))
	# The board over the hall: every flight in amber dashes, one line alight.
	var g=D.at(b,D.off(p,yaw,1.5,-1.2),yaw)
	for s in [-1,1]:g.rod(Vector3(s*3.,3.8,0),Vector3(s*3.,5.,0),.04,"3d3b3a",1.,4)
	g.box(Vector3(0,4.3,0),Vector3(8.2,1.7,.22),"1d1f22")
	g.box(Vector3(0,5.2,0),Vector3(8.4,.12,.34),"5d635f")
	for r in 5:
		for c in 4:
			if r and (r*3+c)%5==0:continue
			g.box(Vector3([-3.3,-1.4,.9,3.][c],4.92-r*.3,.13),Vector3([1.,1.9,1.6,.9][c]*(1.-.2*((r+c)%2)),.12,.02),AMBER if r<2 else ["8a6a34","a04a34"][int(c==3)])
	D.light(b,"flood",D.off(p,yaw,-8.,2.),yaw)
	D.light(b,"flood",D.off(p,yaw,14.,3.4),yaw)

# Boarding tunnel at ground level, its skin torn off. One can walk through it.
static func tunnel(b,p,yaw,long):
	var n=int(long/1.7)
	for k in n+1:
		var z=(float(k)/n-.5)*long
		var g=D.at(b,D.off(p,yaw,0,z),yaw)
		for s in [-1,1]:
			g.rod(Vector3(s*1.9,0,0),Vector3(s*1.9,2.5,0),.08,"8f8a7e",1.,5)
			if k==n:continue
			g.box(Vector3(s*1.9,.5,long/n*.5),Vector3(.12,1.,long/n-.04),WHITE if (k+s)%3 else "a5532f")
			if (k*3+s)%4==0:g.box(Vector3(s*1.9,1.6,long/n*.5),Vector3(.1,1.1,long/n-.1),"a7a497")
		g.rod(Vector3(-1.9,2.5,0),Vector3(1.9,2.5,0),.07,"8f8a7e",1.,5)
		if k<2:g.box(Vector3(0,2.6,long/n*.5),Vector3(4.,.1,long/n),"a7a497",Vector3(0,0,.03))
	for s in [-1,1]:D.wall(b,p,yaw,s*1.9,0,.16,long*.5)
	var e=D.at(b,D.off(p,yaw,0,long*.5+.2),yaw)
	for s in [-1,1]:
		for j in 5:e.box(Vector3(s*(2.05+j*.12),1.2,j*.12-.2),Vector3(.1,2.4,.1),"26282b")

# Search lanes: walk-through frames, a scanner beside each, rails between.
static func lanes(b,p,yaw,n):
	for k in n+1:
		var q=D.off(p,yaw,(k-n*.5)*3.3,0)
		var g=D.at(b,q,yaw)
		for z in [-2.6,0.,2.6]:g.rod(Vector3(0,0,z),Vector3(0,1.,z),.05,"5d635f",1.,5)
		for y in [.55,1.]:g.rod(Vector3(0,y,-2.6),Vector3(0,y,2.6),.04,"b99a3f",1.,4)
		b.low(q,yaw,Vector2(.12,2.6))
	for k in n:
		var q=D.off(p,yaw,(k+.5-n*.5)*3.3,0)
		var g=D.at(b,q,yaw)
		for s in [-1,1]:g.box(Vector3(s*.75-.35,1.15,.4),Vector3(.18,2.3,.6),WHITE)
		g.box(Vector3(-.35,2.35,.4),Vector3(1.7,.24,.62),"5f7270")
		g.box(Vector3(-.35,2.36,.73),Vector3(.9,.12,.02),"b5432e" if k%2 else "6fae62")

# ---- missile battery -------------------------------------------------------------
# Trailer with four long canisters. State 1: one missile sticks halfway out.
# State 2: fired and burnt.
static func launcher(b,p,yaw,state):
	var g=D.at(b,p,yaw)
	var coat="68694b" if state<2 else "4a4238"
	g.box(Vector3(0,.85,.2),Vector3(2.3,.34,6.8),coat)
	for z in [-2.4,-1.3,2.4]:
		for s in [-1,1]:g.rod(Vector3(s*.95,.52,z),Vector3(s*1.3,.52,z),.52,"232127",1.,12)
	for z in [-3.,2.9]:
		for s in [-1,1]:
			g.box(Vector3(s*1.75,.8,z),Vector3(1.4,.16,.24),coat)
			g.rod(Vector3(s*2.4,.8,z),Vector3(s*2.4,.08,z),.08,"8b8d84",1.,5)
			g.box(Vector3(s*2.4,.06,z),Vector3(.6,.1,.6),"3d3b3a")
	g.box(Vector3(0,1.4,2.7),Vector3(1.9,.8,1.1),"5b5c44" if state<2 else "3d3733")
	g.box(Vector3(.4,1.5,3.27),Vector3(.8,.5,.04),"2b2d2c")
	# The hinge is at the tail, so the tubes point up and away from the camera.
	var old=P.turn(g,Vector3(0,1.3,1.4),Vector3(.72,0,0))
	for i in 2:
		for j in 2:
			var x=(i-.5)*1.12
			var y=.62+j*1.1
			var gone=state==2 and i+j!=1
			g.box(Vector3(x,y,-2.4),Vector3(1.,1.,6.2),Color(coat).lightened(.06*(i+j)) if not gone else "3b332c")
			for z in [-5.3,-3.6,-1.4,.4]:g.box(Vector3(x,y,z),Vector3(1.08,1.08,.14),"565840" if state<2 else "332c27")
			g.box(Vector3(x,y,-5.52),Vector3(.84,.84,.04),"232127" if gone or state==1 and i==1 and j==1 else "a5532f")
			if state==1 and i==1 and j==1:
				g.rod(Vector3(x,y,-5.),Vector3(x,y,-7.4),.3,WHITE,1.,10)
				g.rod(Vector3(x,y,-7.4),Vector3(x,y,-8.4),.3,"a5432f",.05,10)
				for f in 4:g.box(Vector3(x+cos(f*PI*.5)*.42,y+sin(f*PI*.5)*.42,-5.9),Vector3(.36 if f%2==0 else .05,.05 if f%2==0 else .36,.7),"8b8d84")
	for s in [-1,1]:g.rod(Vector3(s*.9,.1,-1.),Vector3(s*.9,-1.2,-2.2),.1,"a7a497",1.,6)
	g.frame=old
	D.wall(b,p,yaw,0,.2,1.25,3.5)

# ---- barracks ---------------------------------------------------------------------
# Two storeys of concrete panels: a flat roof with plant on it, a gallery, lit
# rooms, sheets hung out of the windows. It is not entered.
static func block(b,p,yaw,half,no):
	var g=K.cast(b,p,yaw)
	var top=6.2
	g.box(Vector3(0,top*.5,0),Vector3(half.x*2.,top,half.y*2.),"9b9686")
	g.box(Vector3(0,top+.05,0),Vector3(half.x*2.-.5,.12,half.y*2.-.5),"68655f")
	for s in [-1,1]:
		g.box(Vector3(0,top+.3,s*half.y),Vector3(half.x*2.+.2,.6,.26),"b0aa9b")
		g.box(Vector3(s*half.x,top+.3,0),Vector3(.26,.6,half.y*2.),"b0aa9b")
	var n=roundi(half.x*2./2.6)
	for k in n:
		var x=((k+.5)/n-.5)*half.x*2.
		g.box(Vector3(x-half.x/n,top*.5,half.y+.05),Vector3(.2,top,.14),"857f71")
		for f in 2:
			var y=1.75+f*3.05
			if f==0 and k%4==1:
				g.box(Vector3(x,1.15,half.y+.06),Vector3(1.3,2.3,.1),"4d5a52")
				g.box(Vector3(x,2.6,half.y+.7),Vector3(2.,.12,1.4),"6d6a64")
				g.box(Vector3(x,.1,half.y+.8),Vector3(2.2,.2,1.5),"8b867a")
				continue
			var lit=(k*5+f*3+no)%7==0
			g.box(Vector3(x,y,half.y+.05),Vector3(1.5,1.3,.08),"ffcf7a" if lit else "2a363b")
			g.box(Vector3(x,y-.72,half.y+.12),Vector3(1.7,.1,.26),"b0aa9b")
			g.box(Vector3(x,y,half.y+.1),Vector3(.07,1.3,.06),"6d6a64")
			if (k+f*2+no)%5==1:g.box(Vector3(x+.2,y-1.1,half.y+.2),Vector3(.9,1.9,.04),"c9c2ae",Vector3(-.05,0,.04))
			if (k+f)%4==2:P.grime(g,Vector3(x-.7,y-.75,half.y+.09),Vector3(x+.7,y-.75,half.y+.09),1.1,2,"5d5342")
	# A blast took one upper corner: dark rooms and hanging rods.
	g.box(Vector3(half.x*.72,4.9,half.y-.1),Vector3(half.x*.42,1.9,.5),"2b2728")
	for k in 6:g.rod(Vector3(half.x*(.55+k*.06),5.8,half.y+.1),Vector3(half.x*(.55+k*.06)+.1,5.1-.2*(k%3),half.y+.45),.03,"7b4a30",1.,3)
	for k in 4:g.solid(Vector3(half.x*(.55+k*.1),.25,half.y+.8+.3*(k%2)),Vector3(.9,.6,.7),"8b8678",.6,Vector3(.2,k,.1),6)
	g=D.at(b,p,yaw)
	for k in 3:
		var x=(k-1)*half.x*.6
		g.box(Vector3(x,top+.55,-.6),Vector3(1.9,1.,1.5),"8b8d84")
		g.solid(Vector3(x,top+1.08,-.6),Vector3(1.2,.08,1.2),"2b2d2c",1.,Vector3.ZERO,12)
		g.rod(Vector3(x+.95,top+.4,-.6),Vector3(x+2.4,top+.4,-.6),.13,"767c78",1.,6)
	g.solid(Vector3(-half.x*.75,top+1.,.6),Vector3(1.7,1.8,1.7),"6f6a54",1.,Vector3.ZERO,12)
	b.wall(p,yaw,half)
	D.light(b,"flood",D.off(p,yaw,-half.x*.5,half.y+.5),yaw)

# Rooms of the office wing: the map table, the radio desks, the last night's cots.
static func office(b,room,p,yaw,half):
	if room==2:
		set_(b,[[["bed"],D.off(p,yaw,-1.8,-1.2),yaw],[["bed"],D.off(p,yaw,.6,-1.2),yaw],[["papers"],D.off(p,yaw,1.6,.9),yaw]])
		return
	for k in 3 if room else 1:
		var wide=1.7 if room else 3.
		var q=D.off(p,yaw,(k-1)*2. if room else 0.,-half.y+1.1 if room else -.3)
		var g=K.cast(b,q,yaw)
		g.box(Vector3(0,.82,0),Vector3(wide,.09,.85 if room else 1.8),"b3a98f" if room else "7d8a86")
		for s in [-1,1]:g.box(Vector3(s*(wide*.5-.15),.4,0),Vector3(.1,.8,.7),"5a605e")
		if room:
			g.box(Vector3(-.2,1.12,-.15),Vector3(.72,.5,.08),"1f2326",Vector3(-.1,.1*(k-1),0))
			g.box(Vector3(-.2,1.12,-.1),Vector3(.62,.4,.02),"4f8f7d" if k==1 else "2b3437",Vector3(-.1,.1*(k-1),0))
			g.box(Vector3(.5,.95,.05),Vector3(.3,.18,.36),"4d5a52")
			g.box(Vector3(.1,.45,.85),Vector3(.5,.1,.5),"2f4a5c",Vector3(0,k*.8,0))
		else:
			# The field on a sheet, red pencil where the fence gave way.
			g.box(Vector3(0,.88,0),Vector3(2.5,.02,1.4),"d5ccb0")
			g.box(Vector3(.1,.9,0),Vector3(2.1,.02,.12),"6a6470",Vector3(0,.26,0))
			g.box(Vector3(-.2,.9,0),Vector3(1.6,.02,.1),"6a6470",Vector3(0,-.9,0))
			for j in 4:g.box(Vector3(cos(j*1.7),.91,sin(j*1.7)*.5),Vector3(.3,.02,.07),"b5432e",Vector3(0,j,0))
		b.low(q,yaw,Vector2(wide*.5,.45 if room else .9))

# Three spray frames in a row, plastic strips between. The way in was washed here.
static func decon(b,p,yaw):
	for k in 3:
		var q=D.off(p,yaw,0,(k-1)*2.6)
		var g=D.at(b,q,yaw)
		for s in [-1,1]:
			g.rod(Vector3(s*1.9,0,0),Vector3(s*1.9,2.5,0),.09,"b99a3f",1.,6)
			for y in 3:g.rod(Vector3(s*1.9,.6+y*.7,0),Vector3(s*1.55,.6+y*.7,.0),.05,"3d3b3a",.6,5)
			b.wall(D.off(q,yaw,s*1.9,0),yaw,Vector2(.12,1.2))
			g.box(Vector3(s*1.9,.5,0),Vector3(.06,1.,2.4),"6f9296")
		g.rod(Vector3(-1.9,2.5,0),Vector3(1.9,2.5,0),.09,"b99a3f",1.,6)
		for j in 7:
			if (j+k)%3==0:continue
			g.box(Vector3((j-3)*.5,1.75,.1),Vector3(.4,1.4,.03),"86a9ab",Vector3(.06*sin(j*2.),0,.03))
		g.box(Vector3(0,.05,0),Vector3(3.3,.08,2.2),"57605e")
		for j in 6:g.box(Vector3(0,.1,(j-2.5)*.36),Vector3(3.2,.05,.1),"767c78")

# ---- triage track -------------------------------------------------------------------
# A running track is two straights and two bends; `r` is the distance from its spine.
static func oval(mid,straight,r,step=2.8):
	var out=[]
	var n=int(straight*2./step)
	var m=int(PI*r/step)
	for k in n:out.append([mid+Vector2(-straight+(k+.5)*straight*2./n,-r),0.])
	for k in m:out.append([mid+Vector2(straight,0)+Vector2.from_angle(-PI*.5+(k+.5)*PI/m)*r,(k+.5)*PI/m])
	for k in n:out.append([mid+Vector2(straight-(k+.5)*straight*2./n,r),PI])
	for k in m:out.append([mid+Vector2(-straight,0)+Vector2.from_angle(PI*.5+(k+.5)*PI/m)*r,PI+(k+.5)*PI/m])
	return out

static func ring(mid,straight,r):
	var out=[]
	for k in 13:out.append(mid+Vector2(straight,0)+Vector2.from_angle(-PI*.5+k*PI/12.)*r)
	for k in 13:out.append(mid+Vector2(-straight,0)+Vector2.from_angle(PI*.5+k*PI/12.)*r)
	return out.map(func(p):return [p.x,p.y])

static func track(b,mid,straight,low,high):
	for k in 5:
		for v in oval(mid,straight,lerpf(low+.15,high-.15,k/4.)):
			if b.rng.randf()<.1:continue
			var g=K.cast(b,v[0],-v[1])
			Garage.face(g,[Vector3(-1.38,.022,-.05),Vector3(1.38,.022,-.05),Vector3(1.38,.022,.05),Vector3(-1.38,.022,.05)],Color("d0c9b4").darkened(b.rng.randf()*.25),Vector3.UP)
	var k=0
	for v in oval(mid,straight,high+.7,3.):
		k+=1
		if k%8 in [0,1] or b.area.road_gap(v[0])<1. or not b.open(v[0],[1.5,.1],-v[1],.02):continue
		panel(b,"rail",v[0],-v[1],3.,b.rng.randf()<.08)

# Steel stand of five steps rising away from the camera, blankets left on it.
static func bleacher(b,p,yaw,long):
	var g=D.at(b,p,yaw)
	for k in 5:
		var y=.4+k*.42
		var z=1.5-k*.78
		g.box(Vector3(0,y,z),Vector3(long,.07,.4),"8b8d84" if k%2 else "7d827c")
		g.box(Vector3(0,y-.2,z-.38),Vector3(long,.05,.34),"5d635f")
		var n=int(long/1.6)
		for j in n:
			if (j*7+k*3+int(p.x))%6==0:g.box(Vector3(((j+.5)/n-.5)*long,y+.09,z),Vector3(1.,.1,.5),["7d3b34","2f4a5c","8a6a3a"][(j+k)%3],Vector3(0,.2*sin(j),0))
	for j in 5:
		var x=(j/4.-.5)*long
		g.rod(Vector3(x,0,1.6),Vector3(x,2.,-1.8),.06,"5d635f",1.,4)
		g.rod(Vector3(x,0,-1.8),Vector3(x,3.1,-1.8),.06,"5d635f",1.,4)
	for y in [2.6,3.1]:g.rod(Vector3(-long*.5,y,-1.8),Vector3(long*.5,y,-1.8),.04,"5d635f",1.,4)
	b.wall(p,yaw,Vector2(long*.5,1.9))

# The score board counts the living and the dead now.
static func score(b,p,yaw):
	var g=D.at(b,p,yaw)
	for s in [-1,1]:g.box(Vector3(s*2.6,1.9,0),Vector3(.26,3.8,.26),"5d635f")
	g.box(Vector3(0,3.5,0),Vector3(6.4,2.4,.3),"24282a")
	g.box(Vector3(0,4.8,0),Vector3(6.6,.16,.46),"8f4633")
	g.box(Vector3(0,3.5,.17),Vector3(.06,2.1,.02),"8f8a7e")
	glyphs(g,"08",Vector3(-1.6,3.45,.2),1.2,"7fbf74")
	glyphs(g,"96",Vector3(1.6,3.45,.2),1.2,"d8503a")
	b.wall(p,yaw,Vector2(2.8,.25))
	D.light(b,"flood",D.off(p,yaw,0,.6),yaw)

# Long hospital tent, its canvas left on the far half only.
static func ward(b,p,yaw,half):
	var n=5
	for i in n:
		var z=(float(i)/(n-1)*2.-1.)*half.y
		var g=D.at(b,D.off(p,yaw,0,z),yaw)
		var line=[Vector3(-half.x,0,0),Vector3(-half.x,1.7,0),Vector3(0,2.9,0),Vector3(half.x,1.7,0),Vector3(half.x,0,0)]
		for k in 4:g.rod(line[k],line[k+1],.06,"8b8d84",1.,5)
		if i==n-1:continue
		var d=half.y*2./(n-1)
		var c=K.cast(b,D.off(p,yaw,0,z),yaw)
		for k in 4:
			if k in [1,2] and i>1 or k in [0,3] and i==2:continue
			var out=Vector3([-1,-.5,.5,1][k],[0,1,1,0][k],0).normalized()
			Garage.face(c,[line[k],line[k+1],line[k+1]+Vector3(0,0,d),line[k]+Vector3(0,0,d)],Color("c8c1ad").darkened(.05*((i+k)%3)),out)
			Garage.face(c,[line[k],line[k+1],line[k+1]+Vector3(0,0,d),line[k]+Vector3(0,0,d)],"8f8a7c",-out)
	for s in [-1,1]:D.wall(b,p,yaw,s*half.x,-half.y*.25,.12,half.y*.75)
	var g=K.cast(b,D.off(p,yaw,0,-half.y*.6),yaw)
	for s in [Vector3(2.,.02,.6),Vector3(.6,.02,2.)]:g.box(Vector3(half.x*.45,2.42,0),s,"9f3625",Vector3(0,0,-atan2(1.2,half.x)))
	var beds=[]
	for k in 3:
		for s in [-1,1]:beds.append([["bed"],D.off(p,yaw,s*(half.x-1.35),(k-1)*half.y*.6),yaw+PI*.5])
	set_(b,beds,[.9,.4])

# ---- the south-west -------------------------------------------------------------------
# Rows of graves dug by a machine, each with a board and a tag.
static func field(b,p,yaw,nx,nz):
	for i in nx:
		for j in nz:
			if (i*5+j*3)%11==0:continue
			var g=D.earth(b,D.off(p,yaw,(i-(nx-1)*.5)*3.1,(j-(nz-1)*.5)*3.6),yaw+b.rng.randf_range(-.06,.06))
			g.solid(Vector3(0,.12,0),Vector3(1.1,.36,2.2),["5b4836","665240","54432f"][(i+j)%3],.72,Vector3.ZERO,8)
			g.box(Vector3(0,.55,-1.2),Vector3(.12,1.1,.08),"7a6447",Vector3(0,0,b.rng.randf_range(-.1,.1)))
			if (i+j)%3:g.box(Vector3(0,.78,-1.18),Vector3(.6,.12,.06),"8a7350")
			else:g.solid(Vector3(0,1.12,-1.2),Vector3(.36,.24,.36),"5d6346",.7,Vector3.ZERO,8)

# Cargo that was thrown out by parachute. The canopy lies over the grass.
static func drop(b,p,yaw):
	var g=D.earth(b,p,yaw)
	for k in 10:
		var a=k*TAU/10.
		var c=(k+1)*TAU/10.
		var r=3.1+.5*sin(k*2.3)
		var s=3.1+.5*sin((k+1)*2.3)
		var mid=Vector3(3.4,.55,.4)
		Garage.face(g,[mid,mid+Vector3(cos(a)*r,-.5,sin(a)*r*.8),mid+Vector3(cos(c)*s,-.5,sin(c)*s*.8)],"c98a3a" if k%2 else "cfc8b4",Vector3.UP)
	g=D.at(b,p,yaw)
	for k in 4:g.rod(Vector3(.6,.9,(k-1.5)*.4),Vector3(2.4,.3,(k-1.5)*1.3),.02,"d8cfb6",1.,3)
	b.add(["crates"],p,yaw,.2)

# ---- small scenes -----------------------------------------------------------------------
# Things that belong together: [kind, x, z, degrees, options].
const SCENES={
	"search":[["barrier",-2.4,0,0],["barrier",2.4,.3,8],["cone",0,1.2,0],["papers",.4,-1.2,30],["bag",-1.6,-1.4,40]],
	"triage":[["bed",-1.4,0,0],["bed",.6,.2,8],["bed",2.6,-.1,-6],["genset",-3.2,-.6,0],["bodies",.8,2.8,90]],
	"kit":[["crates",-1.6,0,0],["pallets",1.2,-.3,10],["spool",3.,.6,0]],
	"queue":[["bag",-3.,.2,20],["bag",-1.6,-.1,80],["bench",.4,-.6,0],["bag",2.2,.2,140],["papers",3.2,.6,0]],
	"repair":[["tyres",-1.8,0,0],["genset",.6,-.4,90],["coils",2.6,.4,0],["cone",-.4,1.6,0]],
	"stand":[["bags",-1.6,.8,0],["bags",2.2,.4,20],["shells",.2,-1.4,0]],
	"rest":[["bench",-1.6,0,0],["bin",.2,-.2,0],["bench",2.,0,0]],
	"wash":[["hazmat",-1.6,0,0],["coils",.6,.2,0],["bodies",2.8,.4,30]]}
static func scene(b,v):
	var at_=Vector2(v[1],v[2])
	set_(b,SCENES[v[0]].map(func(row):return [[row[0]]+row.slice(4),D.off(at_,deg_to_rad(v[3]),row[1],row[2]),deg_to_rad(v[3]+row[3]+b.rng.randf_range(-7.,7.))]))

# Sets a group of props that may stand closer to each other than strangers do:
# all are tested first, then those that found room are placed.
static func set_(b,rows,room=[.7,.6]):
	for v in rows.filter(func(q):return b.open(q[1],room,q[2],.12)):b.put(v[0],v[1],v[2])

# A scatter row that sets nothing: calm ground between the scenes.
static func calm(b):
	for v in 3:b.stamps[str(["reeds","calm"],v)]=[PackedVector3Array(),PackedVector3Array(),PackedColorArray(),[]]
