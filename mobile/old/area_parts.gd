extends RefCounted
# Set pieces for planned maps. `b` is the builder in area_build.gd: own() picks
# the square a piece is drawn into, wall() adds a collision box.
const P=preload("res://old/landmark_parts.gd")
const Props=preload("res://old/street_props.gd")
const RED="6e3b30"
const DECKS="3c4448"
const YELLOW="b1833c"

# The builder, seen from a drawing that lies square.
class Turned:
	var b
	var angle
	var hard:
		get:return b.hard
	func _init(builder,a):
		b=builder
		angle=a
	func to(p):return p.rotated(angle)
	func heading(yaw):return yaw-angle
	func own(p):b.own(to(p))
	func wall(p,yaw,half):b.wall(to(p),yaw-angle,half)
	func low(p,yaw,half):b.low(to(p),yaw-angle,half)
	func open(p,room,yaw,margin=.4):return b.open(to(p),room,yaw-angle,margin)
	func bridge(p):return b.area.shapes.slice(2).any(func(s):return Geometry2D.is_point_in_polygon(to(p),s))

static func at(b,p,yaw=0.,y=0.):
	b.own(p)
	var q=b.to(p)
	b.hard.at(Vector3(q.x,y,q.y),b.heading(yaw))
	return b.hard

# A direction of the drawing in the frame a piece is being built in.
static func side(b,g,v):
	v=b.to(v)
	return (Vector3(v.x,0,v.y)*g.frame.basis).normalized()

# Walls of a dock basin: stepped masonry, coping, and gaps where ramps go down.
# Each ramp is [side, from, to], side 0 the south edge and 1 the east edge.
static func pit(b,box,deep,ramps):
	var edges=[[Vector2(box.position.x,box.end.y),Vector2(1,0),box.size.x,0],[Vector2(box.end.x,box.position.y),Vector2(0,1),box.size.y,1],[box.position,Vector2(1,0),box.size.x,2],[box.position,Vector2(0,1),box.size.y,3]]
	for e in edges:
		var inward=[Vector2(0,-1),Vector2(-1,0),Vector2(0,1),Vector2(1,0)][e[3]]
		var from=0.
		var cuts=[]
		for r in ramps:
			if r[0]==e[3]:
				var o=e[0].x if e[3]%2==0 else e[0].y
				cuts.append([r[1]-o,r[2]-o])
				# Cheeks of the ramp.
				for x in [r[1]-o,r[2]-o]:
					for k in 3:
						var q=e[0]+e[1]*x+inward*(k*2.+1.)
						var g=at(b,q,-inward.angle())
						g.box(Vector3(0,-.5,0),Vector3(2.,1.15,.34),"8a8274" if k%2 else "7d7568")
					b.low(e[0]+e[1]*x+inward*3.2,-inward.angle(),Vector2(3.,.18))
		cuts.append([e[2],e[2]])
		for c in cuts:
			var n=int((c[0]-from)/2.)
			for k in n:
				var w=(c[0]-from)/n
				var q=e[0]+e[1]*(from+(k+.5)*w)
				var g=at(b,q,-e[1].angle())
				var out=side(b,g,inward)
				var tint=Color(["837b6e","8b8375","79715f"][k%3])
				g.box(out*.2+Vector3(0,-.52,0),Vector3(w-.03,1.2,.5),tint.darkened(.16))
				g.box(out*.62+Vector3(0,-.86,0),Vector3(w-.03,.55,.5),tint.darkened(.28))
				g.box(Vector3(0,.06,0),Vector3(w-.04,.2,.62),tint.lightened(.1))
				if k%4==1:g.solid(-out*.7+Vector3(0,.25,0),Vector3(.42,.5,.42),"33302e",1.25,Vector3.ZERO,8)
				if k%5==2:P.stain(g,out*.46+Vector3(0,-.3,0),Vector2(.3,.7),"4d5a3c")
			if c[0]-from>.5:b.low(e[0]+e[1]*(from+c[0])*.5,-e[1].angle(),Vector2((c[0]-from)*.5-.1,.3))
			from=c[1]
	# The gate that holds the sea back.
	var gate=Vector2(box.get_center().x,box.position.y-2.6)
	var g=at(b,gate)
	g.box(Vector3(0,.45,0),Vector3(15,1.,1.8),"4a5a5c")
	for k in 9:g.box(Vector3(k*1.8-7.2,.45,.95),Vector3(.18,1.05,.16),"35423f")
	g.box(Vector3(0,1.,0),Vector3(15.2,.1,2.),"6d6a60")
	for k in 11:g.box(Vector3(k*1.5-7.5,1.4,-.9),Vector3(.06,.8,.06),YELLOW)
	g.box(Vector3(0,1.8,-.9),Vector3(15,.06,.06),YELLOW)
	for s in [-1,1]:g.solid(Vector3(s*8.2,.5,0),Vector3(1.5,1.,1.5),"6f7672",.8,Vector3.ZERO,10)
	b.wall(gate,0.,Vector2(7.6,1.))

# Cross-sections of a ship's side, from bow (z<0) to stern, as half widths.
const LINES=[[-17.,.3],[-15.4,1.5],[-13.,2.8],[-9.,3.9],[-4.,4.3],[6.,4.3],[11.,3.9],[14.6,2.9],[16.4,1.7]]

