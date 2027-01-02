extends RefCounted
const Geo=preload("res://old/geometry.gd")
const Garage=preload("res://old/garage.gd")
const MODELS=["FIRE ENGINE","FUEL TANKER","AMBULANCE","RECOVERY TRUCK","PATROL"]
const PAINT=["a43924","bd672b","c8ba96","cc8d32","435159"]
const RUBBER="262329"
const IRON="5d5551"
const STEEL="998e78"
const RUST="78432e"
const WHITE="e6d6b8"

static func park(arena,p,yaw,id):
	if arena.region>=0 and arena.layout_version>=6 and Garage.service(arena,p,yaw,id):return
	var g=Geo.new()
	var start=arena.walls.size()
	arena.walls.append([p,yaw,Vector2(1.14,2.525)])
	g.at(Vector3(p.x,0,p.y),yaw)
	var paint=Color(PAINT[id]).lerp(Color("866754"),.19)
	g.solid(Vector3(0,.641,0),Vector3(2.21,.544,5.011),IRON,1.02)
	g.solid(Vector3(0,.927,.031),Vector3(2.26,.294,4.97),paint,.968)
	g.solid(Vector3(0,1.196,1.77),Vector3(2.095,.374,1.31),paint,.922,Vector3(.12,0,0))
	g.solid(Vector3(0,1.59,1.079),Vector3(2.165,1.152,1.974),"2a3335",.85,Vector3.ZERO,8,Vector3(0,0,-.21))
	g.solid(Vector3(0,2.201,.899),Vector3(2.09,.165,1.777),paint,.946)
	g.box(Vector3(0,1.633,1.893),Vector3(.069,.946,.101),IRON,Vector3(-.34,0,0))
	for j in 17:
		var pock=Vector3(.76*sin(j*7.84),2.292,.94+.57*cos(j*1.14))
		g.solid(pock,Vector3(.07+.04*cos(j),.014,.21),paint.darkened(.23),.89,Vector3(0,j,0),5)
	for j in 5:g.box(Vector3(0,.836+j*.081,2.532),Vector3(1.094,.046,.065),RUBBER)
	for s in [-1,1]:
		g.solid(Vector3(0,.469,s*2.497),Vector3(2.32,.224,.211),IRON)
		g.rod(Vector3(.05*s,1.608,1.921),Vector3(.66*s,1.746,1.861),.026,IRON)
		g.box(Vector3(.477*s,1.908,1.791),Vector3(.611,.088,.045),"485259",Vector3(-.36,0,.08))
		for j in 4:g.box(Vector3(.466*s+j*.067*s,1.351,1.866),Vector3(.043,.041,.196),RUST,Vector3(.12,0,0))
		g.box(Vector3(.786*s,.984,2.489),Vector3(.445,.202,.134),"e2bf76")
		g.box(Vector3(.822*s,.79,-2.492),Vector3(.361,.149,.112),"a33824")
		g.rod(Vector3(.998*s,1.14,1.961),Vector3(.861*s,2.2,1.607),.072,paint)
		g.box(Vector3(1.041*s,1.673,.189),Vector3(.152,1.134,.192),paint)
		g.box(Vector3(1.089*s,1.156,.784),Vector3(.095,.37,1.45),paint)
		g.box(Vector3(1.152*s,1.298,.428),Vector3(.058,.062,.304),STEEL)
		g.rod(Vector3(1.06*s,1.317,1.473),Vector3(1.248*s,1.526,1.348),.042,IRON)
		g.box(Vector3(1.254*s,1.586,1.332),Vector3(.108,.243,.169),RUBBER)
		for z in [-1.58,1.57]:
			g.rod(Vector3(.823*s,.485,z),Vector3(1.206*s,.485,z),.49,RUBBER,1.,14)
			g.rod(Vector3(1.193*s,.485,z),Vector3(1.226*s,.485,z),.286,STEEL,1.,12)
			g.rod(Vector3(1.226*s,.485,z),Vector3(1.245*s,.485,z),.142,IRON,1.,8)
			for i in 6:
				var a=i*TAU/6.
				g.box(Vector3(s*1.247,.485+.203*cos(a),z+.203*sin(a)),Vector3(.039,.056,.056),RUBBER)
			for i in 7:
				var a=i*PI/7.
				g.rod(Vector3(1.142*s,.487+.561*sin(a),z+.561*cos(a)),Vector3(1.142*s,.487+.561*sin(a+.462),z+.561*cos(a+.462)),.053,paint)
		for i in 13:
			g.box(Vector3(s*1.128,.859-.063*sin(i),sin(3.34*i)*2.2),Vector3(.036,.091+.05*cos(i),.124),RUST,Vector3(i*.33,0,0))
		if id!=1:
			g.box(Vector3(.426*s,2.373,1.12),Vector3(.818,.177,.281),"b23625" if s==1 or id==0 else "4f768c")
			g.box(Vector3(.411*s,2.414,1.108),Vector3(.117,.152,.288),WHITE)
	match id:
		0:
			g.box(Vector3(0,1.604,-1.196),Vector3(2.17,1.156,2.5),paint)
			for s in [-1,1]:
				for j in 7:g.box(Vector3(1.103*s,1.2+j*.119,-1.521),Vector3(.061,.106,1.628),STEEL)
				for j in 3:g.rod(Vector3(.944*s,1.247+j*.304,-.375),Vector3(1.173*s,1.247+j*.304,-.375),.133,"413737")
				g.rod(Vector3(.342*s,2.376,-2.456),Vector3(.342*s,2.376,1.754),.064,STEEL)
			for i in 13:g.rod(Vector3(-.34,2.368,.316*i-2.31),Vector3(.34,2.368,.316*i-2.31),.05,WHITE)
			for i in 3:g.rod(Vector3(-.63,1.59,-2.42-.054*i),Vector3(-.63,1.59,-2.48-.054*i),.428-i*.083,"99642f",1.,12)
		1:
			g.rod(Vector3(0,1.756,-2.49),Vector3(0,1.756,-.018),.98,"a69477",1.,14)
			for j in 4:
				var z=j*.69-2.36
				g.rod(Vector3(0,1.756,z),Vector3(0,1.756,z+.086),1.023,IRON if j%3==0 else paint,1.,14)
			g.solid(Vector3(0,2.782,-1.1),Vector3(.72,.157,.72),IRON,1.,Vector3.ZERO,12)
			for s in [-1,1]:
				g.box(Vector3(1.012*s,1.704,-1.28),Vector3(.068,.537,.537),"bb4923",Vector3(.785,0,0))
				g.box(Vector3(1.051*s,1.704,-1.28),Vector3(.039,.27,.27),RUBBER,Vector3(.785,0,0))
				g.rod(Vector3(.4*s,.933,-2.56),Vector3(.4*s,2.547,-2.56),.038,STEEL)
			for i in 6:g.box(Vector3(0,1.068+i*.269,-2.581),Vector3(.819,.062,.048),STEEL)
		2,4:
			g.solid(Vector3(0,1.77,-1.209),Vector3(2.242,1.591,2.462),paint,.964)
			for s in [-1,1]:
				g.box(Vector3(1.111*s,1.466,-1.231),Vector3(.075,.166,2.23),"ad3927" if id==2 else "b78c54")
				g.box(Vector3(.514*s,1.776,-2.451),Vector3(.946,1.363,.043),IRON)
				g.box(Vector3(.514*s,1.735,-2.48),Vector3(.869,1.236,.04),paint)
				g.box(Vector3(.514*s,2.,-2.509),Vector3(.661,.426,.028),RUBBER)
				if id==2:
					g.box(Vector3(1.114*s,1.925,-1.221),Vector3(.065,.768,.227),"ad3927")
					g.box(Vector3(1.116*s,1.926,-1.223),Vector3(.07,.23,.774),"ad3927")
				else:
					for j in 5:g.box(Vector3(s*1.13,2.,-.407-j*.39),Vector3(.093,.28,.295),RUBBER)
					g.rod(Vector3(s*.694,2.51,-.62),Vector3(s*.733,3.127,-.97),.02,RUBBER)
			if id==2:
				g.box(Vector3(0,2.578,-1.241),Vector3(1.4,.049,.405),"b23925")
				g.box(Vector3(0,2.577,-1.241),Vector3(.409,.052,1.393),"b23925")
			else:
				g.solid(Vector3(0,2.669,-1.03),Vector3(1.411,.26,1.411),IRON,1.,Vector3.ZERO,12)
				g.solid(Vector3(0,2.82,-1.03),Vector3(1.036,.11,1.036),paint,1.,Vector3.ZERO,12)
		3:
			g.box(Vector3(0,1.09,-1.18),Vector3(2.23,.221,2.55),IRON)
			for s in [-1,1]:
				g.rod(Vector3(.87*s,1.196,-.251),Vector3(.182*s,2.397,-2.277),.138,paint,.72)
				g.box(Vector3(1.07*s,1.36,-1.3),Vector3(.092,.39,2.22),paint)
				for j in 7:g.box(Vector3(s*1.126,1.342,-.383-j*.3),Vector3(.037,.405,.111),RUBBER,Vector3(.46,0,0))
			g.rod(Vector3(-.45,2.397,-2.277),Vector3(.45,2.397,-2.277),.183,RUBBER)
			g.rod(Vector3(0,2.397,-2.382),Vector3(0,1.537,-2.481),.036,STEEL)
			for j in 7:
				var a=j*.59
				g.rod(Vector3(.172*sin(a),1.453+.172*cos(a),-2.48),Vector3(.172*sin(a+.59),1.453+.172*cos(a+.59),-2.48),.043,paint)
	var node=g.build(arena)
	var state=Garage.weather(arena,node,p,id) if arena.region>=0 and arena.layout_version>=6 else 0
	var body=arena.wreckage.register(arena,start,[node],"car",119,paint,p)
	body["fleet"]=id
	if state:body["state"]=state
