extends RefCounted
# Set pieces of the Blacksite: the fallen roof of the laboratory and what stands
# in it, the pens, the sled range, the dishes, the cold store and the
# glasshouses. `b` is the builder in area_build.gd. Local x runs to the right
# and z towards the camera when the yaw is 0, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Base=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const R=preload("res://old/area_reactor_parts.gd")
const M=preload("res://old/area_modern.gd")
const Kit=preload("res://old/area_fort_kit.gd")
const Wild=preload("res://old/area_wild_parts.gd")
const Dawn=preload("res://old/area_dawn_parts.gd")
const Geo=preload("res://old/geometry.gd")
const Garage=preload("res://old/garage.gd")
const CONC=["8f8e84","86857b","98968b"]
const LAB=["9fb0ab","93a5a1","abb8b1"]      # panels of the level below
const PALE="b9bdb4"
const DARK="34393d"
const TEAL="5fb9ad"
const SKIN=["6a2f36","7d4a42","552830","835046"]
const PUS="b7bd4a"
const DUTY="b89030"

static func at(b,p,yaw=0.,y=0.):return Base.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Pine.earth(b,p,yaw,y)
static func shed(b,p,yaw=0.,y=0.):return R.shed(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func face(g,pts,tint,out):Garage.face(g,pts,tint,out)
static func hash_(a,c):return fposmod(sin(a*12.9898+c*78.233)*43758.5453,1.)
static func vec(v):return Vector2(v[0],v[1])

static func furnish(b,plan):
	Pine.plant(b)
	# This region once stood in for the airfield, whose strip the ground still paints.
	b.arena.ground_material.set_shader_parameter("runway",false)
	b.arena.ground_material.set_shader_parameter("fort",false)
	var glows=[]
	shaft(b,plan)
	rooms(b,plan,glows)
	mother(b,plan,Vector2(15,-62),glows)
	for v in plan.HALLS:
		if v.size()>5:M.block(b,vec(v),deg_to_rad(v[2]),Vector2(v[3],v[4]),v[6].size(),v[5],Kit.fitter(v[6]))
		else:Base.hall(b,vec(v),deg_to_rad(v[2]),Vector2(v[3],v[4]))
		# No tree or bin may end up on the floors.
		b.keep(vec(v),Vector2(v[3],v[4]))
	court(b)
	pens(b)
	sled(b)
	for v in plan.DISHES:ear(b,Vector2(v[0],v[1]),v[2],v[3],v[3]<1.)
	cold(b,glows)
	for i in plan.GLASS.size():
		var v=plan.GLASS[i]
		house(b,Vector2(v[0],v[1]),Vector2(v[2],v[3]),v[4],i)
	# What got out under the glass shines by itself, and so does the hole in the yard.
	for v in [[121,52,5.,"a24ad8"],[98,69,4.,"7fd84a"],[98,45,3.4,"a24ad8"],[-12,3,4.,"d8503a"]]:glows.append([v[0],v[1],.8,v[2],v[3]])
	gate(b)
	village(b)
	for v in [[-150,34,.6],[150,-40,-.6],[-44,-116,.2],[62,106,.4],[-60,-6,0.]]:watch(b,Vector2(v[0],v[1]),v[2])
	Kit.plots(b,func(p):
		if p.x<-50. and p.y>14.:return ["8a867c","pale"]
		return ["7f7f76",""] if p.y<20. or p.x<40. else null)
	for v in plan.SHUT:R.gate(b,vec(v))
	for v in plan.DRUMS:Pine.drum(b,vec(v))
	Pine.markers(b)
	Dawn.lamps(b,[],glows)

# ---- the breach ----------------------------------------------------------------
# Along the lip: the yard's own concrete broken off, clay, then the wall of a
# corridor nobody was meant to see from above.
static func shaft(b,plan):
	var lip=plan.lip
	for i in lip.size():
		var a=lip[i]
		var c=lip[(i+1)%lip.size()]
		var way=a.direction_to(c)
		var into=way.orthogonal()
		if not Geometry2D.is_point_in_polygon((a+c)*.5+into,lip):into=-into
		var yaw=atan2(into.x,into.y)
		var n=maxi(1,roundi(a.distance_to(c)/2.7))
		var w=a.distance_to(c)/n
		for k in n:
			var p=a+way*(k+.5)*w
			var h=hash_(p.x,p.y)
			var g=earth(b,p,yaw)
			if plan.slab(p+into,.9)>=0.:continue
			# Slabs of the yard hang over the edge.
			g.box(Vector3(.1*sin(k*3.),-.02,.2+.5*h),Vector3(w*(.8+.3*h),.26,1.7),CONC[(i+k)%3],Vector3(.05+.1*h,.12*sin(k*5.+i),0))
			if h>.55:g.box(Vector3(w*.2,-.25,1.5),Vector3(w*.5,.22,1.),CONC[(k+1)%3],Vector3(.55,.4*sin(k*2.),.1))
			for j in 3:g.rod(Vector3((j-1)*w*.28,-.1,1.),Vector3((j-1)*w*.28+.1*sin(j+k),-.3-.3*hash_(k,j),1.7+.3*hash_(j,i)),.022,P.RUST,1.,4)
			g.box(Vector3(0,-.75,.95),Vector3(w+.1,1.2,.5),Color("6a5340").darkened(.12*h),Vector3(-.1,0,0))
			for j in 2:g.solid(Vector3((j-.5)*w*.5,-.95,1.25),Vector3(.7,.5,.5),"5b4a3b",.6,Vector3(.2,k+j,.1),6)
			# The corridor: panels with a kick strip, doors, a pipe run.
			var s=shed(b,p,yaw)
			s.box(Vector3(0,-2.2,1.),Vector3(w+.06,2.1,.3),LAB[(i+k)%3])
			s.box(Vector3(0,-3.02,1.17),Vector3(w+.02,.3,.06),"4f6a68")
			s.box(Vector3(0,-1.22,1.1),Vector3(w+.1,.2,.5),"c2c0b2")
			if h<.34:
				s.box(Vector3(0,-2.35,1.17),Vector3(1.3,1.7,.05),"1f2626")
				for q in [-.72,.72]:s.box(Vector3(q,-2.3,1.19),Vector3(.12,1.8,.1),DUTY)
				if h<.18:s.box(Vector3(.5,-2.35,1.4),Vector3(.08,1.6,1.),"7f8f8c",Vector3(0,.5,0))
			elif h<.6:
				s.box(Vector3(0,-2.1,1.17),Vector3(1.5,.7,.05),"2b3f42")
				s.box(Vector3(.3,-2.1,1.2),Vector3(.5,.6,.03),"6fa3a2",Vector3(0,0,.1))
			else:
				var m=at(b,p,yaw)
				for y in [-1.55,-1.75]:m.rod(Vector3(-w*.5,y,1.24),Vector3(w*.5,y,1.24),.07,"7d8f55" if y<-1.6 else "8a5a3a",1.,6)
			if h>.8:P.stain(g,Vector3(0,-3.16,2.2),Vector2(2.,1.2),"3f2b2a",k)
			b.low(p+into*.6,yaw,Vector2(w*.5+.05,.55))
	# Three slabs of the roof came down in one piece: the ways in.
	for r in plan.RAMPS:
		var d=r[1].normalized()
		var yaw=atan2(d.x,d.y)
		var l=r[3]
		var lean=atan2(plan.DEEP,l)
		var g=earth(b,r[0],yaw)
		for j in 3:
			var t=(j+.5)/3.
			g.box(Vector3(.05*sin(j*3.),-plan.DEEP*t-.09,l*t),Vector3(r[2]*2.-.1*j,.24,l/3./cos(lean)-.05),CONC[j],Vector3(lean,.02*sin(j*2.),.01*sin(j*4.)))
			for s in [-1,1]:
				g.box(Vector3(s*(r[2]+.25),-plan.DEEP*t-.9,l*t),Vector3(.5,1.9,l/3.),"6a5340")
				g.rod(Vector3(s*r[2],-plan.DEEP*t,l*t),Vector3(s*(r[2]+.7),-plan.DEEP*t-.2,l*t+.2),.022,P.RUST,1.,4)
				if j:b.low(off(r[0],yaw,s*(r[2]+.25),l*t),yaw,Vector2(.3,l/6.))
		for j in 5:g.solid(Vector3(sin(j*2.4)*r[2],-plan.DEEP+.1,l+.6+.3*cos(j*3.)),Vector3(.7,.4,.6),CONC[j%3],.6,Vector3(.1,j,.1),6)
		# Yellow line of the yard still runs down one of them.
		b.keep(r[0]+d*l*.5,Vector2(r[2],l*.5+1.6),yaw)

const WALLS=[[-8,-47,-8,-57],[-22,-59,-13.6,-58],[-9.6,-58,-8,-57],[27,-49,40,-48],[27,-49,26.4,-44],[31,-65,31,-74],[31,-65,37,-64],[4,-77,3,-70],[-1,-69,3,-70]]
static func rooms(b,plan,glows):
	for v in WALLS:
		var a=Vector2(v[0],v[1])
		var c=Vector2(v[2],v[3])
		var yaw=-(c-a).angle()
		var n=maxi(1,roundi(a.distance_to(c)/1.5))
		var w=a.distance_to(c)/n
		for k in n:
			var p=a.lerp(c,(k+.5)/n)
			var h=.5+2.*hash_(p.x,p.y)
			var g=shed(b,p,yaw,-plan.DEEP)
			g.box(Vector3(0,h*.5,0),Vector3(w+.02,h,.24),LAB[k%3])
			g.box(Vector3(0,.18,0),Vector3(w+.03,.34,.3),"4f6a68")
			if h>1.3:g.box(Vector3(0,1.1,0),Vector3(w+.02,.12,.27),DUTY)
			g.solid(Vector3(.2,h+.05,0),Vector3(w*.5,.4,.22),LAB[(k+1)%3],.2,Vector3(0,0,.1),4)
			b.wall(p,yaw,Vector2(w*.5,.14))
	# Vats in rows. Some still hold their light.
	for v in [[-18,-51,0],[-14.4,-51,1],[-18,-64.6,2],[-17,-68.4,0],[33,-44.6,1],[37,-44.4,0],[36,-68.6,2],[36,-72.4,0],[9,-79,1],[12.6,-80,2],[23,-79.6,0],[-4,-76.4,2],[24,-42.4,2]]:
		var p=vec(v)
		if not b.open(p,[1.,1.],0.,.05):continue
		vat(b,p,v[2],plan)
		if v[2]==0:glows.append([p.x,p.y,-plan.DEEP+1.4,2.4,"7fe6b8"])
	for v in [["crates",-12,-49,10],["genset",-20,-55,90],["bed",-4,-62,20],["bed",-18,-61,0],["hazmat",2,-52,0],["cooler",-4.6,-44.6,0],["bodies",8,-50,40],["bodies",26,-70,10],["papers",-10,-54,0],["scrap",36,-60,30],["pods",20,-72,0],["pods",4,-56,40],["cocoon",27,-54,0],["cocoon",-2,-73,0],["roots",10,-55,20],["roots",23,-60,70],["roots",12,-71,130],["pallets",38,-51,0],["cryo",35,-77,0],["wheelchair",-16,-54.4,60],["bodies",32,-54,90],["ribs",12,-46,20],["embers",-12,-80,0]]:
		b.add([v[0]],Vector2(v[1],v[2]),deg_to_rad(v[3]),.1)
	# Desks of the control gallery, thrown into a heap.
	for k in 5:
		var p=Vector2(-19.6+k*2.3,-45.6+.5*sin(k*2.))
		if plan.sunk(p)<1.6 or not b.open(p,[.8,.4],.2*sin(k),.05):continue
		var g=at(b,p,.3*sin(k*3.),-plan.DEEP)
		g.box(Vector3(0,.45,0),Vector3(1.8,.9,.7),"6a7674",Vector3(.0,0,.1*sin(k*2.)))
		g.box(Vector3(0,.98,-.1),Vector3(1.7,.1,.7),DARK,Vector3(.35,0,0))
		for j in 5:g.box(Vector3(-.6+j*.3,1.05,-.02),Vector3(.12,.03,.1),[TEAL,"d8452d","d8a03a"][(j+k)%3],Vector3(.35,0,0))
		b.low(p,0.,Vector2(.9,.36))

# A growth tank. 0 whole and lit, 1 empty, 2 burst from within.
static func vat(b,p,state,plan):
	Wild.lay(b,"vat %d"%state,func(g):
		g.solid(Vector3(0,.3,0),Vector3(2.1,.6,2.1),DARK,.9,Vector3.ZERO,12)
		g.solid(Vector3(0,.64,0),Vector3(1.8,.12,1.8),PALE,1.,Vector3.ZERO,12)
		if state==0:
			g.solid(Vector3(0,1.9,0),Vector3(1.4,2.4,1.4),"6fd6b0",1.,Vector3.ZERO,12)
			g.loft([[1.1,.2,.2,.62],[1.6,.5,.4,.6],[2.2,.6,.5,.56],[2.6,.34,.3,.6],[2.8,.1,.1,.62]],"4a7a68",7)
		elif state==1:
			for k in 12:
				if k%5==1:continue
				var a=k*TAU/12.
				g.box(Vector3(cos(a)*.7,1.9,sin(a)*.7),Vector3(.03,2.4,.34),"54787a" if k%2 else "47696b",Vector3(0,-a,0))
		else:
			for k in 12:
				var a=k*TAU/12.
				var h=.3+.9*hash_(k,3)
				g.solid(Vector3(cos(a)*.7,.7+h*.5,sin(a)*.7),Vector3(.36,h,.04),"6fa3a2",.15,Vector3(0,-a+PI*.5,0),4)
			g.solid(Vector3(.3,.72,.3),Vector3(1.2,.14,1.),"6a2c34",.7,Vector3.ZERO,8)
			for k in 4:g.rod(Vector3(0,.7,0),Vector3(cos(k*1.4)*1.6,.05,sin(k*1.4)*1.5),.11,SKIN[k],.3,5)
		if state!=2:
			g.solid(Vector3(0,3.2,0),Vector3(1.8,.26,1.8),PALE,.9,Vector3.ZERO,12)
			g.solid(Vector3(0,3.42,0),Vector3(1.1,.24,1.1),DARK,.7,Vector3.ZERO,10)
		for k in 4:
			var a=k*PI*.5+.4
			g.rod(Vector3(cos(a)*.84,.6,sin(a)*.84),Vector3(cos(a)*.84,3.2 if state!=2 else 1.3+.8*hash_(k,1),sin(a)*.84),.06,"7b8078",1.,5)
		P.tube(g,[Vector3(0,.4,-1.),Vector3(0,.4,-1.5),Vector3(.5,.1,-1.7)],.09,"3a3f3a",5),p,hash_(p.x,p.y)*3.,"hard",-plan.DEEP)
	b.wall(p,0.,Vector2(.9,.9))

# What got out. A trunk of flesh as tall as the lamp posts, with limbs that arch
# over the lip and take root outside.
static func mother(b,plan,mid,glows):
	var g=Geo.new()
	var low=-plan.DEEP
	g.at(Vector3(mid.x,low,mid.y))
	g.loft([[0,8.6,7.6,0],[.5,6.8,6.2,0],[1.6,4.9,4.5,.1],[3.,3.6,3.4,.2,.1],[4.6,3.3,3.,.1,.3],[6.2,4.4,4.,-.1,.4],[7.8,5.,4.4,-.2,.3],[9.2,3.9,3.4,-.2,.1],[10.2,1.9,1.7,-.1,0.],[10.7,.4,.4,0,0]],SKIN[0],15)
	# Ribs of muscle up the trunk.
	for k in 11:
		var a=k*TAU/11.
		var last=Vector3(cos(a)*4.2,.1,sin(a)*3.8)
		for j in 7:
			var y=.9+j*1.35
			var r=[2.7,2.0,1.75,2.1,2.6,2.35,1.4][j]*1.02
			var t=a+.12*j
			var next=Vector3(cos(t)*r+.3*float(j>2),y+.5,sin(t)*r*.93)
			g.rod(last,next,.34-.03*j,SKIN[(k+j)%4],.9,6)
			last=next
	# Blisters, some split and shining.
	for k in 26:
		var a=k*2.4
		var y=6.2+3.*hash_(k,2) if k<17 else 1.2+2.*hash_(k,5)
		var r=(2.35 if y<8.6 else 1.7) if k<17 else 2.7
		var s=.6+.8*hash_(k,7)
		g.solid(Vector3(cos(a)*r+.3,y,sin(a)*r*.92),Vector3(s,s*.9,s),PUS if k%3==0 else SKIN[k%4],.5,Vector3(.2,a,.3),8)
	# The mouth of the crown, open to the sky, with teeth of glass and bone.
	for k in 12:
		var a=k*TAU/12.
		g.rod(Vector3(cos(a)*1.3,9.7,sin(a)*1.2),Vector3(cos(a)*2.1,11.2+.7*hash_(k,1),sin(a)*1.9),.2,P.BONE,.12,5)
	var limbs=[[-32.,-64.,4.6,2.6],[-9.,-34.6,6.6,-2.],[20.5,-32.2,3.2,2.4],[52.4,-72.,5.4,-3.2],[31.,-90.4,6.8,2.2],[-3.,-88.4,3.,-2.4],[-1,-60,2.4,1.],[27,-67,2.2,-1.2],[8,-73,2.,1.],[21,-51,2.2,1.4]]
	for i in limbs.size():
		var v=limbs[i]
		var to=Vector2(v[0],v[1])-mid
		var away=plan.sunk(vec(v))<0.
		var end=Vector3(to.x,(-low if away else 0.)-.1,to.y)
		var from=Vector3(to.normalized().x*1.6,[4.8,7.,3.4,5.8,7.4,3.2][i] if away else 1.6,to.normalized().y*1.5)
		var last=from
		var n=20 if away else 7
		var side=Vector3(to.y,0,-to.x).normalized()
		for k in n:
			var u=(k+1.)/n
			var next=from.lerp(end,u)+Vector3(0,sin(u*PI)*v[2]*.5+.35*sin(u*17.+i)*u*(1.-u)*3.,0)+side*(sin(u*6.6+i)*v[3]*sin(u*PI)*.8)
			var r=lerpf(.86,.24,pow(u,.8)) if away else lerpf(.55,.18,u)
			# Dark and wet at the root, leathery where the sun gets at it.
			var c=Color("4f2228").lerp(Color("85584a"),u).darkened(.08*sin(k*2.1+i))
			g.rod(last,next,r,c,.96,8)
			if k%4==1:g.solid(next+Vector3(0,r*.55,0)+side*r*.4*sin(k),Vector3(r*1.5,r*1.1,r*1.4),PUS if (i+k)%7==0 else c.darkened(.12),.4,Vector3(.2,k,.1),7)
			if away and k>2 and k<n-3 and k%3==0:g.rod(next,next-Vector3(.1*sin(k),.9+1.2*hash_(k,i),.1),.05,"5a2a2c",.2,4)
			last=next
		# Where it lands it spreads into roots.
		for k in 6:
			var a=k*1.05+i
			g.rod(end+Vector3(0,.4,0),end+Vector3(cos(a)*(1.5+hash_(k,i)),.02,sin(a)*(1.4+hash_(i,k))),.22,Color("7a4c40").darkened(.1*(k%2)),.2,6)
		if away:
			b.low(vec(v),0.,Vector2(.8,.8))
			b.keep(vec(v),Vector2(1.7,1.7))
	g.build(b.arena,Geo.Paint.MUTATION)
	b.wall(mid,0.,Vector2(3.6,2.6))
	b.wall(mid,0.,Vector2(2.6,3.4))
	b.keep(mid,Vector2(4.4,4.2))
	glows.append([mid.x,mid.y+3.,1.,9.,"d86a4a"])
	glows.append([mid.x-6.,mid.y-4.,-2.,5.,"c8d85a"])
	glows.append([mid.x+9.,mid.y+2.,-2.,5.,"c8d85a"])

# A smaller limb that came up on its own: out of a hole in the slabs, over and down.
static func grab(b,p,to,high):
	var g=Geo.new()
	g.at(Vector3(p.x,0,p.y))
	var end=Vector3(to.x-p.x,1.9,to.y-p.y)
	var last=Vector3(0,-.4,0)
	for k in 13:
		var u=(k+1.)/13.
		var next=last.lerp(end,u) if k==12 else Vector3(end.x*u,sin(u*PI)*high+1.9*u*u,end.z*u)+Vector3(-end.z,0,end.x).normalized()*sin(u*7.)*.7
		var c=Color("4f2228").lerp(Color("85584a"),u)
		g.rod(last,next,lerpf(.8,.3,u),c,.95,8)
		if k%3==1:g.solid(next+Vector3(0,.3,0),Vector3(.7,.5,.7),c.darkened(.12),.4,Vector3(.2,k,.1),7)
		last=next
	# It has hold of what it wanted.
	for k in 5:
		var a=k*1.26+.4
		var knee=end+Vector3(cos(a)*1.3,.25,sin(a)*1.5)
		g.rod(end,knee,.26,"7a4c40",.7,6)
		g.rod(knee,knee+Vector3(cos(a)*.5,-1.3,sin(a)*.5),.18,"85584a",.25,6)
	g.build(b.arena,Geo.Paint.MUTATION)
	# The slabs it lifted on its way out, lying round the hole.
	var e=earth(b,p)
	e.box(Vector3(0,.02,0),Vector3(3.4,.05,3.),"17130f",Vector3(0,.4,0))
	e=M.cast(b,p)
	for k in 9:
		var a=k*.698
		var s=1.2+.7*hash_(k,3)
		e.box(Vector3(cos(a)*(1.9+.4*hash_(k,8)),.24+.2*hash_(k,1),sin(a)*1.75),Vector3(s,.26,s*.8),["8b8b82","7b7b73","969588"][k%3],Vector3(sin(a)*.5,-a,-cos(a)*.5))
	b.low(p,0.,Vector2(1.5,1.4))
	b.keep(p,Vector2(3.,2.8))

# ---- the yard --------------------------------------------------------------------
static func court(b):
	Kit.pad(b,Vector2(-28,-6),.0,5.4,"O")
	for v in [[36,12,168,"army",1],[-41,-4,8,"apc",1],[23,-9.4,82,"army",2]]:Kit.vehicle(b,v,"5f6a66")
	Kit.vehicle(b,[-4.,10.4,100,"army",2],"5f6a66")
	grab(b,Vector2(-12.6,2.6),Vector2(-4.4,10.2),4.8)
	# Lanes for lorries that came by night, and the numbers of the bays.
	for k in 5:
		Kit.paint(b,Vector2(28+k*4.4,-12),Vector2(28+k*4.4,-3),.16,Kit.YELLOW)
		if k<4:M.words(b,Vector2(30.2+k*4.4,-10.6),0.,str(k+1),Kit.YELLOW,1.3)
	Kit.paint(b,Vector2(-14,-13),Vector2(-14,20),.2,Kit.RED,1.6)
	M.hatch(b,Vector2(6,-12.4),0.,Vector2(5.,1.5),Kit.YELLOW)
	Kit.stains(b,Vector2(20,2),0.,4)
	Kit.stains(b,Vector2(-10,8),0.,3)
	# Freight lift: a steel mouth in the ground, its doors bent up from below.
	var p=Vector2(-26,14.4)
	if b.open(p,[4.2,2.8],0.,.0):
		var g=at(b,p)
		for s in [-1,1]:
			g.box(Vector3(0,.2,s*2.7),Vector3(8.8,.4,.5),"8a8a80")
			g.box(Vector3(s*4.2,.2,0),Vector3(.5,.4,5.2),"8a8a80")
			for k in 7:g.box(Vector3(-3.6+k*1.2,.42,s*2.7),Vector3(.5,.03,.5),DUTY,Vector3(0,.5,0))
		g.box(Vector3(0,.04,0),Vector3(7.9,.05,4.9),"17191a")
		g.box(Vector3(-2.6,1.,.1),Vector3(3.6,.18,4.6),"6f7a78",Vector3(.0,0,.62))
		g.box(Vector3(2.7,.7,-.1),Vector3(3.5,.18,4.6),"7b8583",Vector3(.1,.06,-.42))
		for k in 4:g.box(Vector3(-2.6,1.12,-1.7+k*1.15),Vector3(3.6,.12,.14),"4d5654",Vector3(0,0,.62))
		for k in 5:g.rod(Vector3(-.6+k*.4,-.1,.4*sin(k*3.)),Vector3(sin(k*2.)*2.8,.5+.2*k,2.8+.4*k),.16,SKIN[k%4],.4,6)
		b.low(p,0.,Vector2(4.3,2.8))
	# Signal mast of the base with its dead sirens.
	p=Vector2(12,-13)
	if b.open(p,[.5,.5],0.,.1):
		var g=at(b,p)
		g.rod(Vector3.ZERO,Vector3(0,7.,0),.14,"6f7672",.6,6)
		for k in 4:g.solid(Vector3(cos(k*PI*.5)*.5,6.4,sin(k*PI*.5)*.5),Vector3(.5,.5,.5),"b84a34",.5,Vector3(sin(k*PI*.5)*1.4,0,-cos(k*PI*.5)*1.4),8)
		b.low(p,0.,Vector2(.2,.2))

# ---- pens --------------------------------------------------------------------------
# Two rows of cells face each other under the feeding rail.
static func pens(b):
	for k in 6:
		cell(b,Vector2(86+k*7.,-49.8),0.,[0,2,1,2,0,1][k],k)
		if k<4:cell(b,Vector2(92+k*7.,-22.6),PI,[2,0,1,2][k],k+6)
	var g=at(b,Vector2(106,-37))
	P.truss(g,Vector3(-21,5.,0),Vector3(21,5.,0),1.,20,"8a7a45",.06)
	g.box(Vector3(0,5.1,0),Vector3(42.,.12,.3),"5c5850")
	for x in [-20,-7,7,20]:
		for s in [-1,1]:
			g.rod(Vector3(x,0,s*1.7),Vector3(x,4.6,s*.3),.13,"6f6a5a",1.,6)
			b.wall(Vector2(106+x,-37+s*1.7),0.,Vector2(.2,.2))
	for v in [[-12,1.6],[4,2.4],[15,.9]]:
		g.box(Vector3(v[0],4.5,0),Vector3(.9,.5,.7),DUTY)
		g.rod(Vector3(v[0],4.3,0),Vector3(v[0]+.1,v[1],.05),.03,"3a3f3a",1.,4)
		g.solid(Vector3(v[0]+.1,v[1]-.4,.05),Vector3(.7,1.1,.5),SKIN[int(v[1])%4],.5,Vector3(.1,0,.2),7)
	# Observation gallery over the yard behind.
	var p=Vector2(107,-74)
	if b.open(p,[5.,1.6],0.,.0):
		var h=M.cast(b,p)
		for x in [-4.4,0,4.4]:
			for s in [-1,1]:h.box(Vector3(x,1.5,s*1.2),Vector3(.4,3.,.4),CONC[1])
		h.box(Vector3(0,3.1,0),Vector3(10.4,.3,3.4),CONC[0])
		h.box(Vector3(0,3.6,1.4),Vector3(10.,.7,.14),"7f8f8c")
		h.box(Vector3(0,4.4,-1.),Vector3(10.,2.,1.),"8c9893")
		for x in 5:h.box(Vector3(-4.+x*2.,4.5,-.48),Vector3(1.6,.9,.06),"2b3f42")
		h.box(Vector3(0,5.5,-.3),Vector3(10.6,.2,3.),"6f7a7c")
		for x in [-4.4,0,4.4]:b.wall(p+Vector2(x,0),0.,Vector2(.3,1.4))

static func cell(b,p,yaw,state,n):
	var g=M.cast(b,p,yaw)
	g.box(Vector3(0,1.6,-2.8),Vector3(6.9,3.2,.4),CONC[n%3])
	for s in [-1,1]:
		g.box(Vector3(s*3.4,1.4,-.4),Vector3(.3,2.8,4.8),Color(CONC[(n+1)%3]).darkened(.06))
		b.wall(off(p,yaw,s*3.4,-.4),yaw,Vector2(.2,2.4))
	b.wall(off(p,yaw,0,-2.8),yaw,Vector2(3.5,.25))
	g.box(Vector3(0,2.3,-2.58),Vector3(1.4,.8,.05),"2b3f42")
	g.box(Vector3(2.2,1.7,-2.58),Vector3(.7,.7,.05),PALE)
	# Claws reached the wall.
	for k in 4:g.box(Vector3(-2.4+k*.22,1.5,-2.57),Vector3(.05,1.1,.04),"4a3230",Vector3(0,0,.3))
	var m=at(b,p,yaw)
	m.box(Vector3(0,2.75,2.),Vector3(6.9,.24,.3),"5c6663")
	for k in 13:
		var x=-3.+k*.5
		var lost=state==1 and k>4 and k<9 or state==2 and k>3 and k<10
		if lost:
			# Bent out towards whoever stood there.
			var c=.5+.5*hash_(k,n)
			if state==2:m.rod(Vector3(x,.05,2.),Vector3(x+(x-.2)*.3,.9*c,3.+c),.055,"6f7a78",1.,5)
			m.rod(Vector3(x,2.7,2.),Vector3(x+.2*(x-.2),2.2,2.6+.4*c),.055,"6f7a78",1.,5)
		else:m.rod(Vector3(x,.05,2.),Vector3(x,2.7,2.),.055,"6f7a78",1.,5)
	for v in ([[0,3.2]] if state==0 else [[-2.2,1.1],[2.5,.9]]):b.low(off(p,yaw,v[0],2.),yaw,Vector2(v[1],.16))
	var inside=[["cocoon"],["ribs"],["pods"],["bodies"],["roots"],["bales"]][n%6]
	b.add(inside,off(p,yaw,1.2 if state else 0.,-1.1),yaw,.0)
	if state==2:Pine.earth(b,off(p,yaw,.4,3.6),yaw).solid(Vector3(0,.012,0),Vector3(2.6,.02,2.),"4a2a29",.8,Vector3.ZERO,9)

# ---- range -------------------------------------------------------------------------------
# Ninety metres of rail for a sled with a rocket at its back.
static func sled(b):
	var a=Vector2(-66,-30)
	var c=Vector2(-147,-37.4)
	var way=a.direction_to(c)
	var yaw=-way.angle()
	var l=a.distance_to(c)
	var n=int(l/3.)
	for k in n:
		var p=a+way*(k+.5)*l/n
		Wild.lay(b,"sled rail %d"%(k%3),func(g):
			for s in [-1,1]:
				g.box(Vector3(0,.1,s*.9),Vector3(3.04,.2,.34),"8a897f")
				g.box(Vector3(0,.27,s*.9),Vector3(3.04,.14,.1),"8f7f6a" if k%3 else "a08a70")
			for j in 3:g.box(Vector3((j-1)*1.,.07,0),Vector3(.24,.1,1.7),"77756c")
			if k%3==1:P.scab(g,Vector3(.3,.03,.2),1.1,.8,"3a3532",k),p,yaw,"hard",0.)
		if k%4==1:
			# Distance boards.
			var q=p+way.orthogonal()*3.
			if b.open(q,[.4,.2],yaw,.05):
				var g=at(b,q,0.)
				g.rod(Vector3.ZERO,Vector3(0,1.3,0),.06,"6f7672",1.,5)
				g.box(Vector3(0,1.5,0),Vector3(.9,.7,.06),DUTY)
				g.box(Vector3(0,1.5,.04),Vector3(.5,.12,.02),"26262a")
	# Launch end: blast wall and stand.
	var g=at(b,a+Vector2(3.4,.3),yaw)
	for k in 5:g.box(Vector3(-.6-.14*k,.5+k*.55,0),Vector3(.3,.62,5.4-.3*k),CONC[k%3],Vector3(0,0,.3))
	g.solid(Vector3(.2,1.3,0),Vector3(.1,2.2,2.2),"2f2a28",.8,Vector3(0,0,.3),9)
	b.wall(a+Vector2(4.,.3),yaw,Vector2(.8,2.7))
	# The sled: it left the rail and went through the catch wall.
	var p=a+way*(l*.72)
	g=at(b,p,yaw)
	g.box(Vector3(0,.55,0),Vector3(4.4,.24,1.9),"b0523a")
	for s in [-1,1]:
		for x in [-1.6,1.6]:g.box(Vector3(x,.36,s*.9),Vector3(.8,.3,.4),"4d5654")
	g.rod(Vector3(-2.7,1.2,0),Vector3(1.2,1.2,0),.52,PALE,1.,12)
	g.rod(Vector3(1.2,1.2,0),Vector3(2.1,1.2,0),.5,"b0523a",.2,12)
	g.rod(Vector3(-3.1,1.2,0),Vector3(-2.7,1.2,0),.5,DARK,.7,10)
	for k in 3:P.ring(g,Vector3(-1.8+k*1.4,1.2,0),.55,.05,DUTY,12,Vector3.RIGHT)
	g.box(Vector3(2.6,1.1,0),Vector3(.8,1.,.7),"6a7674")
	g.box(Vector3(2.4,1.8,0),Vector3(.2,.8,.6),"6a7674")
	b.wall(p,yaw,Vector2(2.9,1.))
	# Catch wall, holed by the run before.
	p=c+way*-1.
	g=earth(b,p,yaw)
	for s in [-1,1]:
		for j in 4:g.box(Vector3(.1*sin(j*3.),.4+j*.75,s*(2.6-.25*j*absf(sin(j*2.)))),Vector3(1.5,.74,2.4),CONC[(j+int(s))&1])
		for j in 4:g.rod(Vector3(0,.6+j*.7,s*1.5),Vector3(.4,.5+j*.7,s*.8),.03,P.RUST,1.,4)
		b.wall(off(p,yaw,0,s*2.7),yaw,Vector2(.8,1.4))
	g.box(Vector3(0,3.2,0),Vector3(1.5,.7,7.4),CONC[2],Vector3(.05,0,0))
	for k in 9:
		var q=off(p,yaw,3.+k*1.1,2.2*sin(k*2.4))
		if b.area.inside(q):P.rock(earth(b,q),Vector3.ZERO,Vector3.ONE*(.5+.6*hash_(k,1)),CONC[k%3],k)
	# Bunkers for those who watched through a slit.
	for v in [[-101,-45.,PI*.0,1.],[-124,-22.4,PI,1.],[-84,-41.4,0.,.8]]:
		p=Vector2(v[0],v[1])
		if not b.open(p,[3.4*v[3],1.8],v[2],.05):
			b.missed.append(["bunker",p])
			continue
		g=M.cast(b,p,v[2])
		var w=6.4*v[3]
		g.box(Vector3(0,.7,0),Vector3(w,1.4,3.2),CONC[0])
		g.box(Vector3(0,1.55,-.2),Vector3(w-.4,.4,2.7),"191c1d")
		g.box(Vector3(0,2.,0),Vector3(w+.5,.5,3.6),CONC[2])
		for s in [-1,1]:g.box(Vector3(s*w*.5,1.1,.9),Vector3(.5,1.9,1.6),CONC[1])
		g.box(Vector3(0,2.3,0),Vector3(w*.5,.14,2.),"66704a")
		b.wall(p,v[2],Vector2(w*.5,1.6))

# ---- dishes ------------------------------------------------------------------------------
static func ear(b,p,yaw,k,down):
	var g=at(b,p,yaw)
	g.solid(Vector3(0,.5,0),Vector3(4.2*k,1.,4.2*k),CONC[1],.9,Vector3.ZERO,10)
	g.rod(Vector3(0,.9,0),Vector3(0,3.4*k,0),.7*k,"9aa09a",.8,10)
	P.ladder(g,Vector3(0,.6,.9*k),Vector3(0,3.2*k,.75*k),.5,8,"6f7672",Vector3.RIGHT)
	var old=g.frame
	if down:
		# This one broke at the neck and lies on its rim.
		old=P.turn(g,Vector3(3.4*k,2.6*k,2.4*k),Vector3(.5,.4,-1.15))
	else:
		for s in [-1,1]:g.box(Vector3(s*1.2*k,3.9*k,-.2),Vector3(.3*k,2.2*k,.9*k),"7d8583",Vector3(.2,0,0))
		old=P.turn(g,Vector3(0,4.9*k,.2),Vector3(.75,0,0))
	g.loft([[-.3*k,.9*k,.9*k,0],[.2*k,3.6*k,3.6*k,0],[.8*k,6.4*k,6.4*k,0],[1.6*k,8.6*k,8.6*k,0]],"9ea39a",22)
	# The bowl seen from above, in rings that catch the light differently.
	for j in 4:
		var r0=[.4,1.7,2.9,3.7][j]*k
		var r1=[1.7,2.9,3.7,4.3][j]*k
		var y0=[.0,.22,.62,1.05][j]*k+.62*k
		var y1=[.22,.62,1.05,1.0][j]*k+.62*k
		for i in 22:
			if (i*7+j*3)%31==4:continue
			var a=i*TAU/22.
			var c=(i+1)*TAU/22.
			face(g,[Vector3(cos(a)*r0,y0,sin(a)*r0),Vector3(cos(c)*r0,y0,sin(c)*r0),Vector3(cos(c)*r1,y1,sin(c)*r1),Vector3(cos(a)*r1,y1,sin(a)*r1)],Color(PALE).darkened(.05*float((i+j)%2)+.03*j),Vector3.UP)
	for i in 3:
		var a=i*TAU/3.
		g.rod(Vector3(cos(a)*3.*k,1.4*k,sin(a)*3.*k),Vector3(0,4.2*k,0),.07*k,"6f7672",1.,5)
	g.solid(Vector3(0,4.2*k,0),Vector3(.7*k,.8*k,.7*k),"b0523a",.7,Vector3.ZERO,8)
	g.frame=old
	b.wall(p,yaw,Vector2(1.8*k,1.8*k))
	if down:b.wall(off(p,yaw,4.*k,2.6*k),yaw,Vector2(2.*k,2.6*k))

# ---- cold ------------------------------------------------------------------------------------
static func cold(b,glows):
	for k in 5:
		var p=Vector2(102+k*4.8,-87.6+.9*k)
		var burst=k==3
		var g=at(b,p)
		g.solid(Vector3(0,.3,0),Vector3(3.8,.6,3.8),CONC[k%3],1.,Vector3.ZERO,10)
		if burst:
			for i in 14:
				var a=i*TAU/14.
				var h=1.+2.4*hash_(i,4)
				g.box(Vector3(cos(a)*(1.6+.3*hash_(i,1)),.5+h*.5,sin(a)*(1.6+.3*hash_(i,1))),Vector3(.1,h,.74),Color(PALE).darkened(.12*hash_(i,2)),Vector3(0,-a,-.24*hash_(i,3)))
			for i in 8:g.solid(Vector3(cos(i*2.4)*.8,.8,sin(i*2.4)*.8),Vector3(.9,1.2*hash_(i,9)+.5,.8),"cfe0e0",.4,Vector3(.2,i,.1),6)
			glows.append([p.x,p.y+1.4,.6,3.6,"a8e4f0"])
		else:
			g.rod(Vector3(0,.6,0),Vector3(0,6.2,0),1.6,PALE,1.,16)
			g.solid(Vector3(0,6.6,0),Vector3(3.2,.8,3.2),"a9aca2",.4,Vector3.ZERO,16)
			for y in [1.4,3.4,5.4]:P.ring(g,Vector3(0,y,0),1.62,.06,"7d8583",16)
			g.solid(Vector3(0,1.,0),Vector3(3.3,.9,3.3),"dbe6e4",.97,Vector3.ZERO,14)
			for i in 7:g.solid(Vector3(cos(i*.9)*1.62,1.5+.3*(i%2),sin(i*.9)*1.62),Vector3(.5,.9,.24),"e2ecea",.2,Vector3(0,-i*.9+PI*.5,0),5)
			P.ladder(g,Vector3(1.2,.6,1.2),Vector3(1.2,6.4,1.2),.5,14,"6f7672",Vector3(.7,0,-.7))
			g.box(Vector3(0,3.6,1.62),Vector3(1.3,1.,.06),"3f7a84")
			b.wall(p,0.,Vector2(1.5,1.5))
		if burst:b.low(p,0.,Vector2(1.7,1.7))
		if k<4:
			var m=at(b,p+Vector2(2.4,.45))
			for y in [5.,5.4]:m.rod(Vector3(-1.,y,-.5),Vector3(1.,y,-.5),.1,"8fb4b8",1.,6)
	# Rime over everything the leak reached.
	for k in 34:
		var p=Vector2(112,-94)+Vector2.from_angle(k*2.4)*sqrt(k)*2.3
		if not b.area.inside(p) or b.area.road_gap(p)<.3 or not b.open(p,[.5,.5],0.,.02):continue
		Wild.lay(b,"rime %d"%(k%4),func(g):
			for i in 3:P.scab(g,Vector3(sin(i*2.4+k)*.6,.012+i*.006,cos(i*2.4+k)*.5),1.7-.35*i,1.2-.2*i,["c3d2d1","d5e0de","b2c3c2"][i],k%4*3+i,i*1.1)
			if k%4==3:for i in 5:g.solid(Vector3(sin(i*2.)*.5,.2,cos(i*2.)*.4),Vector3(.22,.5,.2),"dfeceb",.1,Vector3(.3*sin(i),i,.2),4),p,k,"stock",0.)
	# Pipe bridge from the hall to the tanks.
	var g=at(b,Vector2(95,-95.4))
	for x in [-3.6,3.6]:
		for s in [-1,1]:g.rod(Vector3(x,0,s*.8),Vector3(x,3.6,s*.6),.12,"6f6a5a",1.,6)
		g.box(Vector3(x,3.6,0),Vector3(.2,.2,1.8),"6f6a5a")
		b.wall(Vector2(95+x,-95.4),0.,Vector2(.2,.9))
	for s in 3:g.rod(Vector3(-5.,3.8,(s-1)*.5),Vector3(6.4,3.8,(s-1)*.5),.16,["8fb4b8","dbe6e4","8a5a3a"][s],1.,8)

# ---- glasshouses ---------------------------------------------------------------------------------
# 0 swept and empty, 1 run wild, 2 broken open by what was sown.
static func house(b,p,half,state,n):
	var g=shed(b,p)
	var m=at(b,p)
	var bays=int(half.x/1.05)
	var w=half.x*2./bays
	var eave=2.3
	var top=3.9
	for s in [-1,1]:
		for k in bays:
			var x=-half.x+(k+.5)*w
			g.box(Vector3(x,.3,s*half.y),Vector3(w-.02,.6,.22),"8a7a68" if k%3 else "7d6d5c")
			var h=hash_(k,n*3+s)
			# Panes, where any are left. The roof keeps few, so one sees in.
			if h<(.7 if state==0 else .4):g.box(Vector3(x,1.45,s*half.y),Vector3(w-.14,1.6,.04),"86a6a0" if k%2 else "7b9c98")
			if s<0 and h<.44-.14*state or s>0 and h<.16:
				face(g,[Vector3(x-w*.46,eave,s*half.y),Vector3(x+w*.46,eave,s*half.y),Vector3(x+w*.46,lerpf(eave,top,.9),s*half.y*.1),Vector3(x-w*.46,lerpf(eave,top,.9),s*half.y*.1)],"93b0aa",Vector3(0,1,s))
		for k in bays+1:
			var x=-half.x+k*w
			var gone=state==2 and k>bays/2-2 and k<bays/2+3
			m.rod(Vector3(x,0,s*half.y),Vector3(x,eave,s*half.y),.05,"b9b8a8",1.,4)
			if not gone:m.rod(Vector3(x,eave,s*half.y),Vector3(x,top,0),.045,"b9b8a8",1.,4)
			elif k%2:m.rod(Vector3(x,eave,s*half.y),Vector3(x+.4,eave+1.6,s*(half.y+.6)),.045,"8a8a7c",1.,4)
		m.box(Vector3(0,eave,s*half.y),Vector3(half.x*2.,.1,.1),"b9b8a8")
		b.low(p+Vector2(0,s*half.y),0.,Vector2(half.x,.16))
		# Gables with the door in the middle.
		for t in [-1,1]:
			g.box(Vector3(s*half.x,.3,t*(half.y*.5+.5)),Vector3(.22,.6,half.y-1.),"8a7a68")
			b.low(p+Vector2(s*half.x,t*(half.y*.5+.5)),0.,Vector2(.16,half.y*.5-.5))
			m.rod(Vector3(s*half.x,0,t*1.),Vector3(s*half.x,2.6,t*1.),.05,"b9b8a8",1.,4)
	if state<2:m.rod(Vector3(-half.x,top,0),Vector3(half.x,top,0),.06,"b9b8a8",1.,5)
	# Beds on trestles, one aisle.
	for s in [-1,1]:
		for k in 4:
			var q=p+Vector2(-half.x+half.x*.5*(k+.5),s*half.y*.56)
			if not b.open(q,[half.x*.21,.5],0.,.0):continue
			var v=[0,0,1,2][(k+n)%4] if state==0 else [1,2,3,1][(k+n+int(s))&3]
			Wild.lay(b,"bed %d %d"%[v,int(half.x*10.)],func(h):
				h.box(Vector3(0,.72,0),Vector3(half.x*.42,.2,1.1),"6d5940")
				h.box(Vector3(0,.8,0),Vector3(half.x*.4,.08,1.),"3f3228")
				for x in [-1,1]:h.box(Vector3(x*half.x*.17,.35,0),Vector3(.1,.7,.9),"7b8078")
				for i in [0,7,9,8][v]:
					var o=Vector3((hash_(i,v)-.5)*half.x*.36,.85,(hash_(v,i+3)-.5)*.8)
					var r=.3+.5*hash_(i,7)
					for j in 4:h.solid(o+Vector3(cos(j*1.6+i)*r*.4,r*.5,sin(j*1.6+i)*r*.4),Vector3(.14,r*1.4,.4*r),["5f7a35","7f9a45","6b5f6e","86406a"][(v+j%2)%4],.15,Vector3(cos(j*1.6+i)*.5,-j*1.6-i,sin(j*1.6+i)*.4),4)
					if v==3 or i%4==1:h.solid(o+Vector3(0,r*1.2,0),Vector3(.3,.26,.3),PUS if v==3 else "b0523a",.5,Vector3(.1,i,0),7),q,0. if s>0 else PI)
			b.low(q,0.,Vector2(half.x*.2,.5))
	if state==2:
		# It outgrew its bed and lifted the roof off.
		var f=Geo.new()
		f.at(Vector3(p.x+.4,0,p.y-1.2))
		for i in 7:
			var a=i*.9+n
			var last=Vector3(cos(a)*.5,.2,sin(a)*.4)
			for k in 6:
				var u=(k+1)/6.
				var next=Vector3(cos(a+u*.9)*(.5+u*3.2),.4+4.6*sin(u*2.4)*(.7+.4*hash_(i,n)),sin(a+u*.9)*(.4+u*2.4))
				f.rod(last,next,.34-.045*k,["5a6b35","6b5a45","6a2c34"][(i+k)%3],.9,6)
				if k>1:
					for j in 2:f.solid(next+Vector3(.2*j,.1,.1),Vector3(1.1,.12,.7),"6f8a3c" if (i+j)%3 else "86406a",.3,Vector3(.5*sin(k+i),a+j*2.,.4),5)
				last=next
			f.solid(last,Vector3(.8,.9,.8),PUS if i%2 else "a8506a",.4,Vector3(.3,i,.2),8)
		f.solid(Vector3(0,.5,0),Vector3(2.6,1.3,2.2),"6a2c34",.6,Vector3.ZERO,9)
		f.build(b.arena,Geo.Paint.GROWTH)
		b.wall(p+Vector2(.4,-1.2),0.,Vector2(1.1,.9))

# ---- gate -------------------------------------------------------------------------------------------
# From the road it is a weather station: white boxes, a windsock, a tidy sign.
static func gate(b):
	M.booth(b,Vector2(12.4,104),PI*.5,3.6,.6)
	M.booth(b,Vector2(27,109),-PI*.5,3.6,.1)
	for z in [98.5,111.]:M.tunnel(b,Vector2(-2,z+2.),PI*.5,9.,4.2)
	M.parking(b,Vector2(40,109.4),0.,7,.45)
	M.parking(b,Vector2(40,97),PI,6,.3)
	M.zebra(b,Vector2(15.4,93.),0.,7.,2.4)
	for v in [[-22,110],[-24,102],[-18,116]]:
		var p=vec(v)
		if not b.open(p,[.6,.6],0.,.1):continue
		var g=at(b,p)
		for s in [-1,1]:
			for t in [-1,1]:g.rod(Vector3(s*.4,0,t*.35),Vector3(s*.35,1.1,t*.3),.04,"c9c7b8",1.,4)
		g.box(Vector3(0,1.5,0),Vector3(.9,.8,.8),"d0cdbd")
		for k in 5:g.box(Vector3(0,1.2+k*.15,.41),Vector3(.8,.05,.05),"a9a799",Vector3(.5,0,0))
		g.box(Vector3(0,1.98,0),Vector3(1.1,.1,1.),"8a8a80",Vector3(.05,0,.05))
		b.low(p,0.,Vector2(.45,.4))
	Dawn.windsock(b,Vector2(-26,94))
	# Double wire on both sides of the road, dragon teeth between.
	M.chain(b,[[-40,122],[-16,124],[10,125]],[],true,.3)
	M.chain(b,[[31,126],[52,118]],[],true,.3)
	M.jersey(b,[[8,118],[2,120],[-8,121]])
	for k in 9:
		var p=Vector2(28.4+k*1.9,120.6-.4*k)
		if not b.open(p,[.6,.6],0.,.05) or b.area.road_gap(p)<.4:continue
		earth(b,p).solid(Vector3(0,.55,0),Vector3(1.3,1.3,1.3),CONC[k%3],.35,Vector3(0,.4*sin(k),0),4)
		b.low(p,0.,Vector2(.5,.5))

# ---- village --------------------------------------------------------------------------------------------
static func village(b):
	M.chain(b,[[-128,34],[-140,46],[-148,72],[-134,102],[-108,111],[-70,115],[-46,110]],[],true,.12)
	M.chain(b,[[-124,30],[-96,26],[-74,24]],[],true,.12)
	# Bandaged court: cots where the children played.
	for k in 6:
		var p=Vector2(-87+k%3*2.2,75.6+k/3*2.8)
		if b.open(p,[.5,1.],0.,.05):Kit.cot(b,p,.08*sin(k*3.),hash_(k,2))
	# Loudspeakers told them when to sleep.
	for v in [[-101,54],[-68,88],[-124,80]]:
		var p=vec(v)
		if not b.open(p,[.4,.4],0.,.1):continue
		var g=at(b,p)
		g.rod(Vector3.ZERO,Vector3(0,5.4,0),.11,"6f7672",.8,6)
		for k in 3:g.solid(Vector3(cos(k*2.1)*.42,5.,sin(k*2.1)*.42),Vector3(.6,.6,.6),"a9ab9f",.3,Vector3(sin(k*2.1)*1.5,0,-cos(k*2.1)*1.5),8)
		b.low(p,0.,Vector2(.2,.2))

# Steel tower with a cabin and a search light.
static func watch(b,p,yaw):
	if not b.open(p,[1.8,1.8],yaw,.05):
		b.missed.append(["watch",p])
		return
	var g=at(b,p,yaw)
	for s in [-1,1]:
		for t in [-1,1]:
			g.rod(Vector3(s*1.5,0,t*1.5),Vector3(s*1.1,5.2,t*1.1),.11,"5d6b66",1.,6)
			b.wall(off(p,yaw,s*1.5,t*1.5),yaw,Vector2(.2,.2))
		for y in [.3,2.6]:
			g.rod(Vector3(-1.45+.17*y*.5,y,s*1.4),Vector3(1.3,y+2.2,s*1.25),.05,"5d6b66",1.,4)
			g.rod(Vector3(s*1.4,y,-1.4),Vector3(s*1.25,y+2.2,1.3),.05,"5d6b66",1.,4)
	g.box(Vector3(0,5.3,0),Vector3(3.2,.2,3.2),"4d5654")
	g.box(Vector3(0,5.85,0),Vector3(2.8,1.,2.8),"7b8583")
	g.box(Vector3(0,6.7,0),Vector3(2.6,.7,2.6),"22292b")
	for s in [-1,1]:
		for t in [-1,1]:g.box(Vector3(s*1.33,6.7,t*1.33),Vector3(.12,.8,.12),"7b8583")
	g.box(Vector3(0,7.15,0),Vector3(3.5,.2,3.5),"5f6a66")
	g.solid(Vector3(.8,7.5,1.3),Vector3(.6,.6,.7),"c9c3ae",.8,Vector3(1.2,0,0),9)
	P.ladder(g,Vector3(0,0,1.7),Vector3(0,5.2,1.25),.5,12,"8a8f88",Vector3.RIGHT)

static func edge(b):
	Dawn.edge(b)
