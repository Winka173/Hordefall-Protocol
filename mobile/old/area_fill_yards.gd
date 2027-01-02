extends RefCounted
# Plots for Last Fill and Line Nine: what a house stands on, what runs around it
# and how one gets in. A boundary is a line of panels with gates, broken here and
# there. It leaves out every road, wall and door it would block.
const P=preload("res://old/landmark_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Garage=preload("res://old/garage.gd")
const W=2.6
const OPEN=["bollard","jersey"]
const SHEETS=["6f7672","8a6a4a","5f7078","7b5a48"]

static func at(b,p,yaw=0.):
	b.own(p)
	b.hard.at(Vector3(p.x,0,p.y),yaw)
	return b.hard
static func earth(b,p,yaw=0.):
	b.own(p)
	b.arena.stock.at(Vector3(p.x,0,p.y),yaw)
	return b.arena.stock
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)

# ---- panels, W metres long --------------------------------------------------
static func panel(g,style,n):
	match style:
		"chain":
			g.rod(Vector3(-W*.5,0,0),Vector3(-W*.5,2.5,0),.05,"7f837a",1.,5)
			g.rod(Vector3(-W*.5,2.5,0),Vector3(-W*.5,2.95,.3),.035,"7f837a",1.,4)
			for y in [.1,2.45]:g.rod(Vector3(-W*.5,y,0),Vector3(W*.5,y,0),.03,"8b8f86",1.,4)
			for k in 2:g.rod(Vector3(-W*.5,2.65+k*.24,.1+k*.17),Vector3(W*.5,2.62+k*.24,.1+k*.17),.014,"5f625c",1.,3)
			if n==3:
				# Cut open and folded back.
				for k in 4:g.rod(Vector3(-W*.5,2.3-k*.6,0),Vector3(-.5-.2*k,2.4-k*.5,.1),.012,"82867d",1.,3)
				return
			for k in 6:
				var x=(k/6.-.5)*W
				var z=.12*sin(k*1.2+n)*float(n==2)
				g.rod(Vector3(x,.1,0),Vector3(x+W/6.,1.28,z),.012,"82867d",1.,3)
				g.rod(Vector3(x+W/6.,1.28,z),Vector3(x,2.45,0),.012,"82867d",1.,3)
				g.rod(Vector3(x+W/6.,.1,0),Vector3(x,1.28,z),.012,"82867d",1.,3)
				g.rod(Vector3(x,1.28,z),Vector3(x+W/6.,2.45,0),.012,"82867d",1.,3)
			if n==1:g.box(Vector3(0,1.5,.05),Vector3(.8,.5,.03),"c9b98a")
		"palisade":
			g.box(Vector3(-W*.5,1.2,-.05),Vector3(.12,2.4,.12),"4f5a55")
			for y in [.5,1.9]:g.box(Vector3(0,y,-.02),Vector3(W,.08,.06),"56625c")
			for k in 9:
				if n==3 and k in [4,5]:continue
				var lean=.12*sin(k*2.)*float(n==2)
				g.box(Vector3((k+.5)*W/9.-W*.5,1.15,.03),Vector3(.13,2.2,.03),"6b776f",Vector3(0,0,lean))
				g.solid(Vector3((k+.5)*W/9.-W*.5-lean*1.2,2.33,.03),Vector3(.14,.2,.05),"6b776f",.1,Vector3.ZERO,4)
		"brick":
			var tint=["7d5344","75493c","865a48","7d5344"][n]
			g.box(Vector3(0,.42,0),Vector3(W,.84,.3),tint)
			g.box(Vector3(0,.88,0),Vector3(W,.1,.4),"9a9284")
			g.box(Vector3(-W*.5,.8,0),Vector3(.46,1.6,.46),tint)
			g.box(Vector3(-W*.5,1.65,0),Vector3(.56,.12,.56),"9a9284")
			if n!=3:
				g.rod(Vector3(-W*.5,1.55,0),Vector3(W*.5,1.55,0),.03,"33382f",1.,4)
				for k in 7:g.rod(Vector3((k+.7)*W/7.-W*.5,.9,0),Vector3((k+.7)*W/7.-W*.5,1.7,0),.022,"33382f",1.,4)
			else:
				for k in 5:g.box(Vector3(k*.4-.8,.12,.5+.2*sin(k*2.)),Vector3(.32,.2,.2),tint,Vector3(.2*k,k,0))
		"board":
			for x in [-W*.5,0.]:g.box(Vector3(x,1.1,-.1),Vector3(.12,2.2,.12),"5d4c3d")
			for k in 4:
				var h=2.1-.18*((k*3+n)%3)
				if n==3 and k==2:h=.8
				g.box(Vector3((k+.5)*W/4.-W*.5,h*.5,.02*(k%2)),Vector3(W/4.-.02,h,.06),SHEETS[(k+n)%4],Vector3(0,0,.03*sin(k*2.+n)))
				for u in [-.16,.16]:g.box(Vector3((k+.5)*W/4.-W*.5+u,h*.5,.06),Vector3(.05,h-.04,.04),Color(SHEETS[(k+n)%4]).darkened(.18))
		"jersey":
			g.box(Vector3(0,.14,0),Vector3(W-.12,.28,.62),"8b867a")
			g.box(Vector3(0,.55,0),Vector3(W-.12,.62,.26),"97917f",Vector3.ZERO if n!=2 else Vector3(0,.04,0))
			if n!=1:P.hazard(g,Vector3(0,.62,.15),1.4,.22,5)
		"bollard":
			for x in [-W*.25,W*.25]:
				g.rod(Vector3(x,0,0),Vector3(x+(.1 if n==2 else 0.),.95,0),.11,"b1833c" if n!=1 else "8b8d84",1.,8)
				g.rod(Vector3(x,.68,0),Vector3(x,.78,0),.118,"3b3a38",1.,8)
		"log":
			for k in 7:
				var h=1.5+.3*sin(k*2.3+n)
				if n==3 and k in [3,4]:h=.5
				g.rod(Vector3((k+.5)*W/7.-W*.5,0,0),Vector3((k+.5)*W/7.-W*.5,h,.03*sin(k)),.17,["6d5440","7a6048","604a38"][k%3],.86,7)
			g.box(Vector3(0,1.,.17),Vector3(W,.1,.08),"54402f")
		"pale":
			g.box(Vector3(-W*.5,.6,0),Vector3(.12,1.2,.12),"8f8875")
			for y in [.35,.85]:g.box(Vector3(0,y,-.05),Vector3(W,.08,.05),"8f8875")
			for k in 8:
				if (k*3+n)%7==0 or n==3 and k>4:continue
				g.box(Vector3((k+.5)*W/8.-W*.5,.52,0),Vector3(.14,1.,.03),"a9a18b" if k%3 else "979079",Vector3(0,0,.05*sin(k*3.+n)))
		"stone":
			for k in 5:
				for j in 2:
					if n==3 and j==1 and k in [1,2]:continue
					P.rock(g,Vector3((k+.5+.3*j)*W/5.-W*.5,.2+j*.36,.05*sin(k*3.)),Vector3(.62,.42,.5),["8a7f70","7d7364","948a78"][(k+j)%3],k+j+n)
		"rope":
			g.rod(Vector3(-W*.5,0,0),Vector3(-W*.5,1.,0),.06,"8f6a48",1.,6)
			g.rod(Vector3(-W*.5,.9,0),Vector3(0,.66,0),.03,"b7a37c",1.,4)
			g.rod(Vector3(0,.66,0),Vector3(W*.5,.9,0),.03,"b7a37c",1.,4)