# A coaster on keel blocks. Amidships the plates are off, and one walks through.
static func hull(b,p,floor_y):
	var tall=4.1
	for part in [[0,4],[5,8]]:
		for i in range(part[0],part[1]):
			var a=LINES[i]
			var c=LINES[i+1]
			var g=at(b,p+Vector2(0,(a[0]+c[0])*.5),0.,floor_y)
			for s in [-1,1]:
				var row=[]
				for k in 5:
					# Fuller above, tucked in towards the keel.
					var y=.85+tall*k/4.
					var tuck=[.34,.78,.95,1.,1.05][k]
					row.append([Vector3(s*a[1]*tuck,y,a[0]-(a[0]+c[0])*.5),Vector3(s*c[1]*tuck,y,c[0]-(a[0]+c[0])*.5)])
				for k in 4:
					var skin=Color("7b3f31" if k<2 else ("2f393d" if k==2 else "3c474a")).darkened(.05*((i+k)%3))
					var q=[row[k][0],row[k][1],row[k+1][1],row[k+1][0]]
					for t in [[0,1,2],[0,2,3],[2,1,0],[3,2,0]]:g.tri(g.frame*q[t[0]],g.frame*q[t[1]],g.frame*q[t[2]],skin)
				g.rod(row[2][0],row[2][1],.05,"c4b79a",1.,4)
				g.rod(row[4][0]+Vector3(0,.05,0),row[4][1]+Vector3(0,.05,0),.09,"9a9486",1.,4)
				g.rod(row[0][0],row[4][0],.05,"55332a",1.,4)
			g.box(Vector3(0,.85+tall-.25,0),Vector3(minf(a[1],c[1])*2.,.12,c[0]-a[0]),"5c4a3e")
			for z in [-.25,.25]:g.box(Vector3(0,.42,z*(c[0]-a[0])),Vector3(1.6,.85,.8),"6b5138")
			b.wall(p+Vector2(0,(a[0]+c[0])*.5),0.,Vector2((a[1]+c[1])*.5,(c[0]-a[0])*.5))
	# Bare ribs across the opening.
	for z in [-3.6,-1.7,3.6,5.4]:
		var g=at(b,p+Vector2(0,z),0.,floor_y)
		for s in [-1,1]:
			g.rod(Vector3(s*1.4,.8,0),Vector3(s*3.4,1.9,0),.1,"8f4a30",1.,5)
			g.rod(Vector3(s*3.4,1.9,0),Vector3(s*4.3,4.9,0),.1,"8f4a30",1.,5)
	for s in [-1,1]:b.wall(p+Vector2(s*3.4,4.9),0.,Vector2(.9,.9))
	var g=at(b,p+Vector2(0,16.4),0.,floor_y)
	g.box(Vector3(0,1.9,.9),Vector3(.24,2.7,1.5),"4a3027")
	for k in 4:g.box(Vector3(cos(k*PI*.5+.4)*.62,1.35+sin(k*PI*.5+.4)*.62,.05),Vector3(.95,.42,.1),"b18a3e",Vector3(0,.4,k*PI*.5+.4))
	g.solid(Vector3(0,1.35,.1),Vector3(.4,.4,.5),"8f6d34",.7,Vector3(PI*.5,0,0),8)
	# Wheelhouse aft, scaffold on the open side.
	g=at(b,p+Vector2(0,11.),0.,floor_y+4.9)
	g.box(Vector3(0,.9,0),Vector3(4.4,1.8,4.2),"b9b2a0")
	g.box(Vector3(0,1.9,0),Vector3(4.8,.14,4.6),"8f3d2c")
	for x in [-1.4,0,1.4]:g.box(Vector3(x,1.15,2.12),Vector3(1.,.6,.05),"243036")
	g.solid(Vector3(1.,2.6,-1.),Vector3(.9,1.5,.9),"2f3438",.85,Vector3.ZERO,10)
	g=at(b,p+Vector2(5.7,-9.),0.,floor_y)
	for x in [-.6,.6]:
		for z in 4:g.rod(Vector3(x,0,z*2.4-3.6),Vector3(x,3.9,z*2.4-3.6),.05,P.CHROME,1.,5)
	for y in [1.7,3.3]:
		g.box(Vector3(0,y,0),Vector3(1.3,.08,7.4),"8a7452")
		g.rod(Vector3(.6,y+.6,-3.6),Vector3(.6,y+.6,3.6),.035,P.CHROME,1.,4)
	b.wall(p+Vector2(5.7,-9.),0.,Vector2(.7,3.8))

