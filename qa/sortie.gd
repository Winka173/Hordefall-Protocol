extends "res://../qa/wild.gd"
const D=preload("res://district.gd")
func stage(site):
	setup()
	if site!="":game.choice(site)
	game.training_pack=false
	game.mouse_mode=false
	game.move_id=1
	game.player.visible=false
	for z in game.enemies:z.queue_free()
	game.enemies.clear()
	game.training_pack=true
	game.firing=false
	game.stick=Vector2.ZERO
	game.sound.settings(true,false)

func _process(_delta):
	frame+=1
	if frame<390:
		if frame==0:
			stage("airfield")
			card("DAWN AIRFIELD   /   1.6","Đường băng và bãi đỗ")
		if frame<168:
			camera(D.street(-12.,12.82).lerp(Vector2.ZERO,smoothstep(0.,168.,frame)),11.+25.*smoothstep(0.,168.,frame))
		elif frame<284:
			card("HANGAR 07","Nhà chứa máy bay")
			camera(D.street(-8.9+float(frame-168)/62.,-13.1),13.86-1.63*smoothstep(168.,284.,frame))
		else:
			card("TOWER","Tháp điều khiển")
			camera(D.street(-1.+float(frame-284)/73.,13.89),12.32)
	elif frame<570:
		if frame==390:stage("fort")
		if frame<476:
			card("FORT 07","Doanh trại và trại giam")
			camera(D.street(-10.+(frame-390)*.064,-10.6),16.1)
		else:
			card("FORT 07","Kho quân dụng và tháp canh")
			camera(D.street(-9.+(frame-476)*.078,12.),15.03)
	elif frame<919:
		if frame==570:
			stage("airfield")
			card("RESCUE   /   12","Lên xe và mở đường")
			game.player.visible=true
			game.player.position=game.world(D.street(5.64,2.14))
			equip(1)
			for i in 5:game.spawn(1+i%2,D.street(-.63-i*1.41,-1.5+.52*cos(i)))
			game.training_pack=false
		if frame==622:
			game.choice("interact")
			if not game.convoy.driving:print("FAIL boarding")
		if frame==812:game.choice("interact")
		if frame<622:
			game.aim=-D.street(0,1)
			game.stick=Vector2(.65,-.76/1.48)*.77
		elif frame<812:
			game.move_id=1
			game.stick=Vector2(-.76,-.65/1.48).normalized() if frame<789 else Vector2.ZERO
		else:
			game.aim=D.street(-1,0)
			game.stick=Vector2.ZERO
			card("RESCUE   /   12","Xuống xe và tiếp tục chiến đấu")
		game.tick(dt)
		camera(game.flat(game.player).lerp(D.street(-1.,-1.),.22),10.86+2.7*sin((frame-570)*PI/349.))
	elif frame<1279:
		if frame==919:
			stage("airfield")
			game.player.visible=true
			game.player.position=game.world(D.street(-4.,3.1))
			game.aim=D.street(.72,-.69).normalized()
			base=game.flat(game.player)+game.aim*7.4
			card("AIR SUPPORT","Đánh dấu mục tiêu và gọi máy bay yểm trợ")
			for i in 16:game.spawn(1+i%6,base+game.aim.orthogonal()*(.67*i-5.)+game.aim*sin(i*1.31))
		if frame==959:game.choice("airstrike")
		var tick=dt*(.57 if frame>1000 and frame<1176 else 1.)
		game.player.rotation.y=atan2(game.aim.x,game.aim.y)
		game.convoy.update(game,tick)
		game.advance(tick)
		game.update_effects(tick)
		game.update_fallen(tick)
		game.track(tick)
		camera(base+Vector2(0,-1.8),18.8-4.3*smoothstep(1090.,1266.,frame))
	elif frame<1954:
		var f=(frame-1279)%225
		var idx=(frame-1279)/225
		if frame==1279:
			stage("")
			subject=game.arena.wreckage.targets[1]
			game.player.visible=true
		var section=[0,5,2][idx]
		if f==0:
			var dir=Vector2(1 if section%2==0 else -1,0).rotated(-subject.yaw)
			game.player.position=game.world(subject.bounds[section][0]-dir*4.18)
			game.aim=dir
			equip(16)
			card("ROCKET TUBE   /   "+str(idx+1)+" · 6",["Góc sau bên trái","Góc trước bên phải","Mất nửa thân xe"][idx])
		if f==34:game.shoot()
		if f==38 and subject.hp[section]>0.:print("FAIL car ",section)
		game.tick(.016 if f<86 else .038)
		camera(subject.pos.lerp(game.flat(game.player),.15),9.41-1.11*smoothstep(0.,225.,f))
	elif frame<2914:
		var f=(frame-1954)%240
		var idx=(frame-1954)/240
		if frame==1954:
			stage("airfield")
			subject=game.arena.wreckage.targets[0]
			game.player.visible=true
		var j=[6,9,3,0][idx]
		if f==0:
			var wall=subject.bounds[j]
			var outside=Vector2(0,-1) if j<4 else Vector2(-1 if j==6 else 1,0)
			var dir=-outside.rotated(-subject.yaw)
			game.player.position=game.world(wall[0]-dir*3.11)
			game.aim=dir
			equip(16)
			card("HANGAR   /   "+str(idx+1)+" · 7",["Góc cửa bên trái","Góc cửa bên phải","Tường sau và mái","Sập nhà chứa máy bay"][idx])
		if f==31:game.shoot()
		if f==38 and subject.hp[j]>0.:print("FAIL house ",j)
		game.advance(dt)
		var step=.016 if f<93 else .039
		game.player.rotation.y=atan2(game.aim.x,game.aim.y)
		game.player.animate(step,0.,0.)
		game.update_effects(step)
		game.track(step)
		camera(subject.pos.lerp(game.flat(game.player),.106),15.27+.61*cos(frame*.017))
	else:
		quit()
	if frame==2895:game.sound.settings(false,false)
	return false
