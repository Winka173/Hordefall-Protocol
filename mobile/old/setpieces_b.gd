extends RefCounted
# The big moments of regions 11 to 21. The frame is setpiece.gd, regions without
# a row have none.
const Frame=preload("res://old/setpiece.gd")
const P=preload("res://old/landmark_parts.gd")
const Geo=preload("res://old/geometry.gd")
const IRON="3d3b3a"
const RUST="7b4a30"
const STONE="8f887c"
const SOOT="2b2626"
static var BOOK={11:Penstock,12:Logs,13:Grain,14:Blister,15:Face,16:Floe,17:Whirl,18:Balloon,19:Siege,20:Sled,21:Dewar}

# 11 Spillway: the whole lake still leans on this blind flange.
class Penstock:
	extends Frame.Piece
	const LONG=27.
	const MOUTH=-2.
	var lid
	var bolts
	var rush
	var veil
	var wave
	var trunks=[]
	var ends=[]
	func _init():
		SITES=[[37,-19,-90],[-37,-17,-90],[4.5,-3,255]]
		STILL=true
		ROOM=[[-6.2,0,4.3,1.9]]
		WARN=1.8
		WIDE=6.
		HARM=[[5.,0],[14.,1.]]
		FILM=[.35,1.,1.9,3.2]
	func build():
		k.model(func(g):
			# Out of its concrete block, on three saddles.
			g.solid(Vector3(-9.4,1.7,0),Vector3(2.2,3.4,3.7),STONE,.92,Vector3.ZERO,8)
			g.box(Vector3(-9.4,3.5,0),Vector3(2.3,.18,3.6),"a49c8e")
			g.rod(Vector3(-8.6,1.65,0),Vector3(MOUTH,1.65,0),1.22,"6b7a76",1.,18)
			for x in [-8.1,-5.9,-3.9]:g.rod(Vector3(x-.09,1.65,0),Vector3(x+.09,1.65,0),1.34,"55635f",1.,18)
			g.rod(Vector3(MOUTH-.26,1.65,0),Vector3(MOUTH,1.65,0),1.56,"55635f",1.,18)
			for x in [-7.,-4.9,-2.9]:
				g.box(Vector3(x,.35,0),Vector3(.5,.7,2.5),STONE)
				for s in [-1,1]:g.box(Vector3(x,.9,s*1.1),Vector3(.4,.8,.24),IRON,Vector3(s*.3,0,0))
			for i in 7:P.scab(g,Vector3(-8.+i*.86,2.1+.3*sin(i*2.),1.08-.1*absf(sin(i*2.))),.9,.3,RUST,i,.1)
			for i in 5:g.box(Vector3(-7.6+i*1.2,.62,1.12),Vector3(.12,.8,.05),RUST),Vector3.ZERO,Geo.Paint.RIG)
		k.wall(-6.2,0,4.3,1.5)
		lid=k.model(func(g):
			g.rod(Vector3(0,0,0),Vector3(.2,0,0),1.52,"7d4a36",1.,18)
			g.rod(Vector3(.2,0,0),Vector3(.32,0,0),1.05,"6b3f2f",.9,16)
			P.hazard(g,Vector3(.34,-.1,0),1.7,.42,6,"d9a13f",IRON,Vector3(0,PI*.5,0)),Vector3(MOUTH,1.65,0),Geo.Paint.RIG)
		bolts=k.model(func(g):
			for i in 16:g.rod(Vector3(.1,cos(i*TAU/16.)*1.38,sin(i*TAU/16.)*1.38),Vector3(.44,cos(i*TAU/16.)*1.38,sin(i*TAU/16.)*1.38),.1,"b0aca0",1.,6),Vector3(MOUTH,1.65,0))
		rush=k.jet(1.15,2.5,11.,Frame.WATER,Vector3(MOUTH+.1,1.65,0))
		rush.rotation.z=-PI*.5
		rush.material_override.set_shader_parameter("bend",1.35)
		veil=k.jet(1.3,3.6,8.,["dfe8e8","a9bfc4","7f999f",1.8,.2,.3,.6],Vector3(MOUTH+.1,1.8,0))
		veil.rotation.z=-PI*.5
		wave=k.river(MOUTH+3.,0,LONG,5.,true)
		for i in 6:
			ends.append([17.+i%3*2.6+k.dice.randf(),-3.4+i*1.35,k.dice.randf_range(-.9,.9),k.dice.randf_range(3.6,5.2)])
			var n=k.model(func(g):
				var l=ends[i][3]*.5
				g.rod(Vector3(0,0,-l),Vector3(0,0,l),.34,["6a5644","59483a","75614c"][i%3],.84,8)
				g.rod(Vector3(0,.1,-l*.3),Vector3(.5,.7,-l*.3+.2),.1,"59483a",.5,5)
				g.rod(Vector3(0,0,l*.4),Vector3(-.6,.5,l*.4),.08,"59483a",.5,5),Vector3(0,-3,0),Geo.Paint.TIMBER)
			n.visible=false
			trunks.append(n)
		k.trigger(-3.5,2.15,.5,.42,func(g):
			g.rod(Vector3(0,.0,0),Vector3(0,1.2,0),.2,"9c3b2a",1.,9)
			g.solid(Vector3(0,.1,0),Vector3(1.1,.2,.9),"4a4644",1.,Vector3.ZERO,8)
			g.box(Vector3(0,.78,0),Vector3(.9,.76,.62),"9c3b2a")
			P.hazard(g,Vector3(0,.7,.33),.8,.32,5)
			P.ring(g,Vector3(0,1.34,.0),.42,.05,"d9a13f",14)
			for i in 4:g.rod(Vector3(0,1.34,0),Vector3(cos(i*PI*.5)*.42,1.34,sin(i*PI*.5)*.42),.035,"d9a13f",1.,4)
			g.rod(Vector3(0,.9,-.3),Vector3(0,1.4,-1.),.12,IRON,1.,7),1.95)
	func leak(g,n):
		for i in n:
			var a=randf()*TAU
			var v=k.spot(Vector3(MOUTH+.15,1.65+cos(a)*1.45,sin(a)*1.45))
			g.particle(v,g.world(k.way(1,sin(a))*randf_range(1.,4.),cos(a)*2.6),.06,"cfe4e8",.8,true)
	func idle(g,dt):
		if randf()<dt*14.:leak(g,1)
	func struck(g):leak(g,14)
	func warn(g,t,dt):
		if t<=dt:
			k.hear(g,"far_hull",k.at,1.,.8)
			k.hear(g,"re_steam",k.at,-6.,.6)
			k.arrows(g,k.p(MOUTH+1.5,0),k.p(LONG-2.,0),4.4,"8fc3d6")
		var u=t/WARN
		for x in [.5,.85,1.15,1.4,1.6]:
			if on(t,dt,x):
				k.hear(g,"metal",k.p(MOUTH,0),-2.,1.2+x*.3)
				k.sparks(g,k.spot(Vector3(MOUTH+.3,1.65+1.3*cos(x*9.),1.3*sin(x*9.))),12,k.way(1,0))
				k.tremble(g,k.at,1.)
		lid.position=Vector3(MOUTH+.12*u*absf(sin(t*31.)),1.65,0)
		bolts.position=lid.position
		k.tremble(g,k.at,.2+.7*u)
		if randf()<dt*90.*u:leak(g,2 if g.reduced else 5)
		if randf()<dt*18.*u:k.steam(g,k.spot(Vector3(MOUTH+.6,1.65,randf_range(-1.6,1.6))),g.world(k.way(1,0)*4.,.6),1.,.9,.5)
	func begin(g):
		bolts.visible=false
		k.hear(g,"boom",k.at,-2.,.7)
		k.hear(g,"wreck",k.at,-1.,.6)
		k.thump(g,k.p(MOUTH,0),1.1)
		k.spray(g,k.p(MOUTH+1.,0),30,1.7,k.way(1,0))
	func run(g,t,dt):
		const LAST=3.4
		k.toss(lid,Vector3(MOUTH,1.65,0),Vector3(21.,.16,-4.6),1.6,t/1.15,Vector3(5.,3.,9.),Vector3(0,.4,-PI*.5+.06))
		if on(t,dt,1.15):
			k.thump(g,k.p(21.,-4.6),.5)
			k.hear(g,"fall_metal",k.p(21.,-4.6),0.,.7)
		var power=1.-smoothstep(LAST-.7,LAST+.7,t)
		k.grow(g,rush,minf(1.,t*3.4),power,true)
		k.grow(g,veil,minf(1.,t*3.),.75*power,true)
		var u=clampf((t-.12)/1.9,0.,1.)
		var far=1.-pow(1.-u,1.55)
		k.flow(g,wave,far,dt)
		var x=MOUTH+3.+LONG*far
		k.strip(g,k.p(MOUTH+1.,0),k.p(minf(x,9.),0),1.7,190,17,17.,"jet%d"%int(t/.8),k.way(1,0))
		if u<1.:
			k.strip(g,k.p(x-1.4,-3.8),k.p(x-1.4,3.8),1.7,260,22,16.,"wave",k.way(1,0))
			if fposmod(t,.16)<=dt:k.smash(g,k.p(x,randf_range(-3.,3.)),2.2,46)
		if t<LAST:
			k.wash(g,k.p(6.,0),k.way(1,0),3.4,dt)
			k.wash(g,k.p(minf(x-1.,16.),0),k.way(1,0),4.,dt)
			if fposmod(t,.55)<=dt:k.hear(g,"splash",k.p(8.,0),1.,.45)
			k.tremble(g,k.p(4.,0),.7)
			for i in 2 if g.reduced else 5:
				var q=k.p(randf_range(7.,11.),randf_range(-3.,3.))
				k.spray(g,q,1,1.5,k.way(1,randf_range(-.8,.8)))
				k.steam(g,g.surface(q,.6),g.world(k.way(1,randf_range(-1.,1.))*4.,2.),2.2,1.3,.4)
		float_(t)
		var gone=clampf((t-LAST)/3.,0.,1.)
		wave.mat.set_shader_parameter("fade",1.-gone)
		if on(t,dt,LAST) and g.op.enabled:
			for v in [6.,11.,16.,21.]:g.op.elements.soak(k.p(v,1.4*sin(v)),2.8,70.)
		if on(t,dt,2.2):k.hear(g,"wreck",k.p(19.,0),-4.,.6)
		return gone>=1.
	func float_(t):
		for i in 6:
			var s=clampf((t-.25-.09*i)/2.1,0.,1.)
			trunks[i].visible=s>0.
			var u=1.-pow(1.-s,1.6)
			var e=ends[i]
			trunks[i].position=Vector3(lerpf(MOUTH,e[0],u),lerpf(1.3,.32+.26*(i%2),minf(1.,u*2.4))+.3*absf(sin(u*11.+i))*(1.-u),e[1]*minf(1.,u*1.8))
			trunks[i].rotation=Vector3(.16*sin(u*14.)*(1.-u)+.05*(i%2),e[2]+(1.-u)*4.*(1. if i%2 else -1.),(1.-u)*9.)
	func rest(g):
		bolts.visible=false
		rush.visible=false
		veil.visible=false
		wave.node.visible=false
		k.toss(lid,Vector3.ZERO,Vector3(21.,.16,-4.6),1.,1.,Vector3.ZERO,Vector3(0,.4,-PI*.5+.06))
		float_(99.)
		for e in ends:k.block(g,e[0],e[1],.4,e[3]*.5,e[2],true)

