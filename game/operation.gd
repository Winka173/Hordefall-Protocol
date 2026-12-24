extends RefCounted
const Routes=preload("res://routes.gd")
const C=preload("res://catalog.gd")
const Events=preload("res://events.gd")
const Squad=preload("res://squad.gd")
const Threat=preload("res://threat.gd")
const Focus=preload("res://focus.gd")
const Skills=preload("res://skills.gd")
const FORMS=[2,2,3,1,3,4,6,1,7,8,2,9,0,5,9,6,10,5,10,4,4,3,9,6,4,8,2,4,7,11]
const Rules=preload("res://protocols.gd")
const CONDITIONS=Rules.NAMES
var review=preload("res://battle_log.gd").new()
var enabled=false
var build=Skills.new()
var team=Squad.new()
var front=preload("res://front.gd").new()
var director=Events.new()
var threat=Threat.new()
var military=preload("res://reinforcement.gd").new()
var departure=preload("res://departure.gd").new()
var gunship=preload("res://gunship.gd").new()
var rng=RandomNumberGenerator.new()
var dt=0.
var loot_rng=RandomNumberGenerator.new()

func stream(game,salt):
	return Routes.stream(game.run_seed,game.room,s.map,salt)

var transfer=[]
var s={"unpaid":0,"regional":false,"preference":0,"blueprint":0,"order":false,"rolls":0,"caches":0,"interventions":0,"next_patrol":22.,"utility":0,"wound":0.,"wound_owner":"","sources":{},"breaks":0,"version":1,"air_calls":0,"start_gun":1,"invaded":false,"retry":0.,"shuffle_at":28.,"switches":0,"support_count":0,"won_at":0,"damage_taken":0,"map":12,"zones":[12],"route":[],"danger":0,"condition":0,"boss":2,"horde":0,"calls":0,"support":0,"events":0,"rescued":0,"defense":false,"thinned":false,"risk":0,"scan":0.,"slow":0.,"smoke":0.,"boss_adds":0,"elite":0,"bosses":0,"cleared":0,"won":false,"endless":false,"tier":0,"overtime":0.,"next_alpha":45.,"next_event":30.,"paid":false,"rerolls":1,"recover":0.,"next_supply":35.,"stage":"","reward":0,"seen":[],"mutations":0,"cool":0.,"code":0,"job":0,"seeded":0}
static func account():
	return {"encounters":{},"credits":0,"samples":0,"classes":[0,1,2,3,4,5],"danger":0,"mastery":{},"service":{},"uniforms":{},"research":[],"codex":[],"history":[],"wins":0,"best":0,"marks":[]}

func setup(game,data):
	enabled=data.has("protocol") or game.launching
	if not enabled:return
	if data.has("protocol"):
		var record=data.protocol
		review.restore(record)
		s.merge(record.s.duplicate(true),true)
		build.s.merge(record.skills.duplicate(true),true)
		build.job=s.job
		rng.state=record.rng
	else:
		s.regional=true
		s.version=preload("res://region.gd").VERSION
		s.job=game.job
		s.preference=game.desk.preference
		if game.desk.blueprint in Focus.plans(game):s.blueprint=game.desk.blueprint
		build.job=s.job
		s.danger=game.danger
		s.condition=game.condition
		s.seeded=game.run_seed
		rng.seed=game.run_seed+527
		build.s.family=[0,0,1,2,0,3,2,0,2,3,3,1,1,1,2,0][s.job]
		s.rerolls+=int(0 in game.account.research)
	game.pilot=0
	threat.configure(game)

func discover(game,group,id):
	if game.drill.profile:return
	var label=group+"."+str(id)
	if not label in s.seen:s.seen.append(label)
	if label in game.account.codex:return
	game.account.codex.append(label)
	var lab=preload("res://research.gd")
	for n in lab.PROOF.size():
		if group==lab.PROOF[n] and lab.progress(game.account,n+6)==lab.NEED[n]:
			game.notify_player("BLUEPRINT    /    "+lab.NAMES[n+6])

