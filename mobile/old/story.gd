extends RefCounted
const District=preload("res://old/district.gd")
const Salvage=preload("res://old/salvage.gd")
const Flight=preload("res://old/flight.gd")
const Geo=preload("res://old/geometry.gd")
const PATHS=[[0],[1,2],[3,4],[5,6],[7,8],[9],[10],[11]]
const TASKS=[
	["RECOVER THE RADIO","FIND THE ROAD MAP","OPEN THE GARAGE"],
	["TAKE A FUEL CAN","PRIME THE PUMP","START THE GENERATOR"],
	["SEARCH THE BOOTH","COLLECT A FUSE","RESTORE POWER"],
	["FIND ANTIBIOTICS","TREAT THE WOUNDED","OPEN THE WARD"],
	["TAKE THE KEYS","FREE THE PRISONER","UNLOCK THE ARMORY"],
	["GATHER SUPPLIES","DESTROY THE NEST","SIGNAL THE CONVOY"],
	["FIND THE MAGNET KEY","SEARCH FOR COPPER","ENERGIZE THE MAGNET"],
	["READ THE MANIFEST","CUT OPEN THE CRATE","TRANSMIT THE ROUTE"],
	["SWITCH THE TRACKS","FIND THE BATTERY","CALL THE TRAIN"],
	["RELEASE THE BRAKE","RESTART THE TURBINE","OPEN THE SPILLWAY"],
	["CONNECT THE CABLE","CALL RESCUE 12","LIGHT THE RUNWAY"],
	["CHECK THE HANGAR","LAUNCH THE FLARE","SECURE THE TOWER"]]
const COMMS=[
	["Seven, do you copy? Head for Dispatch. Look east.", "I have your signal. Find a map at the ranger station.", "The rescue channel is dead. Try the garage.", "Two roads east. Either one can get us power."],
	["The pumps are dry. Check the fuel shed.", "Easy with that can. Your sidearm still works.", "Fuel is flowing. Find the starter.", "Lights are up. I hear someone calling for help."],
	["A bus stopped here. Check the lost property box.", "That key opens the cabinet in the next booth.", "Fuse recovered. Bring it to security.", "The grid is back. A voice just broke through."],
	["A medic is trapped. We need antibiotics.", "I found the kit. Hold on, Doc.", "The ward is sealed. Open the rear door.", "Doc is out. She knows a shortcut to the relay."],
	["A prisoner knows how to reach the relay.", "I have the keys. Head for the brig.", "The last guard sealed the weapons locker.", "He's free. Meet us by the old transmission tower."],
	["Something is nesting in the grain.", "Plant the charge and get clear.", "That woke the whole valley. Call our ride.", "The convoy is moving. We need a crossing."],
	["The salvage crane blocks our path.", "We need copper to bypass the starter.", "Power the magnet. Metal draws the horde.", "The road is open all the way to the river."],
	["The bridge is out. Check the shipping logs.", "Container eight. A map is hidden in the lining.", "There's a service tunnel under the dam.", "Route confirmed. Stay low near the turbines."],
	["The rails still carry power. Watch the lights.", "Look for the emergency battery.", "Send a train through to clear the tracks.", "Tunnel clear. The water is rising."],
	["The floodgate is jammed. Find the release.", "Spin the turbine. The current will carry them.", "Open the bypass before we lose the tunnel.", "I can see the antenna from here."],
	["We have one shot at calling the second crew.", "Cable connected. Try the rescue frequency.", "Rescue Twelve inbound. Light up the field.", "They see us. Get everyone to the landing pad."],
	["The pilot needs a clear approach.", "Fire the signal flare near the rescue desk.", "Something big is coming from the tower.", "This is Twelve. Hold the pad. We are coming in."]]
const ITEMS=["RADIO","FUEL","FUSE","MEDIC","KEYRING","RATIONS","COPPER","MANIFEST","BATTERY","VALVE","TRANSMITTER","FLARE"]
var zone=0
var stage=0
var district
var craft
var spots=[]
var near=null
var target=Vector2.ZERO
var order=[]
var message=""
var radio_time=0.
var guard_time=0.
var allies=0
var rescue_count=0
var extracted=false
var tail_timer=0.
var clock=0.
var train_hit=false
var bag=[]
var collected=[]
var line_origin=Vector2.ZERO
var started=false
var alarm_time=0.
var train_time=-1.
const SIGNAL_RADIUS=4.3
var guard_goal=0.
var boss_sent=false
var field_medic
var escort
var escort_fire=0.
var preferred_gun=0
var route_seed=0
const Relics=preload("res://old/relics.gd")
var relics=Relics.new()

