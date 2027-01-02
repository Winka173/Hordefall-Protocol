extends Node
# The collection as a showroom: a list on the left, the real model turning in
# the middle, a few facts on the right. One stage, one model on it. Everything
# is built when it is asked for, a few milliseconds a frame, by the same code
# that builds it for the field. The node lives only while the page is open.
const Post=preload("res://old/post.gd")
const C=preload("res://old/catalog.gd")
const Codex=preload("res://old/codex.gd")
const Threat=preload("res://old/threat.gd")
const Tactics=preload("res://old/tactics.gd")
const Breeds=preload("res://old/breeds.gd")
const Beasts=preload("res://old/beasts.gd")
const Horrors=preload("res://old/horrors.gd")
const Secret=preload("res://old/recipes.gd")
const Specimens=preload("res://old/specimens.gd")
const Lineage=preload("res://old/adaptation.gd")
const Actor=preload("res://old/actor.gd")
const Rags=preload("res://old/rags.gd")
const Alpha=preload("res://old/alpha.gd")
const Moves=preload("res://old/alpha_moves.gd")
const Titan=preload("res://old/titan_moves.gd")
const AlphaRig=preload("res://old/alpha_rig.gd")
const Garage=preload("res://old/garage.gd")
const Heli=preload("res://old/heli_model.gd")
const Rig=preload("res://old/transport_rig.gd")
const Aux=preload("res://old/aux_models.gd")
const Driving=preload("res://old/driving.gd")
const Geo=preload("res://old/geometry.gd")
const Arsenal=preload("res://old/arsenal.gd")
const Dress=preload("res://old/gun_dress.gd")
const Fit=preload("res://old/combo_look.gd")
const BagLook=preload("res://old/bag_look.gd")
const Combo=preload("res://old/combo.gd")
# Pages of Interface.BOOK shown here, and the group each one records.
const GROUP={0:"enemy",2:"boss",4:"map",14:"weapon",28:"mix",29:"part",30:"vehicle"}
const TITLE=["VEHICLES","XE VÀ MÁY BAY"]
# These lists show a picture taken of the model. The others have drawn icons.
const SHOT=[0,2,30]
const PER=8
const STAGE=Rect2(-212,-168,430,404)
const KEEP=10          # models kept ready
const PRINTS=32        # small pictures kept
const SLICE=2600       # microseconds of building a frame
# Which gun shows a form off best: bounce, spread, pierce, burst, split.
const BEARER=[8,4,10,9,6]
const PLACE=[["Towns","Thị trấn"],["Industry","Khu công nghiệp"],["Hospitals","Bệnh viện"],["Bases and prisons","Căn cứ và nhà tù"],["Water","Vùng nước"],["Woods and farms","Rừng và nông trại"],["Laboratories","Phòng thí nghiệm"]]
const TOWNSFOLK=[0,1,2,3,10,16,15,14]
# kind, names, one line each. Whatever drives or flies in the game stands here.
const FLEET=[
	["moto","Motorbike","Xe máy","Fastest way through a street. One hit throws you off.","Nhanh nhất trên phố. Dính một đòn là ngã."],
	["quad","Quad Bike","Xe bốn bánh","Turns on the spot and carries one friend.","Quay đầu gọn, chở thêm được một người."],
	["pickup","Pickup","Xe bán tải","Room for three in the back.","Thùng sau chở được ba người."],
	["jeep","Gun Jeep","Xe jeep gắn súng","A machine gun sits on the roll bar.","Có súng máy gắn trên khung xe."],
	["ram","Ram Truck","Xe húc","Built to go through a crowd, not around it.","Sinh ra để húc thẳng qua bầy zombie."],
	["mrap","Armoured Car","Xe bọc thép","Slow, closed and very hard to stop.","Chậm, kín và rất khó chặn."],
	["sedan","Sedan","Xe con","Left where the traffic stopped.","Nằm lại đúng chỗ kẹt xe hôm đó."],
	["hatch","Hatchback","Xe gia đình cỡ nhỏ","Half the town drove one.","Nửa thị trấn từng đi loại này."],
	["wagon","Station Wagon","Xe gia đình","Packed for a trip nobody finished.","Đồ chất đầy cho chuyến đi dang dở."],
	["coupe","Coupe","Xe hai cửa","Low, loud and out of fuel.","Gầm thấp, máy ồn, đã cạn xăng."],
	["suv","Off-roader","Xe gầm cao","Good cover for two.","Đủ che cho hai người."],
	["taxi","Taxi","Taxi","The meter is still running.","Đồng hồ tính tiền vẫn chạy."],
	["police","Police Car","Xe cảnh sát","First on the scene, never left it.","Đến hiện trường đầu tiên rồi ở lại luôn."],
	["van","Van","Xe tải nhỏ","Its side stops small rounds.","Thành xe cản được đạn nhỏ."],
	["minibus","Minibus","Xe mười sáu chỗ","Took people out of town until the road closed.","Chở người rời phố cho tới khi đường bị chặn."],
	["bus","City Bus","Xe buýt","A wall across the whole street.","Chắn ngang cả con phố."],
	["box","Box Truck","Xe tải thùng","Shops waited for this delivery.","Chuyến hàng các tiệm vẫn đang đợi."],
	["garbage","Garbage Truck","Xe rác","Heavy enough to hide behind.","Đủ nặng để núp phía sau."],
	["mixer","Concrete Mixer","Xe trộn bê tông","The load set hard long ago.","Bê tông trong bồn đã đông cứng từ lâu."],
	["semi","Road Train","Xe đầu kéo","The longest thing on the road.","Dài nhất trên đường."],
	["bicycle","Bicycle","Xe đạp","No fuel, no noise, no owner.","Không xăng, không tiếng ồn, không chủ."],
	["arrive-army","Troop Truck","Xe chở quân","Brings soldiers to the road.","Đưa lính tới tận đường."],
	["arrive-apc","Armoured Carrier","Xe thiết giáp","Drops a squad under fire.","Thả tiểu đội ngay giữa làn đạn."],
	["arrive-tank","Battle Tank","Xe tăng","Clears a street with one shell.","Một phát pháo dọn sạch con phố."],
	["arrive-howitzer","Howitzer","Pháo tự hành","Hits what you cannot see yet.","Bắn tới cả chỗ bạn chưa nhìn thấy."],
	["arrive-medic","Ambulance","Xe cứu thương","Stops, heals, leaves.","Dừng lại, chữa thương, rồi đi."],
	["arrive-crawler","Gun Crawler","Rô-bốt xích","A small tracked gun that follows orders.","Khẩu súng nhỏ chạy xích, biết nghe lệnh."],
	["arrive-recon","Scout Drone","Drone trinh sát","Shows what waits around the corner.","Cho thấy thứ đang chờ sau góc phố."],
	["arrive-combat","Combat Drone","Drone chiến đấu","Flies beside the squad and shoots.","Bay cạnh tiểu đội và bắn yểm trợ."],
	["rig-truck","Evacuation Truck","Xe sơ tán","Waits at the gate while you hold it.","Đợi ở cổng trong lúc bạn cầm cự."],
	["rig-carrier","Evacuation Carrier","Xe bọc thép sơ tán","Eight wheels and a thick door.","Tám bánh và cánh cửa rất dày."],
	["dozer","Armored Dozer","Xe ủi bọc thép","Clears a lane, leaves earth walls behind.","Ủi sạch một làn, để lại hai bờ đất."],
	["engineer","Engineer Truck","Xe công binh","Brings sandbags, a turret and tools.","Chở bao cát, ụ súng và đồ nghề."],
	["siren","Siren Truck","Xe còi hụ","Pulls the horde away with its horns.","Hú còi kéo cả bầy đi chỗ khác."],
	["heli-sar","Rescue Helicopter","Trực thăng cứu nạn","The one that brought you here.","Chiếc đã đưa bạn tới đây."],
	["heli-evac","Medical Helicopter","Trực thăng quân y","The ride out when the area is clear.","Chuyến bay ra khi khu vực đã yên."],
	["heli-gunship","Gunship","Trực thăng vũ trang","Circles above and fires for a while.","Lượn vòng phía trên và bắn yểm trợ."],
	["plane","Drop Plane","Máy bay thả hàng","Smoke and flares under each wing.","Khói và pháo sáng treo dưới hai cánh."],
	["transport_plane","Transport Plane","Máy bay vận tải","Carries supplies over the lost roads.","Chở đồ tiếp tế qua những con đường đã mất."]]

