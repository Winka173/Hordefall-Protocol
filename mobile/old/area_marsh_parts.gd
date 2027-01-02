extends RefCounted
# Set pieces of the Toxic Marsh. The water lies 1.5 metres below the land.
const W=preload("res://old/area_wild_parts.gd")
const P=preload("res://old/landmark_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Plots=preload("res://old/area_plots.gd")
const Props=preload("res://old/street_props.gd")
const POOL=-1.44
const SLIME=["6f7f35","5d6e2f","82903f"]
const STONE=["8b8577","7c7669","989182","6f6a5f"]
const LEAF=["5d6a3c","4d5a35","6f7543","59633a"]

static func at(b,p,yaw=0.,y=0.):return W.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return W.earth(b,p,yaw,y)
static func wood(b,p,yaw=0.,y=0.):return W.wood(b,p,yaw,y)
static func off(p,yaw,x,z):return W.off(p,yaw,x,z)

static func furnish(b,plan):
	Pine.plant(b)
	for v in plan.BRIDGES:
		var q=W.vec(v)
		# The long side of each strip is the way one walks.
		if q[0].distance_to(q[1])>q[1].distance_to(q[2]):W.walk(b,(q[0]+q[3])*.5,(q[1]+q[2])*.5,q[1].distance_to(q[2]))
		else:W.walk(b,(q[0]+q[1])*.5,(q[2]+q[3])*.5,q[0].distance_to(q[1]))
	for v in plan.STILTS:W.skirt(b,v)
	church(b)
	village(b)
	hide(b,Vector2(-22.6,46.6))
	eels(b,plan)
	peat(b,plan)
	windmill(b,Vector2(-84,-70))
	engine(b,Vector2(-107,-66.4),deg_to_rad(-6.))
	spill(b,Vector2(72,-85))
	smoke(b,plan)
	for v in plan.HALLS:
		if v[5]!="pump":Pine.shed(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]),v[5])
	hung(b,Vector2(-133,84),PI*.5)
	W.graves(b,Vector2(-20,12.6),.1,2,4)
	Plots.fence(b,"stone",[[-27,8],[-21,18.6],[-9,20.4]],[[14.,4.]],1.)
	Plots.fence(b,"mesh",[[-119.6,-75],[-95,-78],[-91,-59.4],[-106,-55]],[[12.,4.6],[33.,5.]],.9)
	Plots.fence(b,"pen",[[-114,70.6],[-114.6,86],[-113,99]],[[8.,4.6],[24.,4.]],.8)
	for v in plan.DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	for i in plan.SHUT.size():W.gate(b,plan.SHUT[i],["ROOK MARSH","NORTH CUT","EAST LEVEE","SMOKE ROW"][i])
	islet(b,plan.SHOAL)
	islet(b,plan.HERON)
	cypresses(b)
	for v in [[-40,-72,1],[60,-56,2],[112,-34,0],[-106,30,1],[78,28,2],[-60,72,0]]:post(b,Vector2(v[0],v[1]),v[2])

# ---- trees -----------------------------------------------------------------
# Bald cypress: a swollen foot, knees around it, flat crowns with hanging moss.
static func cypress(g,h,n):
	var bark="6b5f4d"
	g.solid(Vector3(0,h*.11,0),Vector3(h*.26,h*.22,h*.24),bark,.42,Vector3(0,n,0),9)
	g.rod(Vector3(0,h*.18,0),Vector3(.05*h*sin(n),h*.92,.04*h*cos(n*2.)),h*.05,bark,.45,7)
	for k in 4:
		var a=k*1.7+n
		g.rod(Vector3(cos(a)*h*.09,h*.09,sin(a)*h*.09),Vector3(cos(a)*h*.21,-.05,sin(a)*h*.21),h*.035,bark,.5,5)
		g.solid(Vector3(cos(a+.8)*h*.27,.12,sin(a+.8)*h*.27),Vector3(.16,.42,.16),"7a6c57",.3,Vector3(0,a,.1),5)
	for k in 6:
		var a=k*2.4+n
		var u=k/6.
		var far=h*(.25-.13*u)
		var q=Vector3(cos(a)*far,h*(.55+.42*u),sin(a)*far)
		if k<4:g.rod(Vector3(0,q.y-h*.06,0),q,h*.02,bark,.5,4)
		g.solid(q,Vector3(h*(.38-.1*u),h*.12,h*(.33-.1*u)),LEAF[(k+int(n*3.))%4],.55,Vector3(.12*sin(a),a,.1*cos(a)),7)
		if k<4:
			for j in 2:g.solid(q+Vector3(.12*h*(j-.5),-h*.1,.05*h),Vector3(.13,h*.17,.1),"8d9478",.2,Vector3(0,a+j,0),4)

static func plant(b,p,h,y=0.):
	var step=clampi(roundi(h),2,8)
	var v=int(absf(p.x*2.+p.y))%3
	W.lay(b,"cypress %d %d"%[step,v],func(g):cypress(g,step,v*1.9+.6),p,b.rng.randf()*TAU,"stock",y)

const DENSE=[.5,.05,0.,.05,.2,.05,.1,.05]
static func cypresses(b):
	var plan=b.plan
	var extra=[[Vector2(72,-85),12.],[Vector2(-84,-70),7.],[Vector2(98,60),10.],[Vector2(-97,85),20.]]
	for v in plan.CORE+plan.HALLS:extra.append([Vector2(v[0],v[1]),10.])
	W.scatter(b,5.6,func(p):return DENSE[plan.DISTRICTS.find(b.area.district(p))],func(p):
		if not b.open(p,[1.3,1.3],0.,.2):return
		var h=Pine.clearance(b,p,b.rng.randf_range(4.6,7.6))
		plant(b,p,h)
		b.wall(p,0.,Vector2(.5,.5)*clampf(h*.13,.5,.9))
		if b.rng.randf()<.5:Pine.shrub(b,p+Vector2(1.5,.6)),W.spoken(b,extra))