# 12 Black Pine: a deck of trunks above the lane, held by one chain.
class Logs:
	extends Frame.Piece
	const ROWS=[[-1.5,.5],[-.5,.5],[.5,.5],[1.5,.5],[-1.,1.36],[0.,1.36],[1.,1.36],[-.5,2.22],[.5,2.22]]
	const R=.48
	var logs=[]
	var stakes
	var chain
	var ends=[]
	func _init():
		SITES=[[-13.5,4.5,0],[-3,21,165],[-10.5,22.5,30]]
		STILL=true
		ROOM=[[0,0,2.5,3.7]]
		WARN=1.6
		WIDE=5.
		HARM=[[6.,0],[11.,1.]]
		FILM=[.35,.8,1.3,2.1]
	func build():
		k.model(func(g):
			for z in [-2.2,2.2]:
				g.box(Vector3(0,.02,z),Vector3(5.2,.2,.5),"4d3d33")
				for x in [-2.35]:g.rod(Vector3(x,0,z),Vector3(x-.1,2.6,z),.15,"59483a",.8,7)
			for i in 20:g.solid(Vector3(sin(i*2.4)*2.6,.04,cos(i*1.7)*3.8),Vector3(.5,.06,.2),["9b7b52","7b5f42"][i%2],.8,Vector3(0,i,0),5))
		stakes=k.model(func(g):
			for z in [-2.2,2.2]:g.rod(Vector3(2.35,0,z),Vector3(2.5,2.7,z),.15,"59483a",.8,7))
		chain=k.model(func(g):
			for z in [-2.2,2.2]:
				for i in 16:
					var a=PI*i/15.
					P.ring(g,Vector3(-cos(a)*2.35,.7+sin(a)*2.15,z),.12,.034,"77736a",6,Vector3(sin(i*PI*.5),0,cos(i*PI*.5))))
		for i in ROWS.size():
			var n=k.model(func(g):
				var c=["7a5f45","6a523c","84694c"][i%3]
				g.rod(Vector3(0,0,-3.3+.2*sin(i*2.)),Vector3(0,0,3.3+.2*cos(i*3.)),R,c,.93,10)
				for s in [-1,1]:
					var e=Vector3(0,0,s*(3.34+.2*sin(i*2.)))
					g.rod(e,e+Vector3(0,0,s*.05),R*.86,"c4a070",1.,10)
					g.rod(e,e+Vector3(0,0,s*.07),R*.4,"a37f55",1.,8)
				for j in 4:g.rod(Vector3(0,0,j*1.5-2.2),Vector3(cos(j*2.+i)*.62,sin(j*2.+i)*.62,j*1.5-2.1),.08,"59483a",.6,5)
				g.box(Vector3(0,R*.93,.4),Vector3(.4,.05,2.),"4f6236"),Vector3(ROWS[i][0],ROWS[i][1],0),Geo.Paint.TIMBER)
			logs.append(n)
			ends.append([22.-i*1.9+k.dice.randf()*.6,k.dice.randf_range(-.4,.4),k.dice.randf_range(-1.6,1.6)])
		k.wall(0,0,2.1,3.3)
		k.trigger(2.95,2.9,.4,.4,func(g):
			Frame.box(g,.4,.38)
			g.rod(Vector3(-.2,1.1,-.1),Vector3(-.6,1.5,-.6),.05,"77736a",1.,5))
	func idle(g,dt):
		if randf()<dt*.6:k.crumbs(g,k.spot(Vector3(randf_range(-1,1),2.4,randf_range(-3,3))),1)
	func struck(_g):logs[8].rotation.z+=.05
	func warn(g,t,dt):
		if t<=dt:
			k.hear(g,"sign_creak",k.at,0.,.5)
			k.arrows(g,k.p(3.4,0),k.p(21.,0),3.4)
		for x in [.45,.9,1.25]:
			if on(t,dt,x):
				k.hear(g,"far_branch",k.at,1.,1.2)
				k.hear(g,"planks",k.at,-4.,.8)
				k.tremble(g,k.at,1.)
				k.crumbs(g,k.spot(Vector3(2.4,1.8,2.2)),3)
		var u=t/WARN
		stakes.rotation.z=-.26*u*u
		for i in 9:
			logs[i].position=Vector3(ROWS[i][0]+.24*u*u,ROWS[i][1]+.03*absf(sin(t*24.+i))*u,0)
			logs[i].rotation.z=-.4*u*u
		k.tremble(g,k.at,.3*u)
	func begin(g):
		chain.visible=false
		k.hear(g,"wreck",k.at,-4.,1.2)
		k.hear(g,"fall_wood",k.at,2.,.6)
	# Its way in metres after s seconds: down from the deck, then rolling out.
	func way_(i,s):
		var u=clampf(s/(1.5+.05*ends[i][0]),0.,1.)
		var x=lerpf(ROWS[i][0]+.24,ends[i][0],1.-pow(1.-u,1.8))
		var y=maxf(R,ROWS[i][1]-9.*s*s*maxf(0.,1.-u))
		y+=.55*absf(sin(u*9.+i))*(1.-u)*float(u>.08)
		return Vector3(x,y if u<1. else R,ends[i][2]*u)
	func order(i):return .16*[4,3,1,0,3,2,0,2,1][i]
	func lay(i,s):
		logs[i].position=way_(i,s)
		logs[i].rotation=Vector3(0,ends[i][1]*minf(1.,s/2.),-(logs[i].position.x-ROWS[i][0])/R)
	func run(g,t,dt):
		stakes.rotation.z=-1.5*minf(1.,.17+t*3.)
		var all=true
		for i in 9:
			var s=t-order(i)
			if s<=0.:
				all=false
				continue
			var was=logs[i].position
			lay(i,s)
			var now=logs[i].position
			var fast=(now.x-was.x)/maxf(dt,.001)
			if now.x<ends[i][0]-.01:all=false
			if fast>2.5:
				k.strip(g,k.p(now.x+.2,-3.+now.z),k.p(now.x+.2,3.+now.z),.8,330,20,12.,"log%d"%i,k.way(1,0))
				if fposmod(s,.2)<=dt:k.smash(g,k.p(now.x+.5,now.z+randf_range(-2.4,2.4)),1.6,74)
				if randf()<dt*22.:g.air.puff(k.spot(Vector3(now.x-.4,.2,randf_range(-3,3))),g.world(k.way(-.3,randf_range(-.4,.4))*1.6,.7),g.air.DUST,.6,2.2,2.6,Color("8a7a5e"),.42,1.6,-.05)
				if randf()<dt*7.:g.air.puff(k.spot(Vector3(now.x,.5,randf_range(-3,3))),Vector3(randf_range(-1,1),2.4,randf_range(-1,1)),g.air.LEAF,.16,.16,1.6,Color("9b7b52"),.9,1.,-3.)
			if fposmod(s,.45)<=dt and fast>1.5:
				k.hear(g,"fall_wood",k.p(now.x,0),-1.,.7+.06*i)
				k.thump(g,k.p(now.x,0),.34)
		if on(t,dt,.2):k.dust(g,k.p(2.8,0),14,1.4,4.,Color("8a7a5e"))
		return all
	func rest(g):
		chain.visible=false
		stakes.rotation.z=-1.5
		for i in 9:
			lay(i,99.)
			k.block(g,ends[i][0],ends[i][2],R,3.2,ends[i][1],true)

# 13 Silos: the bin has rusted through. The corn runs out and buries the yard,
# and what hangs in the air afterwards only waits for one spark.
class Grain:
	extends Frame.Piece
	const HEAPS=[[3.4,0.,5.6,2.1],[6.6,.9,5.,1.5],[7.4,-1.7,4.4,1.2],[10.2,.2,4.8,.95],[4.4,2.6,3.6,1.]]
	var skin_
	var split
	var roof
	var heaps=[]
	var stream
	var cloud=0.
	func _init():
		SITES=[[-18,0,0],[7.5,7.5,15],[-3,7.5,345]]
		ROOM=[[0,0,2.9,2.9]]
		WARN=1.7
		WIDE=7.
		HARM=[[4.6,.4],[8.4,0.]]
		FILM=[.6,1.7,2.95,3.5]
	func shell(g,torn):
		for i in 20:
			var a=(i+.5)*TAU/20.
			var open=absf(angle_difference(a,0.))<.5
			if torn and open:continue
			var tint=["a9aca6","9a9e99","b2b4ac"][i%3]
			for y in 6:g.box(Vector3(cos(a)*2.45,1.05+y*1.3,sin(a)*2.45),Vector3(.07,1.26,.8),Color(tint).darkened(.05*(y%2)),Vector3(0,-a,0))
			if i%2==0:g.rod(Vector3(cos(a)*2.52,.4,sin(a)*2.52),Vector3(cos(a)*2.52,8.3,sin(a)*2.52),.05,"7d827f",1.,4)
		for y in 5:P.ring(g,Vector3(0,1.7+y*1.4,0),2.5,.045,"83877f",20,Vector3.UP,.55 if torn else 0.,TAU-.55 if torn else TAU)
	func build():
		k.model(func(g):
			g.solid(Vector3(0,.2,0),Vector3(5.8,.4,5.8),STONE,.97,Vector3.ZERO,18)
			P.ladder(g,Vector3(-1.75,.4,1.95),Vector3(-1.75,8.4,1.95),.5,22,"7d827f")
			g.rod(Vector3(-2.2,.5,-2.),Vector3(-1.,9.6,-1.),.16,"7d827f",1.,7)
			for i in 9:P.scab(g,Vector3(cos(i*.7-1.)*2.54,1.+.7*(i%4),sin(i*.7-1.)*2.54),.9,.3,RUST,i,1.-i*.7))
		skin_=k.model(func(g):shell(g,false),Vector3.ZERO,Geo.Paint.RIG)
		split=k.model(func(g):
			shell(g,true)
			for s in [-1,1]:
				for y in 6:g.box(Vector3(2.75+.24*sin(y*2.),1.05+y*1.3,s*(1.55+.1*y)),Vector3(.07,1.26,1.1),"8f948f",Vector3(.1*s,-s*1.2,.1*sin(y*3.)))
			g.solid(Vector3(.2,1.4,0),Vector3(4.5,2.6,4.5),"c79a45",.3,Vector3.ZERO,14),Vector3.ZERO,Geo.Paint.RIG)
		split.visible=false
		roof=k.model(func(g):
			g.solid(Vector3(0,.55,0),Vector3(5.3,1.1,5.3),"8c918d",.16,Vector3.ZERO,18)
			g.solid(Vector3(0,1.2,0),Vector3(.9,.4,.9),"6f7470",.8,Vector3.ZERO,10),Vector3(0,8.45,0),Geo.Paint.RIG)
		for v in HEAPS:
			var n=k.model(func(g):
				var d=RandomNumberGenerator.new()
				d.seed=int(v[0]*100.)
				g.solid(Vector3(0,v[3]*.5,0),Vector3(v[2],v[3],v[2]*.94),"c49640",.12,Vector3.ZERO,16)
				g.solid(Vector3(v[2]*.08,v[3]*.3,v[2]*.06),Vector3(v[2]*1.22,v[3]*.6,v[2]*1.1),"b98a38",.3,Vector3.ZERO,14)
				for i in 26:
					var a=d.randf()*TAU
					var r=v[2]*d.randf_range(.45,.72)
					g.solid(Vector3(cos(a)*r,.05,sin(a)*r),Vector3(d.randf_range(.3,.9),.1,d.randf_range(.3,.7)),["c49640","d4aa58","a97c30"][i%3],.4,Vector3(0,a,0),7),Vector3(v[0],0,v[1]),Geo.Paint.OUTDOOR)
			n.visible=false
			heaps.append(n)
		stream=k.jet(.75,1.7,6.4,["f2cf7d","cf9d42","8a6526",1.3,.05,.1,.3],Vector3(2.1,3.4,0))
		stream.rotation.z=-1.05
		stream.material_override.set_shader_parameter("bend",3.4)
		k.wall(0,0,2.45,2.45)
		k.trigger(2.9,1.7,.45,.4,func(g):
			Frame.box(g,.45,.38)
			g.rod(Vector3(-.2,.8,0),Vector3(-.9,1.,-.5),.16,"7d827f",1.,7))
	func trickle(g,n):
		for i in n:g.particle(k.spot(Vector3(2.55,randf_range(2.,4.),randf_range(-.5,.5))),g.world(k.way(1,randf_range(-.4,.4))*randf_range(.4,1.6),0.),.055,["e2b963","c49640"][i%2],1.1,true)
	func idle(g,dt):
		if randf()<dt*9.:trickle(g,1)
	func struck(g):trickle(g,16)
	func warn(g,t,dt):
		if t<=dt:
			k.hear(g,"far_groan1" if g.sound.samples.has("far_groan1") else "far_hull",k.at,1.,.8)
			k.cracks(g,k.p(6.4,0),4.6,"e0a63a")
		for x in [.4,.9,1.3]:
			if on(t,dt,x):
				k.hear(g,"metal",k.at,0.,.5+.2*x)
				k.sparks(g,k.spot(Vector3(2.5,1.+x*3.,0)),9)
				k.tremble(g,k.at,1.)
		var u=t/WARN
		skin_.scale=Vector3(1.+.035*u*absf(sin(t*19.)),1.,1.+.02*u*absf(sin(t*23.)))
		if randf()<dt*50.*u:trickle(g,3 if g.reduced else 7)
		if randf()<dt*9.:k.crumbs(g,k.spot(Vector3(1.6,8.,randf_range(-1.6,1.6))),1,Color("c7a868"))
	func begin(g):
		skin_.visible=false
		split.visible=true
		k.thump(g,k.p(2.5,0),.8)
		k.hear(g,"wreck",k.at,1.,.6)
		k.hear(g,"far_stones",k.at,2.,1.)
	func run(g,t,dt):
		const SPARK=2.75
		k.grow(g,stream,minf(1.,t*2.6),1.-smoothstep(2.,2.7,t),true)
		for i in heaps.size():
			var u=smoothstep(.15+.3*i,1.2+.3*i,t)
			heaps[i].visible=u>0.
			heaps[i].scale=Vector3(.3+.7*u,maxf(.02,u),.3+.7*u)
		if t<2.2:
			var x=3.+9.*minf(1.,t/1.7)
			k.strip(g,k.p(2.5,0),k.p(x,0),2.5,130,15,9.,"corn%d"%int(t/.7),k.way(1,0))
			k.wash(g,k.p(x-2.,0),k.way(1,0),3.,dt)
			k.tremble(g,k.p(4.,0),.6)
			if fposmod(t,.5)<=dt:k.hear(g,"far_stones",k.p(5.,0),-1.,1.4)
			for i in 2 if g.reduced else 4:
				var v=k.spot(Vector3(randf_range(3.,x),randf_range(.3,1.4),randf_range(-2.,2.)))
				g.particle(v,g.world(k.way(1,randf_range(-.7,.7))*randf_range(1.,5.),randf_range(.4,2.6)),.07,["e2b963","c49640","f2d58f"][i%3],.8,true)
		cloud-=dt
		if t<SPARK and cloud<=0.:
			cloud=.05 if g.reduced else .028
			g.air.puff(k.spot(Vector3(randf_range(1.,11.),randf_range(.4,3.6),randf_range(-3.4,3.4))),Vector3(randf_range(-.5,.5),.7,randf_range(-.4,.4)),g.air.DUST,1.1,3.4,2.2,Color("dcb566"),.4,1.,.12,.4)
		if on(t,dt,2.1):k.hear(g,"sizzle",k.p(4.,0),0.,1.6)
		if t>2.1 and t<SPARK:k.sparks(g,k.spot(Vector3(2.6,3.2,0)),4)
		if on(t,dt,SPARK):
			# The dust itself burns, all of it at once.
			k.boom(g,k.p(5.6,0),1.35,5.6,460,30,"dust")
			for i in 9 if g.reduced else 18:
				var v=k.spot(Vector3(randf_range(1.,11.),randf_range(1.,4.4),randf_range(-3.2,3.2)))
				g.pyro.emit(g.pyro.BURST_BALL,v,Vector3(0,randf_range(1.,3.),0),randf_range(2.6,4.4),randf_range(.7,1.2),1.,.95,.012*i)
			g.pyro.glint(k.spot(Vector3(5.,3.,0)),"ffcf7a",24.,9.,.7)
			k.pillar(g,k.p(0,0),14,1.1)
			for i in 3:g.fx_field.kindle(g,k.p(3.+i*3.2,.8*sin(i*2.)),1.1,20.)
			k.hear(g,"far_boom",k.at,2.,.8)
		if t>SPARK:off((t-SPARK)/1.7)
		if on(t,dt,SPARK+1.7):
			k.thump(g,k.p(-6.,3.4),.8)
			k.dust(g,k.p(-6.,3.4),12,1.4,4.)
			k.hear(g,"fall_metal",k.p(-6.,3.4),1.,.6)
		return t>SPARK+2.1
	func off(u):k.toss(roof,Vector3(0,8.45,0),Vector3(-6.,.75,3.4),8.,u,Vector3(5.,2.,7.),Vector3(.24,.5,2.9))
	func rest(g):
		skin_.visible=false
		split.visible=true
		stream.visible=false
		for n in heaps:
			n.visible=true
			n.scale=Vector3.ONE
		off(1.)
		k.block(g,0,0,2.45,2.45)
		k.block(g,3.6,0,1.9,1.8,0.,true)
		k.block(g,-6.,3.4,1.9,1.9,.5,true)