# The boarded freighter: the deck is ground, hatches and house stand on it.
const DECK=[[27.6,-99],[44.4,-99],[45,-46],[41,-38],[36,-34],[31,-38],[27,-46]]
static func ship(b,deck=DECK):
	var n=deck.size()
	for i in n:
		var a=Vector2(deck[i][0],deck[i][1])
		var c=Vector2(deck[(i+1)%n][0],deck[(i+1)%n][1])
		var way=a.direction_to(c)
		var out=way.orthogonal()
		var m=int(a.distance_to(c)/2.1)
		for k in m:
			var w=a.distance_to(c)/m
			var q=a+way*(k+.5)*w
			# Openings for the two gangways and the crane across the rail.
			var gap=b.bridge(q) or b.bridge(q+out*1.2) or b.bridge(q-out*1.2)
			var g=at(b,q,-way.angle())
			var o=side(b,g,out)
			g.box(o*.3+Vector3(0,-.75,0),Vector3(w+.05,1.7,.3),Color(RED).darkened(.05*(k%3)))
			g.box(o*.36+Vector3(0,-.12,0),Vector3(w+.05,.34,.3),"d0c6b0" if k%7 else "9b8f78")
			g.box(-o*.35+Vector3(0,-.04,0),Vector3(w+.05,.12,1.5),"6b4a3e" if k%2 else "64463b")
			if gap:continue
			g.box(o*.25+Vector3(0,.4,0),Vector3(w+.03,.8,.12),DECKS if k%6 else "5a3b30")
			g.box(o*.25+Vector3(0,.84,0),Vector3(w+.03,.1,.26),"a19c8f")
			if k%2:g.box(o*.05+Vector3(0,.35,0),Vector3(.08,.7,.34),"2c3336")
			b.low(q,-way.angle(),Vector2(w*.5,.22))
	# Deckhouse at the stern, five windows to the bridge front.
	var g=at(b,Vector2(36,-95.4))
	g.box(Vector3(0,1.5,0),Vector3(12.4,3.,5.6),"b9b2a0")
	g.box(Vector3(0,3.1,0),Vector3(13.,.2,6.4),"8b8474")
	g.box(Vector3(0,4.3,-.4),Vector3(8.4,2.2,4.),"aaa392")
	g.box(Vector3(0,5.5,-.4),Vector3(9.4,.18,4.8),"8f3d2c")
	for k in 5:g.box(Vector3(k*1.55-3.1,4.6,1.62),Vector3(1.2,.8,.06),"243036")
	for x in [-4.4,-2.2,2.2,4.4]:
		g.solid(Vector3(x,1.8,2.81),Vector3(.6,.06,.6),"6d6a60",1.,Vector3(PI*.5,0,0),12)
		g.solid(Vector3(x,1.8,2.84),Vector3(.42,.06,.42),"1d2529",1.,Vector3(PI*.5,0,0),12)
	g.box(Vector3(0,1.05,2.83),Vector3(1.1,2.1,.08),"4a3027")
	P.grime(g,Vector3(-6.,2.9,2.84),Vector3(6.,2.9,2.84),1.4,18,P.RUST)
	for s in [-1,1]:
		g.box(Vector3(s*5.4,3.6,1.2),Vector3(1.7,.7,2.8),"c05a2c")
		for k in 5:g.box(Vector3(s*(6.2),3.6,k*1.3-2.6),Vector3(.06,.9,.06),"a19c8f")
	g.solid(Vector3(0,6.7,-1.2),Vector3(1.9,2.4,1.9),"2f3438",.85,Vector3.ZERO,12)
	g.solid(Vector3(0,7.1,-1.2),Vector3(1.98,.5,1.98),"b1833c",.95,Vector3.ZERO,12)
	g.rod(Vector3(2.8,5.5,-.6),Vector3(2.8,8.6,-.6),.08,"a19c8f",.6,6)
	g.box(Vector3(2.8,7.6,-.6),Vector3(1.5,.1,.3),"a19c8f")
	b.wall(Vector2(36,-95.4),0.,Vector2(6.3,2.9))
	# Two holds. One is shut, the other stands open with cargo in it.
	for h in [[Vector2(36,-79),8.,7.4,true],[Vector2(36,-62.6),8.4,8.6,false]]:
		g=at(b,h[0])
		for s in [-1,1]:
			g.box(Vector3(s*h[1]*.5,.45,0),Vector3(.3,.9,h[2]),"6b4a3e")
			g.box(Vector3(0,.45,s*h[2]*.5),Vector3(h[1],.9,.3),"6b4a3e")
			for k in 5:g.box(Vector3(s*(h[1]*.5+.2),.4,(k-2)*h[2]*.22),Vector3(.2,.75,.12),"55382e")
		if h[3]:
			for k in 6:g.box(Vector3(0,.98,(k-2.5)*h[2]/6.),Vector3(h[1]+.3,.16,h[2]/6.-.08),"5a625f" if k%2 else "656c66")
			g.box(Vector3(1.2,1.16,.6),Vector3(3.6,.14,2.6),"7a6a48",Vector3(0,.3,0))
		else:
			g.box(Vector3(0,.12,0),Vector3(h[1],.1,h[2]),"17191b")
			for k in 3:Props.container(g,["8c4a33","3f6a78","6a5a45"][k],Vector3(0,-1.7+.35*k,(k-1)*2.6),.05*(k-1),true)
			for k in 2:g.box(Vector3((k*2-1)*2.2,.98,-h[2]*.5-.9),Vector3(4.,.16,1.4),"5a625f",Vector3(.25,0,0))
		b.wall(h[0],0.,Vector2(h[1],h[2])*.5+Vector2(.1,.1))
	# Derrick post between the holds, winches and anchors at the bow.
	g=at(b,Vector2(36,-72.2))
	g.solid(Vector3(0,.6,0),Vector3(2.,1.2,1.4),"6f7672",.9)
	g.rod(Vector3(0,.4,0),Vector3(0,9.,0),.3,YELLOW,.6,9)
	g.rod(Vector3(0,1.6,0),Vector3(-5.8,6.8,4.),.17,YELLOW,.7,7)
	g.rod(Vector3(0,8.8,0),Vector3(-5.8,6.8,4.),.03,"232226",1.,3)
	g.rod(Vector3(-5.8,6.8,4.),Vector3(-5.8,2.4,4.),.03,"232226",1.,3)
	g.solid(Vector3(-5.8,2.2,4.),Vector3(.3,.5,.3),"2f3438",.6)
	b.wall(Vector2(36,-72.2),0.,Vector2(1.,.7))
	g=at(b,Vector2(36,-50.4))
	for s in [-1,1]:
		g.rod(Vector3(s*1.4-.7,.6,0),Vector3(s*1.4+.7,.6,0),.45,"4b4a46",1.,10)
		g.box(Vector3(s*1.4,.3,0),Vector3(1.9,.6,.5),"6f7672")
		g.rod(Vector3(s*1.4,.7,.3),Vector3(s*2.6,.1,7.),.05,"3a2f28",1.,4)
	b.wall(Vector2(36,-50.4),0.,Vector2(2.4,.5))