func reset(data):
	relics=Relics.new()
	zone=data.get("zone",0)
	allies=data.get("allies",0)
	bag=data.get("bag",[]).duplicate()
	route_seed=data.get("route_seed",randi_range(10000,99999))

func setup(game,entry):
	district=game.arena.get_meta("district")
	preferred_gun=game.op.Focus.weapon(game,0,70) if game.op.enabled else 0
	guard_time=0
	guard_goal=0
	started=false
	near=null
	stage=0
	clock=0
	alarm_time=0
	boss_sent=false
	field_medic=null
	craft=null
	radio_time=0
	spots.clear()
	collected.clear()
	train_time=-1
	order=[1,0,2] if zone==0 else [0,1,2]
	for i in 3:
		var p=district.sites[order[i]]
		var node=stash(game,p,i,true)
		spots.append({"pos":p,"node":node,"kind":"objective","id":i,"done":false})
		var yaw=district.buildings[order[i]][3]
		var loc=p+(Vector2(-1.78 if i%2 else 1.78,1.47)*district.buildings[order[i]][4].footprint).rotated(-yaw)
		var kind=["weapon","supplies","survivor"][i]
		spots.append({"pos":loc,"node":stash(game,loc,i,false),"kind":kind,"id":i,"done":false})
	for i in 2:
		var p=District.street(14.5 if i else -14.5,5.1)
		# A bike or a yard module may already stand there.
		if game.arena.area:p=game.arena.area.crates[i]
		if game.arena.layout_version>=6:p=game.resolve(p,.42)
		if game.arena.area:
			# Pushed out of one post and into the next: look for free ground around it.
			for k in 40:
				var q=p+Vector2.from_angle(k*2.4)*.35*sqrt(k)
				if game.resolve(q,.62).distance_to(q)<.001:
					p=q
					break
		spots.append({"pos":p,"node":stash(game,p,i,false),"kind":"gear" if i else "part","id":i,"done":false})
	if game.arena.area:
		for v in game.arena.area.places:spots.append({"pos":v.pos,"node":stash(game,v.pos,spots.size()%3,false),"kind":v.kind,"id":spots.size(),"done":false})
	if game.mode=="expedition":
		for i in 3:spots[i*2].kind=["salvage","part","supplies"][i]
	else:relics.place(game,self)
	if preload("res://old/outposts.gd").LOT[zone]>=0:
		var cache=district.cache
		spots.append({"pos":cache,"node":stash(game,cache,0,false),"kind":"cache","id":preload("res://old/outposts.gd").WEAPON[zone],"done":false})
	for i in district.buildings.size():
		var lot=district.buildings[i][4]
		if not lot.has("address"):continue
		if game.arena.layout_version>=5:
			for side in ([-1,1] if lot.address in [4,18,23] else [0]):spots.append(Salvage.make(game,district.buildings[i],lot,side))
			continue
		var p=district.sites[i]
		spots.append({"pos":p,"node":stash(game,p,i%3,false),"kind":lot.loot,"id":lot.weapon,"done":false,"address":lot.address})
	for spot in spots:
		if spot.kind in ["weapon","cache"] and not spot.has("address"):preload("res://old/litter.gd").lay(spot.node,weapon_id() if spot.kind=="weapon" else spot.id,.746)
	target=spots[0].pos
	if zone==0:
		craft=Flight.new()
		game.level.add_child(craft)
		craft.construct(game)
		if entry:
			game.state="flight"
			game.player.visible=false
			craft.fly(game,0)
			return
		craft.park()
	game.land()

# Fences, sheds and shelves are dealt out by the seed and now and then close a
# corner. What lies in there moves to the nearest ground one can walk to.
# Boarded houses are shut on purpose.
const POCKET=420
func unseal(game):
	if game.walkable.is_empty():game.rebuild_navigation()
	for spot in spots:
		if game.op.front.lots.blocked(spot.get("address",-1)):continue
		if not free_way(game,spot.pos,1.33).is_empty():continue
		for k in 160:
			var q=spot.pos+Vector2.from_angle(k*2.4)*.8*sqrt(k)
			if not game.walkable.has(game.nav_cell(q)) or game.resolve(q,.62).distance_to(q)>.001:continue
			if spots.any(func(o):return o!=spot and o.pos.distance_to(q)<1.8):continue
			if free_way(game,q,.7).is_empty():continue
			spot.node.position+=Vector3(q.x-spot.pos.x,0,q.y-spot.pos.y)
			spot.pos=q
			break

