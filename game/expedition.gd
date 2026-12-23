extends RefCounted

const Horde=preload("res://horde.gd")
enum Phase { EXPLORATION, THREAT_ESCALATION, EXTRACTION_WARNING, EXTRACTION_PREPARATION,
	HORDE_ASSAULT, BOSS_ENCOUNTER, EXTRACTION_READY, ZONE_TRANSITION }
const OPEN=30.
const PRESSURE=120.
const WARNING=150.
const FORCED=180.
const PREP=15.
const SURGE=45.
const ALPHA=75.
const BONUS=25
const RANGE=2.35
const STATION=Vector2.ZERO
const KEYS=["phase","explored","battle","automatic","rewarded","surge","arrival"]
var phase=Phase.EXPLORATION
var explored=0.
var battle=0.
var automatic=false
var rewarded=false
var surge=false
var arrival=0.
var horde=Horde.new()
var evac=preload("res://evac.gd").new()
var restoring=false
var deadline=FORCED
var dirty=false
var next_save=15.

func enter(game):
	game.pending=0
	evac.setup(game)
	if game.arena.region>=0:deadline=[195.,245.,285.,330.][game.room]
	if game.story.allies>0:game.story.companion(game)
	if restoring:return
	if game.op.enabled:game.op.enter(game)
	if phase==Phase.ZONE_TRANSITION:
		game.story.say(game,"Last Fill reached. Your loadout made it through.")
		return
	horde.rng.seed=game.run_seed
	game.story.say(game,"Search the buildings or call for extraction at the relay.")
	game.drop(Vector2(3.5,-1.6),0)
	game.drop(Vector2(5.34,-2.91),5)
	for i in 4:horde.ambient(game,4.,0)
	if not game.preview and game.room==0:game.checkpoint()

func available():
	return phase<=Phase.EXTRACTION_WARNING and explored>=OPEN

func interact(game):
	if game.convoy.driving or game.flat(game.player).distance_to(evac.destination(game))>RANGE:return
	if available():
		prepare(game,false)
	elif phase==Phase.EXTRACTION_READY:
		if game.op.enabled:game.op.leave(game)
		else:transition(game)
	elif phase==Phase.ZONE_TRANSITION and arrival>=2.:
		game.finish(true)

func prepare(game,forced):
	if phase>Phase.EXTRACTION_WARNING:return
	evac.start(game,forced)
	if game.op.enabled:game.op.prepare(game)
	automatic=forced
	phase=Phase.EXTRACTION_PREPARATION
	game.story.near=null
	if game.arena.region>=0 or horde.lane<0 or horde.point(game,horde.lane)==null:horde.choose(game)
	horde.cooldown=0.
	game.story.say(game,"Time's up! Fight from anywhere." if forced else "Signal sent. Choose your ground.")
	if horde.lane>=0:game.sound.warning("howl",horde.entry(horde.lane)-game.flat(game.player))
	dirty=true

func explore(game,dt):
	var prev=explored
	explored=minf(deadline,explored+dt)
	if explored>=deadline:
		prepare(game,true)
		return
	if phase>Phase.EXPLORATION and horde.lane<0 and horde.cooldown<=0.:horde.choose(game)
	if prev<OPEN and explored>=OPEN:
		game.story.say(game,"Relay online. Return to call for extraction.")
		dirty=true
	if explored>=deadline-(FORCED-WARNING) and phase<Phase.EXTRACTION_WARNING:
		phase=Phase.EXTRACTION_WARNING
		game.story.say(game,"Forced extraction in 30 seconds!")
		dirty=true
	elif explored>=deadline*PRESSURE/FORCED and phase<Phase.THREAT_ESCALATION:
		phase=Phase.THREAT_ESCALATION
		horde.choose(game)
		game.story.say(game,"More infected on the road. Watch the red arrow.")
		dirty=true
	if not game.op.enabled or game.op.director.stage!=3:horde.ambient(game,dt,phase)

