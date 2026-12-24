extends RefCounted
const Brain=preload("res://companion.gd")
const Adapt=preload("res://adaptation.gd")
const Geo=preload("res://geometry.gd")
const C=preload("res://catalog.gd")
const NAMES=[C.TURRETS,C.DRONES,C.ALLIES,C.MINIONS]
const ROLES=[
	["auto","heavy","shock","rocket","fire","frost","toxin","rail","guard","repair","medic","push"],
	["auto","rapid","heavy","shock","toxin","fire","frost","rocket","guard","repair","medic","scout","swarm","carrier"],
	["auto","heavy","rail","close","medic","repair","rocket","guard","scout","officer"],
	["claw","pounce","guard","toxin","shock","heavy","pounce","alpha"]]
const COLORS=["c59b42","65b2b4","80baff","c5d861"]
const ORDERS=["FOLLOW","HOLD","FOCUS","RECALL"]
const Inherit=preload("res://inherit.gd")
const Wardrobe=preload("res://wardrobe.gd")
const Swarm=preload("res://swarm.gd")
const INHERIT=Inherit.FAMILY
# Flat armor takes a little off every blow, a shield soaks until it is gone.
const ARMOR={"heavy":2,"guard":3,"exo":5,"alpha":3,"special":2,"officer":1}
const SHIELD={"guard":30}
# Harm that also reaches something in the air.
const AIR=["shock","bolt","emp","jam","hail","leap","ambush","breach","siege","BLAST","screech","bone","volley","fan","beam","drum","rain"]
const SLOWS=["frost","hail","freeze","spores"]
const JAMS=["shock","bolt","emp","jam"]
const GRACE=.7
var sense=preload("res://targets.gd").new()
var danger=[]
var scan_in=0.
var units=[]
var command=0
var seek_in=0.
var anchor=Vector2.ZERO
var target=null

const SOLDIERS=["RIFLEMAN","ASSAULT SOLDIER","HEAVY GUNNER","SHOTGUN TROOPER","SNIPER","GRENADIER","DEMOLITION SOLDIER","FLAMETHROWER","SHIELD TROOPER","COMBAT MEDIC","COMBAT ENGINEER","RADIO OPERATOR","DRONE OPERATOR","TURRET SPECIALIST","RECON SOLDIER","SQUAD LEADER","SPECIAL FORCES","HEAVY EXOSUIT"]
const BASE=[0,0,1,3,2,6,6,0,7,4,5,9,8,5,8,9,2,1]
const KITS=[1,6,9,4,10,15,16,3,5,7,17,1,18,17,12,7,25,9]
const DUTIES=["auto","rapid","heavy","close","rail","grenadier","rocket","fire","guard","medic","repair","radio","pilot","turret","scout","officer","special","exo"]

func soldier(game,id,p,life):
	if not add(game,2,BASE[id],p,life,"military"):return false
	uniform(units.back(),id,game)
	return true

func uniform(u,id,game=null):
	u["soldier"]=id
	u.role=DUTIES[id]
	protect(u)
	u.node.gun_tier=1+[1,0,2,1,2,3][id%6]
	u.node.equip(KITS[id],[])
	if id in [2,8,17]:
		u.node.scale*=1.16 if id==17 else 1.06
		u.maxhp+=85 if id==17 else 36
		u.hp=u.maxhp
	Wardrobe.outfit(u.node,"a%d"%id,units.size()%4,preload("res://cosmetics.gd").look(game,"squad") if game else 0)

func refit_drone(game,id):
	# A workshop change must not repair or replace a temporary military unit.
	for u in units.duplicate():
		if u.owner!="class" or u.family!=1 or u.life>=0 or u.hp<=0 or u.id==id:continue
		var index=units.find(u)
		units.remove_at(index)
		if not add(game,1,id,game.flat(u.node),u.life,u.owner):
			units.insert(index,u)
			return
		var fresh=units.pop_back()
		fresh.hp=mini(fresh.maxhp,u.hp)
		fresh.wait=u.wait
		fresh.support=u.support
		fresh["rounds"]=u.get("rounds",0)
		fresh.node.transform=u.node.transform
		units.insert(index,fresh)
		u.node.queue_free()
		u.ring.queue_free()

