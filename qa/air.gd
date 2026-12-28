extends "operation.gd"
# The air follows the power grid, the weather and the graphics setting.
func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.reduced=false
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	# The first frames light every surface once, see feel.gd sweep().
	while g.air.hold:await process_frame
	for i in 10:await process_frame
	var a=g.air
	check(a.lamps.size()>4 and a.vents.size()>2,"lamps and vents read from the map")
	check(a.lamps.any(func(l):return l.kind==a.PANE),"houses have window light")
	var post=null
	for l in a.lamps:
		if l.target and l.target.kind=="pole":post=l
	check(post!=null,"street lamp found")
	g.fx_field.power_cut=5.
	a.settle(g)
	# A lantern or a lamp with its own battery burns on.
	check(a.lamps.all(func(l):return a.level_of(l)==0. or l.has("own") or l.target and a.lit_house(g,l.target)>0.),"a power cut darkens every lamp")
	g.fx_field.power_cut=0.
	a.settle(g)
	check(a.lamps.any(func(l):return l.power>0.),"lamps return with the power")
	if post:
		for i in post.target.hp.size():post.target.hp[i]=0.
		a.settle(g)
		check(post.broken and a.level_of(post)==0.,"a shot lamp stays dark")
	var p=g.flat(g.player)
	for i in range(2,8):a.parts[i]=Vector4.ZERO
	a.blast(g,p+Vector2(4,0),1.,false)
	check(range(2,8).any(func(i):return a.parts[i].w>.9),"a blast opens the mist")
	for i in 100:a.tick(g,.1)
	check(range(2,8).all(func(i):return a.parts[i].w<=0.),"the mist closes again")
	a.dusk=1.
	a.wet=1.
	a.tick(g,.1)
	check(a.dark==1. and a.soaked==1. and a.soil(g,p)[2],"dusk and wet can be set from outside")
	a.dusk=-1.
	a.wet=-1.
	for i in 12:g.fx_field.fire(g,p+Vector2.from_angle(i)*3.,20.)
	a.tick(g,.1)
	check(a.pools<=a.POOLS,"light list stays within its cap")
	g.reduced=true
	a.tick(g,.1)
	check(a.pools<=a.LOW_POOLS and a.shafts<=26,"the cheap setting draws fewer lights")
	check(not a.flare.visible and a.actors_drawn<=20,"the cheap setting has no flash shadow")
	for i in 400:a.kick(g,p,Vector2.RIGHT,1.)
	check(a.cursor<a.LOW_PUFFS,"the cheap setting uses a smaller pool")
	await done()
