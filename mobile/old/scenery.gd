extends Node3D
const Geo=preload("res://old/geometry.gd")
const RUBBER="262129"
const STEEL="71685e"
var terrain=preload("res://old/terrain.gd").new()
var walls=[]
var stock=Geo.new()
var wreckage=preload("res://old/wreckage.gd").new()
var timber=preload("res://old/timber.gd").new()
var setpiece=preload("res://old/setpiece.gd").new()
func _notification(what):
	if what==NOTIFICATION_PREDELETE and setpiece:setpiece.close()
var rng=RandomNumberGenerator.new()
var barrels=[]
var night=false
var station=false
var layout_seed=0
var region=-1
var layout_version=2
var detour=preload("res://old/detour.gd").new()
var sector
var annex
var blades=["c0b969","928b3b","e0c784","67692c"]
var half_length=0.
var area             # a map with its own plan, see area.gd
var squares={}       # what area_build.gd drew, by square and material, until bundle.gd is done
var blackout=false
var ground_material: ShaderMaterial
var sun: DirectionalLight3D
var ambient: Environment
var vapor: ShaderMaterial
var fog
var fixtures=[]
var weather

func lighting(outage=false):
	if weather:weather.light(self,outage)
	else:preload("res://old/weather.gd").plain(self,outage)

# Workers draw the meshes while this lays the map out. See geometry.gd.
func generate(index,zone=-1):
	Geo.exact=layout_version<6
	Geo.lazy=Geo.threads
	Geo.whole=Geo.threads
	if area:Geo.sources={}
	lay_out(index,zone)
	if area:
		Geo.lap("last things")
		preload("res://old/bundle.gd").gather(self,squares,preload("res://old/area_build.gd").CHUNK)
		squares={}
		Geo.sources=null
		Geo.lap("bundles")
	Geo.lazy=false
	Geo.whole=false
	Geo.settle()
	Geo.exact=false
	Geo.lap("last meshes")

