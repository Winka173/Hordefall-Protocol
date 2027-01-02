extends RefCounted
# Wall and roof finishes plus room fittings for the regions past Dawn Field.
# Rooms start at 41 and use the same two cabinets as rooms.gd.
const P=preload("res://old/landmark_parts.gd")
const Rooms=preload("res://old/rooms.gd")
const Props=preload("res://old/far_props.gd")
const COATS=["adobe","brine","tile"]
const WALLS={"adobe":["c98d5f","b97a50","d3a273"],"brine":["8d9a96","a29f8f","788b8c"],"tile":["d2b482","c49b70","dcc79c"]}
const ROOFS={"adobe":"a9714b","brine":"6b7775","tile":"b05538"}
const FIRST=41
const KITS=[["keys","bed"],["bar","jukebox"],["rugs","skulls"],["ice","scale"],["loom","floats"],["casks","bottles"],["oven","loaves"],["altar","pews"],["jackets","radio"]]

# Plaster takes the place of pale siding. Trim, glass and signs keep their paint.
static func regrade(g,tint,top,from):
	var base=Color(tint)
	for i in range(from,g.colors.size()):
		var c=g.colors[i]
		var flat=absf(g.normals[i].y)>.62
		if flat!=top:continue
		var lum=c.get_luminance()
		if not top and (lum<.3 or c.s>.5):continue
		if top and lum<.14:continue
		var k=clampf(lum/(.55 if not top else .38),.62,1.3)
		g.colors[i]=c.lerp(Color(base.r*k,base.g*k,base.b*k),.86)

static func coat(w,r,id,kind):
	var tone=int(w.vertices.size()/3+id)%3
	regrade(w,WALLS[kind][tone],false,0)
	regrade(r,ROOFS[kind],true,0)
	var gable=id in [0,1,7,8,24]
	var y=preload("res://old/facades.gd")
	match kind:
		"adobe":
			# Beam ends, thick rounded corners and sand blown against the walls.
			for s in [-1,1]:
				for i in 9:
					var x=-3.2+.8*i
					if s>0 and absf(x)<2.5:continue
					w.rod(Vector3(x,2.56,s*2.72),Vector3(x,2.52,s*3.08),.085,"6e4a30",1.,6)
				for z in [-1,1]:w.solid(Vector3(s*3.58,1.1,z*2.68),Vector3(.62,2.2,.62),Color(WALLS.adobe[tone]).darkened(.06),.72)
				for i in 5:w.solid(Vector3(s*3.8,.1,-2.2+1.1*i),Vector3(.7,.34,1.3),"b0633d" if i%2 else "bf744a",.4,Vector3(0,i,0),7)
				for i in 4:w.box(Vector3(s*3.745,.9+.42*i,-1.5+.9*i),Vector3(.02,.2,.5+.1*(i%2)),"8f5636",Vector3(.1*i,0,0))
			# A line of faded blankets and dried chillies on the front.
			for i in 5:
				w.solid(Vector3(-3.1+.17*i,2.05-.05*(i%2),2.98),Vector3(.12,.62,.12),"a5321f" if i%2 else "8d2a1e",.3,Vector3(PI,0,0),5)
			for i in 12:
				var x=sin(i*2.4+id)*3.3
				var z=cos(i*3.3)*2.3
				r.solid(Vector3(x,y.ridge(id,x,z)+.03,z),Vector3(1.2+.5*sin(i*5.),.09,.9),"b5683f" if i%2 else "c57d50",.7,Vector3(signf(z)*.259 if gable else 0.,0,0),8)
		"brine":
			for s in [-1,1]:
				for i in 10:
					var x=-3.3+.73*i
					if s>0 and absf(x)<1.4:continue
					w.solid(Vector3(x,.24+.1*absf(sin(i*2.7)),s*2.87),Vector3(.72,.5+.2*sin(i*3.),.1),"d9d6c9",.55,Vector3(0,0,.05*sin(i)),6)
				for i in 7:w.solid(Vector3(s*3.76,.25,-2.5+.83*i),Vector3(.1,.55+.2*sin(i*3.),.8),"d9d6c9",.55,Vector3.ZERO,6)
			for i in 16:
				var x=sin(i*2.4+id)*3.35
				var z=cos(i*3.3)*2.5
				r.solid(Vector3(x,y.ridge(id,x,z)+.03,z),Vector3(1.1+.5*sin(i*5.),.07,.8),"d3d2c8" if i%3 else "b9bdb6",.72,Vector3(signf(z)*.259 if gable else 0.,0,0),8)
			# Fishing net thrown over one corner to hold the sheets down.
			for i in 9:
				var x=1.2+.3*i
				P.tube(r,[Vector3(x,y.ridge(id,x,.2)+.1,.2),Vector3(x,y.ridge(id,x,1.6)+.1,1.6),Vector3(x,y.ridge(id,x,2.8)+.08,2.95),Vector3(x+.05,2.2,3.1)],.016,"4d7466",3)
			for j in 6:
				var z=.3+.5*j
				P.tube(r,[Vector3(1.2,y.ridge(id,1.2,z)+.11,z),Vector3(3.7,y.ridge(id,3.7,z)+.11,z)],.016,"4d7466",3)
			for i in 4:r.solid(Vector3(1.5+.6*i,2.16,3.12),Vector3(.22,.22,.22),"d9702c" if i%2 else "d8c891",.75,Vector3.ZERO,7)
		"tile":
			if gable:
				for s in [-1,1]:
					for i in 19:
						var x=-3.78+.42*i
						r.rod(Vector3(x,3.7,.1*s),Vector3(x,2.93,3.08*s),.1,Color("b4573a").lightened(.05*((i*3+s)%4)-.08),1.,5)
					for j in 5:r.box(Vector3(0,3.64-.165*j,(.55+.57*j)*s),Vector3(7.7,.045,.05),"7f3d29",Vector3(.259*s,0,0))
				r.rod(Vector3(-3.95,3.8,0),Vector3(3.95,3.8,0),.15,"9d4a31",1.,7)
			for s in [-1,1]:
				for z in [-1,1]:
					for j in 7:w.box(Vector3(s*3.62,.45+.36*j,z*2.7),Vector3(.3+.12*(j%2),.32,.34+.1*((j+1)%2)),["c9b48b","b79f76","d3c29c"][(j+z)%3])
				# Shutters folded back beside the front windows.
				for x in [1.27,3.38]:
					w.box(Vector3(s*x,1.8,2.99),Vector3(.3,1.2,.06),"4f6f60",Vector3(0,.12*s,0))
					for j in 6:w.box(Vector3(s*x,1.36+.18*j,3.03),Vector3(.26,.03,.03),"3d584c",Vector3(0,.12*s,0))
				w.box(Vector3(s*2.32,1.13,3.12),Vector3(1.5,.22,.26),"9c5236")
				for j in 6:w.solid(Vector3(s*2.32-.6+.24*j,1.33,3.12),Vector3(.24,.26,.24),"5d7237" if j%2 else ("a8475a" if s>0 else "d9b04a"),.5,Vector3(0,j,0),6)
			for i in 26:
				var t=i/25.
				w.solid(Vector3(3.76,.3+2.5*t,-2.3+1.9*absf(sin(i*1.9))*(1.-.4*t)),Vector3(.14,.36,.4),["4b5f2e","5d7237","3d5028"][i%3],.5,Vector3(.2,i,.2),6)

