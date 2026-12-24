extends "operation.gd"

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=3428
	g.language=1
	g.mobile=true
	g.choice("hq")
	var a=g.account
	for j in 16:
		g.job=j
		g.choice("service")
		g.choice("wear_3")
		check(not a.uniforms.has(j),"locked commander")
		a.mastery[j]=80
		g.choice("wear_1")
		check(a.uniforms.get(j)==1,"first patch")
		a.mastery[j]=380
		g.choice("wear_2")
		check(a.uniforms.get(j)==2,"veteran")
		a.mastery[j]=580
		g.choice("wear_3")
		check(a.uniforms.get(j)==3,"commander")
		check(g.desk.Mastery.LOADOUT[j] in g.desk.Research.options(a,j,false),"elite loadout")
		g.choice("return")
	g.job=2
	await snap("field-brief")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.01)
	check(crowned(),"missing helmet")
	var drone=g.op.team.units[0]
	drone.hp=20
	drone["rounds"]=7
	g.choice("forge")
	g.choice("subtype")
	g.choice("return")
	check(g.op.team.units[0].id==1 and g.op.team.units[0].hp==20 and g.op.team.units[0].rounds==7,"drone refit")
	g.camera.size=4.1
	await snap("field-commander")
	resume()
	check(crowned(),"helmet after restore")
	check(g.op.team.units[0].id==1 and g.op.team.units[0].rounds==7,"refit after restore")
	g.kills=346
	g.op.s.won=true
	g.op.s.won_at=517
	g.op.s.overtime=363.
	g.op.finish(g,true)
	g.op.finish(g,true)
	check(a.service[2].runs==1 and a.service[2].kills==346 and a.service[2].fastest==517,"unique record")
	g.menu()
	g.desk.open(g,"brief")
	g.choice("service")
	await snap("field-record")
	g.choice("return")
	check(g.state=="brief","return to loadout")
	print("16 classes, uniform gates, elite loadouts, restore, personal best")
	await done()

# The headgear is part of the one mesh drawn on the head. The commander set
# must be worn and must differ from a recruit's.
func crowned():
	var a=g.player
	if a.look.is_empty() or a.head.mesh==null or a.look.rank!=3:return false
	var plain=a.look.duplicate(true)
	plain.rank=0
	return a.head.mesh.surface_get_array_len(0)>preload("res://wardrobe.gd").mesh("head",plain).surface_get_array_len(0)
