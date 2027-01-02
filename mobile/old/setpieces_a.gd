extends RefCounted
# The big moments of regions 0 to 10. The frame is setpiece.gd.
# In the metres of a piece x runs to the right and z towards the camera.
const Frame=preload("res://old/setpiece.gd")
const P=preload("res://old/landmark_parts.gd")
const Geo=preload("res://old/geometry.gd")
const Props=preload("res://old/street_props.gd")
const Rail=preload("res://old/area_rail_parts.gd")
const IRON="3d3b3a"
const STEEL="6f726f"
const RUST="7b4a30"
const STONE="8f887c"
const SOOT="2b2626"
static var BOOK={0:Tower,1:Lids,2:Bottles,3:Crystal,4:Display,5:Fence,6:Ladle,7:Fuel,8:Box,9:Wagon,10:Cars}

# 0 Dead Suburb: the old water tower. One leg goes, it falls across the green
# and what was in it sweeps everything along.
class Tower:
	extends Frame.Piece
	var body
	var tank
	var torn
	var wave
	var shade
	var mark
	var leak=0.
	func _init():
		SITES=[[-25.5,-6,15],[6,-19.5,330],[12,24,0]]
		ROOM=[[0,0,2.2,2.2],[8.6,0,3.4,2.6]]
		WARN=1.8
		WIDE=6.
		HARM=[[9.4,0],[17.,0]]
		FILM=[.7,1.12,1.7,2.4]
	func build():
		for x in [-1.6,1.6]:
			for z in [-1.6,1.6]:
				k.model(func(g):
					g.solid(Vector3(0,.2,0),Vector3(1.,.42,1.),STONE,.8,Vector3.ZERO,8)
					g.box(Vector3(0,.44,0),Vector3(.5,.1,.5),IRON),Vector3(x,0,z))
				if x<0. or z<0.:k.wall(x,z,.26,.26)
		# It turns over the two feet on the side of the bad leg.
		body=Node3D.new()
		k.root.add_child(body)
		body.position=Vector3(1.6,.3,0)
		k.model(legs,Vector3(-1.6,-.3,0),Geo.Paint.RIG,body)
		tank=k.model(vessel,Vector3(-1.6,-.3,0),Geo.Paint.RIG,body)
		torn=k.model(burst_open,Vector3(-1.6,-.3,0),Geo.Paint.RIG,body)
		torn.visible=false
		wave=k.river(9.4,0,17.,4.4,true)
		k.trigger(1.6,1.6,.46,.46,func(g):
			g.box(Vector3(0,.7,0),Vector3(.62,1.1,.62),"9c3b2a")
			P.hazard(g,Vector3(0,.72,.33),.6,.4,4)
			for y in [.24,1.2]:g.box(Vector3(0,y,0),Vector3(.8,.12,.8),"6b3226")
			for i in 5:g.solid(Vector3(sin(i*2.)*.5,.1,cos(i*2.)*.5),Vector3(.3,.14,.24),RUST,.6,Vector3(0,i,0),5))
	func legs(g):
		var tint="8b9088"
		for x in [-1.,1.]:
			for z in [-1.,1.]:g.rod(Vector3(x*1.6,.4,z*1.6),Vector3(x*1.25,6.1,z*1.25),.13,tint,.85,7)
		for lv in 3:
			var y=.5+lv*1.85
			var a=1.6-.35*(y-.4)/5.7
			var c=1.6-.35*(y+1.45)/5.7
			for i in 4:
				var d=Vector2.from_angle(PI*.25+i*PI*.5)*1.4142
				var e=Vector2.from_angle(PI*.25+(i+1)*PI*.5)*1.4142
				g.rod(Vector3(d.x*c,y+1.85,d.y*c),Vector3(e.x*c,y+1.85,e.y*c),.07,tint,1.,5)
				g.rod(Vector3(d.x*a,y,d.y*a),Vector3(e.x*c,y+1.8,e.y*c),.035,RUST if (i+lv)%3==0 else "767b75",1.,4)
				g.rod(Vector3(e.x*a,y,e.y*a),Vector3(d.x*c,y+1.8,d.y*c),.035,"767b75",1.,4)
		g.solid(Vector3(0,6.2,0),Vector3(4.6,.16,4.6),"6d726c",1.,Vector3.ZERO,14)
		P.ring(g,Vector3(0,6.95,0),2.42,.035,"767b75",16)
		for i in 16:g.rod(Vector3(cos(i*TAU/16.)*2.42,6.2,sin(i*TAU/16.)*2.42),Vector3(cos(i*TAU/16.)*2.42,6.95,sin(i*TAU/16.)*2.42),.025,"767b75",1.,4)
		P.ladder(g,Vector3(-.4,.4,1.75),Vector3(-.4,6.2,1.45),.5,17,"767b75")
		g.rod(Vector3(0,.2,0),Vector3(0,6.2,0),.17,"7d8279",1.,8)
	func vessel(g):
		var c="a9b2a6"
		g.solid(Vector3(0,6.7,0),Vector3(4.,.9,4.),Color(c).darkened(.18),1.1,Vector3.ZERO,16)
		g.solid(Vector3(0,8.3,0),Vector3(4.4,2.5,4.4),c,1.,Vector3.ZERO,16)
		for y in [7.2,8.2,9.2]:g.solid(Vector3(0,y,0),Vector3(4.5,.1,4.5),Color(c).darkened(.24),1.,Vector3.ZERO,16)
		g.solid(Vector3(0,10.1,0),Vector3(4.7,1.2,4.7),"8d4a38",.12,Vector3.ZERO,16)
		g.solid(Vector3(0,10.8,0),Vector3(.4,.4,.4),IRON,.6,Vector3.ZERO,7)
		for i in 14:
			var a=i*TAU/14.
			g.box(Vector3(cos(a)*2.22,8.9-.4*sin(i*3.)*.5,sin(a)*2.22),Vector3(.05,.7+.6*absf(sin(i*2.)),.16),RUST,Vector3(0,-a,0))
		g.box(Vector3(0,8.4,2.24),Vector3(2.3,.9,.05),"d8d2bd")
		for i in 4:g.box(Vector3(i*.5-.75,8.4,2.27),Vector3(.3,.5,.03),"5c4636")
	func burst_open(g):
		var c="a9b2a6"
		for i in 15:
			if i in [4,9,10]:continue
			var a=i*TAU/15.
			var out=1.+.25*absf(sin(i*2.3))
			g.box(Vector3(cos(a)*2.15*out,8.+.3*sin(i*1.7),sin(a)*2.15*out),Vector3(.08,2.5+.7*sin(i*3.),.94),Color(c).darkened(.1*(i%3)),Vector3(.24*sin(i*2.),-a,-.32*(out-1.)*3.))
		g.solid(Vector3(0,6.7,0),Vector3(4.,.7,3.4),Color(c).darkened(.24),1.1,Vector3(.1,0,.08),14)
		g.solid(Vector3(.9,10.5,.4),Vector3(4.4,1.,3.6),"8d4a38",.2,Vector3(.5,.2,.5),12)
	func idle(g,dt):
		leak-=dt
		body.rotation.z=.006*sin(g.run_time*1.7)
		if leak<=0.:
			leak=.16
			g.particle(k.spot(Vector3(1.9,6.6,1.)),Vector3(0,-1.,0),.05,"cfe4e8",.9,true)
	func struck(_g):body.rotation.z=-.03
	func warn(g,t,dt):
		var u=t/WARN
		if not shade:
			shade=k.shadow(g,k.p(5.4,0),Vector2(1.,1.4))
			mark=k.cracks(g,k.p(9.4,0),3.4)
			k.arrows(g,k.p(12.,0),k.p(25.,0),4.,"8fc3d6")
			k.hear(g,"far_hull",k.at,-3.,1.25)
			k.hear(g,"sign_creak",k.at,-4.,.7)
		if on(t,dt,.9):k.hear(g,"metal",k.at,-5.,.6)
		if on(t,dt,1.3):k.hear(g,"sign_creak",k.at,-1.,.5)
		body.rotation.z=-.11*u*u-.012*sin(t*16.)*u
		shade.scale=Vector3(1.5+4.6*u,1.,1.5+1.2*u)
		k.crack(mark,u)
		k.tremble(g,k.at,.3+.5*u)
		if randf()<dt*22.:
			var v=k.spot(Vector3(1.6+randf(),6.+randf()*2.,randf_range(-1.4,1.4)))
			g.particle(v,Vector3(randf()*1.4,0,0),.08,"cfe4e8",1.,true)
		if randf()<dt*9.:k.crumbs(g,k.spot(Vector3(1.6,1.,randf_range(-1.6,1.6))),1)
	func begin(g):
		k.hear(g,"far_branch",k.at,-2.,.6)
		k.hear(g,"wreck",k.at,-3.,.62)
		k.dust(g,k.p(1.6,0),6,1.)
	func run(g,t,dt):
		const DOWN=1.05
		if t<DOWN:
			body.rotation.z=-.11-1.42*pow(t/DOWN,2.3)
			return false
		if on(t,dt,DOWN):
			body.rotation.z=-1.53
			tank.visible=false
			torn.visible=true
			var c=k.p(9.4,0)
			k.thump(g,c,1.25)
			k.hear(g,"fall_metal",c,0.,.6)
			k.hear(g,"wreck",c,0.,.8)
			k.hear(g,"splash",c,0.,.55)
			k.dust(g,c,18,1.7,6.)
			k.spray(g,c,34,1.9)
			k.smash(g,c,3.2,150)
			g.arena.terrain.impact(c,1.1)
			k.strip(g,k.p(2.4,0),k.p(11.4,0),2.3,700,44,9.,"fall")
			k.round_(g,c,4.6,120,14,12.,"shock")
		var u=clampf((t-DOWN)/1.75,0.,1.)
		var far=1.-pow(1.-u,1.7)
		k.flow(g,wave,far,dt)
		if u<1.:
			var x=9.4+17.*far
			k.strip(g,k.p(x-1.4,-3.6),k.p(x-1.4,3.6),1.7,150,16,15.,"wave",k.way(1,0))
			k.wash(g,k.p(x-1.,0),k.way(1,0),3.9,dt)
			if on(t,dt,DOWN+.3) or on(t,dt,DOWN+.9):k.hear(g,"splash",k.p(x,0),-3.,.8)
		var gone=clampf((t-DOWN-1.8)/2.6,0.,1.)
		wave.mat.set_shader_parameter("fade",1.-gone)
		if on(t,dt,DOWN+1.8) and g.op.enabled:
			for x in [11.5,16.,20.5]:g.op.elements.soak(k.p(x,.8*sin(x)),2.4,60.)
		return gone>=1.
	func rest(g):
		body.rotation.z=-1.53
		tank.visible=false
		torn.visible=true
		wave.node.visible=false
		k.block(g,4.6,0,2.6,1.2,0.,true)
		k.block(g,9.5,0,1.9,2.)

