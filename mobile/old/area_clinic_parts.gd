extends RefCounted
# Set pieces of Mercy Clinic. `b` is the builder in area_build.gd. Local x runs
# to the right and z towards the camera when the yaw is 0.
const Kit=preload("res://old/area_modern.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Base=preload("res://old/area_parts.gd")
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const WALL="b9b8b0"
const TRIM="d2d0c6"
const RED="a33a2d"
const SHEET="c9c9bf"
const ACID="b4d42a"
const FLOORS=5
const STOREY=3.

static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)

# A small thing drawn once per variant and copied from then on.
static func lay(b,key,draw,p,yaw,into="hard"):
	b.own(p)
	if not b.stamps.has(key):
		var g=Geo.new()
		draw.call(g)
		if Geo.lazy:g.dispatch()
		b.stamps[key]=[g,null,null,null]
	b.copy(b.stamps[key],b.get(into) if into!="stock" else b.arena.stock,p,yaw,b.area.height(p))

static func furnish(b,plan):
	Pine.plant(b)
	tower(b,Vector2(0,-27))
	court(b)
	for v in plan.HALLS:
		var p=Vector2(v[0],v[1])
		var yaw=deg_to_rad(v[2])
		var half=Vector2(v[3],v[4])
		match v[6]:
			"ward":Kit.block(b,p,yaw,half,v[5],"hospital",func(b2,r,q,y,h):ward(b2,r,q,y,h))
			"theatre":Kit.block(b,p,yaw,half,v[5],"hospital",func(b2,r,q,y,h):theatre(b2,r,q,y,h),["9fb0a8","8aa098"])
			"kids":Kit.block(b,p,yaw,half,v[5],"hospital",func(b2,r,q,y,h):kids(b2,r,q,y,h),["b3ad92","9db0a6"])
			"morgue":Kit.block(b,p,yaw,half,v[5],"lab",func(b2,r,q,y,h):morgue(b2,r,q,y,h),["a4aaa8","8e9696"])
	wards(b)
	pool(b,plan)
	camp(b)
	homes(b)
	cold(b)
	deck(b,plan)
	street(b)
	garden(b)
	for v in plan.DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	for v in plan.SHUT:checkpoint(b,Vector2(v[0],v[1]))
	calm(b)

# Yards stay yards: the filler keeps out of the middle of the large ones.
static func calm(b):
	for v in [[0,14,20,9],[-126,-78,18,9],[-126,-55,10,6],[96,-106,16,9],[114,-22,16,16],[-34,48,17,9],[0,-116,14,8],[0,-20,24,5],[8,-86,20,12],[96,-86,9,5]]:b.keep(Vector2(v[0],v[1]),Vector2(v[2],v[3]))

# ---- small hospital things -------------------------------------------------
static func gurney(g,n):
	g.box(Vector3(0,.72,0),Vector3(1.9,.1,.7),"8d9698")
	g.box(Vector3(0,.8,0),Vector3(1.86,.1,.64),SHEET)
	g.box(Vector3(-.68,.88,0),Vector3(.4,.1,.5),"dcdccf")
	match n:
		0:g.solid(Vector3(.3,.88,.03),Vector3(1.,.1,.62),"64868a",.9)
		1:
			# Somebody lies under the sheet.
			g.solid(Vector3(.05,.96,0),Vector3(1.7,.28,.5),SHEET,.7,Vector3.ZERO,8)
			g.solid(Vector3(-.65,1.02,0),Vector3(.4,.3,.36),SHEET,.7,Vector3.ZERO,8)
			g.solid(Vector3(.1,1.1,.06),Vector3(.4,.03,.26),"6e241d",.7,Vector3.ZERO,7)
		2:g.solid(Vector3(.2,.87,.0),Vector3(.7,.03,.4),"6e241d",.7,Vector3(0,.4,0),7)
	for s in [-1,1]:
		g.rod(Vector3(-.7,.7,s*.3),Vector3(.6,.16,s*.3),.026,"9ba4a5",1.,4)
		g.rod(Vector3(.7,.7,s*.3),Vector3(-.6,.16,s*.3),.026,"9ba4a5",1.,4)
		g.box(Vector3(.1,1.,s*.36),Vector3(1.,.05,.04),"9ba4a5")
		for x in [-.7,.7]:g.solid(Vector3(x,.09,s*.3),Vector3(.18,.18,.07),"26292a",1.,Vector3.ZERO,6)

static func stand(g,n):
	g.rod(Vector3.ZERO,Vector3(0,2.,0),.028,"b3babb",1.,5)
	for k in 3:g.box(Vector3(cos(k*2.1)*.2,.05,sin(k*2.1)*.2),Vector3(.4,.05,.06),"8b9394",Vector3(0,-k*2.1,0))
	g.rod(Vector3(-.2,1.96,0),Vector3(.2,1.96,0),.02,"b3babb",1.,4)
	g.solid(Vector3(-.17,1.74,0),Vector3(.18,.32,.09),"c8d0b8" if n else "8c2f28",.8,Vector3.ZERO,6)
	g.rod(Vector3(-.17,1.56,0),Vector3(.1,1.,.12),.012,"d2d4c8",1.,3)

static func screen(g,n):
	for k in 3:
		var x=(k-1)*.82
		g.box(Vector3(x,1.,.1*(k%2)),Vector3(.8,1.5,.03),["7ea09b","86a8a3","76978f"][k] if n else ["b9b59f","c4c0aa","aeab96"][k],Vector3(0,.16*(k-1),0))
		for s in [-1,1]:g.rod(Vector3(x+s*.4,0,.1*(k%2)),Vector3(x+s*.4,1.8,.1*(k%2)),.02,"9ba4a5",1.,4)

static func monitor(g,_n):
	g.box(Vector3(0,.5,0),Vector3(.6,.9,.5),"a9b0af")
	for k in 3:g.box(Vector3(0,.25+.25*k,.26),Vector3(.5,.18,.02),"7f8989")
	g.box(Vector3(0,1.2,0),Vector3(.52,.4,.14),"30373a")
	g.box(Vector3(0,1.2,.08),Vector3(.44,.32,.02),"4f8a72")

static func cot(g,n):
	for x in [-.6,.6]:
		for z in [-.36,.36]:g.box(Vector3(x,.5,z),Vector3(.07,1.,.07),"d3cdb8")
	g.box(Vector3(0,.45,0),Vector3(1.2,.1,.7),"d8d4c4")
	for z in [-.36,.36]:
		g.box(Vector3(0,.95,z),Vector3(1.25,.06,.05),"d3cdb8")
		for k in 5:g.box(Vector3((k-2)*.24,.7,z),Vector3(.04,.45,.03),"d3cdb8")
	g.box(Vector3(.1,.53,0),Vector3(.8,.06,.6),["a8645a","64868a","a08a4e"][n%3])

static func bed_at(b,p,yaw,n):
	lay(b,"gurney %d"%n,func(g):gurney(g,n),p,yaw)
	b.low(p,yaw,Vector2(.95,.36))

