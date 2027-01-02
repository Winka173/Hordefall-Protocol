extends RefCounted
# Set pieces of White Silence. `b` is the builder in area_build.gd. Local x runs
# to the right and z towards the camera when the yaw is 0.
const Pine=preload("res://old/area_pine_parts.gd")
const Kit=preload("res://old/area_modern.gd")
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const SNOW=["d9e1e4","cdd7dc","c2ced5"]
const ICE=["8fb9c4","a9ccd3","6f9fae"]
const LOG=["6b4c35","5b402d","775840","634a37"]
const RED="a33d2c"
const CLOTH=["a33d2c","c08a3a","4d6f7d","7a8a5c"]

static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func earth(b,p,yaw=0.):return Pine.earth(b,p,yaw)
static func wood(b,p,yaw=0.):return Pine.wood(b,p,yaw)
static func iron(b,p,yaw=0.):return Kit.hard(b,p,yaw)

static func lay(b,key,draw,p,yaw,natural=false):
	b.own(p)
	if not b.stamps.has(key):b.stamps[key]=Pine.stamp(draw,null)
	b.copy(b.stamps[key],b.arena.stock if natural else b.hard,p,yaw)

static func furnish(b,plan):
	plant(b)
	plan.relief.dress(b)
	keepers(b,plan)
	cableway(b,plan)
	ferry(b,Vector2(40,-21),.2)
	convoy(b)
	village(b)
	church(b)
	springs(b,plan)
	station(b,plan)
	yard(b)
	for v in plan.HALLS:Pine.shed(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]),v[5])
	huts(b)
	herd(b)
	ridge(b)
	route(b)
	black(b)
	for v in plan.DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	for v in plan.SHUT:Pine.gate(b,Vector2(v[0],v[1]))
	grove(b,plan)

# Ground that has to stay white and empty.
static func keepers(b,plan):
	for v in [[26,-103,13,11],[-46,84,9,9],[116,-42,8,6],[-24,-28,18,7]]:b.keep(Vector2(v[0],v[1]),Vector2(v[2],v[3]))
	for v in plan.POOLS:b.keep(Vector2(v[0],v[1]),Vector2(v[2]+1.,v[3]+1.))

# ---- trees under snow ------------------------------------------------------
# Skirts of dark needles, each with a white upper side.
static func fir(g,h,n,tiers=5):
	g.leaf(true,g.tone(h,n))
	var lean=Vector3(sin(n*3.)*.04,0,cos(n*2.)*.04)*h
	g.rod(Vector3.ZERO,lean*.8+Vector3(0,h*.8,0),.05*h*.62,LOG[1],.4,6)
	var dark=[Color("26383a"),Color("2e4240"),Color("35473f")][int(n*7.)%3]
	for k in tiers:
		var u=float(k)/tiers
		var y0=h*(.17+.66*u)
		var y1=y0+h*(.40-.15*u)
		var r=h*(.285-.215*u)*(1.+.10*sin(n*5.+k*2.))
		var peak=lean*(y1/h)+Vector3(0,minf(y1,h*1.02),0)
		var foot=[]
		var brow=[]
		for i in 10:
			var a=i*TAU/10.+k*.7+n
			var far=r*((1.08+.14*sin(i*2.7+n)) if i%2 else .64)
			var q=lean*(y0/h)+Vector3(cos(a)*far,y0-(.05*h if i%2 else -.03*h),sin(a)*far)
			foot.append(q)
			brow.append(q.lerp(peak,.30+.16*sin(i*3.+k+n)))
		for i in 10:
			var j=(i+1)%10
			g.tri(g.frame*foot[i],g.frame*foot[j],g.frame*brow[i],dark.lightened(.05*(i%2)))
			g.tri(g.frame*foot[j],g.frame*brow[j],g.frame*brow[i],dark)
			g.tri(g.frame*brow[i],g.frame*brow[j],g.frame*peak,Color(SNOW[(i+k)%3]).darkened(.05*(i%2)))
	g.leaf(false)

static func bush(g,n):
	g.leaf(true)
	for k in 5:
		var a=k*1.7+n
		var tip=Vector3(cos(a)*.6,.7+.2*sin(k*3.),sin(a)*.6)
		g.rod(Vector3.ZERO,tip,.025,LOG[k%4],.5,4)
		g.rod(tip*.6,tip*.6+Vector3(cos(a+1.)*.35,.3,sin(a+1.)*.3),.016,LOG[1],.5,3)
	g.solid(Vector3(0,.14,0),Vector3(1.3,.3,1.1),SNOW[int(n*3.)%3],.5,Vector3(0,n,0),8)
	for k in 3:g.solid(Vector3(cos(k*2.1+n)*.34,.46+.1*k,sin(k*2.1+n)*.34),Vector3(.5,.18,.44),SNOW[k],.5,Vector3(.1,k,.1),6)
	g.leaf(false)

# A bare birch with snow in its forks.
static func birch(g,n):
	g.leaf(true,g.tone(4.,n))
	var h=4.4+.5*sin(n)
	g.rod(Vector3.ZERO,Vector3(.12,h*.55,0),.13,"b9b6aa",.7,7)
	for k in 5:g.box(Vector3(.05,.4+k*.42,.1),Vector3(.14,.05,.08),"3d3835")
	for k in 6:
		var a=k*TAU/6.+n
		var from=Vector3(.1,h*(.34+.04*k),0)
		var tip=from+Vector3(cos(a)*1.1,h*.34,sin(a)*1.1)
		g.rod(from,tip,.055,"a5a197",.4,5)
		for s in [-1,1]:g.rod(from.lerp(tip,.55),from.lerp(tip,.55)+Vector3(cos(a+s*.7)*.7,.7,sin(a+s*.7)*.7),.028,"6b625a",.4,4)
		g.solid(from.lerp(tip,.4)+Vector3.UP*.06,Vector3(.4,.09,.16),SNOW[k%3],.6,Vector3(0,-a,.5),5)
	g.solid(Vector3(0,.1,0),Vector3(1.2,.22,1.1),SNOW[1],.5,Vector3(0,n,0),8)
	g.leaf(false)

# The common rows and the trees of the valley take their winter form here.
static func plant(b):
	for v in 3:
		for h in [2.6,3.4,3.8,4.4,5.]:b.stamps[str(["pine",h],v)]=Pine.stamp(func(g):fir(g,h*1.12,v*2.3+h),[[0,0,.5,.5]])
		b.stamps[str(["reeds","bush"],v)]=Pine.stamp(func(g):bush(g,v*2.3+.7),[])
		b.stamps[str(["oak"],v)]=Pine.stamp(func(g):birch(g,v*2.3+.7),[[0,0,.5,.5]])
		for step in range(3,13):
			for coarse in [false,true]:b.stamps["black %d %d %s"%[step,v,coarse]]=Pine.stamp(func(g):fir(g,step*.6,v*1.9+step,3 if coarse else 5),[])

# ---- snow ------------------------------------------------------------------
# A shovelled bank along points: soft on top, stops bodies, shots pass.
static func bank(b,points,gaps=[],high=.9,wide=1.3):
	for v in Kit.along(points,1.7):
		if Kit.gap(v[2],v[3],gaps) or b.area.road_gap(v[0])<.5 or not b.open(v[0],[v[3]*.4,wide*.35],v[1],.05):continue
		var n=Kit.wear(v[0],4.)
		var h=high*(.75+.5*n)
		var g=earth(b,v[0],v[1]+.2*sin(v[2]*2.))
		g.solid(Vector3(0,h*.42,0),Vector3(v[3]*1.35,h*.9,wide*1.25),SNOW[1],.62,Vector3(0,.2*n,0),8)
		g.solid(Vector3(.2*sin(v[2]*3.),h*.86,-.06),Vector3(v[3]*.95,h*.34,wide*.72),SNOW[0],.55,Vector3(0,n,.06*sin(v[2])),7)
		b.low(v[0],v[1],Vector2(v[3]*.5,wide*.42))

static func mound(g,p,size,n):
	g.solid(p+Vector3(0,size.y*.3,0),Vector3(size.x*1.2,size.y*.62,size.z*1.2),SNOW[2],.74,Vector3(0,n,0),11)
	g.solid(p+Vector3(.06*size.x,size.y*.68,-.04*size.z),Vector3(size.x*.88,size.y*.5,size.z*.86),SNOW[1],.6,Vector3(.04*sin(n),n*2.,.04),10)
	g.solid(p+Vector3(-.04*size.x,size.y*.94,-.05*size.z),Vector3(size.x*.5,size.y*.24,size.z*.5),SNOW[0],.4,Vector3(0,n*3.,.03),9)

