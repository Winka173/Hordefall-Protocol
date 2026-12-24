extends RefCounted
const Fleet=preload("res://fleet.gd")
const Geo=preload("res://geometry.gd")
const TITLES=["BLACK PINE","LAST FILL","TOLLWAY","MERCY CLINIC","FORT 07","THE SILOS","IRON YARD","DRY DOCK","LINE NINE","SPILLWAY","RELAY 07","DAWN AIRFIELD"]
const FACADES=[
	["RANGER","DISPATCH","GARAGE"],["FUEL"," SERVICE ","MART"],["PASS","TICKETS","SECURITY"],
	["MEDIC","TRIAGE","WARD 2"],["BARRACKS","BRIG","ARMORY"],["FEED","GRAIN","BARN"],
	["PRESS","SALVAGE","MAGNET"],["CUSTOMS","CARGO 8","OFFICE"],["CONTROL","LINE 9","TRACKS"],
	["INTAKE","TURBINE","VALVE"],["RELAY","RADIO","POWER"],["HANGAR","RESCUE","TOWER"]]
const COLORS=["975035","537473","926438","994336","545c6b","a77032","456659","b9512c","40606f","976036","695853","ac4529"]
var buildings=[]
var sites=[]
var events=[]
var trains=[]
var location=-1
# Set by sector.gd. Older layouts keep these defaults.
var lot=-1
var lot_sign=""
var lot_yaw=PI-FORWARD.angle()
var lot_spot=street(10.46,11.99)
var cache=street(10.46,11.78)
var look={}
var annex
var rear_door=false
const Base=preload("res://airbase.gd")

static func build(arena,zone):
	var district=load("res://district.gd").new()
	arena.set_meta("district",district)
	district.location=zone
	district.render(arena,zone)

const FORWARD=Vector2(.76,.65)
const HALF_ROAD=4.7
const SETBACK=11.42

static func street(along,across):
	var axis=FORWARD.normalized()
	return axis*along+Vector2(-axis.y,axis.x)*across