# ---- fittings of the wards -------------------------------------------------
static func ward(b,r,p,yaw,half):
	for i in 4:
		var q=off(p,yaw,(i%2*2-1)*half.x*.62,(i/2-.5)*2.4-.5)
		if Kit.wear(q,3.)<.2 or not b.open(q,[.95,.4],yaw,.75):continue
		bed_at(b,q,yaw+(0. if i%2 else PI)+.3*(Kit.wear(q)-.5),(i+r)%3)
		var s=off(q,yaw,0.,-.75)
		lay(b,"stand %d"%(i%2),func(g):stand(g,i%2),s,yaw)
	var c=off(p,yaw,0,-half.y+.5)
	if b.open(c,[.5,.4],yaw,.2):
		lay(b,"monitor",func(g):monitor(g,0),c,yaw)
		b.wall(c,yaw,Vector2(.3,.25))
	if r%2==0:lay(b,"screen",func(g):screen(g,1),off(p,yaw,0,.9),yaw+PI*.5)

static func theatre(b,r,p,yaw,half):
	var g=Kit.cast(b,p,yaw)
	if r==1:return ward(b,r,p,yaw,half)
	g.box(Vector3(0,.45,0),Vector3(.5,.9,.4),"7f8989")
	g.box(Vector3(0,.95,0),Vector3(2.,.12,.7),"5d8480")
	g.solid(Vector3(.2,1.02,0),Vector3(.8,.02,.5),"6e241d",.7,Vector3(0,.3,0),7)
	b.low(p,yaw,Vector2(1.,.36))
	# The lamp has come down over the table.
	g=Kit.hard(b,p,yaw)
	P.tube(g,[Vector3(1.4,0,-1.6),Vector3(1.4,2.9,-1.6),Vector3(.4,2.6,-.6)],.05,"9ba4a5",6)
	for k in 5:g.solid(Vector3(.3+.3*cos(k*1.26),2.45,-.5+.3*sin(k*1.26)),Vector3(.3,.12,.3),"d8dccf",.8,Vector3(.2,0,0),8)
	for s in [-1,1]:
		var q=off(p,yaw,s*half.x*.72,-half.y+.6)
		if not b.open(q,[.4,.4],yaw,.2):continue
		lay(b,"monitor",func(g2):monitor(g2,0),q,yaw)
		b.wall(q,yaw,Vector2(.3,.25))

static func kids(b,r,p,yaw,half):
	for i in 4:
		var q=off(p,yaw,(i%2*2-1)*half.x*.6,(i/2-.5)*2.2-.6)
		if Kit.wear(q,3.)<.15 or not b.open(q,[.7,.45],yaw,.75):continue
		lay(b,"cot %d"%((i+r)%3),func(g):cot(g,i+r),q,yaw+.2*sin(i*3.))
		b.low(q,yaw,Vector2(.62,.38))
	# A rug with a road painted on it, blocks, and suns on the wall.
	var g=Kit.cast(b,off(p,yaw,0,.7),yaw)
	g.solid(Vector3(0,.05,0),Vector3(2.4,.03,1.8),["7d9a8c","a58a52","8a6a72"][r%3],1.,Vector3.ZERO,12)
	for k in 5:g.box(Vector3(sin(k*2.)*.9,.14,cos(k*3.)*.6),Vector3(.22,.22,.22),[RED,"c39a37","4b7284","5d8a5a","c39a37"][k],Vector3(0,k,0))

static func morgue(b,r,p,yaw,half):
	var g=Kit.cast(b,off(p,yaw,0,-half.y+.75),yaw)
	for i in 4:
		for j in 3:
			var open=(i*3+j*5+r)%7==0
			g.box(Vector3((i-1.5)*.95,.4+j*.75,.1 if not open else .55),Vector3(.9,.7,1.),"9ea7a7")
			g.box(Vector3((i-1.5)*.95,.4+j*.75,.62 if not open else 1.07),Vector3(.8,.6,.05),"b7bebc")
			g.box(Vector3((i-1.5)*.95,.45+j*.75,.68 if not open else 1.12),Vector3(.3,.06,.05),"4b5456")
	b.wall(off(p,yaw,0,-half.y+.8),yaw,Vector2(1.95,.6))
	var q=off(p,yaw,0,1.)
	if b.open(q,[.95,.4],yaw,.6):bed_at(b,q,yaw+.2,1)

