extends RefCounted
const Geo=preload("res://geometry.gd")
const C=preload("res://catalog.gd")
const NAMES=[C.TURRETS,C.DRONES,C.ALLIES,C.MINIONS]
const ROLES=[
	["auto","heavy","shock","rocket","fire","frost","toxin","rail","guard","repair","medic","push"],
	["auto","rapid","heavy","shock","toxin","fire","frost","rocket","guard","repair","medic","scout","rapid","carrier"],
	["auto","heavy","rail","close","medic","repair","rocket","guard","scout","officer"],
	["claw","pounce","guard","toxin","shock","heavy","pounce","alpha"]]
const COLORS=["c59b42","65b2b4","80baff","c5d861"]
const ORDERS=["FOLLOW","HOLD","FOCUS","RECALL"]
const INHERIT=[.50,.35,.25,.25]
var units=[]
var command=0
var anchor=Vector2.ZERO
var target=null

func add(game,family,id,p,life,owner):
	if owner=="military" and game.op.s.condition==game.op.Rules.ISOLATED:return false
	var role=ROLES[family][id]
	if units.size()>=8 or units.filter(func(u):return u.family==family).size()>=[3,4,4,5][family]:return false
	var node
	if family<2:
		var g=Geo.new()
		var tint=COLORS[family]
		if family==0:
			for i in 3:g.rod(Vector3(0,.57,0),Vector3(.44,0,0).rotated(Vector3.UP,TAU*i/3.),.065,"555043")
			g.solid(Vector3(0,.69,0),Vector3(.62,.51,.63),"363832")
			g.rod(Vector3(0,.96,.12),Vector3(0,.98,.91),.074,"25272b")
		else:
			for x in [-1,1]:
				for z in [-1,1]:
					var arm=Vector3(x*.38,1.02,z*.32)
					g.rod(Vector3(0,.99,0),arm,.046,"474443")
					g.solid(arm,Vector3(.49,.041,.49),"292935",1.,Vector3.ZERO,10)
					g.solid(arm+Vector3.UP*.055,Vector3(.13,.09,.13),tint)
			g.box(Vector3(0,.77,.17),Vector3(.21,.24,.37),"262934")
		g.solid(Vector3(0,1.,0),Vector3(.61,.25,.57),tint,.78)
		g.box(Vector3(0,1.,.28),Vector3(.23,.09,.071),"affeec")
		node=g.build(game.level)
	else:
		node=game.make_actor(0 if family==2 else (6 if role in ["alpha","heavy","guard"] else 3),p)
		if family==2:node.equip([1,9,10,4,0,17,15,6,12,7][id],[])
		node.scale*=.88
	var hp=roundi(([110.,49.,82.,62.][family]+(65 if role in ["heavy","guard","alpha"] else 0))*game.op.build.durability())
	node.position=game.surface(game.resolve(p,.32))
	units.append({"node":node,"family":family,"id":id,"role":role,"hp":hp,"maxhp":hp,"life":life,"owner":owner,"wait":.3,"support":1.,"ring":game.disc(p,.49,COLORS[family],.27)})
	return true

func pack(game,travel=false):
	var saved=[]
	for u in units:
		if travel and (u.life>=0 or u.family==0):continue
		saved.append([u.family,u.id,game.flat(u.node),u.life,u.owner,u.hp,u.wait,u.support])
	return [saved,command,anchor]

func restore(game,data,travel=false):
	command=0 if travel else data[1]
	anchor=data[2]
	for u in data[0]:
		var p=Vector2.from_angle(units.size()*2.1)*1.6 if travel else u[2]
		if add(game,u[0],u[1],p,u[3],u[4]):
			units.back().hp=u[5]
			units.back().wait=u[6]
			units.back().support=u[7]

func order(game):
	command=(command+1)%4
	anchor=game.resolve(game.flat(game.player)+game.aim*3.,.35)
	target=game.nearest(game.flat(game.player),15.)
	game.story.say(game,ORDERS[command])