var g
var desk
var stage:SubViewport
var cam:Camera3D
var sky:Environment
var ground:MeshInstance3D
var park:Node3D        # holds the models of the stage
var room:SubViewport   # the photo studio behind the lists
var booth:Node3D
var world:World3D
var light:Environment
var brain=Alpha.new()

var models={}          # key -> model
var pics={}            # key -> {view, used, done}
var wait=[]            # meshes a worker still draws
var task=-1
var raw=null
var had=[]
var want=""
var shown=""
var shelf=[]
var shot={}
var turns=0

var stamp=[]
var rows=[]
var known={}
var last_focus=-1
var area=Rect2()
var yaw=0.
var tilt=0.
var near=1.
var calm=9.
var fade=0.
var clock=0.
var blow=1.6
var held=false
var finger=-1

# ---- hooks for the interface

# Draws the open page. False: this page keeps its plain list.
static func render(h,c,desk_):
	var game=h.game
	if not GROUP.has(desk_.filter):return false
	var s=desk_.show
	if not is_instance_valid(s) or s.is_queued_for_deletion():
		s=new()
		s.g=game
		s.desk=desk_
		game.add_child(s)
		desk_.show=s
	s.paint(h,c)
	return true

static func choose(game,desk_,a):
	if game.state!="database" or not GROUP.has(desk_.filter):return false
	if a.begins_with("look_"):
		desk_.pick["show%d"%desk_.filter]=int(a.substr(5))
		return true
	if a in ["dress_0","dress_1"]:
		var id=desk_.pick.get("show14",-1)
		if id<0:return true
		var skin=desk_.pick.get("skin%d"%id,present(game,id)).duplicate()
		var i=int(a.right(1))
		skin[i]=(skin[i]+2)%[5,6][i]-1
		desk_.pick["skin%d"%id]=skin
		return true
	return false

# ---- the two rooms

func _ready():
	had=stores().map(func(d):return d.size())
	sky=air(Color("23262a"))
	light=air(Color.BLACK)
	light.background_mode=Environment.BG_CLEAR_COLOR
	stage=SubViewport.new()
	stage.own_world_3d=true
	stage.size=Vector2i(STAGE.size)
	stage.msaa_3d=Viewport.MSAA_DISABLED if g.reduced else Viewport.MSAA_2X
	stage.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(stage)
	lamps(stage,not g.reduced)
	cam=eye(stage,sky)
	park=Node3D.new()
	stage.add_child(park)
	ground=MeshInstance3D.new()
	ground.mesh=PlaneMesh.new()
	ground.mesh.size=Vector2.ONE*2.
	var pool=GradientTexture2D.new()
	pool.gradient=Gradient.new()
	pool.gradient.set_color(0,Color(1,1,1,1))
	pool.gradient.set_color(1,Color(1,1,1,0))
	pool.fill=GradientTexture2D.FILL_RADIAL
	pool.fill_from=Vector2(.5,.5)
	pool.fill_to=Vector2(1.,.5)
	var soil=StandardMaterial3D.new()
	soil.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	soil.albedo_color=Color("4a4b43")
	soil.albedo_texture=pool
	soil.roughness=1.
	ground.material_override=soil
	ground.position.y=-.004
	stage.add_child(ground)
	world=World3D.new()
	room=SubViewport.new()
	room.world_3d=world
	room.size=Vector2i(2,2)
	room.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(room)
	lamps(room,false)
	booth=Node3D.new()
	room.add_child(booth)

static func air(back):
	var e=Environment.new()
	e.background_mode=Environment.BG_COLOR
	e.background_color=back
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("9aa3b0")
	e.ambient_light_energy=.66
	e.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	return e

static func lamps(view,cast_shadow):
	for row in [[-48,-38,"ffdcb0",1.15,cast_shadow],[-20,150,"7fa0d8",.65,false]]:
		var sun=DirectionalLight3D.new()
		sun.rotation_degrees=Vector3(row[0],row[1],0)
		sun.light_color=Color(row[2])
		sun.light_energy=row[3]
		sun.shadow_enabled=row[4]
		sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
		sun.directional_shadow_max_distance=70.
		view.add_child(sun)

static func eye(view,env):
	var e=Camera3D.new()
	e.fov=24.
	e.near=.05
	e.far=200.
	e.environment=env
	view.add_child(e)
	return e

# Places the camera so the whole model fits. Without a heading it leaves room
# for a full turn.
static func aim(e,size,mid,pitch,aspect,heading=null,k=1.):
	var x=size.x*.5
	var z=size.z*.5
	var wide=Vector2(x,z).length()*.95
	var deep=wide
	if heading!=null:
		wide=absf(x*cos(heading))+absf(z*sin(heading))
		deep=absf(x*sin(heading))+absf(z*cos(heading))
	var high=size.y*.5*cos(pitch)+deep*absf(sin(pitch))
	var far=(maxf(high,wide/aspect)/tan(deg_to_rad(e.fov)*.5)*1.08+deep*.7)*k
	e.transform=Transform3D(Basis(Vector3.RIGHT,-pitch),Vector3(0,mid,0)+Vector3(0,sin(pitch),cos(pitch))*far)

