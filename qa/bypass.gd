extends "operation.gd"
const Road=preload("res://district.gd")

func approach(i):
	var d=g.arena.detour
	var p=d.nodes[i]+Road.street(0,d.side*1.22)
	g.player.position=g.surface(p)
	g.camera.position=g.world(p)+Vector3(0,23,27)
	g.story.district.reveal(p,.5)
	g.story.find_near(g,p)
	g.op.front.tick(g,.016)
	check(g.story.near and g.story.near.kind=="detour","unavailable radio or cache")
	g.interact()

func run():
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.mobile=true
	g.language=1
	g.chosen_seed=4242
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	var d=g.arena.detour
	var coords=d.nodes.duplicate()
	check(d.active and (d.route.size()==26 or g.arena.area) and d.nodes.size()==2,"missing road")
	approach(0)
	d.tick(g,4.5)
	check(d.s.phase==1 and d.s.found,"interact")
	await snap("radio")
	g.player.position=Vector3.ZERO
	d.tick(g,9.)
	check(d.s.progress<4.6,"progress far from transmitter")
	resume()
	await process_frame
	d=g.arena.detour
	check(d.nodes==coords and d.s.phase==1 and d.s.progress>=4.5,"radio restored")
	g.player.position=g.surface(coords[0]+Road.street(0,d.side*1.22))
	d.tick(g,5.51)
	check(d.s.phase==2,"second target")
	g.choice("atlas")
	await snap("blackbox-map")
	g.choice("return")
	var total=g.op.s.caches
	var tools=g.tools
	approach(1)
	await snap("blackbox")
	d.interact(g)
	check(g.tools==tools+1 and g.op.s.caches==total+1 and not d.pickup.visible,"single payout")
	check(("secret."+str(g.op.s.map)) in g.account.codex,"codex discovery")
	resume()
	await process_frame
	d=g.arena.detour
	d.interact(g)
	check(d.s.phase==3 and not d.pickup.visible and g.tools==tools+1 and g.op.s.caches==total+1,"claimed cache on resume")
	print("Signal, distance, save and resume twice, unique loot")
	await done()