# Planks between ship and quay.
static func gangway(b,a,c,wide):
	var way=a.direction_to(c)
	var n=int(a.distance_to(c)/.62)
	for k in n:
		var g=at(b,a+way*(k+.5)*a.distance_to(c)/n,-way.angle())
		g.box(Vector3(0,-.02+.02*sin(k*3.),0),Vector3(.56,.1,wide),["8a7452","7d6a4e","75603f"][k%3],Vector3(0,.02*sin(k*5.),0))
		if k%4==0:
			for s in [-1,1]:
				g.rod(Vector3(0,-1.4,s*wide*.5),Vector3(0,1.,s*wide*.5),.07,"5d4836",1.,5)
				g.box(Vector3(1.2,.85,s*wide*.5),Vector3(2.4,.07,.07),"6b5640")
	for s in [-1,1]:b.low((a+c)*.5+way.orthogonal()*s*wide*.5,-way.angle(),Vector2(a.distance_to(c)*.5-.8,.12))

# The quay crane that came down across the water and is now a bridge.
static func fallen(b,from,to):
	var way=from.direction_to(to)
	var span=from.distance_to(to)
	for side in [-1,1]:
		var off=way.orthogonal()*side*1.9
		var n=int(span/2.1)
		for k in n:
			var q=from+off+way*(k+.5)*span/n
			var g=at(b,q,-way.angle())
			var w=span/n
			g.rod(Vector3(-w*.5,.95,0),Vector3(w*.5,.95,0),.1,YELLOW,1.,6)
			g.rod(Vector3(-w*.5,.05,0),Vector3(w*.5,.05,0),.13,YELLOW,1.,6)
			g.rod(Vector3(-w*.5,.05 if k%2 else .95,0),Vector3(w*.5,.95 if k%2 else .05,0),.06,"8f6a30",1.,5)
			b.low(q,-way.angle(),Vector2(w*.5,.14))
	for k in int(span/1.2):
		var q=from+way*(k*1.2+.6)
		var g=at(b,q,-way.angle())
		if k%5!=3:g.box(Vector3(0,.03,0),Vector3(1.05,.07,3.6),"6d6f69" if k%2 else "77715f",Vector3(.02*sin(k*2.),0,.02*cos(k*3.)))
		g.box(Vector3(0,-.2,0),Vector3(.16,.2,3.9),"8f6a30")
	# The cab and one leg stay on the quay.
	var g=at(b,from-way*3.4+way.orthogonal()*2.6,-way.angle()+.3)
	g.box(Vector3(0,.9,0),Vector3(2.8,2.,2.4),"6f7672",Vector3(.12,0,.2))
	g.box(Vector3(-1.3,1.2,0),Vector3(.3,.9,2.),"243036",Vector3(.12,0,.2))
	b.wall(from-way*3.4+way.orthogonal()*2.6,-way.angle()+.3,Vector2(1.5,1.3))

