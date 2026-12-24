extends Node3D
const Geo=preload("res://geometry.gd")
const Pose=preload("res://arm_pose.gd")
const Arsenal=preload("res://arsenal.gd")
const Dress=preload("res://gun_dress.gd")
const GunRig=preload("res://gun_rig.gd")
const SKIN=["bd875c","a6a088","aaa383","919473","8e9684","91a161","aa8585","925949"]
const SHIRT=["62603b","cc4837","d3c6a8","557c87","5f4641","b4a333","825e9a","3d363b"]
const PANTS=["5c5132","487570","735346","494a45","314d5d","494644","4f4056","3f3642"]
const HAIR=["392b25","48352b","89705b","312b24","a18b76","635834","43262e","352933"]
const BOOT="342b28"
const METAL="38383c"
static var models={}
var kind=0
var pivot
var torso
var head
var arms=[]
var thighs=[]
var calves=[]
var weapon
# Kind 0 only: forearms, hand claims and the gun they rest on. See arm_pose.gd.
var fores=[]
var hands=[Pose.fresh(),Pose.fresh()]
var grips=[Vector3.ZERO,Vector3.ZERO]
var palms=[Vector3.UP,Vector3.LEFT]
var anchor=Vector3.ZERO
var stance="long"
var blade=0.
var live=false
var action
var load_phase=-1.
var spare
var spare_id=-1
# Worn outfit and the state of its cloth. See wardrobe.gd.
const Wardrobe=preload("res://wardrobe.gd")
var look={}
var fabric
var orbs=[]
var wear={}
var drift=Vector3.ZERO
var drift_speed=Vector3.ZERO
var last_place=Vector3.INF
var last_turn=0.
var limp=0.
# Whole-body moves and falls. See poses.gd.
const Poses=preload("res://poses.gd")
var act=""
var act_time=0.
var held
var busy_hand=false
var still=0.
var leaping=false
var dying={}
var gun_tier=1
var gun_long=false
var gun_finish=""
var gun_mod=0
var muzzle_length=0.
var wrist_kick=.36
var pullback=.481
var clock=0.0
var health=120.0
var cooldown=0.0
var knock=Vector2.ZERO
var stagger=0.0
var stride=1.0
var fall=0.0
var mutation=0
var load_motion=0.
var draw_motion=0.
var dash_pose=0.
var roll_elapsed=-1.
var roll_heading=0.
var combat_pose=0.
var toss=0.
var flinch=0.
var swipe=0.
var firing_pose=false
var lost_leg=-1
var limbs=[]
var windup=0.
var airborne=0.
var launch_time=0.
var wind_total=0.
var pattern=0.
var run_cycle=0.
const Feral=preload("res://feral.gd")
const Breed=preload("res://breed_rig.gd")
const Forms=preload("res://forms.gd")
const Beast=preload("res://beast_rig.gd")
const Horror=preload("res://horror_rig.gd")
# The trunk behind its legs, the blow being struck, feet and hips. See footwork.gd.
const Footwork=preload("res://footwork.gd")
var lag:=Vector3.ZERO
var lag_v:=Vector3.ZERO
var tread:=0.
var facing:=0.
var quirk:=.5
var footfall:=0
var shuffle:=0.
var shove:=0.
var blow:=-1.
var blow_kind:=0
var grip:=0.
var lead:=1.
static var row:=PackedFloat32Array([0,0,0,0,0,0,0,0,0,0,0,0,0,0,0])
var span0=Vector3.ONE
var span1=Vector3.ONE
# The move of a beast, a horror or a drowned one, and how it fades out after.
var move:=""
var move_t:=0.
var move_draw:=0.
var move_go:=0.
var move_left:=0.
var move_land:=0.
# Where an idle head looks, and the count of its changes of mind.
var gaze:=0.
var mood:=0
# A bump of the gun when a magazine goes in or out.
var bump:=0.
var load_seen:=-1.
var swipe_seen=0.
var wait_seen=0.
var kick_seen=0.
var hip_yaw=0.
var backing=false
var stepping=false
var drive=Vector2.ZERO
var squat=0.
var squat_v=0.
# How low poses.gd wants the hips and how far each foot goes ahead of them.
var crouch=Vector3.ZERO
var hit_side=0.
var stride_weight=0.
var travel_yaw=0.
var breath=0.
var reach_weight=0.
var sight=0.
var open_path=false
var step_contact=false
var crippled=false
var shield=0.
var frozen=0.
var burning=0.
var poison=0.
var bleed=0.
var focus_point=Vector2.ZERO
var primed=false
var rush=0.
var vitality=0.
var plate
var variant_timer=0.
var pulse=0.
var injured_arm=false
# Names of the parts shot off. See sever.gd.
var lost=[]
var hidden_time=0.
var boss_type=0
var marker
var guard
var sockets=[]
# Look, hit, arrival and death poses. See feel.gd. Never read by a rule.
var feel={}
# 0-9 for the drowned and the fused, 10-19 for beasts. See breed_rig.gd, beast_rig.gd.
var breed=-1
# Specialist species with a silhouette of its own. See forms.gd.
var form=-1

func piece(parent,key,fn):
	var id=str(kind)+key
	if not models.has(id):
		var g=Geo.new()
		fn.call(g)
		models[id]=g.mesh(Geo.Paint.actor(kind,key))
	var node=MeshInstance3D.new()
	node.mesh=models[id]
	node.set_meta("salvage",["body",id])
	parent.add_child(node)
	return node

func create(type):
	kind=type
	if type==8:
		create_hound()
		return
	pivot=Node3D.new()
	add_child(pivot)
	torso=piece(pivot,"body",body_mesh)
	head=piece(torso,"skull",skull_mesh)
	head.position=Vector3(0,.805,.067)
	head.scale=Vector3(.91/torso.scale.x,.94,.92)
	for s in [-1,1]:
		var arm=piece(torso,"arm"+str(s),func(g): arm_mesh(g,s))
		arm.position=Vector3(.285*s,.533,0)
		arms.append(arm)
		if kind==0:
			var fore=piece(arm,"fore"+str(s),func(g): fore_mesh(g,s))
			fore.position=Vector3(0,-Pose.UPPER,0)
			fores.append(fore)
		var thigh=piece(pivot,"leg",leg_mesh)
		thigh.position=Vector3(s*.143,.937,0)
		thighs.append(thigh)
		var calf=piece(thigh,"calf",shin_mesh)
		calf.position=Vector3(0,-.443,0)
		calves.append(calf)
	if kind==0:
		equip(1,[])
		Wardrobe.outfit(self,"p0")
	else:
		stride=randf_range(.88,1.12)
		torso.scale.x=[1.,.91,1.02,.82,.91,.99,1.31,1.47][kind]
		head.scale.x=.906/pow(torso.scale.x,.67)
		clock=randf()*6.28
		quirk=fposmod(clock*7.13,1.)
		scale=Vector3.ONE*[1.,1.,1.06,.94,.98,1.04,1.39,1.75][kind]
	animate(0,0,0)

