extends RefCounted
# How a horde moves as a group. Individual infected stay simple: this file only
# decides who enters next, from which road, and what a few of them walk towards.
const Road=preload("res://old/district.gd")
const C=preload("res://old/catalog.gd")
const Marks=preload("res://old/ground_marks.gd")
enum {SINGLE,PAIR,TRIPLE,ALTERNATE,LATE_FLANK,BREACH_FIRST,RANGED_FIRST,STREAM,PULSE,ENCIRCLE,PURSUIT,TUNNEL}
const PATTERNS=["ONE ROAD","TWO ROADS","THREE ROADS","ROADS ALTERNATE","LATE FLANK","BREACHERS LEAD","SPITTERS LEAD","STEADY STREAM","HEAVY PULSES","ENCIRCLEMENT","PURSUIT","TUNNELS"]
# Indexed like Catalog.HORDES: pattern, extra share of specialists, who leads.
const PLANS=[
	[SINGLE,0.,[]],[PURSUIT,.06,[10,11]],[BREACH_FIRST,.05,[23,28]],[BREACH_FIRST,.04,[21,25]],
	[RANGED_FIRST,.04,[30,33]],[TRIPLE,.05,[13,17]],[STREAM,.03,[50]],[LATE_FLANK,.07,[62,65]],
	[PAIR,.04,[]],[LATE_FLANK,.04,[]],[PULSE,0.,[]],[ALTERNATE,.05,[42]],
	[PAIR,.05,[34,46]],[RANGED_FIRST,.04,[37]],[STREAM,.05,[48]],[BREACH_FIRST,.05,[26,64]],
	[TUNNEL,.04,[15]],[PAIR,.05,[51,52]],[ENCIRCLE,.07,[77]],[TRIPLE,.08,[]],
	[ALTERNATE,.06,[80,82]],[BREACH_FIRST,.06,[85,86]]]
# Which hordes suit each Alpha. Indexed like Catalog.BOSSES.
const PARTNERS=[
	[0,2,10],[3,8,15],[0,1,9],[2,9,10,13],[3,15],[2,10],[1,2,3,21],[0,8,15],
	[11],[12],[4,14,20],[13],[4,9],[11],[10,12],[10,11],
	[7,14],[14],[0,7,10],[7,14],[1,7,8],[4,14],[7,15],[0,6,14],
	[1,5],[16,20],[1,5,8],[1,13,16],[5,8,12],[1,5,9],
	[6,17],[6,17],[2,3,17],[2,17,21],[3,8,15,17],[6,12,17],
	[7,8,18],[7,9],[6,14],[18,19],
	[20,9],[20,14],[21,8],[21,17],
	[1,5,9],[0,10,14]]
# Pairs announced together in Endless. Kept to kits that leave a way out.
const DUOS=[[1,16],[9,0],[10,24],[8,30],[4,17]]
# Local infected. Town, industry, medical, military, flood, wild, containment.
const HABITAT=[0,0,2,0,0,3,1,0,4,1,0,4,5,5,4,1,5,5,3,3,6,2,1,1,3,3,2,3,6,3,7,8,9]
const LOCALS=[
	[[0,3,3,6,9],[10,11,50,40,36]],[[4,4,0,1],[20,34,42,43,23]],[[3,0,9,1],[41,48,53,45,30]],
	[[5,5,6,7],[25,21,28,51,24]],[[2,2,0,1],[30,46,34,49,31]],[[0,8,2,9],[13,15,12,44,17]],
	[[7,0,9,4],[60,65,67,57,70]],
	[[4,9,0,2],[15,12,24,38,42]],[[2,9,4,0],[65,32,26,47,34]],[[3,0,1,8],[50,56,45,14,53]]]
# Endless: name, elite chance, modifiers, roads, Alphas at once, Alpha strain, horde pool.
const TIERS=[
	["ESCALATION",.03,1,1,1,false,[0,1,9,10]],
	["MUTATION",.05,2,1,1,false,[4,7,14,16,20]],
	["SIEGE",.06,2,2,1,false,[2,3,15,5,21]],
	["ALPHA EVOLUTION",.08,2,2,1,true,[8,9,12,11]],
	["DOUBLE ALPHA",.09,2,2,2,true,[5,6,13,17]],
	["CATASTROPHE",.11,2,3,2,true,[10,11,12,4,20,21]],
	["APEX",.13,3,3,2,true,[18,8,7]],
	["INFINITE",.15,3,3,2,true,[18,19,10,17,5]]]