static func crane(b,p,yaw):
	var g=at(b,p,yaw)
	for x in [-2.4,2.4]:
		for z in [-1.7,1.7]:
			g.rod(Vector3(x,.3,z),Vector3(x*.72,10.4,z*.8),.2,YELLOW,.9,6)
			g.box(Vector3(x,.3,z),Vector3(.9,.6,1.1),"3b4145")
			for s in [-1,1]:g.solid(Vector3(x,.24,z+s*.34),Vector3(.2,.46,.46),"232226",1.,Vector3(0,0,PI*.5),8)
			b.wall(p+Vector2(x,z).rotated(-yaw),yaw,Vector2(.45,.55))
		g.rod(Vector3(x*.95,2.6,-1.6),Vector3(x*.82,6.6,1.5),.08,"8f6a30",1.,4)
		g.rod(Vector3(x*.95,2.6,1.6),Vector3(x*.82,6.6,-1.5),.08,"8f6a30",1.,4)
	P.truss(g,Vector3(-.9,10.8,5.),Vector3(-.9,10.8,-11.),.8,12,YELLOW,.06)
	P.truss(g,Vector3(.9,10.8,5.),Vector3(.9,10.8,-11.),.8,12,YELLOW,.06)
	for k in 9:g.box(Vector3(0,10.6,4.-k*1.8),Vector3(2.2,.1,.18),"8f6a30")
	g.box(Vector3(0,11.6,3.4),Vector3(2.8,2.,3.),"6f7672")
	g.box(Vector3(0,12.7,3.4),Vector3(3.,.16,3.2),"8f3d2c")
	g.box(Vector3(1.5,9.7,-1.4),Vector3(1.2,1.4,1.4),"c9bfa8")
	g.box(Vector3(1.5,9.7,-2.12),Vector3(1.,.9,.05),"243036")
	for s in [-1,1]:g.rod(Vector3(s*.5,10.5,-8.4),Vector3(s*.3,4.6,-8.4),.035,"232226",1.,3)
	g.box(Vector3(0,4.4,-8.4),Vector3(2.6,.26,.5),"8f6a30")
	g.rod(Vector3(0,12.6,2.),Vector3(0,11.,-10.),.03,"232226",1.,3)

# Rail gantry above the stacks, one leg off its rail.
static func gantry(b,p,yaw):
	for s in [-1,1]:
		var q=p+Vector2(0,s*7.4).rotated(-yaw)
		var g=at(b,q,yaw)
		for x in [-2.6,2.6]:
			g.rod(Vector3(x,.4,0),Vector3(x*.5,7.6,0),.2,"a5603f",.9,6)
			g.box(Vector3(x,.3,0),Vector3(1.4,.6,.6),"3b4145")
			b.wall(q+Vector2(x,0).rotated(-yaw),yaw,Vector2(.7,.3))
		g.rod(Vector3(-2.,2.2,0),Vector3(2.,2.2,0),.1,"a5603f",1.,5)
	var g=at(b,p,yaw)
	for x in [-1.,1.]:P.truss(g,Vector3(x,7.9,-9.4),Vector3(x,7.9,9.4),.8,14,"a5603f",.06)
	g.box(Vector3(0,8.7,-3.),Vector3(2.8,1.,2.2),"6f7672")
	for s in [-1,1]:g.rod(Vector3(s*.6,8.3,-3.),Vector3(s*.6,5.,-3.),.035,"232226",1.,3)
	g.box(Vector3(0,4.9,-3.),Vector3(5.,.24,.5),YELLOW)

static func silo(b,p):
	var g=at(b,p)
	g.solid(Vector3(0,3.6,0),Vector3(6.,7.2,6.),"a7a294",1.,Vector3.ZERO,18)
	for k in 6:g.solid(Vector3(0,.7+k*1.2,0),Vector3(6.1,.1,6.1),"837e72",1.,Vector3.ZERO,18)
	g.solid(Vector3(0,7.7,0),Vector3(6.1,1.1,6.1),"8b8678",.24,Vector3.ZERO,18)
	g.solid(Vector3(0,8.4,0),Vector3(1.2,.5,1.2),"5c5f5c",.9,Vector3.ZERO,10)
	P.ladder(g,Vector3(.4,.4,3.06),Vector3(.4,7.4,3.06),.5,14)
	for k in 9:P.grime(g,Vector3(sin(k*.7)*3.03,6.8,cos(k*.7)*3.03),Vector3(sin(k*.7+.2)*3.03,6.8,cos(k*.7+.2)*3.03),2.2,3,P.RUST)
	b.wall(p,0.,Vector2(2.5,2.5))
	b.wall(p,PI*.25,Vector2(2.5,2.5))

static func track(b,line):
	var points=b.area.smooth(line.map(func(q):return Vector2(q[0],q[1])))
	var lane=b.area.Lane.new(points)
	for k in int(lane.hi/.82):
		var x=k*.82+.4
		var p=lane.at(x)
		b.own(p)
		var g=arena_stock(b)
		g.at(Vector3(p.x,0,p.y),lane.yaw(x))
		var road=b.area.near_road(p).gap<-.2
		if k%9!=4 and not road:g.box(Vector3(0,.04,0),Vector3(.26,.1,2.5),"594639" if k%3 else "4d3d33")
		for s in [-1,1]:g.box(Vector3(0,.11 if not road else .035,s*.76),Vector3(.86,.12,.11),"8d8a86" if k%7 else "8a6a50")
		if k%2==0 and not road:g.solid(Vector3(.3,.03,1.5*(1 if k%4 else -1)),Vector3(.6,.12,.44),"6d655d" if k%3 else "5f584f",.6,Vector3(0,k,0),5)
		g.at()
	# Buffer stop at the west end.
	var g=at(b,points[0],lane.yaw(0.))
	g.box(Vector3(-.4,.95,0),Vector3(.3,.4,2.4),"a34a30")
	for s in [-1,1]:g.rod(Vector3(-.4,1.,s*.8),Vector3(-1.5,.05,s*.8),.09,"4b4a46",1.,5)
	b.wall(points[0]-lane.dir(0.)*.6,lane.yaw(0.),Vector2(.6,1.2))

static func arena_stock(b):return b.arena.stock