static func post(b,p,n):
	# A drowned man's warning: skulls, bottles and a painted board.
	var spot=b.area.roadside(p,1.1)
	if not b.open(spot[0],[.5,.4],spot[1],.1):return
	var g=wood(b,spot[0],spot[1])
	g.rod(Vector3.ZERO,Vector3(.1,2.3,0),.08,"6d5e49",.8,6)
	g.box(Vector3(.05,1.6,.08),Vector3(1.1,.5,.06),"8f8a72",Vector3(0,0,.08*(n-1)))
	g.box(Vector3(.05,1.6,.12),Vector3(.8,.1,.02),"7b8a35",Vector3(0,0,.6))
	g.box(Vector3(.05,1.6,.12),Vector3(.8,.1,.02),"7b8a35",Vector3(0,0,-.6))
	g.solid(Vector3(.1,2.42,0),Vector3(.3,.32,.34),P.BONE,.8,Vector3(.2,0,.1),7)
	for k in 3:g.rod(Vector3(-.3+k*.3,1.34,.1),Vector3(-.3+k*.3,.95-.1*(k%2),.12),.045,["5f7a5a","7a5a3a","6a7f86"][k],.6,5)
	b.wall(spot[0],0.,Vector2(.16,.16))

# ---- the church ------------------------------------------------------------
# The nave stands to its sills in the lagoon. Its floor was raised on stones and
# is now the way across. Tall wall away from the camera, low one towards it.
static func church(b):
	var n=0
	for k in 11:
		var x=-51.6+k*2.45
		n+=1
		var gone=k in [4,8]
		var h=5.2-1.4*absf(sin(k*1.9)) if not gone else 1.2
		var g=wood(b,Vector2(x,-6.7))
		g.box(Vector3(0,-.7,0),Vector3(2.47,1.6,.9),STONE[3])
		for j in int(h/.52):
			var w=2.42 if j<2 or gone else .74
			for s in ([0] if w>1. else [-1,1]):
				g.box(Vector3(s*.84,.26+j*.52,.03*sin(j*3.+k)),Vector3(w,.5,.62),Color(STONE[(j+k*2)%3]).darkened(.05*(j%2)))
		if not gone:
			# A pointed window with what is left of its glass.
			for s in [-1,1]:
				g.box(Vector3(s*.3,3.55,0),Vector3(.2,1.1,.66),STONE[2],Vector3(0,0,s*.55))
				g.solid(Vector3(s*.2,1.9,-.05),Vector3(.3,1.2+.3*sin(k*2.),.03),["5c7a78","8a5a44","7b7f4a"][k%3],.2,Vector3.ZERO,4)
			g.box(Vector3(0,2.2,0),Vector3(.09,2.4,.12),STONE[1])
		for j in 3:g.solid(Vector3(-1.+j*.9,.12,.9+.2*sin(j*2.+k)),Vector3(.6,.36,.5),STONE[(j+k)%4],.6,Vector3(0,j+k,.1),6)
		b.wall(Vector2(x,-6.7),0.,Vector2(1.24,.36))
		if not k in [2,3,7]:
			g=wood(b,Vector2(x,3.8))
			g.box(Vector3(0,-.7,0),Vector3(2.47,1.6,.9),STONE[3])
			for j in 2:g.box(Vector3(.05*j,.26+j*.44,0),Vector3(2.4-.5*j*absf(sin(k)),.44,.6),STONE[(j+k)%3])
			b.low(Vector2(x,3.8),0.,Vector2(1.24,.34))
	# Ribs of the vault still stand over the aisle.
	for k in 5:
		var x=-50.2+k*5.4
		var g=wood(b,Vector2(x,-1.45))
		var last=Vector3(0,.4,-5.2)
		for j in 8:
			var u=(j+1)/8.
			if k==2 and j>4:break
			var q=Vector3(0,.4+7.*sin(PI*pow(u if u<.5 else 1.-u,.7)*.81),-5.2+10.4*u)
			g.rod(last,q,.17,STONE[1],1.,6)
			last=q
	# Pews pushed askew, one floats away outside.
	for k in 8:
		for s in [-1,1]:
			if (k*3+s)%5==2:continue
			var p=Vector2(-48.4+k*2.7,-1.4+s*3.55)
			var yaw=PI*.5+.12*sin(k*2.+s)
			if b.open(p,[1.05,.4],yaw+PI*.5,.05):W.lay(b,"pew",func(g):pew(g),p,yaw,"shells",0.)
			if b.open(p,[1.05,.4],yaw+PI*.5,.05):b.low(p,yaw,Vector2(.35,1.))
	for v in [[-38,9,.4],[-46,-11.4,1.9]]:W.lay(b,"pew",func(g):pew(g),Vector2(v[0],v[1]),v[2],"shells",POOL-.2)
	# The bell came down by the east door.
	var g=at(b,Vector2(-27.4,-4.4),.5)
	g.solid(Vector3(0,.62,0),Vector3(1.5,1.2,1.5),"7d6a3e",.55,Vector3(0,0,1.15),12)
	g.solid(Vector3(-.5,.4,0),Vector3(.3,.3,.3),"3d3b3a",.8)
	for k in 5:g.solid(Vector3(sin(k*2.)*1.1,.02,cos(k*1.7)*.9),Vector3(.9,.04,.7),"5f5a4e",.8,Vector3(0,k,0),6)
	b.wall(Vector2(-27.4,-4.4),.5,Vector2(.8,.75))
	steeple(b,Vector2(-55.6,-14.))

