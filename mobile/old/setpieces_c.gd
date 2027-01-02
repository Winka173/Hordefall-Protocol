extends RefCounted
# The big moments of regions 22 to 32. The frame is setpiece.gd, regions without
# a row have none.
const Frame=preload("res://old/setpiece.gd")
const P=preload("res://old/landmark_parts.gd")
const Geo=preload("res://old/geometry.gd")
const IRON="3d3b3a"
const RUST="7b4a30"
const STONE="8f887c"
const SOOT="2b2626"
static var BOOK={22:Vessel,23:Swarm,24:Dominoes,25:Flywheel,26:Carousel,27:Rocket,28:Arm,29:Turbine,30:Gusher,31:Whale,32:Bell}

# 22 Reactor Zero: a pressure vessel that still boils by itself. It leaves the
# ground on its own steam and comes down somewhere else.
class Vessel:
	extends Frame.Piece
	const UP=2.5
	const LAND=Vector3(9.2,1.35,1.2)
	const LEAN=Vector3(.12,.6,-.42)
	var body
	var glow_
	var stub
	var plume
	var ringed
	var shade
	var mark
	func _init():
		SITES=[[1.5,-21,30],[13.5,0,210],[-7.5,16.5,345]]
		ROOM=[[-.7,0,2.7,1.7]]
		WARN=1.8
		WIDE=8.
		HARM=[[2.,2.],[9.2,1.2]]
		FILM=[.3,1.1,2.56,2.9]
	func build():
		body=Node3D.new()
		k.root.add_child(body)
		k.model(func(g):
			g.solid(Vector3(0,3.3,0),Vector3(2.1,4.4,2.1),"b7b9ae",1.,Vector3.ZERO,16)
			g.solid(Vector3(0,5.85,0),Vector3(2.1,.7,2.1),"a5a89d",.5,Vector3.ZERO,16)
			g.solid(Vector3(0,.8,0),Vector3(1.3,.7,1.3),"8f9289",1.6,Vector3.ZERO,16)
			for y in [1.3,2.8,4.3,5.45]:g.solid(Vector3(0,y,0),Vector3(2.24,.13,2.24),"7f837b",1.,Vector3.ZERO,16)
			P.bolts(g,Vector3(0,5.56,0),1.02,14)
			g.rod(Vector3(0,6.1,0),Vector3(0,6.7,0),.2,"8f9289",1.,9)
			g.rod(Vector3(0,6.5,0),Vector3(.7,6.5,0),.13,"8f9289",1.,8)
			g.solid(Vector3(0,3.6,1.05),Vector3(1.,1.,.07),"d9a13f",0.,Vector3.ZERO,3)
			P.trefoil(g,Vector3(0,3.44,1.1),.24)
			P.ladder(g,Vector3(-1.1,1.,.3),Vector3(-1.1,5.6,.3),.4,13,"7f837b",Vector3(0,0,1))
			for i in 6:P.scab(g,Vector3(sin(i*.6-1.5)*1.07,1.6+.7*(i%4),cos(i*.6-1.5)*1.07),.8,.24,RUST,i,i*.6-1.5)
			for i in 3:g.solid(Vector3(cos(i*2.1+.5)*.8,.55,sin(i*2.1+.5)*.8),Vector3(.26,1.,.26),"7f837b",.8,Vector3.ZERO,7),Vector3.ZERO,Geo.Paint.RIG,body)
		glow_=k.glow(func(g):
			for y in [2.05,4.85]:
				for i in 7:g.solid(Vector3(sin(i*.42-1.26)*1.08,y,cos(i*.42-1.26)*1.08),Vector3(.24,.24,.1),"9ff2e2",.8,Vector3(0,i*.42-1.26,0),8),Vector3.ZERO,body)
		stub=k.model(func(g):
			g.solid(Vector3(0,.14,0),Vector3(3.,.28,3.),STONE,.95,Vector3.ZERO,12)
			g.rod(Vector3(-1.05,1.,0),Vector3(-2.9,1.,0),.26,"8f9289",1.,10)
			g.rod(Vector3(-2.9,1.,0),Vector3(-2.9,.0,0),.26,"8f9289",1.,10)
			g.rod(Vector3(-2.9,1.,-.7),Vector3(-2.9,3.,-1.),.2,"8f9289",1.,9)
			for x in [-1.5,-2.4]:g.rod(Vector3(x-.06,1.,0),Vector3(x+.06,1.,0),.38,"7f837b",1.,12)
			g.box(Vector3(-2.2,.4,0),Vector3(.3,.8,.5),IRON),Vector3.ZERO,Geo.Paint.RIG)
		plume=k.jet(.9,2.9,9.,Frame.STEAM)
		ringed=k.model(func(g):
			for i in 12:g.box(Vector3(cos(i*.52)*(1.4+.4*sin(i*3.)),.12,sin(i*.52)*(1.4+.3*cos(i*2.))),Vector3(.7,.1,.4),["7f837b","5f6460",RUST][i%3],Vector3(.2*sin(i),i*1.3,.2)))
		ringed.visible=false
		k.wall(0,0,1.15,1.15)
		k.wall(-2.5,0,.7,.4,true)
		k.trigger(-2.45,1.25,.42,.4,func(g):
			g.solid(Vector3(0,.1,0),Vector3(.9,.2,.8),"4a4644",1.,Vector3.ZERO,8)
			g.rod(Vector3(0,.1,0),Vector3(0,1.05,0),.19,"9c3b2a",1.,9)
			g.rod(Vector3(0,.98,-.1),Vector3(0,.98,-1.1),.16,"9c3b2a",1.,8)
			P.hazard(g,Vector3(0,.5,.2),.44,.34,3)
			P.ring(g,Vector3(0,1.3,0),.36,.05,"d9a13f",14)
			for i in 4:g.rod(Vector3(0,1.3,0),Vector3(cos(i*PI*.5)*.36,1.3,sin(i*PI*.5)*.36),.035,"d9a13f",1.,4),1.9)
	func idle(g,dt):
		glow_.visible=sin(g.run_time*2.2)>-.75
		if randf()<dt*2.2:k.steam(g,k.spot(Vector3(.75,6.5,0)),g.world(k.way(1,0)*1.4,.9),.8,1.6,.4)
	func struck(g):k.steam(g,k.spot(Vector3(-2.4,1.,.6)),g.world(k.way(-.4,1)*3.,.6),.9,.9,.5)
	func warn(g,t,dt):
		var u=t/WARN
		if t<=dt:
			k.hear(g,"alarm",k.at,-3.,.7)
			k.hear(g,"re_steam",k.at,-1.,.5)
			mark=k.cracks(g,k.at,5.2,"8fe8d8")
		k.crack(mark,u)
		body.position=Vector3(.05*sin(t*43.)*u,.06*absf(sin(t*37.))*u,.05*cos(t*51.)*u)
		glow_.visible=fposmod(t*lerpf(4.,14.,u),1.)<.6
		k.tremble(g,k.at,.2+.8*u)
		for i in 1 if g.reduced else 2:
			if randf()<dt*40.*u:
				var a=randf()*TAU
				k.steam(g,k.spot(Vector3(cos(a)*1.1,randf_range(.4,1.2),sin(a)*1.1)),g.world(k.way(cos(a),sin(a))*randf_range(3.,6.),.7),1.,1.,.55)
		if randf()<dt*10.:k.steam(g,k.spot(Vector3(.6,6.6,0)),g.world(k.way(1,0)*3.,3.),1.2,1.4,.6)
	func begin(g):
		k.hear(g,"boom",k.at,0.,.75)
		k.hear(g,"jet",k.at,2.,.55)
	func fly(t):
		var u=clampf(t/UP,0.,1.)
		body.position=Vector3(LAND.x*u,LAND.y*u*u+4.*17.*u*(1.-u),LAND.z*u)
		body.rotation=LEAN*smoothstep(.2,1.,u)+Vector3(.5*sin(u*TAU),0,.7*sin(u*PI*2.))*(1.-u)
	func run(g,t,dt):
		if t<=dt:
			k.thump(g,k.at,1.2)
			k.dust(g,k.at,20,1.7,8.,Color("c9cfcb"),.5)
			k.smash(g,k.at,3.6,130)
			g.arena.terrain.impact(k.at,.9)
			g.pyro.glint(k.spot(Vector3(0,1.5,0)),"bff7ea",16.,8.,.6)
			g.pyro.emit(g.pyro.WAVE,k.spot(Vector3(0,.2,0)),Vector3.ZERO,15.,.6,0.,.8)
			shade=k.shadow(g,k.p(LAND.x,LAND.z),Vector2(1.,1.))
			mark=k.cracks(g,k.p(LAND.x,LAND.z),4.,"8fe8d8")
			k.sparks(g,k.spot(Vector3(0,.6,0)),24)
		# White steam cooks everybody around the hole it left.
		var steam=1.-smoothstep(1.1,2.2,t)
		k.grow(g,plume,minf(1.,t*5.),steam,true)
		plume.scale=Vector3(1.,.7+.3*steam,1.)
		if t<1.3:
			k.round_(g,k.at,2.4+4.*minf(1.,t*2.4),210,21,12.,"steam%d"%int(t/.65),"STEAM")
			for i in 2 if g.reduced else 5:
				var d=Vector2.from_angle(randf()*TAU)
				k.steam(g,g.surface(k.at+d,.4),g.world(d*randf_range(5.,10.),randf_range(.2,2.)),2.,1.7,.5,Color("e4eae8"))
			k.tremble(g,k.at,1.)
		if t<UP:
			fly(t)
			var u=t/UP
			shade.scale=Vector3(1.+1.9*u*u,1.,1.+1.6*u*u)
			k.crack(mark,u)
			for i in 1 if g.reduced else 2:k.steam(g,k.spot(body.position),Vector3(0,-4.+6.*u,0),1.6,1.8,.55,Color("eef2f0"))
			if on(t,dt,UP-.75):k.hear(g,"far_boomer" if g.sound.samples.has("far_boomer") else "jet",k.p(LAND.x,LAND.z),-3.,.4)
			return false
		var c=k.p(LAND.x,LAND.z)
		if on(t,dt,UP):
			fly(UP)
			ringed.visible=true
			ringed.position=Vector3(LAND.x,0,LAND.z)
			k.boom(g,c,1.15,4.4,520,34,"land")
			for v in [["wreck",2.,.55],["fall_metal",2.,.5],["re_steam",2.,.7]]:k.hear(g,v[0],c,v[1],v[2])
			k.dust(g,c,20,1.8,7.)
			g.pyro.glint(g.surface(c,1.5),"9ff2e2",18.,8.,.8)
			for i in 14:
				var d=Vector2.from_angle(i*.45)
				k.steam(g,g.surface(c+d,.5),g.world(d*randf_range(5.,9.),1.),2.2,2.,.55,Color("dff2ec"))
		if g.op.enabled and on(t,dt,UP+.2):g.op.elements.soak(c,2.6,50.)
		if randf()<dt*30.:k.steam(g,g.surface(c,1.2),g.world(k.way(-1,randf_range(-.6,.6))*4.,2.4),1.3,1.6,.5)
		return t>UP+1.1
	func rest(g):
		fly(UP)
		glow_.visible=false
		plume.visible=false
		ringed.visible=true
		ringed.position=Vector3(LAND.x,0,LAND.z)
		k.block(g,LAND.x+.9,LAND.z,1.9,1.25)