# 17 Ashland: gas over an old bed of embers. The fire stands up and walks.
class Whirl:
	extends Frame.Piece
	const LAST=6.2
	var tank
	var husk
	var inner
	var outer
	var skirt
	var scars=[]
	func _init():
		SITES=[[6,12,330],[18,10.5,330],[-7.5,15,285]]
		ROOM=[[-4.4,0,2.4,1.5]]
		WARN=1.8
		WIDE=6.
		HARM=[[2.,0],[7.,1.8]]
		FILM=[.8,2.4,4.2,6.3]
	func course(x):return 2.4*sin(x*.42)
	func along(t):return 17.5*(1.-pow(1.-clampf(t/LAST,0.,1.),1.25))
	func build():
		k.model(func(g):
			for i in 26:
				var r=.42*sqrt(i)
				g.solid(Vector3(cos(i*2.4)*r,.06,sin(i*2.4)*r*.8),Vector3(.7,.14,.4),[SOOT,"3a302c","4b3a31"][i%3],.6,Vector3(.1*sin(i),i*1.3,.1),6)
			for i in 6:g.rod(Vector3(cos(i*1.1)*1.4,.1,sin(i*1.1)*1.1),Vector3(cos(i*1.1+2.)*1.2,.24,sin(i*1.1+2.)*1.),.11,SOOT,.7,6)
			for x in [-5.4,-3.6]:g.box(Vector3(x,.3,0),Vector3(.4,.6,1.3),STONE))
		k.glow(func(g):
			for i in 16:g.solid(Vector3(cos(i*2.4)*.3*sqrt(i),.1,sin(i*2.4)*.26*sqrt(i)),Vector3(.2,.08,.14),["ff7a2a","ffb04a","c8401a"][i%3],.6,Vector3(0,i,0),5))
		tank=k.model(func(g):
			g.solid(Vector3(-4.5,1.25,0),Vector3(1.5,3.,1.5),"cfcabb",1.,Vector3(0,0,PI*.5),14)
			for s in [-1,1]:g.solid(Vector3(-4.5+s*1.66,1.25,0),Vector3(1.44,.4,1.44),"b7b1a2",.5,Vector3(0,0,-s*PI*.5),14)
			g.solid(Vector3(-4.5,2.05,0),Vector3(.5,.3,.5),"8a8478",.8,Vector3.ZERO,9)
			g.box(Vector3(-4.5,1.25,.76),Vector3(1.7,.3,.03),"9c3b2a")
			P.grime(g,Vector3(-5.8,1.5,.72),Vector3(-3.2,1.5,.72),.7,9,"5a4638")
			g.rod(Vector3(-3.,.9,.3),Vector3(-.6,.14,.2),.06,IRON,1.,5),Vector3.ZERO,Geo.Paint.RIG)
		husk=k.model(func(g):
			for i in 9:
				var a=i*TAU/9.
				if i in [1,2]:continue
				g.box(Vector3(-4.5+.2*sin(i*3.),1.05+cos(a)*.72,sin(a)*(.74+.2*(i%2))),Vector3(2.6+.5*sin(i*2.),.05,.56),["3a302c","4b3a31"][i%2],Vector3(a,0,.07*sin(i*2.)))
			g.rod(Vector3(-3.,.6,.3),Vector3(-1.4,.9,.6),.06,SOOT,1.,5),Vector3.ZERO,Geo.Paint.SCORCHED)
		husk.visible=false
		k.wall(-4.5,0,1.9,.8)
		outer=k.jet(.55,3.1,10.5,["ffd98a","ff6a16","4a120a",.7,1.5,1.6,.42])
		inner=k.jet(.35,1.5,9.,["fff6cf","ffab3a","d8420c",1.,2.3,2.2,.36])
		skirt=k.jet(1.1,2.6,1.9,["ffcf7a","ff6a16","5a1a0a",.5,2.,.8,.4])
		for j in [outer,inner]:j.material_override.set_shader_parameter("sway",.42)
		for i in 15:
			var x=i*1.25
			var n=k.model(func(g):
				var d=RandomNumberGenerator.new()
				d.seed=i*7+3
				for j in 9:
					var a=d.randf()*TAU
					g.solid(Vector3(cos(a)*d.randf()*1.3,.022+.002*j,sin(a)*d.randf()*1.1),Vector3(d.randf_range(.6,1.7),.03,d.randf_range(.4,1.)),["211c1c","2c2522","1a1717"][j%3],.9,Vector3(0,-a+PI*.5,0),8),Vector3(x,0,course(x)))
			n.visible=false
			scars.append(n)
		k.trigger(-2.55,1.1,.4,.4,func(g):
			g.solid(Vector3(0,.1,0),Vector3(.9,.2,.9),"4a4644",1.,Vector3.ZERO,8)
			g.rod(Vector3(0,.1,0),Vector3(0,1.,0),.16,"9c3b2a",1.,9)
			g.rod(Vector3(-.36,.62,0),Vector3(.36,.62,0),.12,"9c3b2a",1.,8)
			P.hazard(g,Vector3(0,.34,.18),.36,.24,3)
			P.ring(g,Vector3(0,1.1,0),.3,.045,"d9a13f",12)
			g.rod(Vector3(0,.62,-.1),Vector3(-.7,.95,-.8),.07,IRON,1.,6),1.7)
	func idle(g,dt):
		if randf()<dt*3.:g.pyro.flame(k.spot(Vector3(randf_range(-1.,1.),.15,randf_range(-.8,.8))),.5)
		if randf()<dt*2.:g.particle(k.spot(Vector3(randf_range(-1.,1.),.3,randf_range(-1,1))),Vector3(randf_range(-.4,.4),1.8,randf_range(-.3,.3)),.05,"ffb04a",1.4,false)
	func struck(g):k.steam(g,k.spot(Vector3(-2.2,.8,.9)),g.world(k.way(1,-.4)*3.,.4),.7,.8,.5,Color("e8dcc0"))
	func shape(g,q,u,size):
		for j in [outer,inner,skirt]:j.position=Vector3(q.x,.05,q.y)
		k.grow(g,outer,u,.92*size)
		k.grow(g,inner,u,size)
		k.grow(g,skirt,1.,.9*size*minf(1.,u*2.))
	func warn(g,t,dt):
		var u=t/WARN
		if t<=dt:
			k.hear(g,"jet",k.at,0.,.7)
			for i in 6:k.cracks(g,k.p(1.5+i*3.,course(1.5+i*3.)),2.)
			k.arrows(g,k.p(1.2,0),k.p(18.,0),3.6)
		if on(t,dt,.9):k.hear(g,"flame",k.at,0.,.5)
		shape(g,Vector2.ZERO,.15+.7*u*u,smoothstep(.1,.7,u))
		k.tremble(g,k.at,.5*u)
		# The air runs towards it: ash and embers over the ground.
		if randf()<dt*40.:
			var a=randf()*TAU
			var d=Vector2.from_angle(a)
			var v=g.surface(k.at+d*randf_range(3.,6.),.3)
			var pull=(-d+d.orthogonal()*.8)*5.
			if randf()<.5:g.particle(v,g.world(pull,.8),.05,"ffa040",.8,false)
			else:g.air.puff(v,g.world(pull,.2),g.air.DUST,.4,1.4,1.,Color("5a524c"),.4,.6,.1)
	func run(g,t,dt):
		if t<LAST:
			var x=along(t)
			var q=Vector2(x,course(x))
			var size=minf(1.,(LAST-t)*1.6)
			shape(g,q,minf(1.,.85+t*.5),size)
			var c=k.p(q.x,q.y)
			g.pyro.glow.position=g.surface(c,2.6)
			g.pyro.warm_time=.4
			for i in 1 if g.reduced else 2:
				var a=t*11.+i*PI+randf()*.6
				var h=randf_range(.1,4.)
				var r=.7+.24*h
				var d=Vector2.from_angle(a)
				g.pyro.emit(g.pyro.TONGUE,g.surface(c+d*r,h),g.world(d.orthogonal()*2.2,1.4),1.2+.22*h,.4,.95,.9)
			if randf()<dt*50.:
				var d=Vector2.from_angle(randf()*TAU)
				g.particle(g.surface(c+d*randf_range(.5,2.),randf_range(.4,8.)),g.world(d.orthogonal()*randf_range(3.,7.)+d*2.,randf_range(1.,4.)),randf_range(.04,.09),"ffb04a" if randf()<.7 else "fff0b0",randf_range(.7,1.6),true)
			if randf()<dt*14.:g.air.puff(g.surface(c,8.+randf()*2.),Vector3(randf_range(-1,1),2.4,randf_range(-1,1)),g.air.SMOKE,1.6,4.6,4.,Color("2a2523"),.5,.7,.3,1.,.4)
			if randf()<dt*20.:
				var d=Vector2.from_angle(randf()*TAU)
				g.air.puff(g.surface(c+d*randf_range(2.6,4.6),.25),g.world((-d+d.orthogonal())*5.,.3),g.air.DUST,.5,1.7,1.1,Color("6a5f55"),.42,.7,.1)
			k.tremble(g,c,.8)
			if fposmod(t,.7)<=dt:k.hear(g,"flame",c,3.,.45)
			if fposmod(t,1.5)<=dt:k.hear(g,"jet",c,-2.,.5)
			var beat=int(t/.42)
			k.round_(g,c,2.1,120,13,3.,"core%d"%beat,"FIRE")
			if fposmod(t,.42)<=dt:k.smash(g,c,2.4,42)
			# It draws in whoever comes close.
			for z in g.enemies:
				var gap=g.flat(z).distance_to(c)
				if gap<6.:
					var to=g.flat(z).direction_to(c)
					if z.kind!=7:z.knock=(z.knock+(to*1.1+to.orthogonal()*.7)*dt*26.*(1.-gap/7.)).limit_length(7.)
					if gap<2.4:z.burning=3.
			for i in scars.size():scars[i].visible=i*1.25<x+.4
			if fposmod(t,1.)<=dt:g.fx_field.kindle(g,c+Vector2(randf_range(-1,1),.4),.8,10.)
			return false
		if on(t,dt,LAST):
			var c=k.p(along(LAST),course(along(LAST)))
			k.boom(g,c,1.1,4.6,260,24,"last")
			k.pillar(g,c,15,1.15)
			for j in [outer,inner,skirt]:j.visible=false
		if on(t,dt,LAST+.35):
			k.boom(g,k.p(-4.5,0),.9,3.8,240,22,"tank")
			tank.visible=false
			husk.visible=true
			g.fx_field.kindle(g,k.p(-4.,.2),1.2,20.)
		return t>LAST+.9
	func rest(g):
		for n in scars:n.visible=true
		for j in [outer,inner,skirt]:j.visible=false
		tank.visible=false
		husk.visible=true
		k.block(g,-4.5,0,1.7,.7)