static func pew(g):
	g.box(Vector3(0,.45,0),Vector3(.42,.07,2.),"6b4f38")
	g.box(Vector3(-.2,.75,0),Vector3(.07,.55,2.),"75583f",Vector3(0,0,.12))
	for s in [-1,1]:g.box(Vector3(0,.42,s*.95),Vector3(.52,.84,.08),"5d4431")

# Fourteen metres of tower, leaning out over the water it sinks in.
static func steeple(b,p):
	var g=wood(b,p,.1,POOL)
	var old=g.frame
	g.frame=old*Transform3D(Basis.from_euler(Vector3(-.05,0,.09)),Vector3.ZERO)
	for j in 14:
		var c=Color(STONE[j%3]).darkened(.18 if j<2 else .0)
		var w=4.4-.03*j
		if j in [9,10,11]:
			for s in [-1,1]:
				for t in [-1,1]:g.box(Vector3(s*w*.4,.35+j*.7,t*w*.4),Vector3(w*.2,.7,w*.2),c)
			g.box(Vector3(0,.35+j*.7,0),Vector3(w*.72,.68,w*.72),"24211f")
			continue
		g.box(Vector3(0,.35+j*.7,0),Vector3(w,.7,w),c)
		if j%2:
			for s in [-1,1]:g.box(Vector3(s*w*.47,.35+j*.7,w*.47),Vector3(.5,.66,.5),Color(STONE[2]))
	for y in [2.1,6.3,9.9]:g.box(Vector3(0,y,0),Vector3(4.8,.2,4.8),STONE[2])
	for k in 4:g.box(Vector3(0,6.7+k*.55,2.),Vector3(2.4,.1,.3),"6d5e49",Vector3(.5,0,.04*sin(k*2.)))
	g.solid(Vector3(0,12.4,0),Vector3(5.,5.,5.),"4f5550",.07,Vector3.ZERO,4)
	for k in 9:g.solid(Vector3(sin(k*2.4)*(1.8-.14*k),10.4+k*.42,cos(k*2.4)*(1.8-.14*k)),Vector3(.8,.5,.7),"6a4a3a" if k%2 else "2a2826",.6,Vector3(0,k,0),5)
	g.rod(Vector3(0,14.6,0),Vector3(0,16.4,0),.07,P.IRON,1.,5)
	g.box(Vector3(0,15.8,0),Vector3(1.,.1,.1),P.IRON)
	for k in 7:P.grime(g,Vector3(-2.+k*.6,9.8,2.24),Vector3(-1.6+k*.6,9.8,2.24),1.6,2,"4c5a3a")
	g.solid(Vector3(0,.3,0),Vector3(5.2,.9,5.2),"4c5a3a",.9,Vector3.ZERO,4)
	g.frame=old

# ---- the village -----------------------------------------------------------
static func village(b):
	# The catch nobody could explain, five metres of it on the net hoist.
	var p=Vector2(36.8,-8.4)
	var g=wood(b,p,.2)
	for s in [-1,1]:g.rod(Vector3(s*1.5,0,-.5),Vector3(s*.25,6.4,0),.14,"6d5e49",.8,7)
	g.rod(Vector3(0,0,1.4),Vector3(0,6.4,0),.12,"6d5e49",.8,7)
	g.rod(Vector3(0,6.2,.1),Vector3(0,5.4,.1),.04,"a39468",1.,4)
	var q=at(b,p,.2)
	q.solid(Vector3(0,4.7,.1),Vector3(1.5,1.3,1.),"58604c",.7,Vector3(PI,0,0),10)
	q.solid(Vector3(0,3.2,.1),Vector3(1.5,2.,1.05),"5f6750",.62,Vector3(PI,0,0),10)
	q.solid(Vector3(.05,1.5,.1),Vector3(.95,1.8,.6),"5f6750",.3,Vector3(PI,0,.04),9)
	q.solid(Vector3(0,3.3,.46),Vector3(.9,2.6,.4),"b1aa8c",.8,Vector3.ZERO,8)
	q.solid(Vector3(.1,.5,.1),Vector3(1.5,.7,.1),"4c5342",.4,Vector3(PI,0,0),5)
	for s in [-1,1]:
		q.solid(Vector3(s*.85,3.9,.1),Vector3(.9,.5,.08),"4c5342",.4,Vector3(0,0,s*.7),5)
		q.solid(Vector3(s*.5,5.,.55),Vector3(.2,.2,.12),"c9b545",.8,Vector3.ZERO,7)
		for k in 3:q.rod(Vector3(s*.3,5.2,.5),Vector3(s*(1.1+.2*k),4.4-.4*k,.9),.022,"4c5342",.4,4)
	# Opened from throat to tail, and a boot in what fell out.
	q.solid(Vector3(0,2.9,.66),Vector3(.3,1.9,.08),"5a1f1c",.6,Vector3.ZERO,6)
	for k in 7:q.solid(Vector3(sin(k*2.)*.6,.08,.9+.5*cos(k*1.7)),Vector3(.5,.18,.4),"5a2723" if k%2 else "7a4a3e",.6,Vector3(0,k,0),6)
	q.box(Vector3(.5,.2,1.3),Vector3(.2,.24,.46),"2f2a28",Vector3(.2,.6,0))
	b.wall(p,.2,Vector2(.9,.5))
	# Lines of washing and lanterns between the roofs, boats tied below.
	for v in [[33.4,-2.2,33.4,6.6],[50.6,-1.2,50.6,6.6],[66.4,-1.6,66.4,7.6]]:
		var a=Vector2(v[0],v[1])
		var c=Vector2(v[2],v[3])
		for e in [a,c]:
			wood(b,e).rod(Vector3(0,-1.8,0),Vector3(0,3.7,0),.09,"6d5e49",.85,6)
			b.wall(e,0.,Vector2(.14,.14))
		var h=wood(b,(a+c)*.5)
		var half=(c-a)*.5
		for k in 6:
			var u=k/6.*2.-1.
			var w=(k+1)/6.*2.-1.
			h.rod(Vector3(half.x*u,3.6-.5*(1.-u*u),half.y*u),Vector3(half.x*w,3.6-.5*(1.-w*w),half.y*w),.018,"3a342c",1.,3)
			if k%2:h.solid(Vector3(half.x*u,3.3-.5*(1.-u*u),half.y*u),Vector3(.26,.36,.26),"e0a552" if k==3 else "7d5b3c",.8,Vector3.ZERO,7)
	for v in [[26,11,.5,0],[50.4,-8,1.5,1],[70,10,1.2,2],[28,-13,2.4,1],[49,33,.2,0],[-14,38,1.1,2],[-32,56,.4,0]]:
		W.lay(b,"skiff %d"%v[3],func(g2):skiff(g2,v[3]),Vector2(v[0],v[1]),v[2],"shells",POOL)