# 25 Bunker: engine seven has lost its governor. Its wheel wants out.
class Flywheel:
	extends Frame.Piece
	const R=2.3
	const END=23.
	var wheel
	var frame_
	var groove=[]
	var turn=0.
	var drift
	var smoke_
	func _init():
		SITES=[[-13.5,-4.5,0],[-1.5,-9,345],[12,-15,90]]
		ROOM=[[-2.9,0,4.8,1.7]]
		WARN=2.
		WIDE=5.
		HARM=[[8.,0],[15.,0]]
		FILM=[.7,1.3,1.75,2.6]
	func build():
		frame_=k.model(func(g):
			g.box(Vector3(-3.6,.2,0),Vector3(6.6,.4,2.3),STONE)
			g.box(Vector3(-4.2,1.05,0),Vector3(4.6,1.3,1.5),"5c6f5e")
			g.box(Vector3(-4.2,1.85,0),Vector3(4.4,.3,1.15),"4d5f50")
			for i in 5:
				var x=-6.+i*.9
				g.solid(Vector3(x,2.25,0),Vector3(.72,.6,.9),"6f8470",.86,Vector3.ZERO,9)
				g.rod(Vector3(x,2.4,.3),Vector3(x,2.5,.95),.09,"b0843c",1.,7)
				g.box(Vector3(x,1.1,.78),Vector3(.62,.7,.06),"4d5f50")
				P.bolts(g,Vector3(x,1.1,.82),.26,6,"b0aca0",.05,Vector3(0,0,1))
			g.rod(Vector3(-6.4,2.5,.95),Vector3(-2.2,2.5,.95),.15,"b0843c",1.,9)
			g.rod(Vector3(-6.4,2.5,.95),Vector3(-6.4,5.,.4),.2,"7b4a30",1.,9)
			for s in [-1,1]:
				g.solid(Vector3(0,.95,s*.75),Vector3(1.4,2.2,.4),"5c6f5e",.5,Vector3.ZERO,6)
				g.solid(Vector3(0,2.3,s*.75),Vector3(.7,.5,.7),"b0843c",1.,Vector3(PI*.5,0,0),12)
			g.rod(Vector3(-1.9,1.75,0),Vector3(-2.2,1.2,0),.2,IRON,1.,8)
			P.ladder(g,Vector3(-5.,.4,-1.1),Vector3(-5.,2.,-1.1),.4,6),Vector3.ZERO,Geo.Paint.RIG)
		k.wall(-3.6,0,3.1,1.1)
		k.wall(0,0,1.5,.85)
		wheel=Node3D.new()
		k.root.add_child(wheel)
		wheel.position=Vector3(0,2.35,0)
		k.model(func(g):
			P.ring(g,Vector3.ZERO,R-.2,.24,"c8623a",26,Vector3(0,0,1),0.,TAU,8)
			for s in [-1,1]:P.ring(g,Vector3(0,0,s*.22),R-.05,.1,"e0d8c4",26,Vector3(0,0,1))
			g.rod(Vector3(0,0,-.34),Vector3(0,0,.34),.34,"6b3a2c",1.,12)
			g.rod(Vector3(0,0,-.75),Vector3(0,0,.75),.15,"b0aca0",1.,9)
			for i in 6:
				var a=i*TAU/6.
				g.rod(Vector3(cos(a)*.3,sin(a)*.3,0),Vector3(cos(a)*(R-.2),sin(a)*(R-.2),0),.17,"b0563a",.8,7)
			for i in 5:g.box(Vector3(cos(i*.2)*(R-.02),sin(i*.2)*(R-.02),0),Vector3(.1,.2,.42),["d9a13f",IRON][i%2],Vector3(0,0,i*.2)),Vector3.ZERO,Geo.Paint.RIG,wheel)
		for i in 21:
			var n=k.model(func(g):
				var d=RandomNumberGenerator.new()
				d.seed=i+5
				g.box(Vector3(0,.03,0),Vector3(1.1,.02,.34),"26211f")
				for j in 7:g.solid(Vector3(d.randf_range(-.6,.6),.07,(1. if j%2 else -1.)*d.randf_range(.22,.5)),Vector3(d.randf_range(.2,.5),.14,d.randf_range(.12,.3)),["8a857c","6b665e","57514b"][j%3],.6,Vector3(d.randf(),d.randf()*3.,.2),6),Vector3(1.4+i*1.02,0,0))
			n.visible=false
			groove.append(n)
		k.trigger(-1.8,1.85,.42,.38,func(g):
			Frame.box(g,.42,.36)
			for s in [-1,1]:g.solid(Vector3(s*.3,1.75,0),Vector3(.2,.2,.2),"b0843c",1.,Vector3.ZERO,8)
			g.rod(Vector3(-.3,1.75,0),Vector3(.3,1.75,0),.03,IRON,1.,5)
			g.rod(Vector3(0,1.2,0),Vector3(0,1.8,0),.04,IRON,1.,5),2.2)
	func idle(g,dt):
		turn+=dt*.9
		wheel.rotation.z=-turn
		if randf()<dt*1.2:g.pyro.smoke(k.spot(Vector3(-6.4,5.1,.4)),.5)
	func struck(_g):turn+=1.
	func warn(g,t,dt):
		var u=t/WARN
		turn+=dt*lerpf(2.,30.,u*u)
		wheel.rotation.z=-turn
		wheel.position=Vector3(.05*sin(t*47.),2.35+.05*sin(t*41.),.03*sin(t*53.))*Vector3(u,1,u)
		if t<=dt:
			k.arrows(g,k.p(2.4,0),k.p(END,0),1.1)
			k.hear(g,"servo",k.at,0.,.5)
		if fposmod(t,maxf(.09,.4-.17*t))<=dt:k.hear(g,"far_press",k.at,-4.+4.*u,.9+u)
		k.tremble(g,k.at,.2+.8*u)
		if randf()<dt*70.*u:k.sparks(g,k.spot(Vector3(0,1.8,.85 if randf()<.5 else -.85)),2,k.way(1,randf_range(-.6,.6)))
		if randf()<dt*16.:g.pyro.smoke(k.spot(Vector3(randf_range(-6.,-2.),2.7,0)),.7+.5*u)
		if u>.55 and randf()<dt*20.:g.pyro.flame(k.spot(Vector3(randf_range(-5.,-2.4),2.6,.2)),.6)
	func begin(g):
		k.hear(g,"wreck",k.at,2.,.7)
		k.hear(g,"boom",k.at,-3.,1.2)
		k.thump(g,k.at,.8)
		g.fx_field.kindle(g,k.p(-3.8,.2),1.,20.)
	func far(t):return minf(END,3.4*t+4.9*t*t)
	# It bounces less and less, digs in, and runs.
	func roll(t):
		var x=far(t)
		var hop=2.5-6.*t*t if t<.18 else 0.
		wheel.position=Vector3(x,maxf(R,hop)+.55*absf(sin(t*4.6))*exp(-t*.7)*float(t>.18),.0)
	func run(g,t,dt):
		var x=far(t)
		var was=far(maxf(0.,t-dt))
		if was<END:
			roll(t)
			turn+=(x-was)/R+dt*maxf(0.,14.-t*9.)
			wheel.rotation=Vector3(.05*sin(t*7.),0,-turn)
			# The fire it throws reaches further than the rim.
			k.strip(g,k.p(maxf(1.6,was-1.),0),k.p(x+.4,0),2.4,170,14,7.,"fire",null,"FIRE")
			k.strip(g,k.p(maxf(1.6,was),0),k.p(x+1.6,0),1.25,680,44,16.,"roll",(k.way(1,0)+k.way(0,1)*(.7 if randf()<.5 else -.7)).normalized())
			k.sparks(g,k.spot(Vector3(x-.3,.12,0)),5 if g.reduced else 14,k.way(-1,0))
			# It throws its own light into the dark.
			g.pyro.glow.position=k.spot(Vector3(x,2.4,1.2))
			g.pyro.warm_time=.3
			g.pyro.emit(g.pyro.TONGUE,k.spot(Vector3(x-1.,.3,0)),g.world(k.way(-1,0)*3.,1.4),1.5,.4,.95,.9)
			if fposmod(t,.3)<=dt and x>3.:g.fx_field.kindle(g,k.p(x-1.6,.2),.45,9.)
			g.gun_fx.ribbon(1,k.spot(Vector3(x-.2,.2,0)),k.spot(Vector3(x-1.8,.5,randf_range(-.5,.5))),.14,"ffca6a",.18,1.)
			if fposmod(t,.1)<=dt:k.smash(g,k.p(x+1.,0),1.7,150)
			if randf()<dt*34.:g.air.puff(k.spot(Vector3(x-1.,.3,randf_range(-.4,.4))),g.world(k.way(-.5,randf_range(-1,1))*2.4,.8),g.air.DUST,.6,2.4,2.8,Color("8f8a80"),.45,1.6,-.05)
			if fposmod(t*4.6/PI+.0,1.)*PI/4.6<=dt and t>.18:
				k.thump(g,k.p(x,0),.5)
				k.hear(g,"fall_metal",k.p(x,0),2.,.6)
			k.tremble(g,k.p(x,0),1.)
			for i in groove.size():groove[i].visible=1.4+i*1.02<x-.8
			k.notes={"t":t}
			return false
		var s=t-k.notes.t
		if s<=dt:
			var c=k.p(END,0)
			k.boom(g,c,.85,3.6,240,22,"end")
			k.thump(g,c,1.1)
			k.hear(g,"wreck",c,2.,.6)
			k.dust(g,c,16,1.5,6.)
		fall(minf(1.,s/1.3))
		if on(s,dt,1.):k.hear(g,"fall_metal",k.p(END-1.,0),2.,.8)
		return s>1.35
	# Like a coin: over on its side, ringing.
	func fall(u):
		wheel.position=Vector3(END-1.6*u,lerpf(R,.3,smoothstep(0.,.75,u)),1.1*u)
		wheel.rotation=Vector3(-PI*.5*smoothstep(0.,.75,u)+.1*sin(u*34.)*(1.-u)*float(u>.6)+.07,0,-u*2.5)
	func rest(g):
		for n in groove:n.visible=true
		fall(1.)
		k.block(g,-3.6,0,3.1,1.1)
		k.block(g,END-1.6,1.1,1.5,1.5,0.,true)

