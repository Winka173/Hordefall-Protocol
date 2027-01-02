extends Node3D
const Heli=preload("res://old/heli_model.gd")
const PAINT="70745a"
const REST=Vector3(-3.4,1.16,-1.9)
const IMPACT=7.85
const SETTLE=9.46
const END=14.5
var recovery=preload("res://old/recovery.gd").new()
var hull
var burnt
var rotor
var tail
var hatch
var warning
var dust_timer=0.
var t=0.
var crashed=false
var spin=0.
var rescue=false
var engine
var kind=Heli.SAR
var low=false

func construct(game,evac=false,armed=false):
	rescue=evac
	kind=Heli.EVAC if evac else (Heli.GUNSHIP if armed else Heli.SAR)
	low=game.reduced
	hull=Heli.place(self,"hull",kind,0,low)
	if not armed and not evac:build_wreck()
	rotor=Heli.place(self,"rotor",kind,0,low)
	rotor.position=Vector3(0,2,-.2)
	tail=Heli.place(self,"fan",kind,0,low)
	tail.position=Vector3(-.39,2.11,-7.61)
	tail.rotation.z=PI*.5
	hatch=Heli.place(self,"door",kind,0,low)
	hatch.position=Vector3(-1.142,.142,-.46)
	warning=OmniLight3D.new()
	add_child(warning)
	warning.position=Vector3(0,2.62,-7.79)
	warning.light_color=Color("ff3715")
	warning.omni_range=3.
	engine=AudioStreamPlayer.new()
	engine.bus="World"
	add_child(engine)
	engine.stream=preload("res://old/sounds/rotor.wav")
	engine.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	engine.stream.loop_end=int(engine.stream.get_length()*engine.stream.mix_rate)
	engine.volume_db=-8
	if game.setting_fx:engine.play()

func build_wreck():
	burnt=Heli.place(self,"wreck",kind,2,low)
	burnt.visible=false
	# Large ballistic pieces keep their resting poses after the film.
	loose("boom",Vector3(0,.611,-4.936),Vector3(-7.55,.562,-4.89),Vector3(.085,2.61,-1.632),1.52,1.94)
	loose("turbine",Vector3(-.64,1.264,-1.3),Vector3(-5.76,.39,.744),Vector3(6.32,3.96,-3.05),2.74,1.63)
	loose("skid",Vector3(-1.22,-1.29,.02),Vector3(-3.512,.125,1.328),Vector3(.029,1.7,4.91),.86,1.45)
	loose("cowling",Vector3(0,1.123,-.293),Vector3(-4.531,.226,-4.618),Vector3(6.21,-2.423,3.23),3.39,1.824)
	# The rotor sheds its blades one after another, the fan spins off the fin.
	loose("blade",Vector3(1.9,2.,-.2),Vector3(-6.6,.09,-1.72),Vector3(.02,5.1,6.33),2.1,1.32,scraps)
	loose("blade",Vector3(-1.9,2.,-.2),Vector3(-.92,.09,-5.45),Vector3(-.03,-3.72,-6.2),3.05,1.71,scraps)
	loose("blade",Vector3(0,2.,-2.1),Vector3(-9.3,.09,-2.35),Vector3(.02,8.4,12.6),2.6,1.86,scraps)
	loose("fan",Vector3(-.39,2.11,-7.61),Vector3(-9.9,.16,-6.25),Vector3(.12,14.2,.1),1.3,1.77,scraps)
	loose("skid",Vector3(1.22,-1.29,.02),Vector3(-1.35,.13,-3.55),Vector3(.03,-1.02,1.47),.62,1.24,scraps)

var loose_parts=[]
var scraps=[]
func loose(piece,origin,rest,angles,height,duration,list=loose_parts):
	var part=Heli.place(self,piece,kind,1,low)
	part.top_level=true
	part.visible=false
	var initial=Transform3D(Basis.from_euler(Vector3(.22,.943,-.33)),Vector3(-7.2,1.56,-3.68))*origin
	list.append([part,initial,rest,angles,height,duration])