# The cells around a point from which one gets away, empty in a pocket.
func free_way(game,p,far):
	var c=game.nav_cell(p)
	for x in range(-2,3):
		for y in range(-2,3):
			var from=c+Vector2i(x,y)
			if not game.walkable.has(from) or game.nav_point(from).distance_to(p)>far:continue
			var seen={from:true}
			var queue=[from]
			var i=0
			while i<queue.size() and queue.size()<POCKET:
				for next in game.links(queue[i]):
					if seen.has(next):continue
					seen[next]=true
					queue.append(next)
				i+=1
			if queue.size()>=POCKET:return queue
	return []

func stash(game,p,i,objective):
	var g=Geo.new()
	var color="d29c36" if objective else "426955"
	g.solid(Vector3(0,.331,0),Vector3(1.21,.588,.746),color)
	g.box(Vector3(0,.54,0),Vector3(1.25,.067,.769),"292e2a")
	g.box(Vector3(0,.66,0),Vector3(1.24,.172,.77),color)
	for x in [-.394,.394]:
		g.box(Vector3(x,.432,0),Vector3(.077,.684,.784),"3b352b")
		g.box(Vector3(x,.45,.411),Vector3(.141,.235,.067),"ac9e7e")
	if objective:
		g.box(Vector3(0,.458,.42),Vector3(.48,.176,.047),"ffdf77")
		g.rod(Vector3(.382,.71,.18),Vector3(.382,1.079,.18),.06,"654331")
		g.solid(Vector3(.382,1.126,.18),Vector3(.147,.174,.147),"fff290")
	elif i==1:
		g.box(Vector3(0,.76,0),Vector3(.414,.054,.134),"fff2e2")
		g.box(Vector3(0,.76,0),Vector3(.136,.052,.43),"fff2e2")
	var node=g.build(game.level)
	node.position=game.world(p,.068)
	return node

func say(game,text):
	message=text
	radio_time=4.25
	game.sound.play("radio")

func contact(game):
	say(game,COMMS[zone][0])
	if allies>0:companion(game)
	for i in (4 if zone==0 else 8+game.room):
		var p=Vector2.from_angle(i*2.4)*randf_range(9.7,15.4)
		game.spawn(1+i%5,p)
	if zone==0:
		game.drop(Vector2(3.5,-1.6),0)
		game.drop(Vector2(5.34,-2.91),5)
	game.spawn_wait=3.5
	game.pending=0

func companion(game):
	if field_medic:return
	escort=preload("res://old/companion.gd").new(9)
	escort_fire=0.
	field_medic=game.make_actor(0,game.resolve(game.flat(game.player)+Vector2(-.98,.75),.32))
	field_medic.scale=Vector3.ONE*.88
	field_medic.equip(0,[])
	field_medic.Wardrobe.outfit(field_medic,"a9")
	field_medic.torso.material_overlay=null

func objective():
	if stage<3:return TASKS[zone][stage]
	if guard_time<guard_goal:return "DEFEND THE SIGNAL"
	if boss_sent:return "ELIMINATE THE ALPHA"
	return "REACH THE EXIT"

func action_name():
	if not near:return ""
	if near.has("label"):return near.label
	match near.kind:
		"salvage":return "SALVAGE SCRAP"
		"relic":return Relics.NAMES[near.id]
		"cache":return "TAKE "+preload("res://old/weapons.gd").NAMES[near.id]
		"weapon":return "TAKE "+preload("res://old/weapons.gd").NAMES[weapon_id()]
		"gear":return "OPEN FIELD KIT"
		"supplies":return "TAKE SUPPLIES"
		"part":return "SEARCH CASE"
		"survivor":return "FREE SURVIVOR"
		"exit":return "BOARD RESCUE 12" if zone==11 else "LEAVE SECTOR"
	return objective()

func weapon_id():
	if preferred_gun:return preferred_gun
	return 2+(route_seed+zone*7)%(preload("res://old/weapons.gd").NAMES.size()-2)