# Strains an Alpha can carry: catalog id, warning effect, opening shield.
const STRAINS=[[1,"shock",0],[4,"corrode",0],[0,"fire",0],[8,"",190],[10,"",0],[5,"breach",0],[9,"",120],[31,"impact",70]]
const BREAKERS=[4,20,23,27,28,29,35,76]
const WARY=[13,17,19]
var s={"wings":[],"warn":0.,"gap":-1,"tunnels":[]}
var prey={}

# Radio calls that belong to a habitat are twice as likely there.
const CALLS=[[0,42,45,66,68,69,59],[6,54,56,60,61,64,65,72,47],[5,31,37,49,50,57,58,71],[7,9,10,11,14,35,43,74,53],[12,30,38,46,62,57],[2,4,21,29,34,42,63,67],[27,31,51,58,75,77,78],
	[2,21,29,42,56,61,67],[4,12,21,46,57,62,34],[0,30,37,42,66,68,69]]
const ANYWHERE=[1,3,8,13,15,16,17,18,19,20,22,23,24,25,26,28,32,33,36,39,40,41,44,48,52,55,70,73,76,79]

# No call repeats while a fresh one of its kind is left.
static func calls(op,group):
	var recent=op.s.heard.slice(-14)
	var here=CALLS[HABITAT[op.s.map]]
	var fresh=group.filter(func(id):return id not in recent)
	if not fresh:fresh=group.duplicate()
	var fit=fresh.filter(func(id):return id in ANYWHERE or id in here)
	if not fit:return fresh
	return fit+fit.filter(func(id):return id in here)

# One success can lead to a related call, never back to itself.
const NEXT={1:15,2:76,12:24,20:29,30:58,37:71,43:0,55:47,68:67,71:50,73:3,9:39}

static func tier(n):return TIERS[clampi(n-1,0,TIERS.size()-1)]

static func paired(g):return g.op.s.regional is int and g.op.s.regional>=2

static func partner(wave,room,roll):
	var fit=[]
	for id in PARTNERS.size():
		if id==39:continue
		if wave in PARTNERS[id] and (id not in range(36,39) or room>1):fit.append(id)
	return fit[roll%fit.size()]

func clear():
	for t in s.tunnels:
		if t.size()>3 and is_instance_valid(t[3]):t[3].queue_free()
	s={"wings":[],"warn":0.,"gap":-1,"tunnels":[]}
	prey={}

func pack():
	return {"wings":s.wings.duplicate(),"warn":s.warn,"gap":s.gap,"tunnels":s.tunnels.map(func(t):return t.slice(0,3))}

func restore(g,data):
	clear()
	if not data:return
	s.wings=data.wings.duplicate()
	s.warn=data.warn
	s.gap=data.gap
	for t in data.tunnels:s.tunnels.append([t[0],t[1],t[2],mark(g,t[1])])

func pattern(g):
	return PLANS[g.op.threat.wave][0]

func share(g):return PLANS[g.op.threat.wave][1]+(.03 if g.op.s.danger>=2 else 0.)

# Extra roads are announced once and need the same warning as any flank.
func open(g,count):
	var h=g.expedition.horde
	var found=[]
	for side in [1,0,3,2,4,5,6,7]:
		if found.size()>=count:break
		if side!=h.lane and side!=g.op.threat.second and h.point(g,side)!=null:found.append(side)
	if not found:return
	s.wings=found
	s.warn=5.
	if pattern(g)==ENCIRCLE:
		# One road is left open on purpose and named, so there is always a way out.
		s.gap=-1
		for side in 4:
			if side!=h.lane and side not in found and side!=g.op.threat.second:s.gap=side
	var text="ENCIRCLEMENT    /    OPEN ROAD  "+h.HEADINGS[s.gap] if s.gap>=0 else PATTERNS[pattern(g)]+"    /    "+"  +  ".join(found.map(func(i):return h.HEADINGS[i]))
	g.story.say(g,text)
	g.sound.warning("howl",h.entry(found[0])-g.flat(g.player))

func roads(g):
	match pattern(g):
		PAIR,ALTERNATE:return 1
		TRIPLE,ENCIRCLE:return 2
	return int(g.op.s.danger>=4)

# Lane for the next arrival, or -1 for the announced main road.
func side(g,issued,total):
	var h=g.expedition.horde
	var open_lanes=s.wings.filter(func(i):return i!=h.lane) if s.warn<=0. else []
	var second=g.op.threat.second
	if second>=0 and g.op.threat.alert<=0.:open_lanes.append(second)
	if not open_lanes:return -1
	match pattern(g):
		PAIR:return open_lanes[0] if issued%2 else -1
		ALTERNATE:return open_lanes[0] if (issued/8)%2 else -1
		TRIPLE,ENCIRCLE:
			var i=issued%(open_lanes.size()+1)
			return open_lanes[i-1] if i else -1
		LATE_FLANK:return open_lanes[0] if issued>total*.45 and issued%3!=0 else -1
	return open_lanes[0] if issued%3==1 else -1