func body_mesh(g):
	var cloth=SHIRT[kind]
	g.solid(Vector3(0,.065,0),Vector3(.466,.27,.328),PANTS[kind],.903)
	g.loft([[.148,.451,.346,0],[.219,.464,.348,-.005],[.306,.412,.313,-.01],[.49,.548,.413,.016],[.581,.595,.389,.002],[.64,.497,.325,-.018],[.69,.194,.22,-.021]],cloth)
	for side in [-1,1]:
		g.solid(Vector3(.129*side,.618,.145),Vector3(.101,.175,.073),Color(cloth).darkened(.21),.76,Vector3(.17,0,-.682*side),6)
		g.solid(Vector3(.189*side,.27,-.088),Vector3(.071,.058,.111),Color(cloth).darkened(.19),.48,Vector3(.146,.24,.487*side),5)
	g.solid(Vector3(0,.68,0),Vector3(.223,.215,.21),SKIN[kind])
	g.solid(Vector3(0,.143,0),Vector3(.49,.087,.36),BOOT)
	g.box(Vector3(0,.145,.19),Vector3(.092,.064,.032),"ab9261")
	if kind==0:
		uniform(g)
		g.solid(Vector3(0,.66,0),Vector3(.415,.126,.423),"b43523",.87)
		g.solid(Vector3(-.063,.522,.23),Vector3(.21,.32,.053),"e24223",.067,Vector3(0,.03,.28),4)
		for s in [-1,1]:
			g.box(Vector3(s*.175,.455,.175),Vector3(.083,.44,.081),"493529",Vector3(.14,0,-s*.133))
			g.solid(Vector3(s*.23,.16,.107),Vector3(.15,.197,.165),"9f713c")
		g.solid(Vector3(0,.39,-.31),Vector3(.526,.596,.315),"866035")
		g.solid(Vector3(0,.56,-.326),Vector3(.57,.16,.37),"b58647",.94)
		g.box(Vector3(0,.29,-.505),Vector3(.413,.237,.104),"a77741")
		for x in [-.15,.15]:
			g.box(Vector3(x,.43,-.543),Vector3(.057,.459,.038),"4c3723")
			g.box(Vector3(x,.486,-.567),Vector3(.08,.065,.024),"c6ac78")
	else:
		for j in 6:
			var x=.154*sin(j*1.48+kind)
			g.solid(Vector3(x,.218+j*.067,-.167-.025*cos(j)),Vector3(.066+j*.009,.101,.033),["602b21","873926","592621"][j%3],.23,Vector3(.134,0,j*.613),5)
		g.solid(Vector3(-.067,.498,.198),Vector3(.148,.27,.045),"7a2922",1.29,Vector3(0,.12,-.32),5)
		for j in 3:
			g.box(Vector3(.055,.512-j*.051,.215),Vector3(.113,.024,.021),"bca990",Vector3(0,0,-.24))
		if kind in [3,4,7]:
			g.solid(Vector3(0,.59,-.101),Vector3(.54,.25,.429),cloth,.79,Vector3(.26,0,0))
		if kind in [4,7]:
			for side in [-1,1]:
				g.box(Vector3(side*.173,.438,.184),Vector3(.07,.483,.075),"3b302b",Vector3(.14,0,side*.166))
				g.solid(Vector3(.281*side,.554,0),Vector3(.278,.147,.432),"726456",.86)
		if kind in [1,3,6]:
			g.solid(Vector3(0,.264,0),Vector3(.48,.057,.382),Color(cloth).lightened(.4),1.02)
			g.box(Vector3(0,.43,-.211),Vector3(.16,.198,.032),"ded3b0",Vector3(.121,0,.18))

func skull_mesh(g):
	var skin=SKIN[kind]
	g.loft([[-.166,.155,.195,.078],[-.119,.227,.22,.064],[-.055,.273,.293,.028],[.02,.297,.317,.006],[.11,.318,.331,0],[.181,.283,.293,-.022],[.22,.155,.184,-.027]],skin,12)
	for side in [-1,1]:
		g.solid(Vector3(.081*side,-.036,.108),Vector3(.118,.112,.136),Color(skin).darkened(.08),1.09,Vector3(0,0,.23*side),6)
	g.solid(Vector3(0,-.109,.094),Vector3(.234,.144,.225),skin,1.1)
	for s in [-1,1]:
		g.solid(Vector3(s*.158,.028,.013),Vector3(.059,.113,.08),skin)
		g.solid(Vector3(s*.07,.03,.157),Vector3(.119,.081,.057),"39231e",.94,Vector3(0,s*.27,s*.22),7)
		g.solid(Vector3(s*.066,.069,.165),Vector3(.129,.032,.052),Color(skin).darkened(.16),.66,Vector3(0,.22*s,s*.32),6)
		if kind:
			g.solid(Vector3(s*.067,.024,.189),Vector3(.034,.027,.018),"ffd27a",.68,Vector3.ZERO,6)
			g.solid(Vector3(.109*s,-.029,.159),Vector3(.061,.023,.032),"6c3f31",.35,Vector3(0,s*.45,-.43*s),5)
	g.solid(Vector3(0,-.014,.186),Vector3(.071,.08,.092),skin,.44)
	if kind not in [2,5]:
		g.loft([[.099,.291,.345,-.013],[.165,.356,.37,-.015],[.231,.247,.246,-.021],[.254,.093,.101,-.033]],HAIR[kind])
		for j in 11:
			var offset=j*2.4
			g.solid(Vector3(.122*cos(offset),.142+.034*cos(j*3.1),.13*sin(offset)),Vector3(.085,.145,.113),Color(HAIR[kind]).lightened(.036*(j%3)),.47,Vector3(.37+.34*cos(offset),-.4,sin(offset)*.39),5)
	if kind==0:
		for side in [-1,1]:
			g.solid(Vector3(side*.175,.024,-.031),Vector3(.078,.183,.125),"464331",.97)
			g.solid(Vector3(side*.195,.036,-.033),Vector3(.066,.111,.082),"777564",.84)
			g.box(Vector3(side*.166,.08,.065),Vector3(.039,.051,.201),"91231b")
			g.box(Vector3(side*.075,.041,.204),Vector3(.102,.028,.021),"45616b",Vector3(0,side*.19,side*.21))
		g.rod(Vector3(.195,-.01,-.012),Vector3(.194,-.099,.164),.012,"27272a")
		g.rod(Vector3(.194,-.099,.164),Vector3(.084,-.086,.243),.012,"27272a")
		g.box(Vector3(.074,-.083,.248),Vector3(.059,.041,.035),"27272a")
		g.box(Vector3(0,.091,.169),Vector3(.316,.054,.057),"c13d24")
		g.solid(Vector3(0,-.118,.067),Vector3(.225,.125,.275),"443024",1.17)
		g.box(Vector3(0,.026,.188),Vector3(.28,.026,.05),"a28552")
		g.solid(Vector3(-.013,.246,-.05),Vector3(.323,.085,.31),"463222",.74,Vector3(.2,0,-.117))
	else:
		g.box(Vector3(.008,-.095,.201),Vector3(.165,.083,.053),"492425",Vector3(0,0,.144))
		for x in [-.033,.013,.05]: g.box(Vector3(x,-.077,.23),Vector3(.027,.037,.018),"e5ce9c")
		if kind==4:
			g.solid(Vector3(0,.12,-.146),Vector3(.379,.534,.287),"49362e",1,Vector3(-.14,0,.13))
		if kind in [3,5]:
			g.solid(Vector3(0,.188,0),Vector3(.436,.19,.462),SHIRT[kind],.73)
			g.box(Vector3(0,.126,.203),Vector3(.347,.041,.219),SHIRT[kind])
		elif kind in [1,6,7]:
			g.solid(Vector3(-.04,.205,-.01),Vector3(.148,.175,.367),HAIR[kind],.69,Vector3(.18,0,-.17))

