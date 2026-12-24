extends RefCounted
const Specimens=preload("res://specimens.gd")
const Strains=preload("res://strains.gd")
const C=preload("res://catalog.gd")
# Base body and animation set, then enemy-specific health, movement and attacks.
const BODIES=[
	[1,0],[2,0],[1,21],[4,0],[2,17],[2,3],[4,18],[3,0],[1,9],[3,22],
	[3,0],[3,0],[3,5],[3,12],[3,25],[3,16],[4,27],[3,19],[3,28],[3,25],
	[6,0],[6,3],[6,18],[6,26],[6,5],[6,17],[6,10],[6,26],[6,8],[6,10],
	[5,0],[4,6],[4,23],[5,24],[5,20],[4,12],[4,2],[5,0],[5,8],[4,23],
	[2,14],[1,7],[1,8],[5,14],[1,1],[4,14],[1,20],[2,19],[4,7],[6,14],
	[4,2],[4,13],[2,3],[2,11],[6,7],[4,12],[4,13],[2,10],[4,11],[6,7],
	[4,27],[2,9],[3,18],[3,19],[6,10],[4,6],[4,6],[3,16],[2,7],[6,28],
	[5,20],[4,19],[5,8],[5,24],[3,23],[4,11],[6,17],[6,3],[3,28],[6,26]]
const POOLS=[
	[0,1,2,3,4,5,6,7,8,9],[10,11,12,13,14,17],[23,27,28,24],[21,22,25,5,6],
	[30,33,40,41,43,49],[10,13,15,16,17],[36,50,55],[60,61,62,63,64,65,66,67,68,69],
	[19,20,35,56],[1,11,30,18,39],[1,9,10,2],[38,42,44,72],[34,46,70,76],[37,47,71],
	[45,48,54,58,59,75],[26,39,57,64],[15,16,67],[51,52,53,56,57],[19,29,73,74,77,78,79],[24,31,32,35,40,54,60,70,79]]
const SKINS=[5,2,0,4,4,5,0,0,1,8,7,7,3,1,8,1,3,3,7,3,7,3,4,3,6,7,0,6,6,0,8,3,8,5,2,8,9,9,3,9]
const COST=[1,2,4,3,2,3,4,5]
var alpha=preload("res://alpha.gd").new()
var pending=[]
var second=-1
var alert=0.
var retry=0.
var wave=0
var sounds=[]
var cap=16
var budget=32
var next_special=0.
var pressure=0.
var ambush={"spot":Vector2.ZERO,"still":0.,"wait":3.4,"group":0}

func configure(game):
	var s=game.op.s
	alpha.shared=0.
	wave=s.horde
	second=-1
	alert=0.
	pending=[]
	sounds=[]
	set_limits(game)

func set_limits(game):
	var s=game.op.s
	cap=mini(26,16+game.room*2+s.danger/2+s.tier)
	budget=mini(72,27+game.room*6+s.danger*2+s.tier*2)

func count(game):
	var total=0
	for z in game.enemies:total+=z.get_meta("weight",1)
	return total

func choose(game,intensity):
	var rng=game.op.rng
	var s=game.op.s
	var pool=POOLS[wave]
	if intensity==0 or rng.randf()>(.23+.07*game.room+.07*intensity+.025*s.danger):pool=POOLS[0]
	if intensity>=2 and rng.randf()<.21:pool=POOLS[1+((s.map+game.room)%18)]
	if s.condition==game.op.Rules.BIO and rng.randf()<.32:pool=[40,43,45,48,49]
	if s.condition==game.op.Rules.MACHINE and rng.randf()<.32:pool=[34,46,70,76]
	var id=pool[rng.randi_range(0,pool.size()-1)]
	if count(game)+COST[id/10]>budget:id=rng.randi_range(0,3)
	return id

# Recruitment budgets and economic eligibility are independent. An event
# objective still advances when a non-paying reinforcement is defeated.
const REWARDS={"boss":false,"nest":false,"split":false,"elite":false,"event":false,"hunt":true}
static func eligible(z):
	return not z.has_meta("reinforcement") or REWARDS.get(z.get_meta("reinforcement"),true)