# 15 Stone Pit: the last bench was wired and never fired. It goes from one end
# to the other and lands in the yard in front of it.
class Face:
	extends Frame.Piece
	const N=9
	const STEP=.13
	var bench
	var stubs
	var boulders=[]
	var marks=[]
	var ends=[]
	func _init():
		SITES=[[-9,7.5,345],[12,28.5,300]]
		ROOM=[[0,-1.2,9.4,1.9],[-10.6,2.4,.8,.8]]
		WARN=1.8
		WIDE=6.
		HARM=[[-4.,2.6],[4.,3.4]]
		FILM=[.3,.75,1.15,1.9]
	func hole(i):return -8.+i*2.
	func build():
		bench=k.model(func(g):
			var d=RandomNumberGenerator.new()
			d.seed=71
			for i in 13:
				var x=-8.6+i*1.43
				var h=1.9+.35*sin(i*1.9)
				g.solid(Vector3(x,h*.5,-1.2+.15*sin(i*3.)),Vector3(1.9,h,3.3+.3*cos(i*2.)),["9a9080","8a8172","a69c8a"][i%3],.88,Vector3(.03*sin(i),.12*sin(i*2.),.03*cos(i)),6)
				g.solid(Vector3(x+.4,.35,.6+.2*sin(i*2.)),Vector3(1.1,.8,.8),"7d7466",.6,Vector3(.2,i,.1),6)
				if i%2:g.box(Vector3(x,h*.62,.56+.1*sin(i*3.)),Vector3(1.5,.07,.1),"6b6357",Vector3(0,0,.05*sin(i*4.)))
			for i in 20:g.solid(Vector3(d.randf_range(-9.,9.),.12,d.randf_range(.9,1.7)),Vector3(.5,.3,.4)*d.randf_range(.5,1.2),"8a8172",.6,Vector3(d.randf(),d.randf()*3.,0),5),Vector3.ZERO,Geo.Paint.OUTDOOR)
		k.model(func(g):
			var last=Vector3(-10.4,.5,2.4)
			for i in N:
				var v=Vector3(hole(i),2.16+.35*sin(i*1.9),-.6)
				g.rod(v-Vector3(0,.3,0),v+Vector3(0,.12,0),.11,"9c3b2a",1.,7)
				g.rod(last,v,.035,"d9a13f",1.,4)
				last=v).name="wires"
		stubs=k.model(func(g):
			for i in 30:
				var x=-9.+i*.63
				g.solid(Vector3(x,.22+.2*absf(sin(i*2.)),-1.6+1.1*sin(i*2.4)),Vector3(1.3,.8,1.1)*(.7+.4*absf(sin(i*1.3))),["9a9080","7d7466","b0a694"][i%3],.6,Vector3(.4*sin(i),i,.3*cos(i)),6)
			for i in N:g.solid(Vector3(hole(i),.06,-.6),Vector3(1.6,.08,1.4),"3a3431",.8,Vector3(0,i,0),8),Vector3.ZERO,Geo.Paint.OUTDOOR)
		stubs.visible=false
		for i in N*2:
			var big=k.dice.randf_range(.7,1.5)*(1.25 if i%3==0 else .8)
			ends.append([hole(i/2)+k.dice.randf_range(-1.6,1.6),k.dice.randf_range(2.4,7.4),big,k.dice.randf_range(3.,6.5),k.dice.randf()*3.])
			var n=k.model(func(g):
				g.solid(Vector3.ZERO,Vector3(1.,.86,.92)*big,["9a9080","a69c8a","8a8172"][i%3],.72,Vector3(.3,0,.2),6)
				g.solid(Vector3(.1,.12,-.06)*big,Vector3(.8,.8,1.05)*big,"948a7a",.6,Vector3(0,.7,-.2),5),Vector3(0,-3.,0),Geo.Paint.OUTDOOR)
			n.visible=false
			boulders.append(n)
		k.wall(0,-1.2,9.3,1.6)
		k.trigger(-10.6,2.4,.42,.4,func(g):
			Frame.box(g,.42,.38)
			g.rod(Vector3(0,1.2,0),Vector3(0,1.75,0),.05,IRON,1.,6)
			g.rod(Vector3(-.3,1.75,0),Vector3(.3,1.75,0),.06,"d9a13f",1.,6),2.15)
	func idle(g,dt):
		if randf()<dt*.7:k.crumbs(g,k.spot(Vector3(randf_range(-8.,8.),1.6,.6)),1)
	func warn(g,t,dt):
		if marks.is_empty():
			for i in [0,2,4,6,8]:marks.append(k.cracks(g,k.p(hole(i),2.6),3.3))
			k.hear(g,"sizzle",k.at,2.,1.4)
			k.hear(g,"far_horn",k.at,-2.,1.6)
		var u=t/WARN
		# One spark runs along the wire from hole to hole.
		var x=lerpf(-10.4,8.,u)
		var v=k.spot(Vector3(x,.5 if x<-9.6 else 2.3,2.4 if x<-9.6 else -.5))
		k.sparks(g,v,4,null,"ffe08a")
		if fposmod(t,.09)<=dt:g.pyro.emit(g.pyro.HALO,v,Vector3.ZERO,2.6,.14,1.,.8)
		for i in 5:k.crack(marks[i],clampf(u*1.5-.1*i,0.,1.))
		k.tremble(g,k.at,.5*u)
		if randf()<dt*20.*u:k.crumbs(g,k.spot(Vector3(randf_range(-8.,x),1.8,.7)),1)
	func begin(_g):k.root.get_node("wires").visible=false
	func run(g,t,dt):
		for i in N:
			var s=t-STEP*i
			if s<=0. or s-dt>0.:continue
			var q=k.p(hole(i),-.4)
			var f=k.way(0,1)
			g.pyro.shock.start(g,q,.75)
			g.feel.boomed(g,q,.7)
			k.hear(g,"boom" if i%3==0 else "boom_small",q,1.,.7+.04*i)
			g.pyro.glint(g.surface(q,1.6),"ffc27a",11.,7.,.25)
			for j in 3:g.pyro.emit(g.pyro.BURST_BALL,g.surface(q,.8+j*.7),g.world(f*.8,2.6+j),2.2,.45+.08*j,.95,.95,.02*j)
			# Rock and earth stand up like a wall.
			for j in 5 if g.reduced else 11:
				var h=randf_range(3.,11.)
				g.air.puff(g.surface(q+f*randf_range(-.6,.8),.6),g.world(f*randf_range(.6,3.4)+f.orthogonal()*randf_range(-1.,1.),h),g.air.DUST,.8,randf_range(2.6,4.4),randf_range(2.6,5.),Color("9c8d76").darkened(randf()*.35),.72,1.7,-1.1,.6)
			for j in 8:g.particle(g.surface(q,1.),g.world(f*randf_range(1.,7.)+f.orthogonal()*randf_range(-3.,3.),randf_range(4.,11.)),randf_range(.08,.2),["9a9080","7d7466","c4b9a4"][j%3],randf_range(1.,1.7),true)
			k.smash(g,k.p(hole(i),2.6),2.8,110)
			k.strip(g,k.p(hole(i),0),k.p(hole(i),5.4),1.5,300,20,12.,"hole%d"%i,f)
			if i%2==0:g.arena.terrain.impact(k.p(hole(i),2.8),.6)
		bench.visible=t<STEP*4.
		stubs.visible=t>=STEP*4.
		for i in ends.size():
			var s=t-STEP*(i/2)
			if s<=0.:continue
			lay(i,s/1.15)
			if s-dt<1.15 and s>=1.15 and i%2==0:
				var q=k.p(ends[i][0],ends[i][1])
				k.round_(g,q,1.3,150,12,7.,"rock%d"%i)
				k.thump(g,q,.3)
				k.dust(g,q,3,1.,3.)
				k.hear(g,"debris",q,-3.,.7)
		if t<1.4:k.tremble(g,k.at,1.)
		return t>STEP*N+1.5
	func lay(i,u):
		var e=ends[i]
		boulders[i].visible=true
		k.toss(boulders[i],Vector3(hole(i/2),1.2,-.6),Vector3(e[0],e[2]*.3,e[1]),e[3],u,Vector3(6.,2.,5.),Vector3(.2,e[4],.1))
	func rest(g):
		bench.visible=false
		stubs.visible=true
		k.root.get_node("wires").visible=false
		for i in ends.size():
			lay(i,1.)
			if ends[i][2]>1.1:k.block(g,ends[i][0],ends[i][1],ends[i][2]*.42,ends[i][2]*.42,ends[i][4],true)
		k.block(g,0,-1.4,9.,1.2,0.,true)

