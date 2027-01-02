extends RefCounted
# Attacks of the drowned, the fused and the flesh Alphas (40-45). alpha.gd keeps the
# schedule, the way out and the save. A blow here is a wedge around the body, a
# line that strikes without moving it, a walk of shells or a drop from the sky.
const Mark=preload("res://old/telegraph.gd")
const Geo=preload("res://old/geometry.gd")
const Rig=preload("res://old/titan_rig.gd")
const Breeds=preload("res://old/breeds.gd")
const FIRST=40
# One deck per phase.
const DECK=[
	[["anchor","sweep"],["anchor","tide","slam"],["tide","anchor","crush","reinforce"]],
	[["maw","geyser"],["geyser","burrow","maw"],["maw","geyser","brood","burrow"]],
	[["flak","charge"],["barrage","flak","shell"],["barrage","charge","flak","reinforce"]],
	[["pylon","skyfall"],["skyfall","pylon","link"],["pylon","skyfall","reinforce","shock"]],
	[["triple","charge"],["call","triple","leap"],["triple","rush","call","charge"]],
	[["heave","bodies"],["bodies","heave","feed"],["heave","bodies","reinforce","crush"]]]
const KINDS=["anchor","tide","maw","geyser","flak","barrage","pylon","skyfall","triple","heave","bodies"]
const LASH=["anchor","pylon"]
const ARC={"tide":1.24,"maw":2.,"flak":.64,"triple":.8,"heave":1.7}
const TIME={"anchor":1.45,"tide":1.7,"maw":1.4,"geyser":1.4,"flak":1.4,"barrage":1.45,"pylon":1.6,"skyfall":2.,"triple":1.3,"heave":1.75,"bodies":1.5}
const TINT={"tide":["7fd4ea",0],"geyser":["7fd4ea",0],"pylon":["74dbff",2],"skyfall":["ff4e2b",0]}
# Who answers a call of each of them.
const KIN=[80,81,85,87,90,9]
const PACE=[.95,1.12,.9,1.22,1.3,.85]
static var stock={}

static func deck(id,phase):return DECK[id-FIRST][phase]
static func look(move):return TINT.get(move,["ff4e2b",0])

static func swap(g,move,p,target):
	var d=p.distance_to(target)
	var blocked=g.shot_limit(p,p.direction_to(target),d)<d-.2
	match move:
		"anchor":return "breach" if blocked else ("charge" if d>8.6 else move)
		"tide":return "breach" if blocked else ("anchor" if d>5.8 else move)
		"maw":return "breach" if blocked else ("geyser" if d>3.9 else move)
		"flak":return "breach" if blocked else ("barrage" if d>6.8 else move)
		"triple":return "breach" if blocked else ("charge" if d>4.2 else move)
		"heave":return "breach" if blocked else ("bodies" if d>4.9 else move)
	return move

static func aim(g,z,a,move,p,target):
	var dir=p.direction_to(target) if p.distance_to(target)>.1 else Vector2(sin(z.rotation.y),cos(z.rotation.y))
	a.aim=dir.angle()
	match move:
		"anchor":return p+dir*maxf(1.,g.shot_limit(p,dir,minf(8.8,p.distance_to(target)+1.9))-.3)
		"geyser","barrage","bodies":return g.resolve(target+g.walking.limit_length(1.)*.7,.4)
		"pylon":
			# Two rods, one on either side of the target and never square to the body.
			var side=dir.rotated(PI*.5+[.35,-.35,0.][a.cycle%3])
			a.base=target-side*maxf(1.4,g.shot_limit(target,-side,3.7)-.4)
			return target+side*maxf(1.4,g.shot_limit(target,side,3.7)-.4)
	return p

static func shape(g,a,r):return Mark.sector(g,a.to,r,a.aim,ARC[a.cast])

static func rows(a,r):
	var list=[]
	var arc=ARC[a.cast]
	for k in 6:list.append([a.time,a.time+.06,a.to+Vector2.from_angle(a.aim+arc*((k+.5)/6.-.5))*r,r*arc*.1,a.to])
	return list

static func echoes(g,a,way,pair,intact):
	var p=a.to
	var list=[]
	var ahead=Vector2.from_angle(a.get("aim",0.))
	match a.cast:
		# The anchor is dragged home over the same ground.
		"anchor":list.append([a.from.lerp(p,.5),"impact",1.35,1.05,11])
		"tide":if intact:list.append([p+ahead*4.4,"soak",1.8,1.15,9])
		"maw":if a.phase:list.append([p+ahead*3.1,"soak",1.6,1.1,9])
		"geyser":
			for k in 1+intact:list.append([p+way*2.3*(k+1),"soak",1.5,1.+.42*k,10])
		"flak":if intact:list.append([p+ahead*5.2,"shell",1.5,1.2,12])
		"barrage":
			for k in 2+int(a.phase>1):list.append([p+way*2.5*(k+1),"shell",1.55,.98+.44*k,12])
		"pylon":
			list.append([a.from,"shock",1.45,1.1,9])
			list.append([p,"shock",1.45,1.5,9])
		# The outer heads snap where a step to the side would end.
		"triple":
			for k in 2:list.append([p+ahead.rotated(.62 if k else -.62)*2.9,"impact",1.5,.95+.5*k,12])
		"bodies":
			for k in 2+int(a.phase>1):list.append([p+way.rotated(.5 if k%2 else -.5)*2.5*(k+1),"impact",1.6,1.+.42*k,12])
		"skyfall":
			for j in intact:list.append([p+pair[j]*3.1,"shock",1.45,1.1+.34*j,10])
	return list

