extends RefCounted
const Road=preload("res://district.gd")
const C=preload("res://catalog.gd")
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

func setup(game):
	if game.arena.region<0:return
	var id=game.op.s.map
	contracts.append_array(options(game.run_seed,game.room,id))
	for side in [-1,1]:
		var p=Road.street(side*(game.arena.half_length-10.),0)
		sites.append(p)
		game.disc(p,2.26,"fbc966",.13)
		var g=preload("res://geometry.gd").new()
		for x in [-1,1]:
			g.solid(Vector3(x*1.87,.26,0),Vector3(.25,.52,.25),"504739")
			g.solid(Vector3(x*1.87,.74,0),Vector3(.13,.51,.13),"ecad44")
			g.solid(Vector3(x*1.87,1.,0),Vector3(.17,.12,.17),"fff7a8")
		var mast=g.build(game.level)
		mast.rotation.y=-Road.FORWARD.angle()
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
	if kind==11 and game.room<3:game.op.s.boss=28
	game.op.discover(game,"extraction",kind)
	visual(game)

func visual(game):
	kind=contracts[s.site]
	if not kind:return
	marker=game.disc(s.pos,3.05,"ffd259",.12)
	if kind in [2,9]:
		var g=game.arena.car(Vector2.ZERO,0,"59644d",true,true,true)
		g.box(Vector3(0,1.97,-.43),Vector3(1.65,.23,1.32),"53583f")
		g.solid(Vector3(.31,2.18,-.62),Vector3(.74,.28,.74),"353d37")
		g.rod(Vector3(.31,2.24,-.62),Vector3(.31,2.29,1.43),.07,"3a3937")
		model=g.build(game.level)
		model.rotation.y=PI*.5-Road.FORWARD.angle()+(PI if s.site==2 else 0.)
	elif kind==3:
		model=game.make_actor(0,s.pos)
		model.equip(0,[])
	else:
		var g=preload("res://geometry.gd").new()
		g.box(Vector3(0,.39,0),Vector3(.96,.78,.68),"4a543e")
		g.box(Vector3(0,.64,.36),Vector3(.76,.15,.06),"e8be5c")
		g.rod(Vector3(.35,.73,0),Vector3(.35,2.23,0),.034,"4d4439")
		model=g.build(game.level)
	if s.settled:model.visible=false
	update_position(game)

func update_position(game):
	marker.position=game.surface(s.pos,.04)
	model.position=game.surface(s.pos)

func advance(game,dt):
	if not kind or s.settled:return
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
			if near and hostiles==0:s.work+=dt/(10. if powered else 14.)
		2:
			var end=sites[s.site].normalized()*19.
			if near and hostiles<2:s.pos=s.pos.move_toward(end,dt*(1.65 if powered else 1.2))
			s.work=1.-s.pos.distance_to(end)/sites[s.site].distance_to(end)
		3,6,11:
			if game.flat(game.player).distance_to(s.pos)<2.5:s.work+=dt*(1.5 if powered else 1.)/(2. if kind==3 else 6.)
		5,7:
			s.work=float(ex.horde.cleared)/ex.horde.QUOTA if kind==5 else ex.battle/ex.ALPHA
		8,10:
			if near and ex.battle>=ex.PREP+s.leg*12.:
				s.leg+=1
				s.pos=Road.street((1 if s.site==2 else -1)*(30.-6.*s.leg),0.)
				s.work=s.leg/2.
	update_position(game)
	if s.work>=.999:settle(game,true)
	elif ex.rewarded:settle(game,false)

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