func leg_mesh(g):
	g.loft([[-.472,.16,.166,.013],[-.409,.18,.2,.016],[-.347,.158,.195,.003],[-.202,.211,.223,-.007],[-.104,.224,.245,-.015],[.032,.214,.226,-.023]],PANTS[kind],8)
	g.solid(Vector3(0,-.327,0),Vector3(.174,.033,.202),Color(PANTS[kind]).darkened(.16),.91,Vector3(-.32,0,.14),7)
	if kind==0:
		g.solid(Vector3(0,-.245,0),Vector3(.227,.065,.237),"423326")
		g.solid(Vector3(0,-.377,.089),Vector3(.173,.175,.129),"826439",.88)
		g.box(Vector3(0,-.378,.15),Vector3(.093,.091,.023),"463728")
	else:
		g.solid(Vector3(.041,-.284,.107),Vector3(.096,.166,.034),"754032",.436,Vector3(.053,.177,.5),5)

func shin_mesh(g):
	g.loft([[-.348,.127,.129,0],[-.252,.12,.137,-.013],[-.12,.165,.173,-.018],[-.062,.158,.165,-.012],[0,.146,.173,0]],SKIN[kind] if kind in [1,2,5] else PANTS[kind],8)
	if kind in [1,2,5]:
		for i in 4:
			var a=i*1.57
			g.solid(Vector3(.048*cos(a),-.044,.053*sin(a)),Vector3(.111,.134,.093),PANTS[kind],1.33,Vector3(.11,-a,.134),5)
	g.solid(Vector3(0,-.356,0),Vector3(.161,.172,.173),BOOT,1.09)
	g.loft([[-.485,.19,.326,.067],[-.431,.191,.321,.066],[-.395,.173,.253,.044],[-.342,.15,.145,.002]],BOOT)
	g.solid(Vector3(0,-.431,.152),Vector3(.176,.067,.153),"483a2c",.78)
	for j in 3:g.box(Vector3(0,-.287-j*.055,.098),Vector3(.127,.018,.029),"73634b")
	g.solid(Vector3(0,-.485,.064),Vector3(.187,.038,.328),"211d19")

func arm_mesh(g,s):
	if kind==0:
		g.loft([[-.345,.142,.15,0],[-.25,.158,.168,0],[-.12,.182,.19,0],[.0,.2,.206,0],[.075,.15,.15,0]],SHIRT[0],8)
		g.solid(Vector3(0,-.33,0),Vector3(.158,.05,.166),Color(SHIRT[0]).darkened(.2))
	else:
		g.loft([[-.291,.168,.179,0],[-.177,.206,.22,0],[-.071,.22,.229,-.011],[.03,.218,.218,-.018],[.095,.127,.126,-.019,-s*.025]],SHIRT[kind],8)
		for j in 4:g.solid(Vector3(.074*s,-.283,.105-j*.063),Vector3(.044,.109+.066*sin(j),.067),SHIRT[kind],1.4,Vector3(.13,0,-.16*s),5)
		g.rod(Vector3(-s*.011,-.56,.078),Vector3(-s*.022,-.61,.111),.072,"7b392d",.85)
		g.rod(Vector3(0,-.258,0),Vector3(0,-.417,.02),.086,SKIN[kind],.91)
		g.rod(Vector3(0,-.412,.02),Vector3(-.05*s,-.714,.18),.084,SKIN[kind],.637)
		g.solid(Vector3(-.043*s,-.754,.19),Vector3(.122,.161,.118),SKIN[kind])
		for j in 3:g.rod(Vector3(-.076*s+j*.035,-.796,.215),Vector3(-.086*s+j*.035,-.90,.249),.018,SKIN[kind])

func fore_mesh(g,s):
	g.loft([[-.3,.094,.09,0],[-.17,.128,.128,0],[-.05,.14,.144,0],[.03,.11,.114,0]],SKIN[0],8)
	g.solid(Vector3(0,-.275,0),Vector3(.128,.075,.124),"3e3430")
	g.solid(Vector3(0,-.352,.0),Vector3(.112,.112,.078),BOOT)
	for i in 4:
		g.solid(Vector3(.029*i-.043,-.418,.012),Vector3(.026,.055,.052),"6c5036",.86)
		g.solid(Vector3(.029*i-.043,-.43,.048),Vector3(.025,.03,.052),"6c5036",.86)
	g.solid(Vector3(-.062*s,-.356,.046),Vector3(.032,.08,.052),"6c5036",.8,Vector3(.3,0,-.3*s))

func equip(index,mods):
	if weapon:
		weapon.visible=false
		weapon.queue_free()
	action=null
	weapon=MeshInstance3D.new()
	# Only the hero works the gun, so only that copy is split into parts.
	weapon.mesh=Dress.paint(index,"body",Arsenal.build(index).mesh.body,gun_finish) if live else Dress.paint(index,"all",Arsenal.whole(index),gun_finish)
	Arsenal.fit(self,index)
	torso.add_child(weapon)
	wrist_kick=.86 if index in [0,5] else (.23 if index in [2,4,11,14] else .36)
	pullback=.26 if index in [0,5] else (.57 if index in [2,4,11,14] else .481)
	muzzle_length=Arsenal.muzzle(index)+Dress.reach(index,gun_tier)
	var extras=Dress.fit(index,mods,gun_tier,gun_mod)
	if extras:
		var node=MeshInstance3D.new()
		node.mesh=extras
		weapon.add_child(node)
	if live:
		action=GunRig.new()
		action.mount(self,index)
	weapon.transform=Pose.rest(self)