# 0 covered van, 1 tank wagon, 2 open wagon with coal.
static func wagon(b,p,yaw,kind):
	if not b.open(p,[4.4,1.4],yaw,.1):
		b.missed.append(["wagon",p.round()])
		return
	var g=at(b,p,yaw)
	g.box(Vector3(0,.95,0),Vector3(8.8,.24,2.3),"3b3a38")
	for x in [-3.2,-2.2,2.2,3.2]:
		for s in [-1,1]:g.solid(Vector3(x,.48,s*.76),Vector3(.8,.16,.8),"55504a",1.,Vector3(PI*.5,0,0),12)
	for s in [-1,1]:
		for z in [-.8,.8]:g.rod(Vector3(s*4.3,.95,z),Vector3(s*4.75,.95,z),.14,"4b4a46",1.3,8)
	match kind:
		0:
			g.box(Vector3(0,2.25,0),Vector3(8.6,2.4,2.5),"7a4636")
			g.solid(Vector3(0,3.55,0),Vector3(8.9,.3,2.8),"5c5f5c",.88,Vector3.ZERO,4)
			for k in 13:g.box(Vector3(k*.68-4.08,2.25,1.27),Vector3(.09,2.35,.06),"5f362b")
			g.box(Vector3(.6,2.2,1.33),Vector3(2.1,2.1,.08),"8a5440")
			g.box(Vector3(-2.6,2.6,1.31),Vector3(1.4,.5,.03),"cfc7ad")
			P.grime(g,Vector3(-4.2,3.4,1.33),Vector3(4.2,3.4,1.33),.9,16,P.RUST)
		1:
			g.rod(Vector3(-4.,2.15,0),Vector3(4.,2.15,0),1.15,"5b6562",1.,16)
			for x in [-3.2,-1.,1.,3.2]:g.rod(Vector3(x-.05,2.15,0),Vector3(x+.05,2.15,0),1.18,"3f4745",1.,16)
			g.solid(Vector3(0,3.4,0),Vector3(1.,.5,1.),"6f7672",.9,Vector3.ZERO,12)
			g.box(Vector3(0,3.4,0),Vector3(5.4,.06,.6),"8b8678")
			g.box(Vector3(0,2.1,1.17),Vector3(8.,.2,.04),"b1833c")
		2:
			for s in [-1,1]:
				g.box(Vector3(0,1.75,s*1.2),Vector3(8.6,1.4,.12),"6a5a45")
				g.box(Vector3(s*4.25,1.75,0),Vector3(.12,1.4,2.4),"6a5a45")
				for k in 7:g.box(Vector3(k*1.4-4.2,1.75,s*1.28),Vector3(.12,1.45,.08),"4b4136")
			for k in 9:g.solid(Vector3(k*.92-3.7,2.15,sin(k*2.)*.4),Vector3(1.7,1.,1.9),"2c2a29" if k%2 else "363230",.5,Vector3(0,k,0),7)
	b.wall(p,yaw,Vector2(4.6,1.3))

static func platform(b,p,long):
	for k in int(long/2.5):
		var g=at(b,p+Vector2((k+.5)*2.5-long*.5,0))
		g.box(Vector3(0,.035,0),Vector3(2.46,.09,4.6),"8b8678" if k%3 else "7d786c")
		g.box(Vector3(0,.085,2.15),Vector3(2.46,.02,.2),"c9a23f" if k%5 else "8f7a44")
		if k%3==1:
			g.rod(Vector3(0,0,-1.6),Vector3(0,3.1,-1.6),.09,"4f6a5a",1.,6)
			for s in [-1,1]:g.rod(Vector3(0,2.3,-1.6),Vector3(s*.7,3.1,-1.6),.05,"4f6a5a",1.,4)
			b.wall(p+Vector2((k+.5)*2.5-long*.5,-1.6),0.,Vector2(.14,.14))
		# What is left of the canopy.
		if k%4!=2:g.box(Vector3(0,3.2,-1.5),Vector3(2.46,.09,1.9),"5d6b63" if k%2 else "6b5a48",Vector3(-.14,0,.03*sin(k*2.)))