static func skiff(g,n):
	var tint=["6a5a45","5b6b52","7a4a38"][n]
	g.solid(Vector3(0,.1,0),Vector3(1.4,.5,4.),tint,1.2,Vector3(0,0,.04 if n else .5),8)
	g.box(Vector3(0,.3,0),Vector3(1.1,.06,3.1),"3c3226")
	for z in [-1.,.2,1.2]:g.box(Vector3(0,.42,z),Vector3(1.4,.06,.26),"8b7657")
	if n!=1:g.rod(Vector3(.3,.5,-1.),Vector3(1.6,.3,1.4),.04,"8b7657",1.,5)

# Reed hut on the west pier, half way across the lagoon.
static func hide(b,p):
	var g=wood(b,p)
	for v in [[-3.,-2.],[3.,-2.],[-3.,2.],[3.,2.]]:
		g.rod(Vector3(v[0],0,v[1]),Vector3(v[0],2.5,v[1]),.1,"6d5e49",.9,6)
		b.wall(p+Vector2(v[0],v[1]),0.,Vector2(.14,.14))
	for k in 16:
		var x=-3.+k*.4
		if absf(x)>.5:g.solid(Vector3(x,1.,-2.),Vector3(.44,2.+.3*sin(k*2.),.12),["9a8a58","877848","a8986a"][k%3],.8,Vector3(0,0,.04*sin(k)),5)
	for s in [-1,1]:
		for k in 8:g.solid(Vector3(s*3.,.9,-1.7+k*.42),Vector3(.12,1.8+.2*sin(k*3.),.44),["9a8a58","877848","a8986a"][(k+1)%3],.8,Vector3.ZERO,5)
		b.wall(p+Vector2(s*3.,-.4),0.,Vector2(.12,1.5))
	b.wall(p+Vector2(-1.8,-2.),0.,Vector2(1.2,.12))
	b.wall(p+Vector2(1.8,-2.),0.,Vector2(1.2,.12))
	for k in 7:g.box(Vector3(-3.+k,2.65,-1.1),Vector3(1.02,.18,2.2),["8d7e50","9f8f5e"][k%2],Vector3(.22,0,.02*sin(k*2.)))
	g.box(Vector3(1.8,.45,-1.2),Vector3(1.6,.08,.5),"8b7657")
	g.solid(Vector3(1.6,.62,-1.2),Vector3(.5,.24,.3),"55603f",.8)
	g.rod(Vector3(1.9,.95,-1.7),Vector3(2.,1.05,-1.),.05,P.IRON,1.2,7)

# ---- eel farm --------------------------------------------------------------
static func eels(b,plan):
	for i in plan.TANKS.size():
		var v=plan.TANKS[i]
		var p=Vector2(v[0],v[1])
		var bad=i==4
		var g=wood(b,p)
		g.box(Vector3(0,-.42,0),Vector3(v[2]*2.-.5,.06,v[3]*2.-.5),"5f7a26" if bad else "2c3527")
		for s in [-1,1]:
			for k in 4:
				g.box(Vector3((k-1.5)*v[2]*.5,.06,s*(v[3]-.02)),Vector3(v[2]*.5-.04,.3,.26),W.TIMBER[(k+i)%4])
				g.box(Vector3((k-1.5)*v[2]*.5,-.35,s*(v[3]-.12)),Vector3(v[2]*.5-.04,.7,.12),"54452f")
			for k in 3:g.box(Vector3(s*(v[2]-.02),.06,(k-1)*v[3]*.66),Vector3(.26,.3,v[3]*.66-.04),W.TIMBER[(k+i+1)%4])
			for t in [-1,1]:g.rod(Vector3(s*v[2],-.6,t*v[3]),Vector3(s*v[2],.75,t*v[3]),.13,"5a4a36",.9,7)
		# Backs of eels breaking the surface; in the bad tank they lie belly up.
		for k in (5 if bad else 3):
			var q=Vector3(sin(k*2.3+i)*v[2]*.6,-.38,cos(k*1.9+i)*v[3]*.55)
			var a=k*1.3+i
			var line=[]
			for j in 6:line.append(q+Vector3(cos(a)*(j-2.5)*.42+sin(a)*.18*sin(j*1.6),0,-sin(a)*(j-2.5)*.42+cos(a)*.18*sin(j*1.6)))
			P.tube(g,line,.09,"b7b48c" if bad else "3f4636",5)
		if bad:
			g.solid(Vector3(1.8,-.2,.6),Vector3(.86,1.14,.86),"ab7a2b",1.,Vector3(1.3,0,.5),12)
			for k in 6:g.solid(Vector3(1.4-.7*k,-.37,.8*sin(k*2.)),Vector3(1.4-.1*k,.03,.9),["8fa83a","a9bf4c"][k%2],.8,Vector3(0,k,0),8)
		else:
			g.box(Vector3(0,.16,0),Vector3(.5,.08,v[3]*2.),"8b7657")
		b.low(p,0.,Vector2(v[2],v[3]))
	# Sluice and a hand wheel that feeds the tanks.
	for v in [[-97,68.6,0.],[-67.4,88,1.4]]:
		var p=Vector2(v[0],v[1])
		if not W.clear(b,p,Vector2(1.1,.5),v[2],.1,.3):continue
		var g=wood(b,p,v[2])
		for s in [-1,1]:g.box(Vector3(s*.8,.9,0),Vector3(.18,1.9,.22),W.TIMBER[1])
		g.box(Vector3(0,1.75,0),Vector3(1.9,.18,.24),W.TIMBER[0])
		g.box(Vector3(0,.55,0),Vector3(1.4,.9,.08),"6b5c46")
		P.ring(g,Vector3(0,1.75,.3),.4,.04,P.RUST,12,Vector3.BACK)
		b.wall(p,v[2],Vector2(.95,.2))