# Specialists who set the shape of an assault. -1 leaves the normal draw.
func lead(g,issued):
	var plan=PLANS[g.op.threat.wave]
	if not plan[2]:return -1
	var place=issued%12
	match plan[0]:
		BREACH_FIRST:if place<2:return plan[2][place%plan[2].size()]
		RANGED_FIRST:if place in [0,1,4]:return plan[2][place%plan[2].size()]
		_:if place==3:return plan[2][(issued/12)%plan[2].size()]
	return -1

# Same average rate for every plan. Only the rhythm changes.
func rhythm(g,base,packed,interval,stagger):
	match pattern(g):
		STREAM:return [1,interval,interval]
		PULSE:return [packed*2,interval*packed*2-stagger*(packed*2-1),stagger]
	return [packed,base,stagger]

func local(g,rng,intensity):
	var set_id=LOCALS[HABITAT[g.op.s.map]]
	if g.op.s.danger>=9 and intensity>0 and rng.randf()<.05:return g.op.threat.POOLS[18]
	# One in six or so is an animal or a monster of this kind of land.
	var wild=g.op.threat.Breeds.Beasts.natives(g)
	if wild and rng.randf()<.13+.02*intensity+.015*g.room:return wild
	return set_id[1]+g.op.threat.Breeds.natives(g) if intensity>0 and rng.randf()<.12+.05*intensity else set_id[0]

func mark(g,p):
	return g.disc(p,1.15,"b98048",.3,"crack")

# Tunnel arrivals split the ground first and never open under the player.
func dig(g,intensity):
	if s.tunnels.size()>=3 or pattern(g)!=TUNNEL:return false
	var h=g.expedition.horde
	var player=g.flat(g.player)
	for i in 9:
		var p=player+Vector2.from_angle(h.issued*2.4+i*1.1)*(6.2+(i%3)*.9)
		if not g.flow.has(g.nav_cell(p)) or not g.resolve(p,.6).is_equal_approx(p):continue
		s.tunnels.append([1.7,p,intensity,mark(g,p)])
		g.sound.warning("alarm",p-player,-15.)
		return true
	return false

func tick(g,dt):
	s.warn=maxf(0.,s.warn-dt)
	for t in s.tunnels.duplicate():
		t[0]-=dt
		if is_instance_valid(t[3]):Marks.open(t[3],clampf(1.-t[0]/1.7,0.,1.))
		if t[0]>0.:continue
		s.tunnels.erase(t)
		if is_instance_valid(t[3]):t[3].queue_free()
		var id=[15,2,9][g.expedition.horde.issued%3]
		if g.flat(g.player).distance_to(t[1])>1.2 and g.op.threat.spawn(g,t[1],t[2],true,id):
			g.feel.entrances.begin(g,g.enemies.back(),"dig")
			g.burst(t[1],.4)
			g.enemies.back().cooldown=.8
		else:g.expedition.horde.issued-=1
	var ex=g.expedition
	if g.drill.profile or not paired(g):return
	if ex.phase==ex.Phase.HORDE_ASSAULT and not s.wings and roads(g) and ex.battle>ex.PREP+4.:open(g,roads(g))

# Breakers go for machines and cover, some of an assault goes for the objective.
# The choice is held for a while so nobody flips between two targets.
func aim(g,z,p,dist,dt):
	var led=g.op.director.steer(g,z,p,dist)
	if led!=null:return led
	var id=z.get_meta("type_id",-1)
	if id<0 or z.kind==7 or dist<2.4:return null
	var key=z.get_instance_id()
	var row=prey.get(key)
	if row==null or row[1]<=0.:
		if prey.size()>60:prey.clear()
		row=[null,1.4+(key%5)*.2]
		if id in BREAKERS:
			var best=minf(7.,dist)
			for u in g.op.team.units:
				if u.hp<=0 or u.family>1 and id!=28:continue
				if u.family==1 and id!=35:continue
				var d=p.distance_to(g.flat(u.node))
				if d<best:
					best=d
					row=[u,2.8]
		if row[0]==null and dist>3.6 and (key%3==0 or id in BREAKERS):
			var goal=objective(g)
			if goal!=null and p.distance_to(goal)<13.:row=[goal,2.4]
		prey[key]=row
	row[1]-=dt
	if row[0]==null:return null
	var target=row[0]
	if target is Dictionary:
		if target.hp<=0 or not is_instance_valid(target.node):
			row[1]=0.
			return null
		target=g.flat(target.node)
	var gap=p.distance_to(target)
	if gap<.9:return Vector2.ZERO
	return p.direction_to(target) if g.shot_limit(p,p.direction_to(target),gap)>=gap-.5 else null

