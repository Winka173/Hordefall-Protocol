extends RefCounted
const Road=preload("res://old/district.gd")
const C=preload("res://old/catalog.gd")
# One central relay and two optional contracts. Both use the Expedition clock.
var sites=[Vector2.ZERO]
var contracts=[0]
var s={"site":0,"pos":Vector2.ZERO,"work":0.,"hp":100.,"leg":0,"settled":false,"failed":false}
var marker
var model
var kind=0
const NAMES=["RELAY","GARRISON","ESCORT","RESCUE","LANDING","BREACH","POWER","HOLD","CROSSING","ARMOR","FALLBACK","UNSEAL"]

static func options(seed_id,room,id):
	var roll=(seed_id+id*17+room*3)%11
	return [1+roll,1+(roll+5)%11]

# The route card warns of a second Alpha by looking at options() alone, so the
# further fields never hold that one.
static func other(sum):
	var kind=1+sum%11
	return kind if kind!=11 else 1+(sum/11)%10

func setup(game):
	if game.arena.region<0:return
	var id=game.op.s.map
	contracts.append_array(options(game.run_seed,game.room,id))
	var area=game.arena.area
	if area:
		contracts.append(other(contracts[1]+contracts[2]+game.room))
		# A region may have more fields than that. Each needs its own contract.
		for i in range(contracts.size(),area.plan.EVACS.size()+1):contracts.append(other(contracts[i-1]+contracts[1]+game.room))
	# No landing ground under rock, the garrison holds the field instead.
	if preload("res://old/underground.gd").at(game.arena):contracts=contracts.map(func(v):return 1 if v==4 else v)
	for side in (range(area.plan.EVACS.size()) if area else [-1,1]):
		var p=Vector2(area.plan.EVACS[side][0],area.plan.EVACS[side][1]) if area else Road.street(side*(game.arena.half_length-10.),0)
		sites.append(p)
		game.disc(p,2.26,"fbc966",.13)
		var g=preload("res://old/geometry.gd").new()
		for x in [-1,1]:
			g.solid(Vector3(x*1.87,.26,0),Vector3(.25,.52,.25),"504739")
			g.solid(Vector3(x*1.87,.74,0),Vector3(.13,.51,.13),"ecad44")
			g.solid(Vector3(x*1.87,1.,0),Vector3(.17,.12,.17),"fff7a8")
		var mast=g.build(game.level)
		mast.rotation.y=0. if area else -Road.FORWARD.angle()
		mast.position=game.surface(p)

func nearest(p):
	var i=0
	for j in range(1,sites.size()):
		if sites[j].distance_squared_to(p)<sites[i].distance_squared_to(p):i=j
	return i

func destination(game):
	if game.expedition.available():return sites[nearest(game.flat(game.player))]
	return s.pos

func start(game,forced):
	s.site=0 if forced else nearest(game.flat(game.player))
	s.pos=sites[s.site]
	kind=contracts[s.site]
	if not kind:return
	if kind==6:game.dark_time=maxf(game.dark_time,48.)
	if kind==7:game.op.s.risk+=2
	if kind==1 and not game.op.Rules.active(game.op.s,game.op.Rules.ISOLATED):
		for side in [-1,1]:game.op.team.soldier(game,0 if side<0 else 5,s.pos+Vector2(1.5*side,1.2),70.)
	if kind==11 and game.room<3:game.op.s.boss=28
	game.op.discover(game,"extraction",kind)
	visual(game)

func visual(game):
	kind=contracts[s.site]
	if not kind:return
	marker=game.disc(s.pos,3.05,"ffd259",.12)
	if kind in [2,9]:
		# The escorted machine is the same army truck or carrier that arrives as
		# reinforcement, so its wheels turn while it follows the road.
		model=preload("res://old/garage.gd").arrival(game.level,"army" if kind==2 else "apc","5f6646" if kind==2 else "6b6a4c","b98f3a")
		model.scale=Vector3.ONE*.8
		model.rotation.y=PI*.5-Road.FORWARD.angle()+(PI if s.site==2 else 0.)
	elif kind==3:
		model=game.make_actor(0,s.pos)
		model.equip(0,[])
		model.Wardrobe.outfit(model,"c%d"%(s.site%8))
	else:
		var g=preload("res://old/geometry.gd").new()
		g.box(Vector3(0,.39,0),Vector3(.96,.78,.68),"4a543e")
		g.box(Vector3(0,.64,.36),Vector3(.76,.15,.06),"e8be5c")
		g.rod(Vector3(.35,.73,0),Vector3(.35,2.23,0),.034,"4d4439")
		model=g.build(game.level)
	if s.settled:model.visible=false
	update_position(game)

