extends RefCounted
const Catalog=preload("res://catalog.gd")
const Road=preload("res://district.gd")
# One major radio call at a time. Every objective has a terminal outcome,
# including a call abandoned by starting extraction.
# Preserve indices 0..6 for active objectives in older checkpoints.
enum {DEFEND,RESCUE,CLAIM,HUNT,REPAIR,ESCORT,ACTIVATE,RECOVER,SURVIVE,REINFORCE,INTERCEPT,DESTROY}
const ACTIONS=["SECURE OUTPOST","RESCUE","OPEN DROP","HUNT","RESTORE POWER","ESCORT","ACTIVATE","RECOVER","SURVIVE","REINFORCE","INTERCEPT","DESTROY"]
const GROUPS=[
	[0,7,9,10,11,22,39,69],
	[1,2,4,21,66,68,71,72,73],
	[16,23,42,43,44,45,47,48,49,52,70],
	[26,27,28,32,33,34,35,36,41,75],
	[54,55,56,60,61,62,65],[8,67],
	[17,18,19,20,24,25,57,63,64],
	[12,46,50,51,53,77],
	[15,37,40,58,59,78,79],
	[3,5,6,13,14,74,76],
	[29,31,38],[30]]
var jobs=[]
var index=0
var gap=0.
var marker
var prop
var pressure=0.
var recovery=0.
var stage=0
var has_call=false

func make(game,ids):
	jobs=[]
	index=0
	gap=0.
	for i in ids.size():
		var id=ids[i]
		var kind=0
		for k in GROUPS.size():
			if id in GROUPS[k]:kind=k
		var p=Road.street([8.,-9.,4.][i],[-1.,2.,-3.][i])
		if kind==RESCUE:p=game.story.spots[5].pos
		if kind==REPAIR:p=game.story.spots[2].pos
		if game.arena.region>=0 and game.room>0:
			var extra=game.story.spots.filter(func(item):return item.has("address"))
			var k=(i*3+game.story.zone+game.run_seed)%extra.size()
			var f=game.op.front
			if f.sites:
				# Prefer endangered flanks for combat and safe ones for civilian calls.
				var ranked=[]
				for n in extra.size():
					var point=extra[(n+k)%extra.size()].pos
					var v=f.sectors[f.sector(point)]
					var weight=v.foe-v.friend+int(v.danger)*2
					ranked.append([weight if kind in [DEFEND,REINFORCE,HUNT,SURVIVE] else -weight,(n+k)%extra.size()])
				ranked.sort_custom(func(a,b):return a[0]>b[0])
				k=ranked[0][1]
			var loc=extra[k].pos
			p=loc if kind in [RESCUE,REPAIR] else Road.street(loc.dot(Road.FORWARD.normalized()),-2.+i*2.)
		game.refresh_flow(game.flat(game.player))
		var found=null
		for j in 40:
			var point=game.resolve(p+Vector2.from_angle(j*2.4)*(.13*j),.56)
			if not game.flow.has(game.nav_cell(point)) or point.length()<3.:continue
			if game.arena.barrels.any(func(b):return b[0].distance_to(point)<1.45):continue
			found=point
			break
		if found==null:found=game.story.spots[6+i%2].pos
		jobs.append({"id":id,"kind":kind,"pos":found,"status":"waiting","left":65.,"work":0.,"health":100.,"need":[16.,1.,1.,7.,4.,7.,2.,1.,18.,5.,1.,1.][kind],"reinforce":0.})
	start_call(game)

func current():
	return jobs[index] if index<jobs.size() and gap<=0. else null

func pack():
	return [jobs.duplicate(true),index,gap,pressure,recovery,stage]

func restore(game,data):
	jobs=data[0].duplicate(true)
	index=data[1]
	gap=data[2]
	pressure=data[3]
	recovery=data[4]
	stage=data[5]
	if current():show_call(game)

func clear_call():
	for node in [marker,prop]:
		if is_instance_valid(node):node.queue_free()
	prop=null
	marker=null

func show_call(game):
	clear_call()
	var j=current()
	if not j:return
	marker=game.disc(j.pos,1.38,"79e9f9",.19)
	if j.kind in [RESCUE,ESCORT]:
		prop=game.make_actor(0,j.pos)
		prop.equip(0,[])
		prop.scale=Vector3.ONE*.88
		prop.rotation.y=-1.68
	elif j.kind in [DESTROY,INTERCEPT]:
		return
	elif j.kind in [CLAIM,RECOVER]:
		prop=game.story.stash(game,j.pos,1,true)
	elif j.kind==HUNT:
		marker.visible=false
	else:
		var g=preload("res://geometry.gd").new()
		g.solid(Vector3(0,.42,0),Vector3(.92,.84,.58),"495642")
		for y in [.13,.64]:g.box(Vector3(0,y,0),Vector3(1.,.053,.65),"292929")
		for i in 4:g.box(Vector3(-.24+.15*i,.46,.3),Vector3(.08,.17,.04),"f3b93b" if i else "aaff81")
		g.rod(Vector3(.31,.8,0),Vector3(.31,2.12,0),.034,"676960")
		g.box(Vector3(.32,2.,0),Vector3(.15,.09,.15),"89ecff")
		prop=g.build(game.level)
		prop.position=game.surface(j.pos)