func stores():return [Actor.models,Garage.meshes,Heli.meshes,Rig.meshes,Aux.cache]

# Meshes made only for looking at leave the shared stores again.
func tidy(limit):
	var list=stores()
	for i in list.size():
		var over=list[i].size()-had[i]-limit
		if over<=0:continue
		for key in list[i].keys().slice(had[i],had[i]+over):list[i].erase(key)

func _exit_tree():
	if task>=0:WorkerThreadPool.wait_for_task_completion(task)
	task=-1
	# A mesh left empty would stay empty in the stores of the field.
	for row in wait:fill(row)
	wait.clear()
	for key in models:models[key].steps.clear()
	tidy(0)
	if desk and is_same(desk.show,self):desk.show=null

# ---- building, a slice each frame

func _process(dt):
	if g.state!="database" or not GROUP.has(desk.filter):
		queue_free()
		set_process(false)
		return
	turns+=1
	var until=Time.get_ticks_usec()+SLICE
	while Time.get_ticks_usec()<until and work():pass
	take()
	play(minf(dt,.05))
	if turns%30==0:prune()

func work():
	if task>=0:
		if not WorkerThreadPool.is_task_completed(task):return false
		WorkerThreadPool.wait_for_task_completion(task)
		task=-1
	for i in wait.size():
		var row=wait[i]
		if not Geo.ready(row[2]):continue
		fill(row)
		wait.remove_at(i)
		return true
	var m=pending()
	if m==null:return false
	if m.steps.is_empty():
		if wait:return false
		finish(m)
		return true
	var step=m.steps.pop_front()
	Geo.lazy=step[1]
	step[0].call()
	Geo.lazy=false
	if step[1]:
		wait.append_array(Geo.waiting)
		Geo.waiting.clear()
	return true

static func fill(row):
	Geo.take(row[2])
	if not row[2][0]._v.is_empty():row[2][0]._fill(row[0],row[1])

# The open entry first, then the pictures of the list from top to bottom.
func pending():
	for key in ([want] if want else [])+shelf:
		if key!=want and pics.has(key):continue
		if not models.has(key):models[key]=plan(key)
		if not models[key].ready:return models[key]
		if key!=want:return null
	return null

func plan(key):
	var n=Array(key.split("/")).map(func(v):return int(v))
	var id=n[1]
	var m={"key":key,"filter":n[0],"id":id,"root":Node3D.new(),"body":Node3D.new(),"steps":[],"ready":false,"size":Vector3.ONE,"mid":.5,"at":Vector3.ZERO,"spin":[],"z":null,"beat":0,"again":0.,"kick":0.,"burst":0,"flash":null,"dark":n[-1]==0,"used":turns}
	m.root.visible=false
	park.add_child(m.root)
	m.root.add_child(m.body)
	match m.filter:
		0,2:
			m.z=Actor.new()
			m.body.add_child(m.z)
			if m.filter==2:m.steps=[[born.bind(m.z,7,0),true],[crown.bind(m.z,id),true]]
			else:
				var body=Threat.BODIES[id]
				m.steps=[[born.bind(m.z,body[0],body[1]),true],[breed.bind(m,id),true]]
		30:machine(m,FLEET[id][0])
		14:weapon(m,id,n[2],n[3])
		28:
			var mix=blend(id)
			weapon(m,mix[0],mix[1],mix[2])
		29:m.steps=[[piece.bind(m,id),false]]
	return m

func born(z,kind,suit):
	z.create(kind)
	if suit:z.costume(suit)

func breed(m,id):
	var z=m.z
	z.set_meta("type_id",id)
	z.vitality=100
	z.health=100
	Specimens.mount(z,id)
	# The one that swims under the mud comes up to be seen.
	if z.has_meta("breed") and z.get_meta("breed").has("sunk"):z.get_meta("breed").sunk=0.
	if id>=80 or z.kind<1 or z.kind>5:return
	var fit=Rags.JOBS[id] if Rags.JOBS.has(id) else TOWNSFOLK[id%8]
	var tag="/%d.%d.%d"%[fit,id%3,2 if id==3 else int(id<10)]
	for i in 8:m.steps.append([wear.bind(z,i,tag),true])

# The clothes of the street, one piece at a time.
func wear(z,i,tag):
	var row=[[z.torso,"body"],[z.head,"skull"],[z.arms[0],"arm-1"],[z.arms[1],"arm1"],[z.thighs[0],"leg"],[z.thighs[1],"leg"],[z.calves[0],"calf"],[z.calves[1],"calf"]][i]
	if not is_instance_valid(row[0]) or not row[0].has_meta("salvage"):return
	var id=str(z.kind)+row[1]+tag
	row[0].mesh=Rags.mesh(z,id)
	row[0].set_meta("salvage",["body",id])

func crown(z,id):
	z.alpha(Threat.SKINS[mini(id,Threat.SKINS.size()-1)])
	AlphaRig.attach(z,id)
	z.set_meta("boss",id)
	z.vitality=1000
	z.health=1000
	if z.guard:z.shield=260
	if z.sockets.size()>1:brain.bind(z)

# Wheels sit in one batch that measures its mesh once, so they come first and whole.
func machine(m,kind):
	var k=kind.get_slice("-",1) if "-" in kind else ""
	if kind.begins_with("arrive-") and Garage.GEAR.has(k):
		var s=Garage.GEAR[k]
		m.steps.append([wheel.bind(s[0],s[1],s[2]),false])
	elif k in ["tank","howitzer"]:
		m.steps.append([wheel.bind(.33,.4,"road"),false])
		m.steps.append([link.bind(Vector3(.5,.09,.2)),false])
	elif k=="crawler":
		m.steps.append([wheel.bind(.16,.2,"road"),false])
		m.steps.append([link.bind(Vector3(.26,.07,.13)),false])
	elif kind=="rig-truck":m.steps.append([wheel.bind(.58,.32,"mud"),false])
	elif kind=="rig-carrier":m.steps.append([wheel.bind(.53,.36,"mud"),false])
	if kind.begins_with("heli-"):
		for part in ["hull","rotor","fan","door"]:m.steps.append([lift.bind(m,part,["sar","evac","gunship"].find(k)),true])
	else:m.steps.append([assemble.bind(m,kind,k),true])

func wheel(r,wide,style):Garage.wheel_mesh(r,wide,style)
func link(size):Garage.link_mesh(size)

