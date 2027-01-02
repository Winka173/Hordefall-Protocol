extends RefCounted

const Horde=preload("res://old/horde.gd")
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
# Share of the zone clock at which waiting starts to strengthen the extraction.
# The last level only applies when the clock runs out.
const HEAT=[.4,.7,1.]
const OPENS=[90.,75.,80.,90.]
# Quiet between the last of the assault and the alpha: reload, collect, breathe.
const LULL=22.
const LEVEL=["","I","II","III"]
const RANGE=2.35
const STATION=Vector2.ZERO
const KEYS=["phase","explored","battle","automatic","rewarded","surge","arrival","heat","lull"]
var phase=Phase.EXPLORATION
var stranded=0.
var explored=0.
var battle=0.
var automatic=false
var rewarded=false
var surge=false
var arrival=0.
var horde=Horde.new()
var evac=preload("res://old/evac.gd").new()
var beat=preload("res://old/rhythm.gd").new()
var first=preload("res://old/first_run.gd").new()
var restoring=false
var deadline=FORCED
var dirty=false
var opens=OPEN
var heat=0
var lull=-1.
var next_save=15.

func enter(game):
	game.pending=0
	evac.setup(game)
	if game.arena.region>=0:
		deadline=[240.,255.,290.,330.][game.room]
		# A wide region takes longer to look through
		if game.arena.area:deadline*=1.25
		opens=OPENS[game.room]
	if game.story.allies>0:game.story.companion(game)
	if restoring:return
	if game.op.enabled:game.op.enter(game)
	if phase==Phase.ZONE_TRANSITION:
		game.story.say(game,"Last Fill reached. Your loadout made it through.")
		return
	horde.rng.seed=game.run_seed
	game.story.say(game,"Search the buildings or call for extraction at the relay.")
	if not game.bag.on:
		var from=game.arena.area.start_point() if game.arena.area else Vector2.ZERO
		game.drop(from+Vector2(3.5,-1.6),0)
		game.drop(from+Vector2(5.34,-2.91),5)
	if not first.begin(game):
		for i in 4:horde.ambient(game,4.,0)
	if not game.preview and game.room==0:game.checkpoint()

func available():
	return phase<=Phase.EXTRACTION_WARNING and explored>=opens

func interact(game):
	if game.convoy.driving or game.flat(game.player).distance_to(evac.destination(game))>RANGE:return
	if phase==Phase.EXTRACTION_READY and jammed(game):return
	if available():
		prepare(game,false)
	elif phase==Phase.EXTRACTION_READY:
		if game.op.enabled:game.op.leave(game)
		else:transition(game)
	elif phase==Phase.ZONE_TRANSITION and arrival>=2.:
		game.finish(true)

# The Signal Eater holds the relay for a few seconds at most.
func jammed(game):return game.op.enabled and game.op.threat.alpha.moves.jam>0.

func prepare(game,forced):
	if phase>Phase.EXTRACTION_WARNING:return
	evac.start(game,forced)
	if game.op.enabled:game.op.prepare(game)
	automatic=forced
	if game.op.enabled and game.arena.region>=0:horde.muster(game.room,heat+2*int(game.op.s.danger>=8),game.bag.on)
	beat.choose(game,forced)
	phase=Phase.EXTRACTION_PREPARATION
	game.story.near=null
	if game.arena.region>=0 or horde.lane<0 or horde.point(game,horde.lane)==null:horde.choose(game)
	horde.cooldown=0.
	if not beat.live():game.story.say(game,"Time's up! Fight from anywhere." if forced else "Signal sent. Choose your ground.")
	if horde.lane>=0:game.sound.warning("howl",horde.entry(horde.lane)-game.flat(game.player))
	dirty=true

func explore(game,dt):
	var prev=explored
	explored=minf(deadline,explored+dt)
	if game.op.enabled and heat<HEAT.size() and explored>=deadline*HEAT[heat]:
		heat+=1
		dirty=true
		if heat<HEAT.size():game.story.say(game,"THREAT %s    /    THE EXTRACTION HORDE GROWS"%LEVEL[heat])
	if explored>=deadline:
		prepare(game,true)
		return
	if phase>Phase.EXPLORATION and horde.lane<0 and horde.cooldown<=0.:horde.choose(game)
	if prev<opens and explored>=opens:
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
	first.tick(game,dt)
	if (not game.op.enabled or game.op.director.stage!=3) and not first.hold(game):horde.ambient(game,dt,phase)

func fight(game,dt):
	battle+=dt
	if battle<PREP:
		if horde.lane<0 and int(battle)>int(battle-dt):horde.choose(game)
		return
	if phase==Phase.EXTRACTION_PREPARATION:
		phase=Phase.HORDE_ASSAULT
		if not beat.live():game.story.say(game,"Contact! Hold them off.")
		if horde.lane>=0:game.sound.warning("howl",horde.entry(horde.lane)-game.flat(game.player))
		dirty=true
	if not surge and battle>=SURGE:
		surge=true
		if not beat.live():game.story.say(game,"Second wave! Heavy infected inbound.")
		dirty=true
	settle(game,dt)
	var early=beat.early(game)
	var due=battle>=ALPHA and horde.issued>=horde.total and horde.cleared>=horde.quota and not beat.gate()
	if due and not early and game.bag.on:
		if lull<0.:
			lull=LULL
			game.story.say(game,"The road is quiet. The Alpha is on its way.")
			dirty=true
		lull=maxf(0.,lull-dt)
		if lull>0.:return
	if not due and not early and beat.quiet(game):return
	if horde.wave(game,dt,surge,due or early):
		phase=Phase.BOSS_ENCOUNTER
		if game.op.enabled and not game.bag.on:game.op.build.train(game)
		game.story.say(game,"Alpha inbound. Take it down!")
		if horde.lane>=0:game.sound.warning("howl",horde.entry(horde.lane)-game.flat(game.player))
		dirty=true