func start_call(game):
	var j=current()
	if not j:return
	j.status="active"
	show_call(game)
	game.story.say(game,Catalog.EVENTS[j.id][0].to_upper()+"    /    "+ACTIONS[j.kind])
	if j.id in [56,57,61,63]:
		game.fx_field.fire(game,j.pos+Vector2(1.8,0),18.)
	if j.id in [54,55,60,65]:game.dark_time=maxf(25.,game.dark_time)
	if j.kind==HUNT:
		if j.id in [26,27,32,33,41,75]:
			j.need=2 if j.id in [33,41] else 1
			j["alpha"]=true
		else:j.need=10 if j.id in [29,39,40,79] else 7
		j["sent"]=0
	if j.kind==REINFORCE and game.op.s.condition!=game.op.Rules.ISOLATED:
		game.op.team.add(game,2,0,j.pos,62.,"front")
	if j.id in [5,6,7,11,76]:
		game.op.team.add(game,2,{5:4,6:5,7:2,11:6,76:9}[j.id],j.pos,44.,"military")

func resolve_call(game,status):
	var j=current()
	if not j or j.status not in ["active","engaged"]:return
	j.status=status
	game.op.review.add("outcomes",status)
	if j.kind in [INTERCEPT,DESTROY]:
		for z in game.enemies:
			if z.get_meta("objective",-1)==j.id:z.remove_meta("objective")
	var op=game.op
	op.front.consequence(game,j)
	if status=="success":
		op.s.events+=1
		game.scrap+=9
		op.build.gain(game,35)
		op.discover(game,"event",j.id)
		match j.kind:
			DEFEND,REINFORCE:
				op.s.defense=true
				op.s.support=0
				op.s.calls+=1
			RESCUE,ESCORT:
				op.s.rescued+=1
				op.team.add(game,2,4 if j.id in [68,71] else 0,j.pos,-1.,"rescue")
			CLAIM,RECOVER:
				game.tools+=1 if op.s.condition==op.Rules.LIMITED else 2
				op.build.loot(game,j.id%8)
				op.s.support={17:2,18:0,20:7,24:1,25:11,14:8,13:4,19:10,23:5}.get(j.id,3)
				op.s.calls+=1
				if j.id==52:
					op.s.risk+=1
					op.build.smart_loot(game)
				if j.id in [43,53,77] and op.s.condition!=op.Rules.SINGLE:
					op.s.switches+=1
					var gun=game.op.loot_rng.randi_range(15,game.CAPACITY.size()-1)
					game.primary=gun
					game.ammo[gun]=game.CAPACITY[gun]
					game.switch_gun(gun)
				if j.id in [47,48]:game.scrap+=18
				if j.id==49:game.drop(j.pos,game.random_part())
				if j.id in [50,51]:op.build.gain(game,75)
			HUNT,DESTROY,INTERCEPT,SURVIVE:
				op.s.thinned=true
				op.build.loot(game,5)
			ACTIVATE,REPAIR:
				if j.id in [17,18,19,20,24,25]:
					op.s.support={17:2,18:0,19:10,20:7,24:1,25:11}[j.id]
					op.s.calls+=1
				if j.id in [54,55,60,65] and not game.arena.blackout:game.dark_time=0.
				game.fx_field.extinguish(j.pos,5.)
				op.s.defense=true
		game.story.say(game,"OBJECTIVE COMPLETE    /    +9 SCRAP")
	elif status=="partial":
		game.scrap+=3
		game.story.say(game,"PARTIAL    /    +3 SCRAP")
	elif status=="failed":
		op.s.risk+=1
		game.story.say(game,"SIGNAL LOST")
	clear_call()
	index+=1
	gap=9.
	game.expedition.dirty=true

func withdraw(game):
	if current():resolve_call(game,"partial" if current().work>0 else "skipped")
	for j in jobs:
		if j.status=="waiting":
			j.status="skipped"
			game.op.review.add("outcomes","skipped")
	index=jobs.size()
	clear_call()

func kill(game,z):
	var j=current()
	if j and j.kind in [INTERCEPT,DESTROY,REINFORCE]:
		if j.kind==REINFORCE:
			if j.status!="engaged" or game.flat(z).distance_to(j.pos)>10.:return
		elif z.get_meta("objective",-1)!=j.id:return
		j.work+=1
		if j.work>=j.need:resolve_call(game,"success")
	elif j and j.kind==HUNT:
		if j.get("alpha",false) and z.get_meta("incursion",-1)!=j.id:return
		j.work+=1
		if j.work>=j.need:resolve_call(game,"success")