func interact(game):
	if not near or game.state!="play":return
	var item=near
	near=null
	if item.get("done",false):return
	if item.kind=="grid":
		game.op.front.grid.cycle(game,item.address)
		return
	if item.kind=="graft":
		game.choose_graft(item.drop)
		return
	if item.kind=="bag":
		game.bag.touch(game,item.row)
		return
	if item.kind=="annex":
		game.arena.annex.interact(game,item)
		return
	if item.kind=="detour":
		game.arena.detour.interact(game)
		return
	if item.kind=="fixture":
		game.op.front.interact(game,item)
		return
	if item.kind=="op_event":
		game.op.director.interact(game)
		return
	if item.kind=="signal":
		game.expedition.interact(game)
		return
	if item.kind=="relic":
		relics.open(game)
		return
	if item.kind=="exit":
		game.release_controls()
		if zone==11:
			game.state="evac"
			craft=Flight.new()
			game.level.add_child(craft)
			craft.construct(game,true)
			for z in game.enemies:z.visible=false
			game.player.position=Vector3.ZERO
			craft.lift(game,0)
		else:game.shop()
		return
	item.done=true
	collected.append(spots.find(item))
	if item.has("address"):game.op.discover(game,"building",item.address)
	if item.kind=="building":
		item.node.visible=false
		Salvage.reward(game,item)
		game.sound.play("pickup")
		if not game.preview:game.checkpoint()
		return
	item.node.scale.y=.33
	if game.op.enabled:game.op.build.smart_loot(game)
	game.sound.play("pickup")
	match item.kind:
		"objective":
			stage+=1
			if stage==1 and not ITEMS[zone] in bag:bag.append(ITEMS[zone])
			say(game,COMMS[zone][stage])
			game.scrap+=4
			game.score+=120
			if stage==2 and zone in [3,4]:
				allies+=1
				companion(game)
			if stage==2 and zone==5:game.detonate(item.pos,3.4,144,false)
			if stage<3:
				target=spots[stage*2].pos
			else:
				target=Vector2.ZERO
				guard_goal=[0,9,8,7,10,10,11,12,9,14,17,20][zone]
				if relics.pass_used:guard_goal*=.5
				game.fx_field.defense=game.disc(target,SIGNAL_RADIUS,"88d9ff",.21)
				if zone==8:train_time=0
				if zone>=1:
					boss_sent=true
					game.spawn(7,District.street(-12.8,1.53))
				if zone in [1,6,9]:game.detonate(District.street(-11.5,5.42),5.3,173,true)
		"salvage":
			game.scrap+=12
			say(game,"+12 SCRAP")
		"weapon","cache":
			if game.op.enabled and game.op.Rules.active(game.op.s,game.op.Rules.SINGLE):
				game.scrap+=12
				say(game,"+12 SCRAP")
				if not game.preview:game.checkpoint()
				return
			if game.op.enabled:game.op.s.switches+=1
			if game.bag.on:
				game.scrap+=6
				say(game,"+6 SCRAP")
				if not game.preview:game.checkpoint()
				return
			game.primary=item.id if item.kind=="cache" else weapon_id()
			game.ammo[game.primary]=game.capacity(game.primary)
			game.switch_gun(game.primary)
			say(game,game.GUNS[game.primary]+"   /   "+game.Arms.INFO[game.primary])
		"supplies":
			game.heal(42)
			game.scrap+=8
			var added=1 if game.op.enabled and game.op.Rules.active(game.op.s,game.op.Rules.LIMITED) else 2
			game.tools+=added
			say(game,"FIELD SUPPLIES    +42 HP    +8 SCRAP" if game.bag.on else "FIELD SUPPLIES    +42 HP    +8 SCRAP    +%d TOOLS"%added)
		"survivor":
			allies+=1
			game.score+=420
			companion(game)
			say(game,"I'll cover you. The others will meet us at the airfield.")
		"gear":
			game.gear=(zone+route_seed+item.get("address",0))%10
			game.refresh_outfit()
			game.armor=maxi(game.armor,1)
			say(game,game.KIT[game.gear]+"   /   "+game.KIT_INFO[game.gear])
		"part":
			game.attach(5+(zone+route_seed+item.get("address",0))%7)
	if item.kind=="objective" and stage==3:
		spots.append({"kind":"exit","pos":Vector2.ZERO,"id":-1,"done":false})
	if item.kind=="objective":game.fx_field.stage_change(game)
	if not game.preview:game.checkpoint()

func save_into(data):
	data.merge({"zone":zone,"allies":allies,"bag":bag.duplicate(),"route_seed":route_seed,"visited":collected.duplicate(),"progress":stage,"boss":boss_sent,"held":guard_time,"pass_used":relics.pass_used,"energy":relics.energy,"camera_ready":relics.photo,"tape":relics.tape,"train":train_time})