# ---- the bed tower ---------------------------------------------------------
# Five storeys of concrete over a low rear wing. The east end has come down:
# its floors hang open, with the beds still on them. Nobody can go in. The rear
# wing is deep enough that the tower hides no ground one walks on.
static func tower(b,p):
	var hx=14.
	var hz=4.5
	var g=Kit.cast(b,p)
	var wide=hx*2.
	var cut=5.          # east of this the front is gone
	g.box(Vector3(0,.3,0),Vector3(wide+.6,.6,hz*2.+.6),"85867f")
	# Core and back stand whole.
	g.box(Vector3((cut-hx)*.5,FLOORS*STOREY*.5,0),Vector3(cut+hx,FLOORS*STOREY,hz*2.-.3),"a9aaa4")
	g.box(Vector3(hx*.5+cut*.5,FLOORS*STOREY*.42,-hz+.4),Vector3(hx-cut,FLOORS*STOREY*.84,.6),"9c9d96")
	var look=Kit.LOOKS.hospital
	for f in FLOORS:
		var y=f*STOREY
		if f:
			for i in 2:Kit.bays(g,Vector3(-hx+4.75+i*9.5,0,hz-.1),0.,9.5,["wwwww","wbwww","wwwbw"][(f+i)%3],look,f*3+i,y,y+STOREY)
			for i in 3:Kit.bays(g,Vector3(-hx+4.7+i*9.3,0,-hz+.05),PI,9.3 if i<2 or f<4 else 5.,"wwbww" if (f+i)%3 else "wwwww",look,f*5+i,y,y+STOREY)
			Kit.bays(g,Vector3(-hx+.05,0,0),-PI*.5,hz*2.-.2,"wwww",look,f,y,y+STOREY)
			g.box(Vector3((cut-hx)*.5,y,hz+.12),Vector3(cut+hx+.2,.26,.5),TRIM)
		# The torn end: slab, columns, what is left inside.
		if f>0:
			var long=hx-cut-[0.,0.,1.2,2.6,4.6][f]
			g.box(Vector3(cut+long*.5,y,-.1),Vector3(long,.3,hz*2.-.6),"8f908a")
			for k in 6:g.solid(Vector3(cut+long+.2*sin(k*3.),y,(k-2.5)*1.4),Vector3(1.4,.28,1.3),"85867f",.5,Vector3(.1*sin(k*2.),k,-.24),5)
			for k in 5:g.rod(Vector3(cut+long+.3,y,(k-2)*1.6),Vector3(cut+long+1.5,y-.5-.3*(k%2),(k-2)*1.7),.03,"6b4636",1.,4)
			if long>3.:
				Kit.turned(g,Vector3(cut+long*.45,y+.16,1.2),.3*f)
				gurney(g,f%3)
				g.at(Vector3(p.x,0,p.y))
				g.box(Vector3(cut+long*.7,y+1.2,-hz+1.4),Vector3(.1,2.,2.4),["7ea09b","b9b59f","86a8a3","c4c0aa","7ea09b"][f])
			for x in [cut+.4,cut+long-.6]:g.box(Vector3(x,y-STOREY*.5,hz-.7),Vector3(.4,STOREY,.4),"97988f")
		if f in [2,3]:
			# Sheets knotted together, and a plea painted on two of them.
			for k in 4:g.box(Vector3(cut-1.2+.1*sin(k*2.),y+1.6-k*1.1,hz+.3),Vector3(.3,1.15,.1),["c9c9bf","a9b7b4"][k%2],Vector3(0,0,.12*sin(k*3.)))
	# Roof: parapet, lift house, tanks, and a cross for whoever flies over.
	var top=FLOORS*STOREY
	g.box(Vector3((cut-hx)*.5-.6,top+.05,0),Vector3(cut+hx-1.2,.2,hz*2.),"77796f")
	for s in [-1,1]:g.box(Vector3((cut-hx)*.5,top+.4,s*hz),Vector3(cut+hx,.8,.24),WALL)
	g.box(Vector3(-hx,top+.4,0),Vector3(.24,.8,hz*2.),WALL)
	g.box(Vector3(-10.4,top+1.3,-1.),Vector3(5.,2.6,4.6),"a9aaa4")
	g.box(Vector3(-10.4,top+2.7,-1.),Vector3(5.4,.2,5.),TRIM)
	g.box(Vector3(-3.6,top+.2,0),Vector3(7.4,.06,7.4),"cfcdc2")
	for v in [Vector3(6.2,.07,2.1),Vector3(2.1,.07,6.2)]:g.box(Vector3(-3.6,top+.24,0),v,"9c3528")
	for k in 2:Kit.unit(g,Vector3(2.6,top+.1,-2.+k*3.2),1.2)
	# Rear wing: low, with plant on it, seen only from above.
	var rear=Vector3(0,2.1,-hz-11.5)
	g.box(rear,Vector3(wide,4.2,23.),"a1a29b")
	g.box(rear+Vector3.UP*2.15,Vector3(wide-.4,.12,22.6),"7c7e79")
	for i in 7:
		for j in 5:
			if (i*3+j*2)%7<5:g.box(rear+Vector3((i-3)*3.9,2.24,(j-2)*4.4),Vector3(3.84,.05,4.3),["84857f","747772","7c7e79"][(i+j)%3])
	for i in 2:
		Kit.bays(g,Vector3((i-.5)*14.,0,-hz-23.),PI,14.,"wwd#wlw" if i else "l#wwrrw",look,i+2,0.,4.2)
		for j in 2:Kit.bays(g,Vector3((i*2-1)*hx,0,-hz-5.75-j*11.5),(i*2-1)*PI*.5,11.5,"wwbw#w",look,i+j,0.,4.2)
	for s in [-1,1]:
		g.box(rear+Vector3(s*hx,2.45,0),Vector3(.24,.7,23.),TRIM)
		g.box(rear+Vector3(0,2.45,s*11.5),Vector3(wide,.7,.24),TRIM)
	for v in [[-9,-3,1.4],[-5,-3,1.4],[6,5,1.2],[10,5,1.2]]:Kit.unit(g,rear+Vector3(v[0],2.2,v[1]),v[2])
	for i in 4:Kit.skylight(g,rear+Vector3(-9.+i*6.,2.2,-7.),2.4)
	P.tube(g,[rear+Vector3(-9,3.,-2),rear+Vector3(-9,3.,2.),rear+Vector3(6,3.,2.),rear+Vector3(6,3.,5.)],.35,"9aa19f",8)
	# Ground floor: glass hall under a deep canopy one drives through.
	for i in 3:Kit.bays(g,Vector3(-hx+2.8+i*5.6,0,hz),0.,5.6,"gg" if i!=1 else "gggg",look,i,.4,STOREY)
	g.box(Vector3(-5.,3.35,hz+2.9),Vector3(16.,.4,6.),TRIM)
	g.box(Vector3(-5.,3.58,hz+2.9),Vector3(15.,.06,5.4),"77796f")
	g.box(Vector3(-5.,3.35,hz+5.94),Vector3(16.1,.62,.12),RED)
	for x in [-12.,2.]:
		g.box(Vector3(x,1.7,hz+5.2),Vector3(.5,3.4,.5),"b1b0a7")
		b.wall(p+Vector2(x,hz+5.2),0.,Vector2(.28,.28))
	# The doors are shut from inside: beds, cupboards and drip stands piled up.
	for k in 7:
		Kit.turned(g,Vector3(-8.+k*1.1,.25+.35*(k%3),hz+.9+.3*(k%2)),k*1.3)
		if k%2:gurney(g,k%3)
		else:g.box(Vector3(0,.5,0),Vector3(1.2,1.1,.6),["8d9698","a3a08e"][int(k%4==0)],Vector3(.1,0,.14))
		g.at(Vector3(p.x,0,p.y))
	b.wall(p+Vector2(-5,hz+1.1),0.,Vector2(4.6,.8))
	# Rubble of the fallen end, sloping out to the east.
	var r=Kit.cast(b,p+Vector2(hx+1.4,1.4))
	for k in 26:
		var a=k*2.4
		var d=.62*sqrt(float(k))
		var size=2.1-.055*k
		if k%4==0:r.box(Vector3(cos(a)*d-1.,.9-.04*k+.3,sin(a)*d*1.2),Vector3(size*1.5,.28,size*1.2),"97988f",Vector3(.4*sin(k*2.),k,.3*cos(k)))
		else:r.solid(Vector3(cos(a)*d-1.,.4,sin(a)*d*1.2),Vector3(size,.9*size*.7,size),["85867f","97988f","7a6b60"][k%3],.6,Vector3(.2,k,.1),6)
	for k in 5:r.rod(Vector3(k*.6-2.,.4,k-2.),Vector3(k*.7-1.6,2.+.3*(k%2),k-2.4),.03,"6b4636",1.,4)
	b.wall(p+Vector2(hx+.8,1.4),0.,Vector2(2.6,3.2))
	b.wall(p,0.,Vector2(hx+.1,hz+.1))
	b.wall(p+Vector2(0,-hz-11.5),0.,Vector2(hx+.1,11.6))
	# Something acid from the burst pipes has run down the open floors.
	var glow=Geo.new()
	for k in 5:glow.box(Vector3(cut+1.4+.1*sin(k*2.),13.-k*2.9,-hz+.86),Vector3(.5-.05*k,2.7,.04),Color(ACID).darkened(.3))
	for f in range(1,FLOORS):
		for i in 5:
			# A few windows still have light behind them.
			if (f*7+i*5)%11==0:glow.box(Vector3(-hx+1.+i*3.8,f*STOREY+1.7,hz+.13),Vector3(1.5,1.1,.03),"d8b878")
	Kit.cross(glow,Vector3(-hx+1.7,top+2.6,hz-.1),3.2,"d8422f",.3)
	glow.box(Vector3(-5.,3.35,hz+6.02),Vector3(7.6,.56,.04),"dcd9cc")
	var node=glow.build(b.arena)
	node.material_override=Kit.lit()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position=Vector3(p.x,0,p.y)
	plate(b,Vector3(p.x-5.,3.35,p.y+hz+6.06),"EMERGENCY",RED,.0085)
	plate(b,Vector3(p.x-2.6,top+1.9,p.y+hz+.1),"MERCY",TRIM,.04)
	g=Kit.hard(b,p)
	for x in [-6.,-2.6,.8]:g.rod(Vector3(x,top,hz-.3),Vector3(x,top+2.8,hz-.1),.06,Kit.STEEL,1.,5)

static func plate(b,p,text,tint,size,yaw=0.):
	var label=Label3D.new()
	b.arena.add_child(label)
	label.font=Kit.FONT
	label.font_size=72
	label.pixel_size=size
	label.outline_size=0
	label.modulate=Color(tint)
	label.text=text
	label.position=p
	label.rotation.y=yaw