func lift(m,part,k):
	var node=Heli.place(m.body,part,k)
	match part:
		"rotor":
			node.position=Vector3(0,2,-.2)
			m.spin.append([node,"y",7.])
		"fan":
			node.position=Vector3(-.39,2.11,-7.61)
			node.rotation.z=PI*.5
			m.spin.append([node,"y",12.])
		"door":node.position=Vector3(-1.142,.142,-.46)

func assemble(m,kind,k):
	if kind.begins_with("arrive-"):
		Garage.arrival(m.body,k,{"medic":"cfc7ae","recon":"8fa09a"}.get(k,"5f6646"),"b0402c")
		return
	match kind:
		"rig-truck":Rig.build(m.body,false)
		"rig-carrier":Rig.build(m.body,true)
		"dozer":Aux.dozer(m.body)
		"engineer":Aux.engineer(m.body)
		"siren":Aux.siren(m.body)
		"plane":m.spin.append([Aux.plane(m.body).prop,"z",11.])
		"transport_plane":
			var Airbase=load("res://old/airbase.gd")
			var body=Garage.detail_plane(Airbase.aircraft(true)).build(m.body,Geo.Paint.AIRCRAFT)
			var old=body.get_child_count()
			Airbase.propellers(body)
			for i in range(old,body.get_child_count()):m.spin.append([body.get_child(i),"z",11.])
		_:
			var dice=RandomNumberGenerator.new()
			dice.seed=kind.hash()
			var coat=Garage.livery(kind,Garage.PAINTS[dice.randi_range(0,Garage.PAINTS.size()-1)],dice)
			Garage.instance(m.body,kind,Garage.PARKED,Garage.look(coat[0],coat[1],Garage.PARKED,dice))

func weapon(m,id,e,f):
	if not Arsenal.merged.has(id) or not Arsenal.built.has(id):m.steps=[[forge.bind(id),false],[cast.bind(id),false]]
	m.steps.append([hold.bind(m,id),false])
	if e>=0 or f>=0:m.steps.append([fitted.bind(m,id,e,f),false])
	m.steps.append([muzzle.bind(m,id,e),false])

# The outline is worked out beside the game, only the mesh is made here.
func forge(id):
	task=WorkerThreadPool.add_task(func():raw=Arsenal.smith(id),true)

func cast(id):
	if raw==null:return
	if not Arsenal.built.has(id):Arsenal.built[id]={"mesh":raw.done(),"pivot":raw.pivots}
	if not Arsenal.merged.has(id):Arsenal.merged[id]=raw.whole()
	raw=null

func hold(m,id):
	var n=MeshInstance3D.new()
	n.mesh=Dress.paint(id,"all",Arsenal.whole(id),g.player.gun_finish if is_instance_valid(g.player) else "")
	m.body.add_child(n)

# The same parts, places and sizes as on the gun in the field.
func fitted(m,id,e,f):
	var node=Node3D.new()
	node.scale=Vector3(Fit.FAT,Fit.FAT,1.)
	m.body.add_child(node)
	var hard=Geo.new()
	var lit=Geo.new()
	var end=Arsenal.muzzle(id)
	if e>=0:Fit.barrel(hard,lit,e,false,end,Dress.rim(id,end-.1,.08))
	if f>=0:
		var z=.42 if id in [0,5,27] else lerpf(.42,end,.42)
		Fit.form(hard,lit,f,z,Dress.rim(id,z,.07),Fit.TINT[e] if e>=0 else "e8c98a")
	g.mix.look.join(node,hard,lit)

func muzzle(m,id,e):
	var lit=Geo.new()
	var tint=Color(Fit.TINT[e]).lightened(.35) if e>=0 else Color("ffdc83")
	for i in 5:
		var way=Vector3(cos(i*TAU/5.),sin(i*TAU/5.),.9).normalized()
		lit.rod(Vector3.ZERO,way*(.34 if i%2 else .24),.07,tint,.05,5)
	lit.rod(Vector3.ZERO,Vector3(0,0,.5),.1,tint.lightened(.3),.05,6)
	m.flash=Node3D.new()
	var end=Arsenal.muzzle(id)
	var r=Dress.rim(id,end-.1,.08)
	m.flash.position=Vector3(0,(r.y+r.z)*.5,end+.04)
	m.flash.visible=false
	m.body.add_child(m.flash)
	g.mix.look.join(m.flash,Geo.new(),lit)

func piece(m,id):BagLook.stand(m.body,BagLook.piece(id,g.bag.ITEMS),1.)

func finish(m):
	if m.z:
		for i in 10:m.z.animate(.04,1.1,0.)
	var list=[]
	bounds(m.body,Transform3D.IDENTITY,list)
	var box=list[0] if list else AABB(Vector3(-.5,0,-.5),Vector3.ONE)
	for b in list:box=box.merge(b)
	var c=box.get_center()
	m.size=box.size
	if m.filter in SHOT:
		# Feet and wheels stay on the ground, whatever hangs lower lifts the rest.
		var up=maxf(0.,-box.position.y)
		m.at=Vector3(-c.x,up,-c.z)
		m.mid=c.y+up
	else:
		m.at=-c
		m.mid=0.
	m.body.position=m.at
	if m.dark:shade(m.root)
	m.ready=true
	m.used=turns
	tidy(700)

static func bounds(node,at,out):
	for n in node.get_children():
		if not n is Node3D or not n.visible or n.is_queued_for_deletion():continue
		var t=at*n.transform
		if n is MeshInstance3D and n.mesh and n.mesh.get_surface_count():out.append(t*n.mesh.get_aabb())
		bounds(n,t,out)

# Not met yet: only the outline.
static var ink
static func shade(node):
	if not ink:
		ink=StandardMaterial3D.new()
		ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		ink.albedo_color=Color("0d0e0f")
	for n in node.find_children("*","GeometryInstance3D",true,false):n.material_override=ink

func drop(key):
	models[key].steps.clear()
	models[key].root.queue_free()
	models.erase(key)

func prune():
	for key in models.keys():
		if not models[key].ready and key!=want and not key in shelf:drop(key)
	var list=models.keys().filter(func(k):return models[k].ready and k!=want and k!=shown and k!=shot.get("key",""))
	list.sort_custom(func(a,b):return models[a].used<models[b].used)
	while list and models.size()>KEEP:drop(list.pop_front())

# ---- pictures for the lists

