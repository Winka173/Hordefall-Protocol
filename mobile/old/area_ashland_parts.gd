extends RefCounted
# Set pieces of Ashland: the broken water bomber and its lane of felled trees,
# the chimneys of Maple Court, the burnt forest, the line the dozers cut and the
# green hollow. `b` is the builder in area_build.gd. Local x runs to the right
# and z towards the camera when the yaw is 0, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Base=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const R=preload("res://old/area_reactor_parts.gd")
const M=preload("res://old/area_modern.gd")
const Kit=preload("res://old/area_fort_kit.gd")
const Wild=preload("res://old/area_wild_parts.gd")
const Dawn=preload("res://old/area_dawn_parts.gd")
const Props=preload("res://old/street_props.gd")
const Geo=preload("res://old/geometry.gd")
const Garage=preload("res://old/garage.gd")
const Fire=preload("res://old/area_ashland_fire.gd")
const CHAR=["2b2625","332c29","25211f"]
const ASH=["8f8c86","7c7974","a09c94"]
const WHITE="c9c3b2"          # paint of the bomber
const RED="a43f2c"
const ROCK=["8b8579","7c7669","989184"]
const DUTY="b58a34"           # yellow of the dozers

static func at(b,p,yaw=0.,y=0.):return Base.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Pine.earth(b,p,yaw,y)
static func shed(b,p,yaw=0.,y=0.):return R.shed(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func face(g,pts,tint,out):Garage.face(g,pts,tint,out)
static func hash_(a,c):return fposmod(sin(a*12.9898+c*78.233)*43758.5453,1.)
static func vec(v):return Vector2(v[0],v[1])

static func furnish(b,plan):
	Pine.plant(b)
	# The lookout stands on its rock, not in it.
	b.arena.get_meta("landmark").root.position.y=b.area.height(vec(plan.MARK))
	bomber(b,plan.WRECK[0],plan.WRECK[1])
	scar(b)
	var glows=beds(b,plan)
	for i in plan.PLOTS.size():plot(b,vec(plan.PLOTS[i]),deg_to_rad(plan.PLOTS[i][2]),i)
	for v in plan.HALLS:
		if v.size()>5:M.block(b,vec(v),deg_to_rad(v[2]),Vector2(v[3],v[4]),v[6].size(),v[5],Kit.fitter(v[6]))
		else:Base.hall(b,vec(v),deg_to_rad(v[2]),Vector2(v[3],v[4]))
	Pine.burner(b,plan.BURNER)
	pumps(b)
	line(b)
	shelter(b)
	mill(b)
	for v in JAM:b.put(v.slice(3),Vector2(v[0],v[1]),deg_to_rad(v[2]))
	hollow(b)
	rock(b,plan)
	square(b)
	Kit.plots(b,func(p):
		if p.x<-54. or p.y>78.:return null
		return ["8a867c","rail" if p.y>20. else ""])
	for v in plan.SHUT:R.gate(b,vec(v))
	for v in plan.DRUMS:Pine.drum(b,vec(v))
	Pine.markers(b)
	Dawn.lamps(b,[],glows)
	forest(b,plan)

# The last column out of town, nose to tail where the smoke caught it. One lane
# stays open between the wrecks.
const JAM=[[4.6,29.4,-40,"hulk"],[18.4,47.2,-50,"hulk"],[27.4,50.8,-34,"fleet",3],[31.6,67.,-12,"car","6b7a80"],
	[63.6,1.2,-70,"hulk"],[-47.6,-27.4,-34,"hulk"],[-39.6,-19.6,-40,"car","6d5a42"],[-31.4,-106.8,10,"hulk"],[-38.6,-90.6,30,"car","5f5a52"],[-52.8,-55.,10,"hulk"]]

# ---- the bomber --------------------------------------------------------------
# Stations from the tail to the nose: z, half width, height of the axis, half height.
const LINE=[[-10.6,.25,3.3,.3],[-8.6,.75,2.95,.8],[-5.4,1.4,2.45,1.45],[-2.,1.75,2.05,1.85],[4.6,1.75,1.95,1.85],[6.8,1.6,1.9,1.7],[8.4,1.15,1.75,1.25],[9.6,.35,1.55,.45]]
const SIDES=14
static func rib(z,j,torn=0.):
	var k=LINE.size()-2
	for i in LINE.size()-1:
		if z<=LINE[i+1][0]:
			k=i
			break
	var u=clampf((z-LINE[k][0])/(LINE[k+1][0]-LINE[k][0]),0.,1.)
	var a=j*TAU/SIDES
	return Vector3(cos(a)*lerpf(LINE[k][1],LINE[k+1][1],u),lerpf(LINE[k][2],LINE[k+1][2],u)+sin(a)*lerpf(LINE[k][3],LINE[k+1][3],u),z+torn)

static func hull(g,from,to,gone,torn,n,burn):
	var count=maxi(2,roundi((to-from)/1.1))
	for i in count:
		var z0=lerpf(from,to,float(i)/count)
		var z1=lerpf(from,to,float(i+1)/count)
		var mid=(z0+z1)*.5
		for j in SIDES:
			if gone.call(mid,j):continue
			var bite=[0.,0.,0.,0.]
			if i==0 and torn[0]:bite=[hash_(j,n)*1.2,hash_((j+1)%SIDES,n)*1.2,0.,0.]
			if i==count-1 and torn[1]:bite=[0.,0.,-hash_((j+1)%SIDES,n+3)*1.2,-hash_(j,n+3)*1.2]
			var q=[rib(z0,j,bite[0]),rib(z0,(j+1)%SIDES,bite[1]),rib(z1,(j+1)%SIDES,bite[2]),rib(z1,j,bite[3])]
			var a=(j+.5)*TAU/SIDES
			var out=Vector3(cos(a),sin(a),0)
			# White above, red below, a red band behind the wing and a red nose.
			var c=Color(WHITE if sin(a)>-.1 else RED).darkened(.1*hash_(i*3+j,n))
			if mid<-3.4 and mid>-5.2 or mid>7.6:c=Color(RED).darkened(.12*hash_(i,j))
			if hash_(i,j*2+n)<burn:c=c.lerp(Color("2a2625"),.74)
			elif hash_(i*7,j+n)<.12:c=c.lerp(Color("7b4a30"),.4)
			face(g,q,c,out)
			face(g,q.map(func(v):return v-out*.05),Color("55574c").darkened(.12*(j%3)),-out)
			if j in [0,6] and i%2==0 and mid<5. and mid>-4.:
				g.box((q[0]+q[1]+q[2]+q[3])*.25+out*.03+Vector3(0,.35,0),Vector3(.05,.34,.34),"22292b")
		if i%2==0 or i==count-1:
			var last=null
			for j in SIDES+1:
				var p=rib(z0,j,.5 if i==0 and torn[0] else 0.)
				if gone.call(z0+.1,j%SIDES) and gone.call(z0+.1,(j+SIDES-1)%SIDES):p=null if absf(cos(j*TAU/SIDES))<.5 else p
				if p!=null and last!=null:g.rod(last,p,.05,"5c5e50",1.,4)
				last=p

static func wing(g,span,s,burnt):
	for k in 6:
		if burnt and k==5:break
		var x0=span*k/6.
		var x1=span*(k+1)/6.
		var w0=lerpf(1.9,1.15,k/6.)
		var w1=lerpf(1.9,1.15,(k+1)/6.)
		var c=Color(RED if k==4 else WHITE).darkened(.05*(k%2))
		if burnt and k>2:c=c.lerp(Color("2a2625"),.7)
		Dawn.plate(g,[Vector3(s*x0,0,w0),Vector3(s*x1,.0,w1),Vector3(s*x1,.0,-w1*.6),Vector3(s*x0,0,-w0*.6)],.36-.03*k,c)
		if (k+int(burnt))%3!=2:Dawn.plate(g,[Vector3(s*(x0+.05),-.03,-w0*.64),Vector3(s*(x1-.05),-.03,-w1*.64),Vector3(s*(x1-.05),-.14,-w1*1.1),Vector3(s*(x0+.05),-.14,-w0*1.1)],.12,c.darkened(.2))
		for i in 3:P.scab(g,Vector3(s*(x0+.4+i*.5),.24,.4*sin(i*4.+k)),.5,.16,"7b4a30" if i%2 else "3d3b3a",i+k*3.)
	motor(g,Vector3(s*3.2,.1,1.3))

static func motor(g,p):
	g.rod(p+Vector3(0,0,-1.6),p+Vector3(0,0,1.),.5,RED,1.25,12)
	g.rod(p+Vector3(0,0,1.),p+Vector3(0,0,1.35),.62,"34363a",.86,12)
	for k in 9:
		var a=k*TAU/9.
		g.solid(p+Vector3(cos(a)*.38,sin(a)*.38,1.32),Vector3(.18,.18,.2),"5c6056",.8,Vector3.ZERO,6)
	g.rod(p+Vector3(0,0,1.3),p+Vector3(0,0,1.75),.2,"8b8d84",.3,8)
	for k in 3:
		var a=k*TAU/3.+.4
		var d=Vector3(cos(a),sin(a),0)
		g.box(p+d*(.8 if k!=1 else .5)+Vector3(0,0,1.5+.2*float(k==1)),Vector3(.2,1.5 if k!=1 else .9,.07),"2c2d30",Vector3(.4*float(k==1),.3,a-PI*.5))
		if k!=1:g.box(p+d*1.42+Vector3(0,0,1.5),Vector3(.2,.2,.08),"d9a13f",Vector3(0,.3,a-PI*.5))

# It lies where it stopped: fuselage broken twice, one wing off in the red, the
# other folded against a tree, the tail far behind. One can walk through it.
static func bomber(b,p,yaw):
	var g=Geo.new()
	var k=1.32
	var put=func(q,turn,y,tilt=Vector3.ZERO):
		g.at(Vector3(q.x,y,q.y),turn)
		g.frame=g.frame*Transform3D(Basis.from_euler(tilt).scaled(Vector3.ONE*k),Vector3.ZERO)
	# Middle, open towards the camera: the tanks lie bare.
	put.call(p,yaw,-.35,Vector3(0,0,.05))
	hull(g,-2.6,4.8,func(z,j):return j in [9,10,11] or (j in [1,2,3,4] and z>-1.6 and z<3.4) or hash_(roundf(z*2.),j)<.05,[true,true],5.3,.3)
	for i in 7:g.box(Vector3(0,.32,-2.2+i*1.05),Vector3(2.3,.06,1.),"5f6156" if i%2 else "545549")
	for i in 3:
		if i==1:continue
		g.rod(Vector3(-.35,1.,-1.7+i*2.2),Vector3(-.35,1.,-.2+i*2.2),.62,"b0523a" if i else "8f8f82",1.,12)
		for z in [-1.4,-.5]:P.ring(g,Vector3(-.35,1.,z+i*2.2),.65,.05,"3d3b3a",12,Vector3.BACK)
	for s in [-1,1]:b.wall(off(p,yaw,s*2.05,1.3),yaw,Vector2(.36,4.4))
	b.wall(off(p,yaw,-.4,-1.2),yaw,Vector2(.8,1.))
	b.wall(off(p,yaw,-.4,4.6),yaw,Vector2(.8,1.))
	# Nose, turned towards the square with its glass gone.
	var c=off(p,yaw,1.4,11.6)
	var turn=yaw-.42
	put.call(c,turn,-.5,Vector3(.05,0,-.16))
	g.frame=g.frame*Transform3D(Basis.IDENTITY,Vector3(0,0,-7.2))
	hull(g,5.1,9.5,func(z,j):return j in [10,11] or hash_(roundf(z*2.),j+9)<.05,[true,false],2.4,.4)
	for v in [[-1.05,-.4],[-.36,.36],[.4,1.05]]:
		face(g,[Vector3(v[0],3.36,6.5),Vector3(v[1],3.36,6.5),Vector3(v[1]*.84,2.75,7.75),Vector3(v[0]*.84,2.75,7.75)],"2b3f47",Vector3(0,.8,1))
	b.wall(c,turn,Vector2(2.,2.9))
	# Tail, rolled on one side at the head of the furrow.
	var t=off(p,yaw,-2.2,-16.6)
	turn=yaw+.36
	put.call(t,turn,-1.4,Vector3(.07,0,.3))
	g.frame=g.frame*Transform3D(Basis.IDENTITY,Vector3(0,0,7.2))
	hull(g,-10.6,-3.8,func(z,j):return j in [9,10] or hash_(roundf(z*2.),j+4)<.05,[false,true],8.1,.2)
	Dawn.plate(g,[Vector3(0,3.6,-6.),Vector3(0,7.6,-8.8),Vector3(0,7.7,-10.4),Vector3(0,3.6,-10.3)],.34,RED)
	Dawn.plate(g,[Vector3(.02,5.4,-7.35),Vector3(.02,6.2,-7.95),Vector3(.02,6.2,-10.35),Vector3(.02,5.4,-10.35)],.38,WHITE)
	for s in [-1,1]:Dawn.plate(g,[Vector3(s*.3,3.6,-8.2),Vector3(s*4.3,3.7,-8.8),Vector3(s*4.3,3.7,-10.1),Vector3(s*.3,3.6,-10.3)],.2,WHITE if s>0 else RED)
	b.wall(off(t,turn,.4,.8),turn,Vector2(1.7,3.6))
	b.wall(off(t,turn,0,-3.6),turn,Vector2(.9,1.6))
	# Wings.
	var w=off(p,yaw,8.6,-4.4)
	put.call(w,yaw-.35,.7,Vector3(0,0,.05))
	wing(g,9.6,1.,false)
	b.wall(off(w,yaw-.35,6.3,.2),yaw-.35,Vector2(6.2,1.7))
	w=off(p,yaw,-4.2,1.2)
	put.call(w,yaw+.5,.6,Vector3(0,0,-.13))
	wing(g,9.,-1.,true)
	b.wall(off(w,yaw+.5,-5.,.2),yaw+.5,Vector2(5.,1.6))
	g.build(b.arena,Geo.Paint.AIRCRAFT)
	# The load burst over the road: red slurry, plates, and what was torn loose.
	for i in 3:
		var q=off(p,yaw,[-5.,4.6,1.][i],[7.,9.,-10.][i])
		if b.area.inside(q):lay_stain(b,q,Vector2(5.4-i*.6,3.6),"6f3a31",i)
	for i in 44:
		var q=off(p,yaw,b.rng.randf_range(-12.,12.),b.rng.randf_range(-22.,19.))
		if not b.open(q,[.6,.5],0.,.05) or b.area.road_gap(q)<.4:continue
		var e=shed(b,q,b.rng.randf()*TAU)
		match i%5:
			0,1,2:
				var s=b.rng.randf_range(.7,1.7)
				e.solid(Vector3(0,.1,0),Vector3(s,.05,s*.7),Color(WHITE if i%3 else RED).darkened(b.rng.randf()*.4),.8,Vector3(b.rng.randf_range(-.2,.2),0,b.rng.randf_range(-.2,.2)),5)
			3:
				e.rod(Vector3(-.8,.09,0),Vector3(.7,.16,.2),.05,"5c5e50",1.,4)
				e.rod(Vector3(-.4,.09,.3),Vector3(.5,.2,-.3),.04,"8b8678",1.,4)
			4:e.rod(Vector3(-.5,.16,0),Vector3(.5,.16,.1),.16,"8f8f82",1.,8)

static func lay_stain(b,p,size,tint,n):P.stain(earth(b,p,n*.7),Vector3.ZERO,size,tint,n*1.3)

# Trees it cut down on the way in, tops all pointing at the wreck.
static func scar(b):
	var a=Vector2(104,-107)
	var c=Vector2(60,-50)
	var way=a.direction_to(c)
	var yaw=-way.angle()
	for k in 40:
		var u=k/40.
		var s=(1 if k%2 else -1)*(3.2+hash_(k,3)*5.)
		var p=a.lerp(c,u)+way.orthogonal()*s
		var turn=yaw+(hash_(k,5)-.5)*.7
		var half=1.8+hash_(k,7)*1.4
		if not b.area.inside(p) or b.area.road_gap(p)<2.2 or not b.open(p,[half,.3],turn,.2):continue
		felled(b,p,turn,half,k)
		var root=p-Vector2.from_angle(-turn)*(half+1.1)
		if b.area.inside(root) and b.area.road_gap(root)>.8:b.put(["stump"],root,k)

static func felled(b,p,yaw,half,n):
	var v=n%4
	Wild.lay(b,"char log %d"%v,func(g):
		g.rod(Vector3(-1,.24,0),Vector3(1,.2,0),.24,CHAR[v%3],.62,8)
		for k in 5:
			var x=-.5+k*.3
			g.rod(Vector3(x,.24,0),Vector3(x+.18,.34+.24*(k%2),(.75-.08*k)*(1 if k%2 else -1)),.05,CHAR[1],.3,4)
		g.solid(Vector3(-1.,.24,0),Vector3(.44,.08,.44),"6b4a33",.9,Vector3(0,0,PI*.5),8),p,yaw,"shells",b.area.height(p))
	b.low(p,yaw,Vector2(half*.62,.26))

# ---- fire --------------------------------------------------------------------
static func beds(b,plan):
	var glows=[]
	var node=Fire.new()
	node.arena=b.arena
	for i in plan.SEATS.size():
		var p=vec(plan.SEATS[i])
		if not b.area.inside(p) or b.area.road_gap(p)<.6:continue
		var y=b.area.height(p)
		Wild.lay(b,"embers %d"%(i%3),func(g):
			P.stain(g,Vector3.ZERO,Vector2(3.4,2.8),"312b28",i%3)
			for k in 7:
				var a=k*2.4+i%3
				var r=.25+.16*k
				g.rod(Vector3(cos(a)*r,.08,sin(a)*r),Vector3(cos(a+1.9)*r*.9,.2,sin(a+1.9)*r*.9),.1,CHAR[k%3],.6,6)
				P.scab(g,Vector3(cos(a+.5)*r,.06,sin(a+.5)*r),.4,.3,"d9702c" if k%2 else "a5402a",k,a),p,i*1.7,"stock",y)
		b.keep(p,Vector2(1.5,1.5))
		node.seats.append(p)
		b.arena.fixtures.append(["embers",p,0.,null])
		glows.append([p.x,p.y,y+.3,3.2,"ff8a3c"])
	b.arena.add_child(node)
	return glows

# ---- the forest ----------------------------------------------------------------
# What a pine leaves: a pole, a few stubs, sometimes a broken top.
static func pole(g,h,n,coarse=false):
	g.leaf(true,Geo.tone(h,n))
	var lean=Vector3(.05*sin(n),1.,.05*cos(n*2.))
	var cut=n%4==1
	var top=h*(.55 if cut else 1.)
	g.rod(Vector3.ZERO,lean*top*.5,.26,CHAR[n%3],.74,7)
	g.rod(lean*top*.5,lean*top,.19,CHAR[(n+1)%3],.66 if cut else .2,6)
	if not coarse:
		for k in 4:g.rod(Vector3(0,.22,0),Vector3(cos(k*1.6+n)*.62,-.05,sin(k*1.6+n)*.62),.12,CHAR[2],.3,4)
	for k in (3 if coarse else 7):
		var y=top*(.36+k*(.18 if coarse else .09))
		var a=k*2.4+n
		var l=(.95-.07*k)*(.6+.5*hash_(k,n))
		var c=lean*y
		g.rod(c,c+Vector3(cos(a)*l,.05-.12*(k%2),sin(a)*l),.055,CHAR[(k+n)%3],.25,3)
	if n%3==0:
		# One side still has its bark, scorched brown.
		g.rod(lean*top*.12+Vector3(.05,0,.05),lean*top*.4+Vector3(.05,0,.05),.2,"5c4334",.8,6)
	g.leaf(false)

static func char_tree(b,p,h,solid=true,coarse=false):
	var step=clampi(roundi(h),3,8)
	var v=int(absf(p.x*3.1+p.y*1.7))%5
	var key="char %d %d %s"%[step,v,coarse]
	if not b.stamps.has(key):b.stamps[key]=Pine.stamp(func(g):pole(g,float(step),v,coarse),[])
	b.own(p)
	var y=b.area.height(p)
	var code=b.arena.timber.pick(p,float(step),b.stamps[key][0].plant)
	b.copy(b.stamps[key],b.arena.stock,p,b.rng.randf()*TAU,y,code)
	if solid:b.wall(p,0.,Vector2(.24,.24))
	b.arena.timber.grow(p,float(step),b.arena.walls.back() if solid else null,y,code)

static func forest(b,plan):
	var away=Wild.spoken(b,plan.PLOTS.map(func(v):return [vec(v),6.]))
	var share=func(p):
		var name=b.area.district(p).name
		if name=="GREEN HOLLOW":return .34
		if name=="BLACK WOOD":return .62
		if name=="LOOKOUT ROCK":return .42
		if name=="FIRE BREAK":return .30 if p.y<-122. or p.y>-88. else .04
		if name=="RED FIELD":return .22
		if name=="LAST PUMP" or name=="SAWMILL":return .12
		if name=="MAPLE COURT":return .10
		return .03
	Wild.scatter(b,4.6,share,func(p):
		if not b.open(p,[.5,.5],0.,.25):return
		if b.area.district(p).name=="GREEN HOLLOW":
			# The live trees stand low towards the camera.
			if b.rng.randf()<.45:b.put(["oak"],p,b.rng.randf()*TAU)
			elif b.rng.randf()<.7:Pine.tree(b,p,b.rng.randf_range(3.,5.))
			else:Pine.shrub(b,p)
			return
		var luck=b.rng.randf()
		if luck<.74:char_tree(b,p,b.rng.randf_range(3.4,7.4))
		elif luck<.9 and b.open(p,[2.,.4],1.,.2):felled(b,p,b.rng.randf()*TAU,2.,int(luck*100.))
		else:
			Wild.lay(b,"char stool %d"%int(luck*10.),func(g):
				g.rod(Vector3.ZERO,Vector3(.03,.6,0),.3,CHAR[0],.8,8)
				g.solid(Vector3(.03,.62,0),Vector3(.44,.1,.44),"6b4a33",.5,Vector3(.2,0,.1),7)
				for k in 4:g.rod(Vector3(0,.2,0),Vector3(cos(k*1.6)*.7,0,sin(k*1.6)*.7),.13,CHAR[2],.3,5),p,luck*9.,"stock",b.area.height(p)),away)
	# Drifts of ash, and fresh fern where the first rain fell.
	for k in 130:
		var p=Vector2(b.rng.randf_range(-165.,165.),b.rng.randf_range(-134.,60.))
		if not b.area.inside(p) or b.area.road_gap(p)<.8 or b.area.height(p)!=0. or not b.open(p,[1.2,1.],0.,.1):continue
		var v=k%5
		Wild.lay(b,"ash %d"%v,func(g):
			if v==4:
				for i in 7:g.solid(Vector3(sin(i*2.4)*.5,.16,cos(i*2.4)*.5),Vector3(.1,.36,.5),"7f9a45",.2,Vector3(.8,i*.9,0),4)
			else:
				for i in 3:P.scab(g,Vector3(sin(i*2.4+v)*.7,.012+i*.006,cos(i*2.4+v)*.5),1.5-.3*i,1.1-.2*i,ASH[(v+i)%3] if v<3 else CHAR[i],v*3+i,i*1.1),p,k*1.3,"stock",0.)

# ---- Maple Court -----------------------------------------------------------------
# One burnt lot: slab, chimney, wall stubs and whatever does not burn.
static func plot(b,p,yaw,n):
	var v=n%4
	if not b.open(p,[3.6,2.8],yaw,.0):
		b.missed.append(["plot",p])
		return
	Wild.lay(b,"plot %d"%v,func(g):
		g.box(Vector3(0,.05,0),Vector3(8.,.16,5.8),"77736b")
		P.stain(g,Vector3(-.6,.13,.2),Vector2(6.6,4.6),"3a3431",v)
		P.stain(g,Vector3(1.8,.15,-.8),Vector2(3.,2.4),"94908a",v+2)
		# Knee-high rests of the outer walls, a gap where the door was.
		for i in 18:
			var u=i/18.
			var h=.25+.7*hash_(i,v)*hash_(i*3,v+1)*2.
			var side=i%4
			var s=(i/4)/4.-.45
			var q=Vector3(s*7.6,h*.5+.1,2.8 if side==0 else -2.8) if side<2 else Vector3(3.9 if side==2 else -3.9,h*.5+.1,s*5.4)
			if side==0 and absf(q.x-.4)<1.1:continue
			g.box(q,Vector3(1.6 if side<2 else .22,h,.22 if side<2 else 1.2),Color(["8a6a55","9a948a","7f7b72"][v%3]).lerp(Color("2f2a28"),.35+.3*hash_(i,v)),Vector3(0,.04*sin(i),0))
		# Fallen rafters.
		for i in 6:g.rod(Vector3(sin(i*2.1+v)*3.2,.22,cos(i*1.7+v)*2.),Vector3(sin(i*2.1+v)*3.2+cos(i*2.)*1.7,.5+.5*(i%2),cos(i*1.7+v)*2.+sin(i*2.)*1.5),.1,CHAR[i%3],.8,5)
		# Boiler, stove, bed springs, a bath.
		g.rod(Vector3(2.9,.1,-2.),Vector3(2.9,1.5,-2.),.34,"a9a59a",1.,10)
		g.box(Vector3(1.2,.55,-2.2),Vector3(.8,.9,.7),["b7b3a6","8f8a80"][v%2],Vector3(0,.1,.04))
		for i in 4:g.rod(Vector3(-1.,.35,.6+i*.4),Vector3(.9,.35,.6+i*.4),.03,"6a4a38",1.,4)
		if v%2:
			g.solid(Vector3(2.4,.4,1.2),Vector3(.9,.5,1.7),"c5c0b2",1.1,Vector3(0,.3,0),8)
			g.solid(Vector3(2.4,.6,1.2),Vector3(.7,.2,1.4),"4a4644",1.,Vector3(0,.3,0),8),p,yaw,"shells",0.)
	# The chimney is a piece of its own: a blast can bring it down.
	var side=-1. if v<2 else 1.
	b.put(["chimney"],off(p,yaw,side*2.7,-1.2),yaw)
	b.low(off(p,yaw,0,-2.8),yaw,Vector2(3.,.2))
	b.low(off(p,yaw,-side*3.9,-.4),yaw,Vector2(.2,1.6))
	b.keep(p,Vector2(4.2,3.),yaw)
	# In front of it the burnt car, the letter box, a melted bin.
	var things=[["hulk"],["bikes"],["trough"],["scrap"]]
	var q=off(p,yaw,-2.7*side,6.1)
	if b.area.road_gap(q)>1.:b.add(things[(n/2)%4],q,yaw+PI*.5+.2*sin(n),.05)
	q=off(p,yaw,3.6*side,5.2)
	if b.area.road_gap(q)>.4 and b.open(q,[.4,.4],0.,.1):
		Wild.lay(b,"bin %d"%(n%2),func(g):
			g.solid(Vector3(0,.26,0),Vector3(.8,.5,.7),"3f5148" if n%2 else "4b4a55",.7,Vector3(.1,0,.2),7)
			g.solid(Vector3(.2,.05,.1),Vector3(1.4,.08,1.1),"3a4640",.7,Vector3.ZERO,9),q,yaw)
	# A sheet left for somebody who comes back.
	if n%5==2:Wild.fallen(b,off(p,yaw,1.,4.4),yaw+.6,n)

# ---- the rock --------------------------------------------------------------------
static func rock(b,plan):
	var mid=plan.ROCK[0]
	var half=plan.ROCK[1]
	# Steep faces are bare rock: outcrops of leaning slabs, never a ring.
	for k in 26:
		var a=k*2.4
		var r=lerpf(.56,.92,fposmod(k*.618,1.))
		var p=mid+Vector2(cos(a)*half.x,sin(a)*half.y)*r
		if b.area.road_gap(p)<2.4 or not b.open(p,[1.8,1.2],-a,.05):continue
		var turn=-a+PI*.5
		var s=.8+.9*hash_(k,2)
		for j in 5:
			var q=off(p,turn,(j-2)*1.15*s+.4*sin(k+j*3.),.8*sin(k*2.+j*2.3))
			var g=earth(b,q,turn+.5*sin(j*2.+k),b.area.height(q))
			var t=s*(1.25-.28*absf(j-2.))*(.8+.4*hash_(k,j))
			g.solid(Vector3(0,.05,0),Vector3(2.1*t,1.7*t,1.7*t),Color(ROCK[(k+j)%3]).darkened(.16*hash_(k,j+9)),.55+.2*hash_(j,k),Vector3(.3*sin(k+j),j*1.3,.24*cos(k*2.+j)),6)
		b.low(p,turn,Vector2(2.3*s,.9*s))
		if k%3==0:lay_stain(b,off(p,turn,0,2.),Vector2(3.4,2.2),"4a423c",k)
	# Scorched pines hold on to the slope.
	for k in 16:
		var p=mid+Vector2(cos(k*2.4+.7)*half.x,sin(k*2.4+.7)*half.y)*(.5+.42*fposmod(k*.38,1.))
		if b.area.road_gap(p)>1. and b.open(p,[.5,.5],0.,.2):char_tree(b,p,3.+3.*hash_(k,8))
	# Rough steps in the path.
	var l=plan.lane("Rock Path")[0]
	for k in int(l.hi/1.5):
		var p=l.at(k*1.5,0.)
		var y=b.area.height(p)
		if y<.3 or y>4.4:continue
		var g=earth(b,p,-l.dir(k*1.5).angle()+PI*.5,y)
		g.solid(Vector3(.1*sin(k*2.),-.03,0),Vector3(2.3,.3,.8),ROCK[k%3],.9,Vector3(0,.2*sin(k*3.),0),6)
	# Up on top: guy wires, a fire finder, someone's last watch.
	var y=b.area.height(mid)
	var q=mid+Vector2(5.4,5.)
	var g=at(b,q,.4,y)
	P.sandbags(g,Vector3(-1.8,0,.8),Vector3(1.8,0,.8),3)
	b.low(q+Vector2(0,.8),.4,Vector2(1.9,.34))
	Pine.trunk(b,mid+Vector2(-9,3),.6,1.5)

# ---- the square -------------------------------------------------------------------
static func square(b):
	# Kerbs of the green in the middle, and four charred planes in iron rings.
	for v in [[-6,-10],[8,-11],[-13,7],[18,7.4]]:
		var p=vec(v)
		if b.open(p,[.9,.9],0.,.1):
			var g=at(b,p)
			P.ring(g,Vector3(0,.12,0),1.,.1,"5c5650",12)
			char_tree(b,p,4.)
	for v in [[50,-5,.0,5]]:M.parking(b,Vector2(v[0],v[1]),v[2],v[3],.4)
	M.zebra(b,Vector2(-3,20.2),.9,6.6)
	M.zebra(b,Vector2(24,14.6),0.+PI*.5,7.4)
	# The bandstand, half its roof burnt through.
	var mid=Vector2(1,-13)
	if b.open(mid,[2.6,2.6],0.,.05):
		var g=shed(b,mid)
		g.solid(Vector3(0,.2,0),Vector3(6.2,.4,6.2),"8a8478",.97,Vector3.ZERO,8)
		g.solid(Vector3(0,.43,0),Vector3(5.4,.08,5.4),"6d5940",1.,Vector3.ZERO,8)
		for k in 8:
			var a=(k+.5)*TAU/8.
			var c=(k+1.5)*TAU/8.
			var q=Vector3(cos(a)*2.6,.4,sin(a)*2.6)
			var o=Vector3(cos(c)*2.6,.4,sin(c)*2.6)
			var burnt=k in [5,6,7]
			g.rod(q,q+Vector3(0,1.5 if k==6 else 2.5,0),.09,CHAR[0] if burnt else "8d9a90",1.,6)
			if k!=1:for y in [.45,.9]:g.rod(q+Vector3(0,y,0),o+Vector3(0,y,0),.05,CHAR[1] if burnt else "8d9a90",1.,4)
			var top=Vector3(0,4.3,0)
			if burnt:g.rod(q+Vector3(0,2.5,0),top,.06,CHAR[0],1.,4)
			else:face(g,[q*1.16+Vector3(0,2.36,0),o*1.16+Vector3(0,2.36,0),top],Color("6f4a3c").darkened(.06*(k%2)),Vector3(cos((a+c)*.5),1.,sin((a+c)*.5)))
			if k!=1:b.low(mid+Vector2(cos((a+c)*.5),sin((a+c)*.5))*2.6,-(a+c)*.5+PI*.5,Vector2(1.,.16))
		g.solid(Vector3(0,4.4,0),Vector3(.3,.5,.3),"3a3633",.3,Vector3.ZERO,6)
		b.keep(mid,Vector2(3.2,3.2))
	# Lists of the missing on boards by the flag.
	for v in [[-15,-7,.5],[-16.4,-2.6,1.2]]:
		var p=vec(v)
		if not b.open(p,[1.3,.3],v[2],.1):continue
		var g=at(b,p,v[2])
		for s in [-1,1]:g.rod(Vector3(s*1.1,0,0),Vector3(s*1.1,1.9,0),.07,P.WOOD,1.,5)
		g.box(Vector3(0,1.3,0),Vector3(2.4,1.1,.07),"6d5a42")
		for k in 14:g.box(Vector3(-.95+(k%7)*.32,1.1+(k/7)*.42,.05),Vector3(.24,.32,.02),["d2cbb5","b9b096","c7b48c"][k%3],Vector3(0,0,.1*sin(k*3.)))
		b.low(p,v[2],Vector2(1.2,.2))

# ---- pumps ---------------------------------------------------------------------------
# The tanker was filling when the fire came. A pit, a roof on its knees, one
# island of pumps that still stands.
static func pumps(b):
	var hole=Vector2(147,-20)
	for k in 30:
		var a=k*TAU/30.
		var r=5.5+.7*sin(k*2.7)
		var p=hole+Vector2.from_angle(a)*r
		var g=earth(b,p,-a+PI*.5,b.area.height(p))
		g.solid(Vector3(0,.12,0),Vector3(1.6,.4+.3*hash_(k,1),1.3),["77736b","5d5852","4c443d"][k%3],.7,Vector3(-.35,.4*sin(k),.1),6)
		if k%4==0:
			g.rod(Vector3(-.3,.1,0),Vector3(-.5,.9,-.5),.03,P.RUST,1.,4)
			g.rod(Vector3(.2,.1,0),Vector3(.4,.7,-.6),.03,P.RUST,1.,4)
	for k in 3:lay_stain(b,hole+Vector2.from_angle(k*2.1)*8.,Vector2(4.6,3.4),"37312e",k)
	# Tanker, split along its back, blown off the pit.
	var p=Vector2(152.6,-28.6)
	var yaw=1.05
	if b.open(p,[1.4,4.],yaw,.0):
		var g=at(b,p,yaw)
		for k in 12:
			if k in [2,3]:continue
			var a=k*TAU/12.
			var c=(k+1)*TAU/12.
			for j in 3:
				var z0=-3.8+j*2.5
				var bend=.2*sin(k*2.+j)
				face(g,[Vector3(cos(a)*1.2,1.7+sin(a)*1.1,z0),Vector3(cos(c)*1.2,1.7+sin(c)*1.1,z0),Vector3(cos(c)*(1.2+bend),1.7+sin(c)*1.1,z0+2.46),Vector3(cos(a)*(1.2+bend),1.7+sin(a)*1.1,z0+2.46)],Color("5a4a40").lerp(Color("8a857a"),.4*hash_(k,j)),Vector3(cos((a+c)*.5),sin((a+c)*.5),0))
		g.box(Vector3(0,.55,0),Vector3(1.1,.24,7.6),"322d2b")
		for s in [-1,1]:
			for z in [-3.,-1.9,2.8]:g.solid(Vector3(s*.95,.42,z),Vector3(.8,.24,.8),"26232a",1.,Vector3(0,0,PI*.5),10)
		b.wall(p,yaw,Vector2(1.35,3.9))
	# Canopy: two legs gave way, it leans on the island.
	p=Vector2(130,-17)
	yaw=.12
	var g=shed(b,p,yaw)
	var old=P.turn(g,Vector3(0,2.,0),Vector3(0,0,-.34))
	g.box(Vector3(0,0,0),Vector3(9.,.34,5.6),"b7b1a0")
	for s in [-1,1]:
		g.box(Vector3(0,.02,s*2.84),Vector3(9.1,.62,.12),"8f3d2c")
		g.box(Vector3(s*4.54,.02,0),Vector3(.12,.62,5.7),"8f3d2c")
	for k in 7:P.scab(g,Vector3(sin(k*2.4)*3.6,.19,cos(k*1.9)*2.),1.,.7,"4a4340",k,k)
	g.frame=old
	var m=at(b,p,yaw)
	for z in [-1.7,1.7]:m.rod(Vector3(-3.6,0,z),Vector3(-3.6,3.1,z),.16,"8b8d84",1.,8)
	for z in [-1.7,1.7]:m.rod(Vector3(3.2,.1,z),Vector3(1.6,.9,z),.16,"6f6a62",1.,8)
	m.box(Vector3(-3.4,.12,0),Vector3(1.4,.24,4.4),"9a968b")
	for z in [-.9,.9]:
		m.box(Vector3(-3.4,.95,z),Vector3(.6,1.5,.8),"8f3d2c" if z>0 else "b7b1a0")
		m.box(Vector3(-3.4,1.4,z+.42),Vector3(.44,.36,.04),"20282b")
	b.wall(off(p,yaw,-3.4,0),yaw,Vector2(.7,2.2))
	b.wall(off(p,yaw,3.2,0),yaw,Vector2(1.5,2.9))
	b.keep(p,Vector2(4.8,3.2),yaw)
	# Price board, black from the heat.
	Pine.price(b,Vector2(114,-9.4),.2)

# ---- fire break -------------------------------------------------------------------------
static func line(b):
	for v in [[87,-103.4,.5],[-22,-104.4,-.3],[128,-60,1.9]]:dozer(b,Vector2(v[0],v[1]),v[2])
	# Berms pushed aside by the blades, on both sides of the cut.
	for k in 34:
		var x=-28.+k*4.6
		if k%7==3:continue
		for s in [-1,1]:
			var near=b.area.near_road(Vector2(x,-114),2.9)
			var p=near.p+near.dir.orthogonal()*s*(near.half+3.4+hash_(k,s))
			if near.gap>12. or not b.area.inside(p) or b.area.road_gap(p)<1.8 or not b.open(p,[1.8,.9],-near.dir.angle(),.1):continue
			Wild.lay(b,"berm %d"%(k%3),func(g):
				g.solid(Vector3(0,.3,0),Vector3(4.2,.9,1.9),"5a5046",.45,Vector3(0,.1,0),8)
				g.solid(Vector3(.8,.5,.2),Vector3(1.9,.7,1.2),"665b4e",.4,Vector3(.1,1.,0),7)
				g.rod(Vector3(-1.6,.5,.3),Vector3(1.,.9,-.4),.12,CHAR[k%3],.6,6)
				g.rod(Vector3(.6,.4,.6),Vector3(1.7,1.2,.8),.07,CHAR[0],.4,5),p,-near.dir.angle(),"stock",0.)
			b.low(p,-near.dir.angle(),Vector2(1.8,.7))
	# Hoses from the tanks into the wood, brass at the end.
	for v in [[Vector2(58,-93),Vector2(74,-118),.8],[Vector2(41,-91),Vector2(24,-119),-.8],[Vector2(46,-91),Vector2(52,-120),.4]]:
		var last=v[0]
		for k in 16:
			var u=(k+1)/16.
			var p=v[0].lerp(v[1],u)+v[0].direction_to(v[1]).orthogonal()*sin(u*7.)*2.2*v[2]
			var mid=(last+p)*.5
			var g=at(b,mid,0.)
			var d=(p-last)*.5
			g.rod(Vector3(-d.x,.05,-d.y),Vector3(d.x,.05,d.y),.07,"b9a06a",1.,5)
			last=p
		at(b,last).rod(Vector3.ZERO,Vector3(.1,.12,-.6),.07,"c39a37",.5,6)
	# The crew slept here in turns.
	for v in [[43,-96.6,0.],[51,-96.6,0.]]:Kit.marquee(b,Vector2(v[0],v[1]),v[2],Vector2(3.,2.),"a5603f")
	M.hatch(b,Vector2(48,-90),0.,Vector2(2.6,2.))

static func dozer(b,p,yaw):
	if not b.open(p,[1.7,2.6],yaw,.05):
		b.missed.append(["dozer",p])
		return
	var g=at(b,p,yaw)
	for s in [-1,1]:
		g.box(Vector3(s*1.05,.5,-.1),Vector3(.55,.78,3.5),"2c2b2b")
		for z in [-1.8,1.6]:g.solid(Vector3(s*1.05,.5,z),Vector3(.86,.55,.86),"2c2b2b",1.,Vector3(0,0,PI*.5),10)
		for k in 5:g.solid(Vector3(s*1.33,.34,-1.4+k*.7),Vector3(.4,.06,.4),"5c5850",1.,Vector3(0,0,PI*.5),8)
		for k in 9:g.box(Vector3(s*1.05,.92,-1.8+k*.42),Vector3(.62,.06,.1),"4b4843")
		g.rod(Vector3(s*1.3,.55,.8),Vector3(s*1.3,.5,2.5),.12,DUTY,1.,6)
	g.box(Vector3(0,1.25,.8),Vector3(1.3,1.,1.9),DUTY)
	g.box(Vector3(0,1.3,1.78),Vector3(1.1,.8,.06),"35373b")
	g.box(Vector3(0,1.05,-.9),Vector3(1.5,.7,1.6),Color(DUTY).darkened(.15))
	for v in [[-.7,-.2],[.7,-.2],[-.7,-1.6],[.7,-1.6]]:g.rod(Vector3(v[0],1.3,v[1]),Vector3(v[0],2.8,v[1]),.06,"35373b",1.,5)
	g.box(Vector3(0,2.84,-.9),Vector3(1.8,.12,1.8),DUTY)
	g.box(Vector3(0,1.5,-1.2),Vector3(.7,.2,.6),"3a3230")
	g.rod(Vector3(.4,1.7,1.2),Vector3(.4,2.6,1.2),.07,"3d3b3a",1.,6)
	# Blade, worn bright along its edge.
	for k in 3:g.box(Vector3(0,.35+k*.36,2.62-.12*absf(k-1.)),Vector3(3.5,.38,.1),Color(DUTY).darkened(.1*k),Vector3(.3*(k-1),0,0))
	g.box(Vector3(0,.12,2.74),Vector3(3.5,.12,.08),"a9aaa2")
	for k in 6:P.scab(g,Vector3(sin(k*2.4)*.6,1.77,.8+cos(k*2.)*.6),.4,.2,"6a4a30",k,k)
	b.wall(p,yaw,Vector2(1.45,2.1))
	b.low(off(p,yaw,0,2.6),yaw,Vector2(1.75,.3))

# ---- shelter --------------------------------------------------------------------------------
static func shelter(b):
	# The buses that came for them, still lined up in the loop.
	for v in [[99,54.2,86,"bus",1],[113,53.6,92,"bus",3],[134.4,29,170,"minibus",1]]:Kit.vehicle(b,v,"b98a30")
	for v in [[108,35.6,0.],[121.6,38.6,.02]]:Kit.marquee(b,Vector2(v[0],v[1]),v[2],Vector2(3.4,2.),"b7b1a0",true)
	# Playground beside the field, soot up to where a child reaches.
	var p=Vector2(91,52)
	M.words(b,Vector2(112,47.9),0.,"SHELTER",M.PAINT,1.5)
	for k in 5:
		var q=Vector2(98+k*2.2,33.4+.3*sin(k*2.))
		if b.open(q,[.5,1.],0.,.05):Kit.cot(b,q,.1*sin(k*3.),hash_(k,4))
	# White sheets in a row at the far end of the field.
	for k in 9:
		var q=Vector2(118.4+k%5*1.9,54.6+k/5*2.9)
		if b.open(q,[.5,1.],0.,.05):Wild.fallen(b,q,.04*sin(k),k)
	if b.open(p,[1.6,1.6],0.,.1):
		var g=at(b,p)
		for s in [-1,1]:
			for z in [-.9,.9]:g.rod(Vector3(s*1.7,0,z),Vector3(s*1.7,2.3,0),.06,"8f3d2c",1.,5)
			g.rod(Vector3(s*.7,2.3,0),Vector3(s*.7+.1,.55,.2),.02,"5c5850",1.,3)
			g.box(Vector3(s*.7+.1,.52,.2),Vector3(.5,.05,.24),"35373b")
		g.rod(Vector3(-1.7,2.3,0),Vector3(1.7,2.3,0),.06,"8f3d2c",1.,5)

# ---- sawmill ---------------------------------------------------------------------------------
static func mill(b):
	# Conveyor from the hall to the burner, broken in the middle.
	var a=Vector2(84.8,88)
	var c=Vector2(108.6,90)
	var yaw=-(c-a).angle()
	var n=9
	for k in n:
		if k==5:continue
		var u=(k+.5)/n
		var p=a.lerp(c,u)
		var y=1.2+u*3.
		if k==4:y-=.5
		var g=at(b,p,yaw,y)
		var w=a.distance_to(c)/n
		for s in [-1,1]:P.truss(g,Vector3(-w*.5,0,s*.6),Vector3(w*.5,.33,s*.6),.5,2,"8a7a45",.05)
		g.box(Vector3(0,.32,0),Vector3(w,.08,1.),"3b3633",Vector3(0,0,atan2(.33,w)))
		if k%2==0:
			for s in [-1,1]:g.rod(Vector3(0,0,s*.6),Vector3(0,-y,s*.95),.09,"6f6a5a",1.,6)
			b.low(p,yaw,Vector2(.25,1.))
	# Saw line inside: carriage, blade, half a trunk.
	var p=Vector2(74,88.6)
	if b.open(p,[3.4,.9],0.,.0):
		var g=at(b,p)
		for s in [-1,1]:g.box(Vector3(0,.2,s*.6),Vector3(7.4,.18,.14),"5c5850")
		g.solid(Vector3(.4,1.1,.0),Vector3(1.9,.05,1.9),"a9aaa2",1.,Vector3(PI*.5,0,0),24)
		g.box(Vector3(.4,.5,-.5),Vector3(1.1,1.,.6),"5d7a5a")
		g.rod(Vector3(-3.4,.7,.35),Vector3(.0,.7,.35),.42,"6d5138",.95,9)
		g.rod(Vector3(.9,.55,.7),Vector3(3.4,.5,.9),.3,"c09a66",.95,8)
		b.low(p,0.,Vector2(3.4,.8))
	# Racks of sawn boards, one row burnt to ribs.
	for k in 8:
		var q=Vector2(60.5+(k%4)*5.4,110.2+(k/4)*4.4)
		if not b.open(q,[2.,.8],0.,.1) or b.area.road_gap(q)<.6:continue
		var burnt=k%3==1
		Wild.lay(b,"rack %s"%burnt,func(g):
			for j in 5:
				if burnt and j>2:continue
				for i in 3:g.box(Vector3((i-1)*.02,.24+j*.34,(i-1)*.46),Vector3(3.8,.2,.42),CHAR[i] if burnt else ["b89562","a98554","c3a26e"][(i+j)%3])
				for x in [-1.4,0.,1.4]:g.box(Vector3(x,.1+j*.34,0),Vector3(.1,.1,1.4),"6d5940"),q,.03*sin(k),"shells")
		b.wall(q,0.,Vector2(1.9,.72))

# ---- the green hollow ---------------------------------------------------------------------------
static func hollow(b):
	Wild.walk(b,Vector2(-43.3,96.4),Vector2(-43.3,113.8),3.2)
	# Buckets of the helicopters and a pump on the jetty.
	var g=at(b,Vector2(-42.6,111))
	g.solid(Vector3(0,.45,0),Vector3(1.1,.9,1.1),"b0523a",1.15,Vector3(0,0,.08),12)
	g.solid(Vector3(0,.86,0),Vector3(.9,.06,.9),"4d6a70",1.,Vector3.ZERO,12)
	b.low(Vector2(-42.6,111),0.,Vector2(.55,.55))
	# Water lilies and reeds along the bank.
	for k in 40:
		var a=k/40.
		var p=Vector2(-68.+54.*a,101.+3.*sin(k*1.7)+8.*absf(a-.5))
		if b.area.inside(p) or b.area.road_gap(p)<1.:continue
		b.put(["reeds",[1.6,.8]],p,k)
	# Hives of the farm: life goes on here.
	for k in 5:
		var p=Vector2(4.+k*1.7,79.+.4*sin(k*2.))
		if b.open(p,[.5,.5],0.,.1):
			Wild.lay(b,"hive box %d"%(k%2),func(h):
				for j in 3:h.box(Vector3(0,.35+j*.3,0),Vector3(.62,.28,.62),["c9c0a0","7f9a8a","b98a3c"][(j+k)%3])
				h.box(Vector3(0,1.24,0),Vector3(.74,.08,.74),"7b8078"),p,.1*sin(k))
			b.low(p,0.,Vector2(.32,.32))

# Beyond the fence: poles without a crown, and green only round the lake.
static func edge(b):
	var land=b.area.shapes[0]
	Wild.belt(b,6,3.8,func(p,free_,_out,row):
		if b.wet(p) or b.rng.randf()<.1:return
		var h=Wild.ceiling(b,p,free_,b.rng.randf_range(4.,8.))
		if p.y>50. and p.x<30.:
			if h>2.:Pine.tree(b,p,minf(h,6.4),row>2)
			else:Pine.shrub(b,p)
		elif h<2.6:
			if b.rng.randf()<.5:felled(b,p,b.rng.randf()*TAU,1.6,int(h*9.))
		else:char_tree(b,p,h,row<1 and b.area.edge_gap(p)<3.,row>0))
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var n=maxi(1,int(a.distance_to(c)/4.))
		var out=a.direction_to(c).orthogonal()
		if b.area.inside((a+c)*.5+out*2.):out=-out
		if b.wet((a+c)*.5+out*2.5):continue
		for k in n:
			var p=a.lerp(c,(k+b.rng.randf())/n)+out*b.rng.randf_range(.4,1.2)
			if Pine.tarred(b,p) or b.area.inside(p):continue
			if k%2:P.rock(earth(b,p),Vector3.ZERO,Vector3(1.6,1.,1.3)*b.rng.randf_range(.7,1.3),ROCK[k%3],k)
			else:felled(b,p,-a.direction_to(c).angle()+b.rng.randf_range(-.3,.3),1.8,k)