static func lantern(b,p,y,glow):
	iron(b,p).box(Vector3(0,y+.2,0),Vector3(.26,.05,.26),"2f3436")
	b.hard.box(Vector3(0,y-.18,0),Vector3(.24,.05,.24),"2f3436")
	glow.box(Vector3(p.x,y,p.y),Vector3(.17,.3,.17),"ffc061")

# A painted name board at a place in the frame of p.
static func plate(b,p,yaw,at,text,size=.014):
	var label=Label3D.new()
	b.arena.add_child(label)
	label.font=Kit.FONT
	label.font_size=64
	label.pixel_size=size
	label.outline_size=0
	label.modulate=Color("3a2c22")
	label.text=text
	label.shaded=true
	label.position=Vector3(p.x,0,p.y)+Basis(Vector3.UP,yaw)*at
	label.rotation.y=yaw

static func shine(b,glow):
	if not glow.filled():return
	var node=glow.build(b.arena)
	node.material_override=Kit.lit()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# ---- the ice ---------------------------------------------------------------
# Fishing huts in a ring round the call point, each on runners beside its hole.
static func hut(g,n):
	var tint=Color(CLOTH[n%4]).lerp(Color("8a8376"),.35)
	for s in [-1,1]:g.box(Vector3(0,.12,s*.8),Vector3(2.9,.16,.16),LOG[0])
	g.box(Vector3(0,.3,0),Vector3(2.5,.12,2.),LOG[2])
	for k in 7:
		for s in [-1,1]:
			if s>0 and k in [2,3]:continue
			g.box(Vector3((k-3)*.35,1.25,s*.98),Vector3(.33,1.8,.06),tint.darkened(.06*((k+n)%3)))
	for s in [-1,1]:
		for k in 5:g.box(Vector3(s*1.22,1.25+.1*(2-absi(k-2)),(k-2)*.39),Vector3(.06,1.8+.2*(2-absi(k-2)),.37),tint.darkened(.08*((k+n)%2)))
		g.box(Vector3(0,2.38,s*.55),Vector3(2.8,.08,1.24),"4f4a45",Vector3(s*.34,0,0))
		g.solid(Vector3(.1*n-.1,2.47,s*.55),Vector3(2.7,.16,1.16),SNOW[n%3],.84,Vector3(s*.34,0,0),7)
	g.box(Vector3(-1.24,1.5,0),Vector3(.05,.5,.6),"d8b878" if n%2 else "2e3a3c")
	g.rod(Vector3(.8,2.2,-.4),Vector3(.8,3.2,-.4),.09,"3b3d3d",1.,7)
	g.solid(Vector3(.8,3.26,-.4),Vector3(.3,.1,.3),"3b3d3d",.5,Vector3.ZERO,7)
	# The door leans open, the hole and a stool stand in front.
	g.box(Vector3(.2,1.2,1.32),Vector3(.7,1.75,.06),tint.darkened(.2),Vector3(0,.9,0))
	g.solid(Vector3(-.9,.03,2.1),Vector3(.95,.05,.95),"cfe0e4",1.,Vector3.ZERO,11)
	g.solid(Vector3(-.9,.05,2.1),Vector3(.66,.05,.66),"14262e",1.,Vector3.ZERO,11)
	g.box(Vector3(.05,.42,2.2),Vector3(.42,.07,.4),LOG[2])
	for x in [-.12,.22]:g.box(Vector3(x,.2,2.2),Vector3(.06,.4,.34),LOG[1])
	g.rod(Vector3(-.1,.1,2.),Vector3(-.85,.95,2.1),.02,LOG[0],1.,4)
	for k in 3:g.solid(Vector3(.6+.2*k,.06,2.4+.1*(k%2)),Vector3(.12,.07,.42),"9aa9ad",.6,Vector3(0,.4*k,0),6)

static func huts(b):
	var glow=Geo.new()
	for v in [[-15,7.6,68,0],[-17.4,-3,92,1],[-12.4,-12.6,128,2],[2,-17,176,3],[14.6,-11,-128,0],[19.4,-1,-95,1],[7,19.4,-8,2],[-6,18.6,18,3]]:
		var p=Vector2(v[0],v[1])
		var yaw=deg_to_rad(v[2])
		if not b.open(p,[1.5,1.2],yaw,.1):
			b.missed.append(["hut",p])
			continue
		lay(b,"hut %d"%v[3],func(g):hut(g,v[3]),p,yaw)
		b.wall(p,yaw,Vector2(1.3,1.05))
		b.keep(off(p,yaw,-.4,2.1),Vector2(1.2,.8),yaw)
		lantern(b,off(p,yaw,1.05,1.2),1.9,glow)
	shine(b,glow)

# Reindeer, caught in mid-step by one night's cold. They all face the far shore.
static func deer(g,n):
	var coat=Color(["8d8172","7a6f63","9a8f80"][n%3])
	var down=.12*(n%2)
	g.solid(Vector3(0,1.02,0),Vector3(1.35,.56,.46),coat,.88,Vector3(0,0,.03),8)
	g.solid(Vector3(.05,1.3,0),Vector3(1.3,.14,.44),SNOW[n%3],.6,Vector3(0,0,.03),7)
	g.solid(Vector3(.62,1.,0),Vector3(.46,.6,.44),"b5ab9b",.8,Vector3(0,0,-.2),7)
	g.rod(Vector3(.66,1.12,0),Vector3(1.08,1.5-down,0),.15,"b5ab9b",.72,6)
	g.solid(Vector3(1.26,1.52-down,0),Vector3(.5,.24,.2),coat.darkened(.1),.7,Vector3(0,0,-.35),6)
	g.solid(Vector3(1.2,1.66-down,0),Vector3(.3,.07,.18),SNOW[0],.6,Vector3(0,0,-.3),6)
	for i in 4:
		var x=.5 if i<2 else -.52
		var s=1 if i%2 else -1
		var swing=.22*sin(i*2.6+n*1.3)
		g.rod(Vector3(x,.85,s*.14),Vector3(x+swing*.4,.44,s*.15),.085,coat.darkened(.12),.7,5)
		g.rod(Vector3(x+swing*.4,.44,s*.15),Vector3(x+swing,.02,s*.15),.05,coat.darkened(.25),.8,5)
	if n%4!=3:
		for s in [-1,1]:
			var root=Vector3(1.1,1.66-down,s*.08)
			var bend=root+Vector3(-.26,.42,s*.3)
			g.rod(root,bend,.035,"c7b99b",.8,4)
			g.rod(bend,bend+Vector3(.3,.42,s*.1),.028,"c7b99b",.6,4)
			for k in 3:g.rod(bend+Vector3(.09*k,.12*k,.03*s*k),bend+Vector3(.09*k-.2,.12*k+.2,.05*s*k),.02,"c7b99b",.5,3)
			g.rod(root.lerp(bend,.4),root.lerp(bend,.4)+Vector3(.3,.12,0),.022,"c7b99b",.5,3)
	g.solid(Vector3(0,.05,0),Vector3(1.7,.12,.8),SNOW[2],.7,Vector3(0,n,0),9)
	for k in 3:g.solid(Vector3(-.4+k*.4,.7,0),Vector3(.05,.22,.05),ICE[1],.1,Vector3(PI,0,0),4)

static func herd(b):
	for i in 11:
		for j in 4:
			var p=Vector2(-41.+i*3.4+.9*sin(j*2.+i),-31.6+j*2.7+.7*sin(i*1.7+j*3.)+i*.42)
			if Kit.wear(p,3.)<.16 or not b.area.inside(p) or p.length()<21.:continue
			var yaw=-.12+.2*sin(i*3.+j)
			var n=(i*3+j*5)%8
			lay(b,"deer %d"%n,func(g):deer(g,n),p,yaw,true)
			b.low(p,yaw,Vector2(.78,.26))
	# One of them turned round.
	var last=Vector2(-46,-24.6)
	if b.area.inside(last):
		lay(b,"deer 1",func(g):deer(g,1),last,2.6,true)
		b.low(last,2.6,Vector2(.78,.26))