# Hooks along the beams of the eel house, most of them still hung.
static func hung(b,p,yaw):
	for k in 6:
		for s in [-1,1]:
			var g=wood(b,off(p,yaw,-6.2+k*2.4,s*2.2),yaw)
			g.rod(Vector3(-1.,2.3,0),Vector3(1.,2.3,0),.04,"6d5e49",1.,5)
			for j in 4:
				if (k+j*3+s)%4==1:continue
				g.rod(Vector3(-.8+j*.5,2.28,0),Vector3(-.78+j*.5,1.25+.15*sin(j*2.+k),.06),.055,"4a4a38" if (j+k)%5 else "8a7a5a",.5,5)

# ---- peat ------------------------------------------------------------------
static func turves(g,n):
	# A drying stack of cut turves, laid open like a wall.
	for j in 5:
		for i in 6-j:
			for z in 2:g.box(Vector3((i-(5-j)*.5)*.52+.03*sin(j*3.+i),.13+j*.24,(z-.5)*.5),Vector3(.44,.2,.44),["4a392a","594632","3f3125"][(i+j+z+n)%3],Vector3(0,.12*sin(i*2.+j+n),0))

static func peat(b,plan):
	for v in plan.PEAT:
		var p=Vector2(v[0],v[1])
		var g=earth(b,p,0.,-.66)
		for k in 5:g.solid(Vector3((k-2)*2.2,.03,.3*sin(k*2.)),Vector3(2.8,.03,1.8),"20201d" if k%2 else "2b2a24",.9,Vector3(0,.3*sin(k),0),9)
		for k in 10:P.rock(g,Vector3((k-4.5)*1.3,.5,(2.1 if k%2 else -2.1)),Vector3(.8,.3,.5),["4a392a","594632"][k%2],k)
		# Spade marks: a stair of clean cuts at one end.
		for k in 3:g.box(Vector3(-6.+k*.5,.5-k*.2,-.6),Vector3(.5,.22,1.6),"33281f")
	for v in [[-128,12.4,0],[-120,12,1],[-114.6,11.6,2],[-127,21.4,1],[-120.6,21.6,0],[-92,18,2],[-88,26,0],[-94,24,1],[-80,26,2],[-78,18.4,1],[-90,32,1],[-72,24,0],[-127,31.4,2],[-114,2,1]]:
		var p=Vector2(v[0],v[1])
		var yaw=.12*sin(v[0])
		if not W.clear(b,p,Vector2(1.6,.6),yaw,.25,.5):continue
		W.lay(b,"turves %d"%v[2],func(g):turves(g,v[2]),p,yaw,"stock",0.)
		b.wall(p,yaw,Vector2(1.5,.5))
	# What the cutters found: a brown man with a rope round his neck, on boards.
	var p=Vector2(-84,22)
	var g=wood(b,p,.2)
	for k in 6:g.box(Vector3((k-2.5)*.5,.12,0),Vector3(.46,.1,1.5),W.TIMBER[k%4])
	g.solid(Vector3(-.1,.32,0),Vector3(1.5,.26,.5),"3a281c",.7,Vector3(0,.1,0),8)
	g.solid(Vector3(-1.05,.36,.05),Vector3(.36,.34,.32),"45301f",.7,Vector3(0,0,.2),7)
	P.ring(g,Vector3(-.82,.38,.04),.17,.04,"8a7448",9,Vector3.RIGHT)
	for s in [-1,1]:g.rod(Vector3(.6,.32,s*.14),Vector3(1.4,.28,s*.3),.09,"3a281c",.7,6)
	g.rod(Vector3(-.4,.42,.2),Vector3(.3,.5,-.1),.06,"45301f",.8,5)
	for v in [[-2.6,-1.5],[2.6,-1.5],[2.6,1.7],[-2.6,1.7]]:
		g.rod(Vector3(v[0],0,v[1]),Vector3(v[0],1.,v[1]),.05,"a39468",1.,5)
		g.solid(Vector3(v[0],1.04,v[1]),Vector3(.2,.2,.2),"e0a552",.8,Vector3.ZERO,6)
	b.low(p,.2,Vector2(1.6,.8))
	for v in [[-86.6,24.6,1.2,0],[-81,20.4,.3,1]]:W.fallen(b,Vector2(v[0],v[1]),v[2],v[3])