# 1 Ground Zero: gas stands in the old main under the street. The covers go up
# one after the other.
class Lids:
	extends Frame.Piece
	const AT=[[-10.,.3],[-5.4,-.4],[-.8,.3],[3.8,-.3],[8.4,.4],[13.,0.]]
	const LAND=[[-11.6,2.6],[-3.4,-3.],[-1.8,3.2],[5.6,2.7],[6.8,-2.8],[15.2,2.2]]
	var lids=[]
	var slabs=[]
	var marks=[]
	func _init():
		SITES=[[-17.2,14,-94],[11,25.4,0],[18.4,25.6,0]]
		ROOM=[[-13.6,2.4,.9,.9]]
		WARN=1.7
		WIDE=5.
		HARM=[[-5.4,1.6],[8.4,1.6]]
		FILM=[.12,.5,1.05,1.75]
	func build():
		for i in AT.size():
			k.model(func(g):
				g.solid(Vector3(0,.02,0),Vector3(1.7,.05,1.7),"4a4a4c",1.,Vector3.ZERO,14)
				g.solid(Vector3(0,.035,0),Vector3(1.24,.05,1.24),"1d1b1d",1.,Vector3.ZERO,14)
				for j in 5:g.box(Vector3(cos(j*2.4)*1.1,.03,sin(j*2.4)*1.1),Vector3(.7,.03,.05),"35322f",Vector3(0,j*1.3,0)),Vector3(AT[i][0],0,AT[i][1]))
			lids.append(k.model(func(g):
				g.solid(Vector3.ZERO,Vector3(1.16,.12,1.16),"5d5652",1.,Vector3.ZERO,14)
				g.solid(Vector3(0,.07,0),Vector3(.9,.04,.9),"77695c",1.,Vector3.ZERO,12)
				for j in 4:g.box(Vector3(0,.1,j*.22-.33),Vector3(.8,.03,.07),"4b4542"),Vector3(AT[i][0],.09,AT[i][1])))
			# The slab over it, broken in two. Hidden in the ground until it goes.
			for s in [-1,1]:
				var n=k.model(func(g):
					g.solid(Vector3.ZERO,Vector3(1.7,.3,2.1),"6f6b72",.94,Vector3(0,.2*s,0),6)
					g.box(Vector3(0,-.16,0),Vector3(1.4,.12,1.7),"5b5148"),Vector3(AT[i][0],-1.,AT[i][1]))
				n.visible=false
				slabs.append(n)
		k.trigger(-13.6,2.4,.5,.5,func(g):
			g.solid(Vector3(0,.12,0),Vector3(1.1,.24,1.1),STONE,.9,Vector3.ZERO,8)
			g.rod(Vector3(0,.2,0),Vector3(0,1.1,0),.17,"9c3b2a",1.,9)
			g.rod(Vector3(-.5,.62,0),Vector3(.5,.62,0),.13,"9c3b2a",1.,9)
			for s in [-1,1]:g.rod(Vector3(s*.44,.62,0),Vector3(s*.54,.62,0),.2,"b85a3a",1.,9)
			P.ring(g,Vector3(0,1.16,0),.3,.045,"d9a13f",12)
			for j in 3:g.rod(Vector3.UP*1.16,Vector3(cos(j*2.1)*.3,1.16,sin(j*2.1)*.3),.03,"d9a13f",1.,4)
			P.hazard(g,Vector3(0,.3,.5),.7,.24,4),1.9)
	func idle(g,dt):
		if randf()<dt*2.4:
			var i=randi()%6
			k.steam(g,k.spot(Vector3(AT[i][0],.2,AT[i][1])),Vector3(0,randf_range(.8,1.6),0),.7,2.,.3)
	func struck(g):k.steam(g,k.spot(Vector3(-13.2,.8,2.4)),g.world(k.way(1,-.4)*3.,1.2),.9,1.,.5)
	func warn(g,t,dt):
		if marks.is_empty():
			for v in AT:marks.append(k.cracks(g,k.p(v[0],v[1]),2.9))
			k.hear(g,"jet",k.at,-5.,.8)
			k.hear(g,"far_boom",k.at,0.,.8)
		var u=t/WARN
		for i in 6:
			var v=clampf(u*1.7-i*.12,0.,1.)
			k.crack(marks[i],v)
			lids[i].position.y=.09+.16*v*absf(sin(t*(31.+i*3.)))
			lids[i].rotation.x=.12*v*sin(t*37.+i)
			if randf()<dt*7.*v:k.steam(g,k.spot(Vector3(AT[i][0],.2,AT[i][1])),Vector3(0,3.2,0),.8,.8,.5,Color("d8c79a"))
			if v>.6 and randf()<dt*9.:g.pyro.flame(k.spot(Vector3(AT[i][0],.15,AT[i][1])),.5)
		if on(t,dt,.35) or on(t,dt,.8) or on(t,dt,1.2):k.hear(g,"metal",k.p(AT[int(t*4.)][0],0),-7.,1.3)
		k.tremble(g,k.at,.3+.7*u)
	func run(g,t,dt):
		for i in 6:
			var s=.3*i
			if on(t,dt,s) or i==0 and t==dt:
				k.boom(g,k.p(AT[i][0],AT[i][1]),.74 if i<5 else 1.1,3. if i<5 else 4.,230,15,"lid%d"%i)
				for j in 5:g.pyro.emit(g.pyro.TONGUE,k.spot(Vector3(AT[i][0],.3+j*.6,AT[i][1])),Vector3(0,2.4+j,0),1.5-.14*j,.6+.07*j,1.,.95,.03*j)
				for n in [slabs[i*2],slabs[i*2+1]]:n.visible=true
		for i in 6:settle(i,t-.3*i)
		return t>3.6
	func settle(i,t):
		if t<=0.:return
		var a=Vector3(AT[i][0],.1,AT[i][1])
		k.toss(lids[i],a,Vector3(LAND[i][0],.12,LAND[i][1]),8.6+.8*(i%3),t/1.75,Vector3(9.+i,4.,7.),Vector3(.1,i,.06))
		for s in 2:
			var d=-1. if s==0 else 1.
			k.toss(slabs[i*2+s],a,Vector3(AT[i][0]+d*1.75,.14,AT[i][1]+.5*d*sin(i*2.)),1.6,t/.62,Vector3(.4,1.,-1.9*d),Vector3(.1,.4*i,-.42*d))
	func rest(_g):
		for n in slabs:n.visible=true
		for i in 6:settle(i,9.)

# 2 Mercy Clinic: a rack of oxygen. Without their valves the bottles fly.
class Bottles:
	extends Frame.Piece
	const N=8
	var tubes=[]
	var rack
	var burnt
	var ways=[]
	func _init():
		SITES=[[-21,-1.5,0],[-3,-18,0],[-6,16.5,0]]
		ROOM=[[0,0,2.5,1.5]]
		WARN=1.5
		WIDE=5.
		HARM=[[0,2.6],[-2.8,1.]]
		FILM=[.4,.9,1.5,1.98]
	func build():
		rack=k.model(func(g):
			g.box(Vector3(0,.34,0),Vector3(4.2,.16,1.5),"5f6a6c")
			for x in [-1.4,1.4]:
				for s in [-1,1]:P.wheel(g,Vector3(x,.3,s*.8),.3,.2)
			for x in [-2.05,2.05]:
				for z in [-.7,.7]:g.rod(Vector3(x,.4,z),Vector3(x,1.9,z),.05,"d9a13f",1.,6)
			for y in [1.,1.9]:
				for z in [-.7,.7]:g.rod(Vector3(-2.05,y,z),Vector3(2.05,y,z),.04,"d9a13f",1.,6)
			g.box(Vector3(0,2.05,-.1),Vector3(4.4,.07,1.4),"8f9a94",Vector3(.06,0,0))
			g.box(Vector3(0,.72,.74),Vector3(1.8,.42,.05),"d8d2bd")
			g.box(Vector3(-.62,.72,.77),Vector3(.32,.09,.03),"3f8a5c")
			g.box(Vector3(-.62,.72,.77),Vector3(.09,.32,.03),"3f8a5c")
			g.rod(Vector3(-2.05,.4,0),Vector3(-3.,.3,0),.06,IRON,1.,5))
		burnt=k.model(func(g):
			g.box(Vector3(0,.24,0),Vector3(4.,.14,1.5),SOOT,Vector3(.05,.1,.05))
			for i in 7:g.rod(Vector3(sin(i*2.)*1.9,.2,cos(i*2.)*.6),Vector3(sin(i*2.)*2.5,.6+.9*absf(sin(i*3.)),cos(i*2.)*1.2),.045,"4a3b33",1.,5)
			g.solid(Vector3(.6,.34,.1),Vector3(2.,.3,1.),"3a3230",.6,Vector3(.1,.4,0),7))
		burnt.visible=false
		k.wall(-.3,0,1.9,.75)
		for i in N:
			tubes.append(k.model(func(g):
				var c=["d6d8d0","3f8a5c","d6d8d0","5f7f9a"][i%4]
				g.solid(Vector3.ZERO,Vector3(.44,1.45,.44),c,1.,Vector3.ZERO,10)
				g.solid(Vector3(0,.82,0),Vector3(.44,.26,.44),"e8e6da",.4,Vector3.ZERO,10)
				g.rod(Vector3(0,.9,0),Vector3(0,1.06,0),.06,"b89a4a",1.,6)
				g.solid(Vector3(0,.2,0),Vector3(.46,.12,.46),"8b3a2a",1.,Vector3.ZERO,10),seat(i)))
		k.trigger(2.62,.0,.4,.5,func(g):
			g.box(Vector3(0,.62,0),Vector3(.6,1.24,.8),"9c3b2a")
			P.hazard(g,Vector3(0,.4,.42),.56,.3,4)
			for j in 3:
				g.rod(Vector3(-.2+j*.2,1.05,.4),Vector3(-.2+j*.2,1.05,.48),.09,"d8d2bd",1.,8)
				g.rod(Vector3(-.3,1.3+.05*j,-.25+j*.2),Vector3(-1.2,1.5,-.2+j*.2),.035,"b89a4a",1.,5),1.85)
	func seat(i):return Vector3(-1.72+(i%4)*1.,1.18,-.32+(i/4)*.62)
	func idle(g,dt):
		if randf()<dt*1.6:k.steam(g,k.spot(Vector3(2.,1.4,.3)),g.world(k.way(.2,1)*1.4,.3),.5,.8,.4,Color("eef4f6"))
	func warn(g,t,dt):
		if ways.is_empty():
			k.hear(g,"jet",k.at,-3.,1.5)
			k.cracks(g,k.at,3.6)
			for i in N:
				var a=lerpf(-.35,PI+.35,(i*3%N+.5)/N)+k.dice.randf_range(-.1,.1)
				ways.append(a)
				var d=k.way(cos(a),sin(a))
				k.arrows(g,k.at+d*2.4,k.at+d*7.5,.55)
		for i in N:
			tubes[i].position=seat(i)+Vector3(0,.05*absf(sin(t*30.+i*2.)),0)*t
			tubes[i].rotation.z=.1*sin(t*27.+i)*t/WARN
		if randf()<dt*26.:
			var i=randi()%N
			k.steam(g,k.spot(seat(i)+Vector3.UP),g.world(k.way(randf_range(-1,1),randf())*3.,1.6),.8,.7,.5,Color("eef4f6"))
	func begin(g):
		var ends=[]
		for i in N:
			var d=k.way(cos(ways[i]),sin(ways[i]))
			var from=k.at+d*1.2
			var far=minf(17.,g.shot_limit(from,d,17.)-.3)
			ends.append([ways[i],maxf(1.,far)])
		k.notes={"ends":ends}
	func place(i,x,wild=0.):
		var e=k.notes.ends[i]
		var d=Vector3(cos(e[0]),0,sin(e[0]))
		var u=x/e[1]
		tubes[i].position=d*(1.2+x)+Vector3(-d.z,0,d.x)*sin(u*5.+i)*.4*u*wild+Vector3.UP*lerpf(1.1,.26,minf(1.,x/5.))
		tubes[i].basis=Basis(Vector3.UP,-e[0])*Basis(Vector3(0,0,1),-PI*.5)
	func run(g,t,dt):
		for i in N:
			var s=t-.17*i
			if s<=0.:continue
			var e=k.notes.ends[i]
			var x=minf(e[1],4.*s+30.*s*s)
			var was=maxf(0.,minf(e[1],4.*(s-dt)+30.*(s-dt)*(s-dt)))
			if s-dt<=0.:
				k.hear(g,"gun_rocket",k.at,-6.,1.2)
				k.sparks(g,k.spot(seat(i)),8)
				k.thump(g,k.at,.3)
			if was>=e[1]:continue
			place(i,x,1.)
			var d=k.way(cos(e[0]),sin(e[0]))
			var q=g.flat(tubes[i])
			q=k.p(tubes[i].position.x,tubes[i].position.z)
			k.strip(g,q-d*(x-was),q+d*.4,.85,190,20,14.,"tube%d"%i,d)
			var v=k.spot(tubes[i].position)
			g.pyro.emit(g.pyro.TONGUE,v-g.world(d*.8),g.world(-d*2.,.2),.8,.3,1.2,.95)
			g.gun_fx.ribbon(1,v-g.world(d*3.),v,.16,"cfeeff",.16,.9)
			k.steam(g,v,g.world(-d*1.5,.5),1.,1.8,.42,Color("eef4f6"))
			if x>=e[1]:
				place(i,e[1],1.)
				k.boom(g,q,.46,2.3,110,14,"end%d"%i)
		var last=.17*N+.5
		if on(t,dt,last):
			k.boom(g,k.at,1.05,4.6,320,26,"rack")
			g.pyro.glint(k.spot(Vector3(0,1.,0)),"bfe4ff",13.,7.,.5)
			rack.visible=false
			burnt.visible=true
			for j in 3:g.fx_field.kindle(g,k.p(j*1.2-1.2,.3),.9,15.)
		return t>last+.4
	func rest(g):
		rack.visible=false
		burnt.visible=true
		for i in N:place(i,k.notes.ends[i][1],1.)
		k.block(g,0,0,1.8,.6,0.,true)

