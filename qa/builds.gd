extends "operation.gd"
const Strains=preload("res://strains.gd")
const A=preload("res://adaptation.gd")
const M=preload("res://mastery.gd")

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
	g.bag.on=false
	g.tick(.01)
	kill()
	var t=g.op.threat
	var s=g.op.s
	var b=g.op.build
	check(A.GUN_TAG.size()==g.GUNS.size() and A.PART_TAG.size()==g.PARTS.size(),"tag dimensions")
	for i in 90:
		t.spawn(g,Vector2(6,0),0,false,i)
		var z=g.enemies.back()
		var pool=[g.op.tactics.CORES[t.Specimens.core(i)]] if z.get_meta("core_hp",-1)>0 else A.FAMILIES[A.LINEAGE[i]]
		check(A.organ(g,z) in pool,"organ lineage")
		g.enemies.erase(z)
		z.queue_free()
	for i in 20:
		if i!=4:g.attach(i)
	g.parts=[]
	g.ranks=[]
	for i in [13,16,11]:g.attach(i)
	b.s.mod=1
	b.s.gear=[2,2,2,2,2]
	b.s.loot=[1,1,1,1,1,1,1,1]
	b.s.perk={"bleed":1,"burn":1}
	for i in 8:check(A.active(A.tags(g),i) and not A.active(A.PAIRS[i][0],i),"pair "+str(i))
	var p=g.flat(g.player)
	var blocked=g.arena.walls[0][0]
	var safe=g.loot_position(blocked)
	check(g.flow.has(g.nav_cell(safe)) and safe.distance_to(g.resolve(safe,.34))<.01,"loot access")
	g.drop(p,17)
	var item=g.drops.back()
	g.update_effects(.01)
	check(g.state=="play" and g.parts==[13,16,11],"no forced replacement")
	g.story.near=null
	g.offer_graft()
	g.interact()
	check(g.state=="parts","offer")
	g.choice("back")
	check(item in g.drops and g.state=="play","cancel keeps loot")
	g.offer_graft()
	g.interact()
	g.choice("slot_2")
	check(g.parts==[13,16,17] and item not in g.drops,"commit once")
	g.choice("skills")
	g.choice("forge")
	g.choice("links")
	await snap("synergies")
	g.choice("return")
	g.choice("return")
	t.spawn(g,Vector2(3,0),0,false,8)
	var target=g.enemies.back()
	for i in 12:t.noise(Vector2(i,0),"blast"+str(i),12.,2.,2.)
	check(t.sounds.size()==8 and t.hear(target,Vector2(3,0),12.)!=null and not target.has_meta("sleep"),"hearing")
	target.shield=45
	b.hit(g,target,true)
	check(target.shield==25 and target.burning>=1.75 and target.frozen>=1.1,"proc order")
	g.player.health=86
	A.killed(g,target)
	check(g.player.health==89,"bleed heal")
	g.enemies.erase(target)
	target.queue_free()
	b.s.loot[1]=2
	b.reloaded()
	check(b.s.loaded==0.,"early threshold")
	b.s.loot[1]=3
	b.reloaded()
	check(b.s.loaded==3.,"reload threshold")
	b.s.loot[6]=3
	g.spawn(1,g.flat(g.player)+Vector2(1.2,0),0,true)
	var near=g.enemies.back()
	b.shove(g)
	check(near.health<=0. or near.knock.length()>1.,"dash threshold")
	if g.enemies.has(near):
		g.enemies.erase(near)
		near.queue_free()
	s.endless=true
	s.tier=4
	check(Strains.roll(g,0,2).size()==2,"two traits before the Apex tier")
	s.tier=8
	for i in 32:
		check(Strains.roll(g,i,0)==[i],"budget")
		var combo=Strains.roll(g,i,2)
		check(combo.size()==(2 if i in Strains.PLATE or i in Strains.RUSH else 3),"compatible set")
		g.spawn(1,Vector2(3,0),0,true)
		var z=g.enemies.back()
		Strains.mark(z,combo)
		z.health=1
		Strains.recover(z,999)
		var hp=z.health
		Strains.recover(z,999)
		check(hp==z.health,"heal limit")
		if 9 in combo:
			Strains.tick(z,8.)
			check(z.shield==0,"veil")
		g.enemies.erase(z)
		z.queue_free()
	s.endless=false
	s.tier=0
	t.spawn(g,Vector2(4,0),0,false,10)
	Strains.mark(g.enemies.back(),[6,9,21])
	Strains.tick(g.enemies.back(),.75)
	resume()
	await process_frame
	var saved=g.enemies.back()
	check(Strains.list(saved)==[6,9,21] and saved.get_meta("veil")==6.25 and g.op.threat.sounds.size()==8,"elite restore")
	check(saved.get_meta("title")=="BLOOD + SHIELD + HASTE","elite label")
	kill()
	g.op.director.make(g,[30])
	g.op.director.tick(g,.1)
	var nests=g.enemies.filter(func(z):return z.has_meta("nest"))
	check(nests.size()==1,"event nest")
	if nests:
		g.op.threat.alpha.tick_nest(g,nests[0],8.)
		check(nests[0].get_meta("nest")[1]==3 and g.op.s.boss_adds==0,"standalone nest budget")
	g.account.mastery[0]=180
	g.kills=360
	M.evaluate(g)
	check(not g.op.s.order,"zone requirement")
	g.op.s.cleared=1
	var samples=g.account.samples
	g.op.finish(g,false)
	g.op.finish(g,false)
	check(g.op.s.order and g.account.samples==0 and g.op.s.reward>=2*(samples+3) and g.account.service[0].cross,"unique medal")
	M.evaluate(g)
	check(g.account.samples==0,"persistent medal")
	print("90 organ pools, 19 grafts, 8 synergies, 32 strains, sound, nest, rewards")
	await done()