# The road across the ice: marker rods with rags, in pairs, a lantern now and then.
static func route(b):
	var glow=Geo.new()
	for line in [[[-4,45],[-3,14.6]],[[4,-20],[9,-48],[15,-70]],[[-20,1.4],[-60,2]],[[22,-2],[70,-3.4],[88,-3]]]:
		for v in Kit.along(line,7.):
			for s in [-1,1]:
				var p=v[0]+Vector2(0,s*2.2).rotated(-v[1])
				if not b.open(p,[.2,.2],0.,.1) or b.area.road_gap(p)<.4:continue
				var g=iron(b,p,v[2])
				g.rod(Vector3.ZERO,Vector3(.08*sin(v[2]),2.1,.05*s),.035,RED if int(v[2]/7.)%2 else "c9b27a",1.,5)
				g.box(Vector3(.26,1.86,.02),Vector3(.5,.26,.02),RED,Vector3(.1,.3,.12*s))
				if s>0 and int(v[2]/7.)%3==1:lantern(b,p+Vector2(.05,.06),1.5,glow)
	shine(b,glow)

# Pressure ridge: floes pushed up on edge, waist high, with two ways through.
static func ridge(b):
	for v in Kit.along([[14,33],[25,25],[39,23],[52,13],[64,7]],1.9):
		if Kit.gap(v[2],v[3],[[13,5],[37,5]]) or not b.open(v[0],[.8,.5],v[1],.1):continue
		var g=iron(b,v[0],v[1])
		for k in 4:
			var u=Kit.wear(v[0]+Vector2(k,0),5.)
			var high=.8+1.3*u
			g.box(Vector3((k-1.5)*.5,high*.36,.36*sin(k*2.+v[2])),Vector3(.9+.7*u,high,.24),Color(ICE[(k+int(v[2]))%3]).lightened(.12*u),Vector3(.5*cos(k*2.+v[2]),k*1.1+v[2],.5*sin(k*3.)))
		g.solid(Vector3(0,.16,.3),Vector3(2.,.4,1.6),SNOW[int(v[2])%3],.6,Vector3(0,v[2],0),8)
		b.low(v[0],v[1],Vector2(v[3]*.5,.55))

# Three trucks set out with the evacuees. Two are nose down in the hole.
static func lorry(g,n):
	var cab=Color(["5f6a4c","7d4a3a","56666c"][n])
	g.box(Vector3(2.1,1.3,0),Vector3(1.7,1.5,2.1),cab)
	g.box(Vector3(2.15,2.3,0),Vector3(1.4,.7,1.9),cab.lightened(.05))
	g.box(Vector3(2.87,2.24,0),Vector3(.05,.5,1.7),"2a3b42")
	g.box(Vector3(3.2,1.05,0),Vector3(.9,.9,1.7),cab.darkened(.08))
	g.box(Vector3(3.68,.95,0),Vector3(.06,.6,1.4),"2f3436")
	for s in [-1,1]:g.solid(Vector3(3.7,1.1,s*.68),Vector3(.24,.08,.24),"d9d3b8",.8,Vector3(0,0,PI*.5),8)
	g.box(Vector3(-.8,.95,0),Vector3(4.6,.2,2.3),LOG[1])
	for s in [-1,1]:
		for k in 3:g.box(Vector3(-.8,1.2+k*.26,s*1.12),Vector3(4.5,.22,.06),LOG[k])
	# Bows of the tilt with the canvas gone on one side.
	for k in 4:P.tube(g,[Vector3(-2.8+k*1.35,1.9,-1.1),Vector3(-2.8+k*1.35,2.9,-.8),Vector3(-2.8+k*1.35,3.1,0),Vector3(-2.8+k*1.35,2.9,.8),Vector3(-2.8+k*1.35,1.9,1.1)],.04,"3b3d3d",5)
	for k in 3:
		g.box(Vector3(-2.1+k*1.35,2.5,-1.),Vector3(1.32,1.1,.04),"7c7a62",Vector3(-.28,0,0))
		if k!=n%3:g.box(Vector3(-2.1+k*1.35,3.05,-.42),Vector3(1.32,.05,.86),"858369",Vector3(-.22,0,0))
	g.solid(Vector3(-1.4,3.18,-.4),Vector3(2.4,.14,.8),SNOW[n%3],.7,Vector3(-.2,0,0),7)
	for x in [2.6,-1.2,-2.4]:
		for s in [-1,1]:g.rod(Vector3(x,.5,s*.86),Vector3(x,.5,s*1.2),.5,"26292a",1.,12)

static func convoy(b):
	var sunk=[[-37.6,11.6,14,-.42,-1.25],[-29.6,13.2,-22,-.62,-1.7]]
	for i in 2:
		var v=sunk[i]
		var p=Vector2(v[0],v[1])
		b.own(p)
		b.hard.frame=Transform3D(Basis.from_euler(Vector3(.1*(1 if i else -1),deg_to_rad(v[2]),v[3])),Vector3(p.x,v[4],p.y))
		lorry(b.hard,i)
		b.hard.at()
	var last=Vector2(-49.6,8.4)
	if b.open(last,[3.6,1.3],.1,.1):
		lorry(iron(b,last,.1),2)
		b.wall(last,.1,Vector2(3.5,1.2))
	else:b.missed.append(["lorry",last])
	b.low(Vector2(-32.6,12.3),.06,Vector2(8.6,5.6))
	# Broken floes round the edge, and what floated up and froze in.
	for k in 22:
		var a=k*TAU/22.
		var p=Vector2(-32.6,12.4)+Vector2(cos(a)*(9.6+.5*sin(k*3.)),sin(a)*(7.+.5*cos(k*2.)))
		var g=iron(b,p,a)
		g.box(Vector3(0,.14+.12*(k%3),0),Vector3(1.5+.5*sin(k*2.),.2,1.1),Color(ICE[k%3]).lightened(.2),Vector3(.24*sin(k*1.7),k,.28*cos(k*2.3)))
	for k in 9:
		var p=Vector2(-32.6,12.4)+Vector2.from_angle(k*2.4+.4)*Vector2(6.2,4.)*(.55+.4*Kit.wear(Vector2(k,3)))
		var g=iron(b,p,k*1.3)
		if k%3==0:g.box(Vector3(0,.05,0),Vector3(1.7,.14,1.3),ICE[k%2],Vector3(.06,0,.05))
		else:P.suitcase(g,Vector3(0,-.06,0),["6a4a3c","4b5e6a","7a6a3e"][k%3],Vector3(.2,0,.1*k-.4))
	for k in 5:
		var p=Vector2(-52.+k*2.2,14.8+1.3*sin(k*2.))
		if b.open(p,[.4,.3],0.,.05):b.put(["bag"],p,k)
	# A rope runs from the last truck to the hole. It was cut.
	var g=iron(b,Vector2(-45.2,9.6),.0)
	P.tube(g,[Vector3(-1.,.5,-.8),Vector3(0,.06,-.2),Vector3(1.4,.05,.3),Vector3(2.6,.05,-.1),Vector3(3.4,.05,.4)],.035,"a08a5a",5)