# 3 Dead Mall: the great light of the hall, on a cable that has held long enough.
class Crystal:
	extends Frame.Piece
	const HIGH=5.6
	var lamp
	var wreck
	var cord
	var shade
	var mark
	var swing=0.
	var light
	var glass=[]
	func _init():
		SITES=[[0,6.5,0],[4.5,7.5,0],[1.5,-9,0]]
		ROOM=[[-5.,0,.7,.7],[5.,0,.7,.7],[0,0,2.8,2.4]]
		WARN=1.6
		WIDE=4.5
		HARM=[[0,1.4],[1.6,-.6]]
		FILM=[.45,.7,.8,1.]
	func build():
		k.model(func(g):
			for s in [-1,1]:
				g.solid(Vector3(s*5.,.3,0),Vector3(1.3,.6,1.3),"a49a88",.86,Vector3.ZERO,10)
				g.solid(Vector3(s*5.,4.4,0),Vector3(.56,8.,.56),"b3aa98",.9,Vector3.ZERO,10)
				g.box(Vector3(s*5.,8.3,0),Vector3(1.,.34,1.),"c6bca4")
			P.truss(g,Vector3(-5.,8.7,0),Vector3(5.,8.7,0),.5,12,"6f7a7c",.05)
			for x in [-3.,2.4]:g.box(Vector3(x,9.,0),Vector3(1.7,.05,1.5),"8fa8ad",Vector3(.3,0,.1))
			g.solid(Vector3(0,8.35,0),Vector3(.5,.3,.5),IRON,1.,Vector3(PI*.5,0,0),10),Vector3.ZERO)
		for s in [-1,1]:k.wall(s*5.,0,.45,.45)
		lamp=Node3D.new()
		k.root.add_child(lamp)
		k.model(frame_,Vector3.ZERO,Geo.Paint.MACHINE,lamp)
		light=k.glow(drops,Vector3.ZERO,lamp)
		lamp.position=Vector3(0,HIGH,0)
		cord=k.model(func(g):
			g.rod(Vector3(0,8.4,0),Vector3(4.6,8.3,.3),.04,IRON,1.,4)
			g.rod(Vector3(4.6,8.3,.3),Vector3(4.6,1.2,1.1),.04,IRON,1.,4))
		wreck=k.model(func(g):
			for r in [[2.,.24],[1.35,.6],[.7,1.]]:P.ring(g,Vector3(.1*r[0],r[1],0),r[0],.07,"a2843f",18,Vector3(.2*sin(r[0]*5.),1,.16).normalized())
			for i in 9:g.rod(Vector3(cos(i*2.1)*.6,.7,sin(i*2.1)*.6),Vector3(cos(i*2.1)*2.1,.18,sin(i*2.1)*2.1),.045,"8a6f34",1.,5)
			g.solid(Vector3(0,.7,0),Vector3(.7,1.,.7),"a2843f",.4,Vector3(.4,0,.5),9))
		k.model(func(g):
			for i in 70:
				var r=.6+3.6*sqrt(i/70.)
				g.solid(Vector3(cos(i*2.4)*r,.06,sin(i*2.4)*r),Vector3(.16+.16*absf(sin(i*3.)),.08,.1),["cfe0e2","a9c6cc","efe6c8"][i%3],.3,Vector3(.3*sin(i),i,.2),4),Vector3.ZERO,Geo.Paint.MACHINE,wreck)
		wreck.visible=false
		k.light(0,.6,HIGH-1.4,"ffce7a",6.5)
		for i in 3:
			var n=k.glow(func(g):
				for j in 26:
					var a=j*2.4+i
					var r=.75+.25*sin(j*3.7)
					g.solid(Vector3(cos(a)*r,.05*sin(j*5.),sin(a)*r),Vector3(.05,.13+.05*(j%3),.035),["eefafa","b9dce4","ffe3a0"][(i+j)%3],.2,Vector3(j,a,j*2.),4))
			n.visible=false
			glass.append(n)
		k.trigger(4.4,1.4,.5,.45,func(g):
			Frame.box(g,.5,.4)
			g.rod(Vector3(-.4,1.35,0),Vector3(.4,1.35,0),.24,"8f6c45",1.,10))
	func frame_(g):
		g.rod(Vector3(0,.9,0),Vector3(0,2.8,0),.045,IRON,1.,5)
		g.solid(Vector3(0,.5,0),Vector3(.7,1.3,.7),"b8964a",.5,Vector3.ZERO,10)
		for r in [[2.,0.],[1.35,.5],[.7,1.]]:P.ring(g,Vector3(0,r[1],0),r[0],.075,"b8964a",20)
		for i in 10:
			var a=i*TAU/10.
			g.rod(Vector3(cos(a)*.3,1.,sin(a)*.3),Vector3(cos(a)*2.,.04,sin(a)*2.),.04,"a2843f",1.,5)
			g.solid(Vector3(cos(a)*2.,.14,sin(a)*2.),Vector3(.26,.12,.26),"b8964a",1.3,Vector3.ZERO,8)
	func drops(g):
		for v in [[2.,0.,20,.62],[1.35,.5,14,.5],[.7,1.,8,.4]]:
			for i in v[2]:
				var a=(i+.5)*TAU/v[2]
				g.solid(Vector3(cos(a)*v[0],v[1]-v[3]*.5,sin(a)*v[0]),Vector3(.13,v[3],.13),["d9ecec","b9d8de","f3ead0"][i%3],.2,Vector3(PI,0,0),5)
		for i in 10:
			var a=i*TAU/10.
			if i%4!=3:g.solid(Vector3(cos(a)*2.,.36,sin(a)*2.),Vector3(.15,.34,.15),"ffd58a",.1,Vector3.ZERO,6)
		g.solid(Vector3(0,-.35,0),Vector3(.5,.5,.5),"d9ecec",.2,Vector3(PI,0,0),8)
	func hang(g,dt,wild):
		swing+=dt*(1.5+wild)
		lamp.rotation=Vector3(.05+.16*wild,0,0)*sin(swing)+Vector3(0,.2*sin(swing*.31),.07*wild*cos(swing*1.3))
	func idle(g,dt):
		hang(g,dt,.0)
		light.visible=fposmod(g.run_time*.37,1.)>.03 or randf()<.5
		if randf()<dt*.6:g.particle(k.spot(lamp.position+Vector3(randf_range(-1.8,1.8),-.4,randf_range(-1.8,1.8))),Vector3(0,-.5,0),.04,"d9ecec",1.1,true)
	func struck(_g):swing+=1.2
	func warn(g,t,dt):
		if not shade:
			shade=k.shadow(g,k.at,Vector2(1.6,1.6))
			mark=k.cracks(g,k.at,3.)
			k.hear(g,"rattle",k.at,-4.,1.5)
		var u=t/WARN
		hang(g,dt*4.,u)
		lamp.position.y=HIGH-(.3 if t>.55 else 0.)-(.35 if t>1.1 else 0.)
		light.visible=randf()<.75
		if on(t,dt,.55) or on(t,dt,1.1):
			k.hear(g,"far_door",k.at,-1.,1.4)
			k.hear(g,"metal",k.at,-5.,1.5)
			k.sparks(g,k.spot(Vector3(0,8.3,0)),16)
		k.crack(mark,u)
		shade.scale=Vector3(2.+.7*u,1,2.+.7*u)
		if randf()<dt*18.:
			g.particle(k.spot(lamp.position+Vector3(randf_range(-2.,2.),-.4,randf_range(-2.,2.))),Vector3(0,-1.,0),.06,"d9ecec",1.2,true)
			k.crumbs(g,k.spot(Vector3(randf_range(-4,4),8.4,0)),1)
	func begin(g):
		cord.visible=false
		k.hear(g,"far_box",k.at,-2.,1.5)
	func run(g,t,dt):
		var h=HIGH-.65
		var down=sqrt((h-.6)/11.)
		if t<down:
			lamp.position.y=h-11.*t*t
			return false
		if on(t,dt,down):
			lamp.visible=false
			wreck.visible=true
			k.thump(g,k.at,.95)
			for v in [["wreck",0.,1.2],["re_shatter",2.,.8],["crack_ice",0.,1.3],["fall_metal",-2.,1.1]]:k.hear(g,v[0],k.at,v[1],v[2])
			g.pyro.glint(k.spot(Vector3(0,1.2,0)),"fff0cf",12.,6.,.45)
			for j in 2:g.pyro.emit(g.pyro.WAVE,k.spot(Vector3(0,.14,0)),Vector3.ZERO,15.,.55,0.,.8,.06*j)
			g.arena.terrain.impact(k.at,.55)
			k.dust(g,k.at,12,1.3,4.5,Color("b7ab96"))
			k.smash(g,k.at,2.6,130)
			k.round_(g,k.at,2.9,520,42,8.,"crush")
			# Splinters: a flat fan of light in all directions.
			for i in 34 if g.reduced else 90:
				var d=Vector2.from_angle(i*2.39996)
				var s=randf_range(7.,17.)
				g.gun_fx.ribbon(1,k.spot(Vector3(0,.7,0))+g.world(d*.4),k.spot(Vector3(0,.7,0))+g.world(d*1.3,.1),randf_range(.06,.12),["e9f8fa","bfe3ea","ffe7ad"][i%3],randf_range(.25,.6),1.,0.,g.world(d*s,randf_range(.3,3.)))
				g.particle(k.spot(Vector3(0,.6,0)),g.world(d*randf_range(2.,9.),randf_range(1.,6.)),randf_range(.04,.1),"d9ecec" if i%3 else "ffe7ad",randf_range(.7,1.5),true)
		if t<down+.45:k.round_(g,k.at,2.9+(t-down)*13.,170,12,10.,"splinters")
		# Three rings of glass fly out one behind the other and skitter away.
		for i in 3:
			var u=clampf((t-down-.03*i)/(.62+.12*i),0.,1.)
			var e=1.-pow(1.-u,2.2)
			glass[i].visible=u>0. and u<1.
			var reach=.6+(4.2+1.5*i)*e
			glass[i].scale=Vector3(reach,2.5,reach)
			glass[i].position.y=.2+(3.2-.9*i)*4.*u*(1.-u)*.5
			glass[i].rotation.y=u*(1.5-i)
		return t>down+.95
	func rest(g):
		for n in glass:n.visible=false
		lamp.visible=false
		cord.visible=false
		wreck.visible=true
		k.block(g,0,0,1.5,1.3,0.,true)

