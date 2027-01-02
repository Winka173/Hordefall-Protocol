extends RefCounted
# What sets one infected apart from others sharing its body: how it moves, what
# it does when its ability is ready, what its bite does and what it leaves.
# Indices are the permanent catalogue numbers. Offspring never pay a reward.
const SPRINTER=11
const STALKER=13
const CLIMBER=16
const NIGHT=17
const WEBBER=31
const DISRUPTOR=35
const SCREECH=36
const SHOOTER=39
const PLAGUE=41
const SPORE=45
const HOST=48
const GASBAG=49
const BROOD=54
const HOWLER=56
const SHEPHERD=58
const HIVE=59
const CHIMERA=60
const BERSERK=62
const SHIFTER=63
const LEECH=65
const SPLITTER=68
const DEVOURER=69
const BLOOD=74
const GUARDIAN=77
const REAPER=78
const PROTO=79
const CYCLE={CHIMERA:["acid","shock","fire"],PROTO:["impact","breach","shock"]}
const LITTER={HOST:2,BROOD:3,SHEPHERD:2,HIVE:3}
const DONE="done"

static func pace(g,z,id,dist):
	if id>=80:return g.op.threat.Breeds.pace(g,z,id,dist)
	if z.has_meta("brace") and z.get_meta("brace")>g.run_time:return 0.
	match id:
		SPRINTER:return 1.62 if fposmod(g.run_time+(z.get_instance_id()%43)*.1,4.3)<1.5 else .93
		NIGHT:return 1.34 if g.arena.night or g.dark_time>0. else 1.
		BERSERK:return 1.52 if z.health<z.vitality*.5 else 1.
		REAPER:return 1.4 if g.player.health<g.max_health()*.35 else 1.
		SHIFTER:return 1.36 if z.get_meta("mood",0)%2==0 else .72
		HIVE:
			# Walks in and takes root while the player is in reach and in sight. It
			# pulls itself free a few seconds later, or it would hold up the wave
			# for good behind the first house the player walks around.
			if dist<6.5 and g.shot_limit(g.flat(z),g.flat(z).direction_to(g.flat(g.player)),dist)>=dist-.3:
				z.set_meta("mood",1)
				z.set_meta("root",g.run_time+3.5)
			elif z.get_meta("root",0.)<g.run_time:z.set_meta("mood",0)
			return 0. if z.get_meta("mood",0) else 1.
	return 1.

# A stalker leaves the line of fire and comes in from the side.
static func steer(g,z,id,p,dist,walk):
	if id!=STALKER or dist<2.8 or dist>9.5:return walk
	var from=g.flat(g.player).direction_to(p)
	if g.aim.dot(from)<.35:return walk
	var side=1. if g.aim.cross(from)>=0. else -1.
	var turn=(-from).rotated(-side*1.08)
	return turn if g.shot_limit(p,turn,1.4)>=1.3 else walk

# Climbs whatever is low enough to land behind. True while it owns the body.
static func climb(g,z,id,p,dir,dist,dt):
	if id!=CLIMBER or z.frozen>0.:return false
	var hop=z.get_meta("hop") if z.has_meta("hop") else null
	if hop==null:
		z.set_meta("hop_wait",z.get_meta("hop_wait",0.)-dt)
		if dist<2.2 or z.get_meta("hop_wait")>0.:return false
		z.set_meta("hop_wait",.4)
		# A ledge shuts no line of fire, yet they climb it all the same.
		if g.shot_limit(p,dir,1.1)>=1.05 and absf(g.footing(p+dir*1.4)-g.footing(p))<.9:return false
		for i in 7:
			var goal=p+dir*(1.3+i*.35)
			if not g.flow.has(g.nav_cell(goal)) or g.resolve(goal,.34).distance_to(goal)>.05:continue
			hop=[p,goal,0.,p.distance_to(goal)/2.7]
			z.set_meta("hop",hop)
			break
		if hop==null:return false
	hop[2]=minf(1.,hop[2]+dt/hop[3])
	z.position=g.surface(hop[0].lerp(hop[1],hop[2]))
	z.position.y=lerpf(g.surface(hop[0]).y,g.surface(hop[1]).y,smoothstep(0.,.6,hop[2]))+sin(PI*hop[2])*1.45
	z.rotation.y=atan2(dir.x,dir.y)
	z.animate(dt,2.2,0.)
	if hop[2]>=1.:
		z.remove_meta("hop")
		z.set_meta("hop_wait",2.4)
	return true

static func litter(g,z,kind,at):
	var left=z.get_meta("summons",LITTER[z.get_meta("type_id")]+int(z.has_meta("strains") and 31 in z.get_meta("strains")))
	if left<=0 or not g.op.threat.spawn(g,g.resolve(at,.4),0,false,kind,-1,"nest"):return
	z.set_meta("summons",left-1)
	g.burst(at,.22,true)

static func near(g,z,p,r):
	return g.enemies.filter(func(o):return o!=z and o.kind!=7 and o.health>0 and g.flat(o).distance_to(p)<r)