# line: [[x,y],...]; gates: [[metres along, half width, leaf]], leaf in
# "slide", "swing", "" (just a gap).
static func boundary(b,style,line,gates=[],lost=.07,gap=.5):
	var run=0.
	var pts=line.map(func(q):return q if q is Vector2 else Vector2(q[0],q[1]))
	for i in pts.size()-1:
		var a=pts[i]
		var c=pts[i+1]
		var n=maxi(1,roundi(a.distance_to(c)/W))
		var way=a.direction_to(c)
		var yaw=-way.angle()
		for k in n:
			var p=a.lerp(c,(k+.5)/n)
			var x=run+a.distance_to(p)
			if gates.any(func(v):return absf(x-v[0])<v[1]+W*.4):continue
			if b.rng.randf()<lost or b.area.road_gap(p)<gap or not b.area.inside(p):continue
			if b.plan.get("RAILS") and b.plan.RAILS.any(func(r):return b.plan.to_line(p,r[0])<2.2):continue
			if not b.open(p,[W*.46,.16],yaw,.0):continue
			var kind=(absi(int(p.x*3.1)+int(p.y*1.7))%4) if b.rng.randf()<.55 else 0
			Pine_lay(b,style,kind,p,yaw)
			if style=="bollard":
				for s in [-1,1]:b.wall(off(p,yaw,s*W*.25,0),yaw,Vector2(.12,.12))
			elif style in ["board"]:b.wall(p,yaw,Vector2(W*.5,.14))
			elif kind!=3 or style in ["jersey","brick","stone","log"]:b.low(p,yaw,Vector2(W*.5,.16))
			else:
				# A torn panel lets one through on one side.
				b.low(off(p,yaw,-W*.4,0),yaw,Vector2(W*.1,.14))
		for v in gates:
			if v[0]>=run and v[0]<run+a.distance_to(c) and v.size()>2:leaf(b,style,a+way*(v[0]-run),yaw,v[1],v[2])
		run+=a.distance_to(c)