func lay_out(index,zone):
	rng.seed=1972+index+layout_seed
	night=index in [4,5,7]
	station=index in [1,3,4,7]
	if zone>=0:
		night=blackout or zone in [4,6,7,8,9,10]
		if weather:night=weather.dark>.45
		station=zone in [1,2,4,6,8,10,11]
	var ground=MeshInstance3D.new()
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://old/ground.gdshader")
	if Geo.Paint.enabled:mat.set_shader_parameter("soil_sheet",preload("res://old/art/wilds.jpg"))
	mat.set_shader_parameter("painted",Geo.Paint.enabled)
	mat.set_shader_parameter("soft",preload("res://old/flesh.gd").on)
	var noise=Image.create(256,256,false,Image.FORMAT_L8)
	var values=PackedByteArray()
	values.resize(65536)
	for i in values.size(): values[i]=rng.randi()%256
	noise.set_data(256,256,false,Image.FORMAT_L8,values)
	noise.generate_mipmaps()
	mat.set_shader_parameter("grain", ImageTexture.create_from_image(noise))
	mat.set_shader_parameter("station",station)
	mat.set_shader_parameter("runway",zone==11)
	mat.set_shader_parameter("fort",zone==4)
	ground_material=mat
	Geo.lap("noise")
	if area:area.start(self)
	Geo.lap("area: plan and ground sheets")
	if layout_version>=3 and not area:mat.set_shader_parameter("service_end",half_length-4.)
	if region>=0 and layout_version>=6:
		sector=preload("res://old/sector.gd").new()
		sector.prepare(self,mat)
		annex=preload("res://old/annex.gd").new()
		annex.start(self)
	if layout_version>=4:detour.plan(self,mat)
	if area:
		terrain.spread(ground,mat,area)
		area.paint()
	else:terrain.bind(ground,mat,region>=0,layout_version>=4)
	wreckage.terrain=terrain
	Geo.lap("terrain")
	ground.material_override=mat
	add_child(ground)
	sun=DirectionalLight3D.new()
	add_child(sun)
	sun.look_at(Vector3(.73,-.87,-.83))
	sun.shadow_enabled=true
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=55
	sun.shadow_bias=.045
	if preload("res://old/flesh.gd").on:
		# Thin legs keep their shadow, and it starts at the feet.
		sun.shadow_bias=.02
		sun.shadow_normal_bias=.35
	var env=WorldEnvironment.new()
	ambient=Environment.new()
	ambient.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment=ambient
	add_child(env)
	lighting()
	var mist=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(185,185)
	mist.mesh=preload("res://old/air.gd").sheets(3)
	fog=mist
	if area:mist.scale=Vector3(1.7*area.limit/180.,1.,1.7*area.limit/180.)
	mist.position.y=1.14
	mist.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	vapor=ShaderMaterial.new()
	vapor.shader=preload("res://old/low_mist.gdshader")
	vapor.set_shader_parameter("grain",mat.get_shader_parameter("grain"))
	vapor.set_shader_parameter("night",float(night))
	vapor.set_shader_parameter("flat_out",float(area!=null))
	if area:
		for key in ["relief","pace","turn"]:vapor.set_shader_parameter(key,mat.get_shader_parameter(key))
	mist.material_override=vapor
	add_child(mist)
	if not area and (zone>=0 or station or zone==-2):
		var road=preload("res://old/district.gd")
		for side in [-1,1]:
			for j in range(-int(half_length),int(half_length)+1) if region>=0 else range(-17,18):
				var kerb=road.street(j,side*5.13)
				stock.at(Vector3(kerb.x,0,kerb.y),-road.FORWARD.angle())
				stock.box(Vector3(0,.044,0),Vector3(.966,.115,.194),"b1a083" if j%4 else "81735f")
				if j%4==1:stock.box(Vector3(0,.112,0),Vector3(.42,.027,.168),"dfb84e")
	Geo.lap("light and mist")
	if zone>=0:
		preload("res://old/district.gd").build(self,zone)
		Geo.lap("core houses and landmark")
	elif zone==-2:
		var site=preload("res://old/district.gd").new()
		set_meta("district",site)
		site.structure(self,site.street(3.42,-site.SETBACK),0,"RANGE","994932",-site.FORWARD.angle())
		car(Vector2(-7,1),.83,"b24c33",true)
		fence(Vector2(-6,-9),-.69)
		drum(Vector2(-8,-3.7))
		drum(Vector2(-9,-4.7))
	elif station:
		var street=preload("res://old/district.gd")
		for s in [-1,1]:
			pumps(street.street(s*6.24,s*(2.05 if index!=1 else -2.57)))
			car(street.street(s*11.73,-s*2.21),.86,"873d34",true)
			bags(street.street(s*8.05,-s*6.52),-.707)
			drum(street.street(s*2.93,s*.81))
			drum(street.street(s*11.67,s*5.94))
		for j in 4:tires(street.street(7+j*.98,5.39))
		shop()
	else:
		if not night:car(Vector2(-8,-1.2 if index==0 else -3.6),.48,"c0543e")
		car(Vector2(-5.05,3.65),1.22,"bd4c31",true)
		car(Vector2(7.9,-5.8 if index!=2 else -8.7),-.46,"b14a35")
		car(Vector2(11.7,6.0),.65,"5c8676")
		bags(Vector2(3,4.45 if index!=2 else 1.6),-.7)
		bags(Vector2(7.8,.44 if index!=2 else -2.39),-.7)
		if not night:fence(Vector2(-4.8,-7),-.75)
		fence(Vector2(-11,6),1.1)
		if not night:lamp(Vector2(-7.7,-8))
		lamp(Vector2(8.3,12))
		for p in [Vector2(9,2.5),Vector2(-10,-6),Vector2(5.6,10)]: drum(p)
		if night: truck()
		else: car(Vector2(-1,-12),.68,"e2cba4",true)
	for i in (1120 if not area else 0):
		var p=Vector2(rng.randf_range(-30,30),rng.randf_range(-30,30))
		if zone in [4,11] and p.length()<27. and (not sector or sector.plan.get("fort",false) or zone==11):continue
		if (zone>=0 or zone==-2 or station) and (p.length()<18 or region>=0) and absf(p.dot(Vector2(-.65,.76)))>7.2:continue
		var verge=absf(p.dot(Vector2(-.65,.76)))
		if station and verge<5.65 and absf(p.dot(Vector2(.76,.65)))<16.4: continue
		if verge>5.4:
			stock.at(Vector3(p.x,0,p.y),rng.randf()*TAU)
			grass(stock,rng.randf_range(.35,1.25))
		elif i%6==0:
			stock.at(Vector3(p.x,0,p.y),rng.randf()*TAU)
			stock.solid(Vector3.ZERO,Vector3(.12,.09,.22),["544748","b19a73","84776a"][i%5%3],.67)
	for i in (0 if zone in [4,11] or region>=0 else 40):
		if zone>=0 and (i%10==0 or zone==0 and i in [22,23,24,25,26]):continue
		var a=TAU*i/40
		var p=Vector2.from_angle(a)*((21. if zone>=0 else 18.4)+rng.randf_range(0,1))
		if absf(p.dot(Vector2(-.65,.76)))<6.55:continue
		if i%3==0: fence(p,-a)
		else: bags(p,-a)
	if zone>=0:preload("res://old/outposts.gd").add_lot(self,zone)
	if zone==11:preload("res://old/airbase.gd").park(self)
	if zone in [4,11]:
		for side in [-1,1]:
			if side==detour.side or area or sector and not sector.plan.get("perimeter",false):continue
			for i in 13:
				var edge=Vector2(i*3.9-23.4,side*24.4).rotated(Vector2(.76,.65).angle())
				stock.at(Vector3(edge.x,0,edge.y),-Vector2(.76,.65).angle())
				for k in 2:stock.box(Vector3(0,.38+1.11*k,0),Vector3(3.91,.089,.081),"524f4b")
				stock.box(Vector3(-1.95,1.,0),Vector3(.12,2.05,.134),"5f5b4e")
				for k in 14:stock.box(Vector3(k*.28-1.78,.91,0),Vector3(.045,1.43,.044),"686559")
	Geo.lap("lot and extras")
	if region>=0:preload("res://old/region.gd").populate(self)
	if area:
		Geo.lap("mesh upload")
		area.paint()
		if annex:annex.build(self)
		Geo.lap("annex")
		preload("res://old/garage.gd").scatter(self)
		stock.build(self,Geo.Paint.OUTDOOR)
		Geo.lap("garage")
		stock=null
		return
	if annex:annex.build(self)
	if region>=0 and layout_version>=6:preload("res://old/garage.gd").scatter(self)
	stock.build(self,Geo.Paint.OUTDOOR)
	stock=null