# The steamer: she was forty metres from her pier. Decks white, lamps still lit.
static func ferry(b,p,yaw):
	var g=wood(b,p,yaw)
	var hull=[[-12.4,1.7],[-11.,2.7],[-7.,3.3],[0.,3.5],[6.5,3.2],[10.,2.2],[12.6,.5],[13.2,.1]]
	for i in hull.size()-1:
		var u=hull[i]
		var v=hull[i+1]
		var mid=(u[0]+v[0])*.5
		for s in [-1,1]:
			for k in 4:
				var w=(u[1]+v[1])*.5*(.8+.07*k)
				g.box(Vector3(mid,.15+k*.44,s*w),Vector3(Vector2(v[0]-u[0],v[1]-u[1]).length()+.08,.46,.16),Color("d2cfc3" if k>1 else ("39464d" if k else "7c3527")).darkened(.05*((i+k)%3)),Vector3(-.12*s,s*atan2(u[1]-v[1],v[0]-u[0]),0))
		g.box(Vector3(mid,1.66,0),Vector3(v[0]-u[0],.1,u[1]+v[1]),["8b7657","7d6a4e"][i%2])
		if i<6:earth(b,p,yaw).box(Vector3(mid,1.74,0),Vector3((v[0]-u[0])*.96,.06,(u[1]+v[1])*.9),SNOW[i%3])
	g=wood(b,p,yaw)
	# Saloon with a row of windows, wheel house, paddle boxes.
	g.box(Vector3(-2.4,2.8,0),Vector3(13.,2.2,4.),"cbc6b4")
	g.box(Vector3(-2.4,3.96,0),Vector3(13.8,.14,4.8),"6b4c35")
	g.box(Vector3(2.4,5.,0),Vector3(3.,2.,2.8),"b9b39e")
	g.box(Vector3(2.4,6.08,0),Vector3(3.5,.14,3.3),RED)
	for s in [-1,1]:
		g.solid(Vector3(-1.6,1.9,s*3.9),Vector3(5.4,1.3,5.4),"b9b39e",1.,Vector3(PI*.5,0,0),14)
		g.solid(Vector3(-1.6,1.9,s*4.58),Vector3(4.6,.08,4.6),RED,1.,Vector3(PI*.5,0,0),14)
		for k in 7:g.box(Vector3(-1.6,1.9,s*4.64),Vector3(4.5,.16,.05),"d2cfc3",Vector3(0,0,k*PI/7.))
	var h=iron(b,p,yaw)
	h.rod(Vector3(-3.4,3.9,0),Vector3(-3.7,8.6,0),.62,"2c3032",.94,14)
	h.rod(Vector3(-3.62,7.2,0),Vector3(-3.66,7.9,0),.64,RED,1.,14)
	h.rod(Vector3(8.6,1.7,0),Vector3(8.8,7.4,0),.1,LOG[0],.6,7)
	for q in [Vector3(12.6,2.2,0),Vector3(3.6,6.1,1.2),Vector3(3.6,6.1,-1.2)]:h.rod(Vector3(8.78,7.2,0),q,.018,"3b3d3d",1.,3)
	for s in [-1,1]:
		for i in hull.size()-2:
			var u=hull[i]
			var v=hull[i+1]
			h.rod(Vector3(u[0],2.6,s*u[1]*.98),Vector3(v[0],2.6,s*v[1]*.98),.03,"d2cfc3",1.,4)
			h.rod(Vector3(u[0],1.7,s*u[1]*.98),Vector3(u[0],2.6,s*u[1]*.98),.03,"d2cfc3",1.,4)
	for k in 13:
		var x=-8.6+k*1.1
		h.solid(Vector3(x,3.6,2.42),Vector3(.09,.5+.3*sin(k*2.),.09),ICE[1],.1,Vector3(PI,0,0),4)
	var roof=earth(b,p,yaw)
	roof.solid(Vector3(-2.2,4.12,0),Vector3(13.2,.24,4.5),SNOW[0],.93,Vector3.ZERO,4)
	roof.solid(Vector3(2.3,6.24,0),Vector3(3.2,.2,3.),SNOW[1],.86,Vector3.ZERO,4)
	for k in 14:
		var a=k*TAU/14.
		roof.solid(Vector3(cos(a)*13.4,.2,sin(a)*4.9),Vector3(3.6,.7,1.9),SNOW[k%3],.55,Vector3(0,a,0),8)
	var glow=Geo.new()
	glow.at(Vector3(p.x,0,p.y),yaw)
	for k in 9:
		if k%4!=2:glow.box(Vector3(-8.+k*1.4,2.9,2.02),Vector3(.86,.8,.05),"e8b65e" if k%3 else "a77d44")
	for k in 3:glow.box(Vector3(1.5+k*.9,5.2,1.42),Vector3(.7,.7,.04),"d8a552")
	shine(b,glow)
	plate(b,p,yaw,Vector3(9.4,1.35,2.62),"S.S. PATIENCE")
	b.wall(p,yaw,Vector2(10.,3.4))
	b.wall(off(p,yaw,10.6,0),yaw,Vector2(2.4,1.4))
	b.wall(off(p,yaw,-11.2,0),yaw,Vector2(1.4,2.2))
	b.wall(off(p,yaw,-1.6,0),yaw,Vector2(2.7,4.6))

# ---- cable car -------------------------------------------------------------
static func rope(plan,x):
	# Rope height along x, sagging between its two towers.
	var c=plan.CABLE
	var a=c[1][0]
	var e=c[2][0]
	if x<a:return lerpf(5.2,11.4,inverse_lerp(c[0][0],a,x))
	if x>e:return lerpf(11.4,5.2,inverse_lerp(e,c[3][0],x))
	var u=inverse_lerp(a,e,x)
	return 11.4-12.*u*(1.-u)

static func cabin(g,n):
	g.box(Vector3(0,.18,0),Vector3(2.6,.2,1.9),"3b3d3d")
	g.box(Vector3(0,.7,0),Vector3(2.7,.9,2.),RED if n!=1 else "c08a3a")
	g.box(Vector3(0,1.55,0),Vector3(2.5,.84,1.84),"2a3b42")
	for x in [-1.26,-.42,.42,1.26]:
		for s in [-1,1]:g.box(Vector3(x,1.55,s*.95),Vector3(.12,.9,.08),"d2cfc3")
	g.box(Vector3(0,2.06,0),Vector3(2.8,.18,2.1),"d2cfc3")
	g.solid(Vector3(0,2.24,0),Vector3(2.7,.24,2.),SNOW[0],.8,Vector3.ZERO,4)

static func cableway(b,plan):
	var c=plan.CABLE
	# Two ropes, in short straight pieces.
	for i in 3:
		var a=Vector2(c[i][0],c[i][1])
		var e=Vector2(c[i+1][0],c[i+1][1])
		var way=a.direction_to(e)
		var n=maxi(4,int(a.distance_to(e)/6.))
		for s in [-1,1]:
			for k in n:
				var u=a.lerp(e,float(k)/n)+way.orthogonal()*1.5*s
				var v=a.lerp(e,float(k+1)/n)+way.orthogonal()*1.5*s
				# The near rope is down where the third cabin fell.
				if s>0 and u.x>-20. and u.x<6.:continue
				var mid=(u+v)*.5
				b.own(mid)
				b.hard.at()
				b.hard.rod(Vector3(u.x,rope(plan,u.x),u.y),Vector3(v.x,rope(plan,v.x),v.y),.045,"2f3436",1.,4)
	for i in [1,2]:
		var p=Vector2(c[i][0],c[i][1])
		var g=wood(b,p,.09)
		for x in [-1,1]:
			for z in [-1,1]:
				g.rod(Vector3(x*1.9,0,z*1.9),Vector3(x*.5,11.,z*.5),.2,LOG[0],.75,7)
				g.solid(Vector3(x*1.9,.3,z*1.9),Vector3(1.1,.7,1.1),"827b70",.8,Vector3(0,x+z,0),7)
			for k in 3:
				var y=1.4+k*3.
				var w=1.9-1.4*y/11.
				g.rod(Vector3(x*w,y,-w),Vector3(x*(w-.38),y+3.,w-.38),.09,LOG[2],1.,5)
				g.rod(Vector3(-w,y,x*w),Vector3(w-.38,y+3.,x*(w-.38)),.09,LOG[1],1.,5)
		g.box(Vector3(0,11.1,0),Vector3(1.5,.3,4.2),LOG[1])
		g=iron(b,p,.09)
		for s in [-1,1]:
			for k in 3:g.solid(Vector3((k-1)*.5,11.4,s*1.5),Vector3(.46,.12,.46),"4b5052",1.,Vector3(PI*.5,0,0),10)
		earth(b,p).solid(Vector3(0,11.36,0),Vector3(1.4,.2,3.),SNOW[0],.7,Vector3.ZERO,6)
		b.wall(p,.09,Vector2(2.1,2.1))
	# Cabins: one docked, two hang over the ice, one came down and one still turns.
	for v in [[-96,-1,0],[-46,1,1],[34,-1,0],[62,1,2]]:
		var u=inverse_lerp(c[1][0],c[2][0],v[0])
		var z=lerpf(c[1][1],c[2][1],u)
		if v[0]<c[1][0]:z=lerpf(c[0][1],c[1][1],inverse_lerp(c[0][0],c[1][0],v[0]))
		var p=Vector2(v[0],z+v[1]*1.5)
		var y=rope(plan,p.x)
		b.own(p)
		b.hard.frame=Transform3D(Basis.from_euler(Vector3(.06*v[1],.09,.05*v[2])),Vector3(p.x,y-3.6,p.y))
		cabin(b.hard,v[2])
		b.hard.at(Vector3(p.x,0,p.y))
		for s in [-1,1]:b.hard.rod(Vector3(s*.7,y-1.4,0),Vector3(s*.16,y,0),.05,"3b3d3d",1.,5)
	var fall=Vector2(-8,-42.6)
	b.own(fall)
	b.hard.frame=Transform3D(Basis.from_euler(Vector3(.16,.7,.5)),Vector3(fall.x,-.3,fall.y))
	cabin(b.hard,0)
	b.hard.at()
	b.wall(fall,.7,Vector2(1.5,1.1))
	for k in 12:iron(b,fall+Vector2.from_angle(k*2.4)*(1.6+.22*k),k).box(Vector3(0,.1,0),Vector3(.7,.12,.4),["2a3b42",RED,"d2cfc3",ICE[1]][k%4],Vector3(.2*sin(k),0,.2*cos(k)))
	b.own(fall)
	P.tube(iron(b,fall),[Vector3(-11.,.06,2.2),Vector3(-6.,.06,3.1),Vector3(-2.,.4,1.),Vector3(1.,1.6,0),Vector3(4.,.1,1.4),Vector3(8.,.06,.4),Vector3(13.,.06,2.4)],.05,"2f3436",5)
	house(b,Vector2(c[0][0]-6.,c[0][1]))