# 4 Silent Campus: the fireworks for the graduation that never ended.
class Display:
	extends Frame.Piece
	const TINTS=["ff5a48","ffd35a","6fd0ff","9df06a","ff8ad0","fff2cf"]
	var stand
	var burnt
	var fuse=0.
	var shells=[]     # [start, target, tint, seconds in the air, done, mark]
	var due=0
	func _init():
		SITES=[[-13.5,6,0],[7.5,10.5,30],[-15,-4.5,0]]
		ROOM=[[0,0,2.4,1.5]]
		WARN=1.6
		WIDE=6.
		HARM=[[0,2.6],[-3.,1.]]
		FILM=[1.,2.,3.2,5.]
	func build():
		stand=k.model(func(g):
			for i in 3:
				var x=i*1.5-1.5
				P.crate(g,Vector3(x,.42,0),Vector3(1.35,.8,1.7),["8f6c45","7a5a3c","9a7a50"][i],.03*i)
				for a in 3:
					for c in 4:
						var q=Vector3(x-.4+a*.4,.95,-.6+c*.4)
						g.rod(q,q+Vector3(0,.55,0),.13,["39465a","7a3a34","c39a37"][(a+c+i)%3],1.,8)
						g.solid(q+Vector3(0,.56,0),Vector3(.18,.03,.18),"1d1b1d",1.,Vector3.ZERO,8)
			g.box(Vector3(0,.5,.92),Vector3(3.4,.5,.05),"d8d2bd")
			for i in 9:g.box(Vector3(i*.36-1.44,.5,.95),Vector3(.2,.24,.03),["b1453a","39465a","c39a37"][i%3])
			for s in [-1,1]:g.rod(Vector3(s*2.2,0,.6),Vector3(s*2.2,2.5,.6),.05,"6c7274",1.,6)
			for i in 9:g.solid(Vector3(i*.5-2.,2.35-.5*sin((i+.5)/9.*PI),.6),Vector3(.34,.36,.03),["b1453a","d0cbbb","39465a"][i%3],0.,Vector3(PI,0,0),4))
		burnt=k.model(func(g):
			for i in 9:g.box(Vector3(sin(i*2.4)*1.9,.14+.05*(i%3),cos(i*2.4)*.8),Vector3(1.3,.07,.22),[SOOT,"4a3a2e","5b4632"][i%3],Vector3(.1*sin(i),i*1.1,.14*cos(i)))
			for i in 14:g.rod(Vector3(sin(i*1.7)*2.2,.12,cos(i*2.9)*1.4),Vector3(sin(i*1.7)*2.2+.4*cos(i),.16,cos(i*2.9)*1.4+.4*sin(i)),.12,["39465a","5a302c","6b5a34"][i%3],1.,8)
			for i in 26:g.box(Vector3(cos(i*2.4)*.8*sqrt(i),.03,sin(i*2.4)*.8*sqrt(i)),Vector3(.24,.02,.14),["b1453a","d8d2bd","c39a37","39465a"][i%4],Vector3(0,i,0)))
		burnt.visible=false
		k.wall(0,0,2.1,.95)
		k.trigger(2.75,.5,.42,.42,func(g):
			Frame.box(g,.42,.42)
			g.rod(Vector3(-.2,1.2,0),Vector3(-.8,1.05,-.2),.04,"d9a13f",1.,5))
	func idle(g,dt):
		if randf()<dt*1.4:k.sparks(g,k.spot(Vector3(1.9,1.2,.4)),2)
	func warn(g,t,dt):
		if t<=dt:
			k.hear(g,"sizzle",k.at,-1.,1.3)
			k.cracks(g,k.at,3.2)
		# The fuse runs along the crates.
		var v=k.spot(Vector3(2.4-4.6*t/WARN,1.5,.6))
		k.sparks(g,v,3,null,"ffe08a")
		if randf()<dt*24.:g.pyro.emit(g.pyro.HALO,v,Vector3.ZERO,2.6,.14,1.,.7)
		if randf()<dt*14.:k.steam(g,v,Vector3(-.4,1.6,0),.7,1.4,.4)
	func begin(g):
		due=0
		k.hear(g,"far_horn",k.at,-12.,1.4)
	func aim(g,i):
		# Most go where something moves, the others open the ring around it.
		var a=i*2.39996+.7
		var q=k.at+Vector2.from_angle(a)*(5.5+(i*7%8)*1.15)
		if i%3!=2:
			var best=15.
			for z in g.enemies:
				var d=g.flat(z).distance_to(k.at)
				if z.health<=0 or d<3. or d>15.5 or shells.any(func(s):return not s[4] and s[1].distance_to(g.flat(z))<2.4):continue
				if randf()<.6 and d<best+4.:
					best=d
					q=g.flat(z)
		return q
	func run(g,t,dt):
		var many=13 if g.reduced else 20
		while due<many and t>=due*.19:
			var q=aim(g,due)
			var s=[t,q,TINTS[due%6],.62+.02*(due%5),false,k.cracks(g,q,2.4,TINTS[due%6])]
			shells.append(s)
			k.hear(g,"gun_launcher",k.at,-8.,1.3+.05*(due%4))
			g.pyro.emit(g.pyro.HALO,k.spot(Vector3((due%3)*1.5-1.5,1.6,0)),Vector3(0,1,0),2.6,.14,1.,.8)
			k.steam(g,k.spot(Vector3((due%3)*1.5-1.5,1.5,0)),Vector3(0,2.2,0),1.1,1.8,.4)
			# Every fourth one goes up for the show.
			if due%4==1:s.append(true)
			due+=1
		for s in shells:
			if s[4]:continue
			var u=(t-s[0])/s[3]
			var show=s.size()>6
			var from=k.spot(Vector3(0,1.6,0))
			var to=g.surface(s[1],.5 if not show else 5.5)
			var v=from.lerp(to,minf(u,1.))+Vector3.UP*(9. if not show else 3.)*u*(1.-u)
			k.crack(s[5],u)
			g.particle(v,Vector3(randf_range(-.4,.4),-.6,randf_range(-.4,.4)),.07,s[2],.5,false)
			g.gun_fx.ribbon(1,v,v+Vector3(0,.5*(1.-2.*u),0),.14,"fff0c4",.1,1.)
			if u<1.:continue
			s[4]=true
			if is_instance_valid(s[5]):s[5].visible=false
			flower(g,to,s[2],2.3 if show else 1.6)
			if not show:
				k.round_(g,s[1],2.6,175,16,11.,"shell%d"%shells.find(s))
				k.smash(g,s[1],1.6,54)
				g.arena.terrain.impact(s[1],.42)
		if due>=many and shells.all(func(s):return s[4]):
			if fuse==0.:fuse=t+.35
			if on(t,dt,fuse):
				k.boom(g,k.at,.95,4.2,260,24,"stand")
				for i in 5:flower(g,k.spot(Vector3(i*1.1-2.2,1.6+.5*(i%2),0)),TINTS[i],.9)
				stand.visible=false
				burnt.visible=true
				for i in 2:g.fx_field.kindle(g,k.p(i*2.-1.,0),.9,14.)
			return t>fuse+.4
		return false
	# One shell: a ball of coloured rays, a second ring inside, a glow on the ground.
	func flower(g,v,tint,size):
		var n=(14 if g.reduced else 44)
		for i in n:
			var y=1.-2.*(i+.5)/n
			var a=i*2.39996
			var d=Vector3(cos(a)*sqrt(1.-y*y),y*.8+.25,sin(a)*sqrt(1.-y*y))
			g.gun_fx.ribbon(1,v+d*.3,v+d*1.25*size,.15*size,tint if i%4 else "fff6dc",randf_range(.5,.85),1.,0.,d*randf_range(5.,8.)*size)
			if i%2==0:g.particle(v+d*.5,d*randf_range(3.,5.5)*size,.13,tint,randf_range(.8,1.5),true)
		g.pyro.glint(v,tint,9.*size,8.,.55)
		g.pyro.emit(g.pyro.HALO,v,Vector3.ZERO,7.*size,.2,1.,1.)
		for i in 3:k.steam(g,v+Vector3(randf_range(-1,1),randf_range(-.5,.5),0)*size,Vector3(0,.6,0),1.7*size,2.4,.4,Color(tint).lerp(Color("8d8a88"),.45))
		var q=Vector2(v.x,v.z)
		k.thump(g,q,.34*size)
		k.hear(g,"boom_small",q,-6.,1.25)
		if randf()<.5:k.hear(g,"crit",q,-10.,.8)
	func rest(_g):
		stand.visible=false
		burnt.visible=true