func place(p,yaw,w,d):
	stock.at(Vector3(p.x,0,p.y),yaw)
	walls.append([p,yaw,Vector2(w,d)*.5])

func grass(g,k):
	g.leaf(true)
	for j in 4:
		var dir=Vector2.from_angle(j*2.4)*k
		g.solid(Vector3(dir.x*.06,.19*k,dir.y*.06),Vector3(.12,.4*k,.06),blades[j],0,Vector3.ZERO,4,Vector3(dir.x*.18,rng.randf_range(-.13,.23)*k,dir.y*.2))
	g.leaf(false)

func car(p,yaw,paint,wagon=false,medical=false,mobile_body=false):
	if region>=0 and layout_version>=6 and not mobile_body:return preload("res://old/garage.gd").car(self,p,yaw,paint,wagon)
	var previous=stock
	var first=walls.size()
	if region>=0 or p.length()<17:stock=Geo.new()
	if mobile_body:stock.at()
	else:place(p,yaw,2.28,5.05)
	var g=stock
	paint=Color(paint).lerp(Color("986b52"),.249)
	var rust="79412e"
	var glass="25272a"
	g.solid(Vector3(0,.54,0),Vector3(2.33,.57,5.13),paint,1.02)
	g.solid(Vector3(0,.89,0),Vector3(2.39,.27,5.15),paint,.92)
	g.solid(Vector3(0,1.047,1.89),Vector3(2.07,.07,1.23),paint,.91)
	var center=-.58 if wagon else -.24
	var depth=3.56 if wagon else 2.82
	g.solid(Vector3(0,1.06,center),Vector3(2.18,.08,depth),glass,.95)
	for side in [-1,1]:
		for row in [-1,1]:
			g.solid(Vector3(.51*side,1.27,center+row*.52-.16),Vector3(.61,.51,.22),"564537",.89,Vector3(-.23,0,0))
			g.solid(Vector3(.51*side,1.54,center+row*.52-.23),Vector3(.373,.18,.215),"766052")
		for j in 7:
			var z=center+(j/6.0-.5)*depth*.87
			g.solid(Vector3(1.012*side,1.085,z),Vector3(.061,rng.randf_range(.08,.46),.224),"7a8e86",.03,Vector3(.21,0,side*.338))
		g.box(Vector3(0,1.119,center+depth*.419),Vector3(1.91,.162,.325),"43352e")
		g.box(Vector3(side*.64,1.594,center+depth*.403),Vector3(.316,.211,.05),"394143",Vector3(-.59,0,.124))
		g.rod(Vector3(.97*side,.42,-1.3),Vector3(.97*side,.39,1.33),.105,rust)
	g.rod(Vector3(.45,1.11,center+.91),Vector3(.45,1.323,center+.8),.078,STEEL)
	g.rod(Vector3(.45,1.31,center+.81),Vector3(.45,1.352,center+.78),.167,"262022",1,10)
	g.solid(Vector3(0,1.74,center),Vector3(1.87,.16,depth*.83),paint,.91)
	for s in [-1,1]:
		for side in [-1,1]:
			var x=s*1.16
			var z=side*1.63
			g.rod(Vector3(.9*s,.4,z),Vector3(x*1.06,.4,z),.462,RUBBER,1,12)
			g.rod(Vector3(1.22*s,.4,z),Vector3(x*1.08,.4,z),.277,STEEL,1,10)
			g.rod(Vector3(x*1.08,.4,z),Vector3(x*1.09,.4,z),.135,"3e342d")
			g.rod(Vector3(s*.99,1.01,center+side*depth*.5),Vector3(.8*s,1.76,center+side*depth*.38),.075,"b28965")
			g.box(Vector3(x*.94,.78,side*2.15),Vector3(.09,.15,.34),rust,Vector3(0,.05,.23))
			g.box(Vector3(.799*s,.82,side*2.535),Vector3(.405,.2,.065),"d1ae77" if side>0 else "842620")
			g.box(Vector3(.8*s,.83,side*2.57),Vector3(.035,.19,.02),rust)
			g.box(Vector3(s*1.174,.74,center+side*.66),Vector3(.055,.049,.225),STEEL)
		g.rod(Vector3(s*1.1,.94,center),Vector3(s*.9,1.73,center),.096,rust)
		g.box(Vector3(1.19*s,.685,center),Vector3(.018,.63,.036),rust)
		g.box(Vector3(1.23*s,1.12,1.03),Vector3(.22,.13,.19),STEEL)
		g.solid(Vector3(0,.415,2.55*s),Vector3(2.29,.176,.174),STEEL,1,Vector3(.04,.015,.022))
	g.box(Vector3(0,.788,2.59),Vector3(1.02,.28,.055),"342924")
	for j in 3:g.box(Vector3(0,.696+j*.084,2.625),Vector3(.99,.019,.023),STEEL)
	for i in 13:
		var pos=Vector3(rng.randf_range(-.8,.8),1.822,center+rng.randf_range(-.9,.9))
		g.solid(pos,Vector3(.064,.008,rng.randf_range(.08,.35)),"ab5639",1,Vector3(0,.104,0),5)
	for i in 8:
		var x=rng.randf_range(-1.02,1.02)
		var z=rng.randf_range(1.2,2.4)
		g.solid(Vector3(x,1.091,z),Vector3(.14,.009,.23),rust,1,Vector3(0,x,0),5)
	for s in [-1,1]:
		for z in [-1.63,1.63]:
			for j in 8:
				var a=j*PI/8
				var edge=Vector3(1.194*s,.407+sin(a)*.486,z+cos(a)*.497)
				g.rod(edge,Vector3(s*1.194,.407+sin(a+.402)*.486,z+cos(a+.402)*.497),.048,paint.darkened(.28),1,5)
				var rim=Vector3(1.26*s,.4+sin(2*a)*.206,z+cos(2*a)*.206)
				g.rod(rim,rim+Vector3(.017*s,0,0),.039,RUBBER,.93,5)
		g.rod(Vector3(s*.769,1.807,center-depth*.339),Vector3(s*.769,1.807,center+depth*.338),.027,paint.lightened(.145))
		g.box(Vector3(s*1.174,.566,0),Vector3(.049,.052,2.11),paint.darkened(.42))
		g.box(Vector3(s*.868,1.081,1.819),Vector3(.032,.016,1.14),paint.darkened(.454))
		for j in 8:g.box(Vector3(s*(.091+j*.067),1.087,1.396),Vector3(.037,.026,.135),paint.darkened(.29))
		for j in 12:
			var a=cos(j*2.4)
			g.solid(Vector3(s*1.194,.461+.136*a,.928*sin(j*1.32)),Vector3(.02,.142+.092*cos(j),.071+.052*sin(j)),rust,.04,Vector3(a,0,.18),5)
	g.box(Vector3(0,.437,2.655),Vector3(.59,.215,.037),"b6a379",Vector3(.061,.043,-.146))
	for j in 6:g.box(Vector3(j*.068-.163,.44-.01*j,2.682),Vector3(.031,.091,.027),"40352d")
	if medical:
		g.box(Vector3(0,1.85,-.5),Vector3(1.14,.035,.32),"bb3428")
		g.box(Vector3(0,1.86,-.5),Vector3(.32,.035,1.26),"bb3428")
	if mobile_body:
		for side in [-1,1]:
			g.box(Vector3(side*.87,1.242,-1.68),Vector3(.27,.47,.22),"4b4437")
			g.box(Vector3(side*.852,.846,2.59),Vector3(.417,.195,.062),"fff2b1")
			g.rod(Vector3(side*.76,1.82,-1.74),Vector3(side*.76,1.82,.46),.052,STEEL)
			for j in 4:g.box(Vector3(side*.67,1.89,-1.51+.51*j),Vector3(.207,.077,.086),"8e784f")
		if not medical:
			g.solid(Vector3(.13,2.,-1.06),Vector3(1.23,.42,1.08),"5a553b",.89)
			for z in [-1.38,-.78]:g.box(Vector3(.13,2.21,z),Vector3(1.17,.046,.086),"332c22")
		else:
			g.box(Vector3(0,1.927,.512),Vector3(1.36,.191,.21),"a62721")
			g.box(Vector3(0,1.93,.512),Vector3(.587,.193,.217),"d5c6a2")
		stock=previous
		return g
	var old=g.frame
	for q in [Vector3(.64,1.05,1.14),Vector3(-1.26,0,1.72),Vector3(.5,1,-1.77),Vector3(1.14,0,-1.87)]:
		g.frame=old*Transform3D(Basis.IDENTITY,q)
		grass(g,1.28)
	if stock!=previous:
		wreckage.register(self,first,[stock.build(self)],"car",119,paint,walls[first][0])
		previous.frame=stock.frame
		stock=previous