func enter(game):
	threat.configure(game)
	if game.expedition.restoring:return
	front.make(game)
	if transfer:team.restore(game,transfer,true)
	transfer=[]
	if build.job==2 and team.units.is_empty():team.add(game,1,build.s.subtype,Vector2(1,0),-1.,"class")
	if Rules.active(s,Rules.DARK):game.dark_time=game.expedition.deadline+180.
	discover(game,"map",s.map)
	if s.map==12:
		director.make(game,[0,1,16])
	else:
		var radio=stream(game,527)
		var combat=director.GROUPS[0]+director.GROUPS[3]+director.GROUPS[4]+director.GROUPS[6]+director.GROUPS[8]+director.GROUPS[10]+director.GROUPS[11]
		var aid=director.GROUPS[1]+director.GROUPS[5]
		if s.condition!=Rules.ISOLATED:aid+=director.GROUPS[9]
		var supply=director.GROUPS[2]+director.GROUPS[7]
		var jobs=[]
		for group in [combat,aid,supply]:jobs.append(group[radio.randi_range(0,group.size()-1)])
		director.make(game,jobs)
	# Keep all three existing ground-floor sites accessible, randomize loot separately.
	loot_rng=stream(game,811)
	game.story.route_seed=loot_rng.randi_range(10000,99999)
	for i in 3:
		var j=loot_rng.randi_range(i,2)
		var temp=game.story.spots[2*i].kind
		game.story.spots[2*i].kind=game.story.spots[2*j].kind
		game.story.spots[2*j].kind=temp
	if game.room>0:build.loot(game,Routes.reward(s.map,s.regional))

func save_into(game,data):
	var enemies=[]
	for z in game.enemies:
		var meta={}
		for key in ["type_id","reinforcement","core_hp","boss","elite","ability","weight","incursion","guard_gun","mirror","summons","alpha_state","haste","nest","objective","strains","heal_left","veil","phase_step","adapt_time","sleep","salvo"]:
			if z.has_meta(key):meta[key]=z.get_meta(key)
		enemies.append([meta.duplicate(true),z.stride])
	data.protocol={"review":review.data.duplicate(true),"sounds":threat.sounds.duplicate(true),"field_sites":front.pack(),"patrol":military.s.duplicate(true),"shared":threat.alpha.shared,"s":s.duplicate(true),"skills":build.s.duplicate(true),"team":team.pack(game),"jobs":director.pack(),"loot_rng":loot_rng.state,"rng":rng.state,"types":enemies,"flank":[threat.second,threat.alert,threat.ambush.duplicate(true)],"alerts":threat.pending.map(func(a):return a.slice(0,5)+[a[6]]),"spots":game.story.spots.map(func(item):return item.kind),"dark":game.dark_time}

	if is_instance_valid(gunship.chopper):data.protocol.gunship=gunship.s.duplicate(true)

func restore(game,data):
	threat.configure(game)
	var r=data.protocol
	threat.sounds=r.get("sounds",[]).duplicate(true)
	loot_rng.state=r.get("loot_rng",r.rng)
	if r.has("gunship"):gunship.launch(game,r.gunship)
	if r.get("patrol",{}):
		military.s=r.patrol.duplicate(true)
		military.build(game)
	for i in game.story.spots.size():game.story.spots[i].kind=r.spots[i]
	for i in r.types.size():
		var z=game.enemies[i]
		z.stride=r.types[i][1]
		for key in r.types[i][0]:z.set_meta(key,r.types[i][0][key])
		if z.has_meta("elite"):threat.Strains.mark(z,threat.Strains.list(z),true)
		if z.has_meta("type_id") and not z.has_meta("boss"):threat.Specimens.mount(z,z.get_meta("type_id"),true)
		if z.has_meta("boss"):threat.alpha.bind(z)
		if z.has_meta("nest"):threat.alpha.nest_mesh(z)
	threat.alpha.shared=r.get("shared",0.)
	team.restore(game,r.team)
	if front.sectors:front.assess(game)
	director.restore(game,r.jobs)
	threat.second=r.flank[0]
	threat.alert=r.flank[1]
	if r.flank.size()>2:threat.ambush=r.flank[2].duplicate(true)
	for a in r.alerts:threat.add_alert(game,a[1],a[2],a[3],a[0],a[4],a[5] if a.size()>5 else "")
	game.dark_time=r.dark
	if s.stage:panel(game,s.stage)