# The other gun rides on the back, a sidearm in the hip holster. -1 for none.
func carry(id):
	if id==spare_id:return
	spare_id=id
	if spare:spare.queue_free()
	spare=null
	if id<0:return
	spare=MeshInstance3D.new()
	spare.mesh=Dress.paint(id,"all",Arsenal.whole(id),gun_finish)
	torso.add_child(spare)
	if id in [0,5,27]:
		spare.transform=Transform3D(Basis(Vector3(1,0,0),Vector3(0,.12,.99),Vector3(0,-.99,.12)).orthonormalized().scaled(Vector3.ONE*.86),Vector3(-.315,.22,-.06))
	else:
		var along=Vector3(.42,-.9,0).normalized()
		var flat=Vector3(0,0,-1)
		var box=spare.mesh.get_aabb()
		var turn=Basis(flat,along.cross(flat),along)
		spare.transform=Transform3D(turn.scaled(Vector3.ONE*.9),Vector3(-.02,.4,-.6)-turn*Vector3(0,box.get_center().y,box.get_center().z)*.9)

# Keep the lower body in world space while the gun follows input immediately.
func animate(dt,speed,angle):
	if dying:
		Poses.die(self,dt)
		return
	# Ice slows the picture of a body as well as the body.
	var beat=dt*.22 if kind and frozen>0. else dt
	var moving=clampf(speed*.33,0.,1.)
	var weight=1.-exp(-dt*(17. if moving>stride_weight else 23.))
	stride_weight=lerpf(stride_weight,moving,weight)
	breath+=beat*2.56
	var prev=clock
	clock+=beat*(2.7+speed*2.43)
	step_contact=not kind and speed>1. and floor((prev-PI*.5)/PI)!=floor((clock-PI*.5)/PI)
	if kind==8:
		gallop(dt,speed)
		return
	# Every shot, hit and blow sets this, so a rise means a new one.
	if stagger>kick_seen+.01 and not kind and dt>0.:
		Footwork.kick(self,Vector3(-stagger*11.,stagger*3.,0.))
		squat_v+=maxf(0.,stagger-.1)*9.
	stagger*=exp(-dt*(21. if not kind else 11.))
	kick_seen=stagger
	var heading=rotation.y+angle
	if dt==0.:
		travel_yaw=heading
		stride_weight=moving
	else:
		travel_yaw=lerp_angle(travel_yaw,heading,1.-exp(-dt*(15. if moving>0. else 10.)))
	if kind:
		if swipe>swipe_seen+.02 and breed<0:Footwork.begin(self)
		elif kind==5 and cooldown>wait_seen+2.4 and breed<0 and dt>0.:Footwork.begin(self,Footwork.RETCH)
		wait_seen=cooldown
		var hips=wrapf(travel_yaw-rotation.y,-PI,PI)
		pivot.rotation=Vector3(0.,hips,0.)
		shamble(beat,speed,hips)
		if form>=0:Forms.pose(self,dt,speed)
		if breed>19:Horror.pose(self,dt,speed)
		elif breed>9:Beast.pose(self,dt,speed)
		elif breed>=0:Breed.pose(self,dt,speed)
		elif crippled or mutation>=21 or mutation==5:
			Feral.pose(self,dt,speed)
			if blow>=0.:swing(hips)
		else:
			swipe=maxf(0.,swipe-dt)
			if blow>=0.:swing(hips)
		swipe_seen=swipe
		return
	combat_pose=lerpf(combat_pose,float(firing_pose),1.-exp(-dt*17.))
	var step=sin(clock)*stride_weight
	var hips=stand(dt,speed,heading)
	pivot.rotation=Vector3(0.,hips,0.)
	var bob=cos(clock*2.)*stride_weight
	var lean=.072*dash_pose+.065*combat_pose*stride_weight
	torso.position.y=.916+.009*sin(breath)-lean*.6
	torso.rotation=Vector3(.106+.049*stride_weight+lean-stagger*.122+lag.x-.02*bob,-hips+step*.032+lag.y,.047*step+hit_side*stagger*.28+lag.z)
	head.rotation=Vector3(-.13-.036*stride_weight+.017*bob-.21*stagger-lag.x*.55-lag_v.x*.012,-step*.026-lag.y*.6,-.036*step+hit_side*stagger*.37-lag.z*.7)
	var brace=combat_pose*stride_weight
	var loose=(1.-combat_pose)*stride_weight
	var lower=draw_motion*.89+load_motion*.32+dash_pose*.14+.28*loose-.09*brace
	torso.rotation.z+=.064*step*loose
	torso.rotation.y+=.102*step*loose-.023*step*brace
	head.rotation.x-=.068*brace
	head.rotation.y-=.106*step*loose
	# A badly hurt body sinks onto the bad leg. Picture only, speed is untouched.
	if limp>0.:
		var weak=maxf(0.,sin(clock))*stride_weight*limp
		torso.position.y-=.035*weak
		torso.rotation.z+=.1*weak
		torso.rotation.x+=.06*limp
	toss=maxf(0.,toss-dt)
	flinch=maxf(0.,flinch-dt)
	lower+=Poses.body(self,dt)
	var recoil=sin(PI*flinch/.26)
	torso.rotation.z+=recoil*hit_side*.139
	torso.rotation.x-=recoil*.126
	head.rotation.x+=recoil*.156
	blade=lerpf(blade,Pose.STANCE[stance][0]*(1.-.45*loose),1.-exp(-dt*14.) if dt>0. else 1.)
	torso.rotation.y+=blade
	head.rotation.y-=blade*.93
	# The eyes go to the hands during a reload. Out and in are felt in the gun.
	if load_motion>0.:
		head.rotation.x+=.2*load_motion
		head.rotation.y+=.16*load_motion
	if load_phase>=0.:
		for at in [.17,.66,.87]:
			if load_seen<at and load_phase>=at:
				bump=.13 if at>.5 else -.09
				Footwork.kick(self,Vector3(.7,0.,-.5))
	load_seen=load_phase
	bump*=exp(-dt*15.)
	weapon.transform=Pose.place(self,lower-bump-stagger*wrist_kick,.17*load_motion,load_motion*.6-.23*draw_motion,Vector3(0,-.05*load_motion,-stagger*pullback-.04*load_motion))
	if action:action.tick(dt)
	if roll_elapsed>=0.:
		if leaping:Poses.leap(self,dt)
		else:roll_pose(dt)
	Pose.solve(self,dt)
	Wardrobe.motion(self,dt)

