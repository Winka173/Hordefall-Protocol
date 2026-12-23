extends SceneTree
const District=preload("res://district.gd")
var game
var errors=[]
var regions=false
var map_id=-1
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()

func check(value,desc):
	if not value:errors.append(str(map_id, "/", game.story.zone," ",desc))

func run():
	game.sound.settings(false,false)
	game.setting_fx=false
	if regions:
		game.launching=true
		game.chosen_seed=int(OS.get_environment("QA_MAP_SEED")) if OS.has_environment("QA_MAP_SEED") else 53808
	game.start(false,"expedition" if regions else "story")
	game.choice("skip")
	var normal=District.street(0,1)
	var total=0
	var interactions=0
	for zone in (30 if regions else 17):
		if regions:
			map_id=zone
			game.op.s.map=zone
			game.story.zone=game.op.FORMS[zone]
			game.room=3 if zone==29 else 1
			game.expedition=game.Expedition.new()
			game.op.team=game.op.Squad.new()
			game.op.director=game.op.Events.new()
			game.op.threat=game.op.Threat.new()
			game.begin(120)
		elif zone<12:
			game.story.zone=zone
			game.begin(120)
		elif zone<16:
			game.story_mode=false
			game.mode="classic"
			game.room=[1,3,4,7][zone-12]
			game.begin(120)
		else:game.start(false,"range")
		var sites=game.arena.get_meta("district")
		game.refresh_flow(Vector2.ZERO)
		if regions:
			check(sites.buildings.size()>=10,"lot count")
			for p in game.expedition.evac.sites:check(game.flow.has(game.nav_cell(p)),"evacuation access")
			for obj in game.op.front.objects:
				var reached=false
				for key in game.flow:
					if game.nav_point(key).distance_to(obj.pos)<1.95:
						reached=true
						break
				check(reached,"out of reach "+str(obj.kind))
			for event in game.op.director.jobs:check(game.flow.has(game.nav_cell(event.pos)),"radio objective")
		for house in sites.buildings:
			total+=1
			var p=house[0]
			check(house[4].bounds.size()==14,"missing wall sections")
			for part in [house[1],house[2],house[4].parts[2]]:
				var min_dist=100.
				var projected=100.
				for v in part.mesh.get_faces():
					var pos=part.global_transform*v
					var ground=Vector2(pos.x,pos.z)
					min_dist=minf(min_dist,absf(ground.dot(normal)))
					projected=minf(projected,absf((ground-Vector2(0,pos.y*27./22.15)).dot(normal)))
				check(min_dist>6.95,"mesh on road "+str(min_dist))
				check(projected>4.73,"roof covering lane "+str(projected))
			var front=Vector2.DOWN.rotated(-house[3])
			check(front.dot(normal)*p.dot(normal)<-9.7,"entrance faces away")
			for x in [-4,4]:
				for y in [-3.3,4.2]:
					var corner=p+Vector2(x,y).rotated(-house[3])
					check(absf(corner.dot(normal))>District.HALF_ROAD+1,"building in road")
			for i in 12:
				var door=p+front*i*.5
				check(door.distance_to(game.resolve(door,.41))<.001,"blocked entrance "+str(door))
				for drum in game.arena.barrels:
					check(door.distance_to(drum[0])>1.12,"drum at entrance "+str(drum[0]))
		if not regions and zone>=12:
			await process_frame
			continue
		for spot in game.story.spots:
			interactions+=1
			var p=spot.pos
			check(game.resolve(p,.36).distance_to(p)<.01,"blocked loot "+str(p))
			var access=false
			for key in game.flow:
				if game.nav_point(key).distance_to(p)<1.33:
					access=true
					break
			check(access,"no route to "+str(p))
		await process_frame
	print("Checked 30 region configurations, " if regions else "Checked 12 story sectors, 4 arcade stations, range, ",total," facades, ",interactions," points. Issues ",errors)
	game.sound.settings(false,false)
	await create_timer(.4).timeout
	quit(0 if errors.is_empty() else 1)