func take():
	if shot:
		if Engine.get_frames_drawn()<=shot.frame:return
		var m=models[shot.key]
		booth.remove_child(m.root)
		park.add_child(m.root)
		m.root.visible=shot.key==shown
		pics[shot.key].done=true
		shot={}
	for key in ([want] if want else [])+shelf:
		if pics.has(key) or not models.has(key) or not models[key].ready or not models[key].filter in SHOT:continue
		var m=models[key]
		var view=blank()
		var turn=.5 if m.z else -.75
		m.root.rotation.y=turn
		m.root.visible=true
		park.remove_child(m.root)
		booth.add_child(m.root)
		aim(view.get_child(0),m.size,m.mid,.14 if m.z else .4,1.,turn,.94)
		view.render_target_update_mode=SubViewport.UPDATE_ONCE
		pics[key]={"view":view,"used":turns,"done":false}
		shot={"key":key,"frame":Engine.get_frames_drawn()}
		return

func blank():
	if pics.size()>=PRINTS:
		var old=""
		for key in pics:
			if not key in shelf and key!=want and (not old or pics[key].used<pics[old].used):old=key
		if old:
			var kept=pics[old].view
			pics.erase(old)
			return kept
	var view=SubViewport.new()
	view.world_3d=world
	view.size=Vector2i(112,112)
	view.transparent_bg=true
	view.msaa_3d=Viewport.MSAA_2X
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(view)
	eye(view,light)
	return view

# ---- the stage

func play(dt):
	var next=models.get(want)
	if shown!=want and next and next.ready and shot.get("key","")!=want and (not next.filter in SHOT or pics.has(want)):
		if models.has(shown):models[shown].root.visible=false
		shown=want
		next.root.visible=true
		fade=0.
		yaw=.45 if next.z else (-.75 if next.filter==30 else 1.15)
		tilt=0.
		near=1.
		calm=9.
		blow=1.7
		clock=0.
		ground.visible=next.filter in SHOT
		ground.scale=Vector3.ONE*maxf(.6,Vector2(next.size.x,next.size.z).length()*.95)
		sky.background_color=Color("565b57" if next.dark else "23262a")
	var m=models.get(shown)
	if m==null:return
	m.used=turns
	fade=minf(1.,fade+dt*5.)
	clock+=dt
	calm+=dt
	if g.controller:
		var pads=Input.get_connected_joypads()
		var push=Input.get_joy_axis(pads[0],JOY_AXIS_RIGHT_X) if pads else 0.
		if absf(push)>.2:turn(Vector2(push*dt*190.,0))
	if calm>2.6 and not held and not g.reduced:yaw+=dt*.34*smoothstep(2.6,4.,calm)
	if shot.get("key","")==shown:return
	m.root.rotation.y=yaw
	live(m,dt)
	aim(cam,m.size,m.mid,clampf((.15 if m.z else (.38 if m.filter==30 else .14))+tilt,-.08,1.1),STAGE.size.x/STAGE.size.y,null,near)

func turn(d):
	yaw+=d.x*.011
	tilt=clampf(tilt+d.y*.005,-.3,.7)
	calm=0.

func live(m,dt):
	if not g.reduced:
		for row in m.spin:
			if is_instance_valid(row[0]):row[0].rotation[row[1]]+=dt*row[2]
	if not m.dark and m.filter!=30 and m.filter!=29:
		blow-=dt
		if blow<=0.:
			strike(m)
			blow=5.6+m.beat%3*.7
	if m.z:
		var z=m.z
		count(m,dt)
		# A few steps on the spot, then a rest.
		z.animate(dt,1.15 if fmod(clock,9.)<5.4 and not m.dark else 0.,0.)
		if m.filter==2 and z.sockets.size()>1:
			brain.pose(z)
			# High jumps would leave the picture.
			if z.get_meta("alpha_state").cast in ["leap","ambush"]:z.pivot.position.y*=.3
	elif m.flash:
		m.kick=maxf(0.,m.kick-dt*8.)
		if m.burst>0 and m.kick<=0.:
			m.burst-=1
			m.kick=1.
		m.flash.visible=m.kick>.55
		m.flash.rotation.z=m.burst*1.3
		m.body.position=m.at+Vector3(0,.012,-.06)*m.kick
		m.body.rotation.x=-.05*m.kick

# Gun, element and form of a formula. The secret ones follow the twenty pairs.
static func blend(id):
	if id<Secret.FIRST:return [BEARER[id%5],id/5,id%5]
	var r=Secret.LIST[id-Secret.FIRST]
	return [r[Secret.GUNS][0],r[Secret.EL],r[Secret.SHAPE]]

# What a special infected does before it hits: name and time of the windup.
static func kit(kind,beat):
	if kind>=20:
		if kind-20>=Horrors.OPENING.size():return ["",1.]
		var move={0:"cross",4:"roll",8:"lead"}.get(kind-20,Horrors.OPENING[kind-20]) if beat%2==0 else Horrors.OPENING[kind-20]
		return [move,Horrors.KIT[move][2]]
	var row=Breeds.KIT[kind] if kind<10 else (Beasts.WEB if kind==16 and beat%2 else Beasts.KIT[kind-10])
	return [row[0],row[3]]

func strike(m):
	m.beat+=1
	if not m.z:
		m.burst=1 if m.filter==14 and m.id in [4,10,11,15] else 3
		return
	var z=m.z
	if m.filter==2:
		if z.sockets.size()<2:return
		var deck=["slam"]
		if m.id<Alpha.DECK.size():deck=Alpha.DECK[m.id]
		elif m.id-Titan.FIRST<Titan.DECK.size():deck=Titan.DECK[m.id-Titan.FIRST][0]
		deck=deck.filter(func(k):return not k in Alpha.AURA)
		var a=z.get_meta("alpha_state")
		a.cast=deck[m.beat%deck.size()] if deck else "slam"
		a.duration=float(Titan.TIME.get(a.cast,Moves.TIME.get(a.cast,1.5)))
		a.time=a.duration
	elif z.breed>=0:
		var row=kit(z.breed,m.beat)
		if not row[0] or not z.has_meta("breed"):return
		var s=z.get_meta("breed")
		s.cast=row[0]
		s.aim=PI*.5
		s.duration=maxf(.3,float(row[1]))
		s.time=s.duration
	elif z.crippled or z.mutation>=21 or z.mutation==5:
		z.wind_total=.8
		z.windup=.8
	else:
		z.swipe=.35
		m.again=.46
	var key="howl" if m.filter==2 else g.feel.voice(z)
	if g.sound.samples.has(key):g.sound.warning(key,Vector2.ZERO,-17.,.8 if m.filter==2 else 1.)