# Everyone has been sent and nobody of the assault is left standing. A foe that
# left the field without a kill must never keep the alpha away.
func settle(game,dt):
	if horde.issued<horde.total or horde.cleared>=horde.quota or not game.op.tactics.s.tunnels.is_empty() or game.enemies.any(func(z):return z.has_meta("assault") and z.health>0):
		stranded=0.
		return
	stranded+=dt
	if stranded<3.:return
	stranded=0.
	horde.cleared=horde.quota
	dirty=true

func defeated(game,z):
	if z.has_meta("assault"):horde.cleared+=1
	if game.op.enabled:game.op.fallen(game,z)
	# A hunted alpha may take over current_boss. Only the main one opens the exit.
	if phase!=Phase.BOSS_ENCOUNTER or z.kind!=7 or z.has_meta("incursion"):return
	clear(game)

func clear(game):
	if rewarded:return
	rewarded=true
	beat.slain(game)
	phase=Phase.EXTRACTION_READY
	var pay=10 if game.bag.on else BONUS+heat*6
	game.scrap+=pay
	game.story.say(game,"Relay clear!    +%d SCRAP"%pay)
	game.sound.play("start")
	# Finish the damage chain before serializing the arena.
	dirty=true

func update(game,dt):
	if game.story.near and game.story.near.kind=="signal":game.story.near=null
	if game.op.enabled:game.op.update(game,dt)
	if game.drill.profile:return
	if phase<=Phase.EXTRACTION_WARNING:explore(game,dt)
	elif phase<=Phase.HORDE_ASSAULT:fight(game,dt)
	elif phase==Phase.BOSS_ENCOUNTER:
		battle+=dt
		# Never leave the exit shut with no alpha to fight, as older saves can.
		if game.enemies.any(func(z):return z.kind==7 and z.health>0 and not z.has_meta("incursion")):stranded=0.
		else:
			stranded+=dt
			if stranded>3.:clear(game)
	elif phase==Phase.ZONE_TRANSITION:arrival+=dt
	beat.tick(game,dt)
	evac.advance(game,dt)
	if not game.convoy.driving and game.flat(game.player).distance_to(evac.destination(game))<=RANGE:
		var action=""
		if available():
			var kind=evac.contracts[evac.nearest(game.flat(game.player))]
			action="FIELD EVAC   /   "+evac.NAMES[kind] if kind else "CALL EXTRACTION"
		elif phase==Phase.EXTRACTION_READY:
			action="TRAVEL TO LAST FILL"
			var below=preload("res://old/underground.gd").at(game.arena)
			if game.op.enabled:action=("EXTRACT" if game.op.s.evac_in==0. else (("FREIGHT LIFT" if below else "HELICOPTER")+"    %d s"%ceili(game.op.s.evac_in) if game.op.s.evac_in>0. else ("CALL THE LIFT" if below else "CALL HELICOPTER"))) if game.op.s.endless else ("DECIDE" if game.room==3 else "CHOOSE ROUTE")
		elif phase==Phase.ZONE_TRANSITION and arrival>=2.:action="FINISH PREVIEW"
		if phase==Phase.EXTRACTION_READY and jammed(game):action="SIGNAL JAMMED    /    %d s"%ceili(game.op.threat.alpha.moves.jam)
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
		foe.lost=z.lost.duplicate()
		if z.has_meta("look"):foe.look=z.get_meta("look")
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
	if game.arena.region>=0:
		record.evac=evac.s.duplicate(true)
		record.beat=beat.pack()
	data.expedition=record

func restore(game,data):
	var record=data.expedition
	for key in KEYS:set(key,record.get(key,get(key)))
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
		if foe.has("look"):z.set_meta("look",foe.look)
		if z.plate and z.shield<=0:z.plate.visible=false
		for i in foe.arms.size():z.arms[i].visible=foe.arms[i]
		if z.lost_leg>=0:z.calves[z.lost_leg].visible=false
		game.feel.sever.recall(z,foe)
		if foe.wave:z.set_meta("assault",true)
	for d in record.loot:
		var lying=game.drops.size()
		game.drop(d[0],d[1])
		if game.drops.size()>lying:game.drops.back()[4]=d[2]
	for field in record.traps:
		if field.has("tint"):
			game.place_tool(field.kind,field.pos,field.radius,field.tint,field.heading,field.life,field.wait)
		else:
			var fire=field.duplicate()
			fire.model=game.disc(fire.pos,fire.radius,"aee63c",.21,"pool")
			game.traps.append(fire)
	for p in record.acid:
		var pool=[p[0],p[1],null,game.object("abef38"),p[2],p[3] if p.size()>3 else ""]
		pool[2]=game.op.threat.alpha.Mark.pool(game,pool)
		game.pools.append(pool)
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
	beat.restore(game,record.get("beat",{}))
	first.restore(game)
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