# 18 Relay 07: a watch balloon still on its winch, full of hydrogen.
class Balloon:
	extends Frame.Piece
	const HIGH=6.6
	const RINGS=9
	const LAND=6.4
	const SEG=1.12
	var ship
	var bags=[]
	var bones
	var lines
	var shade
	var mark
	func _init():
		SITES=[[13.5,-7.5,0],[9,-18,0],[18,6,345]]
		ROOM=[[0,0,1.7,1.5]]
		WARN=1.7
		WIDE=7.
		HARM=[[5.,0],[8.,.6]]
		FILM=[.7,1.6,2.75,3.6]
	func girth(i):return 1.75*sqrt(maxf(.02,1.-pow((i-RINGS*.46)/(RINGS*.56),2.)))
	func build():
		k.model(func(g):
			g.box(Vector3(0,.3,0),Vector3(3.,.3,2.),"5f6646")
			for x in [-1.,1.]:
				for s in [-1,1]:P.wheel(g,Vector3(s*1.05,.4,x*.6),.4,.26)
			g.rod(Vector3(0,.95,-.7),Vector3(0,.95,.7),.42,"77736a",1.,12)
			for s in [-1,1]:g.rod(Vector3(0,.95,s*.7),Vector3(0,.95,s*.78),.62,"4d5340",1.,14)
			for x in [-.8,.8]:g.box(Vector3(x,.75,0),Vector3(.2,.8,1.3),"4d5340")
			g.rod(Vector3(-1.4,.5,.5),Vector3(-1.4,1.7,.5),.05,IRON,1.,5),Vector3.ZERO,Geo.Paint.RIG)
		k.wall(0,0,1.5,1.)
		ship=Node3D.new()
		k.root.add_child(ship)
		for i in RINGS:
			var a=girth(i)
			var b=girth(i+1)
			var n=k.model(func(g):
				g.solid(Vector3.ZERO,Vector3(a*2.,SEG+.04,a*2.),["b9b7a6","aeac9a"][i%2],b/a,Vector3(0,0,-PI*.5),16)
				g.solid(Vector3(-SEG*.46,0,0),Vector3(a*2.03,.09,a*2.03),"8d8b7c",1.,Vector3(0,0,-PI*.5),16)
				if i==RINGS-1:g.solid(Vector3(SEG*.55,0,0),Vector3(b*2.,b*.7,b*2.),"aeac9a",.3,Vector3(0,0,-PI*.5),14)
				if i==0:
					for j in 3:
						var t=j*TAU/3.+PI*.5
						g.solid(Vector3(-.3,sin(t)*1.7,cos(t)*1.7),Vector3(2.1,1.9,.16),"9c4a38",.5,Vector3(-t+PI*.5,0,0),6)
				if i==4:g.solid(Vector3(0,-a-.3,0),Vector3(1.3,.7,.8),"4d5340",.8,Vector3.ZERO,8)
				if i in [3,5]:P.scab(g,Vector3(0,.4,a*.95),.9,.5,"d3c9a8",i),Vector3((i-RINGS*.5+.5)*SEG,0,0),Geo.Paint.OUTDOOR,ship)
			bags.append(n)
		bones=k.model(func(g):
			for i in RINGS:P.ring(g,Vector3((i-RINGS*.5)*SEG,0,0),girth(i)*.97,.05,"3a3230",16,Vector3(1,0,0))
			for j in 7:
				for i in RINGS-1:
					if (i*3+j)%8==0:continue
					var t=j*TAU/7.
					g.rod(Vector3((i-RINGS*.5)*SEG,sin(t)*girth(i),cos(t)*girth(i)),Vector3((i+1-RINGS*.5)*SEG,sin(t)*girth(i+1),cos(t)*girth(i+1)),.04,"3a3230",1.,4),Vector3.ZERO,Geo.Paint.SCORCHED,ship)
		bones.visible=false
		lines=k.model(func(g):
			for v in [[-.5,-3.],[.5,3.]]:g.rod(Vector3(0,1.3,0),Vector3(v[1],HIGH-1.3,0),.03,IRON,1.,4)
			g.rod(Vector3(0,1.3,0),Vector3(0,HIGH-2.,0),.03,IRON,1.,4))
		place(0.)
		k.trigger(-1.9,1.6,.42,.4,func(g):
			Frame.box(g,.42,.38)
			for s in [-1,1]:g.rod(Vector3(s*.2,1.2,0),Vector3(s*.2,1.75,0),.12,"cfcabb",1.,9))
	func place(u,sway=0.):
		# u is how far it has come down: the tail burns first and sinks first.
		var e=u*u
		ship.position=Vector3(LAND*u,lerpf(HIGH,1.35,e),0)
		ship.rotation=Vector3(.03*sin(sway)*(1.-u)+.22*e,.05*sin(sway*.7)*(1.-u)+.2*e,.03*sin(sway*.9)*(1.-u)+.5*sin(PI*minf(1.,u*1.05)))
	func idle(g,_dt):place(0.,g.run_time)
	func struck(g):k.sparks(g,k.spot(Vector3(-1.9,1.7,1.6)),10,null,"bfeaff")
	func warn(g,t,dt):
		var u=t/WARN
		if not shade:
			shade=k.shadow(g,k.p(LAND*.5,0),Vector2(4.4,1.4))
			mark=k.cracks(g,k.p(LAND,0),5.4)
			k.hear(g,"sizzle",k.at,2.,1.2)
			k.hear(g,"far_hull",k.at,0.,1.3)
		shade.position=g.surface(k.p(LAND*u,0),.045)
		k.crack(mark,u)
		place(0.,g.run_time*5.)
		# A flame climbs the cable.
		var v=k.spot(Vector3(-3.*u,lerpf(1.3,HIGH-1.4,u),0))
		k.sparks(g,v,3)
		if fposmod(t,.06)<=dt:g.pyro.flame(v,.7)
		if u>.6 and randf()<dt*30.:g.pyro.flame(k.spot(Vector3(-4.4+randf()*1.4,HIGH-.6,randf_range(-.8,.8))),1.4)
	func begin(g):
		lines.visible=false
		k.hear(g,"boom",k.at,1.,.55)
		k.hear(g,"flame",k.at,4.,.4)
		k.thump(g,k.p(-3.,0),.6)
	func run(g,t,dt):
		const DOWN=2.55
		var u=minf(1.,t/DOWN)
		place(u)
		bones.visible=true
		var eaten=t/DOWN*(RINGS+.6)
		for i in RINGS:
			if bags[i].visible and i<eaten:
				bags[i].visible=false
				var v=ship.transform*bags[i].position
				for j in 4 if g.reduced else 8:
					var d=Vector3(0,cos(j*.8),sin(j*.8))*girth(i)
					g.pyro.emit(g.pyro.BURST_BALL,k.spot(v+d*.7),Vector3(0,3.4,0)+d*1.4,2.7,randf_range(.7,1.1),1.,.95,.02*j)
				g.pyro.glint(k.spot(v),"ffb45a",19.,8.,.4)
				k.hear(g,"boom_small",k.p(v.x,0),0.,.6+.05*i)
				k.tremble(g,k.p(v.x,0),1.)
				for j in 6:g.particle(k.spot(v)+Vector3(randf_range(-1,1),0,randf_range(-1,1)),Vector3(randf_range(-2,2),randf_range(-1,3),randf_range(-2,2)),.12,"ffb04a",1.6,true)
		if t<DOWN:
			for j in 1 if g.reduced else 3:
				var i=randi()%maxi(1,mini(RINGS,int(eaten)+1))
				var v=ship.transform*(bags[i].position+Vector3(0,girth(i)*randf_range(-.4,.9),randf_range(-1,1)*girth(i)*.8))
				g.pyro.emit(g.pyro.TONGUE,k.spot(v),Vector3(randf_range(-.4,.4),3.2,0),randf_range(1.6,2.8),randf_range(.5,.8),1.,.95)
				if j==0:g.air.puff(k.spot(v+Vector3(0,1.6,0)),Vector3(randf_range(-.6,.6),3.6,0),g.air.SMOKE,1.6,5.,5.5,Color("262120"),.66,.7,.3,1.,.6)
			g.pyro.glow.position=k.spot(ship.position)
			g.pyro.warm_time=.4
			# Burning cloth rains on whoever stands below.
			if fposmod(t,.5)<=dt:k.round_(g,k.p(ship.position.x,0),4.6,34,5,2.,"rain%d"%int(t/.5),"FIRE")
			return false
		if on(t,dt,DOWN):
			var c=k.p(LAND,0)
			k.boom(g,c,1.3,5.6,460,33,"land")
			for v in [["wreck",2.,.55],["fall_metal",1.,.5]]:k.hear(g,v[0],c,v[1],v[2])
			k.dust(g,c,18,1.7,7.)
			k.pillar(g,c,14,1.3)
			for x in [-3.6,-1.2,1.2,3.6]:g.fx_field.kindle(g,k.p(LAND+x,.6*sin(x)),1.3,22.)
			k.strip(g,k.p(LAND-4.6,0),k.p(LAND+4.6,0),2.4,400,30,8.,"land")
		return t>DOWN+1.
	func rest(g):
		lines.visible=false
		bones.visible=true
		for n in bags:n.visible=false
		place(1.)
		k.block(g,LAND,0,4.4,1.3,.2,true)

# 20 Blacksite: the sled of the range, still fuelled.
class Sled:
	extends Frame.Piece
	const LONG=30.
	var car
	var tail
	var wreck
	var was=0.
	func _init():
		SITES=[[9,-19.5,0],[16.5,-21,0],[1.5,-19.5,0]]
		ROOM=[[-12.4,0,3.2,1.4]]
		WARN=1.9
		WIDE=6.
		HARM=[[0,0],[9.,.3]]
		FILM=[.35,.75,1.12,1.6]
	func far(t):return minf(LONG,2.*t+24.*t*t)
	func build():
		k.model(func(g):
			for i in 24:
				var x=-15.+i*1.45
				g.box(Vector3(x,.07,0),Vector3(.42,.16,2.),STONE)
				for s in [-1,1]:g.box(Vector3(x+.72,.24,s*.62),Vector3(1.46,.16,.14),"9a9d9c" if i%5 else "8a6a50")
			for i in 5:g.solid(Vector3(20.6+.1*i,.9,i*.7-1.4),Vector3(1.3,1.8,.68),["a88b5c","97794c"][i%2],.86,Vector3(0,i,0),7)
			g.box(Vector3(21.6,1.,0),Vector3(.7,2.,3.4),STONE))
		car=Node3D.new()
		k.root.add_child(car)
		k.model(func(g):
			for s in [-1,1]:
				g.box(Vector3(0,.48,s*.62),Vector3(4.4,.22,.3),"8c3a2a")
				for x in [-1.7,1.7]:g.box(Vector3(x,.36,s*.62),Vector3(.5,.3,.42),IRON)
			g.box(Vector3(-.2,.66,0),Vector3(3.6,.16,1.3),"5b6367")
			for z in [-.36,.36]:
				g.rod(Vector3(-2.1,1.05,z),Vector3(.7,1.05,z),.32,"c9c6b8",1.,12)
				g.solid(Vector3(-2.3,1.05,z),Vector3(.6,.4,.6),IRON,.6,Vector3(0,0,-PI*.5),12)
				for x in [-1.4,0.]:g.rod(Vector3(x,1.05,z),Vector3(x+.12,1.05,z),.36,"d9a13f",1.,12)
			g.solid(Vector3(1.6,.95,0),Vector3(1.1,1.7,1.1),"9c3b2a",.1,Vector3(0,0,-PI*.5),12)
			g.box(Vector3(.75,1.2,0),Vector3(.1,1.,1.1),"d8d2bd"),Vector3.ZERO,Geo.Paint.RIG,car)
		car.position.x=-12.4
		tail=k.jet(.5,1.1,5.6,["fffbe0","ffb13a","d8480c",3.4,.1,.1,.28],Vector3(-2.4,1.05,0),car)
		tail.rotation.z=PI*.5
		wreck=k.model(func(g):
			for i in 16:g.box(Vector3(sin(i*2.4)*1.7,.3+.14*(i%4),cos(i*1.9)*1.5),Vector3(1.3,.1,.5),[SOOT,"5a2c22","4a4644"][i%3],Vector3(.5*sin(i),i*1.2,.4*cos(i*2.)))
			g.rod(Vector3(-1.,.4,.8),Vector3(1.,1.3,.2),.3,"5a524a",.8,10),Vector3(18.4,0,.4),Geo.Paint.SCORCHED)
		wreck.visible=false
		k.wall(-12.4,0,2.6,.9)
		k.trigger(-9.4,1.7,.42,.4,func(g):
			Frame.box(g,.42,.38)
			g.rod(Vector3(-.3,.7,-.3),Vector3(-1.2,.4,-.9),.06,"d9a13f",1.,5))
	func idle(g,dt):
		if randf()<dt*1.5:k.steam(g,k.spot(Vector3(-14.9,1.,0)),g.world(k.way(-1,0)*1.2,.1),.5,1.2,.35)
	func warn(g,t,dt):
		var u=t/WARN
		if t<=dt:
			k.arrows(g,k.p(-8.6,0),k.p(18.5,0),1.4)
			k.hear(g,"alarm",k.at,-1.,1.4)
			k.hear(g,"servo",k.at,0.,.7)
		if on(t,dt,1.):k.hear(g,"jet",k.at,-1.,1.3)
		car.position=Vector3(-12.4+.05*sin(t*50.)*u,.03*absf(sin(t*43.))*u,0)
		k.grow(g,tail,.5*smoothstep(.45,1.,u),.9)
		k.tremble(g,k.p(-10.,0),.2+.7*u)
		if u>.4 and randf()<dt*30.:g.air.puff(k.spot(Vector3(-15.4,.8,0)),g.world(k.way(-1,randf_range(-.4,.4))*randf_range(4.,8.),.6),g.air.SMOKE,.9,3.,3.4,Color("cfcac2"),.55,1.4,.1,.8)
	func begin(g):
		k.hear(g,"gun_rocket",k.at,4.,.5)
		k.hear(g,"boom",k.at,-1.,1.2)
		k.thump(g,k.p(-12.,0),.8)
		was=0.
	func run(g,t,dt):
		var x=far(t)
		if was<LONG:
			car.position=Vector3(-12.4+x,.04*sin(t*90.),0)
			k.grow(g,tail,1.,1.)
			tail.scale=Vector3(1.,1.+.2*sin(t*60.),1.)
			k.strip(g,k.p(-12.4+was,0),k.p(-9.8+x,0),1.35,900,46,18.,"sled",(k.way(1,0)+k.way(0,1)*(.8 if randf()<.5 else -.8)).normalized())
			for i in ceili((x-was)/.5):
				var at_=-15.+was+i*.5
				g.air.puff(k.spot(Vector3(at_,.8,0)),g.world(k.way(-.3,randf_range(-1.,1.))*randf_range(.6,2.4),.5),g.air.SMOKE,1.,3.4,4.4,Color("d6d1c8"),.6,1.2,.1,.8,.5)
				if i%2==0:g.pyro.emit(g.pyro.TONGUE,k.spot(Vector3(at_,1.,0)),g.world(k.way(-1,0)*2.,.4),1.5,.4,1.,.95)
			k.sparks(g,k.spot(Vector3(car.position.x,.3,.7 if randf()<.5 else -.7)),5,k.way(-1,0))
			g.pyro.glow.position=k.spot(car.position+Vector3(-2.,1.2,0))
			g.pyro.warm_time=.4
			k.tremble(g,k.p(car.position.x,0),1.)
			was=x
			k.notes={"t":t}
			return false
		var s=t-k.notes.t
		if s<=dt:
			var c=k.p(18.4,0)
			car.visible=false
			wreck.visible=true
			k.boom(g,c,1.45,5.6,480,34,"end")
			k.pillar(g,c,15,1.25)
			k.thump(g,c,1.4)
			for v in [["wreck",3.,.7],["far_boom",3.,.9]]:k.hear(g,v[0],c,v[1],v[2])
			g.arena.wreckage.scatter(g,g.surface(c,1.2),k.way(1,0),"drum","8c3a2a",12)
			for i in 3:g.fx_field.kindle(g,k.p(17.+i*1.2,.6*sin(i*2.)),1.2,20.)
		return s>.9
	func rest(g):
		car.visible=false
		wreck.visible=true
		k.block(g,18.4,.4,1.8,1.5)