func tumble():
	for data in loose_parts+scraps:
		var node=data[0]
		node.visible=true
		var u=clampf((t-IMPACT)/data[5],0,1)
		var flight=minf(1.,u/.766)
		var rebound=maxf(0,(u-.766)/.234)
		var pos=data[1].lerp(data[2],1.-pow(1.-u,1.63))
		pos.y=lerpf(data[1].y,data[2].y,flight)+data[4]*(4.*flight*(1.-flight)+.179*sin(rebound*PI))
		node.position=pos
		node.rotation=Vector3(.22,.943,-.33).lerp(data[3],1.-pow(1.-u,1.4))

func break_airframe():
	hull.visible=false
	burnt.visible=true
	rotor.visible=false
	tail.visible=false
	tumble()

func stage(a,b):
	return smoothstep(a,b,t)

func park():
	t=END
	break_airframe()
	position=REST
	rotation=Vector3(.071,1.19,-.33)
	rotor.rotation.y=.81
	hatch.position=Vector3(-2.61,-.55,.75)
	hatch.rotation=Vector3(.26,.26,1.37)
	crashed=true
	warning.visible=false
	engine.stop()

func exhaust(game,dt,flying):
	dust_timer-=dt
	if dust_timer>0:return
	dust_timer=.081 if flying else .143
	var vent=to_global(Vector3(-.72,1.34,-2.61) if flying else Vector3(.05,.399,-1.367))
	var wind=Vector3(-.67,1.18,.13) if not flying else Vector3(-1.41,.58,-1.27)
	if flying:
		game.pyro.flame(vent,1.15,wind*.73)
		game.pyro.smoke(vent,1.43,wind)
	else:
		game.pyro.flame(vent-Vector3.UP*.19,1.39)
		game.pyro.flame(vent+Vector3(-.93,-.11,.48),.83)
		game.pyro.smoke(vent+Vector3.UP*.42,1.73,wind)
	game.particle(vent,wind*1.8,.083,"ffcf58",1.1,false)