static func Pine_lay(b,style,kind,p,yaw):
	var key="yard %s %d"%[style,kind]
	if not b.stamps.has(key):b.stamps[key]=Pine.stamp(func(g):panel(g,style,kind),[])
	b.own(p)
	b.copy(b.stamps[key],b.shells if style in ["brick","board","log","pale","stone","jersey"] else b.hard,p,yaw)

# Posts and an open leaf. The way through stays free.
static func leaf(b,style,p,yaw,half,kind):
	var tall=2.7 if style in ["chain","palisade","board"] else 1.7
	var iron="5b665f" if style!="log" else "604a38"
	for s in [-1,1]:
		var q=off(p,yaw,s*(half+.1),0)
		if b.area.road_gap(q)<.2 or not b.open(q,[.15,.15],yaw,.0,true):continue
		var g=at(b,q,yaw)
		g.box(Vector3(0,tall*.5,0),Vector3(.26,tall,.26),iron)
		g.solid(Vector3(0,tall+.1,0),Vector3(.32,.2,.32),"c9a24a",.5,Vector3.ZERO,6)
		b.wall(q,yaw,Vector2(.15,.15))
	b.keep(p,Vector2(half,2.2),yaw)
	if kind=="slide":
		var q=off(p,yaw,half*2.+.3,-.45)
		if b.area.road_gap(q)>half+.4 and b.open(q,[half*.8,.1],yaw,.0,true):
			var g=at(b,q,yaw)
			g.box(Vector3(0,.22,0),Vector3(half*2.,.14,.1),iron)
			g.box(Vector3(0,2.1,0),Vector3(half*2.,.1,.08),iron)
			for k in int(half*3.):g.rod(Vector3((k+.5)/int(half*3.)*half*2.-half,.25,0),Vector3((k+.5)/int(half*3.)*half*2.-half,2.1,0),.03,iron,1.,4)
			P.hazard(g,Vector3(0,1.2,.06),half*1.2,.24,6)
			b.low(q,yaw,Vector2(half,.12))
	elif kind=="swing":
		for s in [-1,1]:
			var g=at(b,off(p,yaw,s*half,0),yaw+s*1.3+(PI if s>0 else 0.))
			for y in [.25,1.05]:g.box(Vector3(half*.45,y,0),Vector3(half*.9,.08,.06),iron)
			for k in 5:g.box(Vector3((k+.5)*half*.18,.65,0),Vector3(.07,.95,.05),iron)
			g.rod(Vector3(0,.25,0),Vector3(half*.9,1.05,0),.03,iron,1.,4)

# ---- floors -------------------------------------------------------------------
# Poured slabs with joints, stains and cracks. poly in metres, yaw of the joints.
static func slabs(b,poly,yaw=0.,step=4.4,line="5f5b54",room=1.):
	var pts=PackedVector2Array(poly.map(func(q):return q if q is Vector2 else Vector2(q[0],q[1])))
	var box=Rect2(pts[0],Vector2.ZERO)
	for q in pts:box=box.expand(q)
	var mid=box.get_center()
	var n=int(box.size.length()*.5/step)+1
	for j in range(-n,n+1):
		for i in range(-n,n+1):
			var p=mid+Vector2(i,j).rotated(-yaw)*step
			if not Geometry2D.is_point_in_polygon(p,pts) or b.area.road_gap(p)<room:continue
			var g=earth(b,p,yaw)
			g.box(Vector3(step*.5,.008,0),Vector3(.08,.014,step-.1),line)
			g.box(Vector3(0,.008,step*.5),Vector3(step-.1,.014,.08),line)
			var k=absi(i*7+j*13+int(mid.x))
			if k%6==2:g.solid(Vector3(sin(k)*1.3,.014,cos(k)*1.1),Vector3(1.3+sin(k*2.)*.5,.012,1.),"45403b",.6,Vector3(0,k,0),7)
			if k%7==4:
				for s in 3:g.box(Vector3(-1.2+s*.9,.014,.5*sin(s*2.+k)),Vector3(.95,.012,.05),"4b4640",Vector3(0,.5*sin(k+s),0))
			if k%17==9:
				g.solid(Vector3(1.,.016,-1.),Vector3(.9,.014,.9),"4d4f4c",1.,Vector3.ZERO,12)
				g.box(Vector3(1.,.026,-1.),Vector3(.5,.01,.07),"6b6d68")