# 14 Toxic Marsh: gas has lifted the peat into a blister. It swells, tears and
# throws the bog into the air. Marsh light burns on what is left.
class Blister:
	extends Frame.Piece
	const R=3.1
	const MUD=["5c4930","3a2d1d","1c150e",1.7,.3,.6,.4]
	var skin
	var veins
	var pool
	var geyser
	var next=0.
	var mark
	var sods=[]
	var ends=[]
	func _init():
		SITES=[[9,4.5,0],[9,-3,0],[-16.5,-7.5,0]]
		ROOM=[[0,0,3.2,3.],[4.5,1.4,.6,.6]]
		WARN=1.9
		WIDE=4.
		HARM=[[-1.,4.3],[4.8,-.6]]
		FILM=[.16,.6,1.3,2.6]
	func build():
		skin=k.model(func(g):
			var last=0.
			for i in 7:
				var a=i*PI*.5/7.
				var b=(i+1)*PI*.5/7.
				var h=(sin(b)-sin(a))*1.5
				g.solid(Vector3(0,last+h*.5,0),Vector3(R*2.*cos(a),h,R*1.86*cos(a)),["4a3f2c","53472f","4d4a2c","5b5433","55512f","605a38","67603c"][i],maxf(.05,cos(b)/cos(a)),Vector3(0,i*.21,0),18)
				last+=h
			for i in 30:
				var a=i*2.39996
				var r=sqrt((i+.5)/30.)*.96
				var v=Vector3(cos(a)*r*R,1.5*sqrt(1.-r*r)+.02,sin(a)*r*R*.93)
				if i%3==0:P.grass(g,v,.8,i%2==0)
				else:g.solid(v,Vector3(.9,.12,.6),["6a7038","3c3222","77703f"][i%3],.5,Vector3(sin(a)*r*.9,a,-cos(a)*r*.9),6)
			for i in 22:
				var a=i*TAU/22.
				P.rock(g,Vector3(cos(a)*(R+.25),0,sin(a)*(R*.93+.25)),Vector3(.7,.36,.55),["4a3f2c","5b5433"][i%2],i),Vector3.ZERO,Geo.Paint.OUTDOOR)
		# What shines through as the skin gets thin.
		veins=k.glow(func(g):
			for i in 9:
				var a=i*TAU/9.+.2
				var last=Vector3(0,1.53,0)
				for j in 6:
					var r=(j+1)*.15
					var v=Vector3(cos(a+.22*sin(j*2.+i))*r*R,1.5*sqrt(1.-r*r)+.05,sin(a+.22*sin(j*2.+i))*r*R*.93)
					g.rod(last,v,.07-.008*j,["d8ff9a","8fe07a"][i%2],.8,4)
					last=v)
		veins.visible=false
		k.wall(0,0,2.5,2.3,true)
		pool=k.model(func(g):
			g.solid(Vector3(0,.03,0),Vector3(R*2.1,.03,R*1.95),"15130f",.97,Vector3.ZERO,20)
			for i in 26:
				var a=i*TAU/26.
				var r=1.+.09*sin(i*2.7)
				g.solid(Vector3(cos(a)*R*r,.14,sin(a)*R*.93*r),Vector3(1.05,.4+.2*absf(sin(i*1.7)),.7),["4a3f2c","3a3021","5b5433"][i%3],.55,Vector3(.3*sin(a),-a+PI*.5,-.3*cos(a)),6)
			for i in 7:g.solid(Vector3(cos(i*2.4)*1.7,.06,sin(i*2.4)*1.5),Vector3(.9,.03,.6),"2f3a26",.8,Vector3(0,i,0),9),Vector3.ZERO,Geo.Paint.OUTDOOR)
		pool.visible=false
		geyser=k.jet(.7,3.4,9.,MUD)
		for i in 11:
			var a=i*2.39996+k.dice.randf()*.5
			var far=k.dice.randf_range(4.2,8.)
			var big=k.dice.randf_range(.7,1.25)
			ends.append([cos(a)*far,sin(a)*far*.9,big,k.dice.randf_range(3.4,6.),k.dice.randf()*3.])
			var n=k.model(func(g):
				g.solid(Vector3.ZERO,Vector3(1.9,.34,1.3)*big,"3a3021",.8,Vector3.ZERO,7)
				g.solid(Vector3(0,.2,0)*big,Vector3(1.8,.14,1.2)*big,"5b5433",.8,Vector3(0,.2,0),7)
				if i%2:P.grass(g,Vector3(.2,.25,0)*big,.8,false),Vector3(0,-4.,0),Geo.Paint.OUTDOOR)
			n.visible=false
			sods.append(n)
		k.trigger(4.5,1.4,.4,.4,func(g):
			g.solid(Vector3(0,.1,0),Vector3(.9,.2,.9),"4a4644",1.,Vector3.ZERO,8)
			g.rod(Vector3(0,0,0),Vector3(0,1.15,0),.19,"9c3b2a",1.,10)
			g.rod(Vector3(0,1.15,0),Vector3(0,1.28,0),.28,"b85a3a",1.,10)
			P.hazard(g,Vector3(0,.45,.2),.4,.3,3)
			P.ring(g,Vector3(0,.82,.34),.24,.045,"d9a13f",12,Vector3(0,0,1))
			P.tube(g,[Vector3(0,.3,0),Vector3(-.7,.2,-.3),Vector3(-1.4,.35,-.6),Vector3(-2.1,.9,-.8)],.09,RUST,7),1.75)
	func idle(g,dt):
		var b=1.+.03*sin(g.run_time*1.7)
		skin.scale=Vector3(1.,b,1.)
		if randf()<dt*1.6:k.steam(g,k.spot(Vector3(4.5,1.3,1.4)),Vector3(.2,1.2,0),.6,1.6,.42,Color("a8c070"))
	func struck(g):k.steam(g,k.spot(Vector3(4.5,1.2,1.5)),Vector3(0,3.,0),.9,.9,.6,Color("c0d880"))
	func warn(g,t,dt):
		var u=t/WARN
		if t<=dt:
			mark=k.cracks(g,k.at,5.6,"a8e060")
			k.hear(g,"gurgle",k.at,3.,.55)
			k.hear(g,"far_moan",k.at,-2.,.6)
		if on(t,dt,.9):k.hear(g,"gurgle",k.at,4.,.8)
		k.crack(mark,u)
		var w=.05*sin(t*17.)*u
		skin.scale=Vector3(1.+.2*u+w,1.+1.15*u*u-w,1.+.2*u+w)
		veins.scale=skin.scale
		veins.visible=u>.3 and fposmod(t*(3.+5.*u),1.)<.4+.5*u
		k.tremble(g,k.at,.3+.7*u)
		if randf()<dt*26.*u:
			var a=randf()*TAU
			k.steam(g,k.spot(Vector3(cos(a)*3.2,.3,sin(a)*3.)),Vector3(cos(a)*1.4,1.6,sin(a)*1.4),.9,1.1,.5,Color("a8c070"))
	func begin(g):
		skin.visible=false
		veins.visible=false
		pool.visible=true
		k.hear(g,"boom",k.at,2.,.62)
		k.hear(g,"splash",k.at,3.,.5)
		k.thump(g,k.at,1.1)
		k.smash(g,k.at,4.8,120)
		k.dust(g,k.at,20,2.2,6.,Color("5a4a32"),.6)
		k.round_(g,k.at,5.8,620,40,14.,"burst")
	func run(g,t,dt):
		var up=clampf(t*4.5,0.,1.)
		k.grow(g,geyser,up,1.-smoothstep(.9,1.7,t),true)
		for i in ends.size():
			var s=(t-.02*i)/(.95+.05*(i%4))
			if s<=0.:continue
			lay(i,s)
			if s-dt/.95<1. and s>=1.:
				var q=k.p(ends[i][0],ends[i][1])
				k.dust(g,q,3,.9,2.4,Color("4a3d2a"),.5)
				if i%3==0:k.hear(g,"squish",q,-3.,.6)
				k.round_(g,q,1.2,110,9,5.,"sod%d"%i)
		# Mud comes back down as rain.
		if t<.5:
			for i in 1 if g.reduced else 3:g.air.puff(k.spot(Vector3(randf_range(-1.4,1.4),1.,randf_range(-1.2,1.2))),Vector3(randf_range(-3.,3.),randf_range(5.,13.),randf_range(-2.,2.)),g.air.DUST,1.,randf_range(2.6,4.4),randf_range(1.4,2.6),Color("3f3222").lightened(randf()*.12),.8,1.5,-1.2,.7)
		if t<1.9:
			for i in 3 if g.reduced else 10:
				var a=randf()*TAU
				g.particle(k.spot(Vector3(cos(a)*.8,randf_range(1.,6.),sin(a)*.8)),Vector3(cos(a)*randf_range(1.,6.),randf_range(1.,8.),sin(a)*randf_range(1.,6.)),randf_range(.08,.22),["4d3d28","2f2518","6a5636"][i%3],randf_range(.8,1.5),true)
		# The gas catches.
		if on(t,dt,1.):
			k.hear(g,"flame",k.at,2.,1.2)
			g.pyro.glint(g.surface(k.at,1.6),"9affc0",9.,8.,.5)
		if t>1.:burn(g,minf(1.,(t-1.)*2.5))
		return t>3.2
	func lay(i,u):
		var e=ends[i]
		sods[i].visible=true
		k.toss(sods[i],Vector3(e[0]*.2,.9,e[1]*.2),Vector3(e[0],.12*e[2],e[1]),e[3],u,Vector3(5.,3.,4.),Vector3(.1,e[4],.12))
	func burn(g,u):
		# Gas keeps coming up through the mud and burns in many small flames.
		if g.run_time<next and next-g.run_time<1.:return
		next=g.run_time+(.16 if g.reduced else .075)
		var a=randf()*TAU
		var r=2.1*sqrt(randf())*u
		g.pyro.emit(g.pyro.TONGUE,k.spot(Vector3(cos(a)*r,.35,sin(a)*r*.9)),Vector3(randf_range(-.3,.3),1.7,0),lerpf(1.7,.8,r/2.1),randf_range(.55,.9),1.,.95)
		if g.pyro.warm_time<=.1:
			g.pyro.glow.position=k.spot(Vector3(0,1.8,0))
			g.pyro.warm_time=.2
	func after(g,_dt):
		burn(g,1.)
		var beat=int(g.run_time)
		k.round_(g,k.at,1.6,30,4,2.,"wisp%d"%beat,"FIRE")
	func rest(g):
		skin.visible=false
		veins.visible=false
		pool.visible=true
		geyser.visible=false
		for i in ends.size():lay(i,1.)
		burn(g,1.)
		k.block(g,0,0,1.7,1.5,0.,true)