# Silhouettes shared by matching airborne and tripod payloads.
func payload(g,role):
	var tint={"medic":"e4dac0","repair":"c79442","fire":"bb522c","toxin":"88a741","frost":"87b9cb","shock":"63b7c9"}.get(role,"8a835f")
	for side in [-1,1]:
		var x=.29*side
		g.box(Vector3(.19*side,1.11,-.05),Vector3(.04,.064,.35),"534e43")
		match role:
			"heavy","rail","rapid","auto":
				var len=.92 if role=="rail" else (.63 if role=="heavy" else .46)
				var tip=Vector3(x,.88,len)
				g.rod(Vector3(x,.88,.04),tip,.058,"484541")
				g.rod(tip-Vector3(0,0,.14),tip,.082,"232728")
				g.box(Vector3(x,.9,-.13),Vector3(.165,.23,.41),"776345")
				if role=="rapid":g.rod(Vector3(x,.81,.06),tip-Vector3(0,.07,0),.04,"3d3930")
			"rocket","carrier":
				g.box(Vector3(x,.89,.09),Vector3(.254,.289,.52),"706953")
				for j in 2:
					g.rod(Vector3(x,.825+.127*j,.32),Vector3(x,.825+.127*j,.403),.061,"252421")
					g.solid(Vector3(x,.825+.127*j,.41),Vector3(.067,.065,.093),"a8432c")
			"fire","toxin","frost","shock":
				g.rod(Vector3(x,.64,-.1),Vector3(x,1.,-.1),.117,tint)
				for y in [.72,.92]:g.solid(Vector3(x,y,-.1),Vector3(.257,.049,.257),"48433b")
				g.rod(Vector3(x,.91,.06),Vector3(.18*side,.9,.5),.042,tint)
			"medic","repair":
				g.box(Vector3(x,.85,0),Vector3(.244,.332,.411),tint)
				for j in 2:g.box(Vector3(x,.85,.213),Vector3(.048,.18,.017),"ad3a2e",Vector3(0,0,j*1.57))
			"guard","push":
				g.solid(Vector3(x,.91,.29),Vector3(.38,.57,.095),"53656b",.84,Vector3(.16,side*.24,0))
				g.box(Vector3(x,1.,.342),Vector3(.247,.037,.024),"bfa462")
			"scout":
				g.rod(Vector3(.13*side,1.,-.13),Vector3(x,1.46,-.19),.018,"5b5344")
				g.solid(Vector3(x,1.46,-.19),Vector3(.073,.067,.07),"e46945")

func add(game,family,id,p,life,owner):
	if owner=="military" and game.op.Rules.active(game.op.s,game.op.Rules.ISOLATED):return false
	var role=ROLES[family][id]
	# Soldiers holding a radio call are not the player's squad and have their own limit.
	var held=owner=="front"
	var peers=units.filter(func(u):return (u.owner=="front")==held)
	if peers.size()>=(5 if held else 8) or peers.filter(func(u):return u.family==family).size()>=[3,4,4 if not held else 5,5][family]:return false
	var node
	if role=="swarm":node=Swarm.build(game.level)
	elif family<2:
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
		payload(g,role)
		node=g.build(game.level)
	else:
		node=game.make_actor(0 if family==2 else (6 if role in ["alpha","heavy","guard"] else 3),p)
		if family==2:
			node.equip([1,9,10,4,0,17,15,6,12,7][id],[])
			Wardrobe.outfit(node,"a%d"%Wardrobe.SQUAD[id],units.size()%4,preload("res://cosmetics.gd").look(game,"squad"))
		node.scale*=.88
	var hp=roundi(([110.,49.,82.,62.][family]+(65 if role in ["heavy","guard","alpha"] else 0))*game.op.build.durability())
	node.position=game.surface(game.resolve(p,.32))
	units.append({"brain":Brain.new(units.size()+1),"node":node,"family":family,"id":id,"role":role,"hp":hp,"maxhp":hp,"life":life,"owner":owner,"wait":.3,"support":1.,"ring":game.disc(p,.49,COLORS[family],.27)})
	protect(units.back())
	game.op.discover(game,"ally",family*100+id)
	return true