func panel(game,which):
	game.release_controls()
	game.focus=0
	game.state=which
	game.hud.actions.clear()

func support(game,id):
	if s.condition==Rules.ISOLATED:return
	s.support_count+=1
	if id in [0,2,11]:s.air_calls+=1
	var p=game.flat(game.player)
	match id:
		0,11:
			if not game.convoy.run:
				game.convoy.launch(game,(p+game.aim*7.).limit_length(game.world_limit-4.),game.aim.orthogonal(),0.)
				if game.convoy.bombing and game.sound.effects:game.convoy.bombing.play()
			if id==11:team.soldier(game,2,p+Vector2.ONE,48.)

		2:gunship.launch(game)
		1:
			for i in 4:game.lob(p,p+game.aim*6.+game.aim.orthogonal()*(i-1.5)*2.,145,.76+i*.33)
		3:
			game.tools+=2
			build.loot(game,rng.randi_range(0,7))
		4:
			for i in 2:team.soldier(game,(game.run_seed+game.room*4+i+s.support_count*2)%18,p+Vector2.from_angle(i*PI),48.)
		5:game.player.health=minf(120.,game.player.health+65)
		6:team.add(game,0,build.s.subtype%12,p+game.aim*2.,25.,"military")
		7:s.scan=27.
		8:game.armor+=3
		9:s.smoke=9.
		10:
			s.thinned=true
			game.blast(p,6.,87)
	game.sound.play("radio")
	game.notify_player(C.SUPPORT[id][0].to_upper())

func request_support(game):
	if s.condition==Rules.ISOLATED or s.calls<=0 or s.cool>0 or game.state!="play" or military.busy(game):return
	s.calls-=1
	s.cool=9.
	support(game,s.support)

func prepare(game):
	threat.noise(game.expedition.evac.s.pos,"signal",21.,4.,3.5)
	director.withdraw(game)
	if s.condition==Rules.STAND:s.risk+=3
	s.boss_adds=2+game.room
	if s.defense:team.add(game,0,0,game.expedition.evac.s.pos+Vector2(-1.4,1.3),85.,"military")
	if game.room==3:s.calls+=1

func fallen(game,z):
	threat.Specimens.record(game,z,true)
	if z.has_meta("type_id"):review.add("kills",z.get_meta("type_id"))
	if z.has_meta("alpha_state"):threat.alpha.cleanup(z)
	Rules.on_kill(game,z)
	director.kill(game,z)
	if not Threat.eligible(z):
		s.unpaid+=1
		return
	build.on_kill(game,z)
	if z.has_meta("elite"):
		s.elite+=1
		for mod in threat.Strains.list(z):discover(game,"elite",mod)
		if z.get_meta("elite")==24:
			for side in [-1,1]:threat.spawn(game,game.flat(z)+Vector2(.62*side,0.),0,false,9,-1,"split")
		if z.get_meta("elite") in [5,19]:threat.add_alert(game,game.flat(z),"breach",2.45,1.6,12,game.attack_id(z))
	if z.has_meta("incursion"):
		discover(game,"boss",z.get_meta("boss"))
		if game.current_boss==z:
			game.current_boss=null
			for foe in game.enemies:
				if foe.kind==7:game.current_boss=foe
	if z.kind==7 and not z.has_meta("incursion"):
		s.bosses+=1
		discover(game,"boss",z.get_meta("boss",s.boss))
		build.loot(game,(s.map+s.bosses)%8)
		if not s.endless:s.cleared+=1
		if game.room==3 and not s.won:
			s.won=true
			s.won_at=int(game.run_time_total)
			game.account.wins+=1
			game.account.danger=maxi(game.account.danger,mini(10,s.danger+1))
			if not s.job in game.account.marks:game.account.marks.append(s.job)
			game.unlock("DAWN FIELD")
		if s.endless:
			s.calls+=1
			if z==game.current_boss:
				for other in game.enemies:
					if other.kind==7:game.current_boss=other