# 16 White Silence: the drill stands on ice that never healed. The ice breaks,
# plates stand on end and the lake takes who stood on them.
class Floe:
	extends Frame.Piece
	const R=4.6
	var hole
	var rig
	var mark
	var plates=[]
	var rows=[]
	var spout
	func _init():
		SITES=[[15,6,0],[7.5,12,0],[1.5,7.5,0]]
		ROOM=[[-6.2,0,1.3,1.3]]
		WARN=1.9
		WIDE=5.
		HARM=[[-1.4,1.4],[2.2,-1.]]
		FILM=[.18,.45,.95,2.2]
	func build():
		rig=Node3D.new()
		k.root.add_child(rig)
		rig.position=Vector3(-6.2,0,0)
		k.model(func(g):
			for i in 3:
				var a=i*TAU/3.+.5
				g.rod(Vector3(cos(a)*1.15,0,sin(a)*1.15),Vector3(cos(a)*.12,4.2,sin(a)*.12),.09,"b5552f",.8,6)
				g.solid(Vector3(cos(a)*1.15,.06,sin(a)*1.15),Vector3(.5,.12,.5),IRON,.8,Vector3.ZERO,7)
				g.rod(Vector3(cos(a)*.75,1.5,sin(a)*.75),Vector3(cos(a+TAU/3.)*.75,1.5,sin(a+TAU/3.)*.75),.05,IRON,1.,5)
			g.rod(Vector3(0,0,0),Vector3(0,4.4,0),.08,"8f9aa0",1.,7)
			for i in 11:g.solid(Vector3(0,.2+i*.2,0),Vector3(.62,.05,.62),["8f9aa0","70787c"][i%2],.8,Vector3(.25,i*.6,0),8)
			g.box(Vector3(0,3.1,0),Vector3(.8,.7,.6),"c98a2e")
			g.box(Vector3(0,3.5,0),Vector3(.84,.1,.64),"eef3f5")
			P.hazard(g,Vector3(0,3.1,.31),.7,.2,4)
			for i in 7:g.solid(Vector3(cos(i*2.4)*.9,.08,sin(i*2.4)*.9),Vector3(.7,.22,.5),"e6eef2",.5,Vector3(0,i,0),7),Vector3.ZERO,Geo.Paint.RIG,rig)
		k.wall(-6.2,0,.95,.95)
		hole=k.model(func(g):
			var d=RandomNumberGenerator.new()
			d.seed=19
			g.solid(Vector3(0,.02,0),Vector3(R*2.02,.03,R*1.9),"0a1418",.98,Vector3.ZERO,17)
			for i in 34:
				var a=i*TAU/34.
				g.solid(Vector3(cos(a)*R*d.randf_range(.97,1.08),.07,sin(a)*R*.94*d.randf_range(.97,1.08)),Vector3(d.randf_range(.7,1.3),.16,d.randf_range(.4,.8)),["cfe3ea","a9c9d6","e8f2f5"][i%3],.72,Vector3(.16*sin(a),-a+PI*.5,-.16*cos(a)),5)
			for i in 9:g.solid(Vector3(cos(i*2.4)*R*.3*sqrt(i),.05,sin(i*2.4)*R*.28*sqrt(i)),Vector3(.5,.05,.36),"7fa3b2",.7,Vector3(0,i,0),6),Vector3.ZERO,Geo.Paint.OUTDOOR)
		hole.visible=false
		# One plate in the middle, then two rings, cut so that they fill the round.
		for ring in [[1,0.,1.5],[6,2.35,1.55],[8,3.9,1.35]]:
			for i in ring[0]:
				var a=i*TAU/ring[0]+ring[1]
				var wide=2.7 if ring[0]==1 else TAU*ring[1]/ring[0]*1.08
				var tip=k.dice.randf_range(.55,1.35)*(1. if k.dice.randf()<.75 else -1.)
				rows.append([cos(a)*ring[1],sin(a)*ring[1]*.94,a,tip,k.dice.randf_range(-.5,.15),ring[1]])
				var n=k.model(func(g):
					g.solid(Vector3.ZERO,Vector3(ring[2]*1.25,.34,wide),["b9d5df","cfe3ea","a3c4d2"][i%3],.9,Vector3.ZERO,5+i%3)
					g.solid(Vector3(0,.18,0),Vector3(ring[2]*1.1,.06,wide*.86),"eef5f7",.8,Vector3(0,.3,0),5+i%3)
					g.solid(Vector3(0,-.2,0),Vector3(ring[2]*1.05,.2,wide*.86),"5f8ea3",1.2,Vector3.ZERO,5+i%3),Vector3(0,-3.,0),Geo.Paint.OUTDOOR)
				n.visible=false
				plates.append(n)
		spout=k.jet(.5,1.9,7.,Frame.WATER)
		k.trigger(-4.45,1.35,.4,.38)
	func idle(g,dt):
		if randf()<dt*.8:k.steam(g,k.spot(Vector3(-6.2,.3,.4)),Vector3(.3,.7,0),.7,2.,.3)
	func struck(g):k.hear(g,"ice",k.at,-2.,.8)
	func warn(g,t,dt):
		var u=t/WARN
		if t<=dt:
			mark=k.cracks(g,k.at,R+.7,"bff0ff")
			k.hear(g,"far_ice0",k.at,6.,.8)
			k.hear(g,"servo",k.p(-6.2,0),0.,.6)
		if on(t,dt,.7):k.hear(g,"far_ice1",k.at,8.,.7)
		if on(t,dt,1.3):k.hear(g,"ice",k.at,5.,.5)
		k.crack(mark,u)
		rig.position.x=-6.2+.05*sin(t*41.)*u
		rig.rotation.y+=dt*9.*u
		k.tremble(g,k.at,.2+.7*u)
		if randf()<dt*30.*u:
			var a=randf()*TAU
			var r=randf()*R
			k.spray(g,k.p(cos(a)*r,sin(a)*r),2,.7)
			g.air.puff(k.spot(Vector3(cos(a)*r,.2,sin(a)*r)),Vector3(0,1.4,0),g.air.DUST,.3,1.1,.9,Color("e8f2f5"),.6,.8,.1)
	func begin(g):
		hole.visible=true
		rig.rotation.y=0.
		k.hear(g,"ice",k.at,6.,.35)
		k.hear(g,"boom",k.at,-1.,.7)
		k.hear(g,"splash",k.at,3.,.6)
		k.thump(g,k.at,1.)
		k.dust(g,k.at,14,2.,5.,Color("dfeaee"),.5)
		k.round_(g,k.at,R+.3,900,42,4.,"under","ICE")
		k.smash(g,k.at,R*.8,90)
	func run(g,t,dt):
		pose(t)
		k.grow(g,spout,clampf(t*5.,0.,1.),1.-smoothstep(.25,.95,t),true)
		if t<1.3:
			for i in 1 if g.reduced else 3:
				var a=randf()*TAU
				k.spray(g,k.p(cos(a)*randf()*R,sin(a)*randf()*R),3,1.5*(1.3-t)+.3)
				if t<.4:g.air.puff(k.spot(Vector3(cos(a)*2.,.4,sin(a)*2.)),Vector3(cos(a)*3.,randf_range(4.,9.),sin(a)*3.),g.air.STEAM,.8,3.,1.3,Color("e4eff3"),.6,1.6,-.6,.7)
		for z in g.enemies:
			if z.kind!=7 and z.health>0 and g.flat(z).distance_to(k.at)<R-.4 and t<2.:g.damage(z,40,k.way(1,0),false,false,"ICE")
		if on(t,dt,.5):
			k.hear(g,"splash",k.p(-6.,0),2.,.8)
			k.spray(g,k.p(-5.2,0),16,1.3)
		# The rig follows, its foot is gone.
		var s=clampf((t-.1)/.6,0.,1.)
		rig.rotation.z=-1.02*s*s
		rig.position=Vector3(-6.2+1.*s,-.5*s,0)
		return t>2.4
	func pose(t):
		for i in plates.size():
			var r=rows[i]
			var u=clampf((t-.04*r[5])/.5,0.,1.)
			var top=1.-pow(1.-u,3.)
			var bob=exp(-t*1.5)*sin(t*7.+i)*.18
			plates[i].visible=true
			plates[i].position=Vector3(r[0]*(1.+.05*top),.1+top*(r[4]+.28*absf(r[3]))+sin(PI*u)*.9+bob*u,r[1]*(1.+.05*top))
			plates[i].rotation=Vector3(0,-r[2],0)
			plates[i].rotate_object_local(Vector3(0,0,1),r[3]*top+bob*u)
	func rest(g):
		hole.visible=true
		spout.visible=false
		rig.position=Vector3(-5.2,-.5,0)
		rig.rotation=Vector3(0,0,-1.02)
		pose(30.)
		k.block(g,0,0,R*.72,R*.68,0.,true)
		k.block(g,-3.8,0,1.4,.4,0.,true)

# 19 Fort Bastion: the old siege gun was loaded for a parade and never fired.
# The ball skips down the yard, the gun jumps back and loses a wheel.
class Siege:
	extends Frame.Piece
	const LONG=20.
	const TRIP=1.05
	var gun
	var wheel
	var ball
	var flash
	var white
	var glow_
	func _init():
		SITES=[[-7.5,-4.5,315],[9,-3,0],[-12,9,105]]
		ROOM=[[-.8,0,2.9,1.7],[-3.,2.6,.6,.6]]
		WARN=1.8
		WIDE=7.
		HARM=[[5.,.2],[13.,-.2]]
		FILM=[.07,.4,.85,1.5]
	func build():
		gun=Node3D.new()
		k.root.add_child(gun)
		k.model(func(g):
			# Bronze, two rings, a mouth like a bell.
			g.rod(Vector3(-1.9,1.35,0),Vector3(2.4,1.65,0),.52,"8a7a45",.76,18)
			for v in [[-1.8,.6],[-.7,.56],[.6,.5],[1.7,.46]]:
				var c=Vector3(v[0],1.35+.07*(v[0]+1.9),0)
				g.rod(c-Vector3(.09,0,0),c+Vector3(.09,.01,0),v[1],"a08c4c",1.,18)
			g.rod(Vector3(2.35,1.645,0),Vector3(2.6,1.66,0),.42,"a08c4c",1.25,18)
			g.rod(Vector3(2.58,1.66,0),Vector3(2.64,1.665,0),.3,"15120f",1.,14)
			g.solid(Vector3(-2.15,1.34,0),Vector3(.5,.5,.5),"a08c4c",.6,Vector3(0,0,PI*.5),10)
			for i in 6:P.scab(g,Vector3(-1.5+i*.6,1.85-.02*i,.18*sin(i*2.)),.7,.2,"5f7a5c",i,.2)
			# The carriage: two cheeks, a trail and an axle.
			for s in [-1,1]:
				g.box(Vector3(-.7,.95,s*.62),Vector3(3.,.5,.18),"6b4a30",Vector3(0,0,.2))
				g.box(Vector3(-2.3,.42,s*.5),Vector3(1.6,.34,.18),"5d3f2a",Vector3(0,0,.42))
				g.box(Vector3(-.6,1.24,s*.72),Vector3(1.1,.08,.04),IRON,Vector3(0,0,.2))
			g.rod(Vector3(.2,.82,-1.05),Vector3(.2,.82,1.05),.13,IRON,1.,9)
			g.box(Vector3(-2.7,.2,0),Vector3(.5,.24,1.2),IRON)
			spokes(g,Vector3(.2,.86,-1.05)),Vector3.ZERO,Geo.Paint.RIG,gun)
		wheel=k.model(func(g):spokes(g,Vector3.ZERO),Vector3(.2,.86,1.05),Geo.Paint.RIG,gun)
		glow_=k.glow(func(g):g.solid(Vector3(-1.75,1.98,0),Vector3(.2,.14,.2),"ffd070",.8,Vector3.ZERO,7),Vector3.ZERO,gun)
		glow_.visible=false
		k.wall(-.8,0,2.5,1.15)
		ball=k.model(func(g):
			g.solid(Vector3.ZERO,Vector3(.84,.84,.84),"231f1e",.7,Vector3.ZERO,12)
			g.solid(Vector3.ZERO,Vector3(.6,.92,.6),"3a322e",.7,Vector3.ZERO,10),Vector3(3.,1.6,0))
		ball.visible=false
		flash=k.jet(.5,2.3,8.,["fff8d8","ffb43c","b0340c",2.6,.3,.4,.34],Vector3(2.7,1.66,0))
		flash.rotation.z=-PI*.5
		white=k.model(func(g):
			for i in 9:g.solid(Vector3(3.6+i*1.1,.03,sin(i*2.)*.6),Vector3(1.9,.02,1.1+.1*i),["2a2523","3b3430"][i%2],.7,Vector3(0,i,0),8))
		white.visible=false
		k.trigger(-3.,2.6,.42,.42,func(g):
			g.solid(Vector3(0,.5,0),Vector3(.8,1.,.8),"9c3b2a",1.,Vector3.ZERO,12)
			for y in [.12,.5,.88]:g.solid(Vector3(0,y,0),Vector3(.86,.09,.86),IRON,1.,Vector3.ZERO,12)
			P.hazard(g,Vector3(0,.66,.42),.5,.22,4)
			for i in 9:g.solid(Vector3(.5+.2*sin(i*2.),.04,.3*cos(i*2.4)),Vector3(.3,.05,.2),"26232a",.5,Vector3(0,i,0),5)
			g.rod(Vector3(0,1.,0),Vector3(.2,1.3,-.1),.03,"d9a13f",1.,4),1.7)
	func spokes(g,c):
		P.ring(g,c,.8,.09,"5d3f2a",18,Vector3(0,0,1),0.,TAU,6)
		P.ring(g,c,.88,.04,IRON,18,Vector3(0,0,1),0.,TAU,5)
		for i in 5:
			var d=Vector3(cos(i*PI/5.),sin(i*PI/5.),0)*.8
			g.rod(c-d,c+d,.055,"6b4a30",1.,5)
		g.rod(c-Vector3(0,0,.16),c+Vector3(0,0,.16),.17,IRON,1.,9)
	func idle(g,dt):
		if randf()<dt*.8:g.particle(k.spot(Vector3(-2.8,1.2,2.4)),Vector3(.3,.8,0),.04,"ffb04a",.6,true)
	func struck(g):k.dust(g,k.p(-2.8,2.6),2,.5,1.,Color("3a3636"))
	func warn(g,t,dt):
		var u=t/WARN
		if t<=dt:
			k.arrows(g,k.p(3.,0),k.p(LONG+1.,0),1.5)
			k.hear(g,"sizzle",k.at,3.,1.5)
		if on(t,dt,.7):k.hear(g,"sizzle",k.at,4.,1.8)
		# The match runs along the cord to the touch hole.
		var a=Vector3(-3.,1.2,2.6)
		var b=Vector3(-2.5,.2,1.2)
		var c=Vector3(-1.75,2.,0)
		var v=a.lerp(b,u*2.) if u<.5 else b.lerp(c,u*2.-1.)
		k.sparks(g,k.spot(v),3,null,"ffe08a")
		if fposmod(t,.08)<=dt:g.pyro.emit(g.pyro.HALO,k.spot(v),Vector3.ZERO,2.,.13,1.,.8)
		glow_.visible=u>.86
		gun.position.y=.02*sin(t*40.)*u
		if u>.5:k.tremble(g,k.at,u*.5)
	func begin(g):
		gun.position.y=0.
		glow_.visible=false
		white.visible=true
		var q=k.p(3.4,0)
		var f=k.way(1,0)
		k.hear(g,"boom",q,6.,.55)
		k.hear(g,"gun_launcher",q,2.,.5)
		k.thump(g,q,1.25)
		g.pyro.glint(g.surface(q,1.8),"ffd9a0",14.,12.,.3)
		k.round_(g,k.p(4.4,0),3.3,420,28,15.,"mouth","FIRE")
		# Black powder: a white wall of smoke rolls out in front.
		for i in 10 if g.reduced else 26:
			var s=randf_range(-1.,1.)
			g.air.puff(k.spot(Vector3(2.8+randf()*1.6,1.6,s*.5)),g.world(f*randf_range(3.,15.)+f.orthogonal()*s*3.4,randf_range(0.,2.2)),g.air.SMOKE,1.,randf_range(3.,5.),randf_range(2.6,5.),Color("d9d4c8").darkened(randf()*.2),.72,1.9,.12,.8)
	func where(t):
		var u=clampf(t/TRIP,0.,1.)
		var x=lerpf(3.,LONG+1.2,1.-pow(1.-u,1.25))
		return Vector3(x,.42+1.25*absf(cos(u*PI*2.5))*(1.-u*.75),.25*sin(u*7.))
	func run(g,t,dt):
		k.grow(g,flash,clampf(t*16.,0.,1.),1.-smoothstep(.12,.34,t))
		var s=1.-pow(1.-clampf(t/.7,0.,1.),3.)
		gun.position=Vector3(-2.7*s,0,0)
		gun.rotation.z=.36*sin(PI*clampf(t/.55,0.,1.))
		loose(clampf((t-.08)/1.1,0.,1.))
		if on(t,dt,.55):
			k.thump(g,k.p(-3.,0),.35)
			k.dust(g,k.p(-3.,0),6,1.4)
			k.hear(g,"fall_wood",k.p(-3.,0),2.,.7)
		if t<=TRIP:
			ball.visible=true
			var was=where(maxf(0.,t-dt))
			var now=where(t)
			ball.position=now
			ball.rotation.z-=dt*16.
			k.strip(g,k.p(was.x-.8,was.z),k.p(now.x+.9,now.z),1.45,800,42,16.,"ball",(k.way(1,0)+k.way(0,1)*randf_range(-.5,.5)).normalized())
			if fposmod(t,.05)<=dt:g.air.puff(k.spot(now),Vector3(0,.5,0),g.air.SMOKE,.5,1.7,1.6,Color("c9c3b8"),.5,.8,.1)
			for i in [1,3,5]:
				if on(t,dt,TRIP*i/5.):
					var q=k.p(now.x,now.z)
					k.thump(g,q,.55)
					k.dust(g,q,7,1.4,4.)
					k.sparks(g,k.spot(Vector3(now.x,.2,now.z)),9,k.way(1,0))
					g.arena.terrain.impact(q,.45)
					k.hear(g,"crush",q,3.,.7)
			if fposmod(t,.12)<=dt:k.smash(g,k.p(now.x,now.z),1.7,150)
		if on(t,dt,TRIP):
			ball.position=Vector3(LONG+1.2,.3,where(TRIP).z)
			ball.rotation.z=0.
			k.boom(g,k.p(LONG+1.2,0),.8,3.6,260,18,"end")
		return t>2.1
	func loose(u):
		k.toss(wheel,Vector3(.2,.86,1.05),Vector3(.9,.1,3.),.8,u,Vector3(-PI*.5,0,0)+Vector3(0,0,-9.),Vector3(PI*.5,0,0))
	func rest(g):
		glow_.visible=false
		flash.visible=false
		white.visible=true
		gun.position=Vector3(-2.7,-.1,.0)
		gun.rotation=Vector3(.2,0,0)
		loose(1.)
		ball.visible=true
		ball.position=Vector3(LONG+1.2,.3,where(TRIP).z)
		ball.rotation.z=0.
		k.block(g,-3.5,0,2.3,1.1)