func count(m,dt):
	var z=m.z
	if m.filter==2:
		var a=z.get_meta("alpha_state") if z.has_meta("alpha_state") else {}
		if a.get("cast",""):
			a.time-=dt
			if a.time<=0.:
				a.cast=""
				a.time=0.
				z.pivot.position.y=0.
				z.pivot.scale=Vector3.ONE
	elif z.breed>=0:
		var s=z.get_meta("breed") if z.has_meta("breed") else {}
		if s.get("cast",""):
			s.time-=dt
			if s.time<=0.:
				s.cast=""
				s.time=0.
	elif z.windup>0.:
		z.windup=maxf(0.,z.windup-dt)
		if z.windup==0.:
			if z.mutation in [5,22,25,28]:
				z.airborne=.6
				z.launch_time=.6
			else:z.pattern=1.
	else:
		z.airborne=maxf(0.,z.airborne-dt)
		if z.airborne==0.:z.launch_time=0.
		z.pattern=maxf(0.,z.pattern-dt*1.8)
		if m.again>0.:
			m.again-=dt
			if m.again<=0.:z.swipe=.35

func _input(e):
	if g.state!="database":return
	var k=maxf(.01,g.hud.zoom)
	if e is InputEventMouseButton:
		var over=area.has_point(e.position/k)
		if e.button_index==MOUSE_BUTTON_LEFT:held=e.pressed and over
		elif e.pressed and over and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:near=clampf(near+(-.09 if e.button_index==MOUSE_BUTTON_WHEEL_UP else .09),.5,1.4)
	elif e is InputEventMouseMotion:
		if held:turn(e.relative/k)
	elif e is InputEventScreenTouch:
		if e.pressed and finger<0 and area.has_point(e.position/k):
			finger=e.index
			held=true
		elif not e.pressed and e.index==finger:
			finger=-1
			held=false
	elif e is InputEventScreenDrag:
		if e.index==finger:turn(e.relative/k)

# ---- the page

static func total(game,f):
	match f:
		0:return mini(C.ENEMIES.size(),Threat.BODIES.size())
		2:return C.BOSSES.size()
		4:return C.MAPS.size()
		14:return game.GUNS.size()
		28:return Secret.FIRST+Secret.LIST.size()
		29:return game.bag.ITEMS.size()
	return FLEET.size()

# What is known comes first. The page opens on the newest find.
func sort():
	var f=desk.filter
	var now=[f,g.account.codex.size()]
	if now==stamp:return
	var fresh=not stamp or stamp[0]!=f
	stamp=now
	var all=range(total(g,f))
	var have=all if f==30 else (Codex.parts_seen(g) if f==29 else Codex.found(g,GROUP[f]))
	have=have.filter(func(i):return i in all)
	var newest=have[-1] if have and f!=30 else 0
	known={}
	for i in have:known[i]=true
	rows=all.filter(func(i):return known.has(i))+all.filter(func(i):return not known.has(i))
	var slot="show%d"%f
	if not rows.has(desk.pick.get(slot,-1)):desk.pick[slot]=newest
	if fresh:desk.page=rows.find(desk.pick[slot])/PER

func key_of(f,id):
	if f==14:
		var skin=desk.pick.get("skin%d"%id,present(g,id)) if known.has(id) else [-1,-1]
		return "14/%d/%d/%d/%d"%[id,skin[0],skin[1],int(known.has(id))]
	return "%d/%d/%d"%[f,id,int(known.has(id))]

func paint(h,c):
	sort()
	if last_focus<0:last_focus=g.focus
	var f=desk.filter
	var vi=int(g.language==1)
	for side in 2:
		var at=c+Vector2(-526+side*598,-236)
		Post.slab(h,at,70,54,["prevgroup","newgroup"][side])
		Post.chevron(h,at+Vector2(35,26),Post.PEN,side*2-1,1.2)
	h.fit(h.caps(TITLE[vi] if f==30 else Codex.title(GROUP[f])),c+Vector2(-193,-209),500,28,Post.PEN,.5,0)
	h.label("%d / %d"%[known.size(),rows.size()],c+Vector2(526,-209),28,Post.FADED,1,0)
	var pages=maxi(1,ceili(rows.size()/float(PER)))
	desk.page=wrapi(desk.page,0,pages)
	shelf=[]
	var slot="show%d"%f
	for i in mini(PER,rows.size()-desk.page*PER):
		var id=rows[desk.page*PER+i]
		# Keys and pad open a row by reaching it.
		if Post.focused(h) and g.focus!=last_focus:desk.pick[slot]=id
		line(h,c+Vector2(-526,-168+i*50),f,id,desk.pick[slot]==id)
	last_focus=g.focus
	if pages>1:Post.pager(h,c+Vector2(-340,248),desk.page,pages,230)
	var chosen=desk.pick[slot]
	want="" if f==4 else key_of(f,chosen)
	show(h,c,f,chosen)
	facts(h,c+Vector2(240,-168),f,chosen,286.)

func line(h,p,f,id,on):
	var own=known.has(id)
	var ink_=Post.slab(h,p,300,46,"look_%d"%id,false,on)
	var wide=42.
	var at=p+Vector2(4,3)
	if f==14:wide=96.
	elif f==28:wide=66.
	elif f==4:wide=72.
	h.rect(at,wide,40,"141311" if own else "4a4a42")
	match f:
		0,2,30:
			var key=key_of(f,id)
			shelf.append(key)
			if pics.has(key):
				pics[key].used=turns
				if pics[key].done:h.draw_texture_rect(pics[key].view.get_texture(),Rect2(at+Vector2(1,0),Vector2(40,40)),false)
		14:
			h.weapon_art(at+Vector2(48,20),id,.56)
			if not own:h.rect(at,wide,40,Color(.09,.08,.075,.72))
		28:
			var mix=blend(id)
			h.rect(at,5,40,Fit.TINT[mix[1]] if own or id<Secret.FIRST else "6b6553")
			if own:
				for i in 2:desk.bags.pic(h,at+Vector2(20+i*29,20),{"kind":"item","id":[mix[1],8+mix[2]][i],"rank":1},15.)
			else:h.label("?",at+Vector2(35,20),24,"a89c88",.5,0)
		29:
			if own:desk.bags.pic(h,at+Vector2(21,20),{"kind":"item","id":id,"rank":1},18.)
			else:h.label("?",at+Vector2(21,20),26,"a89c88",.5,0)
		4:
			Post.photo(h,at,Vector2(72,40),"scene",id)
			if not own:h.rect(at,wide,40,Color(.09,.08,.075,.72))
	h.fit(title(h,f,id,own),p+Vector2(wide+16,22),300-wide-28,21,ink_ if own else Post.DIM,0,0)

func title(h,f,id,own):
	var vi=int(g.language==1)
	match f:
		30:return FLEET[id][1+vi]
		4:return C.MAPS[id][0]
		14:return g.mix.name_of(g,id)
		28:
			if id>=Secret.FIRST:return Secret.NAMES[id-Secret.FIRST][vi] if own else "?????"
			return Combo.NAMES[id/5][id%5][vi] if own else "%s + %s"%[Combo.ELEMENTS[id/5][vi],Combo.FORMS[id%5][vi]]
	if not own:return "?????"
	if f==29:return g.bag.ITEMS[id][5+vi]
	return (C.BOSSES if f==2 else C.ENEMIES)[id][0]

