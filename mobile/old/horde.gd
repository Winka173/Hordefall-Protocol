extends RefCounted

# Lanes use the road's coordinate system. The two shoulders are fallbacks.
const District=preload("res://old/district.gd")
const HEADINGS=["SOUTHEAST","NORTHWEST","SOUTHWEST","NORTHEAST","EAST","WEST","SOUTH","NORTH"]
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
# Saves written before 1.13 have no size and keep the original wave.
const SIZE=["first","total","quota"]
var rng=RandomNumberGenerator.new()
var lane=-1
var warning=0.
var cooldown=0.
var issued=0
var cleared=0
var cursor=0
var offset=0.
var first=FIRST
var total=TOTAL
var quota=QUOTA

# Later zones and longer stays bring a larger assault, never a denser one. Each
# step of the region clock adds a sixth, enough to be felt.
const SMALL=[30,44,58,72]
const GROWTH=.17
func muster(room,heat,small=false):
	if small:
		total=roundi(SMALL[mini(room,3)]*(1.+GROWTH*heat))
		first=roundi(total*.42)
		quota=total-5
		return
	first=FIRST+room*4+heat*2
	total=TOTAL+room*12+heat*5
	quota=total-(TOTAL-QUOTA)

func pack():
	var data={"rng":rng.state,"offset":offset}
	for key in KEYS+SIZE:data[key]=get(key)
	return data

func unpack(data):
	for key in KEYS:set(key,data[key])
	for key in SIZE:set(key,data.get(key,get(key)))
	rng.state=data.rng
	offset=data.get("offset",0.)

# On a planned map a side is a compass direction from the player. The dead come
# from the nearest gate, shore, hold or drain that lies that way.
var mouths=[]
var center=Vector2.ZERO
var wide=false

# The camera shows about 17 by 15 metres around the player. From layout 6 on the
# dead start beyond that, or behind a house, and close enough to keep pressing.
const LEAST=20.
const MOST=34.
const SPREAD=[0.,.12,-.12,.27,-.27,.44,-.44,.62,-.62]
static func seen(game,p):
	var d=p-game.flat(game.player)-game.feel.lead
	var view=game.get_viewport().get_visible_rect().size
	var half=game.framing()*.5
	# A body below the lower edge still shows its head.
	if absf(d.x)>half*maxf(1.78,view.x/view.y)+1. or d.y<-half*1.55-1. or d.y>half*1.55+2.5:return false
	return true

static func hidden(game,p):
	for b in game.story.district.buildings:
		var size=b[4].footprint*Vector2(3.75,2.8)
		var at=(p-b[0]).rotated(b[3]).abs()
		if at.x<size.x+.4 and at.y<size.y+.4:continue
		var behind=(p+Vector2(0,2.1)-b[0]).rotated(b[3]).abs()
		if behind.x<size.x and behind.y<size.y:return true
	return false

static func fair(game,p):
	var far=p.distance_to(game.flat(game.player))
	return far<=MOST and (far>=LEAST and not seen(game,p) or far>=12. and hidden(game,p))

# Spots to try for a side: real entrances first, then open ground at the edge
# of the picture, last the backs of houses.
func spots(side):
	var to=heading(side)
	var out=[]
	for p in mouths:
		var way=p-center
		var far=way.length()
		if far<12. or far>MOST or way.dot(to)<far*.72:continue
		for k in 3:out.append(p+Vector2.from_angle(cursor*1.3+k*2.1)*[0.,1.5,2.4][k])
	for far in [22.,25.,28.,31.5,20.2,18.,15.5,13.]:
		for turn in SPREAD:out.append(center+to.rotated(turn*(1. if cursor%2 else -1.))*far)
	return out
func heading(side):
	var along=LANES[side] if side<4 else [Vector2(1,-1),Vector2(-1,1),Vector2(1,1),Vector2(-1,-1)][side-4].normalized()
	return District.street(along.x,along.y)

func entry(side,index=0):
	if wide:return center+heading(side)*25.
	var along=LANES[side] if side<4 else [Vector2(1,-1),Vector2(-1,1),Vector2(1,1),Vector2(-1,-1)][side-4].normalized()
	var local=along*(15.9 if index<5 else 14.5)+along.orthogonal()*[0.,1.6,-1.6,3.2,-3.2][index%5]
	return District.street(local.x+offset,local.y)

func point(game,side):
	var player=game.flat(game.player)
	game.recent_flow(player)
	if game.arena.area:
		align_sector(game)
		var list=spots(side)
		var real=list.size()-SPREAD.size()*8
		if real>0:list=range(real).map(func(i):return list[(i+cursor)%real])+list.slice(real)
		for p in list:
			if fair(game,p) and open(game,p):return p
		return null
	# Do not let resolve() silently push a spawn through a wall or onto the player.
	for i in 10:
		var p=entry(side,(cursor+i)%10)
		if player.distance_squared_to(p)<81.:continue
		if open(game,p):return p
	return null