func pack(game,travel=false):
	var saved=[]
	for u in units:
		if travel and (u.life>=0 or u.family==0):continue
		saved.append([u.family,u.id,game.flat(u.node),u.life,u.owner,u.hp,u.wait,u.support,u.get("soldier",-1),u.get("rounds",0),{"shield":u.shield,"armor":u.armor,"armoured":u.get("armoured",false)}])
	return [saved,command,anchor,game.enemies.find(target) if command==2 and Brain.alive(target) else -1]

func restore(game,data,travel=false):
	command=0 if travel else data[1]
	anchor=data[2]
	target=game.enemies[data[3]] if command==2 and data.size()>3 and data[3]>=0 and data[3]<game.enemies.size() else null
	for u in data[0]:
		var p=Vector2.from_angle(units.size()*2.1)*1.6 if travel else u[2]
		if add(game,u[0],u[1],p,u[3],u[4]):
			if u.size()>8 and u[8]>=0:uniform(units.back(),u[8],game)
			units.back().hp=u[5]
			units.back().wait=u[6]
			units.back().support=u[7]
			units.back()["rounds"]=u[9] if u.size()>9 else 0
			if u.size()>10:
				units.back().shield=u[10].shield
				units.back().armor=u[10].armor
				if u[10].armoured:
					units.back()["armoured"]=true
					units.back().maxhp*=2

func mark(game):
	var p=game.flat(game.player)
	var best=INF
	target=null
	seek_in=.25
	for z in game.enemies:
		if not Brain.alive(z):continue
		var q=game.flat(z)
		var d=p.distance_to(q)
		if d>=14. or not Brain.clear(game,p,q):continue
		var score=1.-game.aim.dot(p.direction_to(q))+d*.017
		if score<best:
			best=score
			target=z
	if target:
		for u in units:u.brain.rethink=0.

func order(game):
	command=(command+1)%4
	target=null
	if command==1:
		var p=game.flat(game.player)
		var limit=game.shot_limit(p,game.aim,3.4)
		anchor=game.resolve(p+game.aim*maxf(0.,limit-.4),.35)
	elif command==2:mark(game)
	game.story.say(game,ORDERS[command])

func draw_order(h):
	var g=h.game
	var mint="6ffad2"
	if command==1:
		var point=g.screen(anchor,.08)
		for w in [7.,3.]:
			var ink=h.INK if w>4. else mint
			h.line(point,point-Vector2(0,42),ink,w)
		h.poly([point-Vector2(0,42),point+Vector2(21,-35),point-Vector2(0,28)],mint)
	elif command==2 and Brain.alive(target):
		var at=g.screen(g.flat(target),1.1 if target.kind!=7 else 1.9)
		var radius=26. if target.kind!=7 else 41.
		var top=at-Vector2(0,radius+6.)
		h.poly([top+Vector2(0,4),top+Vector2(-15,-15),top+Vector2(15,-15)],h.INK)
		h.poly([top,top+Vector2(-11,-12),top+Vector2(11,-12)],mint)

# A beam turning about its owner, from one angle past the start to another.
func sweep(game,p,start,side,last,now,amount,move,by,table):
	for u in units:
		if u.hp<=0:continue
		var q=game.flat(u.node)
		var turn=angle_difference(start,(q-p).angle())*side
		var edge=.3/maxf(.5,p.distance_to(q))
		if turn>last-edge and turn<now+edge and game.op.threat.alpha.Mark.inside(p,table,q):hurt(game,u,amount,move,by)

func protect(u):
	u["armor"]=float(ARMOR.get(u.role,int(u.family==0)))
	u["maxshield"]=float(SHIELD.get(u.role,0)) if u.family!=1 else 0.
	u["shield"]=u.maxshield
	u["quiet"]=0.
	u["slow"]=0.
	u["safe"]=-1.

