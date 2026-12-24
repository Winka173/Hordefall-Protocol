extends SceneTree
# Sweeps many seeds over every layout 6 sector without loading a run. Seeded
# extras must stay off doorways, out of drums and out of the supply lane.
const Region=preload("res://region.gd")
const Road=preload("res://district.gd")
var errors={}
func _initialize():run.call_deferred()

func gap(p,w):
	var q=(p-w[0]).rotated(w[1]).abs()-w[2]
	return q.max(Vector2.ZERO).length()+minf(0.,maxf(q.x,q.y))

func run():
	var forms=preload("res://operation.gd").FORMS
	var angle=Road.FORWARD.angle()
	var seeds=int(OS.get_environment("QA_SEEDS")) if OS.has_environment("QA_SEEDS") else 8
	var some=OS.get_environment("QA_ONLY").split(",",false)
	for id in forms.size():
		if some and str(id) not in some:continue
		for k in seeds:
			var arena=preload("res://scenery.gd").new()
			root.add_child(arena)
			arena.layout_seed=1000+k*7919+id*13
			arena.region=id
			arena.layout_version=Region.VERSION
			arena.half_length=54. if id==29 else 42.
			arena.generate(1,forms[id])
			for house in arena.get_meta("district").buildings:
				var front=Vector2.DOWN.rotated(-house[3])
				for i in 13:
					var p=house[0]+front*i*.5
					for w in arena.walls:
						if gap(p,w)<.42:errors["%d blocked door %s"%[id,p.rotated(-angle).round()]]=true
					for b in arena.barrels:
						if p.distance_to(b[0])<1.13:errors["%d drum at door %s"%[id,b[0].rotated(-angle).round()]]=true
			for w in arena.walls:
				for b in arena.barrels:
					if gap(b[0],w)<.32:errors["%d drum in a wall %s"%[id,b[0].rotated(-angle).round()]]=true
				if arena.area:continue
				var spot=w[0].rotated(-angle)
				# The downed helicopter on map 12 is meant to close the middle.
				if absf(spot.y)>9. or absf(spot.x)>41. or id==12 and absf(spot.x)<6.:continue
				for x in range(-82,83):
					if gap(Road.street(x*.5,0),w)<1.37:errors["%d supply lane %s"%[id,spot.round()]]=true
			# A planned map has many roads: each keeps its crown free, except at the
			# two barricades the seed puts up.
			if arena.area:
				for r in arena.area.roads:
					if r.half<2.9:continue
					var lane=arena.area.Lane.new(r.points)
					for x in int(lane.hi):
						var p=lane.at(x+.5)
						if not arena.area.inside(p) or arena.area.shut.any(func(v):return v.distance_to(p)<9.):continue
						for w in arena.area.walls(p):
							if gap(p,w)<1.37:errors["%d supply lane %s"%[id,w[0].round()]]=true
			arena.free()
		await process_frame
	print("Swept ",seeds," seeds. ","PASS " if errors.is_empty() else "FAIL ",errors.keys())
	quit(0 if errors.is_empty() else 1)