# The hero's hips, feet and balance. Returns how far the hips turn from the aim.
# Feet follow the way of travel, never the pointer: running backwards they step
# backwards, sideways they cross, and a standing body turns by stepping round.
func stand(dt,speed,heading):
	var off=wrapf(heading-rotation.y,-PI,PI)
	if speed<.4:backing=false
	elif absf(off)<1.45:backing=false
	elif absf(off)>2.05:backing=true
	if backing:off=wrapf(off+PI,-PI,PI)
	var turned=wrapf(rotation.y-facing,-PI,PI)
	facing=rotation.y
	if dt==0.:
		tread=speed
		hip_yaw=rotation.y+off*.62
		drive=Vector2.ZERO
		lag=Vector3.ZERO
		lag_v=Vector3.ZERO
		squat=0.
	else:
		tread=lerpf(tread,speed,1.-exp(-dt*19.))
		var goal=rotation.y+off*.62
		var gap=wrapf(goal-hip_yaw,-PI,PI)
		var rate=15.
		if speed<.3:
			# A slow turntable carries the feet along.
			if absf(turned)<dt*.8:hip_yaw+=turned
			elif absf(gap)>.6:stepping=true
			gap=wrapf(goal-hip_yaw,-PI,PI)
			if absf(gap)<.05:stepping=false
			rate=10. if stepping or absf(gap)>1. else 0.
		else:stepping=false
		var turn=clampf(gap*(1.-exp(-dt*rate)),-dt*17.,dt*17.)
		hip_yaw+=turn
		shuffle=lerpf(shuffle,minf(1.,absf(turn)/dt*.25)*(1.-stride_weight),1.-exp(-dt*16.))
		clock+=shuffle*dt*11.
		# Lean into a start, sit back into a stop, bank into a turn.
		var now=Vector2(sin(heading),cos(heading))*speed
		var gain=(now-drive).rotated(rotation.y)
		drive=now
		Footwork.kick(self,Vector3(gain.y*.62,0.,-gain.x*.5))
		spring(dt,230.,17.)
		var h=minf(dt,.034)
		squat_v+=(-squat*260.-squat_v*19.)*h
		squat+=squat_v*h
	var w=stride_weight
	var ground=lerpf(.56,GROUND_RUN,smoothstep(1.5,4.,tread))
	var stride=minf(Footwork.reach(tread,ground),.4)*(-1. if backing else 1.)
	var still=1.-w
	var brace=combat_pose*still
	var way=wrapf(heading+(PI if backing else 0.)-hip_yaw,-PI,PI) if tread>.3 else 0.
	var y=-(.02+.045*w+.05*brace+.043*dash_pose+.05*shuffle+clampf(squat,-.03,.3)+.028*cos(clock*2.)*w+crouch.x)
	var shift=-cos(clock)*.03*w
	pivot.position=Vector3(shift,y,0.)
	var fore=cos(way)
	var aside=sin(way)
	for i in 2:
		var side=i*2-1
		var f=Footwork.foot(fposmod((clock-PI*i)/TAU+ground*.5,1.),ground,stride,(.17+.05*w)*minf(1.,w*1.6)+.08*shuffle)
		# Set for a shot: left foot ahead, right foot out behind.
		Footwork.leg(thighs[i],calves[i],.03+f.x*fore+side*(.05*still+.12*brace)+(crouch.z if i else crouch.y),Footwork.HIP+y-f.y,f.x*aside-shift+side*(.02+.045*brace))
	crouch=Vector3.ZERO
	return wrapf(hip_yaw-rotation.y,-PI,PI)
const GROUND_RUN=.4

func spring(dt:float,stiff:float,calm:float)->void:
	var h:=minf(dt,.034)
	lag_v+=(-lag*stiff-lag_v*calm)*h
	lag+=lag_v*h

const HANG:Array[float]=[-.56,-.94,-.81,-.58,-.39,-.96,-.46,-.35]
# The walk of the infected. Twenty-five of these run every frame on a phone:
# typed, no arrays made, each part written once.
func shamble(dt:float,speed:float,hips:float)->void:
	var type:int=kind
	var c:float=clock
	var w:float=stride_weight
	var q:=quirk
	var air:float=breath
	var jar:float=stagger
	if dt>0.:
		var was:=tread
		tread=lerpf(was,speed,1.-exp(-dt*13.))
		var look:=rotation.y
		var turn:=wrapf(look-facing,-PI,PI)
		facing=look
		shuffle=lerpf(shuffle,minf(1.,absf(turn)/dt*.3)*(1.-w),1.-exp(-dt*12.))
		var push_v:=Vector3((was-tread)*1.2,clampf(turn,-.5,.5)*-4.5,0.)
		# Every foot that comes down sends a jolt up the body, most of all a heavy one.
		var fall_:=floori(c/PI+Footwork.GROUND[type])
		if fall_!=footfall:
			footfall=fall_
			var jolt:=(1.45 if type>5 else .35)*w
			push_v.x+=jolt
			push_v.z+=-jolt if fall_%2==0 else jolt
		# Nobody waits like a statue: a shoulder jerks, the head snaps round.
		var whim:=floori(air*.3+q*7.)
		if whim!=mood:
			mood=whim
			var die:=fposmod(sin(whim*12.9+q*78.)*437.5,1.)
			push_v+=Vector3(die*3.-1.,(die-.5)*5.,(fposmod(die*7.,1.)-.5)*6.)*(1.-w)
		lag_v+=push_v
		spring(dt,185.,10.5)
		gaze=lerpf(gaze,sin(mood*5.3+q*20.)*.62*(1.-w)*(1.-reach_weight),1.-exp(-dt*9.))
	else:
		tread=speed
		facing=rotation.y
	var run:=smoothstep(2.,3.6,tread)
	var ground:=clampf(Footwork.GROUND[type]-.05*tread,.38,.7)
	var reach:=minf(tread*ground*PI/(2.7+tread*2.43)/scale.y,.46)
	# A rig with parts of its own keeps the height it was built for.
	var own:bool=breed>=0
	var push:=0.
	var dip:=0.
	if blow>=0.:
		strike(dt)
		if not own:
			push=row[14]*grip
			dip=row[13]*grip
	var still:=1.-w
	var bob:=cos(c*2.)*w
	var roll:=cos(c)*w
	var shift:=-roll*(.05+.02*q)*(1.-.5*run)+.03*sin(air*.31+q*6.)*still
	var y:=0. if own else -.035-.05*q-.4*reach*reach-dip-.05*shuffle+(.024-.06*run)*bob
	pivot.position=Vector3(shift,y,push)
	var high:=(.05+.05*q+.17*run)*minf(1.,w*2.)+.07*shuffle
	var brace:=(still*(.1+.08*q)+.17*grip)*lead
	for i in 2:
		var side:=float(i*2-1)
		# See Footwork.foot() and Footwork.leg(), written out here for speed.
		var phase:=fposmod((c-PI*i)/TAU+ground*.5,1.)
		var ahead:=.02+brace*side-push
		var lift:=0.
		if phase<ground:ahead+=reach*(1.-2.*phase/ground)
		else:
			var u:=(phase-ground)/(1.-ground)
			ahead+=reach*(2.*u*u*(3.-2.*u)-1.)
			lift=high*sin(PI*u)
		# Shoved: one foot stays and drags, the other hurries after the body.
		if shove!=0.:
			if side==lead:ahead-=shove*.34
			else:
				ahead+=shove*.3
				lift+=absf(shove)*.13
		var down:=.937+y-lift
		var wide:=side*(.03+.05*dip)-shift
		var n:=clampf(sqrt(ahead*ahead+down*down),.3,.944)
		var knee:=acos(clampf((n*n-.450265)/.446544,-1.,1.))
		var bone:Node3D=thighs[i]
		bone.rotation=Vector3(-atan2(ahead,down)-atan2(.504*sin(knee),.443+.504*cos(knee)),0.,atan2(wide,down))
		bone=calves[i]
		bone.rotation=Vector3(knee,0.,0.)
	# The trunk rolls over the leg that carries it, the head comes a little late.
	var step:=sin(c)*w
	var late:=sin(c-.75)*w
	var slow:=sin(air*.5+q*9.)
	var hit:float=hit_side*jar
	var trunk:Node3D=torso
	trunk.position.y=.916+.008*sin(air)
	trunk.rotation=Vector3(.24+.3*q+(.07+.07*still)*slow+.05*w+.2*run-jar*.51+lag.x-.03*bob,-hips+step*(.13+.08*q)+lag.y+.05*slow*still,roll*(.06+.05*q)*(1.-.6*run)+.03*step+lag.z+hit*.28-shift*.9*still)
	var skull:Node3D=head
	skull.rotation=Vector3(-.2-.18*q-.05*w-.12*run+.05*cos(c*2.-.9)*w-.21*jar-lag_v.x*.024,.13*sin(air*.43+q*5.)+gaze-late*.09-lag.y*.8,-.17+.3*q-cos(c-.75)*w*.07+hit*.37-lag_v.z*.024)
	# One arm always hangs lower than the other, and both come up near food.
	var near:float=reach_weight
	var bend:float=HANG[type]
	for i in 2:
		var side:=float(i*2-1)
		var claw:=near*(.5+.3*sin(air*3.+i*2.2))
		var arm:Node3D=arms[i]
		arm.rotation=Vector3(bend+late*side*.6+(q-.62)*side*.55-.14*sin(air*.6+i)-claw-lag_v.x*.045,-side*.12*near,side*(.165+.05*slow)-lag_v.z*.03+lag.y*.25)

