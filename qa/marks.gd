extends "operation.gd"
# No ground circle may remain. Warnings and spills must still show, and reach
# the edge of the area they stand for. Writes qa/p19-marks-*.png.
const Marks=preload("res://ground_marks.gd")
func extent(node):
	var far=0.
	for item in [node,node.get_child(0)]:
		if item.mesh:
			for v in item.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:far=maxf(far,Vector2(v.x,v.z).length())
	return far

func toruses(node):
	var n=0
	for child in node.get_children():
		if child is MeshInstance3D and (child.mesh is TorusMesh):n+=1
		n+=toruses(child)
	return n

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.account.classes=range(16)
	g.job=3
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	var p=g.flat(g.player)
	for r in [.9,2.,3.4]:
		var warn=g.disc(p,r,"ff5824",.26,"crack")
		check(absf(extent(warn)-r)<.07,"warning reach %.2f / %.2f"%[extent(warn),r])
		var spill=g.disc(p,r,"bcf945",.3,"pool")
		check(extent(spill)<=r+.01 and extent(spill)>r*.7,"spill reach %.2f / %.2f"%[extent(spill),r])
		var plain=g.disc(p,r,"ffffff",.3)
		check(plain.mesh==null and plain.get_child(0).mesh==null,"holder is visible")
		for node in [warn,spill,plain]:node.queue_free()
	g.choice("cast")
	g.op.team.command=1
	g.op.team.anchor=p+Vector2(2,1)
	for i in 3:g.op.threat.spawn(g,p+Vector2(3.+i,-3.+i*2),0,false)
	var z=g.enemies[-1]
	g.warning_circle(z,p+Vector2(-3,1.2),2.4,1.2,1)
	g.warning_circle(z,p+Vector2(1.6,3.2),1.5,1.2,1)
	g.pools.append([p,p+Vector2(-4,-3),g.disc(p+Vector2(-4,-3),1.96,"bcf945",.31,"pool"),g.object("abef38"),.0,""])
	g.drop(p+Vector2(1.2,-1.6),4)
	for i in 21:g.advance(1./30.)
	for i in 3:await process_frame
	await snap("marks-early")
	for i in 11:g.advance(1./30.)
	g.reload_time=.8
	await snap("marks-late")
	g.reload_time=0.
	g.op.team.command=2
	g.op.team.target=z
	g.parts=[2]
	g.ranks=[1]
	await snap("marks-focus")
	check(toruses(g.level)==0,"%d ring meshes"%toruses(g.level))
	g.choice("journal")
	await snap("marks-map")
	await done()