# ---- emergency court -------------------------------------------------------
# The last crews drew their ambulances into a ring round the relay, tail in, and
# closed the gaps with whatever had wheels. Four openings are left.
static func court(b):
	Kit.kerb(b,[[-27,22],[-29,10],[-20,-3],[0,-9.2],[20,-4],[30,8],[37,17]],[[14,5],[46,5],[66,5]])
	var ring=[[-11.6,8.6,232],[-13.2,-2.6,282],[12.4,-3.2,75],[12.6,8.,125],[1.6,14.2,178]]
	for i in ring.size():
		var v=ring[i]
		b.add(["fleet",2],Vector2(v[0],v[1]),deg_to_rad(v[2])+PI*.5,.1)
	for v in [[-7.4,12.2,30,0],[-5.6,13.4,10,2],[7.8,12.2,-24,1],[-14.4,3.2,80,2],[14.6,2.6,96,0],[-6.4,-8.,12,1],[6.8,-7.8,-14,2]]:
		bed_at(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),v[3])
	for i in 9:
		var q=Vector2.from_angle(i*.7+.3)*(10.6+.7*(i%3))
		if b.open(q,[.3,.3],0.,.2):lay(b,"stand %d"%(i%2),func(g):stand(g,i%2),q,i*1.1)
	Kit.hatch(b,Vector2(0,-17.6),0.,Vector2(9.,1.3),Kit.YELLOW)
	Kit.words(b,Vector2(-16,-17.8),0.,"AMBULANCE",Kit.PAINT,1.7)
	Kit.words(b,Vector2(18,-13.5),-.2,"KEEP CLEAR",Kit.YELLOW,1.2)
	for v in [[-26,2,205,0],[27,0,-28,0],[-29.6,20,175,0],[36,14,215,0]]:Kit.arrow(b,Vector2(v[0],v[1]),deg_to_rad(v[2]))
	for v in [[-6,-13,1.5],[9,-12,1.4],[-30,14,.2]]:Kit.marks(b,Vector2(v[0],v[1]),v[2])
	Kit.drain(b,Vector2(-21,-21.6),Vector2(20,-21.6))
	Kit.manhole(b,Vector2(-4,19))
	Kit.zebra(b,Vector2(-18,29.),0.,7.,3.4)
	Kit.jersey(b,[[-26,25],[-14,24.6]],[[6,3.4]])
	Kit.jersey(b,[[16,23],[28,21]],[[8,3.4]])
	Kit.tactile(b,Vector2(-22,33.6),Vector2(-14,33.6))
	Kit.pylon(b,Vector2(-36.4,21.6),.15,"EMERGENCY","hospital",5.6)
	Kit.booth(b,Vector2(36.6,10.2),-1.9,5.,.95,"TICKETS")

# ---- between the wards -----------------------------------------------------
static func wards(b):
	# Steel palisade along the ring, with gates where paths and wards let out.
	Kit.palisade(b,[[-98,10],[-99.6,-8],[-99.6,-36],[-93.6,-62],[-75,-83.6],[-46.4,-97.2],[-34,-99.6]],[[40,7],[72,5],[104,6],[14,6]])
	Kit.palisade(b,[[44,-93],[56,-88.6],[77,-69],[87,-43.4],[85.4,-14],[74,10]],[[18,5],[44,6],[78,7],[108,5]])
	for v in [[[-80,-42],[-50,-42],[-50,-34],[-80,-34],[-80,-42]],[[50,-43],[76,-43],[76,-35],[50,-35],[50,-43]],[[50,-25],[78,-25],[78,-17],[50,-17],[50,-25]]]:Kit.kerb(b,v,[[34,3],[70,3]])
	Kit.slide(b,Vector2(-99.6,-30),PI*.5,6.,-.8)
	Kit.slide(b,Vector2(86.6,-30),PI*.5,6.,.8)
	# A link of glass between the two western wards; half its panes are out.
	for k in 5:
		var q=Vector2(-70.6,-70.6+k*3.)
		var g=Kit.cast(b,q)
		g.box(Vector3(0,.02,0),Vector3(3.4,.05,2.96),"9aa19c")
		g=Kit.hard(b,q)
		for s in [-1,1]:
			g.box(Vector3(s*1.7,1.4,1.4),Vector3(.12,2.8,.12),Kit.STEEL)
			g.box(Vector3(s*1.7,.3,0),Vector3(.1,.6,2.9),"8f9a94")
			if (k*3+s)%4:g.box(Vector3(s*1.7,1.6,0),Vector3(.05,1.9,2.6),Kit.GLASS[k%3])
			b.wall(q+Vector2(s*1.7,0),0.,Vector2(.1,1.5))
		g.box(Vector3(0,2.84,1.4),Vector3(3.5,.12,.12),Kit.STEEL)
		if k%2:g.box(Vector3(-.6,2.9,0),Vector3(1.9,.05,2.8),Kit.GLASS[1],Vector3(0,0,.05))
	b.keep(Vector2(-70.6,-64.6),Vector2(1.9,9.))
	for v in [[-44,-58,1.2],[-45,-55,1.5],[-46,-42,.2],[-79,-46,1.6],[46,-46,.4],[48,-50,1.4],[78,-46,1.7],[46,-13,1.5],[-54,-6,1.6],[-54.4,-12,1.5]]:
		if b.open(Vector2(v[0],v[1]),[.95,.4],v[2],.5):bed_at(b,Vector2(v[0],v[1]),v[2],int(absf(v[0]))%3)
	# Quarantine: the southern wards were sealed with tents over their doors.
	Kit.tunnel(b,Vector2(-68,-.4),0.,7.,3.6)
	Kit.tunnel(b,Vector2(62,-23.4),0.,8.,3.8)
	Kit.tape(b,[[-80,-28],[-74,-26.6],[-66,-27],[-60,-25.8]])
	Kit.tape(b,[[48,-33],[56,-33.6],[64,-33]])
	for v in [[-82,-24,3],[-50,-18,2],[42,-52,2],[80,-24,2]]:Kit.island(b,Vector2(v[0],v[1]),0.,Vector2(v[2]*1.3,1.1),v[2]-1)
	Kit.words(b,Vector2(-56,-30.4),0.,"WARDS 1-4",Kit.PAINT,1.2)
	Kit.words(b,Vector2(46,-28.4),.2,"WARDS 5-7",Kit.PAINT,1.2)
	Kit.arrow(b,Vector2(-44,-28.6),PI*.5)
	# Loading dock behind the tower.
	Kit.hatch(b,Vector2(-6,-59.4),0.,Vector2(4.6,2.2),Kit.YELLOW)
	Kit.bollards(b,Vector2(-13,-57),Vector2(-1,-57),2.4)
	Kit.parking(b,Vector2(24,-59.6),0.,3,.7,3.4,5.6)
	Kit.drain(b,Vector2(-26,-61.4),Vector2(30,-60.4))
	Kit.manhole(b,Vector2(12,-68))