# 27 Missile Complex: a small sister of number one, forgotten on its stand with
# everything aboard. It leaves. Not far.
class Rocket:
	extends Frame.Piece
	const GO=.55
	var bird
	var arm
	var flame_
	var burnt
	var bang
	func _init():
		SITES=[[7.5,10.5,0],[7.5,-19.5,15],[19.5,3,0]]
		ROOM=[[-.8,0,3.1,2.1]]
		WARN=2.4
		WIDE=9.
		HARM=[[2.4,1.6],[6.,0]]
		FILM=[.45,1.4,2.2,4.25]
	func build():
		k.model(func(g):
			g.solid(Vector3(0,.2,0),Vector3(4.2,.4,4.2),STONE,.96,Vector3.ZERO,8)
			P.hazard(g,Vector3(0,.24,1.96),3.4,.3,11)
			for i in 4:
				var a=PI*.25+i*PI*.5
				g.rod(Vector3(cos(a)*1.3,.4,sin(a)*1.3),Vector3(cos(a)*.8,1.3,sin(a)*.8),.13,"6f726f",1.,7)
			P.ring(g,Vector3(0,1.32,0),.95,.12,"8a8d88",18)
			# A trench of plate leads the flame away along x.
			g.box(Vector3(2.8,.16,0),Vector3(1.8,.12,1.7),"5b5753",Vector3(0,0,-.1))
			P.truss(g,Vector3(-2.4,.3,0),Vector3(-2.4,8.,0),.8,8,"b1553a",.055)
			for y in [2.6,5.2]:g.box(Vector3(-2.4,y,0),Vector3(1.4,.08,1.4),"6f726f")
			P.ladder(g,Vector3(-2.9,.3,.5),Vector3(-2.9,8.,.5),.4,20,"8a8d88"),Vector3.ZERO,Geo.Paint.RIG)
		k.wall(0,0,1.7,1.7,true)
		k.wall(-2.4,0,.6,.6)
		arm=k.model(func(g):
			for y in [3.,6.]:
				g.box(Vector3(.85,y,0),Vector3(1.7,.16,.5),"d9a13f")
				g.rod(Vector3(0,y-.5,0),Vector3(1.4,y,0),.05,IRON,1.,5)
			g.rod(Vector3(.2,3.2,.3),Vector3(1.6,3.9,.3),.08,SOOT,1.,6)
			g.rod(Vector3(.2,6.2,.3),Vector3(1.6,5.9,.3),.08,SOOT,1.,6),Vector3(-2.2,0,0))
		bird=Node3D.new()
		k.root.add_child(bird)
		bird.position=Vector3(0,1.4,0)
		k.model(func(g):
			g.solid(Vector3(0,3.,0),Vector3(1.35,5.4,1.35),"d5d1c0",1.,Vector3.ZERO,16)
			g.solid(Vector3(0,6.6,0),Vector3(1.35,1.9,1.35),"9c3b2a",.12,Vector3.ZERO,16)
			g.solid(Vector3(0,.12,0),Vector3(.9,.5,.9),IRON,.7,Vector3(PI,0,0),14)
			for y in [1.2,3.9,5.5]:g.solid(Vector3(0,y,0),Vector3(1.4,.16,1.4),"3b3f41",1.,Vector3.ZERO,16)
			for i in 8:
				var a=i*TAU/8.
				if i%2:g.box(Vector3(cos(a)*.67,4.7,sin(a)*.67),Vector3(.05,1.1,.5),"3b3f41",Vector3(0,-a,0))
			for i in 4:
				var a=PI*.25+i*PI*.5
				g.solid(Vector3(cos(a)*.95,.75,sin(a)*.95),Vector3(.9,1.5,.09),"7a7f7c",.35,Vector3(0,-a,0),4)
			for i in 5:P.scab(g,Vector3(sin(i*.6-1.2)*.69,1.7+.8*i,cos(i*.6-1.2)*.69),.5,.2,RUST,i,i*.6-1.2)
			P.grime(g,Vector3(-.4,3.7,.67),Vector3(.4,3.7,.67),.9,6,"6b5a48"),Vector3.ZERO,Geo.Paint.RIG,bird)
		flame_=k.jet(.42,1.25,6.5,["fffbe0","ffb13a","d8480c",3.,.1,.1,.3],Vector3(0,.1,0),bird)
		flame_.rotation.x=PI
		burnt=k.model(func(g):
			for i in 18:
				var a=i*2.4
				g.solid(Vector3(cos(a)*.55*sqrt(i),.43 if i<7 else .03,sin(a)*.5*sqrt(i)),Vector3(1.5,.03,.9),["1f1b1b","2a2422"][i%2],.9,Vector3(0,a,0),8))
		burnt.visible=false
		k.trigger(-3.2,1.75,.5,.4,func(g):
			Frame.box(g,.5,.4)
			g.rod(Vector3(.3,.9,-.2),Vector3(1.6,.3,-1.2),.07,SOOT,1.,6))
	func idle(g,dt):
		if randf()<dt*3.:k.steam(g,k.spot(Vector3(.7,3.,.3)),g.world(k.way(.6,.5)*.8,-.9),.7,1.7,.4,Color("e8f0f2"))
	func struck(g):k.steam(g,k.spot(Vector3(.6,4.,.5)),g.world(k.way(1,.5)*3.,.2),1.,1.,.5,Color("e8f0f2"))
	func warn(g,t,dt):
		var u=t/WARN
		if t<=dt:
			k.hear(g,"alarm",k.at,0.,1.1)
			k.arrows(g,k.p(2.4,0),k.p(11.,0),1.7)
			k.cracks(g,k.at,4.8)
		if on(t,dt,1.2):k.hear(g,"alarm",k.at,0.,1.1)
		if on(t,dt,.4):k.hear(g,"servo",k.at,-2.,.6)
		arm.rotation.y=1.7*smoothstep(.15,.75,u)
		bird.position=Vector3(.02*sin(t*40.)*u,1.4,0)
		k.tremble(g,k.at,.2+.7*u*u)
		if randf()<dt*40.*u:
			var d=Vector2.from_angle(randf()*TAU)
			k.steam(g,k.spot(Vector3(0,.9,0)),g.world(d*randf_range(2.,5.),.4),1.3,1.6,.5,Color("dfe4e4"))
		if u>.72:
			k.grow(g,flame_,.24*(u-.6),.9)
			k.sparks(g,k.spot(Vector3(0,1.,0)),3)
	func begin(g):
		k.hear(g,"boom",k.at,0.,.6)
		for v in [["jet",4.,.45],["gun_rocket",2.,.5]]:k.hear(g,v[0],k.at,v[1],v[2])
		k.thump(g,k.at,1.)
		k.smash(g,k.at,3.4,110)
	func run(g,t,dt):
		var s=maxf(0.,t-GO)
		var y=1.4+2.6*s*s+1.1*s*s*s
		bird.visible=y<34.
		if bird.visible:
			bird.position=Vector3(.06*y*sin(s*1.3),y,-.02*y)
			bird.rotation=Vector3(.05*sin(s*3.),s*.4,-.1*sin(s*1.3)*minf(1.,s))
			k.grow(g,flame_,minf(1.,.4+t*2.),1.)
			flame_.scale=Vector3.ONE*(1.+.12*sin(t*43.))
			g.pyro.glow.position=k.spot(Vector3(0,minf(y,3.),0))
			g.pyro.warm_time=.4
			if fposmod(t,.12)<=dt:g.pyro.glint(k.spot(bird.position),"ffd08a",18.,6.,.25)
		if t<1.9:
			# The flame hits the plate and washes out over the ground.
			for i in 1 if g.reduced else 3:
				var d=Vector2.from_angle(randf()*TAU)
				if randf()<.45:d=Vector2(1,randf_range(-.25,.25)).normalized()
				d=d.rotated(-k.yaw)
				g.pyro.emit(g.pyro.TONGUE,g.surface(k.at+d*1.4,.5),g.world(d*randf_range(3.5,7.),.5),randf_range(1.4,2.2),randf_range(.4,.7),1.,.95)
				var smoke=Color("cfcac2") if randf()<.6 else Color("6e6761")
				g.air.puff(g.surface(k.at+d*2.,.5),g.world(d*randf_range(5.,10.),randf_range(.3,1.4)),g.air.SMOKE,1.6,5.,4.6,smoke,.62,1.3,.12,.9,.3)
			k.tremble(g,k.at,1.)
			k.round_(g,k.at,4.6,150,17,10.,"wash%d"%int(t/.6),"FIRE")
			k.strip(g,k.p(2.,0),k.p(11.,0),1.7,170,17,12.,"trench%d"%int(t/.6),k.way(1,0),"FIRE")
			for z in g.enemies:
				if g.flat(z).distance_to(k.at)<5.:z.burning=2.6
		if bird.visible and y>2.:
			for i in 1 if g.reduced else 2:g.air.puff(k.spot(bird.position+Vector3(randf_range(-.4,.4),-4.-randf()*2.,0)),Vector3(randf_range(-.6,.6),-1.,randf_range(-.4,.4)),g.air.SMOKE,1.2,4.4,6.,Color("d3cec5"),.7,1.,.05,.7)
		if on(t,dt,1.):
			for v in [[3.4,.6],[7.,-.5],[-.6,2.6]]:g.fx_field.kindle(g,k.p(v[0],v[1]),1.,16.)
			burnt.visible=true
		# Somewhere behind the houses the short trip ends.
		if on(t,dt,4.2):
			bang=k.at+(k.way(.6,-1.))*17.
			g.pyro.glint(g.surface(bang,6.),"ffd79a",46.,12.,.9)
			for v in [["far_boom",6.,.7],["boom",3.,.5]]:k.hear(g,v[0],k.at,v[1],v[2])
			k.thump(g,k.at,1.5)
			k.pillar(g,bang,16,1.7)
			g.pyro.emit(g.pyro.WAVE,g.surface(k.at,.3),Vector3.ZERO,34.,.9,0.,.6)
			k.wash(g,k.at,-k.way(.6,-1.),16.,.12)
		if t>4.2:k.tremble(g,k.at,5.4-t)
		if t>4.3 and randf()<dt*16.:g.particle(g.surface(g.flat(g.player)+Vector2(randf_range(-10,10),randf_range(-8,6)),9.),Vector3(randf_range(-1,1),-5.,randf_range(-1,1)),.08,"ffa040",1.6,true)
		return t>5.4
	func rest(_g):
		bird.visible=false
		arm.rotation.y=1.7
		burnt.visible=true

# 28 Hive: one arm of it sleeps under the street. The knot at its root feels.
class Arm:
	extends Frame.Piece
	const N=13
	const LINK=1.02
	const BLOWS=[-.52,.46,0.]    # turns of the three blows
	const EACH=1.05
	var hip
	var joints=[]
	var knot
	var ways=[]
	var lane
	var last=0.
	func _init():
		SITES=[[-1.5,12,0],[6,15,0],[13.5,13.5,0]]
		STILL=true
		ROOM=[[-.4,0,2.3,2.1]]
		WARN=1.7
		WIDE=6.
		HARM=[[6.,0],[9.,.4]]
		FILM=[.32,.8,1.4,2.62]
	func build():
		k.model(func(g):
			for i in 11:
				var a=i*TAU/11.
				g.solid(Vector3(cos(a)*1.5,.3,sin(a)*1.5),Vector3(1.1,.9+.3*sin(i*3.),.8),["6a4a44","5a3c3a","7a5850"][i%3],.5,Vector3(.2*sin(i),-a,.3),7)
				if i%2:g.solid(Vector3(cos(a)*2.05,.12,sin(a)*2.05),Vector3(1.,.3,.7),["8a857c","6f695f"][i%2],.7,Vector3(.3,-a,.2),5)
			for i in 6:
				var a=i*1.05+.3
				g.rod(Vector3(cos(a)*1.2,.4,sin(a)*1.2),Vector3(cos(a)*2.9,.05,sin(a)*2.7),.2,"6a4038",.3,6),Vector3.ZERO,Geo.Paint.GROWTH)
		k.wall(0,0,1.45,1.45)
		hip=Node3D.new()
		k.root.add_child(hip)
		hip.position=Vector3(0,.5,0)
		var parent=hip
		for i in N:
			var n=Node3D.new()
			parent.add_child(n)
			n.position=Vector3(LINK if i else 0.,0,0)
			var thick=lerpf(1.,.3,pow(i/float(N-1),.8))
			k.model(func(g):
				g.rod(Vector3(-.12,0,0),Vector3(LINK+.1,0,0),.78*thick,["c79a86","b98774"][i%2],.93,11)
				g.rod(Vector3(-.1,-.2*thick,0),Vector3(LINK+.08,-.2*thick,0),.66*thick,"e4c3aa",.93,9)
				g.solid(Vector3(LINK*.5,.56*thick,0),Vector3(LINK*.86,.42*thick,1.*thick),"4a3432",.55,Vector3.ZERO,6)
				g.solid(Vector3(LINK*.6,1.1*thick,0),Vector3(.32*thick,1.*thick,.26*thick),"f0e6c8",.1,Vector3(0,0,.5),6)
				for s in [-1,1]:g.solid(Vector3(LINK*.45,-.46*thick,s*.3*thick),Vector3(.36*thick,.2,.36*thick),"f0b89c",.7,Vector3.ZERO,8)
				if i==N-1:
					for j in 3:g.solid(Vector3(LINK+.5,.1*(j-1),.26*(j-1)),Vector3(.22,1.5,.22),"f0e6c8",.1,Vector3(.35*(j-1),0,-PI*.5),6),Vector3.ZERO,Geo.Paint.GROWTH,n)
			if i in [2,5,8,11]:k.glow(func(g):
				for z in [-1,1]:g.solid(Vector3(LINK*.5,.12*thick,z*.7*thick),Vector3(.44,.36,.24)*(.5+.6*thick),"ffb04a",.7,Vector3.ZERO,8),Vector3.ZERO,n)
			joints.append(n)
			parent=n
		pose(0.,0.,0.)
		knot=k.glow(func(g):
			for i in 9:g.solid(Vector3(cos(i*2.4)*.16*sqrt(i),.72+.26*sin(i*2.),sin(i*2.4)*.15*sqrt(i)),Vector3(.44,.46,.44),["ff9a3c","ffb85a","e8641e"][i%3],.7,Vector3(i,i*2.,0),8),Vector3(-1.9,0,1.3))
		k.trigger(-1.9,1.3,.5,.5,func(g):
			for i in 7:g.rod(Vector3(cos(i*.9)*.75,.0,sin(i*.9)*.75),Vector3(cos(i*.9)*.3,1.05,sin(i*.9)*.3),.1,"7d4a42",.6,6)
			g.solid(Vector3(0,.3,0),Vector3(1.1,.6,1.1),"6a4038",.7,Vector3.ZERO,9),0.)
		knot.set_meta("live",true)
	# up: 0 curled up in its hole, 1 high in the air. down: 1 flat on the ground.
	func pose(up,down,side,t=0.):
		hip.rotation.y=-side
		for i in N:
			var u=i/float(N-1)
			var curl=1.28 if i==0 else -.62 if i>3 else -.1
			var high=1.35 if i==0 else (.05 if i<5 else -.2-.13*sin(t*4.+i*.5))
			var flat_=0. if i else 0.
			var a=lerpf(lerpf(curl,high,up),flat_,down)
			joints[i].rotation=Vector3(0,.11*sin(t*3.+i*.7)*(1.-down)*up+(.05*sin(i*1.7) if down>0. else 0.),a)
		hip.position.y=lerpf(lerpf(-.7,.5,up),.42,down)
		hip.scale=Vector3.ONE*lerpf(.62,1.,maxf(up,down))
	func idle(g,dt):
		var s=1.+.08*sin(g.run_time*3.4)
		knot.scale=Vector3(s,1.+.12*sin(g.run_time*3.4+.6),s)
		if randf()<dt*.8:g.particle(k.spot(Vector3(-1.9,1.1,1.4)),Vector3(0,1.,0),.05,"ffb85a",1.,false)
	func struck(g):
		pose(.12,0.,0.)
		k.hear(g,"squish",k.at,0.,.6)
	func sign_(g,side):
		return k.arrows(g,k.p(2.2*cos(side),2.2*sin(side)),k.p(13.4*cos(side),13.4*sin(side)),1.3,"ffe070")
	func warn(g,t,dt):
		var u=t/WARN
		if t<=dt:
			k.hear(g,"far_moan",k.at,4.,.5)
			lane=sign_(g,BLOWS[0])
			knot.visible=false
			for i in 10:g.particle(k.spot(Vector3(-1.9,.9,1.3)),Vector3(randf_range(-3,3),randf_range(1,4),randf_range(-2,3)),.13,"e8841e" if g.blood else "c8a060",1.1,true)
			k.dust(g,k.at,12,1.3,4.,Color("6f6156"))
		if on(t,dt,.7):k.hear(g,"tail_out",k.at,2.,.5)
		pose(smoothstep(.0,.85,u),0.,BLOWS[0]*smoothstep(.2,1.,u),t)
		k.tremble(g,k.at,.6*(1.-u)+.2)
		if randf()<dt*26.:k.crumbs(g,k.spot(Vector3(randf_range(-1.6,1.6),1.,randf_range(-1.6,1.6))),1,Color("6f6156"))
	func run(g,t,dt):
		if t<EACH*3.:
			var i=int(t/EACH)
			var s=t-i*EACH
			var side=BLOWS[i]
			const HIT=.3
			if s<HIT:
				pose(1.,pow(s/HIT,2.2),side,t)
				return false
			if on(s,dt,HIT):
				pose(1.,1.,side,t)
				var a=k.p(1.6*cos(side),1.6*sin(side))
				var b=k.p(13.2*cos(side),13.2*sin(side))
				k.strip(g,a,b,1.25,430,33,12.,"blow%d"%i)
				k.strip(g,a,b,2.7,60,8,10.,"wind%d"%i)
				var mid=(a+b)*.5
				k.thump(g,mid,1.05)
				for v in [["pw_slam",2.,.7],["thud",3.,.5],["tail_in",1.,.6]]:k.hear(g,v[0],mid,v[1],v[2])
				g.pyro.glint(g.surface(mid,1.),"ffd9a0",8.,8.,.25)
				for j in 5:
					var q=a.lerp(b,(j+.5)/5.)
					k.dust(g,q,7,1.5,6.,Color("b5a288"),.6)
					k.spray(g,q,5,1.2)
					k.smash(g,q,1.7,120)
				for v in [.45,.9]:g.arena.terrain.impact(a.lerp(b,v),.5)
				g.pyro.emit(g.pyro.WAVE,g.surface(b,.15),Vector3.ZERO,8.,.45,0.,.7)
				clear_lane()
				if i<2:lane=sign_(g,BLOWS[i+1])
			# Back up, over to where the next sign already lies.
			if i<2:
				var u=smoothstep(HIT+.14,EACH,s)
				pose(1.,1.-u,lerpf(side,BLOWS[i+1],u),t)
			return false
		var s=t-EACH*3.
		pose(1.,1.,BLOWS[2],0.)
		for i in N:joints[i].rotation.z=.12*exp(-s*3.)*sin(s*26.+i)
		if s<=dt:
			var q=k.p(12.6,0)
			k.hear(g,"gore_tear",q,2.,.5)
			for j in 16:g.particle(g.surface(q,.6),g.world(Vector2.from_angle(randf()*TAU)*randf_range(1.,5.),randf_range(2.,6.)),.12,"b8c44a",1.2,true)
			if g.op.enabled:g.op.threat.noise(k.at,"arm",30.,3.,3.)
		return s>1.
	func clear_lane():
		if is_instance_valid(lane):lane.visible=false
	func rest(g):
		knot.visible=false
		pose(1.,1.,BLOWS[2])
		k.block(g,0,0,1.4,1.4)
		k.block(g,6.8,0,4.6,.5,0.,true)