func render(arena,zone):
	lot=preload("res://outposts.gd").LOT[zone]
	if arena.area:return arena.area.raise(self)
	if arena.sector:return arena.sector.build(self,arena)
	var g=arena.stock
	var rng=arena.rng
	var distance=SETBACK+.23*(zone%3)
	var along=6.03+.29*(zone%4)
	for i in 3:
		var side=1 if i==2 else -1
		var p=street([-along,along,(zone%5-2)*.81][i],side*distance)
		if zone==0 and i==2:p=street(-1.62,distance+.62)
		if zone in [4,11]:
			p=street([-7.9,7.2,-.45][i],[-13.48,-11.8,13.86][i])
		var yaw=-FORWARD.angle()+(PI if side>0 else 0.)
		structure(arena,p,i,FACADES[zone][i],COLORS[(zone+2*i)%12],yaw)
	if zone==0:
		arena.walls.append([Vector2(-3.4,-1.9),1.19,Vector2(1.06,2.34)])
		Fleet.park(arena,street(9,-1.24),.83,0)
		arena.fence(street(-11,3.2),-.58)
		arena.lamp(street(10,5.2))
		for i in 23:
			g.at(Vector3(rng.randf_range(-6,-2),.095,rng.randf_range(-3,.1)),rng.randf()*6)
			g.box(Vector3.ZERO,Vector3(.17,.11,rng.randf_range(.15,.68)),["34373a","725443","75533f","535d42"][i%4])
	elif zone==1:
		for side in [-1,1]:
			arena.pumps(street(5.61*side,2.3*side))
			if side<0:Fleet.park(arena,street(11.68*side,1.4*side),.75,1)
			else:arena.car(street(11.68*side,1.4*side),.75,"a34b33")
	elif zone==2:
		for i in [-1,1]:
			arena.fence(street(-2.1,3*i),.86)
			arena.lamp(street(-1.72,4.99*i))
			if i>0:Fleet.park(arena,street(-8,2.05*i),.87,4)
			else:arena.car(street(-8,2.05*i),.87,COLORS[i+3])
	elif zone==3:
		for i in [-1,1]:
			Fleet.park(arena,street(i*6,1.94),.79,2)
			for j in 3:
				var bed=street(i*(4+j*2.45),-2.32)
				stretcher(g,Vector3(bed.x,0,bed.y))
	elif zone==4:
		arena.truck(street(-8.1,-1.52),PI*.5-FORWARD.angle())
		Base.defenses(arena)
	elif zone==5:
		for side in [-1,1]:
			arena.place(street(9*side,9),-FORWARD.angle(),3.4,3.4)
			g.solid(Vector3(0,2.36,0),Vector3(3.41,4.72,3.41),"adaca0",1,Vector3.ZERO,16)
			g.solid(Vector3(0,5.31,0),Vector3(3.56,1.2,3.56),"a7442d",.22,Vector3.ZERO,16)
			for i in 6:g.solid(Vector3(0,.3+i*.79,0),Vector3(3.45,.064,3.45),"696363",1,Vector3.ZERO,16)
			for i in 92:
				var crop=street(side*rng.randf_range(5.2,12.4),rng.randf_range(5.8,7.1))
				g.at(Vector3(crop.x,0,crop.y))
				g.rod(Vector3.ZERO,Vector3(.07,1.19,0),.058,"907a32",.65)
				g.solid(Vector3(0,.99,0),Vector3(.144,.482,.137),"e0bb53",.26)
	elif zone==6:
		for i in 4:
			if i in [0,3]:Fleet.park(arena,street(i*6-9,2.9),.9,3)
			else:arena.car(street(i*6-9,2.9),.9,COLORS[i])
			for j in 3:arena.tires(street(5*i-8,j*.83-4.42))
	elif zone==7:
		for i in 4:
			arena.place(street(8 if i%2 else -8,2.81 if i<2 else -2.81),-FORWARD.angle(),5.98,2.31)
			g.box(Vector3(0,1.13,0),Vector3(5.98,2.26,2.31),COLORS[i])
			for j in 16:g.box(Vector3(-2.81+j*.37,1.13,1.16),Vector3(.07,2.11,.065),"6c5643")
	elif zone==8:
		g.at(Vector3.ZERO,-FORWARD.angle())
		for i in 43:
			g.box(Vector3(i-21,.023,3.6),Vector3(.21,.075,3.2),"594639")
		for off in [-1,1]:g.box(Vector3(0,.099,3.6+off),Vector3(45,.119,.14),"898587")
		for i in 3:
			var train=Geo.new()
			train.box(Vector3(0,1.64,0),Vector3(6.51,2.69,2.41),"bea97a")
			train.box(Vector3(0,1.01,0),Vector3(6.54,.42,2.45),"b7482b")
			for j in 6:train.box(Vector3(j-2.5,2.14,1.23),Vector3(.8,.72,.081),"243c49")
			trains.append(train.build(arena))
			trains[-1].visible=false
			trains[-1].rotation.y=-FORWARD.angle()
	elif zone==9:
		for side in [-1,1]:
			arena.place(street(8.67*side,3),-FORWARD.angle()+PI*.5,1.94,9)
			for x_pos in [-.43,.43]:g.rod(Vector3(x_pos,.65,-4.5),Vector3(x_pos,.65,4.5),.52,"58757a",1,12)
			for j in 5:g.box(Vector3(0,.78,2*j-4),Vector3(2.14,1.21,.17),"bf753d")
	elif zone==10:
		arena.place(street(0,-11.3),-FORWARD.angle(),2.27,2.27)
		for side in [-1,1]:
			for z in [-1,1]:
				g.rod(Vector3(side,0,z),Vector3(side*.18,9,z*.18),.099,"b04b32")
				g.rod(Vector3(side,0,z),Vector3(-side*.45,6,z*.45),.063,"d7d2b7")
		g.rod(Vector3(0,8,0),Vector3(0,11,0),.087,"a49b91")
		g.solid(Vector3(0,11,0),Vector3(.36,.38,.36),"ff3e20")
	else:
		Base.runway(arena)
		g.at()
		for i in 40:
			g.at(Vector3.ZERO,i*TAU/40)
			g.box(Vector3(0,.032,4),Vector3(.636,.025,.217),"ece1c3")
		g.at()
		for x_pos in [-1,1]:g.box(Vector3(x_pos,.043,0),Vector3(.47,.04,4.32),"f4e6cc")
		g.box(Vector3(0,.043,0),Vector3(2,.04,.44),"f4e6cc")
	for pos in [street(-11.5,5.42),street(-8.6,5.29),street(-5.65,5.38),street(.15,-5.46),street(3.18,-5.48)]:
		arena.drum(pos)
	var lots=[]
	for i in 380:
		var p=Vector2.from_angle(i*2.4)*rng.randf_range(18.9,72)
		if absf(p.dot(FORWARD.orthogonal()))<7.9:continue
		if arena.region>=0 and absf(p.dot(FORWARD.orthogonal()))<28. and absf(p.dot(FORWARD))<arena.half_length+8.:continue
		if zone in [4,11] and p.length()<31.:continue
		if preload("res://outposts.gd").LOT[zone]>=0 and p.distance_to(street(10.46,11.99))<11.4:continue
		if zone not in [0,3,5,9,10,11]:
			if p.length()<22 or absf(p.dot(FORWARD.orthogonal()))<10.5:continue
			if lots.any(func(lot):return lot.distance_squared_to(p)<34):continue
			lots.append(p)
		g.at(Vector3(p.x,0,p.y),-FORWARD.angle()+(PI if p.dot(FORWARD.orthogonal())<0 else 0.))
		if zone in [0,3,5,9,10,11]:
			var h=rng.randf_range(1.9,6.)
			g.rod(Vector3.ZERO,Vector3(0,h*.61,0),.17,"58402d")
			if p.length()<58:
				for j in 5:
					var f=Vector2.from_angle(j*2.4+i)
					var r=.18+.087*(1+sin(i+j))
					g.solid(Vector3(f.x*1.9,r*.26,f.y*1.9),Vector3(r*2.4,r,r*1.8),["605c45","9b905e","7e813a"][j%3],.48,Vector3(.1,.2,.3),6)
				g.solid(Vector3(0,.023,0),Vector3(1.51,.046,1.62),"615637",.8,Vector3.ZERO,7)
			for j in 3:
				var radius=(.71-.122*j)*h
				var leaves=Color(["36462d","566337","737c40"][j]).lerp(Color("836d32"),.37*(.5+.5*cos(i*2.3)))
				g.solid(Vector3(0,h*(.43+.21*j),0),Vector3(radius,.63*h,radius),leaves,.031,Vector3.ZERO,7)
				if p.length()<65:
					for k in 6:
						var branch=Vector2.from_angle(k*TAU/6+j+i)*radius*(.307+.07*sin(k+i))
						g.solid(Vector3(branch.x,h*(.308+.217*j),branch.y),Vector3(radius*.479,.32*h,radius*.48),leaves,.041,Vector3.ZERO,5,Vector3(-branch.x*.58,.076,-branch.y*.58))
		else:
			var h=rng.randf_range(2.2,8.3)
			g.box(Vector3(0,h*.5,0),Vector3(4,h,4),COLORS[i%12])
			g.box(Vector3(0,h+.09,0),Vector3(4.32,.235,4.32),"443c36")
			g.box(Vector3(.67,h+.42,-1.17),Vector3(.87,.69,.95),"6b6153")
			g.box(Vector3(0,.85,2.015),Vector3(.92,1.7,.044),"483a31")
			for j in [-1,1]:
				g.box(Vector3(j*1.22,h*.65,2.01),Vector3(.85,.86,.04),"334247")
				g.box(Vector3(j*1.22,h*.65-.47,2.09),Vector3(.97,.11,.21),"756d5a")