# Advances a blow, fills `row` from its keys and sets `grip`, how much shows.
func strike(dt:float)->void:
	blow+=dt
	var keys:PackedFloat32Array=Footwork.table(blow_kind)
	var end:float=Footwork.LAST[blow_kind]
	if blow>=end:
		Footwork.settle(self)
		return
	grip=smoothstep(0.,keys[0]*.95,blow)*(1.-smoothstep(end-.24,end,blow))
	var last:=keys.size()-15
	var to:=0
	while to<last and blow>=keys[to]:to+=15
	var from:=to-15
	if to==0 or blow>=keys[to]:
		for i in range(2,15):row[i]=keys[to+i]
		return
	var u:=(blow-keys[from])/(keys[to]-keys[from])
	var shape:=keys[to+1]
	if shape==1.:u=1.-(1.-u)*(1.-u)
	elif shape==2.:u=u*u
	else:u=u*u*(3.-2.*u)
	for i in range(2,15):row[i]=lerpf(keys[from+i],keys[to+i],u)

# Lays the blow over whatever the walk and the build have made of the body.
func swing(hips:float)->void:
	var k:=grip
	var s:=lead
	var trunk:Node3D=torso
	if blow_kind==Footwork.BUTT:
		trunk.rotation.x=lerpf(trunk.rotation.x,row[2],k)
		return
	trunk.rotation=trunk.rotation.lerp(Vector3(row[2]+lag.x,row[3]*s-hips,row[4]*s+lag.z),k)
	var skull:Node3D=head
	skull.rotation=skull.rotation.lerp(Vector3(row[5],row[6]*s,-row[4]*s*.5),k)
	# Drawn out along its own length for the few frames in which it is fastest.
	var smear:=.26*maxf(0.,1.-absf(blow-.175)/.05)
	var both:bool=blow_kind<=Footwork.SLAM
	for i in 2:
		var side:=float(i*2-1)
		var arm:Node3D=arms[i]
		var j:=7 if side==s else 10
		arm.rotation=arm.rotation.lerp(Vector3(row[j],row[j+1]*side,row[j+2]*side),k)
		if j==7 or both:arm.scale=(span1 if i else span0)*Vector3(1.-.2*smear,1.+smear,1.)
		# The great arms of the fourfold go with the small ones.
		if mutation==26:limbs[i].rotation.x=lerpf(limbs[i].rotation.x,row[j]*.85+.2,k)

# Reads the cast of a species for its rig. The wind-up shows as move_draw, the
# strike as move_go. A move that is over does not vanish: it lands, then fades.
const PLANTED=["maul","gnaw","web","clasp","topple","rake","press","drop","burst","foam"]
func follow(s:Dictionary,dt:float)->void:
	var now:String=s.get("cast","")
	move_land=0.
	if now:
		move=now
		move_t=clampf(1.-s.time/maxf(.01,s.duration),0.,1.)
		move_left=1.
		# Bodies that stay put strike when the damage falls, at the very end. The
		# others are carried by the move from .62 on.
		var late:=now in PLANTED
		move_draw=smoothstep(0.,.5,move_t)*(1.-(smoothstep(.85,.98,move_t) if late else smoothstep(.63,.82,move_t)))
		move_go=smoothstep(.86,1.,move_t) if late else smoothstep(.62,.79,move_t)
	elif move:
		var done:=move_t>.97
		move_t=minf(1.,move_t+dt*3.)
		move_left-=dt*2.6
		if move_left<=0.:
			move=""
			move_t=0.
			move_draw=0.
			move_go=0.
			return
		var keep:=exp(-dt*5.5)*(1. if move_left>.25 else move_left/(move_left+dt*2.6))
		move_draw*=keep
		move_go*=keep
		if done:move_land=sin(PI*clampf((1.-move_left)*2.,0.,1.))

func start_roll(dir,leap=false):
	leaping=leap
	pivot.position=Vector3.ZERO
	roll_heading=atan2(dir.x,dir.y)
	roll_elapsed=0.