func show(h,c,f,id):
	var own=known.has(id)
	var at=c+STAGE.position
	area=Rect2(at,STAGE.size)
	var inner=Rect2(at+Vector2(1.5,1.5),STAGE.size-Vector2(3,3))
	if f==4:
		Post.photo(h,at,STAGE.size,"scene",id)
		if not own:h.rect(inner.position,inner.size.x,inner.size.y,Color(.07,.065,.06,.7))
	else:
		h.rect(at,STAGE.size.x,STAGE.size.y,"565140")
		h.rect(inner.position,inner.size.x,inner.size.y,"1a1c1e")
		if shown and int(shown.get_slice("/",0))==f:
			var k=1. if g.reduced else clampf(h.get_viewport().get_oversampling()*h.zoom,1.,2.)
			var fine=Vector2i(STAGE.size*k)
			if stage.size!=fine:stage.size=fine
			if shot.get("key","")!=shown:stage.render_target_update_mode=SubViewport.UPDATE_ONCE
			h.draw_texture_rect(stage.get_texture(),inner,false)
			if fade<1.:h.rect(inner.position,inner.size.x,inner.size.y,Color(.1,.11,.118,1.-fade))
		h.draw_texture_rect(h.vignette,inner,false,Color(0,0,0,.42))
	if not own:h.fit(Post.w(h,"NOT MET YET","CHƯA GẶP") if f in [0,2] else Post.w(h,"NOT FOUND YET","CHƯA TÌM THẤY"),at+Vector2(215,374),390,26,Post.PEN,.5,3)

# ---- facts

func note(h,p,w,name,text,limit=3):
	h.fit(name,p+Vector2(0,8),w,17,Post.DIM,0,0)
	return 24.+Post.words(h,text,p+Vector2(0,33),w,20,Post.PEN,limit,0.,25.)*25.+12.

func facts(h,p,f,id,w):
	var own=known.has(id)
	var vi=g.language==1
	var y=Post.words(h,title(h,f,id,own),p+Vector2(0,18),w,30,Post.PEN if own else Post.FADED,2,0.,35.)*35.+8.
	var text=""
	match f:
		0,2:text=(C.BOSSES if f==2 else C.ENEMIES)[id][1] if own else ""
		4:text=C.MAPS[id][1] if own else ""
		14:text=g.Arms.INFO[id] if id<g.Arms.INFO.size() else ""
		28:
			var k=7+int(vi)
			text="%s. %s."%[g.bag.ITEMS[id/5][k],g.bag.ITEMS[8+id%5][k]] if id<Secret.FIRST else (Secret.NAMES[id-Secret.FIRST][2+int(vi)]+"." if own else "")
		29:text=g.bag.ITEMS[id][7+int(vi)]+"." if own else ""
		30:text=FLEET[id][3+int(vi)]
	if text:y+=Post.words(h,text,p+Vector2(0,y+10),w,20,Post.FADED,4 if f==4 else 3,0.,25.)*25.+16.
	match f:
		0:
			y+=note(h,p+Vector2(0,y),w,Post.w(h,"LIVES IN","SỐNG Ở"),homes(h,id),2 if own else 5)
			if own:
				y+=note(h,p+Vector2(0,y),w,Post.w(h,"HOW TO BEAT IT","CÁCH HẠ"),counter(id,vi),4)
				loot(h,p,y,w,organs(f,id))
		2:
			y+=note(h,p+Vector2(0,y),w,Post.w(h,"COMES WITH","ĐI CÙNG"),pack(h,id),2)
			if own:
				y+=note(h,p+Vector2(0,y),w,Post.w(h,"HOW TO BEAT IT","CÁCH HẠ"),duel(id,vi),4)
				loot(h,p,y,w,organs(f,id))
			else:note(h,p+Vector2(0,y),w,Post.w(h,"WHERE","Ở ĐÂU"),Post.w(h,"It waits in the last horde of a region.","Chờ ở đợt cuối của một khu vực."))
		14:
			if own:
				var skin=desk.pick.get("skin%d"%id,present(g,id))
				var none=Post.w(h,"NONE","KHÔNG")
				Post.field(h,p+Vector2(0,y),w,76,Post.w(h,"Element","Hệ"),Combo.ELEMENTS[skin[0]][int(vi)] if skin[0]>=0 else none,"dress_0")
				Post.field(h,p+Vector2(0,y+84),w,76,Post.w(h,"Form","Dạng đạn"),Combo.FORMS[skin[1]][int(vi)] if skin[1]>=0 else none,"dress_1")
				if skin[0]>=0 and skin[1]>=0:note(h,p+Vector2(0,y+178),w,Post.w(h,"TOGETHER","KẾT HỢP"),Combo.NAMES[skin[0]][skin[1]][int(vi)] if "mix.%d"%(skin[0]*5+skin[1]) in g.account.codex else "?????")
			else:note(h,p+Vector2(0,y),w,Post.w(h,"WHERE","Ở ĐÂU"),Codex.hint(g,"weapon"))
		28:
			if id>=Secret.FIRST and not own:
				note(h,p+Vector2(0,y),w,Post.w(h,"A SECRET GUN","KHẨU SÚNG BÍ MẬT"),Post.w(h,"This gun changes with the right element and form.","Khẩu này biến đổi khi gắn đúng hệ và đúng dạng."),4)
				return
			var mix=blend(id)
			if id>=Secret.FIRST:y+=note(h,p+Vector2(0,y),w,Post.w(h,"GUN","SÚNG"),", ".join(Secret.LIST[id-Secret.FIRST][Secret.GUNS].map(func(k):return g.mix.name_of(g,k))),3)
			for i in 2:y+=note(h,p+Vector2(0,y),w,[Post.w(h,"ELEMENT PART","MÓN TẠO HỆ"),Post.w(h,"FORM PART","MÓN TẠO DẠNG")][i],makers(["core","form"][i],[mix[1],mix[2]][i],5+int(vi)),3)
		29:
			var item=g.bag.ITEMS[id]
			for s in g.bag.SLOTS:
				if s[0]==item[0]:y+=note(h,p+Vector2(0,y),w,Post.w(h,"FITS","GẮN VÀO"),s[1+int(vi)],1)
			if own:
				y+=note(h,p+Vector2(0,y),w,Post.w(h,"RARITY","ĐỘ HIẾM"),g.bag.RARE_NAME[item[2]][int(vi)],1)
				note(h,p+Vector2(0,y),w,Post.w(h,"KIND","LOẠI"),Post.w(h,"Living part, cut from the infected","Bộ phận sống, lấy từ zombie") if item[3] else Post.w(h,"Machined part","Món cơ khí"))
			else:note(h,p+Vector2(0,y),w,Post.w(h,"WHERE","Ở ĐÂU"),Post.w(h,"Search houses and special infected.","Lục nhà cửa và hạ zombie đặc biệt."))
		4:
			if own:y+=note(h,p+Vector2(0,y),w,Post.w(h,"LIVES HERE","SỐNG Ở ĐÂY"),locals(h,id),5)
			else:y+=note(h,p+Vector2(0,y),w,Post.w(h,"HOW TO GET THERE","CÁCH TỚI"),Codex.hint(g,"map"),4)
			if g.bag.NATIVE.has(id):note(h,p+Vector2(0,y),w,Post.w(h,"MOST PARTS HERE","MÓN HAY GẶP"),Combo.ELEMENTS[g.bag.NATIVE[id]][int(vi)],1)
		30:
			var kind=FLEET[id][0]
			if Driving.RIDES.has(kind):
				var r=Driving.RIDES[kind]
				for row in [["SPEED","TỐC ĐỘ",r.speed/14.2],["RAMMING","SỨC HÚC",r.ram/24.],["TOUGHNESS","ĐỘ BỀN",r.hold/270.]]:
					h.fit(Post.w(h,row[0],row[1]),p+Vector2(0,y+8),w,18,Post.FADED,0,0)
					Post.gauge(h,p+Vector2(0,y+24),w,row[2],"f0bb3c",9.)
					y+=52.
				note(h,p+Vector2(0,y+6),w,Post.w(h,"YOURS TO DRIVE","TỰ LÁI ĐƯỢC"),Post.w(h,"One waits in many regions.","Nhiều khu vực có sẵn một chiếc."))