# ---- pump house ------------------------------------------------------------
# A drainage mill, tarred boards on a brick foot, two of its four sails torn.
static func windmill(b,p):
	var g=wood(b,p)
	for k in 8:
		var a=(k+.5)*TAU/8.
		g.box(Vector3(cos(a)*3.,.7,sin(a)*3.),Vector3(.5,1.5,2.5),["7b5446","6d493d"][k%2],Vector3(0,-a,0))
	g.solid(Vector3(0,1.5,0),Vector3(6.9,.2,6.9),STONE[2],1.,Vector3.ZERO,8)
	for j in 7:
		var r=6.-.42*j
		g.solid(Vector3(0,2.1+j*1.05,0),Vector3(r,1.02,r),["4d473f","554e45","454039"][j%3],.94,Vector3.ZERO,8)
		g.solid(Vector3(0,1.62+j*1.05,0),Vector3(r+.12,.08,r+.12),"3a352f",1.,Vector3.ZERO,8)
	for v in [[0.,3.4,2.72],[0.,6.4,2.12]]:
		g.box(Vector3(v[0],v[1],v[2]),Vector3(.8,1.,.2),"b9b098")
		g.box(Vector3(v[0],v[1],v[2]+.08),Vector3(.6,.8,.1),"23282a")
	g.box(Vector3(0,1.1,3.1),Vector3(1.3,2.1,.3),"8a7a5e")
	g.solid(Vector3(0,9.7,0),Vector3(3.6,1.6,3.6),"6a5d4b",.35,Vector3.ZERO,8)
	g.rod(Vector3(0,9.4,.6),Vector3(0,9.6,3.2),.24,P.IRON,1.,8)
	for k in 4:
		var a=k*PI*.5+.52
		var d=Vector3(cos(a),sin(a),0)
		var side=Vector3(-sin(a),cos(a),0)
		var c=Vector3(0,9.6,3.2)
		var long_=6.2 if k!=1 else 3.4
		g.rod(c,c+d*long_,.13,"7d6f58",.6,6)
		for s in [.5,1.5]:g.rod(c+d*1.2+side*s,c+d*long_+side*s*.9,.045,"8d7e62",1.,4)
		for j in int(long_*1.5):
			var u=1.2+j*.66
			if (j*3+k)%7==3:continue
			g.rod(c+d*u,c+d*u+side*1.5,.035,"8d7e62",1.,4)
			if k in [0,3] and j%5!=2:g.tri(g.frame*(c+d*u),g.frame*(c+d*(u+.62)),g.frame*(c+d*u+side*1.45),Color("a59a7e"))
			if k in [0,3] and j%5!=2:g.tri(g.frame*(c+d*(u+.62)),g.frame*(c+d*(u+.62)+side*1.45),g.frame*(c+d*u+side*1.45),Color("9a8f73"))
	b.wall(p,0.,Vector2(3.2,2.2))
	b.wall(p,0.,Vector2(2.2,3.2))
	b.wall(p,PI*.25,Vector2(2.9,2.))
	# Scoop wheel in its trough, and the black water it lifted last.
	var q=p+Vector2(6.,-1.6)
	if b.open(q,[1.5,2.3],0.,.1):
		var h=wood(b,q)
		for s in [-1,1]:h.box(Vector3(s*.8,.45,0),Vector3(.2,1.,4.6),"6d493d")
		for s in [-1,1]:P.ring(h,Vector3(s*.45,1.6,0),1.7,.09,"5a4a36",16,Vector3.RIGHT)
		for k in 8:
			var a=k*PI*.25
			h.rod(Vector3(0,1.6,0),Vector3(0,1.6+cos(a)*1.7,sin(a)*1.7),.07,"6d5e49",1.,5)
			h.box(Vector3(0,1.6+cos(a)*1.9,sin(a)*1.9),Vector3(.95,.5,.07),"6d5e49",Vector3(a,0,0))
		b.wall(q,0.,Vector2(1.,2.3))

# Low brick pump room with its roof off: a diesel, a flywheel and three pipes.
static func engine(b,p,yaw):
	var half=Vector2(6.6,4.4)
	var tint=Color("7b5446")
	var c=b.cast
	b.own(p)
	c=b.cast
	c.at(Vector3(p.x,0,p.y),yaw)
	for i in 6:
		for j in 4:c.box(Vector3((i-2.5)*2.18,.02,(j-1.5)*2.18),Vector3(2.12,.06,2.12),["8a867b","7d796f","938e82"][(i*2+j)%3])
	c.at()
	b.ruin(p,yaw,Vector2(-half.x,half.y),half,[.3,.74],tint,2.6,1.5)
	b.ruin(p,yaw,Vector2(half.x,-half.y),-half,[.5],tint,3.4,1.3)
	b.ruin(p,yaw,-half,Vector2(-half.x,half.y),[],tint,3.,1.2)
	b.ruin(p,yaw,half,Vector2(half.x,-half.y),[.5],tint,3.,1.4)
	var q=off(p,yaw,-2.4,-1.)
	var g=at(b,q,yaw)
	g.box(Vector3(0,.2,0),Vector3(4.2,.4,1.7),"6f6c64")
	g.solid(Vector3(0,.95,0),Vector3(3.2,1.2,1.2),"4d6358",.9)
	for k in 4:
		g.solid(Vector3(-1.1+k*.72,1.75,0),Vector3(.5,.5,.6),"5d7266",.85,Vector3.ZERO,7)
		g.rod(Vector3(-1.1+k*.72,1.6,.4),Vector3(-1.1+k*.72,1.6,.75),.09,P.RUST,1.,6)
	g.rod(Vector3(-1.5,1.6,.78),Vector3(1.7,1.6,.78),.13,P.RUST,1.,8)
	g.rod(Vector3(1.7,1.6,.78),Vector3(1.8,4.6,.78),.14,P.RUST,1.,8)
	P.ring(g,Vector3(2.2,1.1,0),1.,.13,"3d3b3a",18,Vector3.RIGHT)
	for k in 6:g.rod(Vector3(2.2,1.1,0),Vector3(2.2,1.1+sin(k*PI/3.)*.95,cos(k*PI/3.)*.95),.05,"3d3b3a",1.,4)
	b.wall(q,yaw,Vector2(2.4,.95))
	for k in 3:
		var r=off(p,yaw,3.+k*1.3,-3.)
		g=at(b,r,yaw)
		g.rod(Vector3(0,.4,-1.6),Vector3(0,.4,1.2),.34,["6f7d6a","66735f","77846f"][k],1.,10)
		g.rod(Vector3(0,.4,1.2),Vector3(0,.4,1.35),.44,P.CAST,1.,10)
		P.ring(g,Vector3(0,1.05,.2),.3,.04,"a34a30",10)
		g.rod(Vector3(0,.7,.2),Vector3(0,1.05,.2),.05,P.CHROME,1.,5)
	b.low(off(p,yaw,4.3,-3.),yaw,Vector2(1.8,1.3))