# ---- the drained pool ------------------------------------------------------
# Therapy pool under a roof that has gone. The wards overflowed into it: rows of
# cots stand on the tiles, lane by lane, with the depth marks above them.
static func pool(b,plan):
	var box=plan.PIT
	var g
	# Rim of glazed tiles, and walls where the floor drops away.
	for e in [[box.position,Vector2(box.end.x,box.position.y),Vector2(0,1)],[Vector2(box.position.x,box.end.y),box.end,Vector2(0,-1)],[Vector2(box.end.x,box.position.y),box.end,Vector2(-1,0)]]:
		for v in Kit.along([e[0],e[1]],1.6):
			var q=v[0]
			if e[2].x and absf(q.y+86.)<2.1:continue
			var deep=-b.area.height(q+e[2]*1.2)
			g=Kit.cast(b,q,atan2(e[2].x,e[2].y))
			g.box(Vector3(0,.07,0),Vector3(v[3],.18,.7),"b9bab0" if int(v[2])%3 else "4b7a86")
			if deep>.15:
				g.box(Vector3(0,-deep*.5,.3),Vector3(v[3],deep+.1,.16),"86a6a4")
				g.box(Vector3(0,-.18,.4),Vector3(v[3],.14,.05),"4b7a86")
			if deep>.4:b.low(q+e[2]*.3,atan2(e[2].x,e[2].y),Vector2(v[3]*.5,.2))
	# Lane lines and the drain in the deepest part.
	for j in 4:
		for v in Kit.along([[-1,-91+j*3.4],[21,-91+j*3.4]],1.5):
			if absf(v[0].y+86.)<.9:continue
			Kit.cast(b,v[0],v[1],b.area.height(v[0])).box(Vector3(0,.03,0),Vector3(v[3]*.94,.04,.16),"3f6b78")
	Kit.hard(b,Vector2(11,-80),0.,b.area.height(Vector2(11,-80))).box(Vector3(0,.04,0),Vector3(1.6,.05,1.),"26292a")
	for i in 7:
		for j in 4:
			var q=Vector2(1.6+i*2.9+.2*sin(i*3.+j),-92.2+j*3.9+(.5 if j>1 else 0.))
			if absf(q.y+86.)<1.7 or q.distance_to(Vector2(9,-86))<2.6 or Kit.wear(q,4.)<.16 or not box.grow(-1.2).has_point(q):continue
			bed_at(b,q,PI*.5+.2*(Kit.wear(q)-.5)+(PI if j%2 else 0.),(i+j*2)%3)
			if (i+j)%2:lay(b,"stand %d"%(j%2),func(g2):stand(g2,j%2),q+Vector2(.8,.5),i)
	# Frames of the roof: three bents stand, one has folded into the water line.
	for k in 4:
		var x=-6.+k*10.
		g=Kit.hard(b,Vector2(x,-86))
		for s in [-1,1]:
			var z=s*10.6
			g.box(Vector3(0,2.,z),Vector3(.3,4.,.3),"7f8d90")
			b.wall(Vector2(x,-86+z),0.,Vector2(.2,.2))
		if k==2:
			P.truss(g,Vector3(0,3.9,-10.6),Vector3(2.4,.4,-4.6),.6,6,"7f8d90",.05)
			continue
		P.truss(g,Vector3(0,4.,-10.6),Vector3(0,5.4,0),.6,8,"7f8d90",.05)
		P.truss(g,Vector3(0,5.4,0),Vector3(0,4.,10.6),.6,8,"7f8d90",.05)
	for v in [[-3,-97.4],[8,-97.4],[18,-97.4]]:
		g=Kit.cast(b,Vector2(v[0],v[1]))
		for i in 4:g.box(Vector3((i-1.5)*1.7,1.3,0),Vector3(1.64,2.6,.16),["b4b4a8","a9aaa0","4b7a86","b4b4a8"][i])
		b.wall(Vector2(v[0],v[1]),0.,Vector2(3.4,.16))
	Kit.words(b,Vector2(-8.4,-86),PI*.5,"SHALLOW",RED,1.1)
	Kit.words(b,Vector2(8,-75.4),0.,"HYDROTHERAPY",Kit.PAINT,1.3)
	Kit.ramp(b,Vector2(26.6,-79),PI*.5,3.4,1.8,.5)

# ---- triage camp -----------------------------------------------------------
static func tent(b,p,yaw,tint,long=6.):
	Kit.tunnel(b,p,yaw,long,4.2,tint)

static func camp(b):
	# Rows of bays all over; the camp was set up across them.
	for v in [[-134.5,-92.6,0,6,.5],[-114.4,-92.6,0,5,.6],[-126,-63.8,PI,8,.12],[-120,-47.6,PI,5,.6],[-86,-111,.12,9,.5]]:Kit.parking(b,Vector2(v[0],v[1]),v[2],v[3],v[4])
	for v in [[-124.4,-97.8,.0],[-106,-72,PI],[-146,-70,0.],[-106,-60,PI]]:Kit.arrow(b,Vector2(v[0],v[1]),v[2])
	for v in [[-138.6,-85,0,"b98a80"],[-131,-85,0,"b98a80"],[-138.6,-73.6,0,"b98a80"],[-119,-85,0,"b9ad7c"],[-111.4,-85,0,"b9ad7c"],[-115,-73.4,0,"b9ad7c"],[-132,-55.6,PI*.5,"94a888"]]:tent(b,Vector2(v[0],v[1]),v[2],v[3])
	for v in [[-134.8,-79.2,"RED",RED],[-115,-79.2,"YELLOW",Kit.YELLOW],[-121,-55.4,"GREEN","6f8f5e"]]:Kit.words(b,Vector2(v[0],v[1]),0.,v[2],v[3],2.4)
	# Beds queue from the gate to the tents.
	for i in 9:
		var q=Vector2(-125.2+.5*sin(i*2.),-66.-i*2.9)
		if b.open(q,[.95,.4],0.,.5) and i!=4:bed_at(b,q,.2*sin(i*4.),i%3)
	for v in [[-128.6,-70],[-121.4,-76],[-128.4,-84]]:
		if b.open(Vector2(v[0],v[1]),[1.3,.3],0.,.3):lay(b,"screen",func(g):screen(g,1),Vector2(v[0],v[1]),PI*.5)
	Kit.chain(b,[[-108,-48],[-126,-39],[-137,-44]],[[14,6]],true,.4)
	Kit.chain(b,[[-104.6,-68],[-103.6,-90],[-111,-101],[-126,-112],[-142,-100],[-144.6,-90]],[[12,7],[52,6]],true,.3)
	Kit.jersey(b,[[-106,-44],[-114,-46]])
	Kit.tape(b,[[-122.6,-68],[-122.6,-74],[-122.2,-82],[-122.6,-90]])
	Kit.booth(b,Vector2(-101,-42.6),PI*.5,5.,.9,"PARKING")
	Kit.pylon(b,Vector2(-108.6,-50),.3,"TRIAGE","hospital",5.)
	for v in [[-139,-51.6,2.6],[-101.4,-78,1.4],[-144.8,-64,1.2]]:Kit.island(b,Vector2(v[0],v[1]),0. if v[2]>2. else PI*.5,Vector2(v[2],1.),1)
	Kit.manhole(b,Vector2(-120,-70))

