extends Node
# Beds of embers in Ashland that never went out. The two or three nearest to the
# player burn openly, which hurts whoever is lured into them, dead or living.
var arena
var seats=[]
var g
var clock=0.

func _process(dt):
	if g==null:
		var n=arena.get_parent()
		while n and not ("fx_field" in n and "op" in n):n=n.get_parent()
		if n==null or n.arena!=arena or n.fx_field==null or n.player==null:return
		g=n
	if g.state!="play":return
	clock-=dt
	if clock>0.:return
	clock=1.4
	var p=g.flat(g.player)
	var near=seats.filter(func(s):return s.distance_squared_to(p)<520.)
	near.sort_custom(func(a,c):return a.distance_squared_to(p)<c.distance_squared_to(p))
	for s in near.slice(0,2 if g.reduced else 3):
		# Somebody standing on it already gets a moment to step aside.
		if s.distance_to(p)>1.6 and not g.fx_field.fires.any(func(f):return f[0].distance_to(s)<.8):g.fx_field.fire(g,s,4.4,"",1.)
