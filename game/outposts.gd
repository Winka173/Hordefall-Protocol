extends RefCounted
# Optional fourth lots. Omit sectors occupied by silos, pipework or the track.
const LOT=[0,1,0,2,1,-1,3,3,-1,-1,2,1]
const SIGNS=["DINER","FIRE CO.","NURSERY","FOUNDRY"]
const PAINT=["467a72","a24332","68814f","956137"]
const WEAPON=[27,29,32,31,30,-1,25,28,-1,-1,26,30]
const DARK="363335"
const TRIM="c1ab83"
const RUST="84432b"
const STEEL="696969"
const GLASS="344e51"

static func add_lot(arena,zone):
	if LOT[zone]<0:return
	var d=arena.get_meta("district")
	var id=d.lot
	var p=d.lot_spot
	d.structure(arena,p,3,d.lot_sign if d.lot_sign else SIGNS[id],PAINT[id],d.lot_yaw)
	var house=d.buildings[-1]
	house[4]["outpost"]=id
	# A small nameplate on the back parapet is readable from the far side.
	var board=house[1].get_child(0).duplicate()
	house[1].add_child(board)
	board.position=Vector3(0,3.12,-3.066)
	board.rotation.y=PI

static func dress(g,wall,roof,id):
	var color=PAINT[id]
	wall.box(Vector3(0,1.47,-2.793),Vector3(7.26,2.49,.087),color)
	roof.box(Vector3(0,2.872,0),Vector3(7.89,.206,5.98),DARK)
	roof.box(Vector3(0,3.12,-2.93),Vector3(4.23,.86,.217),DARK)
	for side in [-1,1]:
		roof.box(Vector3(side*3.84,3.,0),Vector3(.15,.39,5.92),TRIM)
		wall.box(Vector3(side*3.69,1.49,0),Vector3(.19,2.65,5.65),color)
		wall.box(Vector3(2.23*side,1.786,-2.875),Vector3(1.89,1.17,.121),DARK)
		for j in 6:
			var pane=Vector3(side*(1.66+j%3*.563),1.55+floorf(j/3.)*.466,-2.944)
			wall.box(pane,Vector3(.518,.426,.043),"466267" if (j+id)%4 else "2a383b")
		wall.box(Vector3(side*2.23,1.184,-2.966),Vector3(2.082,.097,.229),TRIM)
		wall.box(Vector3(side*2.23,2.419,-2.987),Vector3(2.119,.119,.39),STEEL)
		if side>0:
			for j in 2:wall.box(Vector3(2.235,1.574+j*.407,-3.057),Vector3(2.09,.162,.065),"8e6640",Vector3(0,0,.25-j*.43))
		wall.rod(Vector3(side*3.51,.23,-2.911),Vector3(side*3.51,2.764,-2.911),.091,STEEL)
		for j in 4:wall.box(Vector3(side*3.51,.32+j*.672,-2.924),Vector3(.219,.076,.226),RUST)
		wall.box(Vector3(.412*side,1.39,-2.924),Vector3(.789,1.563,.156),"72695c")
		for j in 6:wall.box(Vector3(.412*side,1.71+j*.056,-3.013),Vector3(.602,.025,.04),DARK)
		for n in 3:
			wall.box(Vector3(3.804*side,1.74,(n-1)*1.62),Vector3(.07,1.03,1.33),DARK)
			for j in 3:wall.box(Vector3(3.847*side,1.74,(n-1)*1.62+(j-1)*.414),Vector3(.065,.87,.368),GLASS if (j+n)%4 else "646864")
		for x in [-1.249,-3.58]:
			wall.box(Vector3(x*side,1.446,2.802),Vector3(.18,2.9,.238),TRIM)
		roof.box(Vector3(0,3.04,side*2.92),Vector3(7.87,.209,.22),color)
		for j in 13:
			var k=Vector3(side*(.17+fmod(j*1.21,3.37)),2.99,sin(7.33*j)*2.57)
			roof.box(k,Vector3(.25,.016,.048+j%3*.041),RUST,Vector3(0,j,0))
	match id:
		0:
			for s in [-1,1]:
				roof.box(Vector3(0,3.244,s*2.91),Vector3(7.83,.11,.23),"e3c594")
				for i in 8:
					roof.box(Vector3((i+.5)*s*.465,2.626,3.394),Vector3(.451,.083,.931),"b54a31" if i%2 else "d6bd8e",Vector3(.255,0,0))
					roof.box(Vector3((i+.5)*s*.465,2.43,3.83),Vector3(.45,.166,.063),"9d432d" if i%2 else "bfa77e")
				for z in [-1.7,.11,1.86]:
					g.solid(Vector3(s*2.54,.54,z),Vector3(.92,.89,.32),"943d33",.87)
					g.box(Vector3(s*2.53,.35,z+.31),Vector3(.94,.21,.51),"ae4934")
					g.rod(Vector3(s*1.91,.08,z+.48),Vector3(s*1.91,.82,z+.48),.063,STEEL)
					g.box(Vector3(s*1.91,.821,z+.48),Vector3(.72,.077,.81),TRIM)
					g.rod(Vector3(s*1.96,.88,z+.48),Vector3(s*1.96,1.07,z+.48),.064,"a74226",.63)
			roof.box(Vector3(-1.92,3.27,.14),Vector3(1.42,.66,1.41),STEEL)
			for i in 7:roof.box(Vector3(-2.45+i*.177,3.63,.14),Vector3(.084,.04,1.09),DARK)
			for i in 2:
				roof.rod(Vector3(2.+i*.68,2.94,.71),Vector3(2.+i*.68,3.93,.71),.207,STEEL)
				roof.solid(Vector3(2.+i*.68,3.99,.71),Vector3(.72,.224,.72),TRIM,.32)
		1:
			for s in [-1,1]:
				for i in 11:
					wall.box(Vector3(s*2.413,.374+.203*i,2.891),Vector3(2.113,.185,.085),color if i!=5 else "d6ab61")
				for j in 3:
					wall.box(Vector3(s*2.413+(j-1)*.612,1.79,2.949),Vector3(.48,.326,.057),DARK)
					g.box(Vector3(2.22*s,1.69,-1.97+j*.57),Vector3(.288,.606,.435),"be952e")
					g.box(Vector3(2.22*s,1.64,-1.97+j*.57),Vector3(.306,.075,.452),"e4d39d")
				for j in 2:
					g.rod(Vector3(s*2.42,.72,.93+j*.85),Vector3(s*2.42,1.61,.93+j*.85),.235,"ae3520")
					g.rod(Vector3(s*2.42,1.61,.93+j*.85),Vector3(s*2.42,1.77,.93+j*.85),.077,DARK)
				roof.rod(Vector3(s*.45,3.21,-2.51),Vector3(s*.45,3.21,2.49),.078,STEEL)
			for j in 12:roof.rod(Vector3(-.49,3.214,j*.421-2.31),Vector3(.49,3.214,j*.421-2.31),.054,TRIM)
			roof.solid(Vector3(2.44,3.65,-.8),Vector3(1.76,1.51,1.76),color,1.,Vector3.ZERO,12)
			for j in 3:roof.solid(Vector3(2.44,3.17+j*.55,-.8),Vector3(1.82,.107,1.82),TRIM,1.,Vector3.ZERO,12)
			roof.solid(Vector3(2.44,4.45,-.8),Vector3(1.88,.31,1.88),DARK,.53)
		2:
			for s in [-1,1]:
				for j in 10:
					var x=(j-4.5)*.737
					roof.box(Vector3(x,3.46,1.37*s),Vector3(.69,.081,2.89),["51716c","354648","5f7b72","65756d"][(j+int(s+1))%4],Vector3(.324*s,0,0))
					roof.box(Vector3(x-.369,3.48,1.37*s),Vector3(.082,.133,2.94),TRIM,Vector3(.324*s,0,0))
					for k in 2:
						var pos=Vector3(s*(2.65+.38*k),1.06,-2.+j*.425)
						g.solid(pos,Vector3(.39,.315,.39),RUST,1.24)
						for n in 4:
							var end=pos+Vector3(.21*sin(n*1.57),.36+.24*cos(j+n),.18*cos(n*1.57))
							g.rod(pos,end,.093,"65702c" if n%2 else "879547",.04,5)
			roof.box(Vector3(0,3.94,0),Vector3(7.64,.126,.215),color)
		3:
			for j in 3:
				var x=(j-1)*2.46
				roof.box(Vector3(x,3.29,0),Vector3(2.55,.14,5.66),color,Vector3(0,0,.258))
				roof.box(Vector3(x+1.169,3.29,0),Vector3(.121,.71,5.62),GLASS)
				for i in 9:roof.box(Vector3(x,3.38,-2.7+i*.667),Vector3(2.54,.079,.088),TRIM,Vector3(0,0,.258))
			for s in [-1,1]:
				roof.rod(Vector3(s*2.61,3.,-1.65),Vector3(s*2.61,5.27,-1.65),.281,RUST)
				for i in 3:roof.rod(Vector3(s*2.61,4.+i*.49,-1.65),Vector3(s*2.61,4.17+i*.49,-1.65),.298,STEEL)
				g.box(Vector3(2.35*s,1.265,-1.32),Vector3(.647,.661,1.53),color)
				for i in 4:g.rod(Vector3(s*2.36,.63,.45+i*.48),Vector3(s*2.36,1.17,.45+i*.48),.242,STEEL,1.,10)