static func dress(g,id):
	var original=g.frame
	var n=id-FIRST
	var warm=n<3
	# Clay tiles, salt-bleached boards or worn flagstones.
	for i in 8:
		for j in 5:
			var pick=(i*7+j*11+id)%5
			var tint=(["a4583a","b56b47","96503a"] if warm else (["7f8a84","8f9689","727d79"] if n in [3,4,8] else ["b59d74","a48d67","c2ab82"]))[mini(pick,2)]
			g.box(Vector3((i-3.5)*.855,.076,(j-2)*1.04),Vector3(.843,.021,1.026),tint)
	if warm:
		for i in 5:g.box(Vector3(0,.092,-.6+.36*i),Vector3(2.5,.014,.35),["b0432a","d9b98a","2f6a6c","d9b98a","b0432a"][i],Vector3(0,.04,0))
	elif n<5 or n==8:
		for i in 9:P.scab(g,Vector3(sin(i*2.4)*1.7,.093,cos(i*1.9)*1.5),.6,.24,"d3d6cd",i,i)
	else:g.box(Vector3(0,.092,.3),Vector3(1.1,.014,3.4),"7a2f35",Vector3(0,.02,0))
	for s in [-1,1]:
		g.frame=original*Transform3D(Basis(Vector3.UP,-s*PI*.5),Vector3(2.77*s,0,-1.26))
		fit(g,KITS[n][int(s>0)],id)
		g.frame=original
	for i in 7:
		var p=Vector3(sin(id+i*4.)*1.66,.111,cos(i*.51+id)*1.56)
		g.box(p,Vector3(.14,.022,.07),["8a5636","c9bfa3","5a4330"][i%3],Vector3(0,i*1.1,0))

