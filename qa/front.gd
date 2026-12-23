extends "operation.gd"
const F=preload("res://fixtures.gd")
const Road=preload("res://district.gd")
func frame(p,tag):
	g.player.position=g.surface(p)
	g.camera.position=g.world(p)+Vector3(0,23,27)
	g.story.district.reveal(p,.4)
	g.story.find_near(g,p)
	g.op.front.tick(g,.016)
	await snap("front-"+tag)

func use(o):
	var p=o.pos+Road.street(0,-1.18*signf(o.pos.dot(Road.street(0,1))))
	g.player.position=g.surface(p)
	g.story.find_near(g,p)
	g.op.front.tick(g,.01)
	check(g.story.near and g.story.near.kind=="fixture","missing prompt")
	g.interact()

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.chosen_seed=4242
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	var f=g.op.front
	var ids={6:true}
	var mats={}
	for plan in F.PLANS:
		ids[plan[0]]=true
		for id in plan[2]:ids[id]=true
	for id in 60:
		check(id in ids,"unreachable "+str(id))
		mats[F.MAT[id]]=true
		var n=F.model(g.level,id)
		check(n.mesh.get_faces().size()>0,"empty "+str(id))
		n.queue_free()
	check(mats.size()==12,"missing material")
	for i in 7:
		var args=[[2,0,false,false],[2,2,false,false],[0,2,false,false],[1,7,false,false],[0,0,false,false],[0,2,true,false],[0,0,false,true]][i]
		check(f.state_for.callv(args)==i,"sector "+str(i))
	await frame(Road.street(-27,-4),"verge")
	await frame(Road.street(28,3),"shops")
	g.language=1
	var wreck=f.sites[0].slots[0].target
	check(wreck.bounds.size()==4,"partial wreck")
	for section in [0,3]:
		var point=wreck.bounds[section][0]
		g.arena.wreckage.shot(g,point,Vector2.LEFT,260.)
		check(wreck.intact==(section==0),"component "+str(section))
	var powered=f.sites.filter(func(a):return a.slots.size()==3)
	check(powered.size()>0,"no generator")
	if not powered:
		await done()
		return
	var a=powered[0]
	var generator=a.slots[1]
	var i=generator.site
	use(generator)
	check(a.s.on,"power")
	await frame(g.flat(g.player),"generator")
	g.arena.wreckage.shot(g,generator.pos,Vector2.DOWN,72)
	check(not a.s.on and f.alive(generator),"generator trip")
	use(generator)
	check(a.s.on and a.s.hp[1]==generator.max,"repair")
	use(a.slots[0])
	check(a.s.done,"reward")
	var state=f.pack()
	g.op.panel(g,"atlas")
	await snap("front-map")
	g.op.panel(g,"play")
	resume()
	await process_frame
	f=g.op.front
	check(not f.sites[0].slots[0].target.intact,"vehicle collapsed after reload")
	check(f.pack().sites[i].hp==state.sites[i].hp and f.sites[i].s.done and f.sites[i].s.on,"restore")
	var target=f.sites[i].slots[1]
	g.detonate(target.pos,1.6,330)
	check(not f.alive(target) and not f.sites[i].s.on,"power outage")
	check(not g.arena.walls.has(target.wall),"wall")
	for j in 19:g.tick(.021)
	await snap("front-blast")
	resume()
	await process_frame
	f=g.op.front
	check(not f.alive(f.sites[i].slots[1]),"destruction persistence")
	var b=g.story.district.buildings.back()
	await frame(b[0],"inside")
	g.op.s.map=19
	g.story.zone=g.op.FORMS[19]
	g.room=2
	g.expedition=g.Expedition.new()
	g.op.team=g.op.Squad.new()
	g.op.director=g.op.Events.new()
	g.op.threat=g.op.Threat.new()
	g.begin(120)
	check(g.arena.night,"night setup")
	g.player.position=g.surface(Road.street(29,-4))
	for j in 8:g.tick(.034)
	await frame(Road.street(29,-4),"night")
	print("60 fixtures, 12 materials, 24 sites, seven states")
	await done()