# 5 Lockdown: the siren calls the block out to be counted, then the fence is live.
class Fence:
	extends Frame.Piece
	const HX=9.
	const HZ=3.6
	var posts=[]
	var horn
	var beam
	var mark
	var down
	var up
	func _init():
		SITES=[[9,12,0],[0,10.5,0],[13.5,6,45]]
		ROOM=[[0,-3.6,9.4,.5],[0,3.6,9.4,.5],[-11.6,0,1.4,1.6]]
		WARN=2.6
		WIDE=5.
		HARM=[[0,0],[5.4,1.]]
		FILM=[.5,1.5,2.6,3.42]
	func build():
		up=k.model(func(g):
			for s in [-1,1]:
				for i in 5:
					if i in ([1,3] if s>0 else [2]):continue
					var x=-7.2+i*3.6
					for j in 5:g.rod(Vector3(x-1.8,.45+j*.48,s*HZ),Vector3(x+1.8,.45+j*.48,s*HZ),.022,"8d9693",1.,4)
					for j in 9:
						var a=x-1.7+j*.42
						P.ring(g,Vector3(a,2.75,s*HZ),.26,.018,"9aa3a0",7,Vector3(1,0,.2).normalized())
			for x in [-HX,HX]:
				for z in [-HZ,HZ]:g.box(Vector3(x,1.5,z+.12),Vector3(.7,.42,.04),"d9a13f"))
		down=k.model(func(g):
			for i in 18:
				var x=-8.4+i*1.
				var s=1. if i%2 else -1.
				g.rod(Vector3(x,.05,s*HZ+.5*sin(i*2.)),Vector3(x+1.5,.2+.2*sin(i*3.),s*HZ+.7*cos(i*2.)),.024,"4b4542",1.,4))
		down.visible=false
		for s in [-1,1]:
			for i in 6:
				var x=-HX+i*3.6
				posts.append(k.model(func(g):
					g.box(Vector3(0,.12,0),Vector3(.5,.24,.5),STONE)
					g.box(Vector3(0,1.5,0),Vector3(.15,2.9,.15),"5f6a6c")
					for j in 5:g.solid(Vector3(0,.45+j*.48,.0),Vector3(.24,.16,.24),"8a4a34",.7,Vector3.ZERO,7)
					g.rod(Vector3(0,2.9,0),Vector3(0,3.2,s*.4),.05,"5f6a6c",1.,5),Vector3(x,0,s*HZ)))
				k.wall(x,s*HZ,.16,.16)
			for i in 5:
				if not i in ([1,3] if s>0 else [2]):k.wall(-7.2+i*3.6,s*HZ,1.8,.08,true)
		horn=Node3D.new()
		k.root.add_child(horn)
		horn.position=Vector3(-12.,5.5,-.9)
		k.model(func(g):
			g.rod(Vector3(0,-5.5,0),Vector3(0,0,0),.12,"5f6a6c",.8,8)
			for s in [-1,1]:
				g.solid(Vector3(s*.55,.1,0),Vector3(.7,.8,.7),"9c3b2a",.35,Vector3(0,0,s*PI*.5),12)
				g.solid(Vector3(s*.93,.1,0),Vector3(.72,.05,.72),"1d1b1d",1.,Vector3(0,0,s*PI*.5),12)
			g.solid(Vector3(0,.45,0),Vector3(.4,.4,.4),"b9bdb8",.8,Vector3.ZERO,9),Vector3.ZERO,Geo.Paint.MACHINE,horn)
		beam=k.glow(func(g):g.solid(Vector3(0,.72,0),Vector3(.34,.34,.34),"ff6a3a",.7,Vector3.ZERO,8),Vector3.ZERO,horn)
		beam.visible=false
		k.trigger(-11.6,.5,.62,.5,func(g):
			g.box(Vector3(0,.8,0),Vector3(1.1,1.6,.8),"9c3b2a")
			g.box(Vector3(0,1.66,0),Vector3(1.24,.12,.94),"b85a3a")
			P.hazard(g,Vector3(0,.36,.42),1.,.3,6)
			g.box(Vector3(.1,1.05,.42),Vector3(.6,.6,.04),"d9a13f")
			g.solid(Vector3(.1,1.05,.45),Vector3(.34,.5,.02),"1d1b1d",0.,Vector3.ZERO,3)
			for j in 3:g.solid(Vector3(-.36+j*.36,1.85,-.1),Vector3(.18,.34,.18),"8a4a34",.7,Vector3.ZERO,7),2.35)
	func idle(g,dt):
		if randf()<dt*.8:arc(g,k.spot(Vector3(-HX,2.4,HZ)),k.spot(Vector3(-HX,1.4,HZ)))
	func arc(g,a,b):
		g.gun_fx.ribbon(1,a,b,.34,"7fd4ff",.13,1.)
		g.gun_fx.ribbon(1,a,b,.12,"f2fdff",.1,1.)
		if g.op.enabled:g.op.elements.bolt(a,b)
		else:g.beam(a,b,.04,"c5edff",.13)
	func warn(g,t,dt):
		if t<=dt:
			k.hear(g,"far_siren",k.at,2.,1.2)
			k.hear(g,"alarm",k.at,-4.,.8)
			if g.op.enabled:g.op.threat.noise(k.at,"siren",46.,4.,6.)
			k.arrows(g,k.p(-HX+.5,0),k.p(HX-.5,0),HZ-.4,"74c8ff")
		if on(t,dt,1.3):k.hear(g,"alarm",k.at,-4.,.8)
		beam.visible=fposmod(t,.5)<.3
		horn.rotation.y+=dt*4.
		if beam.visible and fposmod(t,.5)<=dt:g.pyro.glint(k.spot(horn.position),"ff6a3a",12.,4.,.4)
		if randf()<dt*5.*t:
			var i=randi()%12
			arc(g,k.spot(posts[i].position+Vector3.UP*2.5),k.spot(posts[i].position+Vector3.UP*.7))
			k.sparks(g,k.spot(posts[i].position+Vector3.UP*2.),4,null,"bfeaff")
	func begin(g):
		k.hear(g,"re_overload",k.at,-2.,.8)
		k.hear(g,"gun_energy",k.at,-2.,.5)
	func run(g,t,dt):
		const LONG=3.3
		if t<LONG:
			var n=3 if g.reduced else 6
			if fposmod(t,.09)<=dt:
				for j in n:
					var i=randi()%6
					var a=posts[i].position+Vector3.UP*randf_range(.8,2.7)
					var b=posts[6+(i+randi()%3-1+6)%6].position+Vector3.UP*randf_range(.4,2.7)
					var mid=(a+b)*.5+Vector3(randf_range(-1.6,1.6),randf_range(-1.4,.6),randf_range(-1.,1.))
					arc(g,k.spot(a),k.spot(mid))
					arc(g,k.spot(mid),k.spot(b))
				var i=randi()%11
				if i!=5:arc(g,k.spot(posts[i].position+Vector3.UP*2.6),k.spot(posts[i+1].position+Vector3.UP*2.3))
				# It earths through whoever stands inside.
				for z in g.enemies:
					var q=k.own(g.flat(z))
					if absf(q.x)<HX and absf(q.y)<HZ and randf()<.4:arc(g,z.position+Vector3.UP*1.4,k.spot(posts[randi()%12].position+Vector3.UP*2.4))
			if fposmod(t,.33)<=dt:
				var beat=int(t/.33)
				g.pyro.glint(k.spot(Vector3(randf_range(-6,6),1.6,randf_range(-2,2))),"9fdcff",15.,6.,.3)
				k.hear(g,"shock",k.p(randf_range(-6,6),0),-3.,.8+.1*(beat%3))
				k.strike(g,func(q):
					q=k.own(q).abs()
					return q.x<HX+.3 and q.y<HZ+.3,func(_q):return Vector2.from_angle(randf()*TAU),64,9,2.,"zap%d"%beat)
				for z in g.enemies:
					var q=k.own(g.flat(z))
					if absf(q.x)<HX and absf(q.y)<HZ and z.kind!=7:z.stagger=maxf(z.stagger,.7)
				for j in 3 if g.reduced else 7:
					var v=Vector3(randf_range(-8.,8.),randf_range(.1,.5),randf_range(-3.2,3.2))
					g.pyro.emit(g.pyro.HALO,k.spot(v),Vector3.ZERO,randf_range(3.,6.),.16,0.,1.)
					arc(g,k.spot(v),k.spot(v+Vector3(randf_range(-2.6,2.6),.1,randf_range(-1.4,1.4))))
				for j in 4:k.sparks(g,k.spot(posts[randi()%12].position+Vector3.UP*randf_range(1.,2.6)),4,null,"bfeaff")
				k.tremble(g,k.at,.7)
			return false
		if on(t,dt,LONG):
			k.boom(g,k.p(-11.6,.3),.8,3.4,200,22,"box")
			for j in 3:g.fx_field.kindle(g,k.p([-HX,2.,HX][j],[HZ,-HZ,HZ][j]),.55,12.)
			for q in posts:k.sparks(g,k.spot(q.position+Vector3.UP*2.),6)
			beam.visible=false
		lean(minf(1.,(t-LONG)/.7))
		return t>LONG+.75
	func lean(u):
		up.visible=u<=0.
		down.visible=u>0.
		for i in 12:posts[i].rotation=Vector3(sin(i*2.7)*.55,0,cos(i*1.9)*.45)*u*u
		horn.rotation.z=-.5*u*u
		if u>0.:horn.rotation.y=lerp_angle(horn.rotation.y,.9,u)
	func rest(g):
		lean(1.)
		beam.visible=false
		k.block(g,-11.6,.3,.7,.5)

# 6 Iron Yard: the ladle over the pit has been full for years.
class Ladle:
	extends Frame.Piece
	var pot
	var spout
	var flood
	var lamp
	var heat=1.
	var bed
	func _init():
		SITES=[[13.5,-3.,-32],[13.5,-1.5,-20],[13.5,-1.5,0],[13.5,-9,0],[6,12,0]]
		ROOM=[[-.4,0,2.,3.3]]
		WARN=1.7
		WIDE=5.
		HARM=[[6.,0],[12.,.4]]
		FILM=[.6,1.3,2.6,6.]
	func build():
		k.model(func(g):
			for s in [-1,1]:
				P.truss(g,Vector3(-.9,0,s*2.8),Vector3(0,7.,s*2.6),.5,8,"b1833c",.055)
				P.truss(g,Vector3(.9,0,s*2.8),Vector3(0,7.,s*2.6),.5,8,"b1833c",.055)
				for x in [-.9,.9]:g.box(Vector3(x,.2,s*2.8),Vector3(.9,.4,.9),"77726c")
				g.box(Vector3(0,2.,s*2.72),Vector3(1.7,.2,.3),"8f6a30")
			g.box(Vector3(0,7.15,0),Vector3(.9,.7,6.2),"b1833c")
			for z in [-1.6,1.6]:
				g.box(Vector3(0,6.6,z),Vector3(.8,.6,.5),IRON)
				g.rod(Vector3(.12,6.5,z),Vector3(.12,3.9,z),.05,IRON,1.,5)
				g.rod(Vector3(-.12,6.5,z),Vector3(-.12,3.9,z),.05,IRON,1.,5)
			for j in 6:P.scab(g,Vector3(.46,7.1,j*.9-2.2),.6,.2,RUST,j,1.)
			g.rod(Vector3(0,6.6,1.6),Vector3(.3,1.,3.5),.03,IRON,1.,4),Vector3.ZERO,Geo.Paint.RIG)
		for s in [-1,1]:k.wall(0,s*2.8,1.25,.45)
		pot=Node3D.new()
		k.root.add_child(pot)
		pot.position=Vector3(0,3.8,0)
		k.model(func(g):
			g.solid(Vector3(0,-.5,0),Vector3(2.3,2.3,2.3),"5b504a",1.2,Vector3.ZERO,16)
			for y in [-1.1,-.2,.6]:g.solid(Vector3(0,y,0),Vector3(2.62+.24*y,.16,2.62+.24*y),"463d39",1.,Vector3.ZERO,16)
			g.solid(Vector3(1.5,.62,0),Vector3(.7,.3,.8),"6d6058",.7,Vector3(0,0,-.3),6)
			for s in [-1,1]:
				g.rod(Vector3(0,0,s*1.3),Vector3(0,0,s*1.8),.2,"8f8a80",1.,10)
				g.box(Vector3(0,.1,s*1.62),Vector3(.5,.7,.12),"8f6a30")
			for j in 9:P.scab(g,Vector3(cos(j*2.4)*1.32,.4,sin(j*2.4)*1.32),.5,.16,"3a2f2c",j,j*2.4),Vector3.ZERO,Geo.Paint.RIG,pot)
		k.glow(func(g):g.solid(Vector3(0,.64,0),Vector3(2.44,.05,2.44),"ff9a3c",.96,Vector3.ZERO,16),Vector3.ZERO,pot)
		bed=k.model(func(g):
			# Sand bed with a lip, where it was meant to run.
			for i in 16:
				for s in [-1,1]:g.solid(Vector3(2.+i*.95,.1,s*(2.35+.14*sin(i*2.))),Vector3(1.1,.3,.6),["6f6152","5f5347","7b6c5a"][i%3],.6,Vector3(0,.1*sin(i*3.),0),6))
		flood=k.river(1.2,0,16.,2.25)
		spout=k.glow(func(g):
			g.rod(Vector3(0,0,0),Vector3(0,-1.,0),.3,"ffb04a",.8,9)
			g.rod(Vector3(0,0,0),Vector3(0,-1.01,0),.2,"fff0b4",.8,8))
		spout.visible=false
		lamp=OmniLight3D.new()
		lamp.light_color=Color("ff7a2a")
		lamp.omni_range=9.
		lamp.visible=false
		k.root.add_child(lamp)
		k.trigger(.6,3.9,.5,.42)
	func idle(g,dt):
		if randf()<dt*1.5:g.particle(k.spot(Vector3(1.5,4.2,randf_range(-.4,.4))),Vector3(0,-.4,0),.06,"ff9a3c",1.2,true)
		pot.rotation.z=.015*sin(g.run_time)
	func struck(_g):pot.rotation.z=-.06
	func warn(g,t,dt):
		var u=t/WARN
		if t<=dt:
			k.hear(g,"far_hull",k.at,-1.,1.1)
			k.hear(g,"scrape",k.at,-3.,.7)
			k.arrows(g,k.p(1.6,0),k.p(16.,0),2.1)
			lamp.visible=true
		if on(t,dt,.8):k.hear(g,"metal",k.at,-3.,.6)
		pot.rotation.z=-.34*u*u-.01*sin(t*22.)
		lamp.position=Vector3(2.,1.6,0)
		lamp.light_energy=2.4*u
		k.tremble(g,k.at,.3+.4*u)
		if randf()<dt*34.*u:g.particle(k.spot(Vector3(1.6,3.9,randf_range(-.4,.4))),Vector3(randf()*2.,0,randf_range(-.6,.6)),.09,"ffb04a",1.2,true)
		if randf()<dt*8.:k.steam(g,k.spot(Vector3(randf_range(1.,12.),.2,randf_range(-2.,2.))),Vector3(0,1.2,0),.9,1.4,.3)
	func begin(g):
		k.hear(g,"wreck",k.at,-3.,.7)
		k.hear(g,"re_steam",k.at,0.,.7)
	func run(g,t,dt):
		pot.rotation.z=-.34-.92*smoothstep(0.,.7,t)
		var pour=t>.22 and t<2.9
		spout.visible=pour
		if pour:
			var lip=pot.transform*Vector3(1.6,.62,0)
			spout.position=lip
			var w=minf(1.,(t-.22)*5.)*minf(1.,(2.9-t)*3.)*randf_range(.9,1.1)
			spout.scale=Vector3(w*1.2,maxf(.1,lip.y-.05)*minf(1.,(t-.22)*6.),w*1.2)
			k.sparks(g,k.spot(Vector3(lip.x,.3,0)),5,null,"ffb347")
			if randf()<dt*16.:g.pyro.emit(g.pyro.HALO,k.spot(Vector3(lip.x,.5,0)),Vector3.ZERO,5.,.22,1.,.5)
			if randf()<dt*10.:k.steam(g,k.spot(Vector3(lip.x,.6,0)),Vector3(0,2.4,0),1.6,2.4,.4,Color("6b5a50"))
		var u=1.-pow(1.-clampf((t-.4)/2.7,0.,1.),1.6)
		if t>.4:k.flow(g,flood,u,dt)
		lamp.visible=true
		lamp.position=Vector3(1.2+16.*u*.6,1.7,0)
		heat=1.-smoothstep(3.4,8.,t)
		lamp.light_energy=4.4*heat*(.9+.1*sin(t*17.))
		flood.mat.set_shader_parameter("heat",heat)
		var x=1.2+16.*u
		if t>.4 and t<6.4:
			if u<1.:
				k.strip(g,k.p(x-.8,-1.6),k.p(x-.8,1.6),1.,420,26,5.,"front",k.way(1,0),"FIRE")
				k.sparks(g,k.spot(Vector3(x,.2,randf_range(-1.8,1.8))),3,k.way(1,0),"ffb347")
			# Whoever steps into it afterwards burns too.
			var beat=int(t/.5)
			k.strip(g,k.p(2.,0),k.p(maxf(2.,x-1.4),0),1.8,46,12,3.,"bed%d"%beat,null,"FIRE")
			for z in g.enemies:
				var q=k.own(g.flat(z))
				if q.x>1.2 and q.x<x and absf(q.y)<1.8:z.burning=2.4
			if randf()<dt*12.:g.pyro.flame(k.spot(Vector3(randf_range(2.,maxf(2.1,x)),.1,randf_range(-1.8,1.8))),.7)
			if fposmod(t,1.1)<=dt:k.hear(g,"sizzle",k.p(x,0),-4.,.7)
		if on(t,dt,.45):
			k.thump(g,k.p(2.,0),.55)
			g.fx_field.ignite(g,k.p(7.,0),7.)
			# Behind the steel only: the haze over a fire would blot the sheet out.
			for v in [[5.,-2.7],[9.5,-2.8],[14.,-2.6]]:g.fx_field.kindle(g,k.p(v[0],v[1]),.6,12.)
		return t>8.1
	func rest(_g):
		pot.rotation.z=-1.26
		spout.visible=false
		lamp.visible=false
		flood.node.visible=true
		flood.mat.set_shader_parameter("front",1.)
		flood.mat.set_shader_parameter("heat",0.)