# Same prop, another story. The place picks it, not the run's dice, so older
# layouts keep the plain prop and every saved map looks the same after a load.
func tale(p,n):return posmod(floori(p.x*1.7+p.y*2.3),n) if region>=0 and layout_version>=6 else -1

func bags(p,yaw):
	var previous=stock
	var first=walls.size()
	if region>=0 or p.length()<17:stock=Geo.new()
	place(p,yaw,5.1,.72)
	for j in 4:
		for i in 3:
			var x=1.65*(i-1)+rng.randf_range(-.14,.14)
			stock.solid(Vector3(x,.145+j*.27,rng.randf()*.12),Vector3(1.66,.322,.71),["b9824f","c68e55","e1aa70","eab77e"][j],.9,Vector3(.02,rng.randf()*.07,rng.randf_range(-.06,.06)))
	for x in [-2.2,-.55,1.5]:stock.box(Vector3(x,.62,.43),Vector3(.09,1.32,.102),"825332",Vector3(.09,0,.1))
	match tale(p,4):
		0:
			# A grave for someone who held this line.
			stock.rod(Vector3(.3,.9,.05),Vector3(.34,2.02,.05),.045,"33302c",1.,6)
			stock.solid(Vector3(.34,2.06,.05),Vector3(.44,.28,.48),"5c6440",.6,Vector3(.1,0,.12),9)
			for s in [-1,1]:stock.solid(Vector3(.3+.16*s,.1,.62),Vector3(.18,.2,.36),"3b2c22",.8)
		1:
			# Burst bags, sand all over the road side.
			stock.solid(Vector3(1.35,.07,.72),Vector3(1.7,.16,1.1),"c9a870",.6,Vector3.ZERO,8)
			for j in 2:stock.solid(Vector3(.8+.9*j,.16,1.05-.2*j),Vector3(1.1,.26,.6),"b9824f",.9,Vector3(0,.7-1.2*j,.05))
		2:
			stock.box(Vector3(-1.1,1.24,.02),Vector3(.7,.3,.36),"4b5239",Vector3(0,.2,0))
			stock.box(Vector3(-1.1,1.42,-.14),Vector3(.72,.05,.34),"5a6244",Vector3(-.9,.2,0))
			for j in 9:stock.rod(Vector3(-1.9+.21*j,.04,.66+.16*sin(j*2.4)),Vector3(-1.78+.21*j,.045,.72+.16*sin(j*2.4)),.035,"d0a040",1.,5)
	if stock!=previous:
		wreckage.register(self,first,[stock.build(self)],"bags",130,"c29561",walls[first][0])
		previous.frame=stock.frame
		stock=previous