# ---- nurses' homes ---------------------------------------------------------
# Washing lines across a ball court. On the sheets, one letter each: STAY OUT.
static func homes(b):
	var text="STAY OUT"
	var a=Vector2(-13,-120.6)
	var c=Vector2(13,-119.6)
	for q in [a,c]:
		Kit.hard(b,q).rod(Vector3.ZERO,Vector3(0,3.6,0),.09,Kit.STEEL,1.,6)
		b.wall(q,0.,Vector2(.12,.12))
	var g=Kit.hard(b,a)
	g.rod(Vector3(0,3.5,0),Vector3(13,2.9,.5),.02,Kit.DARK,1.,3)
	g.rod(Vector3(13,2.9,.5),Vector3(26,3.5,1.),.02,Kit.DARK,1.,3)
	for i in 8:
		if text[i]==" ":continue
		var u=(i+.8)/8.6
		var q=a.lerp(c,u)
		var y=3.4-.6*(1.-absf(u*2.-1.))
		g=Kit.cast(b,q)
		g.box(Vector3(0,y-.95,0),Vector3(2.3,1.9,.05),["c9c9bf","bcc3bd","cdc7b4"][i%3],Vector3(.05*sin(i*2.),0,.03*sin(i*3.)))
		plate(b,Vector3(q.x,y-.95,q.y+.05),text[i],"7a2c24",.02)
	Kit.chain(b,[[-12,-109],[-12,-121.6],[12,-121.4],[12,-108.6],[-12,-109]],[[4,3],[24,4],[44,3],[58,4]],false)
	Kit.brick(b,[[-42,-136],[-24,-129.6],[-4,-125]],[[10,5],[28,4]])
	Kit.brick(b,[[12,-131],[30,-131.6],[50,-125]],[[8,4],[30,5]])
	Kit.parking(b,Vector2(-34,-112),.1,5,.5)
	Kit.parking(b,Vector2(38,-120),.18,4,.4)
	Kit.kerb(b,[[18,-122],[52,-114],[50,-104],[20,-110],[18,-122]],[[30,4]])
	for v in [[-22,-122,2.4,2],[24,-104,2.,1]]:Kit.island(b,Vector2(v[0],v[1]),0.,Vector2(v[2],1.1),v[3])

# ---- cold store ------------------------------------------------------------
static func reefer(b,p,yaw,burst=false):
	var g=Kit.cast(b,p,yaw)
	g.box(Vector3(0,1.9,0),Vector3(8.4,2.6,2.5),"b7bab4")
	for k in 9:g.box(Vector3(k*.98-3.92,1.9,1.26),Vector3(.06,2.4,.05),"a0a49f")
	g.box(Vector3(0,1.1,1.28),Vector3(8.3,.3,.03),"3c8783")
	g.box(Vector3(0,3.24,0),Vector3(8.3,.08,2.4),"9fa39d")
	g.box(Vector3(-4.6,2.3,0),Vector3(.9,1.7,2.1),"8b9092")
	for k in 4:g.box(Vector3(-5.06,1.8+k*.3,0),Vector3(.04,.14,1.7),Kit.DARK)
	g=Kit.hard(b,p,yaw)
	for x in [2.,3.2]:
		for s in [-1,1]:g.rod(Vector3(x,.5,s*.8),Vector3(x,.5,s*1.2),.48,"26292a",1.,12)
	g.box(Vector3(-2.6,.45,0),Vector3(.2,.9,1.4),Kit.DARK)
	b.wall(p,yaw,Vector2(4.9,1.3))
	# Doors stand open where the dead were carried in.
	for s in [-1,1]:
		var old=Kit.turned(g,Vector3(4.2,1.9,s*1.2),(-.4 if not burst else .5)*s)
		g.box(Vector3(.6,0,0),Vector3(1.2,2.5,.08),"aab0ab")
		g.frame=old
	g.box(Vector3(4.22,1.9,0),Vector3(.04,2.3,2.2),"171c1e")

static func body(g,n):
	g.solid(Vector3(0,.2,0),Vector3(1.9,.36,.56),["2f3336","a9a797","3b4a4c"][n%3],.7,Vector3(0,.06*n,0),8)
	for x in [-.4,.4]:g.box(Vector3(x,.26,0),Vector3(.06,.3,.56),"77736a")
	g.box(Vector3(.8,.36,0),Vector3(.16,.02,.12),Kit.YELLOW)

static func cold(b):
	# Six cooling trailers side by side; the rows of bags outside grew longer.
	for i in 5:reefer(b,Vector2(80.+i*7.4,-121.4-1.4*i),PI*.5,i==3)
	for i in 6:
		for j in 6:
			var q=Vector2(82.+i*3.4+.2*sin(j*2.+i),-109.6+j*1.5-.5*i)
			if (i==3 or j==3) or Kit.wear(q,5.)<.12 or not b.open(q,[.95,.3],0.,.1):continue
			lay(b,"body %d"%((i*2+j)%3),func(g):body(g,i*2+j),q,.06*sin(i*5.+j))
	Kit.words(b,Vector2(104,-94.6),0.,"NO ENTRY",RED,1.8)
	Kit.hatch(b,Vector2(92,-131.6),-.1,Vector2(7.,1.8),Kit.YELLOW)
	Kit.palisade(b,[[62,-100],[76,-82],[92,-55.4]],[[12,6],[38,5]])
	Kit.palisade(b,[[74,-129],[82,-133.6],[104,-137.4],[121,-125],[126.6,-112],[127,-98],[116,-77.6]],[[16,6],[42,5],[62,6],[84,5]])
	Kit.slide(b,Vector2(69.6,-91.6),2.4,6.)
	Kit.booth(b,Vector2(74.6,-99.),1.,4.6,.85,"COLD STORE")
	# Incinerator: brick flue with a steel collar, still warm.
	var p=Vector2(118.6,-88)
	var g=Kit.cast(b,p)
	g.box(Vector3(0,1.6,0),Vector3(5.4,3.2,4.2),"8f8a80")
	g.box(Vector3(0,3.3,0),Vector3(5.8,.24,4.6),"77796f")
	g.box(Vector3(-1.,1.1,2.14),Vector3(1.6,1.6,.1),"3a2f2b")
	g.box(Vector3(-1.,.9,2.2),Vector3(1.1,.7,.05),"c4622a")
	b.shells.at(Vector3(p.x,0,p.y))
	for k in 7:b.shells.solid(Vector3(1.,4.+k*1.5,-.4),Vector3(2.2-.12*k,1.5,2.2-.12*k),["80503f","774a3a"][k%2],.96,Vector3.ZERO,12)
	b.shells.at()
	g=Kit.hard(b,p)
	for y in [4.2,8.4,12.6,14.4]:P.ring(g,Vector3(1.,y,-.4),1.16-.055*(y-4.)*.9,.08,Kit.DARK,14)
	P.ladder(g,Vector3(1.,3.4,.85),Vector3(1.,14.,.2),.5,20,Kit.STEEL)
	for y in [13.,13.6]:P.ring(g,Vector3(1.,y,-.4),.82,.1,"b9b4a4" if y<13.5 else RED,14)
	b.wall(p,0.,Vector2(2.8,2.2))
	# Reagent tanks behind a bund. One has split and eaten the ground.
	for i in 3:
		var q=Vector2(119.6+i*3.4,-109.4+i*.5)
		if i==2:q=Vector2(121.4,-105.4)
		g=Kit.cast(b,q)
		g.solid(Vector3(0,1.7,0),Vector3(2.7,3.2,2.7),["a4aaa4","989e98","8b8f76"][i],1.,Vector3(0,0,.08 if i==2 else 0.),14)
		g.solid(Vector3(0,3.4,0),Vector3(2.7,.4,2.7),"858b86",.5,Vector3(0,0,.08 if i==2 else 0.),14)
		g.box(Vector3(0,1.9,1.36),Vector3(1.,.7,.04),Kit.YELLOW)
		b.wall(q,0.,Vector2(1.3,1.3))
	Base.bund(b,Rect2(115.6,-112.6,11.4,10.4))
	var spill=Geo.new()
	for k in 9:
		var a=k*1.9
		spill.solid(Vector3(cos(a)*(.5+.28*k),.03,sin(a)*(.4+.2*k)),Vector3(2.4-.16*k,.03,1.9-.12*k),Color(ACID).darkened(.12+.05*(k%3)),.9,Vector3(0,k,0),10)
	var node=spill.build(b.arena)
	node.material_override=Kit.lit()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position=Vector3(118.4,0,-104.4)