# Painted bays: from p along yaw, n of them, this wide and deep. Every fifth one
# is hatched.
static func bays(b,p,yaw,n,wide=2.8,deep=5.,tint="b9ae92",hatch=5):
	for k in n+1:
		var q=off(p,yaw,k*wide,0)
		if b.area.road_gap(q)<.8 or not b.area.inside(q):continue
		var g=earth(b,q,yaw)
		if (k*7+n)%6:g.box(Vector3(0,.018,0),Vector3(.12,.02,deep),tint)
		else:g.box(Vector3(0,.018,deep*.2),Vector3(.12,.02,deep*.5),tint)
		if k<n:
			g.box(Vector3(wide*.5,.05,-deep*.5+.5),Vector3(1.6,.12,.2),"8d887b")
			if k%hatch==hatch-1:
				for s in 4:g.box(Vector3(wide*.5,.018,-deep*.3+s*1.),Vector3(wide-.5,.02,.16),"b1833c",Vector3(0,.5,0))

static func arrow(b,p,yaw,tint="b9ae92"):
	if b.area.road_gap(p)<.6:return
	var g=earth(b,p,yaw)
	g.box(Vector3(0,.02,-.5),Vector3(.24,.02,2.),tint)
	for s in [-1,1]:g.box(Vector3(s*.34,.02,.55),Vector3(.24,.02,1.),tint,Vector3(0,-s*.75,0))

# ---- a house on its lot --------------------------------------------------------
# kind: "town" slabs, painted bays and bollards; "home" path, picket and beds;
# "works" slabs behind chain link; "farm" beaten earth and a stone wall.
static func house(b,h,kind):
	var p=h[0]
	var yaw=h[3]
	var half=h[4].footprint*Vector2(3.75,2.8)
	var side=half.x+2.3
	var back=half.y+2.2
	var front=half.y+1.
	while front<half.y+9. and b.area.road_gap(off(p,yaw,0,front+.5))>.9 and b.area.inside(off(p,yaw,0,front)):front+=.4
	var road=b.area.road_gap(off(p,yaw,0,front+.6))<1.4
	var far=maxf(front,half.y+3.)
	var step=1.9
	var nx=ceili(side*2./step)
	var nz=ceili((far+back)/step)
	for i in nx:
		for j in nz:
			var x=(i+.5)*step-nx*step*.5
			var z=(j+.5)*step-back
			var q=off(p,yaw,x,z)
			if b.area.road_gap(q)<1. or not b.area.inside(q) or absf(x)<half.x+.4 and absf(z)<half.y+.4:continue
			if b.plan.get("RAILS") and b.plan.RAILS.any(func(r):return b.plan.to_line(q,r[0])<2.6):continue
			if not b.open(q,[.8,.8],yaw,.0,true):continue
			var k=absi(i*5+j*11+int(p.x))
			var g=earth(b,q,yaw)
			if kind in ["town","works"]:
				var c=Color("8b877d" if kind=="town" else "7b7973").darkened(.035*(k%4))
				if k%13==7:
					g.solid(Vector3(0,.012,0),Vector3(1.5,.03,1.3),"6d6353",.7,Vector3(0,k,0),7)
					P.grass(g,Vector3(.2,0,.1),.5)
				else:g.box(Vector3(0,.014,0),Vector3(step-.05,.05,step-.05),c)
			elif absf(x)<1.9 and z>0. or k%6==0:
				g.solid(Vector3(.1*sin(k),.01,.1*cos(k)),Vector3(2.3,.03,2.1),"8d7b5a" if kind=="farm" else "8f8469",.85,Vector3(0,k,0),8)
	if kind=="town" and road:
		for s in [-1,1]:bays(b,off(p,yaw,s*(side*.5+.7)-1.4,front-2.),yaw,1,2.8,3.6)
	var style={"town":["brick","bollard"],"home":["pale","pale"],"works":["chain","chain"],"farm":["stone","pale"]}[kind]
	var f=front-.2
	var gate=back+far*.35 if b.rng.randf()<.5 else back*2.+side*2.+far*.4
	boundary(b,style[0],[off(p,yaw,-side,f),off(p,yaw,-side,-back),off(p,yaw,side,-back),off(p,yaw,side,f)],[[gate,1.5]],.1)
	if road:boundary(b,style[1],[off(p,yaw,-side,f),off(p,yaw,side,f)],[[side,2.1,"swing" if kind!="town" else ""]],.1,.35)