# Teeth. A body bites the ally it is after, or one that stands in its way.
func intercept(game,z,p,range_to_player):
	if z.kind==7:return false
	var best=minf(1.24,range_to_player+.35)
	var victim=null
	var prey=sense.prey(z)
	for u in units:
		if u.hp<=0 or not sense.reaches(z,u,true):continue
		var q=game.flat(u.node)
		var d=p.distance_to(q)
		if prey!=null and is_same(u,prey) and d<1.24:d*=.3
		if d<best and game.shot_limit(p,p.direction_to(q),p.distance_to(q))>=p.distance_to(q)-.1:
			best=d
			victim=u
	if not victim:return false
	if z.has_meta("brace") and z.get_meta("brace")>game.run_time:return false
	var face=p.direction_to(game.flat(victim.node))
	z.rotation.y=lerp_angle(z.rotation.y,atan2(face.x,face.y),1.-exp(-game.op.dt*12.))
	if z.cooldown<=0:
		var lost=hurt(game,victim,13 if z.kind==6 else 7,"melee",game.attack_id(z),true)
		z.swipe=.36
		z.cooldown=.98
		if lost>0:game.op.threat.Instincts.feast(game,z,victim)
	z.animate(game.op.dt,0.,0.)
	return true

# One door for everything that harms an ally. Returns the health it lost.
func hurt(game,u,amount,move="",by="",contact=false):
	if u.hp<=0:return 0
	if not contact:
		# The same short breath the player has between two blows.
		if game.run_time<u.safe and u.safe-game.run_time<GRACE+.05:return 0
		u.safe=game.run_time+GRACE
	var b=game.op.build
	var n=b.Identity.shelter(b,game,u,float(amount))
	var plate=u.armor+Inherit.plate(b,u.family)
	n=maxf(n*.35,n-plate)
	if u.shield>0.:
		var soak=minf(u.shield,n)
		u.shield-=soak
		n-=soak
		game.beam(u.node.position+Vector3(-.4,.5,0),u.node.position+Vector3(.4,1.5,0),.03,"9fd8ee",.12)
	u.quiet=5.
	var lost=roundi(n)
	# The player's own charges hurt but never kill. A healthy ally survives one blow.
	if by=="" and move in ["BLAST","fire"]:lost=mini(lost,maxi(0,u.hp-maxi(1,u.maxhp/4)))
	elif not contact and u.hp>u.maxhp*.6:lost=mini(lost,u.hp-1)
	if lost<=0:return 0
	u.hp-=lost
	if u.family>1:
		u.node.flinch=.26
		u.node.stagger=maxf(u.node.stagger,.4)
	else:game.particle(u.node.position+Vector3.UP,Vector3(.4,2.1,.3),.07,"ffc765",.4,true)
	if not contact or lost>9:game.add_float(game.flat(u.node),str(lost),"f0a07a",24)
	if u.hp<=0:game.add_float(game.flat(u.node),"ALLY DOWN","ff8060",27)
	return lost

func afflict(game,u,p,move):
	if move in SLOWS:u.slow=1.6
	if move in JAMS and u.family<2:u.wait=maxf(u.wait,1.1)
	if move=="corrode":u.armor=maxf(0.,u.armor-1.)
	if move=="screech":
		u.wait=maxf(u.wait,.8)
		u.slow=maxf(u.slow,.8)
	if move=="pull" and u.family>0:u.node.position=game.surface(game.resolve(game.flat(u.node).move_toward(p,1.2),.3),u.node.position.y-game.surface(game.flat(u.node)).y)

# A blow on the ground. Pass the outline of its mark when it has one, so allies
# are hit exactly where the drawing says.
func strike(game,p,r,amount,move="",by="",table=null):
	var hits=0
	for u in units:
		if u.hp<=0 or u.family==1 and move not in AIR:continue
		var q=game.flat(u.node)
		if not (game.op.threat.alpha.Mark.inside(p,table,q) if table else p.distance_to(q)<r):continue
		if amount>0:hurt(game,u,amount,move,by)
		afflict(game,u,p,move)
		hits+=1
	return hits

# A body or a bone that runs along a strip, hitting each ally once.
func lane(game,from,to,tail,head,amount,move,by,hit=[]):
	for u in units:
		if u.hp<=0 or u.family==1 and move not in AIR or u.node.get_instance_id() in hit:continue
		if game.op.threat.alpha.Mark.in_strip(from,to,game.flat(u.node),tail,head):
			hit.append(u.node.get_instance_id())
			hurt(game,u,amount,move,by)