func fence(p,yaw):
	var previous=stock
	var first=walls.size()
	if region>=0 or p.length()<17:stock=Geo.new()
	place(p,yaw,3.4,.32)
	for x in [-1.47,1.47]:
		stock.box(Vector3(x,.69,0),Vector3(.12,1.42,.13),STEEL)
		stock.box(Vector3(x,.08,0),Vector3(.21,.15,.86),STEEL)
	for y in [.55,1.11]:
		stock.box(Vector3(0,y,.06),Vector3(3.44,.36,.084),"ece1c6")
		for i in 7:
			stock.box(Vector3(-1.47+i*.49,y,.11),Vector3(.22,.403,.025),"c94c33",Vector3(0,0,-.5))
	match tale(p,4):
		0:
			# Faces of the missing.
			for j in 4:
				stock.box(Vector3(-1.05+.62*j,.98+.1*(j%2),.15),Vector3(.36,.46,.02),"efe8d2",Vector3(0,0,.12*sin(j*2.3)))
				stock.box(Vector3(-1.05+.62*j,1.03+.1*(j%2),.165),Vector3(.2,.22,.02),"5a5048",Vector3(0,0,.12*sin(j*2.3)))
			for j in 3:stock.solid(Vector3(-.7+.6*j,.08,.42),Vector3(.12,.16,.12),"f1e2b0",.8,Vector3.ZERO,6)
		1:
			# Someone climbed over and left the coat behind.
			stock.solid(Vector3(.4,1.18,.02),Vector3(.8,.56,.3),"3f5a78",.8,Vector3(0,0,.1),6)
			for s in [-1,1]:stock.solid(Vector3(.4+.36*s,.86,.16),Vector3(.2,.62,.16),"37506c",.8,Vector3(0,0,.2*s),6)
			stock.solid(Vector3(.5,.62,.14),Vector3(.34,.5,.03),"7a2a24",.5,Vector3.ZERO,6)
		2:
			stock.box(Vector3(.5,.09,.95),Vector3(2.2,.08,.36),"ece1c6",Vector3(0,.4,.03))
			for j in 4:stock.box(Vector3(-.2+.48*j,.12,1.22-.2*j),Vector3(.2,.05,.4),"c94c33",Vector3(0,.9,.03))
	if stock!=previous:
		wreckage.register(self,first,[stock.build(self)],"fence",53,"c8462b",walls[first][0])
		previous.frame=stock.frame
		stock=previous

