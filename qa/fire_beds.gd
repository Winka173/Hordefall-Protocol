extends "model_shot.gd"
# Ashland in play: the beds of embers near the player must burn, those far away
# must not, and no more than three at once. Also walks the wide map for a while.
# QA_PLAN tries a draft.
func run():
	g.sound.settings(false,false)
	if OS.has_environment("QA_PLAN"):preload("res://area.gd").swap[17]=OS.get_environment("QA_PLAN")
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	visit(17)
	await process_frame
	var bad=[]
	for spot in [[-66.,-14.],[108.,88.],[0.,4.]]:
		var p=g.resolve(Vector2(spot[0],spot[1]),.4)
		g.player.position=g.surface(p)
		for f in g.fx_field.fires.duplicate():g.fx_field.fires.erase(f)
		for i in 240:
			g.player.position=g.surface(p)
			if "health" in g:g.health=g.max_health if "max_health" in g else 100.
			await process_frame
		var lit=g.fx_field.fires.map(func(f):return snappedf(f[0].distance_to(p),.1))
		print("at ",spot," state ",g.state," fires ",lit)
		if spot[0]!=0. and lit.is_empty():bad.append("no fire at %s"%[spot])
		if lit.size()>3 or lit.any(func(d):return d>24.):bad.append("too many or too far at %s"%[spot])
	print("FIRE BEDS ","PASS" if bad.is_empty() else "FAIL "+str(bad))
	quit()
