extends SceneTree
# Skill points come from goals: there is no level and no experience.
var g
var errors=[]
func _initialize():
	g=preload("res://main.tscn").instantiate()
	g.preview=true
	root.add_child(g)
	run.call_deferred()
func check(ok,what):
	if not ok:errors.append(what)
func run():
	await process_frame
	g.chosen_seed=5247
	g.start(false,"expedition")
	var b=g.op.build
	check(not b.s.has("xp") and not b.s.has("level"),"level still there")
	b.s.points=0
	b.s.nodes=[]
	for i in 40:
		var z=g.spawn(1,Vector2(4,0))
		if z:b.on_kill(g,z)
	check(b.s.points==0,"kills pay points")
	b.train(g)
	check(b.s.points==1,"a goal pays nothing")
	for i in 14:b.train(g)
	check(b.s.points==12,"more points than skills %d"%b.s.points)
	var scrap=g.scrap
	b.train(g)
	check(g.scrap==scrap+15,"no scrap in place of a point")
	# Goods from an older checkpoint.
	b.s.points=2
	preload("res://deals.gd").grant(g,"xp",90,Vector2.ZERO)
	check(b.s.points==3,"old reward lost")
	print("FAIL " if errors else "PASS ",errors)
	quit(int(not errors.is_empty()))