func update_position(game):
	# The middle part of a region can move the exit of a plain relay call, which has no model.
	if not is_instance_valid(marker):return
	marker.position=game.surface(s.pos,.04)
	var from=game.flat(model)
	model.position=game.surface(s.pos)
	var way=s.pos-from
	# It follows the bends of the road instead of sliding sideways.
	if kind==2 and way.length()>.002 and way.length()<1.:model.rotation.y=lerp_angle(model.rotation.y,atan2(way.x,way.y),.12)

func advance(game,dt):
	if not kind or s.settled:return
	if game.op.enabled and game.op.threat.alpha.moves.jam>0. and s.hp>0.:return
	var ex=game.expedition
	var near=game.flat(game.player).distance_to(s.pos)<5.
	var hostiles=0
	for z in game.enemies:
		if game.flat(z).distance_squared_to(s.pos)<12.:hostiles+=1
	var powered=game.op.enabled and game.op.front.grid.feeds(s.site)
	if kind in [1,2,9]:s.hp=maxf(0.,s.hp-dt*hostiles*(1.6 if kind==9 else 3.)*(.5 if powered else 1.))
	if s.hp<=0:
		game.detonate(s.pos,3.,85,true)
		settle(game,false)
		return
	match kind:
		1,4,9:
			if near and hostiles==0 and (kind!=4 or not game.fx_field.fires.any(func(f):return f[0].distance_squared_to(s.pos)<16.)):s.work+=dt/(10. if powered else 14.)
		2:
			var end=sites[s.site].normalized()*19.
			if game.arena.area:
				# The truck keeps to the road that leads to the relay.
				if near and hostiles<2:s["run"]=s.get("run",0.)+dt*(1.65 if powered else 1.2)
				s.pos=toward(game,s.get("run",0.))
				s.work=s.get("run",0.)/16.
			else:
				if near and hostiles<2:s.pos=s.pos.move_toward(end,dt*(1.65 if powered else 1.2))
				s.work=1.-s.pos.distance_to(end)/sites[s.site].distance_to(end)
		3,6,11:
			if game.flat(game.player).distance_to(s.pos)<2.5:s.work+=dt*(1.5 if powered else 1.)/(2. if kind==3 else 6.)
		5,7:
			s.work=float(ex.horde.cleared)/ex.horde.quota if kind==5 else ex.battle/ex.ALPHA
		8,10:
			# A crossing is won by clearing each stop. A fallback is timed and the
			# stop that was left behind burns.
			var ready=near and ex.battle>=ex.PREP+s.leg*12.
			if kind==8:
				if near and hostiles==0 and ex.battle>=ex.PREP:s["hold"]=s.get("hold",0.)+dt*(1.5 if powered else 1.)
				ready=s.get("hold",0.)>=5.
			if ready:
				if kind==10:game.fx_field.fire(game,s.pos,10.)
				s["hold"]=0.
				s.leg+=1
				s.pos=toward(game,6.*s.leg) if game.arena.area else Road.street((1 if s.site==2 else -1)*(30.-6.*s.leg),0.)
				s.work=s.leg/2.
	update_position(game)
	if s.work>=.999:settle(game,true)
	elif ex.rewarded:settle(game,false)

# A point this far along the road from the chosen site to the relay.
func toward(game,d):
	var area=game.arena.area
	var line=area.way(sites[s.site],Vector2.ZERO)
	return sites[s.site].move_toward(line[0],d) if line.size()<2 or d<sites[s.site].distance_to(line[0]) else area.Lane.new(line).at(d-sites[s.site].distance_to(line[0]))

func settle(game,won):
	s.settled=true
	s.failed=not won
	model.visible=false
	if won:
		game.scrap+=15
		game.op.s.calls+=1
		if kind==3:game.op.team.add(game,2,1,s.pos,60.,"rescue")
		if kind==6 and not game.arena.blackout:game.dark_time=0.
		if kind==4:game.op.s.support=0
		game.story.say(game,"FIELD EVAC   /   +15 SCRAP   /   +1 SUPPORT")
	else:
		s.pos=Vector2.ZERO
		game.story.say(game,"CONTRACT LOST    /    RETURN TO RELAY")
	update_position(game)
	game.expedition.dirty=true