# 7 Last Fill: the leak of the tanker reaches the lids of the tanks below.
class Fuel:
	extends Frame.Piece
	const PITS=[[3.2,.2],[7.6,-.3],[12.,.3]]
	var tanker
	var shell
	var slabs=[]
	var marks=[]
	func _init():
		SITES=[[15,-7.5,0],[22.5,-4.5,0],[1.5,-13.5,345]]
		ROOM=[[-7.6,0,4.4,1.7],[3.4,0,2.,1.4]]
		WARN=1.7
		WIDE=6.
		HARM=[[3.2,2.2],[12.,2.2]]
		FILM=[.12,.55,.95,1.6]
	func trail(x):return .55*sin(x*.8)
	func build():
		tanker=k.model(func(g):
			for x in [-2.4,-1.3,2.6]:
				for s in [-1,1]:P.wheel(P_turned(g),Vector3(-s*.98,.5,x),.5,.34)
			g.frame=Transform3D.IDENTITY
			g.box(Vector3(0,.96,0),Vector3(8.,.24,1.2),IRON)
			g.solid(Vector3(0,2.05,0),Vector3(2.1,7.6,2.2),"b9b6a8",1.,Vector3(0,0,PI*.5),16)
			for x in [-3.82,3.82]:g.solid(Vector3(x,2.05,0),Vector3(1.9,.2,2.),"8d4a38",.9,Vector3(0,0,PI*.5*-signf(x)),16)
			for x in [-2.4,0.,2.4]:g.solid(Vector3(x,2.05,0),Vector3(2.2,.12,2.3),"8f8c82",1.,Vector3(0,0,PI*.5),16)
			g.box(Vector3(0,2.05,1.1),Vector3(7.,.42,.06),"9c4637")
			for x in [-2.,.4,2.2]:g.solid(Vector3(x,3.16,0),Vector3(.7,.2,.7),"6f726f",1.,Vector3.ZERO,10)
			P.grime(g,Vector3(-3.4,1.7,1.14),Vector3(3.4,1.7,1.14),.6,11,RUST),Vector3(-7.6,0,0),Geo.Paint.RIG)
		shell=k.model(func(g):
			for x in [-2.4,-1.3,2.6]:g.box(Vector3(x,.3,0),Vector3(.5,.5,2.2),SOOT)
			g.box(Vector3(0,.7,0),Vector3(8.,.2,1.1),"3a302c",Vector3(0,0,.03))
			for i in 13:
				var a=PI*(.02+.96*(i%7)/6.)
				var x=-2.9+5.8*(i/7)+.5*sin(i*2.)
				g.box(Vector3(x,1.5-cos(a+PI*.5)*0.-.9*cos(a)*.0+.9*absf(cos(a)),1.3*sin(a-PI*.5)),Vector3(2.4,.06,.62),["4a3a33","5c4338","2f2928"][i%3],Vector3(a-PI*.5,.12*sin(i*3.),.2*sin(i*2.)))
			for i in 8:g.rod(Vector3(i*1.-3.6,.8,.5),Vector3(i*1.-3.4,1.5+.7*absf(sin(i*2.)),1.3),.05,"4a3a33",.4,5),Vector3(-7.6,0,0),Geo.Paint.SCORCHED)
		shell.visible=false
		k.wall(-7.6,0,4.05,1.15)
		k.model(func(g):
			for i in 27:
				var x=-3.2+i*.62
				g.solid(Vector3(x,.022,trail(x)),Vector3(1.,.03,.7+.2*sin(i*2.)),["241f22","2c2529","1f1b1f"][i%3],.9,Vector3(0,i,0),8)
			for v in PITS:
				g.solid(Vector3(v[0],.05,v[1]),Vector3(1.7,.1,1.7),"8f887c",.96,Vector3.ZERO,14)
				g.solid(Vector3(v[0],.12,v[1]),Vector3(1.1,.08,1.1),"b1453a",1.,Vector3.ZERO,12)
				g.box(Vector3(v[0],.18,v[1]),Vector3(.5,.05,.1),IRON))
		for v in PITS:
			for i in 4:
				var a=i*PI*.5+.5
				var n=k.model(func(g):
					g.solid(Vector3.ZERO,Vector3(1.7,.28,1.5),"a09a8c",.92,Vector3.ZERO,6)
					g.box(Vector3(0,-.17,0),Vector3(1.4,.1,1.2),"6b5f52")
					for j in 3:g.rod(Vector3(-.9,0,j*.4-.4),Vector3(-1.2,.12,j*.4-.4),.025,RUST,1.,4),Vector3(v[0],-1.,v[1]))
				n.visible=false
				slabs.append([n,a,v])
		k.trigger(-3.1,1.5,.4,.4,func(g):
			g.rod(Vector3(-.6,1.,-.7),Vector3(.1,.9,0),.12,STEEL,1.,8)
			g.rod(Vector3(.1,.05,0),Vector3(.1,.98,0),.14,"9c3b2a",1.,9)
			P.ring(g,Vector3(.1,1.15,0),.28,.045,"d9a13f",12)
			P.hazard(g,Vector3(.1,.5,.16),.36,.4,3)
			g.solid(Vector3(0,.1,0),Vector3(.9,.2,.9),"9c3b2a",.9,Vector3.ZERO,8),1.8)
	func P_turned(g):
		g.frame=Transform3D(Basis(Vector3.UP,PI*.5),Vector3.ZERO)
		return g
	func idle(g,dt):
		if randf()<dt*5.:g.particle(k.spot(Vector3(-3.,.9,1.4)),g.world(k.way(.4,.3)*.6,.2),.05,"6b5a34",.6,true)
	func warn(g,t,dt):
		if marks.is_empty():
			for v in PITS:marks.append(k.cracks(g,k.p(v[0],v[1]),3.8))
			marks.append(k.cracks(g,k.p(-7.6,0),4.6))
			k.hear(g,"el_shot_fire",k.at,0.,.8)
			k.hear(g,"flame",k.at,-3.,.7)
		var u=t/WARN
		var x=lerpf(-3.,12.,pow(u,1.2))
		for i in 2:g.pyro.flame(k.spot(Vector3(x-.4*i,.15,trail(x))),1.05)
		if randf()<dt*22.:
			var y=randf_range(-3.,x)
			g.pyro.flame(k.spot(Vector3(y,.1,trail(y))),.75)
		k.sparks(g,k.spot(Vector3(x,.3,trail(x))),2)
		for i in 4:k.crack(marks[i],u)
		k.strip(g,k.p(x-1.6,trail(x)),k.p(x,trail(x)),.8,60,9,3.,"run",null,"FIRE")
		k.tremble(g,k.at,.6*u*u)
		if u>.6 and randf()<dt*18.:
			var v=PITS[randi()%3]
			k.steam(g,k.spot(Vector3(v[0],.2,v[1])),Vector3(0,3.4,0),.8,.8,.5,Color("c9b48a"))
	func run(g,t,dt):
		for i in 3:
			if on(t,dt,.05+.36*i):
				var q=k.p(PITS[i][0],PITS[i][1])
				k.boom(g,q,1.12+.1*i,4.3,420,30,"pit%d"%i)
				k.pillar(g,q)
				for s in slabs.slice(i*4,i*4+4):s[0].visible=true
			fly(i,t-.05-.36*i)
		if on(t,dt,1.45):
			var q=k.p(-7.6,0)
			k.boom(g,q,1.3,5.4,520,32,"tanker")
			k.pillar(g,q)
			tanker.visible=false
			shell.visible=true
			for i in 4:g.fx_field.kindle(g,k.p(-10.4+i*1.9,.3),1.5,24.)
			for i in 3:g.arena.wreckage.scatter(g,g.surface(k.p(-9.+i*1.6,0),1.6),k.way(sin(i*2.),1),"drum","b9b6a8",5)
		if on(t,dt,1.6):
			for x in [-2.,.6,5.4,9.8]:g.fx_field.fire(g,k.p(x,trail(x)),6.5)
			for v in PITS:g.fx_field.kindle(g,k.p(v[0],v[1]+.6),1.5,22.)
		return t>2.4
	func fly(i,t):
		if t<=0.:return
		for j in 4:
			var s=slabs[i*4+j]
			var d=Vector3(cos(s[1]),0,sin(s[1]))
			k.toss(s[0],Vector3(s[2][0],.1,s[2][1])+d*.5,Vector3(s[2][0],.18,s[2][1])+d*(2.+.25*(j%2)),2.+.4*j,t/.8,Vector3(2.,1.,-3.),Vector3(0,-s[1],.5+.12*(j%3)))
	func rest(g):
		tanker.visible=false
		shell.visible=true
		for s in slabs:s[0].visible=true
		for i in 3:fly(i,9.)
		k.block(g,-7.6,0,3.8,.95)