func lamp(p):
	var previous=stock
	var first=walls.size()
	if region>=0 or p.length()<17:stock=Geo.new()
	place(p,0,.25,.25)
	stock.rod(Vector3.ZERO,Vector3(0,4.6,0),.116,STEEL,.7)
	stock.rod(Vector3(0,4.58,0),Vector3(1.3,4.78,0),.082,STEEL)
	stock.solid(Vector3(1.24,4.67,0),Vector3(.74,.17,.36),"665d55",.78)
	stock.box(Vector3(1.24,4.56,0),Vector3(.62,.07,.28),"f9e0ab")
	match tale(p,5):
		0:
			# Flowers and candles where somebody was found.
			for j in 5:
				var a=j*1.26
				stock.solid(Vector3(.36*cos(a),.11,.36*sin(a)),Vector3(.12,.2,.12),"f1e2b0",.85,Vector3.ZERO,6)
			for j in 4:stock.solid(Vector3(.24*cos(j*1.6),.34,.24*sin(j*1.6)),Vector3(.26,.24,.26),["d8c04a","c85a6a","e6dcd0","8f5aa0"][j],.7,Vector3(.3,j,0),6)
			stock.box(Vector3(0,1.5,.14),Vector3(.44,.56,.03),"efe8d2")
		1:
			for j in 5:stock.box(Vector3(.15*sin(j*1.3),1.1+.24*j,.15*cos(j*1.3)),Vector3(.34,.3,.03),"efe8d2" if j%2 else "d9b04a",Vector3(0,j*1.3,.1))
		2:
			# A suitcase nobody came back for.
			stock.box(Vector3(.55,.28,.3),Vector3(.72,.5,.26),"7a4a30",Vector3(-.12,.5,0))
			for x in [.38,.72]:stock.box(Vector3(x,.28,.31+.1*float(x<.5)),Vector3(.07,.53,.28),"c9a24a",Vector3(-.12,.5,0))
			stock.solid(Vector3(-.4,.1,.4),Vector3(.5,.14,.4),"3f6a72",.6,Vector3(0,.7,0),6)
	if stock!=previous:
		wreckage.register(self,first,[stock.build(self)],"pole",75,STEEL,walls[first][0])
		previous.frame=stock.frame
		stock=previous