func interact(game):
	var j=current()
	if not j or game.convoy.driving or game.flat(game.player).distance_to(j.pos)>2.:return
	match j.kind:
		HUNT,INTERCEPT,DESTROY:return
		RESCUE,CLAIM,RECOVER:
			if j.kind!=CLAIM or j.left<=62.:resolve_call(game,"success")
		_:j.status="engaged"

func tick(game,dt):
	var ex=game.expedition
	var danger=game.op.s.danger
	pressure=lerpf(pressure,clampf(game.enemies.size()/12.+(120.-game.player.health)/220.,0.,1.),1.-exp(-dt*.35))
	if recovery>0:
		recovery-=dt
		stage=3
	elif pressure>.84:
		stage=2
		recovery=6.
	elif pressure>.32:stage=1
	else:stage=0
	if gap>0:
		gap-=dt
		if gap<=0:start_call(game)
	var j=current()
	if not j:return
	var p=game.flat(game.player)
	var distance=p.distance_to(j.pos)
	var hostile=game.enemies.filter(func(z):return game.flat(z).distance_to(j.pos)<3.3).size()
	j.left-=dt
	if j.left<=0 or j.health<=0:
		resolve_call(game,"partial" if j.work>=j.need*.5 else ("failed" if j.status=="engaged" else "skipped"))
		return
	if j.kind in [DESTROY,INTERCEPT]:
		var targets=game.enemies.filter(func(z):return z.get_meta("objective",-1)==j.id)
		if not targets:
			if game.op.threat.spawn(game,j.pos,0,false,0 if j.kind==DESTROY else (11 if j.id==29 else 38)):
				var z=game.enemies.back()
				z.set_meta("objective",j.id)
				z.health=160
				z.vitality=z.health
				if j.kind==DESTROY:
					z.set_meta("nest",[3.4,4])
					game.op.threat.alpha.nest_mesh(z)
		else:
			j.pos=game.flat(targets[0])
			marker.position=game.surface(j.pos,.04)
			j.health=100.*targets[0].health/targets[0].vitality
		return
	if j.kind==CLAIM and j.left>62.:
		prop.position.y=game.arena.terrain.height(j.pos)+.07+pow((j.left-62.)/3.,2)*8.
		return
	if j.kind==HUNT:
		j.reinforce-=dt
		if j.reinforce<=0:
			j.reinforce=4.5
			if j.get("alpha",false):
				if j.sent<j.need and game.enemies.size()<game.op.threat.cap:
					var h=ex.horde
					var entry=null
					for i in 8:
						entry=h.point(game,(j.id+j.sent+i)%8)
						if entry!=null:break
					if entry!=null:
						var id=(game.op.s.map+j.sent+j.id)%36
						game.op.threat.boss(game,entry,id,j.id)
						j.sent+=1
			elif j.get("sent",0)<j.need:
				var variant={28:29,29:11,30:49,31:69,34:17,35:20,36:50,37:43,38:48,39:23,40:10,74:34,78:45}.get(j.id,3)
				if game.op.threat.send(game,1,variant,"hunt"):j.sent+=1
	if j.kind==SURVIVE and j.status=="engaged":j.work+=dt
	elif j.kind==ESCORT and j.status=="engaged":
		var goal=Vector2.ZERO
		var dir=j.pos.direction_to(goal)
		if distance<5. and hostile==0:
			game.refresh_flow(goal)
			var cell=game.nav_cell(j.pos)
			if game.flow.has(cell) and game.flow[cell]!=cell:dir=j.pos.direction_to(game.nav_point(game.flow[cell]))
			j.pos=game.resolve(j.pos+dir*dt*2.3,.32)
			prop.position=game.surface(j.pos)
			prop.rotation.y=dir.angle_to(Vector2.DOWN)
			prop.animate(dt,2.3,0.)
			marker.position=game.surface(j.pos,.04)
			j.work=j.need if j.pos.length()<2.2 else minf(j.need-.1,j.work+dt)
	elif j.kind==DEFEND and j.status=="engaged":
		if hostile<3 and distance<=6.:j.work+=dt
	elif j.kind in [REPAIR,ACTIVATE] and distance<2.5 and j.status=="engaged":j.work+=dt
	if j.status=="engaged":
		if j.kind!=SURVIVE:j.health-=hostile*dt*(2.5+danger*.17)
		j.reinforce-=dt
		if j.reinforce<=0 and game.enemies.size()<12:
			j.reinforce=2.2
			if j.kind==REINFORCE:
				var entry=game.resolve(j.pos+Vector2.from_angle(j.left*1.86)*6.4,.45)
				if game.flat(game.player).distance_to(entry)>3.:game.op.threat.spawn(game,entry,0,false,-1,-1,"event")
			else:game.op.threat.send(game,0,-1,"event")
	elif j.kind!=HUNT and distance<1.95 and not game.convoy.driving:
		game.story.near={"kind":"op_event","label":ACTIONS[j.kind]}
	if j.work>=j.need:resolve_call(game,"success")