func leave(game):
	if s.endless:
		departure.start(game,-1)
		return
	if game.room==3:
		s.stage="decision"
	else:
		s.stage="paths"
		if game.room==2:s.route=[29]
		elif not s.route:
			var route_rng=stream(game,1337)
			var choices=(Routes.EARLY if game.room==0 else Routes.LATE).duplicate()
			while s.route.size()<2:
				var id=choices.pop_at(route_rng.randi_range(0,choices.size()-1))
				if s.route and FORMS[s.route[0]]==FORMS[id]:continue
				s.route.append(id)
	panel(game,s.stage)
	if not game.preview:game.checkpoint()

func travel(game,i):
	if s.stage!="paths" or i<0 or i>=s.route.size():return
	transfer=team.pack(game,true)
	s.stage=""
	s.wound=0.
	s.wound_owner=""
	s.map=s.route[i]
	s.zones.append(s.map)
	s.route=[]
	s.risk=0
	s.shuffle_at=28.
	s.invaded=false
	s.defense=false
	s.thinned=false
	var pair=Routes.encounter(game.run_seed,game.room+1,s.map,s.regional)
	s.horde=pair[0]
	s.boss=pair[1]
	build.s.cool=0.
	var keep=[game.ammo.duplicate(),game.armor,game.gun]
	game.room+=1
	game.story.zone=FORMS[s.map]
	game.expedition=game.Expedition.new()
	team=Squad.new()
	gunship=preload("res://gunship.gd").new()
	military=preload("res://reinforcement.gd").new()
	director=Events.new()
	threat=Threat.new()
	game.begin(game.player.health)
	game.ammo=keep[0]
	game.armor=keep[1]
	game.gun=keep[2]
	game.player.equip(game.gun,game.parts)
	if not game.preview:game.checkpoint()

func stay(game):
	if not s.won or s.stage!="decision":return
	s.stage=""
	s.endless=true
	s.horde=19
	for a in threat.pending:a[5].queue_free()
	s.tier=1
	s.boss_adds=5
	threat.configure(game)
	if game.expedition.evac.s.pos!=Vector2.ZERO:
		game.expedition.evac.s.pos=Vector2.ZERO
		game.expedition.evac.update_position(game)
	game.story.near=null
	game.expedition.horde.cooldown=3.
	game.expedition.horde.choose(game)
	game.story.say(game,"ENDLESS   /   RETURN TO RELAY TO EXTRACT")
	panel(game,"play")
	if not game.preview:game.checkpoint()

func endless(game,delta):
	s.overtime+=delta
	if s.overtime>=s.next_patrol and s.condition!=Rules.ISOLATED and not military.busy(game):
		var id=military.ROTATION[s.interventions%military.ROTATION.size()]
		if not military.deploy(game,id):military.deploy(game,6)
		s.interventions+=1
		s.next_patrol=s.overtime+maxf(54.,72.-s.tier)
		game.expedition.dirty=true
	var h=game.expedition.horde
	if s.overtime>=s.tier*75.:
		s.tier+=1
		s.horde=rng.randi_range(1,19)
		threat.wave=s.horde
		threat.set_limits(game)
		h.choose(game)
		h.warning=4.
		game.story.say(game,C.HORDES[s.horde][0].to_upper())
		game.expedition.dirty=true
	if s.overtime>=s.next_event and not director.current():
		s.next_event=s.overtime+82.
		director.make(game,[front.next_event(game)])
	director.tick(game,delta)
	if s.overtime>=s.next_supply:
		s.next_supply+=42.
		game.drop(game.resolve(game.flat(game.player)+game.aim*3.,.42),4)
		game.tools+=1
	if game.enemies.size()>=threat.cap:return
	var p=h.approach(game,delta)
	if p==null:return
	var live=game.enemies.filter(func(z):return z.kind==7).size()
	if s.overtime>=s.next_alpha and live<(2 if s.tier>=4 else 1):
		s.next_alpha=s.overtime+maxf(35.,76.-s.tier*4.)
		s.boss=rng.randi_range(0,39)
		threat.boss(game,p,s.boss)
		s.boss_adds=4
		game.story.say(game,C.BOSSES[s.boss][0].to_upper())
	else:
		if threat.second>=0 and threat.alert<=0 and rng.randf()<.36:
			var other=h.point(game,threat.second)
			if other!=null:p=other
		threat.spawn(game,p,2,false)
	h.cooldown=maxf(.32,.93-s.tier*.064)