func spawn(game,p,intensity,assault,forced=-1,training_elite=-1,origin=""):
	if game.enemies.size()>=cap or count(game)>=budget:return false
	var op=game.op
	var id=forced if forced>=0 else choose(game,intensity)
	var elite=-1
	if intensity>0 and (wave==8 or op.rng.randf()<.045+.016*op.s.danger+.035*game.room):
		elite=op.rng.randi_range(0,31)
	if op.Rules.active(op.s,op.Rules.ELITES) and op.rng.randf()<.14:elite=op.rng.randi_range(0,31)
	if not REWARDS.get(origin,true) or (forced>=0 and intensity==0):elite=-1 # A split or a nest cannot start another elite family.
	if game.drill.profile and training_elite>=0:elite=training_elite
	var spare=budget-count(game)-COST[id/10]
	if spare<int(elite>=0):return false
	var ids=Strains.roll(game,elite,spare-1)
	var body=BODIES[id]
	game.spawn(body[0],p,body[1],true)
	var z=game.enemies.back()
	var scale=1.+game.room*.09+.035*op.s.danger+minf(2.,op.s.tier*.12)
	if id in [1,4,5,19,22,29,59,64,77,79]:scale*=1.36
	if elite>=0:scale*=1.6
	if not game.drill.profile:z.stride*=1.12+.035*game.room+.012*op.s.danger
	z.stride*=1.24 if id in [9,10,11,17,18,19,24,62,78] else (.71 if id in [1,20,22,59] else 1.)
	if op.Rules.active(op.s,op.Rules.FAST):z.stride*=1.24
	if op.Rules.active(op.s,op.Rules.ARMORED) and op.rng.randf()<.38:z.shield+=45.
	z.health=roundi(z.health*scale*(1. if game.drill.profile else 1.13+game.room*.04))
	z.vitality=z.health
	if origin:z.set_meta("reinforcement",origin)
	z.set_meta("type_id",id)
	z.set_meta("weight",COST[id/10]+ids.size())
	z.set_meta("ability",op.rng.randf_range(2.8,5.9))
	if elite>=0:
		Strains.mark(z,ids)
	if id==8 and not assault:z.set_meta("sleep",4.5)
	if assault:z.set_meta("assault",true)
	Specimens.mount(z,id)
	Specimens.record(game,z,false)
	op.review.add("seen",id)
	op.discover(game,"enemy",id)
	return true

func send(game,intensity,forced=-1,origin=""):
	var h=game.expedition.horde
	var first=game.op.rng.randi_range(0,3)
	for i in 4:
		var p=h.point(game,(first+i)%4)
		if p!=null:return spawn(game,p,intensity,false,forced,-1,origin)
	return false

func boss(game,p,id,incursion=-1):
	game.spawn(7,p,0,true,id)
	var z=game.current_boss
	z.set_meta("boss",id)
	z.set_meta("ability",3.8)
	z.set_meta("weight",7)
	z.health=roundi((870+game.room*470+game.op.s.tier*215)*(1.+game.op.s.danger*.058))
	z.vitality=z.health
	if incursion>=0:
		z.set_meta("incursion",incursion)
		z.health=roundi(z.health*.37)
		z.vitality=z.health
	if id in [1,4,34]:z.shield=260.
	alpha.bind(z)
	Specimens.record(game,z,false)
	game.op.discover(game,"boss",id)

func flank(game,dt):
	var h=game.expedition.horde
	if second<0 and (game.expedition.phase in [4,5] or game.room>0 or wave in [5,10,19] or game.op.s.condition==game.op.Rules.STAND or game.op.s.danger>=4):
		for side in [1,0,3,2]:
			if side!=h.lane and h.point(game,side)!=null:
				second=side
				alert=5.
				game.story.say(game,"FLANK    /    "+h.HEADINGS[side])
				break
	alert=maxf(0.,alert-dt)
	if second==h.lane:second=-1
	if game.op.s.endless or game.drill.profile:return
	var player=game.flat(game.player)
	if player.distance_squared_to(ambush.spot)>8.41:
		ambush.spot=player
		ambush.still=0.
	ambush.still+=dt
	ambush.wait-=dt
	if second<0 or alert>0. or h.warning>0. or ambush.wait>0.:return
	# Split the pack across the warned approach and a second reachable lane.
	# Stationary teams give ranged infected time to set up behind the rush.
	var dug_in=ambush.still>=5.5
	var group=ambush.group
	var pack=[[33,9,10],[37,18,9],[38,10,11]][group%3]
	if game.room>=2:pack.append(19)
	if dug_in:pack=[[21,39,11,9],[30,14,10,10],[20,33,11,18]][group%3]
	if game.room>0 and dug_in:pack.append([33,37,38][(game.room+group)%3])
	if game.expedition.phase==5:pack=([33,11,9] if dug_in else [9])
	var sent=0
	for id in pack:
		var p=h.point(game,second)
		if p==null or p.distance_to(player)>29.:break
		if not spawn(game,p,0,false,id):break
		var fresh=game.enemies.back()
		if id in [30,32,33,37,38,39]:
			fresh.set_meta("salvo",true)
			fresh.set_meta("ability",.95)
		sent+=1
	if sent:game.sound.warning("howl",h.entry(second)-player,-12.,.81)
	ambush.group+=1
	ambush.wait=maxf(4.3,(6.8 if dug_in else 9.8)-game.room*.55-game.op.s.danger*.14)