# 32 Vesper Hill: the bell of the lower chapel. It calls, then it comes along.
class Bell:
	extends Frame.Piece
	const HIGH=4.5
	const TOLLS=3
	const EACH=1.15
	const END=13.5
	var bell
	var clapper
	var yoke
	var wood
	var swing=0.
	func _init():
		SITES=[[0,10.5,345],[3,-10.5,0],[-7.5,7.5,0]]
		ROOM=[[0,0,2.7,2.3]]
		WARN=1.6
		WIDE=6.
		HARM=[[4.,1.8],[8.,0]]
		FILM=[.3,1.45,3.95,4.7]
	func build():
		wood=k.model(func(g):
			for x in [-1,1]:
				for z in [-1,1]:
					g.solid(Vector3(x*2.2,.18,z*1.95),Vector3(.8,.36,.8),STONE,.85,Vector3.ZERO,6)
					g.rod(Vector3(x*2.2,.3,z*1.95),Vector3(x*1.75,4.9,z*1.5),.17,"66523f",.9,7)
				g.rod(Vector3(x*1.75,4.75,-1.8),Vector3(x*1.75,4.75,1.8),.18,"75604a",1.,7)
				g.rod(Vector3(x*2.1,1.4,-1.8),Vector3(x*1.85,3.8,1.5),.09,"75604a",1.,6)
			for z in [-1,1]:
				g.rod(Vector3(-1.8,4.55,z*1.55),Vector3(1.8,4.55,z*1.55),.12,"75604a",1.,6)
				# The roof went long ago, some of its ribs are left.
				for i in [0,2,3,6]:g.rod(Vector3(-2.1+i*.7,4.9,z*1.7),Vector3(-2.1+i*.7,5.98,0),.06,"75604a",.7,5)
				for i in [0,1]:g.box(Vector3(-2.1+i*.5,5.42,z*.95),Vector3(.46,.08,1.5),["8d5a42","7d4e3a"][i%2],Vector3(z*.6,0,0))
			g.rod(Vector3(-2.5,5.98,0),Vector3(2.5,5.98,0),.12,"66523f",1.,6),Vector3.ZERO,Geo.Paint.TIMBER)
		for x in [-1,1]:
			for z in [-1,1]:k.wall(x*2.1,z*1.85,.34,.34)
		yoke=Node3D.new()
		k.root.add_child(yoke)
		yoke.position=Vector3(0,HIGH,0)
		yoke.scale=Vector3.ONE*1.3
		bell=k.model(func(g):
			var rows=[[0.,.26],[.12,.52],[.5,.66],[1.1,.78],[1.5,1.],[1.72,1.18]]
			for i in rows.size()-1:
				var h=rows[i+1][0]-rows[i][0]
				g.solid(Vector3(0,-.3-rows[i][0]-h*.5,0),Vector3(rows[i+1][1]*2.,h,rows[i+1][1]*2.),["d8a83e","efc25a"][i%2],rows[i][1]/rows[i+1][1],Vector3.ZERO,18)
			P.ring(g,Vector3(0,-2.02,0),1.14,.09,"ffe08a",20)
			P.ring(g,Vector3(0,-1.05,0),.76,.05,"ecc56a",18)
			g.solid(Vector3(0,-2.0,0),Vector3(2.1,.04,2.1),"1d1b1a",1.,Vector3.ZERO,16)
			g.box(Vector3(0,-.12,0),Vector3(1.,.32,.4),"66523f")
			for i in 5:P.scab(g,Vector3(sin(i-2.)*.8,-1.3-.1*i,cos(i-2.)*.8),.5,.2,"5f8a72",i,i-2.),Vector3.ZERO,Geo.Paint.RIG,yoke)
		clapper=k.model(func(g):
			g.rod(Vector3(0,-1.4,0),Vector3(0,-2.3,0),.07,IRON,1.,6)
			g.solid(Vector3(0,-2.35,0),Vector3(.4,.4,.4),IRON,.8,Vector3.ZERO,9),Vector3.ZERO,Geo.Paint.MACHINE,yoke)
		k.trigger(2.9,2.55,.4,.4,func(g):
			g.solid(Vector3(0,.1,0),Vector3(.9,.2,.9),"4a4644",.9,Vector3.ZERO,7)
			g.box(Vector3(0,.7,0),Vector3(.4,1.1,.4),"9c3b2a")
			P.hazard(g,Vector3(0,.5,.21),.38,.34,3)
			g.rod(Vector3(-.4,1.,0),Vector3(.4,1.,0),.07,IRON,1.,6)
			for i in 4:P.ring(g,Vector3(0,.85+.07*i,0),.27,.045,"c4ad7a",12)
			g.rod(Vector3(0,1.1,0),Vector3(-1.1,4.6,-1.),.045,"c4ad7a",1.,5),1.6)
	func ring(g,force):
		# No sample of a great bell exists: three plates in one chord.
		k.hear(g,"far_metal",k.at,6.*force,.42)
		k.hear(g,"fall_metal",k.at,4.*force,.34)
		k.hear(g,"far_buoy",k.at,6.*force,.6)
	func sway(a):
		yoke.rotation.z=a
		clapper.rotation.z=a*.7
	func idle(g,dt):
		swing+=dt
		sway(.05*sin(swing*1.5))
	func struck(g):
		sway(.16)
		k.hear(g,"far_metal",k.at,-6.,.6)
	func warn(g,t,dt):
		var u=t/WARN
		if t<=dt:
			k.hear(g,"sign_creak",k.at,2.,.5)
			k.cracks(g,k.at,6.4,"e0b45a")
		sway(sin(t*PI*2./1.15)*.62*u)
		if on(t,dt,.8):k.hear(g,"sign_creak",k.at,3.,.42)
		if randf()<dt*16.:k.crumbs(g,k.spot(Vector3(randf_range(-2.,2.),4.9,randf_range(-.8,.8))),1)
		k.tremble(g,k.at,.3*u)
	func begin(_g):pass
	func roll(u):
		# Down on its rim, over, and away.
		var x=END*(1.-pow(1.-u,1.7))
		yoke.position=Vector3(x,1.24+.4*absf(sin(u*7.))*(1.-u),.8*sin(u*2.2))
		yoke.rotation=Vector3(PI*.5-.1,u*1.1,0)
		bell.position=Vector3(0,1.1,0)
		bell.rotation.y=-x/1.
	func run(g,t,dt):
		const FALL=EACH*TOLLS+.34
		if t<EACH*TOLLS:
			var i=int(t/EACH)
			var s=t-i*EACH
			var way=1. if i%2 else -1.
			sway(way*.95*cos(s*PI/EACH))
			if s<=dt:
				ring(g,1.)
				k.thump(g,k.at,.85)
				g.pyro.glint(k.spot(Vector3(0,3.4,0)),"ffe2a0",12.,4.,.4)
				k.sparks(g,k.spot(Vector3(way*-1.4,3.,0)),10)
				for j in 3:g.pyro.emit(g.pyro.WAVE,k.spot(Vector3(0,.16+.02*j,0)),Vector3.ZERO,19.-3.*j,.8,0.,.8,.11*j)
				k.dust(g,k.at,18,1.3,9.,Color("a89878"),.4)
				k.smash(g,k.at,4.,44)
			# The ring of sound runs outwards and takes the legs from under them.
			var r=1.5+9.*minf(1.,s*2.2)
			if s<.5:k.round_(g,k.at,r,115,11,14.,"toll%d"%i)
			for z in g.enemies:
				if z.kind!=7 and g.flat(z).distance_to(k.at)<r and s<.5:z.stagger=maxf(z.stagger,1.1)
			if i==TOLLS-1 and randf()<dt*24.:k.crumbs(g,k.spot(Vector3(randf_range(-1.8,1.8),4.8,0)),2)
			if on(t,dt,EACH*TOLLS-.4):
				k.hear(g,"far_branch",k.at,3.,.7)
				k.arrows(g,k.p(1.6,0),k.p(END,0),1.2,"e0b45a")
			return false
		if t<FALL:
			var u=(t-EACH*TOLLS)/.34
			yoke.position.y=HIGH-2.3*u*u
			sway(.95*(1.-u))
			return false
		if on(t,dt,FALL):
			ring(g,1.)
			k.hear(g,"wreck",k.at,2.,.7)
			k.thump(g,k.at,1.2)
			k.dust(g,k.at,18,1.6,6.)
			k.round_(g,k.at,3.2,420,30,10.,"drop")
			g.arena.terrain.impact(k.at,.8)
			clapper.visible=false
			tilt(1.)
			k.sparks(g,k.spot(Vector3(0,.4,0)),20)
		var u=clampf((t-FALL)/2.2,0.,1.)
		var was=yoke.position.x
		roll(u)
		if u<.92:
			var x=yoke.position.x
			k.strip(g,k.p(maxf(1.,was),yoke.position.z),k.p(x+1.3,yoke.position.z),1.55,420,28,13.,"roll",(k.way(1,0)+k.way(0,1)*(.5 if randf()<.5 else -.5)).normalized())
			if fposmod(t,.16)<=dt:k.smash(g,k.p(x+.8,0),1.5,100)
			if randf()<dt*20.:g.air.puff(k.spot(Vector3(x-.6,.3,randf_range(-1,1))),g.world(k.way(-.4,randf_range(-1,1))*1.8,.6),g.air.DUST,.5,2.2,2.6,Color("a08c70"),.42,1.6,-.05)
			if fposmod(t-FALL,.5)<=dt:
				k.hear(g,"far_metal",k.p(x,0),3.,.5+.1*u)
				k.thump(g,k.p(x,0),.35)
		return u>=1.
	# The frame loses a leg and leans.
	func tilt(u):wood.rotation=Vector3(.05,0,.16)*u
	func rest(g):
		clapper.visible=false
		tilt(1.)
		roll(1.)
		for x in [-1,1]:k.block(g,x*2.1,0,.34,2.)
		k.block(g,END+.2,.65,1.5,1.4)