# ---- landing deck ----------------------------------------------------------
# Stretchers wait along the approach lights in two neat rows. Nobody came.
static func deck(b,plan):
	var p=plan.PAD
	var g=Kit.cast(b,p)
	P.ring(g,Vector3(0,.03,0),8.4,.12,Kit.YELLOW,28)
	P.ring(g,Vector3(0,.03,0),6.4,.1,Kit.PAINT,24)
	for s in [-1,1]:g.box(Vector3(s*1.7,.03,0),Vector3(.8,.02,5.),Kit.PAINT)
	g.box(Vector3(0,.03,0),Vector3(2.8,.02,.8),Kit.PAINT)
	Kit.kerb(b,[[104,-32],[124,-32],[124,-12],[104,-12],[104,-32]],[[10,5],[30,5],[50,5],[70,5]],"b1a368")
	var glow=Geo.new()
	for k in 12:
		var q=Vector2.from_angle(k*TAU/12.)*9.3
		g.solid(Vector3(q.x,.08,q.y),Vector3(.4,.16,.4),Kit.DARK,.8,Vector3.ZERO,8)
		if k%3:glow.solid(Vector3(q.x,.2,q.y),Vector3(.22,.12,.22),"7fc48f",.6,Vector3.ZERO,8)
	var node=glow.build(b.arena)
	node.material_override=Kit.lit()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position=Vector3(p.x,0,p.y)
	for s in [-1,1]:
		for k in 7:
			var q=Vector2(p.x+s*3.,-37.6-k*2.7)
			if Kit.wear(q,3.)<.12 or not b.open(q,[.95,.4],0.,.3):continue
			bed_at(b,q,.12*sin(k*3.)+(PI if s>0 else 0.),(k+int(s>0))%3)
			if k%2:lay(b,"stand %d"%(k%2),func(g2):stand(g2,k%2),q+Vector2(s*1.5,.2),k)
	Kit.tactile(b,Vector2(p.x,-35),Vector2(p.x,-56))
	Kit.words(b,Vector2(p.x,-3.4),0.,"MAX 6000 KG",Kit.PAINT,1.3)
	Kit.chain(b,[[95,-46],[108,-55],[126,-58.6],[136,-53]],[[16,6],[34,6]],true,.2)
	Kit.chain(b,[[95.4,-40],[95,-14],[94,4]],[[10,6],[34,6]],true,.2)
	Kit.hoarding(b,[[132,-46],[131.4,-30],[134,-14],[146,-6]],[[8,5],[32,5]],"50655f")
	# Windsock.
	g=Kit.hard(b,Vector2(98.4,-33.4))
	g.rod(Vector3.ZERO,Vector3(0,5.4,0),.08,Kit.STEEL,1.,6)
	for k in 5:g.solid(Vector3(-.5-k*.52,5.1-.07*k*k,.1*k),Vector3(.6,.6-.07*k,.6-.07*k),RED if k%2 else "c9c6b8",.9,Vector3(0,0,PI*.5+.14*k),8)
	b.wall(Vector2(98.4,-33.4),0.,Vector2(.12,.12))
	Kit.parking(b,Vector2(104,3.4),0.,5,.5)
	Kit.arrow(b,Vector2(98,-8),PI)

# ---- pharmacy street -------------------------------------------------------
# The queue is still there without the people: rails, cases, chairs, one shoe
# after the other up to the shutter.
static func street(b):
	var line=[Vector2(-50,43.4),Vector2(-20,45.6),Vector2(-21,50.4),Vector2(-49,49.6),Vector2(-50,54.4),Vector2(-24,56.6)]
	for i in 5:
		if i%2:continue
		for s in [-1,1]:
			for v in Kit.along([line[i]+Vector2(0,s*1.5),line[i+1]+Vector2(0,s*1.5)],2.6):
				if Kit.wear(v[0],2.)<.24 or not b.open(v[0],[1.2,.2],v[1],.0):continue
				var g=Kit.hard(b,v[0],v[1]+.06*sin(v[2]))
				for y in [.35,1.05]:g.rod(Vector3(-1.2,y,0),Vector3(1.2,y,0),.035,Kit.STEEL,1.,4)
				for k in 7:g.rod(Vector3(k*.38-1.14,.35,0),Vector3(k*.38-1.14,1.05,0),.016,Kit.STEEL,1.,3)
				for x in [-1.1,1.1]:g.box(Vector3(x,.18,0),Vector3(.06,.36,.6),Kit.STEEL)
				b.low(v[0],v[1],Vector2(1.2,.1))
	for v in Kit.along(line,1.9):
		var n=int(Kit.wear(v[0],8.)*9.)
		var q=v[0]+Vector2(0,.5*sin(v[2]*2.))
		if not b.open(q,[.4,.3],0.,.05):continue
		match n:
			0,1:b.put(["bag"],q,v[2])
			2,3:
				var g=Kit.hard(b,q,v[2])
				P.suitcase(g,Vector3(0,.05,0),["6a4a3c","4b5e6a","7a6a3e"][int(v[2])%3])
			4:b.put(["wheelchair"],q,v[1]+PI*.5)
			5,6:Kit.cast(b,q,v[2]).box(Vector3(0,.02,0),Vector3(.3,.02,.24),"c9c4b0")
	Kit.zebra(b,Vector2(-46,28),-.25,7.,3.6)
	Kit.zebra(b,Vector2(9,38),PI*.5,6.,3.4)
	Kit.words(b,Vector2(-35,36.6),0.,"PHARMACY  1 PER FAMILY",RED,1.2)
	for v in [[-46,60],[-12,54],[-53,46]]:Kit.island(b,Vector2(v[0],v[1]),.05,Vector2(1.9,1.),1)
	Kit.bollards(b,Vector2(-64,55),Vector2(-60,55),1.9)
	Kit.bollards(b,Vector2(-60.4,30.6),Vector2(-54.4,30.4),2.)
	Kit.hoarding(b,[[-92,30],[-76,33.6],[-71,46]],[[6,4],[24,4]])
	Kit.parking(b,Vector2(-82,50),.1,4,.5)
	Kit.pylon(b,Vector2(-9,37.4),-.3,"PHARMACY","pharmacy",4.8)
	Kit.brick(b,[[-104,88],[-92,86],[-76,80.6],[-56,80.4]],[[8,5],[30,5]],false,"85705c")
	# Bus shelter on the boulevard, with the bus lane painted out.
	var p=Vector2(-14,36.4)
	var g=Kit.hard(b,p)
	for x in [-2.4,0.,2.4]:g.box(Vector3(x,1.3,-.7),Vector3(.1,2.6,.1),Kit.STEEL)
	g.box(Vector3(0,2.66,0),Vector3(5.6,.12,2.),"4b5f66")
	for s in [-1,1]:g.box(Vector3(s*1.2,1.4,-.7),Vector3(2.2,1.8,.04),Kit.GLASS[int(s>0)])
	g.box(Vector3(0,.5,-.3),Vector3(4.2,.1,.5),"8a7354")
	b.wall(p+Vector2(0,-.6),0.,Vector2(2.7,.3))
	Kit.words(b,Vector2(-2,32.2),-.03,"BUS",Kit.PAINT,1.6)

