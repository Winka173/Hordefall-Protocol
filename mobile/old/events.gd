extends RefCounted
const Catalog=preload("res://old/catalog.gd")
const Under=preload("res://old/underground.gd")
const Road=preload("res://old/district.gd")
const Play=preload("res://old/encounters.gd")
const Deals=preload("res://old/deals.gd")
# The queue of radio calls: who is on the air, how long, and how it ended. A
# second call may overlap the first when the field can carry it (see overlap).
# Every objective has a terminal outcome, including a call abandoned by starting
# extraction. What happens on site lives in encounters.gd.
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
# Nodes of the current call beyond its marker and main prop.
var scene={}
# A second Events that runs one overlapping call. Its host is a weak reference.
var twin
var host
# Traders and benches that stay open after their call: [state, nodes].
var stations=[]
var counter={}
# Nodes walking, driving or flying off. See encounters.gd depart().
var leaving=[]

func root():
	var h=host.get_ref() if host else null
	return h if h else self

# In a run with a bag the event waits on a road, well away from the start and
# away from the guns, inside the ground the flow already covers.
func away(game,id):
	if game.arena.region<0:return null
	var me=game.flat(game.player)
	var r=game.op.stream(game,611+id)
	var ranked=[]
	var pool=game.story.spots.filter(func(item):return item.has("address"))
	var points=(pool if pool else game.story.spots).map(func(item):return item.pos)
	# On a wide map the addresses lie far outside the reach of an event. Any
	# road around the start will do, and where there is none the open ground.
	if game.arena.area:
		var turn=r.randf()*TAU
		for k in 24:points.append(me+Vector2.from_angle(turn+k*TAU/24.)*[25.,32.,39.][k%3])
	for k in points.size()*2:
		var point=points[k/2]
		var p=game.arena.area.near_road(point,2.5).get("p",point) if game.arena.area and k%2==0 else point
		p=game.resolve(p,.9)
		var gap=p.distance_to(me)
		if gap<19. or gap>43. or not game.flow.has(game.nav_cell(p)):continue
		if game.expedition.evac.sites.any(func(s):return s.distance_to(p)<7.):continue
		var busy=game.bag.s.ground.any(func(row):return row.pos.distance_to(p)<8.) if game.bag.on else false
		# A second call goes to another place than the one on the air.
		var taken=active().any(func(j):return j.pos.distance_to(p)<12.)
		ranked.append([absf(gap-30.)+r.randf()*9.+20.*float(busy)+40.*float(taken)+60.*float(k%2),p])
	if not ranked:return null
	ranked.sort_custom(func(a,b):return a[0]<b[0])
	return ranked[0][1]

func place(game,id,kind,i):
	if game.bag.on:
		game.recent_flow(game.flat(game.player))
		var p=away(game,id)
		if p!=null:
			# Open ground first: under the roof of a bus stop nobody sees a man lie.
			for j in 90:
				var q=game.resolve(p+Vector2.from_angle(j*2.4)*(.13*(j%60)),.7)
				if j<60 and (not game.resolve(q,2.).is_equal_approx(q) or game.story.spots.any(func(v):return v.pos.distance_to(q)<2.2)):continue
				if game.flow.has(game.nav_cell(q)) and not game.arena.barrels.any(func(b):return b[0].distance_to(q)<1.6):return q
	var p=Road.street([8.,-9.,4.][i%3],[-1.,2.,-3.][i%3])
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
		p=loc if kind in [RESCUE,REPAIR] else game.arena.area.near_road(loc,2.5).p if game.arena.area else Road.street(loc.dot(Road.FORWARD.normalized()),-2.+(i%3)*2.)
	game.recent_flow(game.flat(game.player))
	var found=null
	for j in 110:
		var point=game.resolve(p+Vector2.from_angle(j*2.4)*(.13*j),.56)
		if not game.flow.has(game.nav_cell(point)) or point.length()<3.:continue
		if game.arena.barrels.any(func(b):return b[0].distance_to(point)<1.45):continue
		found=point
		break
	if found==null:found=game.story.spots[6+i%2].pos
	return found

func kind_of(id):
	for k in GROUPS.size():
		if id in GROUPS[k]:return k
	return 0

func row(game,id,i):
	var kind=kind_of(id)
	return {"id":id,"kind":kind,"pos":place(game,id,kind,i),"status":"waiting","left":65.,"work":0.,"health":100.,"need":[16.,1.,1.,7.,4.,7.,2.,1.,18.,5.,1.,1.][kind],"reinforce":0.}