# ---- the spill -------------------------------------------------------------
# A tanker left the wood track, rolled, and split on a cypress.
static func spill(b,p):
	var g=earth(b,p)
	P.stain(g,Vector3(0,0,1.),Vector2(17,11),"3f4423",.4)
	P.stain(g,Vector3(1.,.02,2.),Vector2(12,7),"66762c",1.2)
	P.stain(g,Vector3(2.,.04,2.6),Vector2(7.4,3.8),"8fa83a",.7)
	for k in 14:g.solid(Vector3(2.+sin(k*2.4)*3.1,.09,2.6+cos(k*1.9)*1.6),Vector3(.3+.2*(k%3),.12,.3+.1*(k%2)),"b1c456",.4,Vector3(0,k,0),7)
	var q=p+Vector2(-.6,-1.)
	g=at(b,q,.24)
	g.rod(Vector3(-3.6,1.2,0),Vector3(1.7,1.2,0),1.2,"8f958c",1.,16)
	g.rod(Vector3(2.5,1.1,.1),Vector3(3.9,1.05,.2),1.18,"868c83",1.,16)
	g.rod(Vector3(1.6,1.15,0),Vector3(2.6,1.1,.1),1.02,"23261c",1.,14)
	for k in 9:
		var a=k*TAU/9.
		g.solid(Vector3(1.8,1.2+sin(a)*1.1,cos(a)*1.1),Vector3(.7,.3,.3),"777d74",.2,Vector3(a,0,.5),4)
	for x in [-3.,-1.6,-.2,1.2]:P.ring(g,Vector3(x,1.2,0),1.22,.05,"6d7269",14,Vector3.RIGHT)
	g.box(Vector3(-1.2,1.3,1.2),Vector3(3.2,.5,.05),"9c5a2f",Vector3(.1,0,0))
	for k in 4:g.solid(Vector3(-2.4+k*.8,1.3,1.24),Vector3(.3,.34,.03),"e0c583",.1,Vector3(PI*.5,0,0),4)
	g.box(Vector3(-1.,2.2,-.8),Vector3(5.,.14,.3),"4b4a46",Vector3(.6,0,0))
	for x in [-3.2,-2.2]:
		for s in [0.,.7]:g.rod(Vector3(x,2.,-1.1-s*.2),Vector3(x,2.35,-1.6-s*.2),.5,P.RUBBER,1.,12)
	b.wall(q,.24,Vector2(3.9,1.25))
	# Cab torn off, door open to the sky.
	q=p+Vector2(-6.4,2.4)
	g=at(b,q,1.)
	g.box(Vector3(0,1.,0),Vector3(2.2,1.9,2.2),"7a5a38",Vector3(0,0,1.45))
	g.box(Vector3(-.2,1.9,.2),Vector3(1.4,.1,1.5),"2a3335")
	g.box(Vector3(-.4,2.5,-.9),Vector3(1.2,1.1,.09),"7a5a38",Vector3(.4,0,.1))
	for z in [-.8,.8]:g.rod(Vector3(.7,1.,z-.2),Vector3(.7,1.,z+.2),.5,P.RUBBER,1.,12)
	b.wall(q,1.,Vector2(1.2,1.2))
	for v in [[-3.4,4.4,.3,0],[6.6,-2.2,1.4,1],[7.6,1.,.2,2]]:W.fallen(b,p+Vector2(v[0],v[1]),v[2],v[3])
	Plots.light(b,"puddle",p+Vector2(2,3),0.)

# ---- smoke row -------------------------------------------------------------
# Tall racks over fire pits. Between the split fish hang longer bundles.
static func rack(g,n):
	for s in [-1,1]:
		for t in [-1,1]:g.rod(Vector3(s*2.3,0,t*.9),Vector3(s*2.1,3.3,0),.09,"5f4f3b",.85,6)
	for y in [2.2,3.2]:g.rod(Vector3(-2.5,y,(3.3-y)*.27),Vector3(2.5,y,(3.3-y)*.27),.06,"5f4f3b",1.,5)
	for k in 9:
		var x=-2.+k*.5
		if (k*3+n)%7==2:continue
		if (k+n)%6==4:
			g.solid(Vector3(x,1.95,0),Vector3(.46,1.9,.4),"8f8468",.7,Vector3(0,k,.04),7)
			for y in [1.3,1.9,2.5]:P.ring(g,Vector3(x,y,0),.23,.025,"5c4a34",7,Vector3.UP,0.,TAU,3)
			continue
		g.solid(Vector3(x,2.65,.05),Vector3(.3,.95,.07),["8a6a42","6e4f33","9c7a4c"][(k+n)%3],.5,Vector3(.05,0,.06*sin(k*2.)),5)
		g.solid(Vector3(x,2.12,.05),Vector3(.26,.2,.06),"5c4330",.3,Vector3(PI,0,0),4)
	g.solid(Vector3(0,.02,0),Vector3(3.6,.05,1.3),"2b2725",.8,Vector3.ZERO,10)
	for k in 9:g.solid(Vector3(sin(k*2.4)*1.4,.08,cos(k*1.7)*.4),Vector3(.24,.12,.2),"d8662a" if k%3==n%3 else "57504a",.6,Vector3(0,k,0),5)

