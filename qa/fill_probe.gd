extends "landmarks.gd"
# How much of every lane from a gate to the player a supply vehicle can use, in
# the widest of its tracks. QA_MAPS picks the planned maps.
func run():
	g.sound.settings(false,false)
	g.chosen_seed=int(OS.get_environment("QA_MAP_SEED")) if OS.has_environment("QA_MAP_SEED") else 53808
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	for id in Array(OS.get_environment("QA_MAPS").split(",")).map(func(v):return int(v)):
		visit(id)
		var area=g.arena.area
		for from in [area.start_point(),Vector2.ZERO]+area.posts:
			for line in area.lanes(area.near_road(from,2.9).p):
				var best=[0.,0.,Vector2.ZERO]
				for y in [-2.1,2.1,-1.2,1.2,0.]:
					var x=9.
					while x<line.hi-1. and g.resolve(line.at(x,y),1.3).distance_squared_to(line.at(x,y))<.01:x+=1.
					if x>best[0]:best=[x,y,line.at(x,y).round()]
				var near=line.find(from)
				print(id," to ",from.round()," from ",line.points[0].round(),": ",int(best[0])," of ",int(line.hi),", stop at ",best[2],"" if best[0]>=near-16. else "  SHORT")
	quit()