# `far` lets the first call wait where it is until the player comes near.
func make(game,ids,far=false):
	clear_call()
	if twin:twin.clear_call()
	twin=null
	jobs=[]
	index=0
	gap=0.
	for i in ids.size():
		jobs.append(row(game,ids[i],i))
		# Somebody or something of an earlier region.
		var due=game.op.s.get("due",{})
		if far and due and due.id==ids[i]:
			jobs[i].merge(due)
			game.op.s.erase("due")
		if far:jobs[i]["far"]=true
	start_call(game)

# A run with a bag draws one event from the short list in encounters.gd. What
# the region is, what the run has already seen and the verb of the last event
# weigh in. No traders on the field: buying happens between regions only.
static func plain(game,ids):
	if Under.at(game.arena):ids=Under.calls(ids)
	if not game.bag.on:return ids
	# Endless keeps its chains and its own list. Only the traders stay away.
	if game.op.s.endless:return ids.filter(func(id):return Play.PLAN[id][1]!=Play.DEAL)
	return [pick(game)]

# The last events of a profile, newest last. A run reads them once, at its first
# draw, and keeps what it read: from there on the seed decides alone. A seed typed
# in by hand reads nothing.
const MEMORY=8
static func recall(game):
	var s=game.op.s
	if not s.has("stale"):s.stale=game.account.get("calls",[]).slice(-MEMORY) if game.chosen_seed!=game.run_seed else []
	return s.stale

static func note(game,id):
	if game.drill.profile:return
	var list=game.account.get("calls",[]).duplicate()
	list.append(id)
	game.account["calls"]=list.slice(-MEMORY)

# What comes home from an earlier region, if this ground and the rules let it.
static func homecoming(game):
	var op=game.op
	op.s.erase("due")
	var t=op.s.get("thread",{})
	if not t or game.room<=t.room or t.id in op.s.heard:return -1
	if op.Rules.active(op.s,op.Rules.ISOLATED) and (t.id in Play.AIR or t.id in Play.TROOPS) or Under.at(game.arena) and t.id in Under.AIR:return -1
	op.s.due=t.duplicate()
	op.s.due.erase("room")
	op.s.erase("thread")
	op.s.told=true
	return t.id

static func pick(game):
	var stale=recall(game)
	give_back(game)
	var id=homecoming(game)
	if id<0:id=draw(game,stale)
	note(game,id)
	return id

static func draw(game,stale):
	var op=game.op
	var r=op.stream(game,733)
	var home=op.tactics.HABITAT[op.s.map]
	var native=game.bag.NATIVE.get(op.s.map,-1)
	var heard=op.s.heard
	var last=Play.PLAN[heard[-1]][1] if heard else -1
	var verbs=heard.map(func(i):return Play.PLAN[i][1])
	var total=0.
	var rows=[]
	for id in Play.POOL:
		var row=Play.POOL[id]
		if game.room<row[0] or game.room>row[1] or id in heard:continue
		if op.Rules.active(op.s,op.Rules.ISOLATED) and (id in Play.AIR or id in Play.TROOPS) or Under.at(game.arena) and id in Under.AIR:continue
		var w=1.
		if row[2]:w=2.6 if home in row[2] else .25
		if native in row[3]:w*=1.7
		if Play.PLAN[id][1]==last:w*=.12
		elif Play.PLAN[id][1] in verbs:w*=.45
		if id in Play.RARE or id in Play.HEAVY:w*=.5
		# Two runs in a row look different, and the first half of a run starts
		# something the second half can bring back. The man on watch has three
		# such openers already and needs no help.
		if id in stale:w*=.06
		if game.room<2 and not op.s.has("thread") and not op.s.has("told") and (Play.RETURNS.get(id,0)>0 or Play.REGROWN.has(id)):w*=1.7
		total+=w
		rows.append([id,total])
	var roll=r.randf()*total
	for row in rows:
		if roll<=row[1]:return row[0]
	return rows[-1][0] if rows else 66

func current():
	return jobs[index] if index<jobs.size() and gap<=0. else null

# Every call on the air, the main one first.
func active():
	var out=[]
	for e in [self,twin]:
		if e and e.current() and e.current().has("goal"):out.append(e.current())
	return out

func pack():
	var out=[jobs.duplicate(true),index,gap,pressure,recovery,stage]
	if twin or stations:out.append({"twin":twin.pack() if twin else [],"desks":stations.map(func(d):return d[0].duplicate(true))})
	return out

