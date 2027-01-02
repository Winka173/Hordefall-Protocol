extends Node
# The electrical hazard of Reactor Zero. A transformer that is shot to pieces
# overloads, and the coolant that leaked around the bases carries the current.
# Uses the street reactions in elements.gd, so guns with arc rounds work on the
# pools as well.
var arena
var units=[]         # [wreckage target, place, direction]
var pools=[]
var spent=[]
var g

func _process(_dt):
	if g==null:
		var n=arena.get_parent()
		while n and not ("fx_field" in n and "op" in n):n=n.get_parent()
		if n==null or n.arena!=arena or n.fx_field==null or n.op.front==null or n.player==null:return
		g=n
		for p in pools:
			if g.fx_field.wet.any(func(w):return w.distance_to(p)<1.):continue
			g.fx_field.wet.append(p)
			g.disc(p,3.2,"2c525e" if arena.night else "5f9a9c",.34 if arena.night else .3,"pool")
		# What a save already left broken stays quiet.
		for u in units:spent.append(not up(u))
		return
	if g.state!="play":return
	for i in units.size():
		if spent[i] or up(units[i]):continue
		spent[i]=true
		g.op.elements.fixture(7,units[i][1],units[i][2])

func up(u):return u[0].intact and u[0].hp.any(func(v):return v>0.)