func roll_pose(dt):
	# Pivot around the curled body rather than around the feet.
	roll_elapsed+=dt
	var t=clampf(roll_elapsed/.37,0.,1.)
	var tuck=smoothstep(0.,.19,t)*(1.-smoothstep(.68,1.,t))
	var spin=TAU*smoothstep(.025,.91,t)
	var yaw=wrapf(roll_heading-rotation.y,-PI,PI)
	var axis=Vector3(cos(yaw),0,-sin(yaw))
	var turn=Basis(axis,spin)
	var center=Vector3(0,.99,0)
	pivot.basis=turn*Basis(Vector3.UP,lerp_angle(pivot.rotation.y,yaw,tuck))
	pivot.position=Vector3(0,.99-.45*tuck+.1*sin(PI*t),0)-turn*center
	torso.rotation=torso.rotation.lerp(Vector3(.96,0,.18),tuck)
	head.rotation.x=lerpf(head.rotation.x,.58,tuck)
	for i in 2:
		thighs[i].rotation.x=lerpf(thighs[i].rotation.x,-1.62-.22*i,tuck)
		calves[i].rotation.x=lerpf(calves[i].rotation.x,2.19-.23*i,tuck)
	weapon.rotation=weapon.rotation.lerp(Vector3(.08,-1.19,-.4),tuck)
	weapon.position=weapon.position.lerp(Vector3(.34,.36,.245),tuck)
	if t>=1.:
		pivot.position=Vector3.ZERO
		roll_elapsed=-1.
		# Up on bent knees, then straight.
		squat=.16
		squat_v=0.
		Footwork.kick(self,Vector3(2.6,0.,0.))

func barrel_position(aim):
	if roll_elapsed<0.:return weapon.to_global(Vector3(0,0,muzzle_length))
	var t=roll_elapsed/.37
	var h=smoothstep(0.,.19,t)*(1.-smoothstep(.68,1.,t))
	return global_position+Vector3(aim.x*muzzle_length,1.23-.62*h,aim.y*muzzle_length)

func create_hound():
	pivot=Node3D.new()
	add_child(pivot)
	torso=piece(pivot,"hound",func(g):
		g.solid(Vector3(0,0,0),Vector3(.371,.443,1.04),"3c302e",.96,Vector3(-.065,0,0))
		g.solid(Vector3(0,.062,.329),Vector3(.453,.567,.464),"4b3430",.93,Vector3(-.21,0,0))
		g.rod(Vector3(0,.129,-.438),Vector3(0,.205,-.83),.067,"281f20",.38)
		g.rod(Vector3(0,.16,.399),Vector3(0,.342,.565),.215,"3c302c",.82)
		g.rod(Vector3(0,.245,.48),Vector3(0,.31,.545),.222,"b33223")
		for side in [-1,1]:
			g.solid(Vector3(.18*side,0,.014),Vector3(.048,.279,.38),"9e3929")
			for i in 4:
				g.box(Vector3(.209*side,.024,-.105+i*.08),Vector3(.027,.232,.038),"c49169",Vector3(-.365,0,0)))
	head=piece(torso,"muzzle",func(g):
		g.solid(Vector3.ZERO,Vector3(.36,.36,.369),"402b25",.946)
		g.solid(Vector3(0,-.132,.228),Vector3(.211,.158,.269),"965236",.84)
		g.box(Vector3(0,-.085,.375),Vector3(.158,.098,.072),"231e20")
		g.box(Vector3(0,-.203,.245),Vector3(.203,.095,.26),"702321")
		for s in [-1,1]:
			g.solid(Vector3(.125*s,.226,-.04),Vector3(.159,.265,.156),"30201f",.05,Vector3(.28,0,-s*.12),5)
			g.box(Vector3(s*.102,.03,.185),Vector3(.084,.048,.042),"ffb431",Vector3(0,0,s*.16))
			g.solid(Vector3(s*.072,-.187,.303),Vector3(.021,.087,.032),"fff1bc",1.8))
	head.position=Vector3(0,.297,.645)
	for i in 4:
		var leg=piece(torso,"paw",func(g):
			g.rod(Vector3.ZERO,Vector3(0,-.328,-.094),.116,"392925",.68)
			g.rod(Vector3(0,-.323,-.094),Vector3(0,-.554,.018),.067,"8f4c30",.68)
			g.solid(Vector3(0,-.569,.051),Vector3(.128,.095,.184),"ad6841"))
		leg.position=Vector3(.176*(1 if i%2==0 else -1),0,.352 if i<2 else -.364)
		arms.append(leg)
	clock=randf()*TAU
	animate(0,0,0)

# Hind legs push, the back opens, front legs catch: a real gallop, and a trot
# when slow. The bite crouches, springs with the jaws open and shakes.
func gallop(dt:float,speed:float)->void:
	var c:float=clock
	var w:float=stride_weight
	var fast:=smoothstep(1.,3.4,speed)
	if dt>0.:
		var turn:=wrapf(rotation.y-facing,-PI,PI)
		lag_v+=Vector3((tread-speed)*.5,clampf(turn,-.5,.5)*-3.5,clampf(turn,-.5,.5)*-2.5)
		spring(dt,170.,11.)
		if swipe>swipe_seen+.02:blow=0.
		swipe=maxf(0.,swipe-dt)
		swipe_seen=swipe
	tread=speed
	facing=rotation.y
	var back:=0.
	var snap:=0.
	if blow>=0.:
		blow+=dt
		back=smoothstep(0.,.1,blow)*(1.-smoothstep(.12,.18,blow))
		snap=smoothstep(.12,.19,blow)*(1.-smoothstep(.27,.55,blow))
		if blow>.6:blow=-1.
	var beat:=sin(c)*w
	var hop:=maxf(0.,sin(c+.5))*w
	pivot.position=Vector3(0.,.12*snap,-.16*back+.34*snap)
	torso.position.y=.609+hop*.13*fast-.07*back+.009*sin(breath)-.03*w*(1.-fast)*cos(c*2.)
	torso.rotation=Vector3(beat*.19*fast+.16*back-.3*snap+lag.x,lag.y,.05*sin(c)*w*(1.-fast)+lag.z)
	var shake:=snap*sin(blow*46.)*smoothstep(.2,.26,blow)
	head.rotation=Vector3(-beat*.27*fast+.1*sin(breath*.7)*(1.-w)-.45*back+.35*snap-lag_v.x*.02,.4*shake-lag.y*.8+.3*sin(breath*.31)*(1.-w),.25*shake)
	var swing:=(.165+.112*speed)*w
	for i in arms.size():
		var side:=float(i%2)
		# Trot: opposite corners together. Gallop: a pair at a time, a beat apart.
		var phase:=lerpf(PI*float((i==0) or (i==3)),(PI*.85 if i>1 else 0.)+side*.55,fast)
		var leg:Node3D=arms[i]
		leg.rotation.x=sin(c+phase)*swing-torso.rotation.x*.8+(-.75 if i<2 else .5)*snap+(.35 if i<2 else -.25)*back