func add_alert(game,p,effect,radius,delay,power,attacker=""):
	if pending.size()>=6:return
	var ring=game.disc(p,radius,"ff5024",.28)
	pending.append([delay,p,effect,radius,power,ring,attacker])
	game.sound.warning("alarm" if game.sound.samples.has("alarm") else "howl",p-game.flat(game.player),-14.)

func resolve_alert(game,a):
	var p=a[1]
	var attacker=a[6]
	var nearby=game.flat(game.player).distance_to(p)<a[3]
	a[5].queue_free()
	match a[2]:
		"fire":game.fx_field.fire(game,p,4.,attacker)
		"acid":
			if game.pools.size()<5:game.pools.append([p,p,game.disc(p,1.96,"bcf945",.31),game.object("abef38"),.08,attacker])
		"breach":game.detonate(p,a[3],89,true,"BLAST",attacker)
		"phase":
			game.burst(p,.31)
			return
		"jam":
			game.burst(p,.42)
			for u in game.op.team.units:
				if u.family<=1 and game.flat(u.node).distance_to(p)<a[3]:u.wait=maxf(1.34,u.wait)
		"corrode":
			if nearby:game.armor=maxi(0,game.armor-1)
		"spores":
			if nearby:game.op.s.slow=1.7
		"rupture":
			add_alert(game,p+Vector2(1.55,0),"impact",1.26,.94,6,attacker)
		"shock":
			game.burst(p,.42)
			if nearby:game.op.build.s.cool+=1.
		"frost":
			game.burst(p,.4)
			if nearby:game.op.s.slow=1.8
		"pull":
			if nearby:game.player.position=game.surface(game.resolve(game.flat(game.player).move_toward(p,1.2),.34))
		_:game.burst(p,.54)
	if nearby:game.injure(a[4],"ALPHA" if a[4]>12 else "INFECTED",p,attacker,a[2])

func resist(game,z,amount,critical,shatter):
	return Strains.resistance(game,z,amount,critical,shatter)

func noise(p,source,radius,strength,life):
	for a in sounds:
		if a[1]==source and p.distance_squared_to(a[0])<3.:
			a[0]=p
			a[4]=life
			return
	if sounds.size()>=8:sounds.pop_front()
	sounds.append([p,source,radius,strength,life])

func hear(z,p,dist):
	if dist<2. or z.kind==7 or z.has_meta("assault") or z.rush>0.:return null
	var best=.0
	var target=null
	for a in sounds:
		var d=p.distance_to(a[0])
		if d>a[2] or a[3]<=best:continue
		if z.has_meta("sleep"):z.remove_meta("sleep")
		if z.get_meta("type_id",-1) not in [0,1,2,3,4,7,8,9,10,11,40,41,44,48,49]:continue
		if d>dist*1.2 or a[1]=="gun" and dist<6.:continue
		target=a[0]
		best=a[3]
	return target