const AWNINGS=[["a5603f","cfc3a4"],["4f7a78","cfc3a4"],["8b8a5a","b9ad8c"],["7a3f38","c9b98a"]]
static func stall(b,p,yaw,k):
	if not b.open(p,[1.5,1.],yaw,.1):
		b.missed.append(["stall",p.round()])
		return
	var g=at(b,p,yaw)
	var torn=k%4==3
	for x in [-1.4,1.4]:
		g.rod(Vector3(x,0,-.8),Vector3(x,2.3,-.8),.05,"6b5640",1.,5)
		g.rod(Vector3(x,0,.8),Vector3(x,1.95 if not torn or x<0 else .9,.8),.05,"6b5640",1.,5)
	for j in 7:
		if torn and j>3:continue
		g.box(Vector3(j*.46-1.38,2.18,0),Vector3(.45,.04,2.2),AWNINGS[k%4][j%2],Vector3(.2,0,0))
		g.box(Vector3(j*.46-1.38,1.88,1.1),Vector3(.45,.24,.03),AWNINGS[k%4][j%2],Vector3(.1,0,0))
	g.box(Vector3(0,.78,.35),Vector3(2.9,.08,1.05),"8a7452")
	for x in [-1.3,1.3]:g.box(Vector3(x,.38,.35),Vector3(.1,.76,.9),"5d4836")
	g.box(Vector3(0,.42,.84),Vector3(2.8,.6,.04),"5b7074" if k%2 else "6b5a48")
	for j in 4:
		g.box(Vector3(j*.68-1.02,.88,.35),Vector3(.6,.16,.8),"cfd4cf" if j%2 else "9aa6a4")
		for f in 3:g.solid(Vector3(j*.68-1.2+f*.17,.98,.3+.12*(f%2)),Vector3(.1,.08,.52),["8f9ba0","a7b0ae","7c8a92"][f],.3,Vector3(0,.2*f-.2,0),5)
	g.box(Vector3(-1.,.25,-.6),Vector3(.7,.5,.5),"7a6a48",Vector3(0,.2,0))
	g.box(Vector3(.6,.18,1.5),Vector3(.6,.32,.44),"5f7f8c",Vector3(0,.5,0))
	b.low(p+Vector2(0,.35).rotated(-yaw),yaw,Vector2(1.45,.55))

# Out of reach in the harbour: hulls on their side, containers, a buoy.
static func adrift(b,p,n):
	var g=at(b,p,n*1.3,-1.5)
	match absi(n)%3:
		0:Props.container(g,"8c4a33",Vector3(0,-1.3,0),.2,true)
		1:
			g.solid(Vector3(0,.2,0),Vector3(2.6,1.6,8.4),"4f6a78",.8,Vector3(0,0,.5),8)
			g.box(Vector3(-.4,1.3,1.4),Vector3(1.6,1.2,2.),"c4c0b2",Vector3(0,0,.5))
		2:
			g.solid(Vector3(0,.5,0),Vector3(1.4,1.1,1.4),"8f3d2c",.8,Vector3(.1,0,.1),10)
			g.rod(Vector3(0,1.,0),Vector3(.2,2.6,.2),.08,"8f3d2c",.6,5)

# A gutted hall: broken brick around, doors on every side, columns and roof
# trusses overhead, goods left between them.
static func hall(b,p,yaw,half):
	b.own(p)
	var tint=Color(b.BRICK[b.rng.randi_range(0,4)])
	var stock=b.arena.stock
	var nx=int(half.x/1.25)
	var ny=int(half.y/1.25)
	for i in nx:
		for j in ny:
			if b.rng.randf()<.07:continue
			var q=p+Vector2(((i+.5)/nx*2.-1.)*half.x,((j+.5)/ny*2.-1.)*half.y).rotated(-yaw)
			stock.at(Vector3(q.x,0,q.y),yaw)
			stock.box(Vector3(0,.012,0),Vector3(half.x*2./nx-.05,.05,half.y*2./ny-.05),Color("7f7c74").darkened(.05+b.rng.randf()*.16))
			# A lane painted through the middle.
			if j==ny/2 and i%2:stock.box(Vector3(0,.04,0),Vector3(1.4,.02,.14),"b99a3f")
	stock.at()
	var x=b.rng.randf_range(.24,.34)
	b.ruin(p,yaw,Vector2(-half.x,half.y),half,[x,.74],tint,3.4,1.7)
	b.ruin(p,yaw,Vector2(half.x,-half.y),-half,[b.rng.randf_range(.3,.6)],tint,3.4,1.7)
	b.ruin(p,yaw,-half,Vector2(-half.x,half.y),[.5],tint,3.4,1.5)
	b.ruin(p,yaw,half,Vector2(half.x,-half.y),[.5],tint,3.4,1.5)
	var bays=int(half.x/2.6)
	for i in range(1,bays):
		var u=(float(i)/bays*2.-1.)*half.x
		var g=at(b,p+Vector2(u,0).rotated(-yaw),yaw)
		for s in [-1,1]:
			var z=s*half.y*.42
			g.box(Vector3(0,2.2,z),Vector3(.26,4.4,.26),"6a4a3c")
			b.wall(p+Vector2(u,z).rotated(-yaw),yaw,Vector2(.16,.16))
		if i%4!=2:P.truss(g,Vector3(0,4.4,-half.y),Vector3(0,4.4,half.y*(1. if i%3 else .3)),.6,8,"6a4a3c",.045)
		# Roof sheets hold on along the back only.
		if i%3:
			var c=Color(["7b6a58","5d6b63","7a4e3a"][i%3])
			for k in 2:g.box(Vector3(b.rng.randf_range(-.2,.2),4.75+k*.08,-half.y+.8+k*1.1),Vector3(half.x*2./bays*.9,.06,1.05),c.darkened(.1*k),Vector3(-.12,0,b.rng.randf_range(-.06,.06)))
	# Shelves in the bays, never in the middle lane or before a door.
	for i in bays*2:
		var u=((i+.5)/(bays*2.)*2.-1.)*(half.x-1.4)
		for s in [-1,1]:
			if b.rng.randf()<.35:continue
			var q=p+Vector2(u,s*half.y*.72).rotated(-yaw)
			var kind=b.rng.randi_range(0,4)
			if kind<2:
				if b.open(q,[1.5,.5],yaw,.75):rack(b,q,yaw,kind+i)
			else:b.add([["crates"],["pallets"],["spool"]][kind-2],q,yaw+b.rng.randf_range(-.2,.2),.75)