func stretcher(g,p):
	g.at(p)
	g.box(Vector3(0,.71,0),Vector3(1.76,.28,.819),"d6d1b6")
	g.box(Vector3(-.59,.92,0),Vector3(.427,.179,.735),"f1eee1")
	for s in [-1,1]:g.box(Vector3(.667*s,.294,0),Vector3(.08,.62,.66),"5b6263")

func dimensions(i):
	if location<0:return Vector3.ONE
	if i==3:return [Vector3(1.08,1.,.86),Vector3(.85,1.12,1.),Vector3(1.06,.9,.95),Vector3(.91,1.09,1.)][lot]
	if location==11:return [Vector3(1.72,1.32,1.48),Vector3(.74,1.,.76),Vector3(.81,1.,.87)][i]
	if location==4:return [Vector3(1.6,1.,1.38),Vector3(.78,.96,.92),Vector3(1.23,.93,1.17)][i]
	if location==0:return [Vector3(.81,.98,.86),Vector3.ONE,Vector3(1.28,1.04,1.05)][i]
	var sizes=[Vector3(.74,.96,.79),Vector3(1.23,1.16,1.03),Vector3(.95,1.,.92)]
	var size=sizes[(i+location)%3]
	if i==2 and size.x>1.:size=Vector3(1.09,1.,1.)
	return size