# Returns the ground warning to use, DONE when nothing more should happen, or
# an empty string to keep the family's standard behaviour.
static func act(g,z,id,p,target):
	if id>=80:return DONE # Their blows run on their own clock.
	var back=p-p.direction_to(target)*.9
	match id:
		WEBBER,SPORE:return "spores"
		SCREECH,SHOOTER:
			var scream=id==SCREECH
			var b=g.op.threat.barrage
			var apex=z.has_meta("strains") and 31 in z.get_meta("strains")
			# Out of earshot or behind a wall: keep walking and try again soon.
			if p.distance_to(target)<(b.REACH*.9 if scream else 9.) and g.shot_limit(p,p.direction_to(target),p.distance_to(target))>=p.distance_to(target)-.2:
				b.launch(g,z,b.SCREECH if scream else b.BONE,p,target,(7 if scream else 12)+4*int(apex),1.2 if apex else 1.)
			return DONE
		GASBAG:
			g.op.threat.barrage.gas(g,p,g.attack_id(z),.62)
			return DONE
		PLAGUE:return "acid"
		DISRUPTOR:
			for u in g.op.team.units:
				if u.family<=1 and u.hp>0 and g.flat(u.node).distance_to(p)<9.:
					g.op.threat.add_alert(g,g.flat(u.node),"jam",1.9,1.1,0,g.attack_id(z))
					return DONE
			return "jam"
		HOST:litter(g,z,2,back)
		BROOD:litter(g,z,9,back)
		HIVE:litter(g,z,2,back)
		SHEPHERD:
			for ally in near(g,z,p,6.):
				if ally.get_meta("type_id",-1) in [2,9,45,48,68]:ally.set_meta("haste",4.)
			litter(g,z,2,back)
		HOWLER:
			for ally in near(g,z,p,6.):ally.set_meta("haste",3.2)
			g.sound.warning("howl",p-target,-13.,1.2)
		GUARDIAN:
			for ally in near(g,z,p,6.):
				if ally.has_meta("elite") or ally.get_meta("type_id",-1)>=60:
					ally.shield=maxf(ally.shield,30.)
					g.beam(z.position+Vector3.UP,ally.position+Vector3.UP,.04,"a6d7ef",.2)
		SHIFTER:
			z.set_meta("mood",z.get_meta("mood",0)+1)
			if z.get_meta("mood")%2:z.shield=maxf(z.shield,34.)
			g.burst(p,.2,true)
			return DONE
		DEVOURER:
			for prey in near(g,z,p,2.7):
				if prey.has_meta("elite") or prey.get_meta("type_id",99)>19 or prey.has_meta("carry") or prey.get_meta("den",-1)>2000:continue
				g.beam(z.position+Vector3.UP,prey.position+Vector3.UP,.09,"a4405b",.25)
				z.vitality=minf(z.vitality*1.25,z.vitality+prey.health*.5)
				z.health=minf(z.vitality,z.health+prey.health)
				z.scale=(z.scale*1.05).limit_length(2.4)
				if not prey.has_meta("reinforcement"):prey.set_meta("reinforcement","elite")
				g.damage(prey,prey.health+prey.shield+500,Vector2.ZERO,true,false,"DEVOUR")
				return DONE
			return DONE
		CHIMERA,PROTO:
			var step=z.get_meta("mood",0)
			z.set_meta("mood",step+1)
			return CYCLE[id][step%3]
	return ""

static func bite(g,z,lost):
	if lost<=0.:return
	match z.get_meta("type_id",-1):
		LEECH:z.health=minf(z.vitality,z.health+14.)
		BLOOD:
			z.health=minf(z.vitality,z.health+8.)
			g.op.s.wound=maxf(g.op.s.wound,2.9)
			g.op.s.wound_owner=g.attack_id(z)

# The same, when the bite lands on an ally.
static func feast(g,z,u):
	if z.get_meta("type_id",-1) in [LEECH,BLOOD]:z.health=minf(z.vitality,z.health+8.)
	if z.has_meta("strains"):
		var ids=z.get_meta("strains")
		if 18 in ids:g.op.threat.Strains.recover(z,8.)
		if 30 in ids:u.slow=maxf(u.slow,1.6)
		if 16 in ids or 21 in ids:z.cooldown*=.74

static func fallen(g,z):
	var p=g.flat(z)
	if z.get_meta("last_hit","")=="DEVOUR":return
	if z.breed>=0:return g.op.threat.Breeds.fallen(g,z)
	match z.get_meta("type_id",-1):
		SPLITTER,HOST:
			for side in [-1,1]:g.op.threat.spawn(g,p+Vector2(.7*side,0),0,false,9 if z.get_meta("type_id")==SPLITTER else 2,-1,"split")
		GASBAG:g.op.threat.barrage.gas(g,p,g.attack_id(z))
		PLAGUE:
			if g.pools.size()<5:g.pools.append([p,p,g.disc(p,1.96,"bcf945",.31,"pool"),g.object("abef38"),.08,g.attack_id(z)])