func loot(h,p,y,w,list):
	list=list.slice(0,3)
	if not list:return
	# One line each, so a long name in large text has the whole width. A page
	# already full of advice shows the pictures alone.
	var high=24.+32.*list.size()
	var named=y<STAGE.size.y-high+34.
	y=maxf(y,STAGE.size.y-(high if named else 72.))
	h.fit(Post.w(h,"MAY DROP","CÓ THỂ RƠI RA"),p+Vector2(0,y+8),w,17,Post.DIM,0,0)
	for i in list.size():
		var at=p+(Vector2(0,y+22+32*i) if named else Vector2(i*56,y+22))
		h.rect(at,w if named else 50.,29 if named else 48,"141311")
		h.part(at+(Vector2(20,14.5) if named else Vector2(25,24)),list[i],25. if named else 38.)
		if named:h.fit(g.PARTS[list[i]],at+Vector2(44,14),w-52,18,Post.PEN,0,0)

func organs(f,id):
	if f==2:return Tactics.ORGANS[id] if id<Tactics.ORGANS.size() else []
	var list=Lineage.FAMILIES[Lineage.LINEAGE[id]] if id<Lineage.LINEAGE.size() else []
	var k=Specimens.core(id)
	return list if k<0 else [Tactics.CORES[k]]+list.filter(func(i):return i!=Tactics.CORES[k])

static func natives(place):
	var out=[]
	for list in [Breeds.NATIVE,Beasts.NATIVE,Horrors.NATIVE]:
		if place<list.size():
			for r in list[place]:out.append(r[0])
	return out

func homes(h,id):
	var out=[]
	for i in Tactics.LOCALS.size():
		if id in Tactics.LOCALS[i][0] or id in Tactics.LOCALS[i][1] or id in natives(i):out.append(i)
	if out.size()>4:return Post.w(h,"Everywhere","Khắp nơi")
	if not out:return Post.w(h,"No fixed place. Comes with big hordes.","Không ở yên một chỗ. Đi cùng những đợt lớn.")
	return ", ".join(out.map(func(i):return PLACE[i][int(g.language==1)] if i<PLACE.size() else said(h,C.MAPS[mini(23+i,C.MAPS.size()-1)][0])))

func said(h,text):return h.Locale.vi(text) if g.language==1 else text

# Only those already met have a name here.
func locals(h,map):
	var place=Tactics.HABITAT[map] if map<Tactics.HABITAT.size() else 0
	var met=g.account.codex
	var list=natives(place)+Tactics.LOCALS[place][1]+Tactics.LOCALS[place][0]
	var names=[]
	for id in list:
		if "enemy.%d"%id in met and id<C.ENEMIES.size():
			var name_=said(h,C.ENEMIES[id][0])
			if not name_ in names and names.size()<4:names.append(name_)
	return ", ".join(names) if names else Post.w(h,"Nobody you know yet.","Chưa gặp con nào ở đây.")

func pack(h,id):
	if id>=Tactics.PARTNERS.size():return Post.w(h,"Its own kind","Đồng loại của nó")
	return ", ".join(Tactics.PARTNERS[id].slice(0,2).map(func(k):return said(h,C.HORDES[k][0])))

static func counter(id,vi):
	if Specimens.core(id)>=0:return "Bắn từ sau hoặc chí mạng để phá lõi. Giữ lõi nguyên để dễ lấy bộ phận." if vi else "Rear hits or criticals break the core. Leave it whole for a better organ."
	if id<80:return (Specimens.COUNTER_VI if vi else Specimens.COUNTER)[id/10]
	return Breeds.tip(id,vi)

static func duel(id,vi):
	if id>=40 and id-40<Specimens.DUEL.size():return (Specimens.DUEL_VI if vi else Specimens.DUEL)[id-40]
	if id==1:return "Đánh vòng sang sườn để vượt khiên và tăng 30% sát thương." if vi else "Flank the shield for 30% extra damage."
	return "Bắn hai bên sườn. Tăng 25% sát thương khi Alpha sơ hở." if vi else "Hit both flank organs. Deal 25% extra damage during recovery."

func makers(slot,value,column):
	var out=[]
	for item in g.bag.ITEMS:
		if item[0]==slot and item[1]==[value]:out.append(item[column])
	return ", ".join(out)

# How a gun looks now: what the saved run has fitted, or what it is born with.
static func present(game,id):
	var skin=[int(Combo.INNATE.get(id,-1)),-1]
	var bag=game.expedition_saved.get("protocol",{}).get("s",{}).get("bag",{})
	if not bag or not bag.get("guns",[]).any(func(r):return int(r.id)==id):return skin
	var worn=bag.get("fit",{})
	for i in 2:
		var row=worn.get(["core","form"][i])
		if row:skin[i]=int(game.bag.ITEMS[int(row[0])][1][0])
	return skin
