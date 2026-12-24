extends SceneTree
# Prints what a plan's rows of lots offer, without loading the game.
func _init():
	var plan=load(OS.get_environment("QA_PLAN")).new()
	for s in plan.SLOTS:print(s.take," of ",s.at.size()," ",s.at.map(func(v):return [int(v[0]),int(v[1]),int(v[2])]))
	print(plan.CORE,plan.LOT)
	for l in plan.lines:
		for side in [1,-1]:
			var out=[]
			var x=6.
			var hi=plan.lane(l[0])[0].hi
			while x<hi-6.:
				var v=plan.plot(l[0],x,side)
				if plan.fits(v):out.append([int(x),int(v[0]),int(v[1])])
				x+=6.
			if out:print(l[0]," ",side," ",out)
	quit()