static func smoke(b,plan):
	for v in [[93,62,.06,0],[100.6,63.4,.1,1],[93.6,69,-.05,2],[101,56.6,.04,2],[106.6,58,1.5,0]]:
		var p=Vector2(v[0],v[1])
		if not W.clear(b,p,Vector2(2.6,1.),v[2],.2,.6):
			b.missed.append(["rack",p])
			continue
		W.lay(b,"smoke rack %d"%v[3],func(g):rack(g,v[3]),p,v[2],"shells",0.)
		for s in [-1,1]:b.wall(off(p,v[2],s*2.2,0),v[2],Vector2(.2,.8))
		b.low(p,v[2],Vector2(1.7,.5))
		Plots.light(b,"embers",p,v[2])
	# Boats drawn up and tarred, one chopped for the fires.
	var p=Vector2(118,82)
	var g=wood(b,p,.7)
	for k in 7:g.rod(Vector3(-2.1+k*.7,.1,-.9),Vector3(-2.1+k*.7,.9+.2*sin(k*2.),-1.2),.07,"6d5e49",.7,5)
	for k in 7:g.rod(Vector3(-2.1+k*.7,.1,.9),Vector3(-2.1+k*.7,.6+.5*absf(sin(k*2.)),1.2),.07,"6d5e49",.7,5)
	g.rod(Vector3(-2.8,.12,0),Vector3(2.8,.12,0),.12,"5f4f3b",1.,6)
	for j in 2:g.box(Vector3(0,.4+j*.3,-1.08-j*.06),Vector3(4.6-j,.24,.06),W.TIMBER[j])
	for k in 5:g.box(Vector3(3.6+.3*sin(k*2.),.1+.07*k,.4*sin(k*3.)),Vector3(1.3,.08,.2),W.TIMBER[k%4],Vector3(0,k,0))
	b.wall(p,.7,Vector2(2.7,1.1))

# ---- shores ----------------------------------------------------------------
# Islets get the same bank as the land: stones, roots and reeds.
static func islet(b,poly):
	var points=W.vec(poly)
	for i in points.size():
		var a=points[i]
		var c=points[(i+1)%points.size()]
		var out=a.direction_to(c).orthogonal()
		if Geometry2D.is_point_in_polygon((a+c)*.5+out*.4,PackedVector2Array(points)):out=-out
		var n=maxi(1,int(a.distance_to(c)/1.9))
		for k in n:
			var p=a.lerp(c,(k+.5)/n)
			if b.area.inside(p+out*1.5):continue
			var g=earth(b,p)
			for j in 2:g.solid(Vector3(out.x*(.2+j*.7)+.3*sin(k*3.),-.12-.4*j,out.y*(.2+j*.7)),Vector3(1.2,.8,1.),Color("7c7669").darkened(.1*j),.6,Vector3(0,k*2.1,.1),6)
			if k%2:W.lay(b,"rushes %d"%(k%4/2),func(h):Props.draw(h,"reeds",[[1.5,.8]],k%4*1.7),p+out*1.3,-out.angle(),"stock",-.8)

static func lily(g,n):
	for k in 9:
		var q=Vector3(cos(k*2.4+n)*(.5+.25*k),.02*k*.1,sin(k*2.4+n)*(.4+.2*k))
		g.solid(q,Vector3(.9+.3*sin(k+n),.03,.8),SLIME[(k+n)%3] if n<2 else ["4f6338","5f7040","46582f"][k%3],.9,Vector3(0,k,0),8)
		if k%4==1 and n==2:g.solid(q+Vector3(0,.12,0),Vector3(.24,.2,.24),"cdc6a6",1.5,Vector3.ZERO,6)

# Cypress swamp all round the outside. The lagoon stays open: only weed, stumps
# and what floats.
static func edge(b):
	W.belt(b,5,5.2,func(p,free_,_out,row):
		var lagoon=p.x>-64. and p.x<72. and p.y>-58. and p.y<112.
		var luck=b.rng.randf()
		if lagoon:
			if row>1 or free_<2.:return
			if luck<.3:W.lay(b,"lily %d"%((row+int(luck*10.))%2),func(g):lily(g,(row+int(luck*10.))%2),p,luck*20.,"stock",POOL)
			elif luck<.36:W.lay(b,"stake",func(g):Props.tree(g,"snag",2.6,luck*30.),p,luck*30.,"stock",POOL)
			return
		if luck<.16:W.lay(b,"lily %d"%(row%3),func(g):lily(g,row%3),p,luck*20.,"stock",POOL)
		elif luck<.3:W.lay(b,"rushes %d"%(row%2),func(g):Props.draw(g,"reeds",[[1.5,.8]],row%2*1.7),p,luck*20.,"stock",POOL+.3)
		elif luck<.78:plant(b,p,W.ceiling(b,p,free_,b.rng.randf_range(4.6,8.2)),POOL))