func objective(g):
	var ev=g.expedition.evac
	if ev.kind in [1,2,9] and not ev.s.settled and g.expedition.phase>=3:return ev.s.pos
	var beat=g.expedition.beat.bait()
	return beat if beat!=null else g.op.director.bait()

# Advanced infected step round a fire once. Common ones still run through it.
func wary(g,z,p,walk):
	var id=z.get_meta("type_id",-1)
	if id<60 and id not in WARY or id in [72] or z.burning>0.:return walk
	if z.get_meta("wary",3.)<=0.:return walk
	for f in g.fx_field.fires:
		var to=f[0]-p
		var gap=to.length()
		if gap>2.7 or gap<.5 or walk.dot(to/gap)<.55:continue
		z.set_meta("wary",z.get_meta("wary",3.)-g.op.dt)
		return walk.rotated(-1.15 if walk.cross(to)>=0. else 1.15)
	return walk

# An Alpha strain works beside its own kit and shares its cooldown.
static func strain(z,i):
	z.set_meta("strain",i)
	z.set_meta("strain_wait",5.)
	z.set_meta("strain_heal",roundi(z.vitality*.12))
	z.shield+=STRAINS[i][2]

static func title(z,name):
	return C.ELITES[STRAINS[z.get_meta("strain")][0]][0].to_upper()+" "+name if z.has_meta("strain") else name

func strain_tick(g,z,dt):
	var row=STRAINS[z.get_meta("strain")]
	if row[0]==10:
		var left=z.get_meta("strain_heal")
		var a=z.get_meta("alpha_state")
		var gain=minf(left,z.vitality*.006*dt)
		if a.organs.max()>0. and z.health<z.vitality and gain>0.:
			z.health=minf(z.vitality,z.health+gain)
			z.set_meta("strain_heal",left-gain)
	if not row[1]:return
	var wait=z.get_meta("strain_wait")-dt
	z.set_meta("strain_wait",wait)
	var a=z.get_meta("alpha_state")
	var t=g.op.threat
	if wait>0. or a.cast or t.alpha.shared>0. or t.pending.size()>=3:return
	var target=g.flat(g.player)
	if g.flat(z).distance_to(target)>10.:return
	z.set_meta("strain_wait",7.)
	t.alpha.shared=1.5
	t.add_alert(g,target,row[1],1.6,1.5,10,g.attack_id(z))

# Reward identity: matching gear and organ, plus one family bonus.
const SPOIL=[4,0,4,4,4,4,4,1, 0,5,3,2,3,0,5,0, 3,3,3,3,3,3,3,3, 6,6,1,6,6,6, 7,7,0,4,4,5, 7,7,7,7, 3,3,4,1, 6,3]
const ORGANS=[[2,10,12],[2,12],[8,7],[2,10],[10,12],[10,12],[2,12],[8,18],
	[14,15],[11],[3,13],[16],[3,12],[14],[11],[15],
	[13,19],[13],[6,17],[17,13],[6,8],[3,13],[6,17],[13,19],
	[5,7,8],[7,10],[8,18],[5,7],[5,16],[7,18],
	[1,9],[9,19],[9,2],[12,2],[12,6],[11,9],
	[14,16,11,19],[13,17,19],[13,19],[14,15,16,18,19],
	[2,12,19],[3,13,17],[10,12,18],[9,11,15],
	[5,7,18],[2,10,17]]
const CORES=[12,13,16,14,3,11,10,9]

func spoils(g,z):
	var id=z.get_meta("boss",g.op.s.boss)
	var b=g.op.build
	preload("res://old/spoils.gd").queue(g,z)
	if id<8:g.armor+=1
	elif id<16:g.tools+=2
	elif id<24:g.drop(g.resolve(g.flat(z)+Vector2(.9,0),.4),ORGANS[id][-1])
	elif id<30:g.scrap+=8
	elif id<36:
		if g.op.Rules.active(g.op.s,g.op.Rules.ISOLATED):g.scrap+=15
		else:g.op.s.calls+=1
	elif id<40:b.smart_loot(g)
	elif id<42:
		# The sea gives back what it took, the convoys leave plate and tools.
		g.drop(g.resolve(g.flat(z)+Vector2(.9,0),.4),ORGANS[id][-1])
		g.scrap+=12
	else:
		g.armor+=1
		g.tools+=1
		g.scrap+=8
