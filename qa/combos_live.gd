extends "combos.gd"
# As a player meets it: the horde keeps coming, the gun never stops.
func run():
	part=9
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.language=1
	g.mobile=false
	g.chosen_seed=4422
	shown=true
	g.choice("hq")
	g.choice("practice_build")
	c=g.mix
	g.choice("return")
	clearing()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var out=[]
	for row in [[9,0,1,21],[4,1,3,-1],[9,3,2,-1],[4,2,4,16],[21,1,0,-1]]:
		scrub()
		c.sweep()
		arm(row[0],row[1],row[2],row[3])
		c.under=1
		c.nade=0
		var worst=0.
		var begin=Time.get_ticks_usec()
		var frames=0
		var fed=0
		var last=begin
		# A slow machine gets the same fight, only over a longer time
		while last-begin<7000000 or frames<420 and last-begin<40000000:
			g.preview=false
			g.drill.table.feed(g,1./60.)
			g.preview=true
			fed=maxi(fed,g.enemies.size())
			g.player.health=120.
			g.state="play"
			var z=g.nearest(g.flat(g.player),14.)
			if z:g.aim=g.flat(g.player).direction_to(g.flat(z))
			if g.reload_time<=0. and g.shot_time<=0.:g.shoot()
			if c.ready<=0.:c.throw(g,g.aim)
			g.tick(1./60.)
			await process_frame
			var now=Time.get_ticks_usec()
			if frames>30:worst=maxf(worst,(now-last)*.001)
			last=now
			frames+=1
		check(fed>=8,"horde did not come %d"%fed)
		check(c.shots.size()<=c.SHOTS and c.pools.size()<=18,"limits")
		out.append("%s: %d fps, worst %.0f ms, most %d zombies, kills %d"%[c.title(g),frames*1000000/maxi(1,last-begin),worst,fed,g.kills])
		await snap("live-%d%d%d"%[row[0],row[1],row[2]])
	for line in out:print(line)
	await done()