func restore(game,data):
	if not data.has("visited"):return
	for i in data.visited:
		if i<0 or i>=spots.size():continue
		spots[i].done=true
		spots[i].node.scale.y=.33
		if spots[i].kind=="building":spots[i].node.visible=false
	collected=data.visited.duplicate()
	stage=data.progress
	relics.pass_used=data.get("pass_used",false)
	relics.photo=data.get("camera_ready",false)
	relics.energy=data.get("energy",0.)
	relics.tape=data.get("tape",false)
	train_time=data.get("train",-1.)
	if game.mode=="expedition":return
	if stage==3:
		guard_goal=[0,9,8,7,10,10,11,12,9,14,17,20][zone]
		if relics.pass_used:guard_goal*=.5
		guard_time=data.held
		boss_sent=data.boss
		if boss_sent:game.spawn(7,District.street(-12.8,1.53))
		game.fx_field.defense=game.disc(Vector2.ZERO,SIGNAL_RADIUS,"88d9ff",.21)
		spots.append({"kind":"exit","pos":Vector2.ZERO,"id":-1,"done":false})
		target=Vector2.ZERO
	else:target=spots[stage*2].pos
	game.fx_field.stage_change(game,true)
	say(game,COMMS[zone][stage])

func update(game,dt):
	clock+=dt
	relics.energy=maxf(0,relics.energy-dt)
	var p=game.flat(game.player)
	district.reveal(p,dt)
	radio_time=maxf(0,radio_time-dt)
	if craft:craft.exhaust(game,dt,false)
	if field_medic:
		var squad=game.op.team
		var enemy=escort.step(game,field_medic,dt,"survivor",false,squad.command,squad.anchor,squad.target)
		escort_fire-=dt*(1.6 if game.gear==6 else 1.)
		if enemy and escort_fire<=0:
			var origin=game.flat(field_medic)
			var aim=game.flat(enemy)
			if origin.distance_to(aim)<9. and escort.clear(game,origin,aim):
				escort_fire=maxf(.31,1.13-allies*.092)
				field_medic.stagger=.23
				game.beam(field_medic.position+Vector3.UP*1.22,enemy.position+Vector3.UP,.024,"faffaa",.089)
				game.damage(enemy,18,origin.direction_to(aim),false,false,"SURVIVOR")
	if game.mode=="expedition":
		find_near(game,p)
		game.expedition.update(game,dt)
		if game.op.enabled:game.offer_graft()
		return
	if zone==8 and train_time>=0:
		train_time+=dt
		for j in district.trains.size():
			var train=district.trains[j]
			train.visible=train_time>2.4 and train_time<6.2
			train.position=game.world(District.street((train_time-2.4)*17-22-j*6.77,3.6))
			if train.visible:
				game.blast(game.flat(train),2.4,135)
				if absf(p.dot(District.FORWARD.orthogonal())+3.6)<1.36 and absf((p-game.flat(train)).dot(District.FORWARD))<3:game.injure(23,"FREIGHT TRAIN",game.flat(train))
		if train_time>6.3:train_time=-1
	if stage==3:
		if guard_time<guard_goal and p.distance_to(target)<SIGNAL_RADIUS:
			guard_time=minf(guard_time+dt,guard_goal)
			if guard_time>=guard_goal:
				target=Vector2.ZERO
				if game.fx_field.defense:game.fx_field.defense.visible=false
				game.sound.play("pickup")
		if boss_sent and game.enemies.all(func(z):return z.kind!=7):
			boss_sent=false
			game.sound.play("start")
	find_near(game,p)
	game.spawn_wait-=dt
	if game.spawn_wait<=0 and game.enemies.size()<10+game.room*2 and (stage<3 or guard_time<guard_goal):
		var point=Vector2.from_angle(randf()*TAU)*15.6
		if point.distance_to(p)<8:point=-point
		game.spawn(8 if randf()<.119 else randi_range(1,6),point)
		game.spawn_wait=maxf(.49,1.8-game.room*.136) if stage<3 else .53


func find_near(game,p):
	near=null
	for item in spots:
		if game.convoy.driving or item.done or item.pos.distance_to(p)>1.74:continue
		if item.kind=="objective" and item.id!=stage:continue
		if item.kind=="exit" and (boss_sent or guard_time<guard_goal):continue
		if near==null or item.pos.distance_to(p)<near.pos.distance_to(p):near=item