# ---- chapel garden ---------------------------------------------------------
# The one old corner. People pinned photographs along the wall and lit candles.
static func garden(b):
	Pine.chapel(b,Vector2(98,43.6),0.)
	Kit.brick(b,[[40.6,40],[41.4,48],[56,62],[62,66.4]],[[10,5]])
	Kit.brick(b,[[50,25],[76,19.4],[96,17.4],[124,15.6]],[[8,5],[34,6],[62,5]])
	Kit.brick(b,[[126,60],[136.4,40],[136,16]],[[14,5],[36,5]])
	var wall_=[[70.6,58.4],[92.6,63]]
	var glow=Geo.new()
	var mid=Vector2(81.6,60.7)
	for v in Kit.along(wall_,2.2):
		if absf(v[2]-11.)<1.6:continue
		b.own(v[0])
		b.shells.at(Vector3(v[0].x,0,v[0].y),v[1])
		b.shells.box(Vector3(0,1.,0),Vector3(v[3],2.,.4),"7f7a6d")
		b.shells.at()
		var g=Kit.cast(b,v[0],v[1])
		g.box(Vector3(0,2.06,0),Vector3(v[3],.14,.56),"a5a49b")
		for i in 6:
			for j in 3:
				if Kit.wear(Vector2(v[2]+i,j),5.)<.25:continue
				g.box(Vector3((i-2.5)*.34,.75+j*.42,.22),Vector3(.24,.3,.02),["cfc7ae","b9b4a0","a9b0a8","c4b088"][(i+j*3)%4],Vector3(0,0,.12*sin(i*3.+j)))
		for i in 7:
			var q=v[0]+Vector2((i-3)*.32,.55+.22*(i%3)).rotated(-v[1])
			g=Kit.cast(b,q)
			g.solid(Vector3(0,.12,0),Vector3(.12,.24,.12),"d6cfb6",1.,Vector3.ZERO,6)
			if i%2:glow.solid(Vector3(q.x-mid.x,.31,q.y-mid.y),Vector3(.07,.16,.07),"ffc46a",.1,Vector3.ZERO,5)
		b.wall(v[0],v[1],Vector2(v[3]*.5,.22))
	var node=glow.build(b.arena)
	node.material_override=Kit.lit()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position=Vector3(mid.x,0,mid.y)
	# Fountain, dry.
	var g=Kit.cast(b,Vector2(62,40.6))
	for r in 2:P.ring(g,Vector3(0,.3+.05*r,0),2.2-.2*r,.24,"a5a49b",16)
	g.solid(Vector3(0,.12,0),Vector3(4.,.1,4.),"6f7a72",1.,Vector3.ZERO,16)
	g.solid(Vector3(0,.9,0),Vector3(.7,1.6,.7),"9c9b92",.6,Vector3.ZERO,10)
	g.solid(Vector3(0,1.7,0),Vector3(1.8,.24,1.8),"a5a49b",1.3,Vector3.ZERO,14)
	b.low(Vector2(62,40.6),0.,Vector2(2.1,2.1))

# ---- edges -----------------------------------------------------------------
# Where a road leaves the district: blast walls, a booth, a painted order.
static func checkpoint(b,v):
	var near=b.area.near_road(v,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var out=1. if b.area.inside(near.p+Vector2(0,-7).rotated(-yaw)) else -1.
	for s in [-1,1]:
		var a=off(near.p,yaw,s*(near.half+.4),out*1.)
		var c=off(near.p,yaw,s*(near.half+6.4),out*1.)
		Kit.jersey(b,[a,c])
		Kit.jersey(b,[off(near.p,yaw,s*1.8-1.2,out*(3.4 if s<0 else 7.)),off(near.p,yaw,s*1.8+1.2,out*(3.4 if s<0 else 7.))])
	var q=off(near.p,yaw,near.half+2.6,-out*2.6)
	if b.open(q,[1.2,1.1],yaw,.2):Kit.booth(b,q,yaw+(PI if out>0 else 0.),4.,1.1,"QUARANTINE")
	Kit.hatch(b,off(near.p,yaw,0,-out*5.),yaw,Vector2(near.half-.4,1.2),Kit.YELLOW)

# A city block beyond the fence: a slab of flats or offices with window bands.
static func tower_block(g,n,floors):
	var tint=[Color("8f8e89"),Color("a0958a"),Color("7f8a8f"),Color("998d7d")][n%4]
	var w=9.+n%3*2.
	var h=floors*2.9+.6
	g.box(Vector3(0,h*.5,0),Vector3(w,h,8.),tint)
	for f in floors:
		for s in [-1,1]:
			g.box(Vector3(0,f*2.9+1.9,s*4.02),Vector3(w-.8,1.2,.06),Color("33434a").darkened(.1*(f%2)))
			g.box(Vector3(s*w*.5,f*2.9+1.9,0),Vector3(.06,1.2,7.),"33434a")
		for k in int(w/1.5):
			if (k*3+f*5+n)%7==0:g.box(Vector3((k+.5)*1.5-w*.5,f*2.9+1.9,4.06),Vector3(1.2,1.15,.04),"a78a5d")
			g.box(Vector3(k*1.5-w*.5+.4,f*2.9+1.9,4.08),Vector3(.18,1.3,.06),tint.lightened(.08))
	g.box(Vector3(0,h+.05,0),Vector3(w-.5,.12,7.5),"7c7e79")
	for s in [-1,1]:
		g.box(Vector3(0,h+.25,s*4.),Vector3(w,.6,.2),tint.lightened(.1))
		g.box(Vector3(s*w*.5,h+.25,0),Vector3(.2,.6,8.),tint.lightened(.06))
	Kit.unit(g,Vector3(-w*.2,h+.1,-1.),1.3)
	g.box(Vector3(w*.25,h+.8,1.),Vector3(2.4,1.5,2.4),tint.darkened(.1))

static func edge(b):
	var land=b.area.shapes[0]
	var taken=[]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if b.area.inside((a+c)*.5+out*2.):out=-out
		var kind=int(Kit.wear(a,1.3)*4.)
		var garden=b.area.district((a+c)*.5).name=="CHAPEL GARDEN"
		var line=[a+out*.4,c+out*.4]
		var gaps=[]
		for e in b.area.entries:
			var u=(e-a).dot(way)
			if (e-a-way*u).length()<9.:gaps.append([u,6.])
		if garden:Kit.brick(b,line,gaps,true)
		elif kind==0:Kit.hoarding(b,line,gaps,"5b6a6c")
		elif kind==1:Kit.chain(b,line,gaps,true,.75)
		elif kind==2:Kit.jersey(b,line,gaps)
		else:Kit.palisade(b,line,gaps)
		# The next street of the city. Low towards the camera, tall behind.
		for row in 2:
			var n=maxi(1,int(a.distance_to(c)/13.))
			for k in n:
				var p=a+way*(k+.5)*a.distance_to(c)/n+out*(11.+row*13.)
				if b.area.edge_gap(p)<7.5+row*9. or Pine.tarred(b,p) or b.area.road_gap(p)<6. or taken.any(func(v):return v.distance_to(p)<12.4):continue
				taken.append(p)
				var v=int(Kit.wear(p,2.7)*8.)
				var floors=1+row if out.y>.25 else 2+v%4+(1 if out.y<-.4 else 0)
				lay(b,"block %d %d"%[v%6,floors],func(g):tower_block(g,v%6,floors),p,-way.angle() if out.y<0. else -way.angle()+PI,"cast")