func open(game,p):
	if not game.flow.has(game.nav_cell(p)) or not game.resolve(p,.69).is_equal_approx(p):return false
	return not game.enemies.any(func(z):return game.flat(z).distance_squared_to(p)<1.44)

func align_sector(game):
	if game.arena.region<0:return
	wide=game.arena.area!=null
	center=game.flat(game.player)
	if game.arena.area:
		if mouths.is_empty():mouths=game.arena.area.mouths()
		return
	var x=game.flat(game.player).dot(District.FORWARD.normalized())
	var extent=game.arena.half_length-16.
	offset=clampf(snappedf(x,12.),-extent,extent)

func choose(game):
	align_sector(game)
	var side_a=rng.randi_range(0,1)
	var sides=[side_a,1-side_a,2,3]
	if game.arena.region>=0:
		sides.append_array([4,5,6,7])
		if absf(offset)>0.:sides.reverse()
	for side in sides:
		if side!=lane and point(game,side)!=null:
			lane=side
			return true
	lane=-1
	return false

func ambient(game,dt,pressure):
	cooldown-=dt
	# After a hard moment nobody new turns up for a while.
	if cooldown>0 or game.op.enabled and game.feel.haunt.omens.calm():return
	# A sleeping herd nearby must not hold back new arrivals
	var awake=game.enemies.filter(func(z):return not game.feel.haunt.asleep(z)).size()
	if awake>=[4 if game.bag.on and game.room==0 else 6,9,11][pressure]:return
	cooldown=[3.6,2.1,1.55][pressure]
	if game.op.enabled:cooldown*=.76-.04*game.room
	if game.op.enabled and game.op.Rules.active(game.op.s,game.op.Rules.PURSUIT):cooldown*=.62
	if not pressure:align_sector(game)
	var count=8 if game.arena.region>=0 else 4
	var start=lane if pressure and lane>=0 else rng.randi_range(0,count-1)
	for i in count:
		var p=point(game,(start+i)%count)
		if p!=null:
			var present=game.enemies.size()
			deploy(game,p,pressure,false)
			if game.enemies.size()>present:game.feel.entrances.settle(game,game.enemies.back(),pressure)
			return

func deploy(game,p,pressure,assault,leader=-1):
	if game.op.enabled:
		if game.op.threat.spawn(game,p,pressure,assault,leader):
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
	if p!=null and (game.arena.region<0 or game.flat(game.player).distance_to(p)<(MOST+3. if wide else 34.)):return p
	if choose(game):
		warning=SWITCH_TIME
		game.story.say(game,"New approach! Watch the red arrow.")
		game.sound.warning("howl",entry(lane)-game.flat(game.player))
	else:
		cooldown=.65
	return null

func wave(game,dt,late,boss_due):
	if game.enemies.size()>=(game.op.threat.cap if game.op.enabled else CAP):return false
	if not boss_due and issued>=(total if late else first):return false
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
	var tactics=game.op.tactics
	var planned=game.op.enabled and tactics.paired(game)
	var dug=false
	if planned:
		var road=tactics.side(game,issued,total)
		var other=point(game,road) if road>=0 else null
		if other!=null:p=other
		if issued%2==1 and tactics.dig(game,2 if late else 1):
			issued+=1
			dug=true
	elif game.op.enabled and game.op.threat.second>=0 and game.op.threat.alert<=0 and issued%3==1:
		var flank=point(game,game.op.threat.second)
		if flank!=null:p=flank
	if planned and not dug:p=game.feel.entrances.offer(game,p,issued)
	# A nest sends its own out, and a pack is made of one kind.
	var beat=game.expedition.beat
	var den=beat.source(game) if not dug else null
	if den!=null:p=den
	var leader=beat.leader(game)
	if leader<0 and planned:leader=tactics.lead(game,issued)
	var present=game.enemies.size()
	if not dug:deploy(game,p,2 if late else 1,true,leader)
	game.feel.entrances.admit(game,present)
	# Send a compact group, then leave time to reload before the next one.
	var tier=int(late)
	var within=issued-first if late else issued
	var gap=[PACKS[tier],INTERVALS[tier]*PACKS[tier]-STAGGER*(PACKS[tier]-1),STAGGER]
	if planned:gap=tactics.rhythm(game,gap[1],gap[0],INTERVALS[tier],STAGGER)
	cooldown=gap[1] if within%gap[0]==0 else gap[2]
	if game.op.enabled:
		var s=game.op.s
		cooldown*=clampf(.86+.14*int(s.thinned)-.05*s.risk-.025*s.danger-.09*int(game.op.Rules.active(s,game.op.Rules.BLOOD)),.65,1.18)
	if issued in [first,total]:cooldown=0.
	return false