# ---- Windup --------------------------------------------------------------------
static func part(key,paint,fn):
	if not stock.has(key):
		var g=Geo.new()
		fn.call(g)
		stock[key]=g.mesh(paint)
	var n=MeshInstance3D.new()
	n.mesh=stock[key]
	n.top_level=true
	return n

# What flies or stands on the ground belongs to the mark and leaves with it.
static func dress(g,a,r,mark):
	if ARC.has(a.cast):
		mark.shade(shape(g,a,r))
		mark.split(a.to,r)
	match a.cast:
		"anchor":
			var hook=part("anchor",Geo.Paint.MACHINE,func(m):Rig.anchor(m))
			var links=part("links",Geo.Paint.MACHINE,func(m):Rig.chain(m,Vector3.ZERO,Vector3.UP,26,.05))
			hook.name="Hook"
			links.name="Links"
			for n in [hook,links]:
				n.visible=false
				mark.add_child(n)
		"bodies":
			var dead=part("dead",Geo.Paint.GROWTH,func(m):Rig.Horror.corpse(m,2))
			dead.name="Dead"
			dead.visible=false
			mark.add_child(dead)
		"pylon":
			for i in 2:
				var rod=part("pylon",Geo.Paint.MACHINE,func(m):
					m.solid(Vector3(0,.12,0),Vector3(.62,.26,.62),"4b5054",.8,Vector3.ZERO,7)
					for j in 3:
						var q=Vector3.FORWARD.rotated(Vector3.UP,j*TAU/3.)
						m.rod(Vector3(0,.3,0)+q*.1,q*.56,.05,"6a6f70",.7,5)
					m.rod(Vector3(0,.1,0),Vector3(0,1.75,0),.075,"5d6467",.7,7)
					for j in 5:m.solid(Vector3(0,.62+j*.22,0),Vector3(.32-.02*j,.075,.32-.02*j),"b06a35" if j%2 else "8d9797",.9,Vector3.ZERO,9)
					m.solid(Vector3(0,1.86,0),Vector3(.2,.26,.2),"a5f3ff",.4,Vector3(.3,.2,0),6))
				rod.name="Rod"+str(i)
				mark.add_child(rod)
				rod.position=g.surface(a.from if i==0 else a.to,-1.95)
				rod.rotation.y=i*.8

static func windup(g,z,a,t,last,dt):
	if a.cast!="skyfall":z.rotation.y=lerp_angle(z.rotation.y,PI*.5-a.aim,1.-exp(-dt*9.))
	var ready=is_instance_valid(z.marker)
	if a.cast=="pylon" and ready:
		for i in 2:
			var rod=z.marker.get_node_or_null("Rod"+str(i))
			if rod:rod.position=g.surface(a.from if i==0 else a.to,-1.95+1.95*smoothstep(.05,.4,t))
		if t>.45 and int(a.time*14.)!=int((a.time+dt)*14.):
			Breeds.zap(g,z.position+Vector3.UP*2.6,g.surface(a.from if int(a.time*14.)%2 else a.to,1.8))
	if a.cast=="flak" and t>.4 and not g.reduced:g.particle(z.position+Vector3(sin(t*40.)*.4,1.7,0),Vector3(0,.9,0),.05,"ffb14a",.3,false)
	if a.cast=="bodies" and ready and t>.45:
		# The first of them comes down on the mark, turning over.
		var dead=z.marker.get_node_or_null("Dead")
		var u=clampf((t-.45)/.55,0.,1.)
		if dead:
			dead.visible=true
			dead.transform=Transform3D(Basis.from_euler(Vector3(u*7.,u*4.,1.))*Basis.from_scale(Vector3.ONE*1.5),g.surface(a.from.lerp(a.to,u),2.2*(1.-u)+3.4*sin(PI*u)+.2))
	if a.cast not in LASH or t<.65:return
	var ratio=smoothstep(.65,1.,t)
	var run=a.from.distance_to(a.to)
	if a.cast=="anchor" and ready:
		var hand=z.position+Vector3(0,1.9,0)
		var at=g.surface(a.from.lerp(a.to,ratio),.55+1.3*sin(PI*ratio))
		var hook=z.marker.get_node_or_null("Hook")
		var links=z.marker.get_node_or_null("Links")
		if hook and links and hand.distance_to(at)>.2:
			hook.visible=true
			links.visible=true
			hook.transform=Transform3D(Basis(Vector3.UP,PI*.5-a.aim)*Basis(Vector3.RIGHT,-1.45+.4*sin(t*30.))*Basis.from_scale(Vector3.ONE*1.25),at)
			links.transform=Transform3D(Basis(Quaternion(Vector3.UP,(at-hand).normalized()))*Basis.from_scale(Vector3(1.4,hand.distance_to(at),1.4)),hand)
	elif a.cast=="pylon":Breeds.zap(g,g.surface(a.from,1.8),g.surface(a.from.lerp(a.to,ratio),1.5))
	if g.dash_time<=0. and Mark.in_strip(a.from,a.to,g.flat(g.player),run*(last-1.),run*(ratio-1.)):
		g.injure(16 if a.cast=="anchor" else 14,"ALPHA",a.from.lerp(a.to,last),g.attack_id(z),a.cast)

