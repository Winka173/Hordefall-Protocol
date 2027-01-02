extends Node
# Water tanks and freezers of the yard scenes. Shot open, they feed the street
# reactions of elements.gd: water carries current and puts out fire, cold
# freezes who stands in it.
var arena
var units=[]         # [wreckage target, place, kind]
var spent=[]
var g
var beat=0.

func _process(dt):
	if g==null:
		var n=arena.get_parent()
		while n and not ("fx_field" in n and "op" in n):n=n.get_parent()
		if n==null or n.arena!=arena or n.fx_field==null or n.op.front==null or n.player==null:return
		g=n
		# What a save already left broken stays quiet.
		for u in units:spent.append(not whole(u))
		return
	beat-=dt
	if g.state!="play" or beat>0.:return
	beat=.1
	for i in units.size():
		if spent[i] or whole(units[i]):continue
		spent[i]=true
		var e=g.op.elements
		if not e.active:continue
		var p=units[i][1]
		var away=g.flat(g.player).direction_to(p)
		match units[i][2]:
			"water":e.jet(p,away)
			"cold":e.chill(p)

func whole(u):return u[0].hp.all(func(v):return v>0.)