# The valley station: stone foot, timber hall open to the east, the great wheel.
static func house(b,p):
	var g=wood(b,p)
	g.box(Vector3(0,.7,0),Vector3(9.,1.4,8.),"827b70")
	for i in 9:
		for s in [-1,1]:g.box(Vector3((i-4)*.98,.7,s*4.03),Vector3(.9,1.2-.16*(i%2),.1),["8d8578","7c7569","a0978a"][(i*2+s)%3])
	for k in 7:
		for s in [-1,1]:g.rod(Vector3(-4.4,1.6+k*.42,s*3.8),Vector3(3.4,1.6+k*.42,s*3.8),.21,LOG[(k+s)%4],1.,7)
		g.rod(Vector3(-4.2,1.6+k*.42,-4.),Vector3(-4.2,1.6+k*.42,4.),.21,LOG[k%4],1.,7)
	for s in [-1,1]:
		g.box(Vector3(-.4,5.5,s*2.3),Vector3(10.6,.16,5.4),"5a4438",Vector3(s*.42,0,0))
		for x in [3.4,.2]:g.rod(Vector3(x,1.4,s*3.6),Vector3(x,4.6,s*3.6),.2,LOG[0],1.,7)
	for s in [-1,1]:
		for k in 3:g.box(Vector3(-2.6+k*1.9,2.8,s*4.03),Vector3(1.,1.1,.06),"2e3a3c")
	var roof=earth(b,p)
	for s in [-1,1]:roof.box(Vector3(-.4,5.74,s*2.3),Vector3(10.4,.24,5.2),SNOW[0 if s>0 else 1],Vector3(s*.42,0,0))
	var h=iron(b,p)
	h.solid(Vector3(5.4,5.2,0),Vector3(3.6,.24,3.6),RED,1.,Vector3.ZERO,18)
	h.solid(Vector3(5.4,5.2,0),Vector3(2.7,.3,2.7),"3b3d3d",1.,Vector3.ZERO,18)
	for k in 4:h.box(Vector3(5.4,5.36,0),Vector3(3.2,.1,.24),RED,Vector3(0,k*PI/4.,0))
	h.rod(Vector3(5.4,0,0),Vector3(5.4,5.6,0),.24,"4b5052",1.,9)
	var glow=Geo.new()
	for k in 3:
		if k!=1:glow.box(Vector3(p.x-2.6+k*1.9,2.8,p.y+4.07),Vector3(.84,.94,.03),"e8b65e")
	shine(b,glow)
	plate(b,p,0.,Vector3(-.4,4.62,4.16),"VALLEY STATION",.012)
	b.wall(p,0.,Vector2(4.6,4.1))
	b.wall(p+Vector2(5.4,0),0.,Vector2(.4,.4))
	for k in 6:
		var q=p+Vector2(-3.+k*1.2,5.2)
		var s=wood(b,q)
		for x in [-.09,.09]:s.box(Vector3(x,.95,0),Vector3(.1,1.9,.05),CLOTH[k%4],Vector3(-.16,0,.04*sin(k*3.)))
	b.keep(p+Vector2(0,5.4),Vector2(4.,1.))

# ---- village ---------------------------------------------------------------
# Midwinter was two days off. The tree is lit, the tables are laid for all.
static func village(b):
	var p=Vector2(-47,83)
	var g=earth(b,p)
	fir(g,8.4,1.3,7)
	b.wall(p,0.,Vector2(.6,.6))
	var glow=Geo.new()
	for k in 34:
		var y=1.7+k*.18
		var r=(8.8-y)*.27
		var a=k*2.4
		glow.solid(Vector3(p.x+cos(a)*r,y,p.y+sin(a)*r),Vector3(.24,.24,.24),["ffc061","ffdf9a","e8663c"][k%3],.7,Vector3.ZERO,6)
	glow.solid(Vector3(p.x+.1,8.8,p.y),Vector3(.6,.6,.2),"ffe2a0",.2,Vector3.ZERO,5)
	for i in 6:
		var a=i*TAU/6.+.52
		var q=p+Vector2(cos(a)*7.2,sin(a)*5.8)
		var yaw=-a+PI*.5
		if not b.open(q,[1.7,.9],yaw,.0,true):continue
		lay(b,"feast %d"%(i%3),func(g2):feast(g2,i%3),q,yaw)
		b.low(q,yaw,Vector2(1.6,.42))
		glow.at(Vector3(q.x,0,q.y),yaw)
		if i%3!=1:
			for x in [-.9,.7]:glow.solid(Vector3(x,1.06,0),Vector3(.07,.16,.07),"ffc46a",.1,Vector3.ZERO,5)
		glow.at()
	# Strings of paper flags between four masts.
	var masts=[Vector2(-59,78),Vector2(-55,93),Vector2(-37,94),Vector2(-35,75)]
	for i in 4:
		var a=masts[i]
		var c=masts[(i+1)%4]
		wood(b,a).rod(Vector3.ZERO,Vector3(0,3.7,0),.09,LOG[i],.8,6)
		b.wall(a,0.,Vector2(.14,.14))
		var n=int(a.distance_to(c)/1.3)
		for k in n:
			var u=(k+.5)/n
			var q=a.lerp(c,u)
			var h=iron(b,q,-(c-a).angle())
			var y=3.6-2.2*u*(1.-u)
			h.rod(Vector3(-.66,y+.01,0),Vector3(.66,y+.01,0),.012,"3b3d3d",1.,3)
			h.solid(Vector3(0,y-.2,0),Vector3(.4,.36,.03),CLOTH[(k+i)%4],.05,Vector3(PI,0,0),4)
	shine(b,glow)
	bank(b,[[-60,75.5],[-52,69.4],[-41,69.4]],[[8,3.4]],.8)
	bank(b,[[-33,80],[-35.4,92],[-45,98]],[[6,3.4]],.8)
	bank(b,[[-80,64],[-88,82],[-73,101]],[[16,5],[34,4]],1.)
	# Smoke still comes from two of the chimneys; sledges wait by the doors.
	for v in [[-63,94,30],[-38,72.6,-70]]:sledge(b,Vector2(v[0],v[1]),deg_to_rad(v[2]))
	well(b,Vector2(-59.4,88.6))

static func feast(g,n):
	g.box(Vector3(0,.8,0),Vector3(3.2,.08,.86),LOG[2])
	for x in [-1.3,1.3]:
		for s in [-1,1]:g.box(Vector3(x,.4,s*.3),Vector3(.09,.8,.09),LOG[1],Vector3(.2*s,0,0))
	g.box(Vector3(0,.85,0),Vector3(3.,.03,.5),[RED,"cfc7ae","4d6f7d"][n])
	for k in 5:
		g.solid(Vector3((k-2)*.62,.88,.26*(1 if k%2 else -1)),Vector3(.3,.05,.3),"d9d6c9",1.,Vector3.ZERO,9)
		g.solid(Vector3((k-2)*.62+.24,.95,.2*(1 if k%2 else -1)),Vector3(.1,.18,.1),["8b9092","7a4a2c"][k%2],1.,Vector3.ZERO,6)
	g.solid(Vector3(.2,.96,0),Vector3(.6,.2,.4),"8a5a34",.6,Vector3.ZERO,8)
	g.solid(Vector3(-.8,.9,-.05),Vector3(1.,.08,.5),SNOW[0],.6,Vector3(0,.4,0),7)
	for s in [-1,1]:
		var tip=.5 if s>0 and n==1 else 0.
		g.box(Vector3(0,.44-.2*tip,s*.95),Vector3(2.8,.07,.32),LOG[0],Vector3(tip*2.,0,0))
		g.solid(Vector3(.3*s,.52-.2*tip,s*.95),Vector3(2.2,.08,.28),SNOW[1],.7,Vector3.ZERO,6)
		for x in [-1.1,1.1]:g.box(Vector3(x,.22,s*.95),Vector3(.08,.42,.24),LOG[1])