func structure(arena,p,index,title,color,yaw,custom=null,address=-1):
	var g=Geo.new()
	var sign=1
	g.at(Vector3(p.x,0,p.y),yaw)
	g.box(Vector3(0,.004,0),Vector3(7.6,.073,5.86),"766a54")
	for j in 9:g.box(Vector3(j*.79-3.16,.048,0),Vector3(.764,.044,5.52),"bc9a70")
	var first=arena.walls.size()
	var base=Geo.new()
	var upper=Geo.new()
	var cover=Geo.new()
	var shell=[[0,-2.67*sign,7.37,.22],[-3.57,0,.225,5.52],[3.57,0,.225,5.52],[-2.452,2.67*sign,2.406,.22],[2.452,2.67*sign,2.406,.22]]
	if arena.annex:shell=arena.annex.shell(self,shell,index,address)
	for wall in shell:
		var pos=Vector2(wall[0],wall[1])
		arena.walls.append([p+pos.rotated(-yaw),yaw,Vector2(wall[2],wall[3])*.5])
		base.box(Vector3(pos.x,.24,pos.y),Vector3(wall[2],.486,wall[3]),color)
		upper.box(Vector3(pos.x,1.632,pos.y),Vector3(wall[2],2.31,wall[3]),"e6cf99")
	for s in [-1,1]:
		upper.box(Vector3(s*2.32,1.81,2.81*sign),Vector3(1.79,1.14,.062),"37474a")
		upper.box(Vector3(s*2.32,1.83,2.85*sign),Vector3(.059,1.2,.074),"b2a985")
		upper.box(Vector3(s*2.32,1.239,2.86*sign),Vector3(1.949,.12,.18),color)
		upper.box(Vector3(s*1.245,1.433,2.744*sign),Vector3(.15,2.863,.293),"684833")
		cover.box(Vector3(0,3.214,s*1.49),Vector3(7.96,.177,3.254),color,Vector3(.259*s,0,0))
		for j in 15:cover.box(Vector3(j*.544-3.806,3.311,1.49*s),Vector3(.073,.086,3.27),color,Vector3(.259*s,0,0))
	cover.box(Vector3(0,3.658,0),Vector3(8.08,.233,.28),"5b5045")
	cover.box(Vector3(0,3.19,2.94),Vector3(4.27,.99,.15),"362f29")
	cover.box(Vector3(0,2.73,3),Vector3(4.33,.083,.182),"e5b343")
	weather_building(g,upper,cover,color,index,"" if address==27 and arena.layout_version>=5 else title,arena.rng)
	if index==3:
		cover=Geo.new()
		cover.box(Vector3(0,3.17,2.951),Vector3(4.41,.933,.183),"362f29")
		cover.box(Vector3(0,2.713,3.021),Vector3(4.52,.097,.189),"e2ba55")
		preload("res://outposts.gd").dress(g,upper,cover,lot)
	if look:
		if look.roof!=-2:cover=preload("res://facades.gd").roof(upper,cover,look.roof,color)
		preload("res://rooms.gd").dress(g,look.room)
	if address>=0:
		if arena.layout_version>=3:cover=preload("res://facades.gd").roof(upper,cover,address,color)
		if arena.layout_version>=5:preload("res://rooms.gd").dress(g,address)
		else:preload("res://region.gd").interiors(g,upper,cover,address)
	if arena.annex:arena.annex.dress(self,g,upper,cover,color)
	var size=custom if custom!=null else dimensions(index)
	var footprint=Vector2(size.x,size.z)
	if location in [4,11] and index<3 and (not look or look.roof==-2):cover=Base.roof(location,index,cover)
	if arena.sector and arena.sector.coat:preload("res://facades.gd").coat(upper,cover,look.roof if look else (address if address>=0 else 9),arena.sector.coat)
	# Planned maps may ask for concrete and glass instead of boards.
	var modern=""
	var Modern
	var extra={}
	if arena.area and arena.area.plan.get("MODERN"):
		Modern=load("res://area_modern.gd")
		var room=address if address>=0 else (look.room if look else -1)
		modern=Modern.style(arena,p,room)
		if modern:
			var skin=Modern.house(self,arena,p,yaw,modern,room,index,shell,size,extra)
			g=skin[0]
			base=skin[1]
			upper=skin[2]
			cover=skin[3]
	var roof=cover.build(arena)
	roof.rotation.y=yaw
	roof.position=Vector3(p.x,0,p.y)
	var label=Label3D.new()
	roof.add_child(label)
	label.font=preload("res://BarlowCondensed-ExtraBold.ttf")
	label.font_size=78
	label.pixel_size=.009
	label.modulate=Color("ffe898")
	label.text=title
	label.position=Vector3(0,3.205,3.056)
	if modern:
		if address>=0 and extra.label.text:label.text=extra.label.text
		label.position=extra.label.p
		label.modulate=Color(extra.label.tint)
		var glow=extra.glow.build(roof)
		glow.material_override=Modern.lit()
		glow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var high=upper.build(arena)
	high.position=roof.position
	high.rotation.y=yaw
	var curb=base.build(arena)
	curb.position=roof.position
	curb.rotation.y=yaw
	var cabinets=[]
	for s in [-1,1]:
		if look or address>=0 and arena.layout_version>=5:
			cabinets.append([p+Vector2(s*2.77,-1.26).rotated(-yaw),yaw,Vector2(.46,.91)])
			continue
		g.box(Vector3(s*2.77,.456,-1.26*sign),Vector3(.94,.88,1.89),"594630")
		g.box(Vector3(s*2.77,.947,-1.26*sign),Vector3(1.03,.113,1.96),"8e6440")
		for j in 3:
			g.solid(Vector3(s*2.77,1.18,(j*.51-1.87)*sign),Vector3(.32,.419,.33),[color,"a1a78b","677379"][j],.88)
		g.box(Vector3(s*2.55,.247,1.5*sign),Vector3(1.05,.46,.71),"69533d")
		g.box(Vector3(s*2.55,.487,1.5*sign),Vector3(1.11,.133,.77),color)
		cabinets.append([p+Vector2(s*2.77,-1.26*sign).rotated(-yaw),yaw,Vector2(.46,.91)])
		g.box(Vector3(s*1.16,.69,-2.43),Vector3(.636,1.29,.36),"5d594d")
		for j in 3:
			g.box(Vector3(s*1.16,j*.39+.295,-2.24),Vector3(.549,.337,.081),"818473")
			g.box(Vector3(s*1.16,j*.39+.321,-2.167),Vector3(.208,.047,.103),"504f43")
	for part in [roof,high,curb]:part.scale=size
	label.scale.x=1./maxf(.87,size.x)
	var origin=Vector3(p.x,0,p.y)
	var basis=Basis(Vector3.UP,yaw)
	var warp=basis*Basis.from_scale(Vector3(size.x,1.,size.z))*basis.transposed()
	g.bend(origin,warp)
	var interior=g.build(arena)
	var structure_data=arena.wreckage.register(arena,first,[roof,high,curb,interior],"house",215,color,p)
	structure_data.footprint=footprint
	if modern:
		structure_data.finish=Geo.Paint.CONCRETE
		for part in [roof,high,curb,interior]:part.material_override=Geo.Paint.surface(Geo.Paint.CONCRETE)
	for w in structure_data.bounds+cabinets:
		w[0]=p+(((w[0]-p).rotated(yaw))*footprint).rotated(-yaw)
		w[2]*=footprint
	structure_data.cabinets=cabinets
	arena.walls.append_array(cabinets)
	buildings.append([p,roof,high,yaw,structure_data])
	sites.append(p+Vector2(0,-.92*size.z).rotated(-yaw))

