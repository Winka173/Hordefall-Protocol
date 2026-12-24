extends Node3D
const Geo=preload("res://geometry.gd")
const PAINT="647660"
const TRIM="343e38"
const STEEL="394046"
const GLASS="23445a"
const SIGNAL="e56126"
const REST=Vector3(-3.4,1.16,-1.9)
const IMPACT=7.85
const SETTLE=9.46
const END=14.5
var recovery=preload("res://recovery.gd").new()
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

func construct(game,evac=false,armed=false):
	rescue=evac
	var g=Geo.new()
	var skin="decfb0" if evac else PAINT
	# Fuselage and stepped gearbox
	g.solid(Vector3(0,.05,-.26),Vector3(2.09,1.88,4.52),skin,1.03)
	g.solid(Vector3(0,-.81,.33),Vector3(1.82,.54,4.16),TRIM,1.13)
	g.solid(Vector3(0,-.399,1.92),Vector3(1.88,.82,1.75),skin,1.1)
	g.solid(Vector3(0,.408,1.786),Vector3(2.11,1.13,2.105),GLASS,.82,Vector3.ZERO,8,Vector3(0,0,-.49))
	g.solid(Vector3(0,1.01,.23),Vector3(2.12,.225,3.64),skin,.91)
	g.solid(Vector3(0,1.29,-.74),Vector3(1.67,.533,2.81),TRIM,.82)
	g.rod(Vector3(0,1.28,-.2),Vector3(0,2.033,-.2),.16,STEEL)
	g.rod(Vector3(0,-.13,2.85),Vector3(0,.973,2.11),.047,TRIM)
	g.box(Vector3(0,-.5,2.827),Vector3(1.08,.21,.094),STEEL)
	for s in [-1,1]:
		g.rod(Vector3(s*.755,-.11,2.73),Vector3(s*.59,.987,2.04),.054,TRIM)
		g.rod(Vector3(s*1.02,-.11,1.29),Vector3(s*.89,.983,1.1),.067,TRIM)
		g.box(Vector3(s*1.059,.367,.81),Vector3(.048,.862,.86),GLASS)
		g.box(Vector3(s*1.084,.345,-.46),Vector3(.069,.92,1.293),"172833")
		g.box(Vector3(s*1.067,-.15,-.42),Vector3(.085,.086,3.029),TRIM)
		g.box(Vector3(s*1.064,.19,-1.59),Vector3(.07,1.54,.62),SIGNAL)
		g.box(Vector3(s*1.112,.01,-1.59),Vector3(.052,.19,.55), "f5ede0")
		g.box(Vector3(s*1.113,.01,-1.59),Vector3(.052,.56,.184),"f5ede0")
		g.rod(Vector3(.721*s,1.22,-1.66),Vector3(.721*s,1.31,-2.57),.288,STEEL,1,12)
		g.rod(Vector3(.721*s,1.31,-2.55),Vector3(.721*s,1.325,-2.62),.218,"141719",1,12)
		for i in 7:g.box(Vector3(.882*s,1.25,-1.13+.151*i),Vector3(.079,.287,.072),STEEL,Vector3(-.22,0,0))
		for z in [1.4,-1.14]:g.rod(Vector3(s*.59,-.78,z),Vector3(s*1.227,-1.518,z),.081,STEEL)
		g.rod(Vector3(s*1.22,-1.52,-2.06),Vector3(s*1.22,-1.52,2.17),.094,STEEL)
		g.rod(Vector3(s*1.22,-1.52,2.17),Vector3(s*1.22,-1.308,2.66),.094,STEEL)
		g.box(Vector3(s*.438,-.433,2.886),Vector3(.22,.14,.04),"fff4a2")
		g.rod(Vector3(s*.53,-.6,-2.05),Vector3(s*.37,-.96,-3.02),.031,TRIM)
	g.rod(Vector3(0,.11,-1.88),Vector3(0,.856,-7.41),.74,skin,.282,8)
	g.rod(Vector3(0,.79,-6.53),Vector3(0,.815,-6.81),.272,SIGNAL)
	g.rod(Vector3(0,.839,-7.23),Vector3(0,2.53,-7.87),.352,skin,.64,6)
	g.box(Vector3(0,2.45,-7.83),Vector3(.442,.257,.49),SIGNAL)
	g.box(Vector3(0,.606,-6),Vector3(3.116,.111,.559),TRIM)
	# Reinforced canopy, intake guards, segmented access panels and skid hardware.
	for side in [-1,1]:
		for j in 14:
			var z=-1.96+j*.267
			g.rod(Vector3(side*1.039,-.705,z),Vector3(side*1.073,-.705,z),.024,"bfbd9e",1,5)
			g.box(Vector3(1.061*side,.852,z),Vector3(.032,.031,.081),"a3a994")
		for z in [-1.931,-1.28,.286,1.187]:
			g.box(Vector3(1.069*side,.025,z),Vector3(.043,1.55,.05),TRIM)
		g.box(Vector3(side*1.099,.371,1.08),Vector3(.04,.755,.055),"586f77",Vector3(-.16,0,0))
		g.box(Vector3(side*1.086,-.376,.878),Vector3(.068,.056,.298),STEEL)
		g.rod(Vector3(side*.609,1.243,.27),Vector3(side*.609,1.296,.77),.301,skin,.94,12)
		g.rod(Vector3(side*.609,1.293,.75),Vector3(side*.609,1.303,.807),.226,"1f2422",1,12)
		for j in 4:
			g.box(Vector3(side*.606,1.164+.091*j,.826),Vector3(.381,.028,.052),"7f846f")
		g.rod(Vector3(side*.571,-.03,2.813),Vector3(side*.215,.363,2.58),.026,"2b322f")
		g.rod(Vector3(side*.214,.393,2.564),Vector3(side*.312,.716,2.334),.029,"181e21")
		g.rod(Vector3(side*1.221,-1.505,-.934),Vector3(side*1.221,-1.505,-.756),.119,TRIM)
		g.box(Vector3(side*1.171,-1.192,.189),Vector3(.439,.078,1.21),"5f6260")
		for j in 8:g.box(Vector3(side*1.17,-1.144,-.304+j*.138),Vector3(.381,.033,.041),STEEL)
		g.rod(Vector3(side*.961,.153,1.604),Vector3(side*1.404,.384,1.816),.028,STEEL)
		g.solid(Vector3(side*1.432,.409,1.821),Vector3(.182,.279,.117),TRIM)
		for j in 4:
			var start=Vector3(0,.11,-1.88).lerp(Vector3(0,.856,-7.41),.26+.139*j)
			var end=start+Vector3(0,.016,-.085)
			g.rod(start,end,.624-.071*j,TRIM,1,8)
		g.rod(Vector3(0,.982,-1.884),Vector3(side*.25,1.104,-5.86),.019,STEEL)
	for i in 8:
		g.box(Vector3(0,1.65,-1.97+i*.137),Vector3(.964,.069,.062),"596356")
	g.rod(Vector3(0,1.423,-.2),Vector3(0,1.725,-.2),.24,"8f876e",.81,10)
	if armed:
		for side in [-1,1]:
			g.box(Vector3(1.41*side,-.33,.15),Vector3(1.22,.15,1.32),PAINT)
			for j in 3:
				var x=(1.32+j*.28)*side
				g.rod(Vector3(x,-.52,-.59),Vector3(x,-.52,1.03),.134,STEEL)
				g.rod(Vector3(x,-.52,1.03),Vector3(x,-.52,1.09),.09,TRIM)
	hull=g.build(self,Geo.Paint.AIRCRAFT)
	if not armed:build_wreck()
	var marking=Label3D.new()
	hull.add_child(marking)
	marking.position=Vector3(-1.214,-.419,-.566)
	marking.rotation.y=-PI*.5
	marking.font=preload("res://BarlowCondensed-ExtraBold.ttf")
	marking.font_size=96
	marking.pixel_size=.005
	marking.text="SAR  12" if evac else "SAR  07"
	marking.modulate=Color("f9e6c6")
	var blades=Geo.new()
	blades.solid(Vector3.ZERO,Vector3(.63,.279,.62),STEEL)
	for j in 4:
		blades.at(Vector3.ZERO,j*PI*.5)
		blades.box(Vector3(0,.024,.466),Vector3(.224,.123,.728),"626764")
		blades.solid(Vector3(0,.11,.376),Vector3(.124,.075,.124),"b4a17e",1,Vector3.ZERO,6)
		blades.box(Vector3(0,0,2.923),Vector3(.341,.054,5.53),"24282c")
		blades.box(Vector3(0,0,5.709),Vector3(.348,.06,.315),"ffca3c")
	rotor=blades.build(self)
	rotor.position=Vector3(0,2,-.2)
	var small=Geo.new()
	for j in 3:
		small.at(Vector3.ZERO,j*TAU/3.)
		small.box(Vector3(0,0,.536),Vector3(.184,.053,1.072),STEEL)
		small.box(Vector3(0,0,.985),Vector3(.189,.065,.211),SIGNAL)
	tail=small.build(self)
	tail.position=Vector3(-.39,2.11,-7.61)
	tail.rotation.z=PI*.5
	var door=Geo.new()
	door.box(Vector3.ZERO,Vector3(.09,1.467,1.325),skin)
	door.box(Vector3(-.058,.248,0),Vector3(.052,.66,1.116),GLASS)
	door.box(Vector3(-.101,-.25,.42),Vector3(.069,.068,.23),STEEL)
	hatch=door.build(self,Geo.Paint.AIRCRAFT)
	hatch.position=Vector3(-1.142,.142,-.46)
	warning=OmniLight3D.new()
	add_child(warning)
	warning.position=Vector3(0,2.62,-7.79)
	warning.light_color=Color("ff3715")
	warning.omni_range=3.
	engine=AudioStreamPlayer.new()
	add_child(engine)
	engine.stream=preload("res://sounds/rotor.wav")
	engine.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	engine.stream.loop_end=int(engine.stream.get_length()*engine.stream.mix_rate)
	engine.volume_db=-8
	if game.setting_fx:engine.play()