func update(game,delta):
	dt=delta
	review.tick(game,delta)
	Rules.tick(game,delta)
	if s.wound>0:
		var before=ceili(s.wound)
		s.wound=maxf(0.,s.wound-delta)
		if ceili(s.wound)<before:game.injure(3,"BLEED",null,s.wound_owner)
	if s.condition==Rules.ISOLATED:s.calls=0
	for key in ["slow","smoke","scan","cool"]:s[key]=maxf(0.,s[key]-delta)
	gunship.tick(game,delta)
	military.tick(game,delta)
	team.tick(game,delta)
	front.tick(game,delta)
	build.tick(game,delta)
	threat.tick(game,delta)
	if s.endless:
		threat.flank(game,delta)
		endless(game,delta)
	elif game.expedition.phase<=2:director.tick(game,delta)
	elif game.expedition.phase in [4,5] and game.expedition.battle>=23.:threat.flank(game,delta)
	if game.story.near and game.story.near.kind=="salvage" and not game.convoy.driving:
		game.story.interact(game)
	if s.stage and game.state=="play":panel(game,s.stage)

func finish(game,extracted):
	if game.drill.profile or s.paid:return
	s.paid=true
	var a=game.account
	var credits=roundi((s.cleared*14+mini(s.events,10)*4+mini(s.elite,30)+int(s.won)*35+int(extracted)*12+mini(50,s.tier*6))*(1.+s.danger*.1+.1*Rules.RATING[s.condition]))
	s.reward=credits
	a.credits+=credits
	a.samples+=s.bosses+mini(4,s.elite/3)
	preload("res://mastery.gd").evaluate(game)
	a.mastery[s.job]=a.mastery.get(s.job,0)+s.cleared*10+s.events
	a.best=maxi(a.best,int(s.overtime))
	preload("res://mastery.gd").finish(game)
	var awards=preload("res://archive.gd").awards(game)
	if s.order:awards.append("FIELD CROSS")
	review.data.unpaid=s.unpaid
	a.history.push_front({"review":review.data.duplicate(true),"damage_taken":s.damage_taken,"blueprint":s.blueprint,"preference":s.preference,"caches":s.caches,"interventions":s.interventions,"utility":s.utility,"sources":s.sources.duplicate(true),"breaks":s.breaks,"badges":awards,"favorite":false,"job":s.job,"version":ProjectSettings.get_setting("application/config/version"),"start":s.start_gun,"rule":s.condition,"won_at":s.won_at,"tier":s.tier,"elite":s.elite,"bosses":s.bosses,"rescued":s.rescued,"support":s.support_count,"events":s.events,"ranks":game.ranks.duplicate(),"mutations":s.mutations,"cause":game.death_reason if not extracted else "EXTRACTED","mod":build.s.mod,"gun":game.primary,"seed":game.run_seed,"time":int(game.run_time_total),"kills":game.kills,"danger":s.danger,"score":game.score,"zones":s.zones.duplicate(),"endless":int(s.overtime),"win":s.won,"extract":extracted,"credits":credits,"nodes":build.s.nodes.duplicate(),"stacks":build.s.loot.duplicate(),"gear":build.s.gear.duplicate(),"parts":game.parts.duplicate()})
	if not extracted and game.last_hits.fatal:
		a.history[0].last_hits=game.last_hits.fatal.duplicate(true)
	if a.history.size()>30:
		for i in range(a.history.size()-1,0,-1):
			if not a.history[i].get("favorite",false):
				a.history.remove_at(i)
				break