# 23 Drone Works: a rack of finished machines with the charges already on.
class Swarm:
	extends Frame.Piece
	const N=14
	var rack
	var birds=[]
	var aims=[]
	var signs=[]
	func _init():
		SITES=[[-6,-10.5,0],[7.5,-10.5,15],[4.5,7.5,0]]
		STILL=true
		ROOM=[[0,0,2.6,1.4]]
		WARN=1.5
		WIDE=8.
		HARM=[[0,3.6],[4.,3.]]
		FILM=[.8,1.7,2.3,3.4]
	func seat(i):return Vector3((i%5)*.9-1.8,.75+.72*(i/5),-.1*(i/5)+.12)
	func build():
		rack=k.model(func(g):
			for x in [-2.3,2.3]:
				for z in [-.6,.6]:g.rod(Vector3(x,0,z),Vector3(x,2.9,z),.06,"5f6a6c",1.,6)
			for y in 3:
				g.box(Vector3(0,.55+y*.72,0),Vector3(4.7,.07,1.3),"77818a")
				g.box(Vector3(0,.62+y*.72,.66),Vector3(4.7,.1,.04),"d9a13f")
			g.box(Vector3(0,2.95,0),Vector3(4.9,.08,1.5),"77818a",Vector3(.05,0,0))
			for s in [-1,1]:g.rod(Vector3(-2.3*s,.3,-.6),Vector3(2.3*s,2.8,-.6),.03,"5f6a6c",1.,4),Vector3.ZERO,Geo.Paint.RIG)
		k.wall(0,0,2.35,.75)
		var first
		for i in N:
			var n
			if not first:
				first=k.model(func(g):
					g.solid(Vector3.ZERO,Vector3(.46,.2,.34),"3b3f41",.7,Vector3.ZERO,7)
					g.solid(Vector3(0,-.16,0),Vector3(.2,.2,.34),"9c3b2a",.8,Vector3.ZERO,7)
					for a in 4:
						var d=Vector3(cos(a*PI*.5+PI*.25),0,sin(a*PI*.5+PI*.25))
						g.rod(Vector3.ZERO,d*.5+Vector3(0,.06,0),.035,"3b3f41",1.,4)
						g.solid(d*.5+Vector3(0,.12,0),Vector3(.5,.02,.5),"9aa3a0",1.,Vector3.ZERO,9))
				k.glow(func(g):g.solid(Vector3(0,.02,.2),Vector3(.13,.1,.08),"ff4a2a",.8,Vector3.ZERO,6),Vector3.ZERO,first)
				n=first
			else:
				n=first.duplicate()
				k.root.add_child(n)
			n.position=seat(i)
			birds.append(n)
		k.trigger(2.95,.9,.4,.4,func(g):
			Frame.box(g,.4,.38)
			g.rod(Vector3(.1,1.2,-.1),Vector3(.1,2.1,-.1),.03,IRON,1.,5)
			P.ring(g,Vector3(.1,2.1,-.1),.2,.025,IRON,10,Vector3(0,0,1)),1.95)
	func idle(g,dt):
		if randf()<dt*1.:k.sparks(g,k.spot(Vector3(2.6,1.3,.8)),2,null,"bfeaff")
	func orbit(i,t):
		# They climb out of the rack and wheel over it.
		var a=t*2.6+i*TAU/N
		var u=smoothstep(0.,1.,(t-.05*i)/.9)
		var ring_=Vector3(cos(a)*(4.4+.6*(i%3)),5.4+.7*(i%3)+.2*sin(t*5.+i),sin(a)*(3.2+.5*(i%3)))
		return seat(i).lerp(ring_,u)
	func warn(g,t,dt):
		if t<=dt:
			k.hear(g,"servo",k.at,1.,1.7)
			k.hear(g,"alarm",k.at,-6.,1.6)
		if fposmod(t,.4)<=dt:k.hear(g,"servo",k.at,-2.+t,1.5+t*.4)
		for i in N:birds[i].position=seat(i)+Vector3(0,.09*(.5+.5*sin(t*30.+i*2.))*t/WARN,0)
		if randf()<dt*18.:g.air.puff(k.spot(Vector3(randf_range(-2.,2.),.2,.9)),g.world(k.way(randf_range(-1,1),1)*2.6,.2),g.air.DUST,.4,1.8,1.6,Color("a39c90"),.4,1.4,0.)
	func begin(g):k.hear(g,"jet",k.at,-4.,1.8)
	func target(g,i):
		var a=i*2.39996
		var q=k.at+Vector2.from_angle(a)*(3.4+(i*5%7))
		if i%3!=2:
			var best=INF
			for z in g.enemies:
				var p=g.flat(z)
				if z.health<=0 or p.distance_to(k.at)>13. or aims.any(func(v):return v is Vector2 and v.distance_to(p)<1.6):continue
				var d=p.distance_to(q)
				if d<best:
					best=d
					q=p
		return q
	func run(g,t,dt):
		const FIRST=1.15
		const DIVE=.62
		var all=true
		for i in N:
			var s=t-FIRST-.15*i
			if i>=aims.size() and s>=0.:
				var q=target(g,i)
				aims.append(q)
				signs.append([k.cracks(g,q,2.),birds[i].position])
				k.hear(g,"jet",q,-9.,2.2)
			if s<0.:
				all=false
				birds[i].position=orbit(i,t)
				birds[i].rotation=Vector3(.2*sin(t*3.+i),-t*2.6-i*TAU/N,.25)
				continue
			if not birds[i].visible:continue
			all=false
			var u=s/DIVE
			var to=k.own(aims[i])
			var from=signs[i][1]
			birds[i].position=from.lerp(Vector3(to.x,.4,to.y),u*u)
			birds[i].rotation=Vector3(.9*u,birds[i].rotation.y,0)
			k.crack(signs[i][0],u)
			g.gun_fx.ribbon(1,k.spot(birds[i].position),k.spot(birds[i].position)+Vector3(0,.7*u,0),.1,"ff6a3a",.14,1.)
			if u>=1.:
				birds[i].visible=false
				signs[i][0].visible=false
				k.boom(g,aims[i],.55,2.3,190,15,"dive%d"%i)
				for j in 8:g.particle(g.surface(aims[i],.5),g.world(Vector2.from_angle(randf()*TAU)*randf_range(2.,6.),randf_range(1.,5.)),.07,"9aa3a0" if j%2 else "ffb04a",1.2,true)
		if t<2.6 and fposmod(t,.3)<=dt:k.hear(g,"servo",k.at,-4.,2.)
		return all
	func rest(_g):
		for n in birds:n.visible=false

# 30 Red Mesa: the last well that still has pressure. First it rains oil, then
# it burns, and the torch stays.
class Gusher:
	extends Frame.Piece
	const LIGHT_=2.5
	var beam_
	var column
	var haze
	var torch
	var heart
	var pool
	var nod=0.
	var loose=false
	func _init():
		SITES=[[12,-6,0],[4.5,-9,0],[18,-1.5,0]]
		ROOM=[[-1.6,0,3.8,1.5]]
		WARN=1.7
		WIDE=8.
		HARM=[[1.6,2.],[3.6,-1.]]
		FILM=[.6,1.8,2.75,3.6]
	func build():
		k.model(func(g):
			g.box(Vector3(-2.2,.2,0),Vector3(5.6,.4,1.9),STONE)
			for s in [-1,1]:
				g.rod(Vector3(-3.,.4,s*.75),Vector3(-2.1,3.4,s*.14),.12,"a5652f",1.,7)
				g.rod(Vector3(-1.2,.4,s*.75),Vector3(-2.1,3.4,s*.14),.12,"a5652f",1.,7)
			g.box(Vector3(-4.2,.9,0),Vector3(1.2,1.,1.2),"6f5a3c")
			g.rod(Vector3(-4.2,1.3,.7),Vector3(-4.2,1.3,.86),.62,"8d4a36",1.,14)
			g.solid(Vector3(0,.35,0),Vector3(1.,.7,1.),"6b6257",.8,Vector3.ZERO,10)
			g.rod(Vector3(0,.6,0),Vector3(0,1.3,0),.2,IRON,1.,9)
			for i in 14:g.solid(Vector3(cos(i*2.4)*.34*sqrt(i),.03,sin(i*2.4)*.3*sqrt(i)),Vector3(.9,.03,.7),"1f1a1b",.9,Vector3(0,i,0),8),Vector3.ZERO,Geo.Paint.RIG)
		k.wall(-2.4,0,2.6,.95)
		k.wall(0,0,.5,.5)
		beam_=Node3D.new()
		k.root.add_child(beam_)
		beam_.position=Vector3(-2.1,3.45,0)
		k.model(func(g):
			g.box(Vector3(0,.1,0),Vector3(4.2,.34,.3),"a5652f")
			g.solid(Vector3(2.2,-.05,0),Vector3(.8,1.7,.34),"a5652f",.7,Vector3(0,0,-.1),6)
			g.box(Vector3(-2.,-.1,0),Vector3(.8,.9,.7),"6f5a3c")
			g.rod(Vector3(2.2,-.8,0),Vector3(2.15,-2.3,0),.035,IRON,1.,4),Vector3.ZERO,Geo.Paint.RIG,beam_)
		column=k.jet(.32,1.5,11.,["4a3c33","1b1516","0b090b",1.9,.1,.3,.34],Vector3(0,1.,0))
		haze=k.jet(.6,3.6,9.,["3d322c","1d1718","0d0a0c",1.3,.1,.3,.56],Vector3(0,1.2,0))
		heart=k.jet(.3,1.5,9.,["fff6cf","ffab3a","d8420c",2.1,.3,.4,.34],Vector3(0,1.,0))
		torch=k.jet(.5,2.8,12.,["ffd98a","ff6a16","3a100a",1.5,.4,.7,.42],Vector3(0,1.,0))
		for j in [heart,torch]:j.material_override.set_shader_parameter("sway",.35)
		pool=k.model(func(g):
			for i in 34:
				var r=.62*sqrt(i)
				g.solid(Vector3(cos(i*2.4)*r,.024+.001*i,sin(i*2.4)*r*.86),Vector3(1.9,.03,1.4),["19151a","211b1f","120f13"][i%3],.92,Vector3(0,i*1.1,0),9))
		pool.visible=false
		k.trigger(.95,1.1,.42,.4,func(g):
			g.rod(Vector3(-.7,.95,-.8),Vector3(0,.95,0),.13,"9c3b2a",1.,9)
			g.rod(Vector3(0,.0,0),Vector3(0,1.,0),.18,"9c3b2a",1.,9)
			P.ring(g,Vector3(0,1.2,0),.36,.05,"d9a13f",14)
			for i in 4:g.rod(Vector3(0,1.2,0),Vector3(cos(i*PI*.5)*.36,1.2,sin(i*PI*.5)*.36),.035,"d9a13f",1.,4)
			P.hazard(g,Vector3(0,.45,.19),.4,.34,3)
			g.solid(Vector3(0,.1,0),Vector3(.9,.2,.8),"4a4644",1.,Vector3.ZERO,8),1.85)
	func idle(g,dt):
		nod+=dt*1.1
		beam_.rotation.z=.2*sin(nod)
		if randf()<dt*3.:g.particle(k.spot(Vector3(.4,1.1,.5)),g.world(k.way(1,1)*1.,.8),.05,"241d1f",.8,true)
	func struck(g):drops(g,14,2.)
	func drops(g,n,h):
		for i in n:g.particle(k.spot(Vector3(0,1.2,0)),g.world(Vector2.from_angle(randf()*TAU)*randf_range(.4,2.6),randf_range(1.,h)),randf_range(.06,.14),"241d1f" if i%3 else "4a3c33",1.4,true)
	func warn(g,t,dt):
		var u=t/WARN
		if t<=dt:
			k.hear(g,"gurgle",k.at,4.,.5)
			k.hear(g,"far_groan0" if g.sound.samples.has("far_groan0") else "far_hull",k.at,2.,.6)
			k.cracks(g,k.at,4.6)
		if on(t,dt,.9):k.hear(g,"re_steam",k.at,-2.,.6)
		nod+=dt*lerpf(1.,9.,u)
		beam_.rotation.z=.22*sin(nod)
		k.tremble(g,k.at,.2+.8*u)
		if randf()<dt*30.*u:drops(g,3,2.+7.*u)
		if randf()<dt*12.:k.steam(g,k.spot(Vector3(0,1.3,0)),Vector3(randf_range(-1,1),2.6,randf_range(-1,1)),.8,1.2,.4,Color("6f6257"))
	func begin(g):
		k.hear(g,"boom",k.at,0.,.6)
		k.hear(g,"jet",k.at,2.,.4)
		k.thump(g,k.at,.8)
	func over(u):
		beam_.position=Vector3(-2.1-1.2*u,3.45-2.75*u*u,1.5*u)
		beam_.rotation=Vector3(.5*u,.5*u,-.34*u)
	func run(g,t,dt):
		over(minf(1.,t/.8))
		if on(t,dt,.8):
			k.thump(g,k.p(-3.,1.5),.5)
			k.hear(g,"fall_metal",k.p(-3.,1.5),1.,.6)
		if t<LIGHT_+.4:
			k.grow(g,column,minf(1.,t*2.2),1.-smoothstep(LIGHT_,LIGHT_+.35,t),true)
			k.grow(g,haze,minf(1.,t*1.8),.8-.8*smoothstep(LIGHT_,LIGHT_+.35,t),true)
		pool.visible=true
		var wet=minf(1.,.2+t/2.2)
		pool.scale=Vector3(wet,1.,wet)
		if t<LIGHT_:
			for i in 2 if g.reduced else 5:
				var d=Vector2.from_angle(randf()*TAU)
				g.particle(k.spot(Vector3(0,randf_range(6.,11.),0)),g.world(d*randf_range(.6,3.),randf_range(-1.,1.6)),randf_range(.08,.18),"1f1a1b" if i%4 else "57483d",1.7,true)
			if fposmod(t,.5)<=dt:k.hear(g,"gurgle",k.at,3.,.7)
			k.round_(g,k.at,2.6,60,9,8.,"oil%d"%int(t/.8))
			k.tremble(g,k.at,.8)
			if t>LIGHT_-.7:k.sparks(g,k.spot(Vector3(-4.2,1.4,.7)),4)
		if on(t,dt,LIGHT_):
			k.boom(g,k.at,1.5,6.2,480,34,"light")
			k.pillar(g,k.at,18,1.5)
			g.pyro.glint(k.spot(Vector3(0,5.,0)),"ffc06a",30.,11.,.9)
			k.hear(g,"far_boom",k.at,4.,.8)
			for i in 6:
				var d=Vector2.from_angle(i*1.05)
				g.fx_field.kindle(g,k.at+d*randf_range(1.8,3.),1.2,14.)
		if t>LIGHT_:burn(g,dt,smoothstep(LIGHT_,LIGHT_+.5,t))
		return t>LIGHT_+1.6
	func burn(g,dt,u):
		var s=.62+.38*u
		k.grow(g,torch,1.,u)
		k.grow(g,heart,1.,u)
		for j in [torch,heart]:j.scale=Vector3(s,s*(1.+.05*sin(g.run_time*9.)),s)
		if randf()<dt*7.:g.air.puff(k.spot(Vector3(randf_range(-.8,.8),10.5,0)),Vector3(randf_range(-.4,.8),2.8,0),g.air.SMOKE,1.6,5.4,5.,Color("231e1d"),.6,.6,.25,1.,.5)
		if randf()<dt*20.:g.particle(k.spot(Vector3(randf_range(-.6,.6),randf_range(2.,7.),0)),Vector3(randf_range(-1.6,1.6),randf_range(1.,4.),randf_range(-1.,1.)),.05,"ffb04a",1.5,false)
	# The torch stands as long as the region is played. It lights, it does not hunt.
	func after(g,dt):
		burn(g,dt,1.)
		if g.pyro.warm_time<=.1:
			g.pyro.glow.position=k.spot(Vector3(0,3.,0))
			g.pyro.warm_time=.4
		k.round_(g,k.at,1.3,24,8,4.,"torch%d"%int(g.run_time*2.),"FIRE")
	func rest(g):
		over(1.)
		column.visible=false
		haze.visible=false
		pool.visible=true
		pool.scale=Vector3.ONE
		burn(g,0.,1.)
		k.block(g,-2.2,.3,2.6,1.1)
		k.block(g,0,0,.7,.7)