func tick(game,dt):
	var b=game.op.build
	var player=game.flat(game.player)
	if command==2 and units:
		seek_in-=dt
		if not Brain.alive(target) or player.distance_squared_to(game.flat(target))>=196.:
			target=null
			if seek_in<=0.:mark(game)
	sense.tick(dt)
	scan_in-=dt
	if scan_in<=0.:
		scan_in=.1
		danger=game.op.threat.alpha.zones(game) if units else []
	for u in units.duplicate():
		var n=u.node
		if u.life>=0:
			u.life=maxf(0.,u.life-dt)
		if u.hp<=0 or u.life==0.:
			if u.hp<=0:game.op.review.data.casualties+=1
			if b.perk("burst"):game.blast(game.flat(n),2.4,48)
			if u.family==2 and u.hp<=0 and not u.has("ride"):n.Poses.bury(game,n)
			elif not game.feel.machines.keep(game,u):n.queue_free()
			u.ring.queue_free()
			units.erase(u)
			sense.forget(u)
			continue
		u.slow=maxf(0.,u.slow-dt)
		u.quiet=maxf(0.,u.quiet-dt)
		if u.quiet<=0. and u.shield<u.maxshield:u.shield=minf(u.maxshield,u.shield+dt*6.)
		u.brain.pace=(1.3 if u.family==1 and b.perk("airframe") else 1.)*Inherit.speed(b,u.family)*(.6 if u.slow>0. else 1.)
		u.brain.reach=3. if u.family==0 and b.perk("targeting") else 0.
		u.brain.hunter=u.family==1 and b.perk("priority")>0
		var p=game.flat(n)
		var melee=u.family==3 and u.role not in ["toxin","shock"]
		var foe=null
		if u.family>0:
			var front=u.owner=="front"
			var base=anchor
			if front:base=game.op.director.post(u,p)
			foe=game.convoy.ride.seat(game,game.convoy,u,dt) if u.has("ride") else u.brain.step(game,n,dt,u.role,melee,command,base,target,u.hp<u.maxhp*.23,front,u.family==1)
			p=game.flat(n)
		else:
			if u.brain.rethink<=0 or u.brain.last_order!=command or not Brain.alive(u.brain.foe):
				u.brain.foe=u.brain.choose(game,p,p,u.role,2 if command==2 else 0,target,false)
				u.brain.rethink=.18
				u.brain.last_order=command
			u.brain.rethink-=dt
			foe=u.brain.foe
		u.ring.position=game.surface(p,.045)
		if u.role=="swarm":Swarm.pose(n,Swarm.alive(u),game.run_time)
		var dir=p.direction_to(game.flat(foe)) if foe else Vector2.ZERO
		if u.family==0 and foe:n.rotation.y=lerp_angle(n.rotation.y,atan2(dir.x,dir.y),1.-exp(-dt*19))
		u.wait-=dt
		u.support-=dt*Inherit.ready(b,u.family)
		if u.support<=0:
			u.support=4.
			match u.role:
				"medic":
					if u.family==2:n.Poses.play(n,"open")
					if p.distance_to(player)<=4. and game.player.health>0.:game.heal(4.)
				"repair":
					for m in units:
						if m.family<=1 and game.flat(m.node).distance_to(p)<=5.:m.hp=mini(m.maxhp,m.hp+9)
				"guard":
					# Shield bearers cover those beside them as well.
					for m in units:
						if m!=u and m.maxshield<=0. and game.flat(m.node).distance_to(p)<=4.5 and m.shield<16.:
							m.shield=16.
							game.beam(n.position+Vector3.UP,m.node.position+Vector3.UP,.03,"9fd8ee",.25)
					if p.distance_to(player)<4. and game.armor<1 and u.get("plate_at",0.)<=game.run_time_total:
						game.armor=1
						u["plate_at"]=game.run_time_total+15.
					u.support=9.
				"officer":
					for m in units:m.wait=0.
				"carrier":add(game,1,12,p,5.,"support")
				"scout":game.op.s.scan=6.
				"radio":game.op.s.cool=maxf(0.,game.op.s.cool-1.5)
				"pilot","turret":
					var drone=u.role=="pilot"
					add(game,int(drone),1 if drone else 0,p,9.,"military")
					u.support=13.
		if not foe or u.wait>0:continue
		var dist=p.distance_to(game.flat(foe))
		if melee and dist>1.62:continue
		if dist>(14. if u.role in ["rail","special"] else 10.+u.brain.reach):continue
		if u.role in ["close","rapid","fire","swarm"] and dist>5.5:continue
		if game.shot_limit(p,dir,dist)<dist-.04:continue
		if u.family==2:n.stagger=.21
		if melee:n.swipe=.31
		u.wait={"special":.7,"exo":.37,"grenadier":2.33,"rapid":.31,"swarm":.42,"auto":.55,"heavy":.94,"rail":1.49,"rocket":2.76,"medic":1.9,"repair":2.2}.get(u.role,.86)
		if b.job==2 and b.s.active>0:u.wait*=.47
		if b.s.overclock>0. and u.family==0:u.wait/=1.8
		var ratio=INHERIT[u.family]+.2*b.perk("inherit")
		u.wait/=1.+minf(.45,ratio*(b.fire_rate()-1.+b.reload_rate()-1.-.45*(1.-pow(.81,b.s.loot[1]))+.14*game.power(0))+Inherit.rate(b,u.family))
		u["rounds"]=u.get("rounds",0)+1
		if u.family<2 and u.rounds%4==0:
			var tags=Adapt.tags(game)
			if Adapt.active(tags,0) or Inherit.stacks(b,5,u.family):
				game.chain(game.flat(foe),9+mini(6,b.s.loot[5]),2,foe)
			if Adapt.active(tags,7):foe.frozen=maxf(foe.frozen,.65)
		var base={"special":34,"exo":25,"grenadier":42,"heavy":32,"rocket":33,"rail":48,"alpha":46,"rapid":9,"swarm":Swarm.BITE,"pounce":22,"close":38 if dist<4 else 9}.get(u.role,15)
		var dmg=roundi(base*b.friend_power(u.family,ratio)*b.Talents.ally(b,game,u,foe))
		if u.rounds%(3 if u.family==0 and b.perk("targeting") else 5)==0:dmg+=roundi(base*(ratio*(b.crit_bonus()-minf(.45,.025*b.s.loot[2]))+Inherit.crit(b,u.family))*3.)
		if game.op.Rules.active(game.op.s,game.op.Rules.MACHINE) and u.family<=1:dmg=roundi(dmg*1.23)
		if not melee and u.role not in ["grenadier","rocket","swarm"]:game.beam(n.position+Vector3.UP,foe.position+Vector3.UP,.027,COLORS[u.family],.075)
		match u.role:
			"shock":game.chain(game.flat(foe),8,2,foe)
			"fire":foe.burning=2.
			"frost":foe.frozen=.8
			"toxin":foe.poison=2.
			"grenadier","rocket":
				if u.family==2 and u.role=="grenadier":n.toss=.37
				game.lob(p,game.flat(foe),dmg,.69,["TURRET","DRONE","INFANTRY","MINION"][u.family])
			"push":foe.knock=dir*11
		if u.family==3 and b.perk("plague"):foe.poison=maxf(foe.poison,2.)
		if u.family==0 and b.perk("shells") and u.rounds%3==0 and u.role not in ["grenadier","rocket"]:
			game.burst(game.flat(foe),.36,true)
			game.blast(game.flat(foe),1.9,roundi(dmg*.7),foe,"TURRET")
		if u.role=="swarm":Swarm.fire(game,u,foe,dmg/float(base))
		elif u.role not in ["grenadier","rocket"]:game.damage(foe,dmg,dir,false,false,["TURRET","DRONE","INFANTRY","MINION"][u.family])
		game.mix.calling.ally(game,u,foe,dir)
		if foe.health>0:sense.provoke(foe,u,dmg)
		elif u.hp<u.maxhp:u.hp=mini(u.maxhp,u.hp+roundi(Inherit.mend(b,u.family)))
