extends SceneTree
var game
var title=Label.new()
var sub=Label.new()
var frame=-1
var dt=1./60.
var focus
var subject
var samples="stills" in OS.get_cmdline_user_args()
var rate=1.
var seen=0
var base
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	game.sound.settings(not samples,false)
	game.setting_music=false
	game.language=1
	game.shake_setting=1.
	for label in [title,sub]:
		root.add_child(label)
		label.add_theme_font_override("font",preload("res://BarlowCondensed-ExtraBold.ttf"))
		label.add_theme_color_override("font_outline_color",Color("181515"))
		label.add_theme_constant_override("outline_size",9)
	title.add_theme_font_size_override("font_size",44)
	title.add_theme_color_override("font_color",Color("ffe457"))
	title.position=Vector2(38,22)
	sub.add_theme_font_size_override("font_size",25)
	sub.position=Vector2(39,77)

func card(a,b):
	title.text=a
	sub.text=b

func setup(zone=-1):
	game.start(false,"range" if zone<0 else "story")
	if zone>=0:
		game.choice("skip")
		game.room=mini(7,zone)
		game.story.zone=zone
		game.begin(120)
		for d in game.drops:
			d[2].queue_free()
			d[3].queue_free()
		game.drops.clear()
	game.mobile=false
	game.mouse_mode=false
	game.move_id=1
	game.firing=false
	game.hud.visible=false
	game.training_pack=true
	seed(771)
	for z in game.enemies:z.queue_free()
	game.enemies.clear()
	game.stick=Vector2.ZERO

func equip(id):
	game.primary=id
	game.gun=id
	game.ammo[id]=game.CAPACITY[id]
	game.player.equip(id,[])
	game.shot_time=0.
	game.reload_time=0.

func camera(point,size):
	game.camera.position=game.world(point)+Vector3(0,23,27)
	game.camera.size=size

func _process(_dt):
	frame+=1
	if frame<264:
		if frame==0:
			setup()
			card("ROTGUN   /   1.5","Chạy bắn và lăn né")
			equip(1)
			game.player.position=Vector3(-3.8,0,1.68)
			for i in 5:game.spawn(2,Vector2(-3.4+i*1.75,-4.62))
		game.stick=Vector2.RIGHT*.52 if frame<124 else (Vector2.LEFT*.62 if frame>162 else Vector2.ZERO)
		var z=game.nearest(game.flat(game.player),14.)
		if z:game.aim=game.flat(game.player).direction_to(game.flat(z))
		game.firing=frame>7 and (frame<71 or frame>118)
		if frame==80:game.dash()
		rate=.36 if frame>=76 and frame<142 else 1.
		game.tick(dt*rate)
		camera(game.flat(game.player)*.63+Vector2(0,-.97),8.4-1.71*sin(PI*frame/264.))
	elif frame<1164:
		var idx=(frame-264)/180
		var f=(frame-264)%180
		if f==0:
			setup()
			equip([27,26,31,25,28][idx])
			var ids=[[21,22],[23,24],[25,27],[26],[28]][idx]
			card(["DRAGGER   /   HOPPER","HEMLOCK   /   ACID TOAD","VAULTER   /   WEAVER","FOURFOLD","SICKLE"][idx],["Trườn bằng tay và bật nhảy một chân","Loạt đạn máu và vũng axit","Bật nhảy và vồ mồi","Giơ bốn tay rồi đập đất","Chém bằng hai lưỡi hái"][idx])
			game.player.position=Vector3(0,0,1.61)
			for j in ids.size():
				game.spawn(1,Vector2(-1.99+j*3.98,-3.87 if idx==1 else -2.58),ids[j])
				game.enemies.back().variant_timer=.29+j*.45
				game.enemies.back().cooldown=.6
		game.stick=Vector2.RIGHT*.45 if f>63 and f<107 else Vector2.ZERO
		var z=game.nearest(game.flat(game.player),14.)
		if z:game.aim=game.flat(game.player).direction_to(game.flat(z))
		game.firing=f>127
		game.tick(dt)
		camera(Vector2(.1,.07 if idx!=1 else -.65),8.3 if idx==1 else 7.15-.87*sin(f*PI/180.))
	elif frame<1836:
		var idx=(frame-1164)/84
		var f=(frame-1164)%84
		if f==0:
			setup()
			game.training_pack=false
			equip(25+idx)
			game.player.position=Vector3(-.12,0,2.21)
			for i in 7:game.spawn(i%6+1,Vector2(-2.62+.8*i,-3.04+.54*(i%2)))
			card(game.GUNS[game.gun],game.hud.Locale.vi(game.Arms.INFO[game.gun]))
		game.aim=Vector2(-.08+.16*f/84.,-1).normalized()
		game.firing=f>10 and f<58
		game.tick(dt)
		camera(Vector2(0.,-.44),8.95)
	elif frame<2316:
		var idx=(frame-1836)/120
		var f=(frame-1836)%120
		if f==0:
			setup([0,1,3,7][idx])
			subject=game.story.district.buildings[-1]
			base=subject[0]
			focus=Vector2.DOWN.rotated(-subject[3])
			game.player.position=game.world(base+focus*6.94)
			card(preload("res://outposts.gd").SIGNS[subject[4].outpost],"Hòm súng    /    "+game.GUNS[game.story.spots[9].id])
		game.aim=-focus
		var d=-focus*float(f>22 and f<103)
		game.stick=Vector2(d.x,d.y/1.48).normalized()
		game.tick(dt)
		camera(base+focus*.83,10.78-1.06*smoothstep(0.,120.,f))
	elif frame<2766:
		var idx=(frame-2316)/90
		var f=(frame-2316)%90
		if f==0:
			setup([0,1,3,6,2][idx])
			for car in game.arena.wreckage.targets:
				if car.get("fleet",-1)==idx:
					subject=car
					break
			game.player.visible=false
			card(preload("res://fleet.gd").MODELS[idx],"Phá huỷ từng phần")
		if f==31:
			game.arena.wreckage.hit(game,subject,0,subject.bounds[0][0],144.,Vector2.RIGHT)
			game.sound.play("shotgun")
		game.update_effects(dt)
		camera(subject.pos+Vector2(.24-f*.005,0),7.48+.81*smoothstep(22.,65.,f))
	else:
		print("Wild showcase frames ",frame)
		quit()
	if frame==2753:game.sound.settings(false,false)
	if samples and (frame in [45,96,132,317,394,528,715,901,1080] or (frame>=1164 and frame<1836 and (frame-1164)%84==27) or (frame>=1836 and frame<2316 and (frame-1836)%120 in [4,99]) or (frame>=2316 and (frame-2316)%90==14)):take.call_deferred(frame)
	return false

func take(id):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/wild16-"+str(id)+".png"))