func pulse(game,z,id,elite):
	var p=game.flat(z)
	var target=game.flat(game.player)
	var dir=p.direction_to(target)
	var effect=""
	if elite==27 and z.get_meta("summons",2)>0:
		if send(game,0,9,"elite"):z.set_meta("summons",z.get_meta("summons",2)-1)
	if id in [50,51,55,56]:noise(p,"howl",14.,3.,2.)
	if elite==10:Strains.recover(z,11.)
	if elite==28:effect="jam"
	elif elite==4:effect="corrode"
	elif elite==7:effect="spores"
	elif elite==23:effect="rupture"
	elif elite==29:effect="phase"
	elif id in [23,28]:effect="breach"
	elif id in [37,47,71] or elite==3:effect="frost"
	elif id in [42,38,72] or elite==0:effect="fire"
	elif id in [43,45,73] or elite in [2,4,7]:effect="acid"
	elif id in [34,46,70,76] or elite in [1,28]:effect="shock"
	elif id in [31,66] or elite==25:effect="pull"
	elif id in [39,74,79] or elite in [20,23,31]:effect="impact"
	if id in [50,51,52,53,54,55,56,57,58,59,75] or elite in [26,27,30]:
		for ally in game.enemies:
			if ally==z or ally.kind==7 or game.flat(ally).distance_to(p)>5.:continue
			if id in [52,57]:ally.shield=maxf(ally.shield,18.)
			elif id in [50,51,56] or elite==26:ally.cooldown=0.
			elif ally.has_meta("elite"):Strains.recover(ally,9.)
			else:ally.health=minf(ally.vitality,ally.health+9.)
	if id==65 and not z.has_meta("elite"):
		if p.distance_to(target)<3.:z.health=minf(z.health+12.,z.vitality)
	if effect!="":
		if effect=="breach":target=p+dir*minf(3.,p.distance_to(target))
		if effect=="phase":
			target=game.resolve(target-dir*2.4,.48)
			if pending.size()<6:z.set_meta("phase_step",[1.27,target])
		add_alert(game,target,effect,1.56,1.27,0 if effect=="phase" else 8,game.attack_id(z))

func tick(game,dt):
	for a in sounds.duplicate():
		a[4]-=dt
		if a[4]<=0:sounds.erase(a)
	alpha.shared=maxf(0.,alpha.shared-dt)
	for a in pending.duplicate():
		a[0]-=dt
		if a[0]<=0:
			pending.erase(a)
			resolve_alert(game,a)
	for z in game.enemies.duplicate():
		var id=z.get_meta("type_id",-1)
		if z.health<=0:continue
		if z.has_meta("alpha_state"):
			alpha.tick(game,z,dt)
			continue
		if z.has_meta("nest"):
			alpha.tick_nest(game,z,dt)
			continue
		if id<0:continue
		if z.has_meta("elite"):Strains.tick(z,dt)
		if z.has_meta("sleep"):
			var sleep=z.get_meta("sleep")-dt
			if sleep<=0 or game.flat(z).distance_to(game.flat(game.player))<3.:z.remove_meta("sleep")
			else:z.set_meta("sleep",sleep)
		if z.has_meta("phase_step"):
			var step=z.get_meta("phase_step")
			step[0]-=dt
			if step[0]<=0.:
				if game.flat(game.player).distance_to(step[1])>1.5:z.position=game.surface(game.resolve(step[1],.46))
				z.remove_meta("phase_step")
		if z.has_meta("haste"):z.set_meta("haste",maxf(0.,z.get_meta("haste")-dt))
		if z.has_meta("mirror"):z.set_meta("mirror",maxf(0.,z.get_meta("mirror")-dt))
		var wait=z.get_meta("ability",3.)-dt
		if wait<=0 and z.has_meta("salvo") and game.flat(z).distance_to(game.flat(game.player))<14.:
			var from=game.flat(z)
			var goal=game.flat(game.player)
			if game.shot_limit(from,from.direction_to(goal),from.distance_to(goal))>=from.distance_to(goal)-.1:
				z.remove_meta("salvo")
				game.sound.warning("spit",from-goal,-9.)
				# Lead a runner, then commit to the marked ground. No tracking once warned.
				var lead=game.walking.limit_length(1.)*3.65
				var impact=game.resolve(goal+lead,.24)
				if game.shot_limit(from,from.direction_to(impact),from.distance_to(impact))<from.distance_to(impact)-.1:impact=goal
				add_alert(game,impact,"fire" if id==38 else ("frost" if id==37 else "acid"),1.94,1.04 if lead.length()>2. else 1.5,12+game.room*2,game.attack_id(z))
				wait=4.8
		if wait<=0 and game.flat(game.player).distance_to(game.flat(z))<11.:
			if z.get_meta("core_hp",-1)!=0:pulse(game,z,id,z.get_meta("elite",-1))
			elif z.has_meta("elite"):pulse(game,z,-1,z.get_meta("elite"))
			wait=6.
		z.set_meta("ability",wait)