func fight(game,dt):
	battle+=dt
	if battle<PREP:
		if horde.lane<0 and int(battle)>int(battle-dt):horde.choose(game)
		return
	if phase==Phase.EXTRACTION_PREPARATION:
		phase=Phase.HORDE_ASSAULT
		game.story.say(game,"Contact! Hold them off.")
		if horde.lane>=0:game.sound.warning("howl",horde.entry(horde.lane)-game.flat(game.player))
		dirty=true
	if not surge and battle>=SURGE:
		surge=true
		game.story.say(game,"Second wave! Heavy infected inbound.")
		dirty=true
	var due=battle>=ALPHA and horde.issued==Horde.TOTAL and horde.cleared>=Horde.QUOTA
	if horde.wave(game,dt,surge,due):
		phase=Phase.BOSS_ENCOUNTER
		game.story.say(game,"Alpha inbound. Take it down!")
		if horde.lane>=0:game.sound.warning("howl",horde.entry(horde.lane)-game.flat(game.player))
		dirty=true

func defeated(game,z):
	if z.has_meta("assault"):horde.cleared+=1
	if game.op.enabled:game.op.fallen(game,z)
	if phase!=Phase.BOSS_ENCOUNTER or z!=game.current_boss or rewarded:return
	rewarded=true
	phase=Phase.EXTRACTION_READY
	game.scrap+=BONUS
	game.story.say(game,"Relay clear!    +%d SCRAP"%BONUS)
	game.sound.play("start")
	# Finish the damage chain before serializing the arena.
	dirty=true

func update(game,dt):
	if game.story.near and game.story.near.kind=="signal":game.story.near=null
	if game.op.enabled:game.op.update(game,dt)
	if game.drill.profile:return
	if phase<=Phase.EXTRACTION_WARNING:explore(game,dt)
	elif phase<=Phase.HORDE_ASSAULT:fight(game,dt)
	elif phase==Phase.BOSS_ENCOUNTER:battle+=dt
	elif phase==Phase.ZONE_TRANSITION:arrival+=dt
	evac.advance(game,dt)
	if not game.convoy.driving and game.flat(game.player).distance_to(evac.destination(game))<=RANGE:
		var action=""
		if available():
			var kind=evac.contracts[evac.nearest(game.flat(game.player))]
			action="FIELD EVAC   /   "+evac.NAMES[kind] if kind else "CALL EXTRACTION"
		elif phase==Phase.EXTRACTION_READY:
			action="TRAVEL TO LAST FILL"
			if game.op.enabled:action="EXTRACT" if game.op.s.endless else ("DECIDE" if game.room==3 else "CHOOSE ROUTE")
		elif phase==Phase.ZONE_TRANSITION and arrival>=2.:action="FINISH PREVIEW"
		if action:game.story.near={"kind":"signal","label":action}
	next_save-=dt
	if dirty or next_save<=0.:
		dirty=false
		next_save=15.
		if not game.preview and game.player.health>0:game.checkpoint()

func transition(game):
	phase=Phase.ZONE_TRANSITION
	var ammo=game.ammo.duplicate()
	var gun=game.gun
	var armor=game.armor
	game.room=1
	game.story.zone=1
	var stats=game.fx_field.stats.duplicate()
	game.begin(game.player.health)
	game.fx_field.stats=stats
	game.armor=armor
	game.ammo=ammo
	game.gun=gun
	game.player.equip(gun,game.parts)
	if not game.preview:game.checkpoint()