static func sledge(b,p,yaw):
	if not b.open(p,[1.3,.5],yaw,.1):return
	var g=wood(b,p,yaw)
	for s in [-1,1]:
		g.box(Vector3(0,.08,s*.36),Vector3(2.4,.07,.08),LOG[0])
		g.rod(Vector3(1.2,.08,s*.36),Vector3(1.6,.5,s*.3),.04,LOG[0],1.,5)
		for x in [-.8,0.,.8]:g.box(Vector3(x,.22,s*.34),Vector3(.06,.28,.06),LOG[1])
	for k in 5:g.box(Vector3(0,.38,(k-2)*.17),Vector3(2.2,.05,.14),LOG[k%4])
	g.solid(Vector3(-.3,.62,0),Vector3(1.2,.42,.6),"7c7a62",.8,Vector3(0,.1,0),7)
	b.low(p,yaw,Vector2(1.2,.42))

static func well(b,p):
	var g=wood(b,p)
	for k in 10:g.box(Vector3(cos(k*TAU/10.)*.9,.45,sin(k*TAU/10.)*.9),Vector3(.3,.9,.56),["8d8578","7c7569","a0978a"][k%3],Vector3(0,-k*TAU/10.,0))
	for s in [-1,1]:g.box(Vector3(s*.95,1.3,0),Vector3(.14,1.9,.14),LOG[0])
	g.rod(Vector3(-1.,1.7,0),Vector3(1.,1.7,0),.09,LOG[2],1.,7)
	for s in [-1,1]:
		g.box(Vector3(0,2.42,s*.42),Vector3(2.5,.08,.98),LOG[1],Vector3(s*.5,0,0))
		earth(b,p).box(Vector3(0,2.52,s*.42),Vector3(2.4,.12,.9),SNOW[0],Vector3(s*.5,0,0))
	b.wall(p,0.,Vector2(1.05,1.05))

# ---- buried church ---------------------------------------------------------
# Only the steeple and the ridge look out. Somebody dug down to the door.
static func church(b):
	var p=Vector2(6,-102)
	Pine.chapel(b,p,0.)
	var g=earth(b,p)
	# The slope that covers the nave, open on the south for the trench.
	mound(g,Vector3(-4.6,0,-2.6),Vector3(8.,4.6,11.),.3)
	mound(g,Vector3(4.8,0,-3.4),Vector3(7.4,4.,10.),1.4)
	mound(g,Vector3(0,0,-7.4),Vector3(12.,5.2,8.),2.2)
	g.solid(Vector3(0,4.3,-1.6),Vector3(4.6,1.2,6.4),SNOW[0],.5,Vector3(0,.2,.04),9)
	b.wall(p+Vector2(-4.6,-2.4),.1,Vector2(3.6,5.))
	b.wall(p+Vector2(4.6,-3.),-.1,Vector2(3.4,4.6))
	b.wall(p+Vector2(0,-7.),0.,Vector2(6.,4.))
	# The tongue behind it: blocks of snow, split trunks, beams, one ridge.
	for k in 26:
		var u=Kit.wear(Vector2(k,7),3.)
		var q=Vector2(-4.+20.*Kit.wear(Vector2(k,2),7.),-143.+30.*(k/26.))
		if b.area.road_gap(q)<1.4 or not b.open(q,[1.2,1.],0.,.1):continue
		var s=earth(b,q,k)
		s.box(Vector3(0,.4+.4*u,0),Vector3(1.4+1.5*u,1.+u,1.3+u),SNOW[k%3],Vector3(.4*sin(k*2.),k,.4*cos(k*3.)))
		if k%4==0:Pine.trunk(b,q+Vector2(.6,1.),k*1.3,2.2)
		b.low(q,k,Vector2(.8+.7*u,.8+.4*u))
	# The trench: walls as high as a man, wooden shoring, a ladder over the drift.
	bank(b,[[2.4,-94.4],[1.6,-86]],[],1.7,1.7)
	bank(b,[[10.,-94.4],[10.8,-86]],[],1.7,1.7)
	for k in 4:
		for s in [-1,1]:
			var q=Vector2(6.+s*2.9,-93.6+k*2.)
			var w=wood(b,q)
			w.rod(Vector3.ZERO,Vector3(0,1.7,0),.09,LOG[k%4],1.,6)
			w.box(Vector3(s*.1,.9,1.),Vector3(.06,1.3,1.9),LOG[(k+1)%4])
	# Roofs of three houses that stand lower than the church did.
	for v in [[-14,-114,.4],[20,-120,-.5],[44,-104,.2]]:ridge_of(b,Vector2(v[0],v[1]),v[2])
	probes(b)

static func ridge_of(b,p,yaw):
	if not b.open(p,[3.4,2.6],yaw,.1) or b.area.road_gap(p)<4.:
		b.missed.append(["roof",p])
		return
	var g=wood(b,p,yaw)
	for s in [-1,1]:
		for k in 5:
			if (k+s)%4==0:continue
			g.box(Vector3((k-2)*1.2,.72,s*1.1),Vector3(1.16,.1,2.5),["5a4438","6b5244","4f3d33"][k%3],Vector3(s*.6,0,0))
	g.box(Vector3(1.4,1.5,-.2),Vector3(.8,1.7,.8),"7c5548")
	g.box(Vector3(1.4,2.4,-.2),Vector3(.96,.14,.96),"5f4238")
	var s=earth(b,p,yaw)
	s.solid(Vector3(-1.4,.7,-1.6),Vector3(4.4,1.5,2.8),SNOW[1],.5,Vector3(0,.2,0),9)
	s.solid(Vector3(0,.2,1.9),Vector3(7.4,.6,2.6),SNOW[2],.7,Vector3.ZERO,10)
	s.solid(Vector3(-2.6,.9,.6),Vector3(1.9,.7,1.5),SNOW[0],.5,Vector3(.3,1.,0),8)
	b.wall(p,yaw,Vector2(3.1,2.1))

# The search: rods in a strict grid, a red rag where one struck something.
static func probes(b):
	for i in 11:
		for j in 9:
			var p=Vector2(17.+i*2.4,-112.6+j*2.4)
			if b.area.road_gap(p)<1.2 or not b.open(p,[.1,.1],0.,.1,true):continue
			var hit=(i*7+j*4)%19==0
			var g=iron(b,p,i*2.+j)
			var tilt=Vector3(.1*sin(i*3.+j),0,.1*cos(i+j*2.))
			g.rod(Vector3.ZERO,Vector3(0,1.8,0)+tilt,.022,"c9b27a" if not hit else RED,1.,4)
			g.box(Vector3(.14,1.66,0)+tilt,Vector3(.26,.16,.015),RED if hit else "c08a3a",Vector3(0,.3,.1))
			if not hit:continue
			# Dug out, by hand, and laid beside.
			var s=earth(b,p+Vector2(.8,.5),i)
			s.solid(Vector3(0,.03,0),Vector3(1.6,.05,1.2),"7f98a6",1.,Vector3.ZERO,10)
			for k in 5:s.solid(Vector3(cos(k*1.3+2.)*1.1,.18,sin(k*1.3+2.)*.9),Vector3(.8,.4,.6),SNOW[k%3],.5,Vector3(0,k,0),7)
	for k in 5:
		var p=Vector2(36.6,-108.+k*1.7)
		if b.area.road_gap(p)<1.2:continue
		var g=wood(b,p,.05*sin(k*4.))
		g.solid(Vector3(0,.2,0),Vector3(1.9,.34,.56),["5d6b5a","7c7a62","4d6f7d"][k%3],.7,Vector3.ZERO,8)
		g.solid(Vector3(.1,.36,0),Vector3(1.4,.08,.44),SNOW[k%3],.6,Vector3.ZERO,7)

# ---- springs ---------------------------------------------------------------
# The only green on the map. Clothes lie folded at the rim, pair by pair.
static func springs(b,plan):
	for i in plan.POOLS.size():
		var v=plan.POOLS[i]
		var mid=Vector2(v[0],v[1])
		b.low(mid,0.,Vector2(v[2]*.86,v[3]*.62))
		b.low(mid,0.,Vector2(v[2]*.6,v[3]*.88))
		var n=int((v[2]+v[3])*2.2)
		for k in n:
			var a=k*TAU/n
			var q=mid+Vector2(cos(a)*(v[2]+.35),sin(a)*(v[3]+.35))
			var g=earth(b,q,-a)
			# Terraces of lime, ochre outside, pale at the water.
			g.solid(Vector3(0,.1,0),Vector3(1.3,.26,1.2),["c9b48a","d8c9a4","b8935a"][k%3],.72,Vector3(0,k,0),7)
			g.solid(Vector3(-.5,.02,0),Vector3(1.1,.1,1.2),"9fc0ae",.9,Vector3.ZERO,7)
			g.solid(Vector3(.8,.03,0),Vector3(1.2,.12,1.3),["a8743c","8f8e52"][k%2],.7,Vector3(0,k,0),7)
		b.arena.fixtures.append(["vents",mid,i*1.3,null])
		if v[2]>4.5:b.arena.fixtures.append(["vents",mid+Vector2(v[2]*.45,-v[3]*.3),i*2.,null])
		for k in 5+i%2:
			var a=.35+k*.42+i
			var q=mid+Vector2(cos(a)*(v[2]+1.9),sin(a)*(v[3]+1.8))
			if not b.open(q,[.3,.3],0.,.0,true):continue
			lay(b,"clothes %d"%(k%4),func(g):clothes(g,k%4),q,-a+PI*.5)
	bath(b,Vector2(86.6,90))