# 8 Dry Dock: a box hangs from a yard crane by its last two ropes.
class Box:
	extends Frame.Piece
	const HIGH=6.
	const REST=Vector3(.02,.34,.05)
	var load_
	var spill
	var ropes
	var shade
	var mark
	func _init():
		SITES=[[19.6,13.4,67],[17.5,20.6,37],[11.2,-27.4,352]]
		ROOM=[[0,0,1.5,1.5],[7.2,0,3.4,2.2]]
		WARN=1.6
		WIDE=5.
		HARM=[[7.2,.6],[8.6,-.4]]
		FILM=[.4,.78,.9,1.4]
	func build():
		var paint="c98a34"
		k.model(func(g):
			g.box(Vector3(0,.3,0),Vector3(2.7,.6,2.7),"77726c")
			P.hazard(g,Vector3(0,.34,1.37),2.6,.34,9)
			P.truss(g,Vector3(0,.6,0),Vector3(0,10.4,0),1.3,9,paint,.075)
			P.truss(g,Vector3(-3.6,10.8,0),Vector3(9.8,10.8,0),.9,13,paint,.06)
			g.rod(Vector3(0,10.6,0),Vector3(0,13.2,0),.16,paint,.8,7)
			for x in [-3.2,8.8]:g.rod(Vector3(0,13.1,0),Vector3(x,11.2,0),.05,IRON,1.,4)
			for i in 3:g.box(Vector3(-3.+i*.5,9.9,0),Vector3(.44,1.7,1.3),"8f887c")
			g.box(Vector3(.2,9.4,1.1),Vector3(1.5,1.6,1.3),"c9bfa8")
			g.box(Vector3(.2,9.4,1.78),Vector3(1.2,.9,.05),"243036")
			g.box(Vector3(7.2,10.2,0),Vector3(1.4,.5,1.2),IRON)
			P.ladder(g,Vector3(-.3,.6,.75),Vector3(-.3,10.,.75),.44,26,"8f6a30"),Vector3.ZERO,Geo.Paint.RIG)
		k.wall(0,0,1.36,1.36)
		ropes=k.model(func(g):
			for x in [-2.6,2.6]:
				for z in [-1.,1.]:
					if x>0. and z>0.:continue
					g.rod(Vector3(7.2+x,HIGH+2.6,z),Vector3(7.2+signf(x)*.4,10.,z*.4),.04,"26232a",1.,4))
		load_=k.model(func(g):Props.container(g,"3f6a78",Vector3.ZERO,0.),Vector3(7.2,HIGH,0),Geo.Paint.RIG)
		spill=k.model(func(g):
			for s in [-1,1]:g.box(Vector3(3.3,1.2,s*1.75),Vector3(.1,2.2,1.05),"35596a",Vector3(.1,s*1.1,.12))
			for i in 22:
				var x=3.4+.55*sqrt(i)
				g.box(Vector3(x+.4*sin(i*3.),.24+.2*float(i%5==0),.95*sin(i*2.4)*(.6+.1*sqrt(i))),Vector3(.7,.46,.56),["a17c50","8f6c45","b59a6a","6f7a78"][i%4],Vector3(.2*sin(i),i*1.3,.15*cos(i)))
			for i in 9:g.rod(Vector3(4.+i*.3,.12,1.6*sin(i*2.)),Vector3(4.3+i*.3,.14,1.6*sin(i*2.)+.2),.1,["c39a37","b9bbb4"][i%2],1.,8))
		spill.visible=false
		k.trigger(1.5,1.7,.5,.42,func(g):
			Frame.box(g,.5,.4)
			g.rod(Vector3(-.36,1.45,0),Vector3(.36,1.45,0),.28,"26232a",1.,11)
			for s in [-1,1]:g.solid(Vector3(s*.42,1.45,0),Vector3(.7,.08,.7),"d9a13f",1.,Vector3(0,0,PI*.5),12),2.15)
	func hang(t,wild):
		load_.rotation=Vector3(.05*wild*sin(t*3.),.05*sin(t*.7),.02+.03*sin(t*.9)+.1*wild*sin(t*2.3))
		ropes.rotation.z=.004*sin(t*.9)
	func idle(g,dt):
		hang(g.run_time,0.)
		if randf()<dt*.7:k.crumbs(g,k.spot(Vector3(7.2+randf_range(-2.,2.),HIGH,0)),1)
	func struck(_g):load_.rotation.z=.09
	func warn(g,t,dt):
		if not shade:
			shade=k.shadow(g,k.p(7.2,0),Vector2(1.6,.8),0.)
			mark=k.cracks(g,k.p(7.2,0),3.7)
			k.hear(g,"far_box",k.p(7.2,0),2.,.8)
			k.hear(g,"sign_creak",k.at,-2.,.6)
		var u=t/WARN
		hang(t*3.,u)
		if t>.8:load_.rotation.z+=.24*smoothstep(.8,1.,t)
		if on(t,dt,.8):
			k.hear(g,"far_door",k.p(7.2,0),2.,1.2)
			k.sparks(g,k.spot(Vector3(9.6,8.4,0)),18)
			k.thump(g,k.p(7.2,0),.25)
		shade.scale=Vector3(1.9+2.4*u,1.,1.+1.2*u)
		k.crack(mark,u)
		if randf()<dt*20.:k.crumbs(g,k.spot(Vector3(7.2+randf_range(-2.8,2.8),load_.position.y,randf_range(-1,1))),1)
	func begin(g):
		k.hear(g,"wreck",k.p(7.2,0),-4.,1.3)
	func run(g,t,dt):
		ropes.visible=false
		var down=sqrt(HIGH/11.)
		load_.position.y=k.fall(t,HIGH,.035)
		if t<down:
			load_.rotation.z=lerpf(.3,.12,t/down)
			return false
		var c=k.p(7.2,0)
		if on(t,dt,down):
			spill.visible=true
			k.thump(g,c,1.35)
			for v in [["boom",0.,.8],["wreck",2.,.6],["fall_metal",2.,.55]]:k.hear(g,v[0],c,v[1],v[2])
			k.dust(g,c,26,1.9,7.5)
			k.smash(g,c,3.4,170)
			for x in [-2.,2.]:g.arena.terrain.impact(k.p(7.2+x,0),.72)
			k.strip(g,k.p(4.6,0),k.p(9.8,0),1.75,900,48,6.,"crush")
			k.round_(g,c,6.2,95,12,15.,"shock")
			k.sparks(g,k.spot(Vector3(7.2,.6,1.2)),22)
			g.arena.wreckage.scatter(g,g.surface(k.p(10.6,0),1.),k.way(1,0),"drum","3f6a78",10)
			for x in [4.4,10.]:g.pyro.emit(g.pyro.WAVE,k.spot(Vector3(x,.14,0)),Vector3.ZERO,9.,.6,0.,.7)
		var u=clampf((t-down)/.75,0.,1.)
		load_.rotation=Vector3(.12,0,.12).lerp(REST,1.-pow(1.-u,2.))
		spill.position=Vector3(7.2,0,0)
		spill.rotation.y=load_.rotation.y
		spill.scale=Vector3.ONE*lerpf(.7,1.,u)
		return t>down+.95
	func rest(g):
		ropes.visible=false
		load_.position=Vector3(7.2,-.05,0)
		load_.rotation=REST
		spill.visible=true
		spill.position=Vector3(7.2,0,0)
		spill.rotation.y=REST.y
		spill.scale=Vector3.ONE
		k.block(g,7.2,0,3.05,1.25,REST.y)