func build_wreck():
	if rescue:return
	var g=Geo.new()
	var soot="292525"
	var rib="4b4942"
	var metal="85816e"
	var paint="535e48"
	var seat="392d24"
	# Low crushed floor pan, folded nose and exposed pilot seats.
	g.solid(Vector3(0,-.89,.11),Vector3(1.91,.43,3.95),soot,1.12,Vector3(.047,.041,-.023))
	g.solid(Vector3(0,-.76,1.87),Vector3(1.85,.57,1.24),paint,.79,Vector3(.263,-.059,.078),7)
	g.box(Vector3(.08,-.49,1.77),Vector3(1.47,.327,.48),rib,Vector3(.164,-.071,-.044))
	g.rod(Vector3(-.69,-.73,2.38),Vector3(.66,-.63,2.46),.081,STEEL)
	for i in 9:
		g.box(Vector3(i*.136-.528,-.296,1.704),Vector3(.091,.038,.147),["262829","605343","a0824e","933320"][i%4],Vector3(.02*i,0,-.04))
	for s in [-1,1]:
		g.solid(Vector3(s*.467,-.486,.838),Vector3(.619,.22,.612),seat,.86)
		g.solid(Vector3(s*.478,-.146,.571),Vector3(.598,.791,.22),"352f27",.73,Vector3(-.32,0,s*.107))
		g.box(Vector3(s*.47,.253,.449),Vector3(.32,.236,.19),"494037",Vector3(-.235,0,.12*s))
		g.rod(Vector3(.47*s,-.58,1.32),Vector3(.433*s,-.129,1.217),.043,soot)
		g.box(Vector3(s*.986,-.525,-.053),Vector3(.108,.493,3.99),paint,Vector3(.046,0,.029*s))
		g.rod(Vector3(s*.957,-.492,1.72),Vector3(s*.802,.567,1.09),.069,rib)
		g.rod(Vector3(s*.802,.567,1.09),Vector3(s*.948,.78,-.546),.062,metal)
		g.rod(Vector3(s*.919,.743,-.513),Vector3(s*1.016,-.51,-1.376),.057,soot)
		for j in 7:
			var z=.55+.161*j
			g.solid(Vector3(s*1.006,-.242,z),Vector3(.069,.184+.234*sin(j*4.5),.165),"54727a",.017,Vector3(.19,0,s*.26),5)
		for j in 11:
			var a=2.4*j+s
			var h=.276+.264*absf(cos(a))
			g.solid(Vector3(s*(.765+.136*sin(a)),-.416+.093*j,-1.68+.209*cos(a)),Vector3(.31,h,.336),[soot,"372b29",paint,"654733"][j%4],.14,Vector3(a,.11,a*.63),5)
	# Surviving port panel and cross. The opposite wall is peeled open.
	g.box(Vector3(-1.014,.018,-1.573),Vector3(.099,1.372,.696),paint,Vector3(.159,-.141,.049))
	g.box(Vector3(-1.094,.027,-1.577),Vector3(.087,.922,.594),"aa4626",Vector3(.159,-.141,.049))
	for extent in [Vector3(.084,.127,.495),Vector3(.084,.462,.133)]:
		g.box(Vector3(-1.162,.06,-1.557),extent,"ddc797",Vector3(.159,-.141,.049))
	g.box(Vector3(.974,.119,-.49),Vector3(.116,1.494,1.68),paint,Vector3(-.04,0,-.143))
	g.box(Vector3(1.064,.316,-.43),Vector3(.051,.66,1.23),"1c333a",Vector3(-.04,0,-.143))
	g.box(Vector3(.131,.591,1.281),Vector3(1.404,.114,.67),paint,Vector3(.39,-.13,-.11))
	g.rod(Vector3(-.683,-.447,2.279),Vector3(-.659,.484,1.49),.048,rib)
	g.rod(Vector3(-.659,.484,1.49),Vector3(.674,.493,1.51),.067,rib)
	g.solid(Vector3(.404,.017,1.935),Vector3(.659,.866,.056),"273d44",.71,Vector3(-.725,0,-.13),6)
	# Open engine bay, broken driveshaft and cables.
	g.rod(Vector3(0,-.61,-.212),Vector3(-.193,.968,-.54),.182,STEEL,.72,10)
	g.rod(Vector3(-.19,.826,-.52),Vector3(-.229,1.003,-.561),.363,rib,.87,10)
	g.rod(Vector3(-.234,.992,-.563),Vector3(-.66,1.28,-.96),.086,metal,.31)
	g.rod(Vector3(.296,.47,-.292),Vector3(.576,.32,-1.921),.305,soot,1,10)
	for i in 8:
		var z=-.48-i*.156
		g.rod(Vector3(.38,.48,z),Vector3(.391,.48,z-.062),.33,"635648" if i%2 else rib,1,10)
		var a=i*2.44
		g.rod(Vector3(.416*sin(a),.337,-1.45),Vector3(.596*sin(a),.61+.442*cos(a),-2.23-.272*cos(a)),.034,"4c3730" if i%2 else "222123",.63)
	g.rod(Vector3(.84,-1.213,-1.84),Vector3(.84,-1.216,2.117),.107,STEEL)
	g.rod(Vector3(-.846,-1.032,-1.67),Vector3(-1.52,-1.04,-1.927),.081,STEEL)
	burnt=g.build(self,Geo.Paint.SCORCHED)
	burnt.visible=false
	# Large ballistic pieces keep their resting poses after the film.
	var boom=Geo.new()
	boom.rod(Vector3(0,-.29,2.34),Vector3(0,.243,-2.31),.617,PAINT,.38,8)
	boom.rod(Vector3(0,-.289,2.366),Vector3(0,-.29,2.42),.49,soot,.91)
	boom.rod(Vector3(0,.251,-2.286),Vector3(0,1.792,-2.883),.329,PAINT,.71,6)
	boom.box(Vector3(0,1.735,-2.86),Vector3(.482,.28,.528),SIGNAL)
	boom.box(Vector3(0,.074,-.973),Vector3(2.84,.109,.536),TRIM,Vector3(.14,0,.32))
	for j in 4:
		var z=1.896-j*.919
		boom.rod(Vector3(0,-.028-.113*z,z),Vector3(0,-.012-.113*z,z-.108),.461+z*.083,TRIM if j!=3 else SIGNAL)
		boom.rod(Vector3(.25*cos(j*1.7),-.175,2.19),Vector3(.39*cos(j*1.7),-.245+.27*sin(j),2.639+.219*sin(j)),.064,metal,.19)
	loose(boom,Vector3(0,.611,-4.936),Vector3(-7.55,.562,-4.89),Vector3(.085,2.61,-1.632),1.52,1.94)
	var turbine=Geo.new()
	turbine.rod(Vector3(0,0,-.763),Vector3(0,0,.76),.433,STEEL,.75,12)
	for j in 6:
		var z=j*.21-.742
		turbine.rod(Vector3(0,0,z),Vector3(0,0,z+.072),.458-.017*j,metal if j%2 else TRIM,.948,12)
	turbine.rod(Vector3(0,0,-.765),Vector3(0,0,-.792),.354,soot,1,10)
	loose(turbine,Vector3(-.64,1.264,-1.3),Vector3(-5.76,.421,.744),Vector3(6.32,3.96,-3.05),2.74,1.63)
	var rail=Geo.new()
	rail.rod(Vector3(0,0,-1.68),Vector3(0,0,1.73),.097,STEEL)
	rail.rod(Vector3(0,0,1.73),Vector3(0,.32,2.13),.094,STEEL)
	for j in [-1,1]:rail.rod(Vector3(0,0,1.174*j),Vector3(.4,.71,j*.936),.083,rib)
	loose(rail,Vector3(-1.22,-1.29,.02),Vector3(-3.512,.125,1.328),Vector3(.029,1.7,4.91),.86,1.45)
	var cowling=Geo.new()
	cowling.solid(Vector3.ZERO,Vector3(1.968,.221,2.37),paint,.893,Vector3(.07,0,0))
	cowling.solid(Vector3(0,.177,-.19),Vector3(1.33,.413,1.54),TRIM,.721)
	for i in 7:cowling.box(Vector3(.12,.405,i*.129-.564),Vector3(.81,.05,.061),STEEL)
	loose(cowling,Vector3(0,1.123,-.293),Vector3(-4.531,.226,-4.618),Vector3(6.21,-2.423,3.23),3.39,1.824)

var loose_parts=[]
func loose(geometry,origin,rest,angles,height,duration):
	var part=geometry.build(self,Geo.Paint.AIRCRAFT)
	part.top_level=true
	part.visible=false
	var initial=Transform3D(Basis.from_euler(Vector3(.22,.943,-.33)),Vector3(-7.2,1.56,-3.68))*origin
	loose_parts.append([part,initial,rest,angles,height,duration])

func tumble():
	for data in loose_parts:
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
	camera.size=exp(lerpf(log(framing),log(13.9),camera_pull))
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