# 24 Weapons Depot: seven heavy bombs stand on their tails, far too close to
# each other. The first one tips. All the rest is one long second to run.
class Dominoes:
	extends Frame.Piece
	const N=7
	const GAP=1.72
	const HIT=.17
	var bombs=[]
	var stubs=[]
	var marks=[]
	func _init():
		SITES=[[-4.5,9,0],[18,4.5,15],[-12,9,345]]
		STILL=true
		ROOM=[[-.4,0,5.9,.8],[-7.,0,.6,.7]]
		WARN=1.9
		WIDE=6.
		HARM=[[-2.4,2.2],[3.4,-2.3]]
		FILM=[.12,.5,.95,1.9]
	func seat(i):return -5.1+i*GAP
	func build():
		k.model(func(g):
			for i in N:
				g.box(Vector3(seat(i),.1,0),Vector3(1.15,.2,1.15),["7a6a4c","6b5d44"][i%2])
				for s in [-1,1]:g.box(Vector3(seat(i),.24,s*.4),Vector3(1.1,.1,.16),"5a4e3a"))
		for i in N:
			var n=k.model(func(g):
				var c=["5f6a46","586340","666f4c"][i%3]
				g.solid(Vector3(0,1.75,0),Vector3(.94,2.,.94),c,1.,Vector3.ZERO,14)
				g.solid(Vector3(0,3.1,0),Vector3(.94,.72,.94),c,.62,Vector3.ZERO,14)
				g.solid(Vector3(0,3.6,0),Vector3(.58,.32,.58),c,.34,Vector3.ZERO,14)
				g.solid(Vector3(0,3.82,0),Vector3(.2,.2,.2),"b0a27a",.7,Vector3.ZERO,8)
				g.solid(Vector3(0,.55,0),Vector3(.5,.5,.5),c,1.85,Vector3.ZERO,14)
				for y in [2.62,2.8]:g.solid(Vector3(0,y,0),Vector3(.97,.09,.97),"d9a13f",1.,Vector3.ZERO,14)
				for j in 4:g.box(Vector3(cos(j*PI*.5+.78)*.34,.42,sin(j*PI*.5+.78)*.34),Vector3(.62,.72,.06),"4a5238",Vector3(0,-j*PI*.5-.78,0))
				for x in [-.2,.2]:g.box(Vector3(x,1.9,.47),Vector3(.09,.2,.09),IRON)
				for j in 4:P.scab(g,Vector3(sin(j*1.3-1.6)*.47,1.+.45*j,cos(j*1.3-1.6)*.47),.6,.2,RUST,i+j,j*1.3-1.6),Vector3(seat(i),.2,0),Geo.Paint.RIG)
			n.rotation.y=.12*sin(i*3.)
			bombs.append(n)
			var s=k.model(func(g):
				for j in 9:
					var a=j*2.4+i
					g.box(Vector3(cos(a)*.7*sqrt(j*.3),.12+.05*(j%3),sin(a)*.7*sqrt(j*.3)),Vector3(.7,.06,.3),["2b2626","3b3430","4a4238"][j%3],Vector3(.5*sin(a),a,.4*cos(a)))
				for j in 3:g.box(Vector3(cos(j*2.+i)*.3,.42,sin(j*2.+i)*.3),Vector3(.6,.7,.06),"33352a",Vector3(.4,j*2.+i,.3)),Vector3(seat(i)+.4*sin(i*2.),0,.5*cos(i*3.)),Geo.Paint.SCORCHED)
			s.visible=false
			stubs.append(s)
		k.wall(-.1,0,5.6,.55)
		k.trigger(-7.,0,.4,.42,func(g):
			# A jack with a bar, wedged against the first of them.
			Frame.box(g,.4,.4)
			g.rod(Vector3(.2,1.1,0),Vector3(1.35,1.9,0),.09,"b85a3a",1.,7)
			g.box(Vector3(1.4,1.95,0),Vector3(.12,.5,.5),IRON),2.1)
	func struck(_g):bombs[0].rotation.z=-.05
	func warn(g,t,dt):
		if marks.is_empty():
			for i in [0,2,4,6]:marks.append(k.cracks(g,k.p(seat(i),0),3.5))
			k.hear(g,"far_metal",k.at,3.,.7)
		var u=t/WARN
		for i in 4:k.crack(marks[i],clampf(u*1.4-.12*i,0.,1.))
		pose(t)
		for i in N:
			var s=.22+HIT*i+.34
			if on(t,dt,s):
				var q=k.p(seat(i)+1.,0)
				k.hear(g,"metal",q,2.,.55+.05*i)
				k.sparks(g,k.spot(Vector3(seat(i)+.9,2.5,0)),7)
				k.thump(g,q,.16)
		if on(t,dt,1.62):
			k.hear(g,"wreck",k.p(seat(6)+2.,0),1.,.8)
			k.dust(g,k.p(seat(6)+3.,0),7,1.4)
	# Each leans on the next one, the last lies flat.
	func pose(t):
		for i in N:
			var last=i==N-1
			var most=1.52 if last else 1.03
			var u=clampf((t-.22-HIT*i)/(.5 if last else .36),0.,1.)
			bombs[i].rotation=Vector3(0,0,-most*u*u)
			bombs[i].position=Vector3(seat(i),.2+(.27*u if last else 0.),0)
	func run(g,t,dt):
		# It goes back the way it came.
		for j in N:
			var i=N-1-j
			if not on(t,dt,.03+.15*j):continue
			var q=k.p(seat(i)+.9,0)
			bombs[i].visible=false
			stubs[i].visible=true
			k.boom(g,q,1.35 if j==0 else .92+.04*(i%3),3.9,330,17,"bomb%d"%i)
			for z in 5:g.pyro.emit(g.pyro.TONGUE,k.spot(Vector3(seat(i)+.9,.4+z*.8,0)),Vector3(0,3.+z,0),1.9-.16*z,.5+.08*z,1.,.95,.03*z)
		if on(t,dt,.03+.15*(N-1)):
			k.pillar(g,k.at,14,1.2)
			for i in [1,3,5]:g.fx_field.kindle(g,k.p(seat(i),.3),.9,16.)
		if t<1.2:k.tremble(g,k.at,1.)
		return t>2.2
	func rest(g):
		for n in bombs:n.visible=false
		for n in stubs:n.visible=true
		for i in [1,3,5]:k.block(g,stubs[i].position.x,stubs[i].position.z,.8,.6,0.,true)

# 26 Quarantine Zone: four burners on a turntable once cleaned what came through
# the gate. Without its brake it turns faster and faster until it flies off.
class Carousel:
	extends Frame.Piece
	const REACH=6.2
	const LAST=4.6
	const LAND=Vector3(8.6,.7,-1.6)
	var rotor
	var fires=[]
	var cores=[]
	var pilots
	var mark
	var angle=0.
	var turns=0
	var ring_
	var stem
	func _init():
		SITES=[[-22.5,18,0],[-9,7.5,150],[-16.5,22.5,315]]
		ROOM=[[0,0,1.6,1.6],[-2.7,1.5,.6,.6]]
		WARN=1.9
		WIDE=5.
		HARM=[[-1.5,3.6],[4.6,1.]]
		FILM=[.7,2.1,3.7,4.8]
	func build():
		k.model(func(g):
			g.solid(Vector3(0,.16,0),Vector3(3.2,.32,3.2),STONE,.95,Vector3.ZERO,12)
			g.solid(Vector3(0,.4,0),Vector3(1.5,.24,1.5),IRON,.9,Vector3.ZERO,12)
			for i in 6:g.box(Vector3(cos(i*TAU/6.)*1.35,.36,sin(i*TAU/6.)*1.35),Vector3(.3,.12,.3),"d9a13f",Vector3(0,-i*TAU/6.,0))
			P.tube(g,[Vector3(0,.35,.4),Vector3(-.9,.36,1.1),Vector3(-1.8,.2,1.4),Vector3(-2.7,.3,1.5)],.1,"8a3f30",7)
			for s in [0,1]:g.rod(Vector3(-2.7-.62*s,0,.6-.1*s),Vector3(-2.7-.62*s,1.25,.6-.1*s),.27,["9fa7a4","b0793a"][s],.94,10),Vector3.ZERO,Geo.Paint.RIG)
		stem=k.model(func(g):
			g.rod(Vector3(0,.4,0),Vector3(0,1.3,0),.26,"6b706d",1.,12)
			g.rod(Vector3(0,1.3,0),Vector3(.12,1.62,.1),.1,IRON,.6,7),Vector3.ZERO,Geo.Paint.RIG)
		rotor=Node3D.new()
		k.root.add_child(rotor)
		rotor.position=Vector3(0,1.25,0)
		k.model(func(g):
			g.solid(Vector3(0,0,0),Vector3(1.,.7,1.),"9c3b2a",.9,Vector3.ZERO,12)
			g.solid(Vector3(0,.46,0),Vector3(.7,.3,.7),"b85a3a",.6,Vector3.ZERO,12)
			for i in 4:
				var a=i*PI*.5
				var d=Vector3(cos(a),0,sin(a))
				var e=d.cross(Vector3.UP)
				g.rod(d*.4,d*1.75,.12,"8d9490",1.,8)
				g.rod(d*1.7,d*2.05,.17,"4a4644",1.5,10)
				g.rod(d*.9+Vector3(0,.12,0),d*1.6+Vector3(0,.3,0),.04,"d9a13f",1.,5)
				g.rod(d*1.4,d.rotated(Vector3.UP,-PI*.25)*1.1+e*0.,.05,IRON,1.,5)
				P.bolts(g,d*1.72,.2,6,"b9b9b0",.05,d),Vector3.ZERO,Geo.Paint.RIG,rotor)
		pilots=k.glow(func(g):
			for i in 4:g.solid(Vector3(cos(i*PI*.5),0,sin(i*PI*.5))*2.16,Vector3(.2,.2,.2),"8fd0ff",.4,Vector3.ZERO,7),Vector3.ZERO,rotor)
		for i in 4:
			var outer=k.jet(.24,1.5,5.,["ffd98a","ff6a16","4a120a",1.7,.5,.5,.4],Vector3(cos(i*PI*.5),0,sin(i*PI*.5))*2.05,rotor)
			outer.basis=Basis(Quaternion(Vector3.UP,Vector3(cos(i*PI*.5),0,sin(i*PI*.5))))
			fires.append(outer)
			var inner=k.jet(.15,.7,3.9,["fff8d8","ffd070","ff7a1e",2.2,.5,.5,.3],outer.position,rotor)
			inner.basis=outer.basis
			cores.append(inner)
		ring_=k.model(func(g):
			for i in 46:
				var a=i*TAU/46.
				var r=REACH*(.72+.26*absf(sin(i*2.7)))
				g.solid(Vector3(cos(a)*r,.022+.0005*i,sin(a)*r),Vector3(1.5,.02,1.),[SOOT,"352d2a","241f1f"][i%3],.75,Vector3(0,-a+PI*.5+.3*sin(i*2.),0),7))
		ring_.visible=false
		k.wall(0,0,1.15,1.15,true)
		k.trigger(-2.7,1.5,.42,.4)
	func idle(g,dt):
		rotor.rotation.y=.05*sin(g.run_time*.9)
		if randf()<dt*1.2:k.hear(g,"rattle",k.at,-22.,1.3)
	func struck(g):
		k.sparks(g,k.spot(Vector3(-.3,1.3,.5)),8)
	func turn(speed,dt):
		angle+=speed*dt
		rotor.rotation.y=-angle
	func jets(g,u,fade=1.):
		for i in 4:
			k.grow(g,fires[i],u,fade)
			k.grow(g,cores[i],u,fade)
	func warn(g,t,dt):
		var u=t/WARN
		if t<=dt:
			mark=k.cracks(g,k.at,REACH)
			k.hear(g,"re_steam",k.at,2.,1.2)
			k.hear(g,"servo",k.at,2.,.7)
		if on(t,dt,.8):k.hear(g,"flame",k.at,0.,1.4)
		k.crack(mark,u)
		turn(3.4*u*u,dt)
		# The burners cough before they catch.
		jets(g,.12+.16*u*float(fposmod(t*5.,1.)<.5+.5*u),.9)
		if randf()<dt*24.*u:k.sparks(g,k.spot(Vector3(0,1.7,0)),2)
	func begin(g):
		k.hear(g,"jet",k.at,3.,1.1)
		k.hear(g,"flame",k.at,4.,.6)
		ring_.visible=true
	func run(g,t,dt):
		if t<LAST:
			var speed=3.4+1.2*t+.35*t*t
			turn(speed,dt)
			jets(g,minf(1.,.3+t*3.),1.-smoothstep(LAST-.3,LAST,t))
			var wob=.06*smoothstep(2.4,LAST,t)
			rotor.rotation.x=wob*sin(t*23.)
			rotor.rotation.z=wob*cos(t*19.)
			if int(angle/PI)>turns:
				turns=int(angle/PI)
				k.hear(g,"flame",k.at,1.,.8+.1*t)
			var a=angle
			k.strike(g,func(q):
				var v=k.own(q)
				if v.length()>REACH or v.length()<1.2:return false
				return absf(fposmod(v.angle()-a+PI*.25,PI*.5)-PI*.25)<.2+speed*dt,
				func(q):return k.at.direction_to(q),190,16,6.,"turn%d"%turns,"FIRE")
			for z in g.enemies:
				if z.health>0 and g.flat(z).distance_to(k.at)<REACH and randf()<dt*3.:z.burning=2.4
			for i in 2 if g.reduced else 4:
				var d=Vector2.from_angle(a+i*PI*.5+randf_range(-.06,.06))
				var far=randf_range(3.2,6.)
				g.pyro.emit(g.pyro.TONGUE,k.spot(Vector3(d.x*far,.9,d.y*far)),g.world((d*2.+d.orthogonal()*2.).rotated(-k.yaw),1.6),1.1+.24*far,.34,1.,.95)
			for i in 1 if g.reduced else 2:
				var d=Vector2.from_angle(a+randi()%4*PI*.5)
				g.particle(k.spot(Vector3(d.x*5.4,1.,d.y*5.4)),g.world((d+d.orthogonal()).rotated(-k.yaw)*randf_range(2.,6.),randf_range(1.,4.)),randf_range(.05,.1),"ffb04a",randf_range(.5,1.),true)
			if randf()<dt*16.:
				var d=Vector2.from_angle(randf()*TAU)*randf_range(4.,6.4)
				g.air.puff(k.spot(Vector3(d.x,1.8,d.y)),Vector3(randf_range(-.6,.6),2.4,0),g.air.SMOKE,1.,3.,3.,Color("2f2a28"),.42,.7,.3,.8,.2)
			if fposmod(t,.4)<=dt:k.smash(g,k.at+Vector2.from_angle(randf()*TAU)*4.2,1.8,40)
			g.pyro.glow.position=g.surface(k.at,2.4)
			g.pyro.warm_time=.4
			k.tremble(g,k.at,.2+.16*t)
			return false
		if on(t,dt,LAST):
			jets(g,0.,0.)
			k.hear(g,"wreck",k.at,3.,1.2)
			k.thump(g,k.at,.5)
			for i in 5:
				var a=i*TAU/5.+.4
				g.fx_field.kindle(g,k.p(cos(a)*4.8,sin(a)*4.8),.7,14.)
		fly((t-LAST)/.75)
		if t<LAST+.75 and fposmod(t,.04)<=dt:g.pyro.flame(rotor.global_position,.8)
		if on(t,dt,LAST+.75):
			k.boom(g,k.p(LAND.x,LAND.z),.95,4.2,300,22,"crash")
			g.fx_field.kindle(g,k.p(LAND.x,LAND.z),1.,18.)
		return t>LAST+1.7
	func fly(u):
		k.toss(rotor,Vector3(0,1.25,0),LAND,1.4,u,Vector3(3.,-14.,2.),Vector3(.9,.6,.5))
		pilots.visible=false
	func rest(g):
		jets(g,0.,0.)
		ring_.visible=true
		fly(1.)
		k.block(g,0,0,1.1,1.1,0.,true)
		k.block(g,LAND.x,LAND.z,1.2,1.,0.,true)