# ---- Impact --------------------------------------------------------------------
static func land(g,z,a,hit,intact):
	var p=a.to
	var ahead=Vector2.from_angle(a.get("aim",0.))
	var el=g.op.elements
	match a.cast:
		"anchor":
			g.burst(p,.55)
			g.sound.play("crush")
			g.arena.terrain.impact(p,.5)
			g.arena.wreckage.pressure(g,p,1.9,120.)
			if hit:haul(g,a.from,1.8)
		"tide":
			for k in (10 if g.reduced else 26):
				var way=Vector2.from_angle(a.aim+ARC.tide*(fposmod(k*.618,1.)-.5))
				g.particle(g.surface(p+way*(.8+k%4),.4),g.world(way*(5.+k%5),1.6+.4*(k%3)),.09+.03*(k%4),"b9dfe4" if k%3 else "6fa9b8",.62,true)
			for k in 2:if el.g:el.soak(p+ahead.rotated(.3-.6*k)*3.6,2.3,18.)
			g.sound.play("splash")
			if hit:Breeds.shove(g,p,2.2)
		"maw":
			g.burst(p+ahead*2.4,.4)
			g.sound.play("crush")
			if hit:
				z.health=minf(z.vitality,z.health+z.vitality*.02)
				g.op.s.wound=maxf(g.op.s.wound,2.2)
				g.op.s.wound_owner=g.attack_id(z)
		"geyser":
			for k in (9 if g.reduced else 24):g.particle(g.surface(p+Vector2.from_angle(k*2.4)*.5,.2),g.world(Vector2.from_angle(k*2.4)*.9,5.5+.5*(k%7)),.1+.03*(k%4),"cfeaee" if k%3 else "7fb8c4",.8,true)
			g.beam(g.surface(p),g.surface(p,4.4),.42,"bfe4ea",.22)
			if el.g:el.soak(p,2.3,18.)
			g.sound.play("splash")
			if hit:Breeds.shove(g,p,1.2)
		"flak":
			for k in (6 if g.reduced else 12):
				var way=Vector2.from_angle(a.aim+ARC.flak*(fposmod(k*.618,1.)-.5))
				g.beam(z.position+Vector3.UP*1.7,g.surface(p+way*(4.+k%4),.3),.04,"ffd37a",.14)
				if k%3==0:g.arena.wreckage.pressure(g,p+way*(3.+k%4),.9,42.)
			g.burst(p+ahead*1.7,.3,true)
			g.sound.play("boom")
		"barrage":
			g.burst(p,.7)
			g.sound.play("boom")
			g.arena.terrain.impact(p,.6)
			g.arena.wreckage.pressure(g,p,2.,130.)
		"pylon":
			for k in 3:Breeds.zap(g,g.surface(a.from,1.8),g.surface(p,1.8))
			g.sound.play("shock")
			if hit:g.op.build.s.cool+=.5*intact
			if el.g and (el.wet(p) or el.wet(a.from)):el.conduct(p)
		"triple":
			g.burst(p+ahead*2.6,.35)
			g.sound.play("crush")
			if hit:
				g.op.s.wound=maxf(g.op.s.wound,2.)
				g.op.s.wound_owner=g.attack_id(z)
		"heave":
			for k in (7 if g.reduced else 18):
				var way=Vector2.from_angle(a.aim+ARC.heave*(fposmod(k*.618,1.)-.5))
				g.particle(g.surface(p+way*(.8+k%4),.4),g.world(way*(4.+k%4),1.8+.4*(k%3)),.1+.03*(k%4),"6d3b33" if k%3 else "9c8a7c",.62,true)
			g.arena.wreckage.pressure(g,p+ahead*2.8,2.4,150.)
			g.arena.terrain.impact(p+ahead*2.4,.5)
			g.sound.play("crush")
			if hit:Breeds.shove(g,p,2.4)
		"bodies":
			g.burst(p,.5)
			g.sound.play("crush")
			g.arena.terrain.impact(p,.3)
			g.arena.wreckage.scatter(g,g.surface(p,.4),Vector2.ZERO,"flesh","94342b",4)
			g.arena.wreckage.pressure(g,p,1.6,95.)
		"skyfall":
			g.burst(p,.9)
			g.sound.play("boom")
			g.arena.terrain.impact(p,.8)
			g.arena.wreckage.pressure(g,p,2.6,210.)

static func haul(g,to,far):
	var q=g.flat(g.player)
	g.player.position=g.surface(g.resolve(q.move_toward(to,minf(far,maxf(0.,q.distance_to(to)-1.8))),.34))
