extends "landmarks.gd"
# Prints how far a supply vehicle gets on each road of a planned map.
func run():
	g.sound.settings(false,false)
	g.chosen_seed=53808
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	for id in [12,8]:
		visit(id)
		g.player.position=g.surface(g.arena.area.near_road(Vector2(0,20)).p)
		var me=g.flat(g.player)
		for line in g.arena.area.lanes(me):
			var far=[]
			for y in [-2.1,2.1,-1.2,1.2,0.]:
				var x=9.
				while x<line.hi-1. and g.resolve(line.at(x,y),1.3).distance_squared_to(line.at(x,y))<.01:x+=1.
				far.append([y,x,line.at(x,y).round(),g.resolve(line.at(x,y),1.3).round()])
			print(id," from ",line.points[0]," me at ",line.find(me)," of ",line.hi," stops ",far)
	quit()