func drum(p):
	var g=Geo.new()
	g.solid(Vector3(0,.57,0),Vector3(.86,1.14,.86),"ab392b",1,Vector3.ZERO,14)
	g.solid(Vector3(0,.55,0),Vector3(.87,.41,.87),"f2d49e",1,Vector3.ZERO,14)
	for y in [.05,.322,.78,1.12]:
		g.solid(Vector3(0,y,0),Vector3(.906,.047,.906),"683e32",1,Vector3.ZERO,14)
	g.box(Vector3(0,.55,.438),Vector3(.19,.19,.021),"9c3022",Vector3(0,0,.785))
	var model=g.build(self,Geo.Paint.VEHICLE)
	model.position=Vector3(p.x,0,p.y)
	barrels.append([p,model])

func pumps(p):
	var previous=stock
	var first=walls.size()
	if region>=0 or p.length()<17:stock=Geo.new()
	place(p,-.73,5.14,1.32)
	var g=stock
	g.solid(Vector3(0,.127,0),Vector3(5.47,.25,1.49),"968575")
	for x in [-1.36,1.36]:
		g.solid(Vector3(x,.35,0),Vector3(1.18,.28,.82),"343432")
		g.solid(Vector3(x,.95,0),Vector3(.93,1.15,.58),"658568")
		g.box(Vector3(x,1.68,0),Vector3(1.18,.772,.62),"dfceaa")
		g.box(Vector3(x,2.09,0),Vector3(1.24,.09,.663),"5b5145")
		for s in [-1,1]:
			g.box(Vector3(x,1.78,.318*s),Vector3(.91,.19,.02),"383738")
			g.box(Vector3(x,1.78,.336*s),Vector3(.482,.119,.02),"eee0b8")
			g.box(Vector3(x-.31,1.53,.34*s),Vector3(.15,.12,.031),"c14736")
		g.rod(Vector3(x+.56,1.59,0),Vector3(x+.79,.47,0),.042,RUBBER)
		g.rod(Vector3(x+.79,.47,0),Vector3(x+.47,.8,.19),.042,RUBBER)
	for x in [-2.64,2.64]:g.rod(Vector3(x,0,.62),Vector3(x,1.39,.62),.128,"e9ac52")
	if stock!=previous:
		wreckage.register(self,first,[stock.build(self)],"pump",101,"678176",walls[first][0])
		previous.frame=stock.frame
		stock=previous