func restore(game,data):
	jobs=data[0].duplicate(true)
	index=data[1]
	gap=data[2]
	pressure=data[3]
	recovery=data[4]
	stage=data[5]
	if data.size()>6:
		if data[6].twin:
			twin=get_script().new()
			twin.host=weakref(self)
			twin.restore(game,data[6].twin)
		for st in data[6].desks:stations.append([st.duplicate(true),Play.dress(game,st.kind,st.pos)])
	# Soldiers holding a position find their call again.
	if not host:
		for u in game.op.team.units:
			if u.owner!="front":continue
			var best=INF
			for j in active():
				var d=game.flat(u.node).distance_to(j.pos)
				if d<best:
					best=d
					u["call"]=j.id
	if current():show_call(game)

func clear_call():
	for node in [marker,prop]:
		if is_instance_valid(node):node.queue_free()
	for key in scene:
		for node in (scene[key] if scene[key] is Array else [scene[key]]):
			if node is Node and is_instance_valid(node):node.queue_free()
	scene={}
	prop=null
	marker=null

func show_call(game):
	clear_call()
	var j=current()
	# A row from an older checkpoint is completed on its first step.
	if j and j.has("goal"):Play.show(game,self,j)
	elif j and j.get("far",false):Play.mark_far(game,self,j)

func start_call(game):
	var j=current()
	if not j:return
	j.status="active"
	if j.get("far",false):
		show_call(game)
		return
	if not j.has("goal"):Play.fit(game,j)
	Play.begin(game,self,j)
	show_call(game)
	# The site speaks for itself when there is a bag to fill. Only an old
	# acquaintance says who he is.
	if game.bag.on and Play.back(j):game.story.say(game,Play.HOME[j.id])
	elif game.bag.on:game.sound.warning("radio",j.pos-game.flat(game.player),-9.)
	else:game.story.say(game,Catalog.EVENTS[j.id][0].to_upper()+"    /    "+Play.PLAN[j.id][0])

func resolve_call(game,status):
	var j=current()
	if not j or j.status not in ["active","engaged"]:return
	if j.get("far",false):
		# Never found. It costs nothing.
		j.status="skipped"
		game.op.review.add("outcomes","skipped")
		clear_call()
		index+=1
		gap=9.
		return
	if not j.has("goal"):Play.fit(game,j,true)
	j.status=status
	game.op.review.add("outcomes",status)
	for z in game.enemies:
		if z.get_meta("objective",-1)==j.id:z.remove_meta("objective")
	var op=game.op
	op.front.consequence(game,j)
	if status=="success":
		op.s.events+=1
		if not game.bag.on:game.scrap+=9
		if op.s.get("taught",-1)!=game.room:
			op.s.taught=game.room
			op.build.train(game)
		op.discover(game,"event",j.id)
		match j.kind:
			DEFEND,REINFORCE:
				op.s.defense=true
				op.s.support=0
				op.s.calls+=1
			RESCUE,ESCORT:op.s.rescued+=1
			HUNT,DESTROY,INTERCEPT,SURVIVE:op.s.thinned=true
			REPAIR,ACTIVATE:op.s.defense=true
		Play.won(game,self,j)
		op.auxiliary.grant(game,j.id)
		if not game.bag.on:game.story.say(game,"OBJECTIVE COMPLETE    /    +9 SCRAP")
	else:
		Play.lost(game,self,j,status)
		if status=="partial":
			game.scrap+=3
			if not game.bag.on:game.story.say(game,"PARTIAL    /    +3 SCRAP")
		elif status=="failed":
			op.s.risk+=2 if op.s.danger>=6 else 1
			if game.bag.on:game.sound.play("pressure")
			else:game.story.say(game,"SIGNAL LOST")
	Play.farewell(game,self,j,status)
	lend(game,j.id)
	clear_call()
	index+=1
	gap=9.
	follow(game,j,status)
	game.expedition.dirty=true

# In a run with a bag nothing follows at once. One thread is kept and comes back
# with the event of a later region, see homecoming().
func weave(game,j,status):
	var s=game.op.s
	if game.drill.profile or game.room>=3 or Play.back(j) or s.has("thread"):return
	var id=Play.RETURNS.get(j.id,-1) if status=="success" else Play.REGROWN.get(j.id,-1)
	if id<0:return
	s.thread={"id":id,"back":j.id,"room":game.room}
	for f in j.get("folk",[]):
		if f[1]>0. and f[3] is int:
			s.thread["who"]=f[3]
			break
	if j.id==68:s.thread["look"]="c5"