# 9 Line Nine: an ore wagon on a slope, held by one chock.
class Wagon:
	extends Frame.Piece
	const LONG=25.
	const END=Vector3(.62,.62,0)
	var car
	var spill
	var was=0.
	var clack=0.
	func _init():
		SITES=[[12,-18,15],[-19.5,-15,0],[27,-21,15]]
		ROOM=[[-13.,0,5.,1.7]]
		WARN=1.5
		WIDE=5.
		HARM=[[0,0],[9.,.5]]
		FILM=[1.,1.9,2.25,2.7]
	func build():
		k.model(func(g):
			for i in 46:
				var x=-18.4+i*.82
				if i%9!=4:g.box(Vector3(x,.04,0),Vector3(.27,.11,2.5),["594639","4d3d33","614c3c"][i%3],Vector3(0,.05*sin(i*3.),0))
				if i%2==0:
					for s in [-1,1]:g.box(Vector3(x+.41,.13,s*.76),Vector3(1.66,.13,.11),"9a9792" if i%7 else "8a6a50")
			# Two buffers nobody trusted, on a heap of sleepers.
			g.box(Vector3(18.7,.95,0),Vector3(.4,.5,2.6),"9a4430",Vector3(0,.08,.1))
			for s in [-1,1]:
				g.rod(Vector3(18.7,1.,s*.8),Vector3(20.2,.05,s*.8),.11,"4b4a46",1.,5)
				g.rod(Vector3(18.5,.98,s*.8),Vector3(18.2,.98,s*.8),.18,"77736a",1.,9))
		car=k.model(func(g):Rail.hopper(g,0),Vector3(-13.,.12,0),Geo.Paint.RIG)
		k.wall(-13.,0,4.7,1.25)
		spill=k.model(func(g):
			for i in 34:
				var r=.5*sqrt(i)
				g.solid(Vector3(cos(i*2.4)*r*1.3,.12+.5*maxf(0.,1.-r*.5),sin(i*2.4)*r),Vector3(1.1,.5,1.),["5b4438","6b4f40","4d3a31"][i%3],.5,Vector3(.2*sin(i),i,.2),6),Vector3.ZERO,Geo.Paint.OUTDOOR)
		spill.visible=false
		k.trigger(-7.7,1.35,.5,.4,func(g):
			g.box(Vector3(-.1,.3,-.5),Vector3(.7,.5,.5),"9c3b2a",Vector3(0,0,.3))
			g.box(Vector3(0,.55,.1),Vector3(.8,1.,.6),"9c3b2a")
			P.hazard(g,Vector3(0,.5,.42),.74,.36,4)
			g.rod(Vector3(.1,1.,0),Vector3(.55,1.75,0),.06,IRON,1.,6)
			g.solid(Vector3(.58,1.82,0),Vector3(.2,.2,.2),"d9a13f",1.,Vector3.ZERO,7),2.)
	func idle(g,dt):
		car.position.x=-13.+.02*sin(g.run_time*1.3)
		if randf()<dt*.5:k.steam(g,k.spot(Vector3(-9.,.4,1.)),g.world(k.way(.3,1)*1.6,.2),.5,.7,.35)
	func warn(g,t,dt):
		if t<=dt:
			k.hear(g,"re_steam",k.p(-9.,0),-2.,1.3)
			k.hear(g,"scrape",k.p(-9.,0),0.,.8)
			k.arrows(g,k.p(-7.5,0),k.p(12.5,0),1.7)
			k.cracks(g,k.p(16.,0),4.2)
		if on(t,dt,.7):k.hear(g,"far_metal",k.p(-9.,0),0.,.7)
		var u=t/WARN
		car.position.x=-13.+1.1*u*u
		k.tremble(g,k.at,.2+.4*u)
		for s in [-1,1]:
			if randf()<dt*30.:k.sparks(g,k.spot(Vector3(car.position.x+3.,.2,s*.9)),2)
	func begin(g):
		was=car.position.x
		k.hear(g,"far_horn",k.p(-10.,0),-8.,1.5)
	func run(g,t,dt):
		var x=minf(-11.9+1.6*t+4.6*t*t,-11.9+LONG+.2)
		if was<LONG-11.9:
			car.position.x=x
			car.position.y=.12+.02*sin(t*40.)
			clack-=dt
			if clack<=0.:
				clack=maxf(.09,.34-.13*t)
				k.hear(g,"far_metal",k.p(x,0),1.,1.3)
				k.smash(g,k.p(x+4.6,0),1.7,130)
				k.tremble(g,k.p(x,0),1.)
			var fast=minf(1.,t*.6)
			k.strip(g,k.p(was+3.,0),k.p(x+4.9,0),1.75,650,46,15.,"roll",(k.way(1,0)+k.way(0,1)*.35*(1. if randf()<.5 else -1.)).normalized())
			for s in [-1,1]:
				k.sparks(g,k.spot(Vector3(x+randf_range(-3.6,3.6),.2,s*.85)),2 if fast>.5 else 1,k.way(-1,.5*s))
				if randf()<dt*26.:g.air.puff(k.spot(Vector3(x-3.,.4,s*1.3)),g.world(k.way(-.3,s)*2.2,.7),g.air.DUST,.7,2.8,3.4,Color("8f8272"),.45,1.5,-.05)
			was=x
			k.notes={"t":t}
			if x<LONG-11.9:return false
			var c=k.p(17.,0)
			k.thump(g,c,1.3)
			k.boom(g,c,.9,5.2,260,24,"end")
			for v in [["wreck",2.,.6],["fall_metal",2.,.6],["scrape",0.,.5]]:k.hear(g,v[0],c,v[1],v[2])
			k.dust(g,c,22,1.9,7.)
			g.arena.wreckage.scatter(g,g.surface(c,1.8),k.way(1,0),"drum","7a5a44",12)
			spill.visible=true
			return false
		var u=clampf((t-k.notes.t)/.85,0.,1.)
		over(u)
		if on(u,dt/.85,.8):
			k.thump(g,k.p(15.,1.),.7)
			k.dust(g,k.p(15.,2.),12,1.5,4.)
		return u>=1.
	# It climbs the stop, slews across the track and lies down on its side.
	func over(u):
		var e=1.-pow(1.-u,1.8)
		car.position=Vector3(13.3+1.4*e,.12+1.9*sin(PI*u)*.6+.75*u,.5*e)
		car.rotation=Vector3(1.25*smoothstep(.15,1.,u),-.5*e,0)
		spill.position=Vector3(15.2,0,2.4)
		spill.scale=Vector3.ONE*maxf(.05,smoothstep(.3,1.,u))
	func rest(g):
		spill.visible=true
		over(1.)
		k.block(g,14.7,.5,4.2,1.25,-.5)

# 10 Tollway: a car carrier whose straps have rotted. Its load comes off
# backwards, one after the other.
class Cars:
	extends Frame.Piece
	const COAT=["8c3b2c","4d6a78","b9a36a","5f6a45"]
	const GOAL=[[19.5,.7,.5,0.],[14.6,-1.3,-.35,0.],[10.2,1.2,.9,PI],[6.2,-.5,-.2,0.]]   # x, z, turn, roll
	var cars=[]
	var lamps=[]
	var truck
	var rung={}
	func _init():
		SITES=[[3,9,0],[3,-12,0],[10.5,9,0]]
		ROOM=[[-6.4,0,6.6,1.7]]
		WARN=1.7
		WIDE=6.
		HARM=[[6.,0],[11.,.6]]
		FILM=[.55,1.2,2.1,3.2]
	func deck(x):return 1.15+maxf(0.,-(x+1.))*.14 if x<0. else maxf(0.,1.15-(x)*.46)
	func build():
		truck=k.model(func(g):
			for x in [-10.6,-9.4,-3.2,-2.1]:
				for s in [-1,1]:
					g.rod(Vector3(x,.48,s*.82),Vector3(x,.48,s*1.16),.48,"26232a",1.,14)
					g.rod(Vector3(x,.48,s*1.14),Vector3(x,.48,s*1.2),.24,"6d6a64",1.,9)
			g.box(Vector3(-6.4,.74,0),Vector3(11.4,.26,1.),IRON)
			# Two tracks, high at the cab and low at the ramp.
			for s in [-1,1]:
				for i in 11:
					var x=-11.4+i*1.06
					g.box(Vector3(x,deck(x)-.1,s*.8),Vector3(1.08,.12,.66),"77818a" if i%3 else "8a6a50",Vector3(0,0,-.139))
					g.rod(Vector3(x,.8,s*.95),Vector3(x,deck(x)-.1,s*.95),.05,"5f6a6c",1.,5)
				for i in 3:g.box(Vector3(.45+i*.8,.98-i*.38,s*.8),Vector3(.94,.1,.66),"9c6a34",Vector3(0,0,-.44))
				for i in 4:g.rod(Vector3(-10.8+i*3.,deck(-10.8+i*3.),s*1.16),Vector3(-10.8+i*3.,deck(-10.8+i*3.)+1.5,s*1.16),.055,"5f6a6c",1.,5)
			# Cab at the far end.
			g.solid(Vector3(-13.,1.6,0),Vector3(2.,2.3,2.3),"9c6a34",.9,Vector3.ZERO,8)
			g.box(Vector3(-13.9,2.,0),Vector3(.3,.8,1.8),"25272a")
			for s in [-1,1]:g.box(Vector3(-13.,2.05,s*1.1),Vector3(1.,.7,.08),"25272a")
			for s in [-1,1]:g.rod(Vector3(-13.2,.5,s*.8),Vector3(-13.2,.5,s*1.16),.5,"26232a",1.,14),Vector3.ZERO,Geo.Paint.RIG)
		k.wall(-6.6,0,7.5,1.25)
		var state=k.arena.rng.state
		for i in 4:
			var n=Node3D.new()
			k.root.add_child(n)
			var body=k.arena.car(Vector2.ZERO,0.,COAT[i],i%2==1,false,true).build(n,Geo.Paint.VEHICLE)
			body.rotation.y=PI*.5
			cars.append(n)
			lamps.append(k.glow(func(g):
				for s in [-1,1]:
					for x in [-2.5,2.5]:g.box(Vector3(x,.72,s*.8),Vector3(.12,.16,.3),"ff8a2a"),Vector3.ZERO,n))
			lamps[i].visible=false
			seat(i,-2.6-i*3.05)
		k.arena.rng.state=state
		k.trigger(.5,1.75,.5,.4,func(g):
			Frame.box(g,.5,.38)
			g.rod(Vector3(-.2,1.2,-.1),Vector3(-1.6,1.6,-.7),.05,"d9a13f",1.,5))
	func seat(i,x):
		cars[i].position=Vector3(x,deck(x),0)
		cars[i].rotation=Vector3(0,0,-.139 if x<-1. else 0.)
	func idle(g,dt):
		if randf()<dt*.8:cars[0].rotation.x=.012*sin(g.run_time*5.)
	func warn(g,t,dt):
		if t<=dt:
			k.hear(g,"sign_creak",k.at,-1.,.7)
			k.arrows(g,k.p(2.4,0),k.p(20.,0),2.3)
		var u=t/WARN
		for i in 4:
			if on(t,dt,.35*i+.1):
				k.hear(g,"alarm" if i==0 else "far_door",k.at,-4.,1.+.1*i)
				k.sparks(g,k.spot(Vector3(-2.-i*3.,2.,1.)),10)
				rung[i]=true
			if rung.has(i):lamps[i].visible=fposmod(t*2.6+i*.3,1.)<.5
			seat(i,-2.6-i*3.05+.9*u*u)
		k.tremble(g,k.at,.3*u)
	func run(g,t,dt):
		var all=true
		for i in 4:
			var s=t-.62*i
			var e=GOAL[i]
			if s<=0.:
				all=false
				seat(i,-1.7-i*3.05+.8*minf(t,1.))
				continue
			var from=-1.7-i*3.05+.8*minf(.62*i,1.)
			var span=1.25+.05*e[0]
			var u=minf(1.,s/span)
			if u<1.:all=false
			var was=cars[i].position
			drive(i,from,u)
			var now=cars[i].position
			lamps[i].visible=u<1. and fposmod(t*2.6+i*.3,1.)<.5
			if u<1. and now.x>-.4:
				k.strip(g,k.p(was.x+.6,was.z),k.p(now.x+2.4,now.z),1.35,460,34,14.,"car%d"%i,(k.way(1,0)+k.way(0,1)*(.4 if i%2 else -.4)).normalized())
				if fposmod(s,.12)<=dt:k.smash(g,k.p(now.x+2.2,now.z),1.4,90)
				if randf()<dt*30.:k.sparks(g,k.spot(now+Vector3(-1.6,.2,randf_range(-1,1))),3,k.way(-1,0))
				if randf()<dt*26.:g.air.puff(k.spot(now+Vector3(-2.,.3,0)),g.world(k.way(-.4,randf_range(-1,1))*2.,.6),g.air.DUST,.6,2.4,2.8,Color("8f8780"),.42,1.6,-.05)
			if s-dt<.42 and s>=.42:
				k.thump(g,k.p(3.,0),.6)
				k.hear(g,"wreck",k.p(4.,0),-1.,1.+.1*i)
				k.dust(g,k.p(3.4,0),8,1.2,4.)
			if s-dt<span and u>=1.:
				k.hear(g,"crush",k.p(e[0],e[1]),0.,.8)
				k.dust(g,k.p(e[0],e[1]),7,1.2,3.)
				k.thump(g,k.p(e[0],e[1]),.45)
		if not all:return false
		if fposmod(t,99.)>0. and not rung.has("end"):
			rung["end"]=t+.35
			for z in 5:g.pyro.flame(k.spot(Vector3(GOAL[0][0]+2.,.8,GOAL[0][1])),1.)
		if on(t,dt,rung.end):
			k.boom(g,k.p(GOAL[0][0],GOAL[0][1]),1.1,4.4,300,26,"fuel")
			for j in 3:g.fx_field.kindle(g,k.p(GOAL[0][0]+j*1.2-1.2,GOAL[0][1]),1.2,18.)
		return t>rung.end+.5
	func drive(i,from,u):
		var e=GOAL[i]
		# Fast at first, scraping to a halt.
		var x=lerpf(from,e[0],1.-pow(1.-u,1.9))
		var out=smoothstep(1.5,e[0],x)
		var flip=smoothstep(.34,.9,u)
		var hop=(.9 if e[3] else .22)*sin(PI*flip)
		cars[i].position=Vector3(x,deck(x)+hop+(1.42*flip if e[3] else 0.),e[1]*out)
		cars[i].rotation=Vector3(e[3]*flip,e[2]*out,0. if x>1. else -.2)
	func rest(g):
		for i in 4:
			drive(i,-2.,1.)
			lamps[i].visible=false
			var e=GOAL[i]
			k.block(g,e[0],e[1],2.45,1.05,e[2])