static func clothes(g,n):
	for k in 3:g.box(Vector3(.02*k,.05+k*.09,0),Vector3(.5-.05*k,.08,.38),[CLOTH[(n+k)%4],"8b8676","4b4f55"][k],Vector3(0,.1*k,0))
	for s in [-1,1]:
		g.box(Vector3(.46,.06,s*.1),Vector3(.32,.11,.13),"4a3a30")
		g.box(Vector3(.38,.18,s*.1),Vector3(.13,.18,.12),"4a3a30")
	if n==2:g.solid(Vector3(0,.34,0),Vector3(.3,.14,.3),"7a5a3a",.6,Vector3.ZERO,8)

# Bath house without its front: hot stones, benches, a row of towels.
static func bath(b,p):
	var half=Vector2(6.4,3.4)
	Pine.planks(b,p,0.,Vector2(half.x,-half.y),-half,[.5],Color("6f5540"),1.5)
	Pine.planks(b,p,0.,-half,Vector2(-half.x,half.y),[],Color("6f5540"),1.5)
	Pine.planks(b,p,0.,half,Vector2(half.x,-half.y),[.5],Color("6f5540"),1.4)
	var g=wood(b,p)
	for x in [-6.2,-2.1,2.1,6.2]:
		g.rod(Vector3(x,0,3.2),Vector3(x,2.7,3.2),.14,LOG[0],1.,7)
		b.wall(p+Vector2(x,3.2),0.,Vector2(.16,.16))
	g.rod(Vector3(-6.4,2.8,3.2),Vector3(6.4,2.8,3.2),.13,LOG[2],1.,6)
	for k in 6:g.box(Vector3((k-2.5)*2.14,3.,-2.4),Vector3(2.1,.1,2.4),["5a4438","6b5244","4f3d33"][k%3],Vector3(.2,0,0))
	for k in 9:
		if k%4!=3:g.box(Vector3(k*.9-3.6,2.2,3.24),Vector3(.6,1.,.04),["cfc7ae",RED,"4d6f7d","c9c9bf"][k%4],Vector3(.03,0,.04*sin(k*2.)))
	for s in [-1,1]:
		g.box(Vector3(s*3.8,.46,-2.6),Vector3(3.2,.08,.6),LOG[2])
		b.low(p+Vector2(s*3.8,-2.6),0.,Vector2(1.6,.32))
	for k in 9:P.rock(g,Vector3(cos(k*2.4)*.13*k,.3+.05*(k%3),-1.+sin(k*2.4)*.1*k),Vector3(.5,.4,.46),"4b4643",k)
	b.low(p+Vector2(0,-1.),0.,Vector2(1.1,.9))
	b.arena.fixtures.append(["pipes",p+Vector2(-1.4,-1.4),0.,null])

# ---- drilling station ------------------------------------------------------
static func station(b,plan):
	var ring=plan.YARD_+[plan.YARD_[0]]
	Kit.chain(b,ring,[[16,6],[54,6],[88,6],[130,7]],true,.35)
	Kit.kerb(b,ring,[[16,8],[54,8],[88,8],[130,8]])
	# The drill: a derrick over a shaft that was meant to reach the old water.
	var p=Vector2(108.6,-57)
	var g=iron(b,p,.1)
	for x in [-1,1]:
		for z in [-1,1]:g.box(Vector3(x*2.,.25,z*2.),Vector3(.9,.5,.9),"8f8e88")
	for x in [-1,1]:
		for z in [-1,1]:g.rod(Vector3(x*2.,.4,z*2.),Vector3(x*.5,12.,z*.5),.13,"b4632f",.8,6)
		for k in 5:
			var y=.6+k*2.3
			var w=2.-1.5*y/12.
			var u=2.-1.5*(y+2.3)/12.
			g.rod(Vector3(x*w,y,-w),Vector3(x*u,y+2.3,u),.06,"9d5529",1.,4)
			g.rod(Vector3(-w,y,x*w),Vector3(u,y+2.3,x*u),.06,"9d5529",1.,4)
			g.rod(Vector3(x*w,y,-w),Vector3(x*w,y,w),.06,"b4632f",1.,4)
			g.rod(Vector3(-w,y,x*w),Vector3(w,y,x*w),.06,"b4632f",1.,4)
	g.box(Vector3(0,12.1,0),Vector3(1.5,.3,1.5),"3b3d3d")
	g.rod(Vector3(0,11.8,0),Vector3(0,.4,0),.1,"8b9092",1.,7)
	g.solid(Vector3(0,3.4,0),Vector3(.9,1.2,.9),Kit.YELLOW,.8,Vector3.ZERO,9)
	g.solid(Vector3(0,.08,0),Vector3(2.2,.16,2.2),"3b3d3d",1.,Vector3.ZERO,14)
	b.wall(p,.1,Vector2(2.4,2.4))
	# What came up: ice from the bottom of the lake, clear and then not clear.
	var glow=Geo.new()
	for i in 3:
		var q=Vector2(113.5+i*2.5,-46.6)
		var rack=iron(b,q)
		for y in [.35,.85,1.35]:rack.box(Vector3(0,y,0),Vector3(1.9,.06,4.2),"8b9092")
		for x in [-.9,.9]:
			for z in [-2.,2.]:rack.box(Vector3(x,.75,z),Vector3(.08,1.5,.08),"8b9092")
		for y in 3:
			for k in 4:
				var bad=i==2 and y>0 or (i+y+k)%7==0
				var c="7fae3a" if bad else ICE[(k+y)%2]
				var at=Vector3((k-1.5)*.42,.52+y*.5,0)
				if bad:glow.rod(Vector3(q.x+at.x,at.y,q.y-1.9),Vector3(q.x+at.x,at.y,q.y+1.9),.14,Color(c).darkened(.25),1.,7)
				else:rack.rod(at+Vector3(0,0,-1.9),at+Vector3(0,0,1.9),.14,c,1.,7)
		b.wall(q,0.,Vector2(1.,2.1))
	shine(b,glow)
	# Dome with a torn panel, on stilts like the rooms beside it.
	var d=Vector2(134.4,-42.)
	if b.open(d,[2.6,2.6],0.,.0,true):
		g=Kit.cast(b,d)
		g.solid(Vector3(0,.7,0),Vector3(4.6,.4,4.6),"8f8e88",1.,Vector3.ZERO,12)
		for k in 6:g.box(Vector3(cos(k*TAU/6.)*1.9,.3,sin(k*TAU/6.)*1.9),Vector3(.3,.7,.3),"6c797d")
		var rings=[[.9,4.6],[2.1,4.9],[3.3,4.1],[4.2,2.6],[4.7,.7]]
		for j in 4:
			for k in 10:
				if j==1 and k in [1,2]:continue
				var a0=k*TAU/10.
				var a1=(k+1)*TAU/10.
				var v=[[rings[j],a0],[rings[j],a1],[rings[j+1],a1],[rings[j+1],a0]].map(func(e):return g.frame*Vector3(cos(e[1])*e[0][1]*.5,e[0][0],sin(e[1])*e[0][1]*.5))
				var c=Color("cfd5d3" if (j+k)%2 else "bcc6c6")
				g.tri(v[0],v[1],v[2],c)
				g.tri(v[0],v[2],v[3],c)
		b.wall(d,0.,Vector2(2.3,2.3))
	else:b.missed.append(["dome",d])
	Kit.booth(b,Vector2(98.4,-32.4),PI*.5,5.,1.,"DEEP CORE")
	Kit.arrow(b,Vector2(105,-37),PI*.5)
	Kit.words(b,Vector2(116,-37.6),0.,"KEEP BELOW -20",Kit.PAINT,1.3)
	Kit.hatch(b,Vector2(108.6,-52.8),0.,Vector2(3.4,.8),Kit.YELLOW)
	Kit.manhole(b,Vector2(121,-40))
	# Snow the plough pushed against the fence, from outside.
	bank(b,[[99,-70.4],[118,-70],[137,-68]],[[16,7]],1.2,1.6)