# The middle part of a region (rhythm.gd) never repeats one that a run has seen.
# An event that already was the same thing counts as seen in its own region.
const LIKE={30:"nest",78:"nest",54:"dark",55:"dark",65:"dark",8:"truck",39:"siege",75:"hunt"}
func lend(game,id):
	var s=game.op.s
	if not game.bag.on or s.endless or s.has("lent") or not LIKE.has(id):return
	var used=s.get("beats",[])
	if LIKE[id] in used:return
	s.beats=used+[LIKE[id]]
	s.lent=LIKE[id]

static func give_back(game):
	var s=game.op.s
	if not s.has("lent"):return
	s.beats.erase(s.lent)
	s.erase("lent")

# What a call sets in motion. Endless queues it, a normal zone answers at once.
func follow(game,j,status):
	var op=game.op
	if game.bag.on and not op.s.endless:
		weave(game,j,status)
		return
	var id=-1
	if status=="success":id=Play.opt(j,"ok",op.tactics.NEXT.get(j.id,-1))
	elif status=="failed":id=Play.opt(j,"bad",-1)
	if id<0:return
	# One side event in a region, and never a trader
	if game.bag.on and Play.PLAN[id][1]==Play.DEAL:return
	if op.s.endless:
		if id not in op.s.chain:op.s.chain.append(id)
		return
	var ex=game.expedition
	if game.drill.profile or not op.tactics.paired(game) or j.get("depth",0)>0 or id in op.s.heard.slice(-4) or ex.phase>2 or ex.explored+85.>ex.deadline:return
	if op.Rules.active(op.s,op.Rules.ISOLATED) and (id in Play.AIR or id in GROUPS[REINFORCE]):return
	if Under.at(game.arena) and id in Under.AIR:return
	var r=root()
	var next=row(game,id,r.jobs.size())
	# The trail leads on from here, so the walk to the next one is short.
	var near=Play.clear_spot(game,j.pos+j.pos.direction_to(Vector2.ZERO)*(0. if status=="failed" else 8.),.56,[],60)
	if near!=null:next.pos=near
	next["depth"]=1
	op.s.heard.append(id)
	if op.s.map==12:r.jobs.append(next)
	else:
		r.jobs.insert(mini(r.index+int(r!=self),r.jobs.size()),next)
		if r==self:gap=5.

func withdraw(game):
	if current():resolve_call(game,"partial" if current().work>0 else "skipped")
	for j in jobs:
		if j.status=="waiting":
			j.status="skipped"
			game.op.review.add("outcomes","skipped")
	index=jobs.size()
	clear_call()
	if twin:
		twin.withdraw(game)
		twin=null

func done(j):return j.work>=j.need and (j.id!=79 or j.u>1)

func kill(game,z):
	game.feel.haunt.fallen(game,z)
	for e in [self,twin]:
		var j=e.current() if e else null
		if not j or not j.has("goal"):continue
		Play.killed(game,e,j,z)
		if done(j):e.resolve_call(game,"success")

func interact(game):
	if game.convoy.driving:return
	var p=game.flat(game.player)
	for e in [self,twin]:
		var j=e.current() if e else null
		if not j or not j.has("goal") or not j.seen or p.distance_to(j.pos)>2.:continue
		var was=j.status
		var out=Play.press(game,e,j)
		if out:e.resolve_call(game,out)
		if out or j.status!=was:return
	for d in stations:
		if p.distance_to(d[0].pos)<2.:
			open(game,d[0])
			return

# --- shops and benches ---------------------------------------------------------

func station(game,kind,p,nodes):
	var st=Deals.make(game,kind,p)
	stations.append([st,nodes])
	open(game,st)

func open(game,st):
	counter=st
	game.sound.play("servo")
	game.op.panel(game,"deal")

func desks(game,dt):
	var p=game.flat(game.player)
	for i in range(stations.size()-1,-1,-1):
		var d=stations[i]
		d[0].left-=dt
		if d[0].left<=0.:
			for n in d[1]:
				if is_instance_valid(n):leaving.append([n,"stay" if not n.has_method("animate") else "walk",0.])
			stations.remove_at(i)
			game.expedition.dirty=true
		elif p.distance_to(d[0].pos)<1.95 and not game.convoy.driving:
			game.story.near={"kind":"op_event","label":Deals.TITLE[d[0].kind]}

# --- answers for the soldiers and infected of a call -----------------------------

func post(u,p):
	for j in active():
		if j.id==u.get("call",-1):return j.pos
	# Nobody left to hold for.
	u.life=minf(u.life,3.)
	return p