func fly(game,dt):
	var old=t
	t+=dt
	var camera=game.camera
	var player=game.player
	var descent=clampf((t-3.1)/(IMPACT-3.1),0,1)
	var slide=stage(IMPACT,SETTLE)
	var approach=minf(t,IMPACT)/IMPACT
	var impact=Vector3(-7.2,1.56,-3.68)
	position=Vector3(-32+24.8*approach,14.5+sin(t*2)*.18-12.94*descent*descent,-21+17.32*approach)
	var spinout=stage(3.36,IMPACT)
	rotation=Vector3(.017+sin(t*4)*.022+sin(descent*PI)*.49,.943+spinout*TAU,-.151+sin(t*4.4)*descent*.43)
	if t<IMPACT:
		var flare=stage(IMPACT-.49,IMPACT)
		rotation.x=lerpf(rotation.x,.22,flare)
		rotation.z=lerpf(rotation.z,-.33,flare)
		position.y-=sin(t*2)*.18*flare
	if t>=IMPACT:
		var bounce=sin(slide*PI)*.59
		position=impact.lerp(REST,slide)+Vector3.UP*bounce
		rotation=Vector3(lerpf(.22,.071,slide),lerpf(.943,1.19,slide),-.33+sin(slide*PI*3)*.163)
		if not crashed:
			crashed=true
			break_airframe()
			game.burst(game.flat(self),1.74)
			for i in 16:
				var v=Vector2.from_angle(i*2.4)
				game.stain(game.flat(self)+v*randf_range(.62,2.36),randf_range(.41,1.66),"392f2a",23.)
			game.arena.wreckage.scatter(game,position+Vector3.UP,.7*Vector2(.94,.36),"heli",PAINT,69)
			game.sound.play("boom")
			game.sound.play("wreck")
		tumble()
		if old<IMPACT+.26 and t>=IMPACT+.26:
			game.burst(game.flat(self)+Vector2(-2.33,-1.16),1.6)
			game.arena.wreckage.scatter(game,position+Vector3(-1.61,1.35,-.82),Vector2(-1,0),"heli","3e4236",23)
			game.sound.play("metal")
		if old<IMPACT+.62 and t>=IMPACT+.62:
			game.burst(game.flat(self)+Vector2(.5,-.93),1.24)
			game.sound.play("boom")
		if t<SETTLE:
			for j in 2:
				game.particle(position-Vector3.UP, Vector3(randf_range(-6,2),randf()*4,randf_range(-6,2)),randf_range(.09,.18),"ffcd63",.66,true)
	spin+=dt*23*(1-stage(6.7,10.68))
	rotor.rotation.y=spin
	tail.rotation.y=spin*1.73
	warning.light_energy=0. if crashed else 3.9*pow(maxf(0.,cos(t*TAU/.86)),7.)
	engine.pitch_scale=1.-stage(3,8.7)*.67
	engine.volume_db=-8.-stage(7.81,10.51)*38
	if old<3.24 and t>=3.24:
		game.sound.play("alarm")
		game.sound.play("hit")
	if t>3.21:exhaust(game,dt,t<IMPACT)
	if t>9.15:
		var exit_time=stage(9.15,10.1)
		hatch.position=Vector3(-1.142,.142,-.46).lerp(Vector3(-2.61,-.55,.75),exit_time)
		hatch.position.y+=sin(exit_time*PI)*.58
		hatch.rotation=Vector3(.26,.26,1.37)*exit_time
	if t>=10.03 and t<13.1:
		recovery.pose(player,t)
	elif t>=13.1:
		recovery.finish(player)
		player.visible=true
		player.weapon.visible=true
		player.position=Vector3(-1.47,0,1.61).lerp(Vector3.ZERO,stage(13.17,14.39))
		player.rotation=Vector3(0,lerp_angle(.94,atan2(game.aim.x,game.aim.y),stage(13.1,13.92)),0)
		player.draw_motion=1.-stage(13.1,13.66)
		var pace=clampf((t-13.17)/1.22,0.,1.)
		player.animate(dt,2.7*4.*pace*(1.-pace),(.74-player.rotation.y)*(1.-stage(14.,14.42)))
	for beat in [10.51,10.91,11.29,11.73,12.36]:
		if old<beat and t>=beat:
			game.pyro.debris_hit(game,player.position+Vector3(.29,0,.49),5.,false)
			game.sound.warning("crush",Vector2.ZERO,-22.,.71)
	if old<13.1 and t>=13.1:game.sound.play("click")
	var camera_pull=stage(12.49,END)
	var closeup=stage(9.07,10.54)
	var focus=position
	var follow=Vector3(-2.17,.58,.49).lerp(Vector3(-1.31,.85,1.71),stage(10.03,11.92))
	focus=focus.lerp(follow,closeup).lerp(player.position+Vector3(0,.85,0),camera_pull)
	var offset=Vector3(-9+stage(0,4)*15,9+4*stage(2,7),17)
	offset=offset.lerp(Vector3(15.,10.3,3.8),closeup)
	camera.position=focus+offset.slerp(Vector3(0,22.15,27),camera_pull)
	if t>=IMPACT and t<SETTLE:
		camera.position+=Vector3(sin(t*44),cos(t*36),0)*.15*(1-slide)*game.shake_setting
	camera.look_at(focus)
	var framing=lerpf(11.65,8.61,stage(0,3))+stage(3,7)*6.13-stage(8,11)*5.-closeup*5.66
	camera.size=exp(lerpf(log(framing),log(game.framing()),camera_pull))
	if t>=END:
		park()
		game.land()
		game.hud_arrival=.23

func lift(game,dt):
	t+=dt
	spin+=dt*22
	rotor.rotation.y=spin
	tail.rotation.y=spin*1.73
	position=Vector3(0,9,12).lerp(Vector3(0,1.59,2.32),stage(0,3.86))+Vector3(13,18,-10)*stage(5.24,10)
	rotation.y=-1.56-stage(5.3,8.1)
	hatch.position.z=-.46-stage(3.1,4)*1.26+stage(5,5.65)*1.26
	game.player.position=Vector3(0,0,0).lerp(Vector3(-.35,.5,1.78),stage(4,5.19))
	game.player.visible=t<5.14
	game.player.rotation.y=0
	game.player.animate(dt,3 if t>4 else 0,0)
	game.camera.position=position+Vector3(-7,12,18)
	game.camera.look_at(position)
	game.camera.size=12+stage(5,10)*8
	engine.volume_db=-8-37*stage(6,10)
	if t>9.86:
		engine.stop()
		game.finish(true)