# 31 Salt Strand: a whale has lain here for weeks. Somebody left an air pump in
# it, nobody wants to know why.
class Whale:
	extends Frame.Piece
	const HIDE=["4b5963","55646d","3f4b54"]
	var body
	var belly
	var bones
	var puddle
	var mark
	var bits=[]
	var ends=[]
	func _init():
		SITES=[[-4.5,-9,30],[12,25.5,0],[3,7.5,0]]
		ROOM=[[-.4,0,4.9,1.7],[2.4,2.9,.7,.6]]
		WARN=2.
		WIDE=5.
		HARM=[[-2.,3.2],[3.6,-3.]]
		FILM=[.12,.5,1.05,2.4]
	func hull(g,x0,x1,steps,tint,wide=1.):
		# Rings along the back, from the tail to the snout.
		for i in steps:
			var a=lerpf(x0,x1,float(i)/steps)
			var b=lerpf(x0,x1,float(i+1)/steps)
			g.solid(Vector3((a+b)*.5,girth(a)*.44,0),Vector3(girth(a)*2.*.86,b-a+.02,girth(a)*2.*wide),tint[i%tint.size()],girth(b)/girth(a),Vector3(0,0,-PI*.5),16)
	func girth(x):return .2+1.45*pow(clampf(sin(PI*clampf((x+5.2)/9.8,.02,.985)),0.,1.),.62)*(1. if x>-1. else smoothstep(-6.,-1.,x)*.6+.4)
	func build():
		body=Node3D.new()
		k.root.add_child(body)
		k.model(func(g):
			hull(g,-4.6,4.4,15,HIDE)
			# Flukes, a fin on each side, the line of the mouth and an eye.
			for s in [-1,1]:
				g.solid(Vector3(-5.1,.3,s*.75),Vector3(1.1,.16,1.7),"3f4b54",.45,Vector3(0,s*.5,0),7)
				g.solid(Vector3(1.1,.34,s*1.75),Vector3(.8,.16,1.8),"47545d",.5,Vector3(s*.3,-s*.6,0),7)
				g.rod(Vector3(4.3,.75,s*.45),Vector3(2.2,.72,s*1.4),.05,"262b30",1.,5)
				g.solid(Vector3(2.2,1.05,s*1.42),Vector3(.2,.2,.12),"14161a",.8,Vector3.ZERO,8)
			g.solid(Vector3(-1.6,1.55,0),Vector3(.9,.5,.16),"3f4b54",.3,Vector3(0,0,.3),6)
			for i in 26:
				var x=-3.4+i*.29
				var a=.5+1.*sin(i*2.4)
				g.solid(Vector3(x,girth(x)*(.44+.8*sin(a)),girth(x)*cos(a)*(1. if i%2 else -1.)*.98),Vector3(.24,.1,.24),["b9b7a6","9ba59b"][i%2],.6,Vector3(a*(1. if i%2 else -1.),0,0),6)
			for i in 5:P.scab(g,Vector3(-2.+i*1.1,1.2,1.05),.9,.24,"7a4a4a",i,.1),Vector3.ZERO,Geo.Paint.OUTDOOR,body)
		belly=k.model(func(g):
			for i in 7:
				var z=-1.02+i*.34
				for s in 5:
					var x=.2+s*.72
					g.rod(Vector3(x,.17+.05*absf(z),z*girth(x)*.72),Vector3(x+.74,.17+.05*absf(z),z*girth(x+.74)*.72),.16,["c9c0b4","b7a99e"][i%2],1.,5),Vector3.ZERO,Geo.Paint.OUTDOOR,body)
		k.wall(-.3,0,4.3,1.35)
		bones=k.model(func(g):
			for i in 21:
				var x=-4.8+i*.36
				g.solid(Vector3(x,.42+.1*sin(i*.5),.05*sin(i)),Vector3(.26,.34,.4),"d8ccb0",.8,Vector3(0,0,.1*sin(i*2.)),7)
				if i%2:g.box(Vector3(x,.72,.05*sin(i)),Vector3(.1,.4,.08),"cbbd9d",Vector3(0,0,-.3))
			for i in 8:
				var x=-2.5+i*.52
				for s in [-1,1]:
					if (i==2 and s>0) or (i==5 and s<0):continue
					var h=1.25+.45*sin(PI*(i+1)/9.)
					P.tube(g,[Vector3(x,.45,0),Vector3(x+.1,.75,s*.95),Vector3(x+.16,h,s*1.25),Vector3(x+.2,h+.55,s*.8)],.085,["d8ccb0","c7b998"][i%2],6)
			g.solid(Vector3(3.2,.55,0),Vector3(1.9,.8,1.5),"d8ccb0",.5,Vector3(0,0,-PI*.5),9)
			for s in [-1,1]:g.rod(Vector3(2.6,.3,s*.75),Vector3(4.5,.2,s*.2),.13,"cbbd9d",.6,7)
			for i in 10:g.solid(Vector3(-3.+i*.7,.12,.7*sin(i*2.4)),Vector3(1.3,.24,.9),["7d4648","6a3a40","8f5a56"][i%3],.6,Vector3(.1,i,.1),7),Vector3.ZERO,Geo.Paint.OUTDOOR)
		bones.visible=false
		puddle=k.model(func(g):
			for i in 46:
				var r=6.*sqrt((i+.5)/46.)
				var a=i*2.39996
				g.solid(Vector3(cos(a)*r,.02+.0005*i,sin(a)*r*.86),Vector3(1.7-.14*r,.02,1.1-.08*r),["6b3438","7d4648","8a5a4c"][i%3],.8,Vector3(0,a*1.7,0),8))
		puddle.visible=false
		for i in 14:
			var a=i*2.39996+.4
			var far=k.dice.randf_range(4.,9.)
			var big=k.dice.randf_range(.7,1.5)
			ends.append([cos(a)*far,sin(a)*far*.9,big,k.dice.randf_range(3.4,7.),k.dice.randf()*3.])
			var n=k.model(func(g):
				g.solid(Vector3.ZERO,Vector3(1.,.34,.8)*big,"c98f86",.85,Vector3.ZERO,7)
				g.solid(Vector3(0,.2,0)*big,Vector3(.96,.12,.76)*big,HIDE[i%3],.9,Vector3.ZERO,7)
				g.solid(Vector3(.1,-.2,0)*big,Vector3(.7,.2,.5)*big,"8a4346",1.1,Vector3.ZERO,6),Vector3(0,-3.,0),Geo.Paint.OUTDOOR)
			n.visible=false
			bits.append(n)
		k.trigger(2.4,2.9,.5,.42,func(g):
			Frame.box(g,.5,.4)
			g.rod(Vector3(-.9,.42,-.05),Vector3(.0,.42,-.05),.3,"b85a3a",1.,12)
			g.solid(Vector3(.55,.9,.1),Vector3(.34,.34,.12),"d8d2c0",1.,Vector3(PI*.5,0,0),12)
			P.tube(g,[Vector3(-.4,.8,-.3),Vector3(-.7,.3,-.8),Vector3(-1.1,.3,-1.2),Vector3(-1.3,.9,-1.7)],.07,"26232a",6),2.1)
	func swell(u,w=0.):body.scale=Vector3(1.+.05*u,1.+.62*u+w,1.+.5*u-w)
	func idle(g,dt):
		swell(.03+.03*sin(g.run_time*1.3))
		if randf()<dt*.8:k.steam(g,k.spot(Vector3(randf_range(-3.,3.),1.4,0)),Vector3(.2,.7,0),.7,2.2,.25,Color("b8b070"))
	func struck(g):
		swell(.12)
		k.hear(g,"gurgle",k.at,0.,.7)
	func warn(g,t,dt):
		var u=t/WARN
		if t<=dt:
			mark=k.cracks(g,k.at,6.2,"ffd070")
			k.hear(g,"far_moan",k.at,4.,.5)
			k.hear(g,"re_steam",k.p(2.4,2.9),0.,1.5)
		if on(t,dt,.7) or on(t,dt,1.4):k.hear(g,"gurgle",k.at,5.,.6+.2*t)
		k.crack(mark,u)
		swell(u*u,.05*u*sin(t*(12.+16.*u)))
		k.tremble(g,k.at,.6*u)
		if randf()<dt*30.*u:
			var s=1. if randf()<.5 else -1.
			k.steam(g,k.spot(Vector3(randf_range(-3.,3.),1.,s*1.6)),g.world(k.way(randf_range(-.3,.3),s)*3.4,1.2),1.,1.1,.5,Color("c8c078"))
	func begin(g):
		body.visible=false
		bones.visible=true
		puddle.visible=true
		k.hear(g,"gore_tear",k.at,7.,.5)
		k.hear(g,"boom",k.at,2.,.6)
		k.hear(g,"splash",k.at,4.,.6)
		k.thump(g,k.at,1.1)
		k.smash(g,k.at,5.2,120)
		k.dust(g,k.at,20,2.4,6.5,Color("a89a62"),.55)
		k.round_(g,k.at,6.3,640,38,15.,"burst")
	func run(g,t,dt):
		if t<.35:
			for i in 2 if g.reduced else 5:
				var q=Vector3(randf_range(-3.,3.),randf_range(.6,1.6),randf_range(-.8,.8))
				g.air.puff(k.spot(q),Vector3(q.x*1.6+randf_range(-2.,2.),randf_range(4.,12.),q.z*5.),g.air.STEAM if i%2 else g.air.DUST,1.,randf_range(3.,5.),randf_range(1.4,2.8),[Color("a89a58"),Color("7d4442"),Color("9a6a5c")][i%3],.72,1.6,-.5,.7)
		puddle.scale=Vector3.ONE*smoothstep(-.1,.5,t)
		for i in ends.size():
			var s=(t-.015*i)/(.9+.06*(i%5))
			if s<=0.:continue
			lay(i,s)
			if s-dt/.9<1. and s>=1.:
				var q=k.p(ends[i][0],ends[i][1])
				k.hear(g,"squish",q,-1.,.6+.1*(i%4))
				k.spray(g,q,4,.7)
				k.round_(g,q,1.3*ends[i][2],120,8,5.,"bit%d"%i)
				k.thump(g,q,.12)
		if t<1.2:
			for i in 3 if g.reduced else 10:
				var a=randf()*TAU
				g.particle(k.spot(Vector3(randf_range(-3.,3.),randf_range(1.,4.),0)),Vector3(cos(a)*randf_range(1.,7.),randf_range(1.,7.),sin(a)*randf_range(1.,7.)),randf_range(.08,.2),["8a4346","c98f86","6a3a40"][i%3],randf_range(.7,1.4),true)
		return t>2.6
	func lay(i,u):
		var e=ends[i]
		bits[i].visible=true
		k.toss(bits[i],Vector3(e[0]*.2,1.,e[1]*.2),Vector3(e[0],.17*e[2],e[1]),e[3],u,Vector3(6.,3.,5.),Vector3(.08,e[4],.1))
	func after(g,dt):
		if randf()<dt*1.2:k.steam(g,k.spot(Vector3(randf_range(-3.,3.),.6,randf_range(-1.,1.))),Vector3(.2,.9,0),.9,2.6,.24,Color("b8b070"))
	func rest(g):
		body.visible=false
		bones.visible=true
		puddle.visible=true
		puddle.scale=Vector3.ONE
		for i in ends.size():lay(i,1.)
		k.block(g,-.6,0,4.1,.8,0.,true)