func uniform(g):
	for side in [-1,1]:
		g.box(Vector3(side*.134,.445,.213),Vector3(.181,.224,.089),"6e653d",Vector3(0,side*.071,0))
		g.box(Vector3(side*.134,.527,.267),Vector3(.187,.081,.046),"928753")
		g.box(Vector3(side*.134,.453,.268),Vector3(.052,.071,.041),"3e3828")
		g.box(Vector3(side*.146,.528,-.574),Vector3(.071,.048,.031),"c5a175")
		g.box(Vector3(side*.256,.385,-.335),Vector3(.093,.364,.211),"564427")
		g.box(Vector3(side*.284,.438,-.353),Vector3(.113,.135,.248),"a78243")
		g.rod(Vector3(side*.257,.231,-.463),Vector3(side*.257,.612,-.463),.029,"433427")
		g.rod(Vector3(side*.216,.595,.113),Vector3(side*.196,.681,-.171),.047,"564126")
		for j in 3:
			var x=side*(.036+.047*j)
			g.rod(Vector3(x,.179,.201),Vector3(x,.294,.226),.019,"ba833b",.78)
	g.rod(Vector3(-.238,.63,-.393),Vector3(.238,.63,-.393),.101,"505839")
	for s in [-1,1]:g.rod(Vector3(s*.181,.63,-.393),Vector3(s*.143,.63,-.393),.108,"443126")
	g.box(Vector3(0,.313,-.564),Vector3(.21,.089,.021),"b8a977")
	g.rod(Vector3(.223,.464,-.384),Vector3(.238,.958,-.482),.013,"292931")
	g.solid(Vector3(-.183,.62,-.182),Vector3(.19,.19,.295),"aa301f",.23,Vector3(-.34,0,.62),5)
	g.solid(Vector3(-.297,.541,-.18),Vector3(.116,.263,.074),"cd4827",.485,Vector3(.34,0,-.539),5)

func costume(type):
	if type==0:return
	mutation=type
	if type>=21:
		Feral.dress(self,type)
		return
	var tint=["","a84427","bea53f","454c55","635848","9e4938","974735","804839","b55c31","463d2c","ac9470","728f82","3b4454","896535","748849","674432","5d5341","bc6b2a","682f36","685658","c49a39"][type]
	if type in [3,8,10,17,18]:
		shield=48 if type!=3 else 89
		plate=piece(torso,"armor"+str(type),func(g):
			g.solid(Vector3(0,.375,.066),Vector3(.561,.484,.401),tint,1.18)
			for i in 4:g.box(Vector3(0,.234+i*.092,.294),Vector3(.425,.052,.077),"483e34")
			if type==3:
				g.box(Vector3(.047,.259,.536),Vector3(.786,1.048,.097),"34373d",Vector3(-.111,0,0))
				for j in [-1,1]:g.box(Vector3(.047+.32*j,.259,.598),Vector3(.035,.957,.052),"97999b",Vector3(-.111,0,0))
				g.box(Vector3(.047,.54,.566),Vector3(.511,.129,.05),"8d9b99"))
	piece(torso,"gear"+str(type),func(g):
		match type:
			1,8,12,20:
				g.rod(Vector3(0,.065,-.363),Vector3(0,.762,-.363),.199,tint,1,10)
				for y in [.161,.314,.627]:g.rod(Vector3(0,y,-.363),Vector3(0,y+.067,-.363),.209,"423730",1,10)
				g.rod(Vector3(0,.778,-.363),Vector3(.263,.833,-.391),.038,"cfa153")
				g.rod(Vector3(.195,.832,-.363),Vector3(.32,.48,-.14),.022,"3f3934")
				g.box(Vector3(0,.491,-.562),Vector3(.209,.208,.03),"e4cc87",Vector3(0,0,.785))
			6:
				g.rod(Vector3(0,.747,.212),Vector3(.151,.478,.428),.046,"ad412e")
				g.rod(Vector3(.151,.478,.428),Vector3(-.045,.144,.441),.048,"963525",.42)
			2,7,14,18:
				for i in 7:
					var a=i*2.4
					g.solid(Vector3(.254*sin(a),.42+.217*cos(a),-.257),Vector3(.247,.296,.24),Color(tint).lightened(.074*i),.76,Vector3.ZERO,6)
				g.solid(Vector3(0,.675,.188),Vector3(.34,.261,.369),tint,.809)
			11,15:
				g.solid(Vector3(0,.371,-.339),Vector3(.481,.46,.326),tint)
				g.box(Vector3(0,.381,-.517),Vector3(.31,.093,.031),"f9eed9")
				g.box(Vector3(0,.381,-.517),Vector3(.089,.303,.031),"f9eed9")
			17:
				g.rod(Vector3(.4,-.52,.25),Vector3(.4,1.05,.25),.037,"524535")
				g.solid(Vector3(.4,1.039,.25),Vector3(.527,.074,.527),"b13e2a",1,Vector3(PI*.5,0,0))
				g.box(Vector3(.4,1.039,.302),Vector3(.348,.082,.037),"eadbb5")
			_:
				for side in [-1,1]:
					g.solid(Vector3(.291*side,.534,0),Vector3(.273,.251,.362),tint,.766)
					g.rod(Vector3(side*.198,.156,-.18),Vector3(side*.153,.581,-.229),.038,"514432")
				g.solid(Vector3(0,.216,0),Vector3(.534,.17,.417),tint)
		return
	)
	if type in [1,3,8,11,16,17,20]:
		piece(head,"hat"+str(type),func(g):
			g.solid(Vector3(0,.201,0),Vector3(.461,.245,.48),tint,.727)
			g.solid(Vector3(0,.134,.028),Vector3(.498,.058,.553),tint)
			if type in [3,8]:g.box(Vector3(0,.008,.232),Vector3(.422,.172,.063),"2f3c41",Vector3(-.153,0,0)))

func alpha(index):
	boss_type=index
	piece(torso,"boss"+str(index),func(g):
		var accent=["773529","be4931","354553","995340","be8e36","54623a","875d45","b0b494","e59330","632823"][index]
		g.solid(Vector3(0,.231,.103),Vector3(.524,.677,.32),accent,.79)
		for s in [-1,1]:
			g.solid(Vector3(s*.276,.631,-.048),Vector3(.352,.256,.578),accent,.84)
			for j in 3:
				g.rod(Vector3(s*.296,.647,-.214+j*.158),Vector3(s*.41,.91,-.27+j*.171),.068,"ccb890",.06)
		if index in [0,2,8]:
			g.rod(Vector3(.441,.183,.435),Vector3(.422,-.42,.654),.034,"623e23")
			g.box(Vector3(.587,-.301,.635),Vector3(.315,.345,.057),"ad9e87",Vector3(-.32,.066,.077))
			g.box(Vector3(.729,-.318,.641),Vector3(.043,.324,.062),"75211b",Vector3(-.32,.066,.077))
		else:
			g.solid(Vector3(0,.56,-.316),Vector3(.447,.49,.378),accent,.732))