func save_into(game,data):
	var record={"horde":horde.pack(),"foes":[],"loot":[],"combat":{}}
	for key in KEYS:record[key]=get(key)
	for key in ["gun","reload_time","shot_time","dash_wait","tool_wait","heat","run_time","aim","hurt","previous_weapon","stowed","selected","pending_part"]:
		record.combat[key]=game.get(key)
	for z in game.enemies:
		var foe={"kind":z.kind,"variant":z.mutation,"pos":game.flat(z),"wave":z.has_meta("assault"),"skin":z.get_meta("boss",-1),"stats":{}}
		for key in ["health","vitality","cooldown","variant_timer","crippled","injured_arm","lost_leg","shield","poison","frozen","burning","bleed","primed","focus_point","rush"]:
			foe.stats[key]=z.get(key)
		foe.arms=z.arms.map(func(arm):return arm.visible)
		record.foes.append(foe)
	for d in game.drops:record.loot.append([d[0],d[1],d[4]])
	record.traps=[]
	for field in game.traps:
		var values=field.duplicate()
		values.erase("model")
		record.traps.append(values)
	record.acid=game.pools.map(func(p):return [p[0],p[1],p[4],p[5] if p.size()>5 else ""])
	record.delayed=[]
	for event in game.incidents:
		match event[1]:
			"blast","fuel":record.delayed.append(event.duplicate())
			"volley":record.delayed.append([event[0],"volley",event[3],event[4],event[5],event[7],event[8] if event.size()>8 else ""])
			"barrel":record.delayed.append([event[0],"barrel",event[2][0],event[3] if event.size()>3 else ""])
			"shell":record.delayed.append([event[0],"shell",event[3],event[4],event[5],event[6],event[8]])
			"echo":
				var index=game.enemies.find(event[2])
				if index>=0:record.delayed.append([event[0],"echo",index,event[3]])
	if game.arena.region>=0:record.evac=evac.s.duplicate(true)
	data.expedition=record

func restore(game,data):
	var record=data.expedition
	for key in KEYS:set(key,record[key])
	horde.unpack(record.horde)
	if record.has("evac"):
		evac.s=record.evac.duplicate(true)
		evac.visual(game)
	game.armor=data.armor
	for key in record.combat:game.set(key,record.combat[key])
	game.player.equip(game.gun,game.parts)
	for foe in record.foes:
		game.spawn(foe.kind,foe.pos,foe.variant,true,foe.get("skin",-1))
		var z=game.enemies.back()
		for key in foe.stats:z.set(key,foe.stats[key])
		if z.plate and z.shield<=0:z.plate.visible=false
		for i in foe.arms.size():z.arms[i].visible=foe.arms[i]
		if z.lost_leg>=0:z.calves[z.lost_leg].visible=false
		if foe.wave:z.set_meta("assault",true)
	for d in record.loot:
		game.drop(d[0],d[1])
		game.drops.back()[4]=d[2]
	for field in record.traps:
		if field.has("tint"):
			game.place_tool(field.kind,field.pos,field.radius,field.tint,field.heading,field.life,field.wait)
		else:
			var fire=field.duplicate()
			fire.model=game.disc(fire.pos,fire.radius,"aee63c",.21)
			game.traps.append(fire)
	for p in record.acid:
		game.pools.append([p[0],p[1],game.disc(p[1],1.96,"bcf945",.31),game.object("abef38"),p[2],p[3] if p.size()>3 else ""])
	for event in record.delayed:
		match event[1]:
			"blast","fuel":game.incidents.append(event.duplicate())
			"volley":
				var tint=event[5] if game.blood else "efa849"
				game.Feral.launch_volley(game,event[2],event[3],event[4],event[0],tint,event[6])
			"barrel":
				for barrel in game.arena.barrels:
					if barrel[0].distance_to(event[2])<.001:
						barrel.append(true)
						game.incidents.append([event[0],"barrel",barrel,event[3] if event.size()>3 else ""])
						break
			"shell":
				game.lob(event[2],event[3],event[4],event[5],event[6] if event.size()>6 else "BLAST")
				game.incidents.back()[0]=event[0]
			"echo":game.incidents.append([event[0],"echo",game.enemies[event[2]],event[3]])
	if game.pending_part>=0:
		game.previous_state="play"
		game.state="parts"
	restoring=false

func objective():
	match phase:
		Phase.EXPLORATION:return "RELAY ONLINE" if available() else "EXPLORE"
		Phase.THREAT_ESCALATION:return "THREAT RISING"
		Phase.EXTRACTION_WARNING:return "FORCED EXTRACTION"
		Phase.EXTRACTION_PREPARATION:return "PREPARE"
		Phase.HORDE_ASSAULT:return "SECOND WAVE" if surge else "FIRST WAVE"
		Phase.BOSS_ENCOUNTER:return "ELIMINATE THE ALPHA"
		Phase.EXTRACTION_READY:return "RETURN TO RELAY"
	return "LAST FILL REACHED"
