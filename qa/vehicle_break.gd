extends "operation.gd"
# Sheet: each vehicle whole, then with its front, middle and rear shot away.
const Garage=preload("res://garage.gd")
func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.hud.visible=false
	var shots=[]
	var rng=RandomNumberGenerator.new()
	rng.seed=4
	var at=Garage.Road.FORWARD.normalized()*70.
	for kind in ["sedan","van","bus","army","apc"]:
		for cut in 4:
			var ink=Garage.livery(kind,Garage.PAINTS[4],rng)
			var t=Garage.put(g.arena,at,.9,kind,0,Garage.look(ink[0],ink[1],0,rng))
			var last=t.bounds.size()
			var index=[-1,last-1,last/2,0][cut]
			if index>=0:
				var w=t.bounds[index]
				g.arena.wreckage.hit(g,t,index,w[0],999.,Vector2.RIGHT.rotated(-t.yaw))
			for i in 70:g.update_effects(1./30)
			g.arena.sun.light_energy=1.6
			g.camera.position=g.surface(at)+Vector3(0,23,27)
			g.camera.size=9. if kind!="bus" else 12.
			g.pyro.reset()
			await process_frame
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			img.resize(480,270,Image.INTERPOLATE_LANCZOS)
			shots.append(img)
			at+=Garage.Road.FORWARD.normalized()*16.
	var sheet=Image.create(1920,270*5,false,Image.FORMAT_RGB8)
	for i in shots.size():sheet.blit_rect(shots[i],Rect2i(0,0,480,270),Vector2i(i%4*480,i/4*270))
	sheet.save_png(ProjectSettings.globalize_path("res://../qa/vehicles-destruction.png"))
	done()
