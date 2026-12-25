extends "perf.gd"
# Things drawn with their square (bundle.gd): the first hit takes the thing out
# of the square and shows its own mesh, alone and after loading a save.
#   QA_ONLY="7,29,1"   maps
func empty(row):
	var v=row[0].surface_get_arrays(0)[Mesh.ARRAY_VERTEX].slice(row[1],row[1]+row[2])
	var n=0
	for p in v:n+=int(p==Vector3.ZERO)
	return [n,v.size()]

func test(id):
	g.run_seed=4415
	visit(id)
	var store=g.arena.wreckage
	var kinds={}
	var held=0
	for i in store.targets.size():
		var t=store.targets[i]
		if not t.has("bundle"):continue
		held+=1
		if not kinds.has(t.kind):kinds[t.kind]=i
	print("BUNDLE map ",id," things in squares ",held," kinds ",kinds.keys())
	check(held>20,"few things in squares")
	var rows={}
	for kind in kinds:
		var t=store.targets[kinds[kind]]
		rows[kind]=t.bundle.duplicate()
		for row in t.bundle:
			check(row[3].layers==0,kind+" is drawn twice")
			var own=row[3].mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			var there=row[0].surface_get_arrays(0)[Mesh.ARRAY_VERTEX].slice(row[1],row[1]+row[2])
			check(there==row[3].transform*own,kind+" stands elsewhere in its square")
		store.hit(g,t,0,t.pos,int(t.max*.4),Vector2.RIGHT)
		check(not t.has("bundle"),kind+" was hit and stays in the square")
		for row in rows[kind]:
			if is_instance_valid(row[3]):check(row[3].layers==1,kind+" was hit and is not seen")
			if DisplayServer.get_name()!="headless":
				var e=empty(row)
				check(e[0]==e[1],kind+" still stands in the square, %d of %d gone"%e)
	var data=store.export_state()
	visit(id)
	store=g.arena.wreckage
	store.restore(g,data)
	for kind in kinds:
		var t=store.targets[kinds[kind]]
		check(not t.has("bundle"),kind+" from a save stays in the square")
		for n in t.parts:
			if is_instance_valid(n):check(n.layers==1,kind+" from a save is not seen")
	await process_frame

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.mobile=false
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	for id in option("QA_ONLY","7,29,1").split(","):await test(int(id))
	await done()