static func rack(b,p,yaw,n):
	var g=at(b,p,yaw)
	for x in [-1.4,0.,1.4]:
		for z in [-.42,.42]:g.box(Vector3(x,1.,z),Vector3(.09,2.,.09),"3f6a78")
	for y in [.3,1.1,1.9]:
		g.box(Vector3(0,y,0),Vector3(2.9,.07,.95),"a5603f")
		for j in 3:
			if (n+j+int(y*3))%3==0:continue
			g.box(Vector3(j*.92-.92,y+.27,.04*(j-1)),Vector3(.7,.46,.68),["8a7452","7a6a48","6b7052"][(j+n)%3],Vector3(0,.12*(j-1),0))
	b.wall(p,yaw,Vector2(1.5,.5))

# A gate in the outline: posts, a beam with the port's stripes, open wings.
static func gate(b,v):
	var near=b.area.near_road(v,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var wide=near.half+1.1
	var g=at(b,near.p,yaw)
	for s in [-1,1]:
		g.box(Vector3(s*wide,1.7,0),Vector3(.9,3.4,.9),"8b8678")
		g.box(Vector3(s*wide,3.5,0),Vector3(1.15,.24,1.15),"a59f90")
		g.box(Vector3(s*(wide+1.9),1.1,0),Vector3(2.9,2.2,.3),"7d786c")
		for k in 5:g.rod(Vector3(s*(wide-.5),.2,.3+k*.6),Vector3(s*(wide-.6),2.1,.3+k*.6),.045,"4b4a46",1.,4)
		for y in [.4,1.9]:g.rod(Vector3(s*(wide-.5),y,.2),Vector3(s*(wide-.6),y,2.9),.05,"4b4a46",1.,4)
		b.wall(near.p+Vector2(s*(wide+1.3),0).rotated(-yaw),yaw,Vector2(1.9,.45))
		b.wall(near.p+Vector2(s*(wide-.55),1.6).rotated(-yaw),yaw,Vector2(.15,1.35))
	P.truss(g,Vector3(-wide,4.1,0),Vector3(wide,4.1,0),.7,9,YELLOW,.06)
	P.hazard(g,Vector3(0,4.1,.42),wide*1.2,.5,9)

# Where the ferry used to land: a ramp into the water, chains and a pontoon.
static func ramp(b,p):
	var near=b.area.near_road(p,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var g=at(b,p,yaw)
	var out=1. if b.area.inside(p+Vector2(0,-6).rotated(-yaw)) else -1.
	for k in 6:g.box(Vector3(0,.04-.24*k,out*(k*1.5+1.)),Vector3(9.,.2,1.46),"6d6f69" if k%2 else "77736a",Vector3(out*.16,0,0))
	for s in [-1,1]:
		g.box(Vector3(s*4.9,.9,0),Vector3(.8,1.8,1.4),"8b8678")
		P.hazard(g,Vector3(s*4.9,1.2,.74),.8,.6,4)
		for k in 4:g.rod(Vector3(s*4.9,1.5-.3*k,out*k*1.8),Vector3(s*4.9,1.2-.3*k,out*(k+1)*1.8),.06,"3a2f28",1.,4)
		b.wall(p+Vector2(s*4.9,0).rotated(-yaw),yaw,Vector2(.5,.8))
	g.box(Vector3(.6,-1.1,out*13.),Vector3(10.,1.1,9.),"4a5a5c",Vector3(.03,.14,.05))
	for s in [-1,1]:g.box(Vector3(s*4.7+.6,-.1,out*13.),Vector3(.2,1.,8.6),YELLOW,Vector3(.03,.14,.05))

static func rails(b,a,c):
	var way=a.direction_to(c)
	var n=int(a.distance_to(c)/3.)
	for k in n:
		var g=at(b,a+way*(k+.5)*3.,-way.angle())
		g.box(Vector3(0,.03,0),Vector3(3.02,.07,.16),"8d8a86" if k%4 else "8a6a50")
		for s in [-1,1]:g.box(Vector3(0,.015,s*.24),Vector3(3.,.04,.14),"4d4a45")

# A low wall around the tanks.
static func bund(b,box):
	for e in [[box.position,Vector2(box.end.x,box.position.y)],[Vector2(box.end.x,box.position.y),box.end],[box.end,Vector2(box.position.x,box.end.y)],[Vector2(box.position.x,box.end.y),box.position]]:
		var way=e[0].direction_to(e[1])
		var span=e[0].distance_to(e[1])
		for k in int(span/2.):
			# One gap in each side to step through.
			if k==int(span/4.):continue
			var q=e[0]+way*(k*2.+1.)
			if not b.open(q,[.9,.2],-way.angle(),.05):continue
			var g=at(b,q,-way.angle())
			g.box(Vector3(0,.3,0),Vector3(2.02,.6,.26),"8b8475" if k%3 else "7d7568")
			g.box(Vector3(0,.62,0),Vector3(2.04,.08,.34),"b1833c" if k%2 else "5c5648")
			b.low(q,-way.angle(),Vector2(1.,.16))