func reveal(p,dt):
	for b in buildings:
		if not b[4].intact:continue
		var delta=(p-b[0]).rotated(b[3]).abs()
		var size=b[4].footprint
		var inside=delta.x<3.95*size.x+.49 and delta.y<3.18*size.y+2.
		var alpha=move_toward(b[1].transparency,1. if inside else 0.,dt*6)
		for obj in [b[1],b[2]]:
			obj.transparency=alpha
			obj.visible=alpha<.987
	if annex:annex.reveal(p,dt)


func weather_building(floor_mesh,wall,roof,color,index,title,rng):
	var paint=Color(color)
	var wood="80593a"
	var dark="393432"
	var trim="aaa18a"
	var steel="555050"
	var industrial=location in [1,2,4,6,7,8,9,10,11]
	var siding="a89772" if not industrial else "8a9080"
	# Each section shares its local entrance at +Z.
	for side in [-1,1]:
		wall.box(Vector3(3.675*side,.64,0),Vector3(.09,.36,5.54),color)
		if not rear_door:wall.box(Vector3(0,.618,-2.807),Vector3(7.23,.281,.061),color)
		for i in 10:
			var y=.88+i*.194
			wall.box(Vector3(3.696*side,y,0),Vector3(.053,.18,5.45),Color(siding).darkened(rng.randf_range(0,.15)))
			wall.box(Vector3(2.452*side,y,2.798),Vector3(2.404,.176,.032),Color(siding).darkened(rng.randf_range(0,.15)))
		for corner in [-1,1]:
			wall.box(Vector3(side*3.597,1.43,2.69*corner),Vector3(.226,2.85,.297),wood)
			wall.box(Vector3(side*3.601,.45,2.701*corner),Vector3(.254,.576,.334),steel)
		wall.box(Vector3(side*2.329,1.804,2.848),Vector3(1.836,1.149,.061),"242b2b")
		for j in 4:
			var x=side*2.329+(j%2-.5)*.846
			var y=1.541+floorf(j/2.)*.514
			wall.box(Vector3(x,y,2.894),Vector3(.789,.466,.046),["3e5456","574d42","252a2c","31413f"][(j+index)%4])
			if j==index:
				wall.solid(Vector3(x+.125,y-.126,2.944),Vector3(.339,.185,.028),"99b1a0",0,Vector3(0,0,.42),4)
		wall.box(Vector3(side*2.329,1.82,2.945),Vector3(.065,1.223,.074),trim)
		wall.box(Vector3(side*2.329,1.82,2.943),Vector3(1.86,.057,.065),trim)
		wall.box(Vector3(side*2.329,2.445,2.93),Vector3(2.14,.11,.27),wood)
		if side<0 or location==4:
			for j in 3:
				var tilt=.32 if j==1 else -.166
				wall.box(Vector3(side*2.32,1.47+j*.274,3.041+j*.057),Vector3(2.246,.158,.07),["976843","aa7950","795332"][j],Vector3(0,0,tilt))
				for end in [-1,1]:wall.box(Vector3(side*2.32+end*.963,1.47+j*.274+end*tilt*.96,3.09+j*.057),Vector3(.042,.043,.038),dark)
		roof.box(Vector3(side*3.977,3.205,1.48),Vector3(.138,.264,3.22),wood,Vector3(.26,0,0))
		roof.box(Vector3(0,2.752,side*3.072),Vector3(8.064,.129,.162),steel)
		wall.rod(Vector3(3.831*side,.19,-2.397),Vector3(3.831*side,2.81,-2.397),.07,steel)
		for j in 3:wall.box(Vector3(3.834*side,.365+1.083*j,-2.4),Vector3(.188,.063,.19),trim)
		for j in 19:
			var x=rng.randf_range(-3.83,3.83)
			var z=rng.randf_range(.18,2.86)
			var tint=paint.lerp(Color("725444"),rng.randf_range(.27,.88))
			roof.box(Vector3(x,3.714-z*.264,z*side),Vector3(rng.randf_range(.064,.198),.024,rng.randf_range(.126,.735)),tint,Vector3(side*.259,0,0))
		for j in 4:
			floor_mesh.solid(Vector3(side*rng.randf_range(1.51,3.46),.084,rng.randf_range(3.14,4.53)),Vector3(.28,.147,.278),"958466",.66,Vector3.ZERO,6)
	# Porch, warped boards, rusted awning and hazard stripe.
	for j in 6:
		floor_mesh.box(Vector3(0,.072,2.77+.211*j),Vector3(2.374,.119,.193),["866446","9a724d","a77e57"][j%3])
	for j in 5:
		floor_mesh.box(Vector3(.032,.024,4.5+.566*j),Vector3(1.77,.046,.546),"aa926e" if j%2 else "998365",Vector3(0,rng.randf_range(-.042,.042),0))
	wall.box(Vector3(0,2.53,2.76),Vector3(2.13,.348,.226),wood)
	roof.box(Vector3(0,2.598,3.48),Vector3(3.391,.143,1.24),paint.darkened(.17),Vector3(.193,0,0))
	for j in 13:roof.box(Vector3(j*.262-1.57,2.664,3.48),Vector3(.048,.107,1.223),trim,Vector3(.193,0,0))
	for s in [-1,1]:
		wall.rod(Vector3(s*1.417,.093,3.832),Vector3(s*1.417,2.56,3.832),.073,steel)
		wall.rod(Vector3(s*1.417,1.856,3.832),Vector3(s*1.417,2.561,3.19),.051,wood)
		wall.box(Vector3(s*1.417,.364,3.832),Vector3(.2,.526,.21),color)
		roof.box(Vector3(s*1.685,3.691,2.966),Vector3(.284,.082,.491),steel)
		roof.box(Vector3(s*1.685,3.622,3.059),Vector3(.241,.097,.331),"ffda88")
	for j in 15:
		floor_mesh.box(Vector3(rng.randf_range(-3.25,3.25),.081,rng.randf_range(-2.23,2.24)),Vector3(.184,.01,.237),"c6b48f" if j%2 else "786349",Vector3(0,rng.randf()*PI,0))
	if industrial:
		roof.box(Vector3(-1.88,3.728,-1.24),Vector3(2.07,.728,1.156),"8f8978")
		for j in 2:
			var x=-2.32+j*.91
			roof.solid(Vector3(x,4.106,-1.26),Vector3(.821,.066,.821),dark,1,Vector3.ZERO,12)
			for k in 5:
				var a=k*TAU/5
				roof.box(Vector3(x+.217*sin(a),4.155,-1.26+.217*cos(a)),Vector3(.148,.035,.344),steel,Vector3(0,a,0))
			roof.solid(Vector3(x,4.177,-1.26),Vector3(.166,.07,.166),trim)
		for j in 5:roof.box(Vector3(-1.89,3.556+j*.095,-.639),Vector3(1.723,.049,.072),steel)
	else:
		roof.box(Vector3(2.6,3.549,-1.381),Vector3(.783,1.646,.729),"7c4633")
		for i in 6:roof.box(Vector3(2.6,3.492+i*.141,-1.381),Vector3(.802,.023,.747),"bb977b")
		roof.box(Vector3(2.6,4.414,-1.381),Vector3(.904,.141,.86),steel)
		roof.box(Vector3(2.6,4.49,-1.381),Vector3(.567,.028,.547),dark)
	if title in ["DISPATCH","RADIO","CONTROL","TOWER","RELAY"]:
		roof.rod(Vector3(-2.66,3.45,0),Vector3(-2.66,5.89,0),.044,steel)
		for i in 5:roof.rod(Vector3(-3.72+i*.112,5.692-i*.29,0),Vector3(-1.6-i*.112,5.692-i*.29,0),.025,trim)
		floor_mesh.box(Vector3(2.7,1.37,-1.63),Vector3(.98,.72,.463),dark)
		floor_mesh.box(Vector3(2.7,1.37,-1.38),Vector3(.871,.564,.033),"518572")
		for j in 4:floor_mesh.box(Vector3(2.571,1.53-j*.1,-1.361),Vector3(.432,.028,.017),"b8df9a")
	elif location==3:
		wall.box(Vector3(3.751,1.739,0),Vector3(.148,1.16,.405),"bd3e28")
		wall.box(Vector3(3.756,1.739,0),Vector3(.156,.398,1.16),"bd3e28")
	elif index==2:
		for j in 3:
			floor_mesh.solid(Vector3(-2.79,1.168+j*.331,-1.047),Vector3(.912,.322,.912),"353234",.961,Vector3.ZERO,12)
			floor_mesh.solid(Vector3(-2.79,1.339+j*.331,-1.047),Vector3(.521,.041,.521),"211e20",1,Vector3.ZERO,12)