# 29 Dawn Field: an engine on its test stand, still full. In front it draws in
# whatever is loose, behind it nothing stays.
class Turbine:
	extends Frame.Piece
	const LAST=3.6
	var engine
	var fan
	var fire
	var core
	var husk
	var pulls
	var scorch
	func _init():
		SITES=[[-6,10.5,0],[10.5,15,0],[3,-18,330]]
		ROOM=[[-.2,0,2.9,1.4],[-1.2,2.5,.6,.6]]
		WARN=1.9
		WIDE=7.
		HARM=[[7.,0.],[-5.4,.2]]
		FILM=[.5,1.7,3.1,3.85]
	func build():
		k.model(func(g):
			for s in [-1,1]:
				P.truss(g,Vector3(-1.9,0,s*1.05),Vector3(1.7,0,s*1.05),.4,5,"c98a2e",.05)
				for x in [-1.6,1.3]:
					g.rod(Vector3(x,0,s*1.15),Vector3(x*.8,1.35,s*.86),.12,"c98a2e",1.,7)
					g.box(Vector3(x,.1,s*1.15),Vector3(.7,.2,.7),STONE)
			P.tube(g,[Vector3(-1.2,.5,2.4),Vector3(-1.,.2,1.9),Vector3(-.6,.3,1.5),Vector3(-.4,1.,1.)],.08,"26232a",7)
			for i in 6:g.box(Vector3(2.6+i*1.7,.03,0),Vector3(.9,.03,.22),"b9a24a"),Vector3.ZERO,Geo.Paint.RIG)
		engine=Node3D.new()
		k.root.add_child(engine)
		engine.position=Vector3(0,1.75,0)
		k.model(func(g):
			for v in [[-2.5,-2.2,.98,1.1,"b9bdba"],[-2.2,-1.,1.1,1.1,"a9aeab"],[-1.,-.7,1.1,.86,"8d9390"],[-.7,.9,.8,.74,"9a8f7c"],[.9,1.7,.74,.6,"7a6a58"],[1.7,2.3,.62,.5,"4f4742"]]:
				g.solid(Vector3((v[0]+v[1])*.5,0,0),Vector3(v[2]*2.,v[1]-v[0]+.01,v[2]*2.),v[4],v[3]/v[2],Vector3(0,0,-PI*.5),20)
			g.rod(Vector3(-2.56,0,0),Vector3(-2.48,0,0),.86,"1a191b",1.,20)
			for i in 9:g.rod(Vector3(-.6,.78*cos(i*.7),.78*sin(i*.7)),Vector3(1.2,.7*cos(i*.7+.2),.7*sin(i*.7+.2)),.045,["6b4a30","8f8a80","8a3f30"][i%3],1.,5)
			for x in [-.2,.45]:P.ring(g,Vector3(x,0,0),.82,.05,IRON,18,Vector3(1,0,0))
			g.box(Vector3(-1.5,0,1.08),Vector3(.9,.3,.05),"9c3b2a")
			for i in 5:P.scab(g,Vector3(-1.8+i*.3,.6,.86),.6,.2,RUST,i,.2),Vector3.ZERO,Geo.Paint.RIG,engine)
		fan=k.model(func(g):
			for i in 14:
				var a=i*TAU/14.
				g.box(Vector3(0,cos(a)*.5,sin(a)*.5),Vector3(.05,.7,.2),["c9cdca","8d9390"][i%2],Vector3(a,.5,0))
			g.solid(Vector3(-.14,0,0),Vector3(.44,.5,.44),"d8d2c0",.1,Vector3(0,0,PI*.5),12)
			g.box(Vector3(-.2,.1,.1),Vector3(.06,.2,.06),"9c3b2a"),Vector3(-2.6,0,0),Geo.Paint.RIG,engine)
		fire=k.jet(.5,1.7,10.,["ffcf7a","ff6a16","5a1a0a",2.6,.2,.3,.4],Vector3(2.3,0,0),engine)
		fire.rotation.z=-PI*.5
		core=k.jet(.42,.62,7.,["ffffff","9fc8ff","4a6aff",3.2,.1,.2,.24],Vector3(2.3,0,0),engine)
		core.rotation.z=-PI*.5
		husk=k.model(func(g):
			for i in 10:
				var a=i*TAU/10.
				if i in [2,3,7]:continue
				g.box(Vector3(.2*sin(i*3.),cos(a)*.86,sin(a)*.9),Vector3(3.2+.8*sin(i*2.),.06,.5),["2b2626","3b3430","4a4238"][i%3],Vector3(a,.05*i,.1*sin(i*2.)))
			for x in [-1.7,-.6,.5]:P.ring(g,Vector3(x,0,0),.8,.07,"33302e",14,Vector3(1,0,0),.4,TAU-.5)
			g.rod(Vector3(-2.2,0,0),Vector3(1.6,-.1,.1),.16,"3b3430",.6,8)
			for i in 9:g.box(Vector3(-2.1,cos(i*.7)*.4,sin(i*.7)*.4),Vector3(.05,.6,.16),"5a5550",Vector3(i*.7,.8*sin(i*2.),.3)),Vector3(.2,.85,.1),Geo.Paint.SCORCHED)
		husk.visible=false
		husk.rotation=Vector3(.3,.16,-.13)
		scorch=k.model(func(g):
			for i in 26:g.solid(Vector3(3.+i*.36,.022+.0006*i,1.*sin(i*2.4)*(.4+i*.03)),Vector3(1.8,.02,1.),[SOOT,"352d2a","241f1f"][i%3],.7,Vector3(0,.3*sin(i*3.),0),7))
		scorch.visible=false
		k.wall(-.1,0,2.4,1.15)
		k.trigger(-1.2,2.5,.42,.4)
	func idle(g,dt):
		fan.rotation.x+=dt*.7
		if randf()<dt*.8:g.particle(k.spot(Vector3(2.5,1.7,0)),g.world(k.way(1,0)*1.4,.3),.04,"ffb04a",.6,true)
	func struck(g):k.hear(g,"servo",k.at,-2.,.6)
	# Dust and leaves show where the air goes.
	func draw_in(g,dt,force):
		if randf()<dt*60.*force:
			var v=Vector2(randf_range(-9.,-5.),randf_range(-3.6,3.6))
			var to=v.direction_to(Vector2(-2.7,0))
			var s=k.spot(Vector3(v.x,randf_range(.2,1.8),v.y))
			if randf()<.5:g.air.puff(s,g.world(k.way(to.x,to.y)*9.*force,.4),g.air.DUST,.35,1.,.6,Color("a09480"),.5,.2,.1)
			else:g.particle(s,g.world(k.way(to.x,to.y)*randf_range(7.,12.)*force,1.),randf_range(.05,.11),["8a7a50","c9c0a8","6a6440"][randi()%3],.55,false)
		for z in g.enemies:
			if z.kind==7 or z.health<=0:continue
			var q=k.own(g.flat(z))
			if q.x>-2.5 or q.x<-9.5 or absf(q.y)>3.8:continue
			var to=q.direction_to(Vector2(-2.6,0))
			z.knock=(z.knock+k.way(to.x,to.y)*dt*60.*force).limit_length(9.*force)
		var me=k.own(g.flat(g.player))
		if g.state=="play" and me.x<-2.8 and me.x>-9. and absf(me.y)<3.4:
			var to=me.direction_to(Vector2(-2.7,0))
			g.player.position=g.surface(g.resolve(g.flat(g.player)+k.way(to.x,to.y)*2.6*force*dt,.34))
	func warn(g,t,dt):
		var u=t/WARN
		if t<=dt:
			k.arrows(g,k.p(2.8,0),k.p(12.6,0),1.7)
			pulls=k.arrows(g,k.p(-9.,0),k.p(-3.,0),2.2,"ffd070")
			k.hear(g,"jet",k.at,1.,.6)
		if on(t,dt,1.):k.hear(g,"jet",k.at,3.,.85)
		fan.rotation.x+=dt*(4.+34.*u)
		engine.position=Vector3(.02*sin(t*50.)*u,1.75+.02*cos(t*43.)*u,0)
		draw_in(g,dt,.5*u)
		k.grow(g,core,.1+.25*u*float(fposmod(t*4.,1.)<.4+.6*u),.8)
		k.tremble(g,k.at,.5*u)
	func begin(g):
		scorch.visible=true
		k.hear(g,"jet",k.at,6.,1.2)
		k.hear(g,"boom",k.p(4.,0),0.,.8)
		k.thump(g,k.p(4.,0),.7)
	func run(g,t,dt):
		if t<LAST:
			fan.rotation.x+=dt*40.
			var hot=1.-smoothstep(LAST-.15,LAST,t)
			var beat=int(t/.45)
			k.grow(g,fire,minf(1.,t*5.),hot)
			k.grow(g,core,minf(1.,t*7.),hot)
			fire.scale=Vector3(1.,1.+.04*sin(t*37.),1.)
			engine.position=Vector3(.03*sin(t*50.),1.75+.03*cos(t*43.),0)
			engine.rotation.y=.05*sin(t*2.6)*smoothstep(.5,LAST,t)
			k.strip(g,k.p(3.,0),k.p(12.4,0),1.7,260,17,14.,"fire%d"%beat,k.way(1,0),"FIRE")
			k.strip(g,k.p(-6.6,0),k.p(-3.4,0),2.4,60,5,0.,"pull%d"%beat,k.way(1,0))
			# Whoever reaches the mouth is gone.
			k.round_(g,k.p(-3.2,0),1.15,900,24,2.,"fan%d"%beat)
			draw_in(g,dt,1.)
			if randf()<dt*30.:g.particle(k.spot(Vector3(randf_range(6.,12.),randf_range(.4,2.),randf_range(-1.,1.))),g.world(k.way(1,randf_range(-.3,.3))*randf_range(8.,16.),randf_range(0.,3.)),randf_range(.05,.1),"ffc27a",.7,true)
			if randf()<dt*18.:g.air.puff(k.spot(Vector3(randf_range(10.,13.),1.4,randf_range(-1.,1.))),g.world(k.way(1,0)*5.,1.4),g.air.SMOKE,1.2,4.,2.6,Color("4a4442"),.45,.9,.3,.4,.2)
			if fposmod(t,.3)<=dt:
				for x in [5.,8.5,12.]:k.smash(g,k.p(x,0),1.7,60)
			g.pyro.glow.position=k.spot(Vector3(6.,2.,0))
			g.pyro.warm_time=.3
			k.tremble(g,k.at,.5+.4*t/LAST)
			return false
		if on(t,dt,LAST):
			fire.visible=false
			core.visible=false
			engine.visible=false
			husk.visible=true
			k.boom(g,k.at,1.35,5.4,420,24,"end")
			k.pillar(g,k.at,13,1.1)
			g.fx_field.kindle(g,k.p(.6,.2),1.2,20.)
			for x in [5.,8.]:g.fx_field.kindle(g,k.p(x,.4),.8,12.)
		return t>LAST+1.1
	func rest(g):
		engine.visible=false
		fire.visible=false
		core.visible=false
		husk.visible=true
		scorch.visible=true
		k.block(g,.1,0,2.1,1.)