func tires(p):
	stock.at(Vector3(p.x,0,p.y))
	var kind=tale(p,3)
	if kind==0:
		# Stack knocked over.
		stock.solid(Vector3(0,.178,0),Vector3(.97,.34,.97),"353136",.95,Vector3.ZERO,12)
		stock.solid(Vector3(0,.355,0),Vector3(.58,.015,.58),"17161b",1,Vector3.ZERO,12)
		stock.solid(Vector3(.62,.46,.1),Vector3(.97,.34,.97),"3b373c",.95,Vector3(0,0,-1.1),12)
		stock.solid(Vector3(-.75,.178,.7),Vector3(.97,.34,.97),"302c31",.95,Vector3.ZERO,12)
		stock.solid(Vector3(-.75,.355,.7),Vector3(.56,.015,.56),"17161b",1,Vector3.ZERO,12)
		return
	if kind==1:
		# A garden somebody kept in a painted tyre.
		for j in 2:stock.solid(Vector3(0,.178+j*.34,0),Vector3(.97,.34,.97),"cfc8b4" if j else "353136",.95,Vector3.ZERO,12)
		for j in 7:stock.solid(Vector3(.26*cos(j*2.4),.86+.1*(j%3),.26*sin(j*2.4)),Vector3(.24,.46,.24),["6f7a3c","8c8640","556333"][j%3],.2,Vector3(.4*sin(j*2.4),j,-.4*cos(j*2.4)),5)
		return
	for j in 3:
		stock.solid(Vector3(0,.178+j*.34,0),Vector3(.97,.34,.97),"353136",.95,Vector3.ZERO,12)
	stock.solid(Vector3(0,1.038,0),Vector3(.58,.015,.58),"17161b",1,Vector3.ZERO,12)

func shop():
	var site=preload("res://old/district.gd").new()
	set_meta("district",site)
	site.structure(self,site.street(-1.18,-site.SETBACK),0,"SERVICE","a94532",-site.FORWARD.angle())

func truck(p=Vector2(-5,-6),yaw=-.97):
	if region>=0 and layout_version>=6:return preload("res://old/garage.gd").haul(self,p,yaw)
	var previous=stock
	var first=walls.size()
	if region>=0 or p.length()<17:stock=Geo.new()
	place(p,yaw,2.96,8.96)
	stock.solid(Vector3(0,1.89,0),Vector3(2.96,2.72,8.96),"34484e")
	for s in [-1,1]:
		for j in 8:
			stock.box(Vector3(s*1.49,2.37,-3.65+j),Vector3(.04,.87,.87),"1a2227")
		for z in [-2.95,2.95]:
			stock.rod(Vector3(s, .58,z),Vector3(1.55*s,.58,z),.59,RUBBER,1,12)
		stock.box(Vector3(s*.93,1.16,4.51),Vector3(.32,.22,.1),"eb4833")

		for j in 41:
			stock.box(Vector3(s*1.53,2.338,-3.98+j*.2),Vector3(.037,.903,.036),"687a77")
		for h in [1.78,2.23,2.87]:
			stock.box(Vector3(s*1.521,h,0),Vector3(.063,.047,8.82),"677075")
		for j in 8:
			stock.box(Vector3(s*1.506,.912,j-3.47),Vector3(.063,.088,.27),"ddd7b2")
		stock.box(Vector3(s*.997,2.62,4.511),Vector3(.652,.614,.041),"171d23")
		for j in 4:
			stock.box(Vector3(s*(.282+j*.307),3.014,4.514),Vector3(.182,.153,.063),"d24b32" if j%2 else "ffad3a")
	for j in 6:stock.box(Vector3(0,3.3,-3.4+j*1.32),Vector3(2.73,.127,.1),"263444")
	var sign=Label3D.new()
	add_child(sign)
	sign.font=preload("res://old/BarlowCondensed-ExtraBold.ttf")
	sign.text="INMATE  TRANSPORT"
	sign.font_size=72
	sign.pixel_size=.006
	sign.modulate=Color("8b9aa6")
	sign.outline_size=8
	sign.position=stock.frame*Vector3(1.56,1.51,0)
	sign.rotation.y=PI*.5+yaw
	if stock!=previous:
		wreckage.register(self,first,[stock.build(self),sign],"car",236,"364850",walls[first][0])
		previous.frame=stock.frame
		stock=previous