static func fit(g,kit,id):
	match kit:
		"keys":
			Rooms.bench(g,"7a4530")
			g.box(Vector3(0,1.75,-.36),Vector3(1.5,.95,.08),"6e4a30")
			for i in 12:
				g.box(Vector3(-.58+.23*(i%6),2.-.4*(i/6),-.29),Vector3(.17,.26,.04),"3a2a20")
				if i%5:g.box(Vector3(-.58+.23*(i%6),1.96-.4*(i/6),-.26),Vector3(.05,.14,.02),"d9a13f")
			g.solid(Vector3(.5,1.05,.1),Vector3(.22,.14,.22),"d9a13f",.5)
			g.box(Vector3(-.4,1.,.05),Vector3(.5,.04,.36),"d9cba7",Vector3(0,.2,0))
		"bar":
			Rooms.bench(g,"5a3527")
			g.box(Vector3(0,1.72,-.38),Vector3(1.7,1.3,.06),"587478")
			for j in 2:
				g.box(Vector3(0,1.3+.5*j,-.25),Vector3(1.7,.05,.26),"6e4a30")
				for i in 7:
					if (i+j*2)%5==1:continue
					var q=Vector3(-.7+.23*i,1.47+.5*j,-.25)
					g.solid(q,Vector3(.11,.28,.11),["8a5a2c","3f6a4a","b0432a","c9a45a"][(i+j)%4],.8,Vector3.ZERO,7)
					g.rod(q+Vector3(0,.13,0),q+Vector3(0,.24,0),.026,"d9cba7",1.,5)
			for i in 3:g.solid(Vector3(-.5+.45*i,1.05,.2),Vector3(.12,.16,.12),"a9c0bd",1.15,Vector3.ZERO,7)
		"jukebox":
			g.solid(Vector3(0,.8,0),Vector3(1.05,1.45,.7),"8a3426",.95)
			g.rod(Vector3(0,1.42,-.34),Vector3(0,1.42,.34),.5,"8a3426",1.,14)
			P.ring(g,Vector3(0,1.42,.36),.44,.06,"ffcf6a",12,Vector3.BACK,0.,PI,6)
			for s in [-1,1]:g.box(Vector3(.44*s,.86,.37),Vector3(.1,1.1,.06),"ffcf6a" if s<0 else "4f8a83")
			for i in 5:g.box(Vector3(0,.4+.12*i,.37),Vector3(.62,.05,.04),"3a2420")
			g.box(Vector3(0,1.32,.37),Vector3(.62,.34,.03),"d9cba7")
		"rugs":
			for i in 5:g.box(Vector3(.02*sin(i*3.),.16+.19*i,0),Vector3(1.6,.17,.8),["b0432a","d9b98a","2f6a6c","c9783a","6d2f3a"][i],Vector3(0,.03*sin(i*4.),0))
			for i in 3:
				g.box(Vector3(-.52+.52*i,1.72,-.36),Vector3(.46,1.05,.05),["2f6a6c","b0432a","d9b98a"][i])
				for k in 3:g.box(Vector3(-.52+.52*i,1.4+.3*k,-.325),Vector3(.44,.07,.02),["d9b98a","2a201c","b0432a"][(i+k)%3])
			g.rod(Vector3(-.85,2.27,-.36),Vector3(.85,2.27,-.36),.04,"6e4a30")
		"skulls":
			Rooms.bench(g,"6e4a30")
			for v in [[-.45,1.2,.05,1.],[.42,1.9,-.33,.85]]:
				var k=v[3]
				var q=Vector3(v[0],v[1],v[2])
				g.solid(q,Vector3(.36,.34,.3)*k,"d9ccab",.7)
				g.solid(q+Vector3(0,-.17,.14)*k,Vector3(.2,.3,.22)*k,"cdbf9b",.7)
				for s in [-1,1]:P.tube(g,[q+Vector3(.15*s,.1,0)*k,q+Vector3(.42*s,.16,0)*k,q+Vector3(.55*s,.42,.05)*k],.04*k,"a6946c",5)
			for i in 4:g.loft([[1.,.16,.16,.1],[1.12,.26,.26,.1],[1.28,.12,.12,.1]].map(func(v):return [v[0],v[1],v[2],v[3],.05+.22*i]),["b8653f","2f6a6c","d9b98a","8d3a28"][i],8)
			g.box(Vector3(-.3,1.8,-.4),Vector3(.7,.7,.04),"b0432a",Vector3(0,0,.785))
		"ice":
			g.box(Vector3(0,.3,0),Vector3(1.8,.5,.88),"5d6a68")
			for v in [[-.5,.74,.0],[.05,.74,.05],[.58,.74,-.05],[-.22,1.12,0.],[.34,1.12,.02]]:g.solid(Vector3(v[0],v[1],v[2]),Vector3(.5,.36,.62),"b9d3d8" if v[1]<1. else "cfe2e4",.94,Vector3(0,.06*v[0],0),4)
			g.rod(Vector3(-.8,2.1,-.1),Vector3(.8,2.1,-.1),.04,P.CAST)
			for i in 4:
				g.rod(Vector3(-.6+.4*i,2.1,-.1),Vector3(-.6+.4*i,1.92,-.1),.015,P.CHROME,1.,4)
				g.solid(Vector3(-.6+.4*i,1.66,-.1),Vector3(.17,.55,.09),"8fa3a5",.35,Vector3(PI,0,0),6)
		"scale":
			Rooms.bench(g,"5d6a68")
			g.box(Vector3(-.4,1.08,0),Vector3(.55,.2,.5),"3f6a78")
			g.rod(Vector3(-.4,1.15,-.1),Vector3(-.4,1.75,-.1),.05,P.CAST)
			g.rod(Vector3(-.4,1.72,-.06),Vector3(-.4,1.72,.02),.24,"d9d2bb",1.,12)
			g.box(Vector3(-.35,1.76,.03),Vector3(.18,.025,.02),"b0432a",Vector3(0,0,.7))
			Props.P.crate(g,Vector3(.4,.98,0),Vector3(.7,.3,.5),"4f7f96")
			for i in 5:g.solid(Vector3(.18+.11*i,1.32,0),Vector3(.09,.08,.42),"9fb0b0",.5,Vector3(0,.2*sin(i*2.),0),6)
		"loom":
			for s in [-1,1]:g.rod(Vector3(.8*s,0,0),Vector3(.8*s,2.1,0),.06,P.WOOD)
			for y in [.5,2.05]:g.rod(Vector3(-.85,y,0),Vector3(.85,y,0),.05,P.WOOD)
			for i in 12:g.rod(Vector3(-.75+.136*i,2.05,0),Vector3(-.7+.13*i,.45+.2*sin(i*2.),.1),.014,"5c8272",1.,3)
			for j in 8:g.rod(Vector3(-.76,1.9-.17*j,.01*j),Vector3(.74,1.86-.17*j,.01*j),.013,"5c8272",1.,3)
			g.solid(Vector3(.1,.24,.1),Vector3(1.3,.46,.7),"4d7466",.6)
			for i in 4:g.solid(Vector3(-.4+.3*i,.5,.2),Vector3(.18,.18,.18),"d9702c",.75,Vector3.ZERO,7)
		"floats":
			g.box(Vector3(0,1.2,-.38),Vector3(1.75,2.2,.08),"6a5a44")
			for i in 14:
				var q=Vector3(-.7+.35*(i%5),.5+.55*(i/5)+.1*(i%2),-.12+.1*(i%2))
				g.solid(q,Vector3(.3,.32,.3),["d9702c","d8c891","3f6a78","b0432a"][i%4],.8,Vector3.ZERO,8)
				g.rod(q+Vector3(0,.14,0),q+Vector3(.02,.3,-.1),.015,"b5a071",1.,3)
			P.ring(g,Vector3(-.4,2.05,-.28),.24,.05,"b5a071",11,Vector3.BACK)
			P.ring(g,Vector3(.4,2.05,-.28),.24,.05,"c9b989",11,Vector3.BACK)
		"casks":
			for v in [[-.46,.48,0],[.46,.48,0],[0,1.3,0]]:Props.cask(g,Vector3(v[0],v[1],v[2]-.1),.46)
			g.solid(Vector3(.46,.09,.34),Vector3(.34,.1,.2),"5a2030",.8,Vector3.ZERO,7)
		"bottles":
			g.box(Vector3(0,1.1,-.38),Vector3(1.75,2.05,.08),"4a3628")
			for j in 5:
				g.box(Vector3(0,.2+.42*j,-.1),Vector3(1.75,.05,.55),"6b472e")
				for i in 7:
					if (i*3+j*5)%7==2:continue
					g.rod(Vector3(-.72+.24*i,.32+.42*j,-.34),Vector3(-.72+.24*i,.32+.42*j,.1),.075,"2c4a35" if (i+j)%3 else "4a2030",1.,7)
					g.rod(Vector3(-.72+.24*i,.32+.42*j,.1),Vector3(-.72+.24*i,.32+.42*j,.26),.03,"8a3426",1.,5)
		"oven":
			g.solid(Vector3(0,.5,0),Vector3(1.8,1.,.9),"a48d67",1.,Vector3.ZERO,4)
			g.solid(Vector3(0,1.32,-.04),Vector3(1.6,.85,.84),"b56b47",.55)
			for i in 9:
				var a=PI*i/8.
				g.box(Vector3(-.42*cos(a),1.05+.4*sin(a),.42),Vector3(.16,.12,.12),"8f4a31",Vector3(0,0,PI*.5-a))
			g.box(Vector3(0,1.18,.4),Vector3(.68,.4,.04),"1c1512")
			for i in 4:g.solid(Vector3(-.2+.13*i,1.04,.42),Vector3(.1,.07,.06),"ff8a3a" if i%2 else "8a3420",.6,Vector3.ZERO,5)
			g.box(Vector3(.45,1.95,-.2),Vector3(.36,.6,.36),"8f4a31")
		"loaves":
			g.box(Vector3(0,1.1,-.38),Vector3(1.75,2.05,.08),"6b472e")
			for j in 4:
				g.box(Vector3(0,.32+.5*j,-.05),Vector3(1.75,.05,.62),"9c7a4e")
				for i in 5:
					if (i+j*2)%4==3:continue
					g.solid(Vector3(-.66+.33*i,.42+.5*j,0),Vector3(.26,.16,.42),"b57f42" if (i+j)%3 else "6f7a4a",.7,Vector3(0,.1*sin(i*3.),0),8)
		"altar":
			g.box(Vector3(0,.52,0),Vector3(1.6,.96,.72),"cdbb92")
			g.box(Vector3(0,1.03,0),Vector3(1.8,.09,.88),"d8c9a2")
			g.box(Vector3(0,1.085,.1),Vector3(.62,.02,.9),"efe6cf")
			g.box(Vector3(0,.72,.45),Vector3(.62,.72,.02),"7a2f35")
			g.box(Vector3(0,1.72,-.3),Vector3(.09,1.2,.08),"6b472e")
			g.box(Vector3(0,1.92,-.3),Vector3(.6,.09,.08),"6b472e")
			for i in 8:
				var x=-.75+.21*i
				if absf(x)<.2:continue
				g.solid(Vector3(x,1.18+.04*(i%3),0),Vector3(.08,.2+.08*(i%3),.08),"e4dcc4",.95,Vector3.ZERO,6)
				if i%3:g.solid(Vector3(x,1.34+.08*(i%3),0),Vector3(.05,.1,.05),"ffcf6a",.1,Vector3.ZERO,5)
		"pews":
			for z in [-.25,.22]:
				g.box(Vector3(0,.46,z),Vector3(1.75,.07,.34),"7a5335")
				g.box(Vector3(0,.82,z-.17),Vector3(1.75,.62,.06),"6b472e",Vector3(-.1,0,0))
				for s in [-1,1]:g.box(Vector3(.85*s,.55,z-.02),Vector3(.07,1.05,.42),"5a3b27")
			for i in 3:g.box(Vector3(-.5+.5*i,.52,.22),Vector3(.18,.05,.24),"7a2f35" if i%2 else "2f3f52",Vector3(0,.3*sin(i*3.),0))
			g.solid(Vector3(.3,.58,-.22),Vector3(.9,.14,.32),"6d6a58",.7,Vector3(0,.1,0))
		"jackets":
			g.rod(Vector3(-.85,2.05,-.1),Vector3(.85,2.05,-.1),.035,P.CHROME)
			for s in [-1,1]:g.rod(Vector3(.8*s,0,-.1),Vector3(.8*s,2.05,-.1),.04,P.CAST)
			for i in 5:
				g.solid(Vector3(-.6+.3*i,1.55,-.1),Vector3(.24,.8,.42),"d9702c" if i!=2 else "c9b23f",.8,Vector3(0,.1*sin(i*3.),0))
				g.box(Vector3(-.6+.3*i,1.55,.115),Vector3(.2,.07,.02),"e2dfd2")
			for i in 4:g.box(Vector3(-.6+.4*i,.14,.1),Vector3(.26,.26,.5),"26232a")
			P.ring(g,Vector3(0,.75,.1),.3,.075,"d6cfba",14,Vector3.BACK)
			for i in 4:g.box(Vector3(.3*cos(i*PI*.5),.75+.3*sin(i*PI*.5),.1),Vector3(.17,.17,.17),"b0432a")
		_:Rooms.fit(g,kit,20)