# ---- boat yard -------------------------------------------------------------
static func yard(b):
	# Pier: planks on piles, run out over the ice, a boat frozen on either side.
	for k in 15:
		var x=-68.+k*1.1
		var g=wood(b,Vector2(x,-10.4))
		if k in [8,12]:continue
		g.box(Vector3(0,.34,0),Vector3(1.02,.12,3.),["7d6a4e","8b7657","6f5c44"][k%3],Vector3(0,.02*sin(k*2.),.02*sin(k*3.)))
		if k%3==0:
			for s in [-1,1]:
				g.rod(Vector3(0,-.3,s*1.4),Vector3(.03*s,1.1,s*1.45),.13,LOG[k%4],.9,7)
				earth(b,Vector2(x,-10.4)).solid(Vector3(0,1.14,s*1.45),Vector3(.34,.14,.34),SNOW[0],.6,Vector3.ZERO,7)
	for v in [[-58,-6.6,12,"7d4a3a"],[-54,-14.4,-20,"4d6f7d"],[-47.6,-7.8,160,"8a7a5a"]]:
		if b.open(Vector2(v[0],v[1]),[2.2,.9],deg_to_rad(v[2]),.0):b.put(["boat",v[3]],Vector2(v[0],v[1]),deg_to_rad(v[2]))
	# Hulls turned over on trestles for the winter, side by side.
	for i in 5:
		var p=Vector2(-91.+i*.5,-2.6+i*3.) if i<1 else Vector2(-72.6+.6*i,-30.+i*3.1)
		if not b.open(p,[2.3,.9],.1*i,.05) or b.area.road_gap(p)<1.6:continue
		upturned(b,p,.12*sin(i*2.),i)
	# Nets hang between posts like a row of grey curtains.
	for i in 4:
		var p=Vector2(-74.+i*.7,12.+i*2.6)
		if not b.open(p,[1.9,.3],.1,.05):continue
		var g=iron(b,p,.1)
		for s in [-1,1]:g.rod(Vector3(s*1.8,0,0),Vector3(s*1.8,2.2,0),.07,LOG[1],1.,6)
		g.rod(Vector3(-1.8,2.1,0),Vector3(1.8,2.1,0),.05,LOG[0],1.,5)
		for k in 12:
			var x=(k-5.5)*.3
			g.rod(Vector3(x,2.1,0),Vector3(x+.16,.3+.2*sin(k*2.),.12*sin(k)),.012,"6f7a72",1.,3)
			g.rod(Vector3(x,2.1,0),Vector3(x-.16,.3+.2*sin(k*2.),-.1*sin(k)),.012,"7f897c",1.,3)
		for k in 4:g.solid(Vector3((k-1.5)*.8,.4,.1),Vector3(.18,.18,.18),"b4632f",.7,Vector3.ZERO,6)
		b.low(p,.1,Vector2(1.85,.12))

static func upturned(b,p,yaw,n):
	var g=wood(b,p,yaw)
	var tint=Color(["6f7d84","8a5a44","5d6b5a","8d8578","4d6f7d"][n%5])
	for x in [-1.2,1.2]:
		g.box(Vector3(x,.34,0),Vector3(.12,.12,1.7),LOG[0])
		for s in [-1,1]:g.box(Vector3(x,.18,s*.6),Vector3(.1,.4,.1),LOG[1],Vector3(.3*s,0,0))
	var wide=[.5,.8,.86,.74,.4,.05]
	for i in 5:
		for s in [-1,1]:
			for k in 3:
				var w=(wide[i]+wide[i+1])*.5*(1.-.26*k)
				g.box(Vector3(-1.8+i*.88,.5+k*.2,s*w),Vector3(.92,.24,.06),tint.darkened(.06*((i+k)%3)),Vector3(s*(-.4-.3*k),s*atan2(wide[i]-wide[i+1],.88),0))
	g.box(Vector3(.1,1.05,0),Vector3(4.2,.1,.12),tint.darkened(.3))
	earth(b,p,yaw).solid(Vector3(-.3,1.06,0),Vector3(2.8,.18,.7),SNOW[n%3],.6,Vector3.ZERO,8)
	b.low(p,yaw,Vector2(2.2,.85))

# ---- black woods -----------------------------------------------------------
# Whoever hunted here hung skis and antlers on one dead tree, one for every man.
static func black(b):
	Pine.tower(b,Vector2(122,8))
	var p=Vector2(114.6,28.6)
	if not b.open(p,[.8,.8],0.,.1):b.missed.append(["tree",p])
	var g=earth(b,p)
	var last=Vector3.ZERO
	for k in 5:
		var next=Vector3(.2*sin(k*2.),(k+1)*1.15,.16*cos(k*2.))
		g.rod(last,next,.3-.045*k,"4b4038",.86,8)
		if k>1:
			for s in 3:
				var a=k*1.4+s*2.1
				g.rod(next,next+Vector3(cos(a)*1.3,.5,sin(a)*1.3),.09,"4b4038",.4,5)
		last=next
	var h=wood(b,p)
	for k in 13:
		var a=k*TAU/13.
		var y=1.1+.8*(k%3)
		var q=Vector3(cos(a)*.42,y,sin(a)*.42)
		if k%3==2:
			for s in [-1,1]:
				h.rod(q,q+Vector3(cos(a+s*.7)*.5,.4,sin(a+s*.7)*.5),.03,"c7b99b",.6,4)
				h.rod(q+Vector3(cos(a+s*.7)*.3,.24,sin(a+s*.7)*.3),q+Vector3(cos(a+s*.3)*.5,.5,sin(a+s*.3)*.5),.022,"c7b99b",.5,4)
		else:
			for s in [-1,1]:h.box(q+Vector3(-sin(a)*.08*s,0,cos(a)*.08*s),Vector3(.09,1.9,.04),CLOTH[k%4],Vector3(0,-a+PI*.5,.06*s))
	for k in 9:
		var a=k*TAU/9.+.2
		P.rock(h,Vector3(cos(a)*1.3,0,sin(a)*1.3),Vector3(.6,.44,.5),"827b70",k)
	b.wall(p,0.,Vector2(.9,.9))
	b.keep(p,Vector2(3.4,3.4))

# Closed clumps of firs, thick in the woods, sparse elsewhere, none on the ice.
const DENSE=[.62,.14,.34,.3,.1,.12,.12,0.]
static func grove(b,plan):
	var away=[[Vector2.ZERO,19.]]
	for v in plan.PROPS:away.append([Vector2(v[1],v[2]),1.7])
	for v in plan.PLACES+plan.HOLES+plan.ENTRIES:away.append([Vector2(v[0],v[1]),3.4])
	for v in plan.OPEN:away.append([Vector2(v[0],v[1]),v[2]])
	for g in plan.SLOTS:
		for v in g.at:away.append([Vector2(v[0],v[1]),5.4])
	for d in plan.DISTRICTS:away.append([Vector2(d.at[0],d.at[1]),4.])
	for v in plan.SITES:away.append([b.area.roadside(Vector2(v[0],v[1]),2.7)[0],4.4])
	var box=b.area.drawing
	for j in int(box.size.y/6.6):
		for i in int(box.size.x/6.6):
			var p=box.position+Vector2(i+.5*(j%2),j)*6.6+Vector2(b.rng.randf(),b.rng.randf())*3.2
			var half=Vector2(b.rng.randf_range(1.9,3.3),b.rng.randf_range(1.7,2.5))
			var yaw=b.rng.randf()*PI
			if b.rng.randf()>DENSE[plan.DISTRICTS.find(b.area.district(p))] or not b.area.inside(p):continue
			if away.any(func(v):return v[0].distance_to(p)<v[1]+half.y):continue
			if b.open(p,[half.x+1.9,half.y+1.9],yaw,.1) and Pine.fits(b,p,half,yaw):Pine.thicket(b,p,half,yaw)

# ---- edges -----------------------------------------------------------------
static func edge(b):
	var land=b.area.shapes[0]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if b.area.inside((a+c)*.5+out*2.):out=-out
		var n=maxi(1,int(a.distance_to(c)/3.2))
		for k in n:
			var p=a+way*(k+.5)*a.distance_to(c)/n+out*1.5
			if Pine.tarred(b,p) or b.area.inside(p):continue
			var tall=1.1+.9*Kit.wear(p,2.)
			if out.y>.3:tall*=.7
			mound(earth(b,p,-way.angle()),Vector3.ZERO,Vector3(4.,tall,3.),k)
	Pine.edge(b)