# 21 Biohazard Lab: a sphere full of cold. It bursts, ice grows out of the floor
# ring by ring, holds everybody and then flies apart.
class Dewar:
	extends Frame.Piece
	const REACH=6.4
	const SPLIT=1.75
	var globe
	var frost
	var floor_
	var mark
	var halves=[]
	var rings=[]
	var stumps
	func _init():
		SITES=[[15,-6,345],[-13.5,3,30],[22.5,18,135]]
		ROOM=[[0,0,1.9,1.8],[2.8,1.3,.6,.6]]
		WARN=1.8
		WIDE=4.
		HARM=[[-1.,3.4],[4.4,-1.6]]
		FILM=[.22,.75,1.6,1.95]
	func shell(g,low,high):
		for i in 7:
			var a=lerpf(low,high,i/7.)
			var b=lerpf(low,high,(i+1)/7.)
			var r=maxf(.02,cos(a))
			g.solid(Vector3(0,(sin(a)+sin(b))*.8,0),Vector3(3.2*r,maxf(.02,(sin(b)-sin(a))*1.6),3.2*r),["dfe6e8","cfd8dc"][i%2],maxf(.02,cos(b)/r),Vector3.ZERO,18)
	func build():
		k.model(func(g):
			for i in 5:
				var a=i*TAU/5.+.3
				g.rod(Vector3(cos(a)*1.35,0,sin(a)*1.35),Vector3(cos(a)*1.2,2.,sin(a)*1.2),.12,"8d989d",1.,8)
				g.box(Vector3(cos(a)*1.35,.07,sin(a)*1.35),Vector3(.5,.14,.5),STONE)
			P.tube(g,[Vector3(.2,.9,0),Vector3(.8,.5,.4),Vector3(1.8,.5,1.),Vector3(2.8,.6,1.3)],.1,"b7c4ca",8)
			for i in 6:g.solid(Vector3(.8+i*.34,.56,.4+i*.16),Vector3(.3,.22,.3),"eef6f8",.6,Vector3(0,i,0),7),Vector3.ZERO,Geo.Paint.RIG)
		globe=Node3D.new()
		k.root.add_child(globe)
		globe.position=Vector3(0,2.5,0)
		for s in [-1,1]:
			halves.append(k.model(func(g):
				if s>0:shell(g,0.,PI*.5)
				else:shell(g,-PI*.5,0.)
				g.solid(Vector3(0,s*.06,0),Vector3(3.34,.12,3.34),"7f8d93",1.,Vector3.ZERO,18)
				if s>0:
					P.ladder(g,Vector3(-1.62,-.3,.2),Vector3(-.4,1.6,.2),.36,8,"7f8d93",Vector3(0,0,1))
					g.rod(Vector3(0,1.5,0),Vector3(0,2.1,0),.16,"7f8d93",1.,8)
					P.trefoil(g,Vector3(0,.55,1.58),.26)
				else:P.grime(g,Vector3(-1.2,-.4,1.3),Vector3(1.2,-.4,1.3),.6,9,"8fa4ac"),Vector3.ZERO,Geo.Paint.RIG,globe))
		k.wall(0,0,1.45,1.35)
		frost=k.model(func(g):
			for i in 40:
				var y=1.-2.*(i+.5)/40.
				var r=sqrt(1.-y*y)
				var a=i*2.39996
				g.solid(Vector3(cos(a)*r,y,sin(a)*r)*1.62,Vector3(.5,.2,.5),["ffffff","dff2f8"][i%2],.5,Vector3(y,a,r),6),Vector3.ZERO,Geo.Paint.OUTDOOR,globe)
		frost.visible=false
		floor_=k.model(func(g):
			for i in 60:
				var r=REACH*sqrt((i+.5)/60.)
				var a=i*2.39996
				g.solid(Vector3(cos(a)*r,.02+.0004*i,sin(a)*r),Vector3(2.3,.02,1.5),["8fb4c6","7ba3b8","a6c6d4"][i%3],.8,Vector3(0,a*1.7,0),7))
		floor_.visible=false
		for j in 4:
			var n=k.model(func(g):
				var d=RandomNumberGenerator.new()
				d.seed=j*13+5
				var count=[8,14,20,26][j]
				for i in count:
					var a=(i+d.randf()*.7)*TAU/count
					var r=1.9+j*1.35+d.randf_range(-.35,.35)
					var h=d.randf_range(1.2,2.7)*(1.15-.1*j)
					g.solid(Vector3(cos(a)*r,h*.46,sin(a)*r),Vector3(.6,h,.54)*d.randf_range(.8,1.2),["a8e4ff","e8fbff","5cb4dc"][i%3],.04,Vector3(sin(a)*.42,a,-cos(a)*.42),5),Vector3.ZERO,Geo.Paint.OUTDOOR)
			n.visible=false
			rings.append(n)
		stumps=k.model(func(g):
			for i in 44:
				var a=i*2.39996
				var r=1.7+4.4*sqrt(i/44.)
				g.solid(Vector3(cos(a)*r,.1,sin(a)*r),Vector3(.5,.24+.2*absf(sin(i*3.)),.4),["bfe4f2","e4f5fb","93c8dd"][i%3],.3,Vector3(.3*sin(i),a,.3*cos(i)),5),Vector3.ZERO,Geo.Paint.OUTDOOR)
		stumps.visible=false
		k.trigger(2.8,1.3,.4,.4,func(g):
			g.solid(Vector3(0,.1,0),Vector3(.9,.2,.9),"4a4644",1.,Vector3.ZERO,8)
			g.rod(Vector3(0,.1,0),Vector3(0,1.05,0),.2,"9c3b2a",1.,10)
			g.rod(Vector3(0,1.05,0),Vector3(0,1.16,0),.3,"b85a3a",1.,10)
			P.hazard(g,Vector3(0,.5,.21),.4,.3,3)
			P.ring(g,Vector3(0,1.34,0),.27,.045,"d9a13f",12),1.85)
	func idle(g,dt):
		if randf()<dt*2.:k.steam(g,k.spot(Vector3(1.4,.5,.8)),Vector3(.4,-.1,.5),.8,2.,.34)
	func struck(g):k.steam(g,k.spot(Vector3(2.8,.9,1.7)),g.world(k.way(.4,1)*3.4,.2),.8,.8,.6)
	func warn(g,t,dt):
		var u=t/WARN
		if t<=dt:
			mark=k.cracks(g,k.at,REACH,"9fe8ff")
			k.hear(g,"re_steam",k.at,2.,1.4)
		if on(t,dt,.8):k.hear(g,"ice",k.at,1.,.8)
		if on(t,dt,1.3):k.hear(g,"far_hull",k.at,1.,1.3)
		k.crack(mark,u)
		frost.visible=u>.25
		frost.scale=Vector3.ONE*(.9+.13*u)
		globe.position=Vector3(.035*sin(t*47.)*u,2.5,.03*sin(t*39.)*u)
		k.tremble(g,k.at,.6*u)
		for i in 1 if g.reduced else 2:
			if randf()<dt*40.:
				var a=randf()*TAU
				k.steam(g,k.spot(Vector3(cos(a)*1.4,1.4,sin(a)*1.4)),g.world(Vector2.from_angle(a)*2.6*u,-1.),1.2,1.2,.5,Color("eaf6fa"))
	func begin(g):
		k.hear(g,"boom",k.at,1.,1.1)
		k.hear(g,"ice",k.at,6.,.6)
		k.thump(g,k.at,.9)
		g.pyro.glint(g.surface(k.at,2.),"c8f0ff",11.,10.,.4)
		k.dust(g,k.at,22,2.4,7.,Color("e6f3f7"),.62)
		floor_.visible=true
		frost.visible=false
	func run(g,t,dt):
		fly(t/1.05)
		if on(t,dt,1.05):
			k.thump(g,k.p(-4.2,-2.6),.4)
			k.hear(g,"fall_metal",k.p(-4.2,-2.6),3.,.6)
		var front=1.6+t*9.5
		floor_.scale=Vector3(minf(1.,front/REACH),1.,minf(1.,front/REACH))
		for j in 4:
			var u=clampf((t-.09-.13*j)/.13,0.,1.)
			rings[j].visible=u>0. and t<SPLIT
			rings[j].scale=Vector3(1.,u*(1.+.22*sin(u*PI)),1.)
			if on(t,dt,.1+.13*j):k.hear(g,"ice",k.at,3.,.9+.12*j)
		if t<.75:
			k.round_(g,k.at,minf(front,REACH),70,14,2.,"cold","ICE")
			for z in g.enemies:
				if z.kind!=7 and z.health>0 and g.flat(z).distance_to(k.at)<minf(front,REACH):z.frozen=maxf(z.frozen,SPLIT+.2-t)
		if randf()<dt*22.:
			var a=randf()*TAU
			var r=randf()*REACH
			k.steam(g,k.spot(Vector3(cos(a)*r,.3,sin(a)*r)),Vector3(0,.3,0),1.6,1.8,.3,Color("eaf6fa"))
		if t>SPLIT-.5:k.tremble(g,k.at,.8)
		if on(t,dt,SPLIT):
			k.hear(g,"ice",k.at,8.,.5)
			k.hear(g,"debris",k.at,3.,1.6)
			k.thump(g,k.at,.8)
			k.round_(g,k.at,REACH,900,30,9.,"split","ICE")
			for i in 40 if g.reduced else 110:
				var a=randf()*TAU
				var r=1.6+4.6*sqrt(randf())
				g.particle(k.spot(Vector3(cos(a)*r,randf_range(.3,1.4),sin(a)*r)),Vector3(cos(a)*randf_range(0.,5.),randf_range(2.,7.),sin(a)*randf_range(0.,5.)),randf_range(.07,.22),["e4f5fb","93c8dd","ffffff"][i%3],randf_range(.6,1.2),true)
			stumps.visible=true
		return t>3.
	func fly(u):
		k.toss(halves[1],Vector3.ZERO,Vector3(-4.2,-1.9,-2.6),3.,u,Vector3(5.,2.,7.),Vector3(.25,.4,2.7))
		k.toss(halves[0],Vector3.ZERO,Vector3(.2,-1.,.1),.2,u,Vector3(.3,0,.2),Vector3(.12,0,.16))
	func rest(g):
		globe.position=Vector3(0,2.5,0)
		frost.visible=false
		floor_.visible=true
		floor_.scale=Vector3.ONE
		stumps.visible=true
		for n in rings:n.visible=false
		fly(1.)
		k.block(g,0,0,1.4,1.3)
		k.block(g,-4.2,-2.6,1.3,1.2,.4,true)
