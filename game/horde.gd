extends RefCounted

# Lanes use the road's coordinate system. The two shoulders are fallbacks.
const District=preload("res://district.gd")
const HEADINGS=["SOUTHEAST","NORTHWEST","SOUTHWEST","NORTHEAST"]
const LANES=[Vector2.RIGHT,Vector2.LEFT,Vector2.DOWN,Vector2.UP]
const SWITCH_TIME=4.
const CAP=16
const FIRST=22
const TOTAL=52
const QUOTA=44
const ALPHA_HP=980
const PACKS=[4,5]
const INTERVALS=[1.30,.95]
const STAGGER=.24
const KEYS=["lane","warning","cooldown","issued","cleared","cursor"]
var rng=RandomNumberGenerator.new()
var lane=-1
var warning=0.
var cooldown=0.
var issued=0
var cleared=0
var cursor=0

func pack():
	var data={"rng":rng.state}
	for key in KEYS:data[key]=get(key)
	return data

func unpack(data):
	for key in KEYS:set(key,data[key])
	rng.state=data.rng

func entry(side,index=0):
	var along=LANES[side]
	var local=along*(15.9 if index<5 else 14.5)+along.orthogonal()*[0.,1.6,-1.6,3.2,-3.2][index%5]
	return District.street(local.x,local.y)

func point(game,side):
	var player=game.flat(game.player)
	game.refresh_flow(player)
	# Do not let resolve() silently push a spawn through a wall or onto the player.
	for i in 10:
		var p=entry(side,(cursor+i)%10)
		if player.distance_squared_to(p)<81.:continue
		if not game.flow.has(game.nav_cell(p)):continue
		if not game.resolve(p,.69).is_equal_approx(p):continue
		if game.enemies.any(func(z):return game.flat(z).distance_squared_to(p)<1.44):continue
		return p
	return null

func choose(game):
	var first=rng.randi_range(0,1)
	for side in [first,1-first,2,3]:
		if side!=lane and point(game,side)!=null:
			lane=side
			return true
	lane=-1
	return false

func ambient(game,dt,pressure):
	cooldown-=dt
	if cooldown>0 or game.enemies.size()>=[6,9,11][pressure]:return
	cooldown=[3.6,2.1,1.55][pressure]
	var first=lane if pressure and lane>=0 else rng.randi_range(0,3)
	for i in 4:
		var p=point(game,(first+i)%4)
		if p!=null:
			deploy(game,p,pressure,false)
			return

func deploy(game,p,pressure,assault):
	if game.op.enabled:
		if game.op.threat.spawn(game,p,pressure,assault):
			cursor=(cursor+3)%10
			if assault:issued+=1
		return
	var pool=[[1,1,2,3,4],[1,2,3,4,5,8],[1,2,3,3,4,5,6,8]][pressure]
	var kind=pool[rng.randi_range(0,pool.size()-1)]
	var outfit=[1,3,4,5][rng.randi_range(0,3)] if kind!=8 and rng.randf()<.4 else 0
	game.spawn(kind,p,outfit,true)
	cursor=(cursor+3)%10
	if assault:
		game.enemies.back().set_meta("assault",true)
		issued+=1

func approach(game,dt):
	warning=maxf(0.,warning-dt)
	cooldown-=dt
	if warning>0 or cooldown>0:return null
	var p=point(game,lane) if lane>=0 else null
	if p!=null:return p
	if choose(game):
		warning=SWITCH_TIME
		game.story.say(game,"New approach! Watch the red arrow.")
		game.sound.warning("howl",entry(lane)-game.flat(game.player))
	else:
		cooldown=.65
	return null

func wave(game,dt,late,boss_due):
	if game.enemies.size()>=(game.op.threat.cap if game.op.enabled else CAP):return false
	if not boss_due and issued>=(TOTAL if late else FIRST):return false
	var p=approach(game,dt)
	if p==null:return false
	if boss_due:
		if game.op.enabled:
			game.op.threat.boss(game,p,game.op.s.boss)
			return true
		game.spawn(7,p,0,true)
		game.current_boss.health=ALPHA_HP
		game.current_boss.vitality=ALPHA_HP
		return true
	if game.op.enabled and game.op.threat.second>=0 and game.op.threat.alert<=0 and issued%3==1:
		var flank=point(game,game.op.threat.second)
		if flank!=null:p=flank
	deploy(game,p,2 if late else 1,true)
	# Send a compact group, then leave time to reload before the next one.
	var tier=int(late)
	var within=issued-FIRST if late else issued
	cooldown=INTERVALS[tier]*PACKS[tier]-STAGGER*(PACKS[tier]-1) if within%PACKS[tier]==0 else STAGGER
	if game.op.enabled:
		var s=game.op.s
		cooldown*=clampf(1.+.14*int(s.thinned)-.05*s.risk-.025*s.danger-.09*int(s.condition==1),.65,1.18)
	if issued in [FIRST,TOTAL]:cooldown=0.
	return false