func intercept(game,z,p,range_to_player):
	if z.kind==7:return false
	var best=minf(3.1,range_to_player+.35)
	var victim=null
	for u in units:
		if u.hp<=0:continue
		var d=p.distance_to(game.flat(u.node))
		if d<best and game.shot_limit(p,p.direction_to(game.flat(u.node)),d)>=d-.1:
			best=d
			victim=u
	if not victim:return false
	if best<1.24:
		if z.cooldown<=0:
			victim.hp-=13 if z.kind==6 else 7
			z.swipe=.36
			z.cooldown=.98
		z.animate(game.op.dt,0.,0.)
		return true
	return false

func tick(game,dt):
	var b=game.op.build
	var player=game.flat(game.player)
	var i=0
	for u in units.duplicate():
		i+=1
		var n=u.node
		if u.life>=0:
			u.life=maxf(0.,u.life-dt)
		if u.hp<=0 or u.life==0.:
			if b.job==10 and b.has_skill(10):game.blast(game.flat(n),2.4,48)
			n.queue_free()
			u.ring.queue_free()
			units.erase(u)
			continue
		var p=game.flat(n)
		var foe=target if command==2 and is_instance_valid(target) and target.health>0 and game.flat(target).distance_to(p)<12 else game.nearest(p,14. if u.role=="rail" else 10.)
		var dest=(anchor if command==1 else player)+Vector2.from_angle(i*2.4)*(1. if command==3 else 1.84)
		var melee=u.family==3 and u.role not in ["toxin","shock"]
		if melee and foe and command!=3:dest=game.flat(foe)
		var speed=0.
		if u.family>0:
			var v=p.direction_to(dest)
			if p.distance_to(dest)>.45:
				speed=6.7 if u.role=="pounce" else 5.2
				p=game.resolve(p+v*dt*speed,.29)
			if command!=1 and p.distance_to(player)>10.5:p=game.resolve(player+Vector2.from_angle(i)*1.25,.32)
			n.position=game.surface(p,.71+sin(game.run_time*4+i)*.1 if u.family==1 else 0.)
		u.ring.position=game.surface(p,.045)
		var dir=p.direction_to(game.flat(foe) if foe else dest)
		n.rotation.y=lerp_angle(n.rotation.y,atan2(dir.x,dir.y),1.-exp(-dt*19))
		if u.family>=2:n.animate(dt,speed,0.)
		u.wait-=dt
		u.support-=dt
		if u.support<=0:
			u.support=4.
			match u.role:
				"medic":game.player.health=minf(120.,game.player.health+4.)
				"repair":
					for m in units:
						if m.family<=1:m.hp=mini(m.maxhp,m.hp+9)
				"guard":
					if p.distance_to(player)<4. and game.armor<1:game.armor=1
					u.support=15.
				"officer":
					for m in units:m.wait=0.
				"carrier":add(game,1,12,p,5.,"support")
				"scout":game.op.s.scan=6.
		if not foe or u.wait>0:continue
		var dist=p.distance_to(game.flat(foe))
		if melee and dist>1.62:continue
		if game.shot_limit(p,dir,dist)<dist-.29:continue
		u.wait={"rapid":.31,"auto":.55,"heavy":.94,"rail":1.49,"rocket":2.76,"medic":1.9,"repair":2.2}.get(u.role,.86)
		if b.job==2 and b.s.active>0:u.wait*=.47
		var base={"heavy":32,"rocket":33,"rail":48,"alpha":46,"rapid":9,"pounce":22,"close":38 if dist<4 else 9}.get(u.role,15)
		var dmg=roundi(base*b.friend_power(u.family,INHERIT[u.family]))
		if game.op.s.condition==game.op.Rules.MACHINE and u.family<=1:dmg=roundi(dmg*1.23)
		if not melee:game.beam(n.position+Vector3.UP,foe.position+Vector3.UP,.027,COLORS[u.family],.075)
		match u.role:
			"shock":game.chain(game.flat(foe),8,2,foe)
			"fire":foe.burning=2.
			"frost":foe.frozen=.8
			"toxin":foe.poison=2.
			"rocket":game.lob(p,game.flat(foe),dmg,.69)
			"push":foe.knock=dir*11
		if u.role!="rocket":game.damage(foe,dmg,dir)