func bait():
	for j in active():
		if j.status=="engaged" and j.goal in Play.LURE:return j.pos
	return null

func steer(game,z,p,dist):
	var led=game.feel.haunt.steer(game,z,p,dist)
	if led!=null:return led
	if not z.has_meta("objective"):return null
	for j in active():
		if j.id==z.get_meta("objective"):return Play.steer(game,j,z,p,dist)
	return null

func hush(game):
	var birds=[scene.get("bird"),twin.scene.get("bird") if twin else null]
	for item in leaving:
		if item[1]=="lift":birds.append(item[0])
	for b in birds:
		if is_instance_valid(b):b.engine.stream_paused=game.state!="play" or not game.setting_fx or not b.visible

# --- the clock --------------------------------------------------------------------

# A second call needs room for its infected and must not fight the first for the
# same stretch of road, the same sky or the same darkness.
func overlap(game):
	var op=game.op
	var j=current()
	if game.drill.profile or not op.tactics.paired(game) or not j or not j.has("goal") or j.age<10. or stage>=2 or recovery>0.:return
	if index+1>=jobs.size() or game.enemies.size()>op.threat.cap*.65:return
	if not op.s.endless and game.room<1 and op.s.danger<2:return
	var next=jobs[index+1]
	if next.status!="waiting" or not Play.compatible(j,next):return
	jobs.remove_at(index+1)
	second(game,next)

func second(game,next):
	twin=get_script().new()
	twin.host=weakref(self)
	twin.jobs=[next]
	twin.start_call(game)
	game.expedition.dirty=true

# The rarest calls come up less than half as often as the rest.
func thin(game,ids):
	var r=game.op.stream(game,733)
	for i in ids.size():
		if ids[i] not in Play.RARE or r.randf()>.6:continue
		var pool=GROUPS[kind_of(ids[i])].filter(func(id):return id not in Play.RARE and id not in game.op.s.heard.slice(-9))
		if pool:ids[i]=pool[r.randi_range(0,pool.size()-1)]

func spare(game):
	var j=current()
	return j and not twin and game.op.tactics.paired(game) and game.op.s.tier>=2 and stage<2 and j.has("goal") and j.age>=10. and game.enemies.size()<=game.op.threat.cap*.65

# Endless asks for one more call. It joins a running one from tier 2 on.
func summon(game,id):
	var j=current()
	if not j:
		if index<jobs.size():return false
		jobs=[row(game,id,0)]
		index=0
		gap=0.
		start_call(game)
		return true
	if not spare(game):return false
	var next=row(game,id,1)
	if not Play.compatible(j,next):return false
	second(game,next)
	return true

func tick(game,dt):
	# Sleepers do not press anyone.
	var foes=game.enemies.filter(func(z):return not z.has_meta("habit")).size() if game.bag.on else game.enemies.size()
	pressure=lerpf(pressure,clampf(foes/12.+(120.-game.player.health)/220.,0.,1.),1.-exp(-dt*.35))
	if recovery>0:
		recovery-=dt
		stage=3
	elif pressure>.84:
		stage=2
		recovery=11. if game.bag.on else 6.
	elif pressure>.32:stage=1
	else:stage=0
	Play.depart(game,leaving,dt)
	desks(game,dt)
	step(game,dt)
	if twin:
		twin.step(game,dt)
		if twin and twin.index>=twin.jobs.size():twin=null
	else:overlap(game)

func step(game,dt):
	if gap>0:
		gap-=dt
		if gap<=0:start_call(game)
	var j=current()
	if not j:return
	if j.get("far",false):
		if game.flat(game.player).distance_to(j.pos)>Play.WAKE:
			Play.beckon(game,self,j,dt)
			return
		j.erase("far")
		j["calm"]=true
		start_call(game)
		game.expedition.dirty=true
		return
	if not j.has("goal"):
		Play.fit(game,j,true)
		show_call(game)
	# A place that has not been reached yet does not run out.
	if not (j.get("calm",false) and j.status=="active"):j.left-=dt
	if j.left<=0 or j.health<=0:
		resolve_call(game,"partial" if j.work>=j.need*.5 else ("failed" if j.status=="engaged" or j.health<=0 else "skipped"))
		return
	Play.tick(game,self,j,dt)
	if is_same(j,current()) and game.bag.on and Play.arrived(game,j,dt):
		var out=Play.press(game,self,j)
		if out:resolve_call(game,out)
	if is_same(j,current()) and done(j):resolve_call(game,"success")
