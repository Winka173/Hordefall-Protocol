extends RefCounted
# Street furniture, plants and skylines for the regions past Dawn Field.
# Same contract as street_props: draw into one mesh, return [x, z, w, d] strips.
const P=preload("res://old/landmark_parts.gd")
const Geo=preload("res://old/geometry.gd")
const NATURAL=["saguaro","agave","hoodoo","skull","tumble","adobe","saltpan","saltheap","whale","marram","driftwood","pier","vines","cypress","olive","drystone","fountain","tide"]
const BUILT=["trailer","neon","stocktank","jerky","lighthouse","nets","pots","buoy","casks","handcart","arbour","urns","shrine"]
const VISTA=["mesa","coast","terraces"]
# Half width and half depth kept free on the strip beside the bypass.
const ROOM={"trailer":[3.1,1.4],"stocktank":[1.6,1.5],"hoodoo":[1.7,1.5],"adobe":[2.2,.5],"saltpan":[2.6,1.9],"whale":[3.,1.5],"pots":[1.4,.9],"nets":[2.2,.8],"vines":[2.6,1.4],"casks":[1.7,1.],"drystone":[2.2,.5],"arbour":[2.3,1.5],"buoy":[1.5,1.2],"handcart":[1.7,1.],"driftwood":[1.9,.8],"marram":[1.9,1.4],"saltheap":[1.7,1.4],"skull":[1.6,1.]}

static func has(kind):return kind in NATURAL or kind in BUILT

static func place(arena,hard,kind,p,yaw,args):
	var g=arena.stock if kind in NATURAL else hard
	g.at(Vector3(p.x,0,p.y),yaw)
	for v in draw(g,kind,args,p.x*1.7+p.y):arena.walls.append([p+Vector2(v[0],v[1]).rotated(-yaw),yaw,Vector2(v[2],v[3])*.5])
	if kind=="neon":sign_text(arena,g,args[0])
	if kind=="lighthouse" and arena.night:beacon(arena,g)
	g.at()

static func sign_text(arena,g,text):
	for i in text.length():
		var label=Label3D.new()
		arena.add_child(label)
		label.font=preload("res://old/BarlowCondensed-ExtraBold.ttf")
		label.font_size=84
		label.pixel_size=.0098
		label.modulate=Color("ffd98a" if i!=text.length()-1 else "7d5b45")
		label.text=text[i]
		label.transform=g.frame*Transform3D(Basis.IDENTITY,Vector3(-.02,5.0-.6*i,.22))

static func beacon(arena,g):
	var lamp=SpotLight3D.new()
	arena.add_child(lamp)
	lamp.transform=g.frame*Transform3D(Basis.from_euler(Vector3(-.42,-2.5,0)),Vector3(0,7.3,0))
	lamp.spot_range=34.
	lamp.spot_angle=17.
	lamp.light_energy=6.
	lamp.light_color=Color("ffe6b0")
	var halo=OmniLight3D.new()
	arena.add_child(halo)
	halo.position=g.frame*Vector3(0,7.2,1.)
	halo.omni_range=7.
	halo.light_energy=2.2
	halo.light_color=Color("ffd999")

static func draw(g,kind,args,n):
	var opt=args[0] if args else null
	match kind:
		"saguaro":return saguaro(g,opt if opt else 3.4,n,true)
		"agave":
			for i in 13:
				var a=i*2.4+n
				var lean=.35+.05*i
				var long=.62+.22*sin(i*1.7)
				var tip=Vector3(cos(a)*sin(lean),cos(lean),sin(a)*sin(lean))*long
				g.solid(tip*.5,Vector3(.17,long,.07),["6f7f55","86905e","5b6c4a"][i%3],.06,Vector3(sin(a)*lean,-a+PI*.5,-cos(a)*lean)*Vector3(1,0,1),5)
			if int(absf(n)*3.)%2==0:
				g.rod(Vector3(0,.1,0),Vector3(.14,2.1,.05),.035,"8d7a4c",.6,5)
				for k in 5:g.solid(Vector3(.09+.01*k,1.5+.14*k,.04),Vector3(.5-.08*k,.07,.36-.05*k),"c79a4a",.5,Vector3(.1,k,.1),6)
		"hoodoo":
			var k=opt if opt else 1.
			return hoodoo(g,k,n,9)
		"skull":
			# A steer picked clean, half under the drift.
			var bone="d9ccab"
			g.solid(Vector3(0,.03,.1),Vector3(2.6,.08,1.5),"a65e39",.6,Vector3(0,n,0),9)
			g.solid(Vector3(-1.,.26,.1),Vector3(.44,.36,.4),bone,.7,Vector3(0,.3,.2))
			g.solid(Vector3(-1.32,.16,.02),Vector3(.5,.24,.24),bone,.6,Vector3(0,.3,.25),6)
			for s in [-1,1]:
				g.solid(Vector3(-1.1,.33,.1+.17*s),Vector3(.11,.1,.05),"2a201c",.8,Vector3.ZERO,6)
				P.tube(g,[Vector3(-.9,.4,.1+.18*s),Vector3(-.88,.5,.1+.5*s),Vector3(-1.02,.78,.1+.66*s)],.045,"b7a67d",5)
			for i in 6:
				for s in [-1,1]:P.tube(g,[Vector3(-.5+.27*i,.1,.1),Vector3(-.46+.27*i,.46-.04*i,.1+.34*s),Vector3(-.42+.27*i,.12,.1+.52*s)],.032,bone,4)
			g.rod(Vector3(-.7,.16,.1),Vector3(1.35,.06,.12),.06,bone,.5,6)
			return [[-.1,.1,2.2,.8]]
		"tumble":
			for j in 3:
				var c=Vector3([-.5,.35,.75][j],[.36,.28,.2][j],[.1,-.25,.5][j])
				for i in 7:P.ring(g,c,c.y*.98,.013,["8a6a3f","a5814b","6e5434"][(i+j)%3],8,Vector3(sin(i*2.1+n),cos(i*1.3),sin(i*3.3+j)).normalized(),0.,TAU,3)
		"adobe":
			# Broken yard wall: plaster gone, mud bricks and a cap of tiles.
			for i in 8:
				var h=.95+.35*sin(i*1.3+n)-.4*float(i==5)
				g.box(Vector3(i*.52-1.82,h*.5,0),Vector3(.53,h,.36),["c08a5e","b57d52","c9966a"][i%3])
				if i%3!=1:g.box(Vector3(i*.52-1.82,h+.05,0),Vector3(.5,.1,.5),"a34e30",Vector3(.05,0,.06*sin(i*3.)))
				if i%3==1:
					for k in 3:g.box(Vector3(i*.52-1.82,.2+.24*k,.185),Vector3(.44,.17,.03),"8a5636")
			for i in 5:g.box(Vector3(.9+.3*sin(i*3.),.08,.45+.12*i),Vector3(.32,.15,.2),"8f5c3b",Vector3(.1*i,i,.2))
			return [[0,0,4.2,.42]]
		"trailer":return trailer(g,opt if opt else "a9aca5")
		"neon":
			g.box(Vector3(0,.18,0),Vector3(1.5,.36,.9),"a5714d")
			for x in [-.34,.34]:g.rod(Vector3(x,.2,-.1),Vector3(x,5.9,-.1),.08,P.CAST,1.,7)
			var count=5
			for i in count:g.box(Vector3(0,5.0-.6*i,0),Vector3(1.,.56,.3),"2f6a6c" if i%2 else "28585c",Vector3(0,0,.05*sin(i*3.+n) if i==4 else 0.))
			for i in 9:
				g.solid(Vector3(-.58,5.2-.33*i,.05),Vector3(.1,.1,.1),"ffcf6a" if i%4 else "4a3a30",.8,Vector3.ZERO,6)
				g.solid(Vector3(.58,5.2-.33*i,.05),Vector3(.1,.1,.1),"ffcf6a" if i%3 else "4a3a30",.8,Vector3.ZERO,6)
			# Arrow swooping back towards the yard.
			var arc=[]
			for i in 8:
				var a=PI*.95-i*.36
				arc.append(Vector3(.35+1.15*cos(a),5.35+.95*sin(a),0))
			for i in 7:g.box((arc[i]+arc[i+1])*.5,Vector3(arc[i].distance_to(arc[i+1])+.04,.3,.2),"c4462c",Vector3(0,0,atan2(arc[i+1].y-arc[i].y,arc[i+1].x-arc[i].x)))
			for i in 7:g.solid((arc[i]+arc[i+1])*.5+Vector3(0,0,.13),Vector3(.12,.12,.05),"ffe39a" if i!=2 else "4a3a30",.8,Vector3.ZERO,6)
			g.solid(Vector3(1.55,4.95,0),Vector3(.75,.7,.2),"c4462c",.05,Vector3(0,0,PI+.25),4)
			for i in 4:P.scab(g,Vector3(.2*sin(i*3.),3.1+.7*i,.156),.5,.16,P.RUST,i)
			return [[0,-.05,1.1,.7]]
		"stocktank":
			g.solid(Vector3(0,.95,0),Vector3(2.7,1.9,2.7),"8c5236",1.,Vector3.ZERO,16)
			g.solid(Vector3(0,1.98,0),Vector3(2.76,.18,2.76),"6d4231",.3,Vector3.ZERO,16)
			for y in [.08,.68,1.28,1.86]:g.solid(Vector3(0,y,0),Vector3(2.77,.06,2.77),"5a3427",1.,Vector3.ZERO,16)
			for i in 16:g.rod(Vector3(cos(i*TAU/16.)*1.37,.98,sin(i*TAU/16.)*1.37),Vector3(cos(i*TAU/16.)*1.41,.98,sin(i*TAU/16.)*1.41),.045,"4c2d22",1.,5)
			P.ladder(g,Vector3(.5,0,1.7),Vector3(.5,2.2,1.32),.42,8,P.WARN)
			g.box(Vector3(-.45,1.2,1.38),Vector3(.8,.5,.03),"d2c49c")
			P.tube(g,[Vector3(-1.2,.35,.6),Vector3(-1.7,.35,.8),Vector3(-1.7,.05,.8)],.08,P.CAST)
			P.ring(g,Vector3(-1.55,.55,.75),.16,.03,"b0432a",9)
			g.solid(Vector3(-1.6,.014,1.0),Vector3(1.5,.014,1.2),"1d191a",.8,Vector3(0,n,0),9)
			return [[0,0,2.5,2.5]]
		"jerky":
			# Meat racks beside the road. Nobody asks what kind.
			for x in [-1.1,1.1]:
				for s in [-1,1]:g.rod(Vector3(x,0,.45*s),Vector3(x,1.75,-.06*s),.045,P.WOOD)
			for y in [1.2,1.66]:g.rod(Vector3(-1.25,y,0),Vector3(1.25,y,0),.03,P.WOOD)
			for i in 11:g.box(Vector3(-1.02+.2*i,1.4 if i%2 else .95,.03),Vector3(.13,.42+.08*sin(i*3.),.03),"6d2f24" if i%3 else "843b2a",Vector3(.05,0,.07*sin(i*2.)))
			g.solid(Vector3(0,.05,0),Vector3(.8,.08,.5),P.SOOT,.7)
			return [[0,0,2.4,.7]]
		"saltpan":
			# Shallow pans raked into windrows, crusted at the rims.
			for s in [-1,1]:
				g.box(Vector3(0,.07,1.65*s),Vector3(4.9,.16,.2),"7d6a4e")
				g.box(Vector3(2.4*s,.07,0),Vector3(.2,.16,3.4),"7d6a4e")
			g.box(Vector3(0,.07,0),Vector3(.16,.15,3.3),"8b7658")
			g.box(Vector3(-1.2,.02,0),Vector3(2.2,.03,3.1),"8fa9a5")
			g.box(Vector3(1.2,.03,0),Vector3(2.2,.03,3.1),"c9c6b8")
			for i in 5:g.solid(Vector3(.42+.38*i,.08,0),Vector3(.26,.14,2.7),"e2dfd2",.3,Vector3.ZERO,6)
			for i in 9:P.scab(g,Vector3(-1.2+.9*sin(i*2.4),.04,1.3*cos(i*1.7)),.5,.3,"dedbce",i,i)
			g.solid(Vector3(-1.6,.24,-.9),Vector3(.95,.46,.85),"e6e3d8",.25,Vector3(0,n,0),9)
			g.rod(Vector3(.6,.12,1.),Vector3(1.9,.7,-.3),.025,P.WOOD,1.,5)
			g.box(Vector3(.58,.12,1.02),Vector3(.62,.06,.07),P.WOOD,Vector3(0,.7,0))
			return []
		"saltheap":
			var k=opt if opt else 1.
			for v in [[0.,0.,1.],[1.25,.5,.62],[-.9,.75,.5]]:
				var r=v[2]*k
				g.solid(Vector3(v[0]*k,.55*r,v[1]*k),Vector3(2.1*r,1.1*r,2.*r),"dcd8c9",.14,Vector3(0,n+v[0],0),11)
				g.solid(Vector3(v[0]*k+.1*r,.2*r,v[1]*k),Vector3(2.5*r,.4*r,2.3*r),"c6c1b0",.72,Vector3(0,n,0),10)
			for i in 9:P.rock(g,Vector3(cos(i*2.4)*1.35*k,0,sin(i*2.4)*1.2*k),Vector3.ONE*.2,"e4e1d6",i)
			g.rod(Vector3(.55*k,.5*k,.7*k),Vector3(.95*k,1.35*k,1.0*k),.028,P.WOOD,1.,5)
			g.box(Vector3(.5*k,.42*k,.66*k),Vector3(.26,.34,.05),P.CAST,Vector3(.6,.7,0))
			return [[0,.1,2.*k,1.7*k]]
		"whale":
			# Ribs of a stranded whale. The village used them as an arch.
			var bone="c9bfa3"
			for i in 7:
				for s in [-1,1]:
					var last=Vector3(-1.9+.6*i,.0,.95*s)
					var h=1.75-.12*absf(i-2.)*1.3
					for k in 6:
						var a=(k+1)*.29
						var next=Vector3(-1.9+.6*i+.07*k,sin(a)*h,s*cos(a)*(1.02-.03*i))
						g.rod(last,next,.1-.012*k,bone if (i+k)%4 else "a89d80",.9,6)
						last=next
			for i in 9:g.solid(Vector3(-2.1+.55*i,.14,0),Vector3(.32,.28,.34),"b7ac8f",.8,Vector3(0,i*.4,.1),7)
			g.solid(Vector3(-2.9,.34,0),Vector3(1.5,.55,.95),bone,.62,Vector3(0,0,.12),9)
			g.solid(Vector3(-3.65,.2,0),Vector3(1.2,.28,.42),bone,.5,Vector3(0,0,.12),7)
			for i in 8:P.scab(g,Vector3(-1.9+.55*i,.03,1.1*sin(i*2.)),.6,.3,"5d6c45",i,i)
			return [[-2.9,0,1.6,.8],[0,.95,4.,.3],[0,-.95,4.,.3]]
		"marram":
			g.solid(Vector3(0,.16,0),Vector3(3.6,.42,2.6),"cdbf9a",.5,Vector3(0,n,0),10)
			g.solid(Vector3(.3,.32,-.1),Vector3(2.1,.36,1.4),"d8cba8",.35,Vector3(0,n,0),9)
			for i in 26:
				var q=Vector3(sin(i*2.4)*1.35,.2+.18*absf(cos(i*1.3)),cos(i*2.4)*.9)
				g.rod(q,q+Vector3(.28,.62+.2*sin(i*1.7),.09*cos(i)),.02,["8f9660","aaa56c","72804f"][i%3],.3,3)
				g.rod(q,q+Vector3(.1,.55,.2*sin(i)),.018,"9aa06a",.3,3)
		"driftwood":
			for v in [[Vector3(-1.6,.16,.1),Vector3(1.5,.3,-.25),.17],[Vector3(-.6,.1,.6),Vector3(1.1,.14,.35),.1],[Vector3(.3,.26,-.2),Vector3(1.,1.05,-.75),.09],[Vector3(-1.2,.2,.05),Vector3(-1.75,.85,.45),.08],[Vector3(.9,.28,-.2),Vector3(1.7,.72,.1),.07]]:g.rod(v[0],v[1],v[2],"a89c86",.55,7)
			for i in 6:P.scab(g,Vector3(sin(i*2.4)*1.4,.02,cos(i*2.4)*.7),.7,.24,"4f5a34",i,i)
			g.solid(Vector3(-.9,.12,.85),Vector3(.26,.24,.26),"c96a35",.8,Vector3.ZERO,7)
			return [[0,0,2.8,.7]]
		"tide":
			# A pool left by the last tide: dark water, foam rim and weed.
			var r=opt if opt else 1.5
			P.stain(g,Vector3.ZERO,Vector2(r*2.5,r*1.9),"8f8a74",n)
			P.stain(g,Vector3(0,.016,0),Vector2(r*2.05,r*1.5),"3f6468",n+1.)
			P.stain(g,Vector3(.15*r,.03,-.1*r),Vector2(r*1.15,r*.7),"557f82",n+2.)
			for i in 9:P.scab(g,Vector3(cos(i*2.4+n)*r*.98,.045,sin(i*2.4+n)*r*.72),.45,.13,"d9dccf",i,i*2.4+n)
			for i in 5:P.rock(g,Vector3(cos(i*1.9)*r,0,sin(i*1.9)*r*.75),Vector3(.3,.2,.26),"5d5f58",i)
		"pier":
			# Runs along local Z. The far planks have gone with the last storm.
			var length=opt if opt else 6.
			for z in int(length*2.4):
				var y=z*.415-length*.5
				var gone=z>int(length*1.9) and z%3!=0 or z%11==7
				if gone:continue
				g.box(Vector3(.04*sin(z*3.),.2+.01*(z%3),y),Vector3(2.1+.14*sin(z*5.),.08,.36),["8c7a60","9c8a6d","79694f"][z%3],Vector3(0,.04*sin(z*4.),.02*sin(z*2.)))
			for s in [-1,1]:
				g.rod(Vector3(s*.8,.12,-length*.5),Vector3(s*.8,.12,length*.5),.09,"6a5a44",1.,6)
				for i in 4:
					var y=(i/3.-.5)*length
					g.rod(Vector3(s*1.06,-.1,y),Vector3(s*1.06+.04*sin(i*3.),1.0+.25*sin(i*2.+s),y),.12,"6a5a44",.94,7)
					g.solid(Vector3(s*1.06,.3,y),Vector3(.29,.22,.29),"4f5a34",.9,Vector3.ZERO,7)
				for i in 3:P.tube(g,[Vector3(s*1.06,.92,(i/3.-.5)*length),Vector3(s*1.08,.6,((i+.5)/3.-.5)*length),Vector3(s*1.06,.92,((i+1)/3.-.5)*length)],.025,"b5a071",4)
			return []
		"nets":
			for i in 3:
				var x=i*1.7-1.7
				for s in [-1,1]:g.rod(Vector3(x,0,.5*s),Vector3(x,1.95,-.07*s),.05,P.WOOD)
			g.rod(Vector3(-1.95,1.85,0),Vector3(1.95,1.85,0),.045,P.WOOD)
			for i in 15:
				var x=-1.75+.25*i
				P.tube(g,[Vector3(x,1.87,0),Vector3(x+.06*sin(i*2.),1.1,.22),Vector3(x+.1*sin(i*3.),.16+.1*(i%3),.4+.1*sin(i))],.013,"5c8272" if i%4 else "9a7a4d",3)
			for j in 7:P.tube(g,[Vector3(-1.75,1.68-.23*j,.04+.055*j),Vector3(0,1.56-.23*j,.09+.055*j),Vector3(1.75,1.68-.23*j,.04+.055*j)],.012,"5c8272",3)
			for i in 6:g.solid(Vector3(-1.6+.62*i,.28+.12*sin(i*3.),.46),Vector3(.19,.19,.19),"d9702c" if i%2 else "d8c891",.75,Vector3.ZERO,7)
			return [[-1.7,0,.3,1.],[0,0,.3,1.],[1.7,0,.3,1.]]
		"pots":
			for v in [[-.62,0,0,.1],[.42,0,.05,-.08],[-.12,.5,0,.2],[1.3,0,.3,.7]]:
				var old=P.turn(g,Vector3(v[0],v[1],v[2]),Vector3(0,v[3],0))
				g.box(Vector3(0,.04,0),Vector3(.95,.07,.62),P.WOOD)
				for x in [-.44,0,.44]:P.ring(g,Vector3(x,.08,0),.29,.028,"9a7a4d",8,Vector3.RIGHT,0.,PI if x!=0 else PI,4)
				for i in 7:
					var a=PI*(i+.5)/7.
					g.rod(Vector3(-.46,.08+.29*sin(a),.29*cos(a)),Vector3(.46,.08+.29*sin(a),.29*cos(a)),.016,"8c7450" if i%2 else "a48a60",1.,3)
				g.solid(Vector3(.1,.16,0),Vector3(.24,.16,.2),"4d5a5c",.6)
				g.frame=old
			P.ring(g,Vector3(-1.25,.06,.45),.26,.05,"c1a05a",11)
			P.ring(g,Vector3(-1.25,.14,.45),.22,.05,"a98a4c",11)
			for i in 3:g.solid(Vector3(.7+.28*i,.13,.75),Vector3(.24,.24,.24),["c4462c","d8c891","d9702c"][i],.7,Vector3.ZERO,7)
			return [[.1,.05,2.3,.9]]
		"buoy":
			# Channel marker dragged over the bar and left on its side.
			var old=P.turn(g,Vector3(0,.72,0),Vector3(.1,0,1.12))
			g.solid(Vector3(0,-.35,0),Vector3(1.7,.75,1.7),"a83c28",1.,Vector3.ZERO,14)
			g.solid(Vector3(0,-.02,0),Vector3(1.74,.12,1.74),"6d2f22",1.,Vector3.ZERO,14)
			g.solid(Vector3(0,-.95,0),Vector3(.9,.5,.9),"5f5146",1.7,Vector3.ZERO,12)
			for i in 4:
				var a=i*PI*.5+.4
				g.rod(Vector3(cos(a)*.62,0,sin(a)*.62),Vector3(cos(a)*.2,1.75,sin(a)*.2),.05,"a83c28",1.,5)
			for y in [.6,1.2]:P.ring(g,Vector3(0,y,0),.62-.24*y,.035,"d2c49c",8)
			g.solid(Vector3(0,1.95,0),Vector3(.38,.4,.38),"3f5a5e",.8)
			g.solid(Vector3(0,2.2,0),Vector3(.42,.14,.42),"a83c28",.4)
			for i in 9:g.solid(Vector3(cos(i*2.4)*.8,-.6+.08*(i%3),sin(i*2.4)*.8),Vector3(.2,.16,.2),"b9b39c",.4,Vector3(i,0,i),5)
			g.frame=old
			P.tube(g,[Vector3(.9,.3,.2),Vector3(1.35,.05,.5),Vector3(1.7,.05,.1),Vector3(2.3,.05,.45)],.06,P.RUST,5)
			return [[-.4,0,2.7,1.6]]
		"lighthouse":return lighthouse(g)
		"vines":
			# Rows run along X. Posts lean, half the fruit has shrivelled.
			var rows=int(opt[1]) if opt else 3
			var wide=opt[0] if opt else 4.4
			for r in rows:
				var z=(r-(rows-1)*.5)*1.25
				g.solid(Vector3(0,.05,z),Vector3(wide+.3,.12,.55),"7a5a3b",.7,Vector3.ZERO,8)
				for i in 4:
					var x=(i/3.-.5)*wide
					g.rod(Vector3(x,0,z),Vector3(x+.05*sin(i*3.+n),1.3,z+.04*cos(i+n)),.045,"7d6549",.9,5)
				for y in [.72,1.18]:g.rod(Vector3(-wide*.5,y,z),Vector3(wide*.5,y-.03,z),.012,"8b8d88",1.,3)
				for i in int(wide*3.):
					var x=((i+.5)/int(wide*3.)-.5)*wide
					if (i*5+r*3+int(absf(n)))%11==0:continue
					var h=.82+.22*sin(i*1.9+r+n)
					g.solid(Vector3(x,h,z+.1*sin(i*3.)),Vector3(.5,.52,.44),["6d7a35","55682d","8b8439","9c6f35"][(i*3+r)%4],.6,Vector3(.3*sin(i*2.),i*1.3,.2*cos(i)),6)
					if i%3==0:g.solid(Vector3(x+.08,.55,z+.2),Vector3(.17,.32,.17),"4d2f52" if i%2 else "3a2540",.2,Vector3(PI,0,0),6)
					if i%4==0:g.rod(Vector3(x,.05,z),Vector3(x+.06,.7,z),.035,"5a432e",.7,4)
			var strips=[]
			for r in rows:strips.append([0,(r-(rows-1)*.5)*1.25,wide,.4])
			return strips
		"cypress":return cypress(g,opt if opt else 4.6,n)
		"olive":return olive(g,n,true)
		"drystone":
			for i in 9:
				for j in 3:
					if j==2 and (i*3+int(absf(n)))%4==1:continue
					var q=Vector3(i*.48-1.92+.2*(j%2),.14+.25*j,.03*sin(i*4.+j))
					g.solid(q,Vector3(.5+.06*sin(i*3.+j),.27,.42),["ab9670","988462","bba67d","8a7656"][(i+j*2)%4],.88,Vector3(.04*sin(i*2.),.08*sin(i*5.+j),.04*cos(i)),6)
			for i in 4:P.rock(g,Vector3(-1.4+.9*i,0,.42+.1*sin(i*3.)),Vector3(.32,.24,.28),"a08c69",i)
			for i in 5:g.solid(Vector3(-1.6+.7*i,.72,.16),Vector3(.42,.2,.26),"5d7237" if i%2 else "6d8240",.5,Vector3(0,i,0),6)
			return [[0,0,4.4,.44]]
		"casks":
			for v in [[-.62,.42,0],[.32,.42,0],[-.15,1.16,.02],[1.3,.42,.12]]:cask(g,Vector3(v[0],v[1],v[2]),.44)
			for s in [-1,1]:g.box(Vector3(0,.05,.34*s),Vector3(2.,.1,.12),P.WOOD)
			g.solid(Vector3(1.3,.013,.95),Vector3(1.5,.014,.9),"5a2030",.7,Vector3(0,n,0),9)
			g.rod(Vector3(1.3,.3,.6),Vector3(1.3,.26,.72),.035,"a98a4c",1.,6)
			return [[.3,0,2.6,1.1]]
		"handcart":
			g.box(Vector3(0,.68,0),Vector3(1.7,.08,1.),P.PLANK)
			for s in [-1,1]:
				for i in 5:g.rod(Vector3(-.75+.37*i,.7,.48*s),Vector3(-.78+.39*i,1.12,.56*s),.025,P.WOOD,1.,4)
				g.rod(Vector3(-.85,1.1,.56*s),Vector3(.85,1.1,.56*s),.035,P.WOOD)
				P.ring(g,Vector3(.1,.46,.62*s),.44,.04,"4a3628",14,Vector3.BACK)
				for i in 8:g.rod(Vector3(.1,.46,.62*s),Vector3(.1+.42*cos(i*TAU/8.),.46+.42*sin(i*TAU/8.),.62*s),.02,P.WOOD,1.,4)
				g.rod(Vector3(.1,.46,.54*s),Vector3(.1,.46,.7*s),.09,"4a3628",1.,8)
				g.rod(Vector3(-.8,.66,.4*s),Vector3(-2.1,.24,.3*s),.04,P.WOOD)
			for i in 3:
				P.crate(g,Vector3(-.5+.52*i,.73,.02*i),Vector3(.46,.3,.66),"8b6a42",.05*i)
				for k in 6:g.solid(Vector3(-.5+.52*i+.13*sin(k*2.4),1.05,.2*cos(k*2.4)),Vector3(.18,.17,.18),"4d2f52" if k%3 else "6d7a35",.6,Vector3.ZERO,6)
			return [[-.1,0,2.1,1.4]]
		"arbour":
			# Long table set for a harvest supper that was never cleared.
			for x in [-2.,2.]:
				for z in [-1.1,1.1]:g.rod(Vector3(x,0,z),Vector3(x,2.35,z),.075,"8c7350",1.,6)
			for z in [-1.1,1.1]:g.rod(Vector3(-2.3,2.38,z),Vector3(2.3,2.38,z),.06,"7d6549")
			for i in 8:g.box(Vector3(-2.1+.6*i,2.47,0),Vector3(.09,.08,2.8),"8c7350")
			for i in 26:
				var q=Vector3(sin(i*2.4)*2.1,2.52+.08*sin(i*3.),cos(i*1.7)*1.25)
				if absf(q.x)<.7 and q.z>-.2:continue
				g.solid(q,Vector3(.55,.18,.5),["6d7a35","55682d","8b8439"][i%3],.6,Vector3(.1,i,.1),6)
				if i%3==0:g.solid(q-Vector3(0,.26,0),Vector3(.16,.34,.16),"4d2f52",.15,Vector3(PI,0,0),6)
			g.box(Vector3(0,.78,0),Vector3(3.,.07,.85),P.PLANK)
			g.box(Vector3(.15,.825,.0),Vector3(2.5,.02,.6),"d9cfb4",Vector3(0,.03,0))
			for x in [-1.2,1.2]:g.box(Vector3(x,.38,0),Vector3(.1,.76,.66),P.WOOD)
			for s in [-1,1]:g.box(Vector3(.1,.44,.78*s),Vector3(2.6,.06,.26),P.WOOD,Vector3(0,.04*s,0))
			for i in 7:g.solid(Vector3(-1.2+.4*i,.86,.2*sin(i*2.)),Vector3(.26,.03,.26),"d9cfb4",.9,Vector3.ZERO,8)
			for i in 4:g.solid(Vector3(-.9+.6*i,.97,.1),Vector3(.11,.3,.11),"35502f" if i%2 else "4a2a34",.45,Vector3.ZERO,7)
			return [[0,0,3.,1.5],[-2.,-1.1,.2,.2],[2.,-1.1,.2,.2],[-2.,1.1,.2,.2],[2.,1.1,.2,.2]]
		"urns":
			for v in [[-.55,0,.95,0.],[.2,.2,.7,0.],[.85,-.1,1.05,0.],[.15,-.55,.6,1.35]]:
				var k=v[2]
				var old=P.turn(g,Vector3(v[0],.2*k if v[3] else 0.,v[1]),Vector3(v[3],0,0))
				g.loft([[0,.3*k,.3*k,0],[.3*k,.72*k,.72*k,0],[.62*k,.78*k,.78*k,0],[.88*k,.42*k,.42*k,0],[1.*k,.5*k,.5*k,0]],"b8653f" if k>.8 else "a4573a",12)
				g.solid(Vector3(0,.99*k,0),Vector3(.4,.03,.4)*k,"33241d",1.,Vector3.ZERO,10)
				P.ring(g,Vector3(0,.5*k,0),.39*k,.018,"d9b98a",12)
				g.frame=old
			for i in 4:g.solid(Vector3(-.55+.1*sin(i*2.),1.05,.1*cos(i*2.)),Vector3(.3,.3,.3),"5d7237" if i%2 else "a8475a",.5,Vector3(.2,i,.1),6)
			return [[.15,-.05,1.9,.9]]
		"shrine":
			for i in 4:g.box(Vector3(0,.18+.32*i,0),Vector3(.9-.04*i,.32,.7-.03*i),["ab9670","988462","bba67d"][i%3])
			g.box(Vector3(0,1.75,-.22),Vector3(.8,.9,.16),"d6caa9")
			for s in [-1,1]:g.box(Vector3(.36*s,1.75,.04),Vector3(.12,.9,.5),"d6caa9")
			g.box(Vector3(0,1.75,-.12),Vector3(.58,.8,.04),"3f6a86")
			g.solid(Vector3(0,1.62,.0),Vector3(.24,.55,.18),"e2dcc6",.4)
			g.solid(Vector3(0,1.98,.0),Vector3(.15,.17,.15),"c8a684",.7)
			for s in [-1,1]:g.box(Vector3(.25*s,2.33,0),Vector3(.62,.08,.8),"b4573a",Vector3(0,0,-.5*s))
			for i in 6:
				g.solid(Vector3(-.36+.15*i,1.35,.3+.04*sin(i*3.)),Vector3(.07,.13+.04*(i%2),.07),"b03a2c" if i%2 else "e4dcc4",.95,Vector3.ZERO,6)
				if i%2:g.solid(Vector3(-.36+.15*i,1.46,.3),Vector3(.045,.09,.045),"ffcf6a",.1,Vector3.ZERO,5)
			for i in 7:g.solid(Vector3(sin(i*2.4)*.6,.1,.55+.12*cos(i*2.4)),Vector3(.2,.2,.2),["a8475a","d9b04a","5d7237"][i%3],.5,Vector3(0,i,0),6)
			return [[0,0,.95,.8]]
		"fountain":
			g.solid(Vector3(0,.12,0),Vector3(4.2,.24,4.2),"9c8864",.96,Vector3.ZERO,12)
			for i in 14:
				if i==4:continue
				var a=i*TAU/14.
				g.box(Vector3(cos(a)*1.72,.45,sin(a)*1.72),Vector3(.78,.52,.32),["cdbb92","bba67d","d8c9a2"][i%3],Vector3(0,PI*.5-a,.02*sin(i*3.)))
			g.solid(Vector3(0,.36,0),Vector3(3.2,.04,3.2),"4d6a52",1.,Vector3.ZERO,12)
			for i in 7:P.scab(g,Vector3(sin(i*2.4)*1.1,.39,cos(i*2.4)*1.1),.6,.4,"6f8a4a",i,i)
			g.loft([[.3,.9,.9,0],[.55,.55,.55,0],[1.15,.4,.4,0],[1.3,1.7,1.7,0],[1.46,1.84,1.84,0]],"c9b88f",12)
			g.solid(Vector3(0,1.47,0),Vector3(1.5,.03,1.5),"6d6a4c",1.,Vector3.ZERO,12)
			# The figure on top is headless and holds a stone jar.
			g.loft([[1.45,.5,.44,0],[1.9,.42,.38,0],[2.3,.5,.36,0],[2.5,.2,.2,0]],"cdbb92",9)
			g.rod(Vector3(.2,2.32,0),Vector3(.42,1.98,.24),.075,"cdbb92",.9,6)
			g.solid(Vector3(.36,2.02,.3),Vector3(.32,.42,.32),"b8a67e",.7)
			P.rock(g,Vector3(1.35,.0,2.05),Vector3(.5,.36,.4),"c0ae86",1.)
			g.solid(Vector3(-.6,.45,.9),Vector3(.3,.3,.28),"cdbb92",.8,Vector3(.4,0,.5),8)
			for i in 6:P.grass(g,Vector3(cos(i*1.05)*2.15,0,sin(i*1.05)*2.15),1.2,i%2==0)
			return [[0,0,3.9,2.2],[0,0,2.2,3.9]]
	return []

static func saguaro(g,h,n,fine):
	var tint=["66763f","71804a","596a3a"][int(absf(n))%3]
	var dark=Color(tint).darkened(.22)
	stem(g,Vector3.ZERO,Vector3(.05*sin(n),h,0),.27,tint,dark,fine)
	for k in 2+int(h>3.6):
		var a=n+k*2.5
		var y=h*(.34+.13*k)
		var out=Vector3(cos(a),0,sin(a))
		var elbow=Vector3(0,y,0)+out*.62+Vector3(0,.1,0)
		g.rod(Vector3(0,y,0),elbow,.17,tint,1.,7)
		g.solid(elbow,Vector3(.36,.36,.36),tint,.8,Vector3.ZERO,7)
		stem(g,elbow,elbow+Vector3(0,h*(.42-.07*k),0)+out*.08,.18,tint,dark,fine)
	if fine:
		for i in 5:P.rock(g,Vector3(cos(i*1.6+n)*.5,0,sin(i*1.6+n)*.45),Vector3(.26,.18,.22),"a85d3a",i)
	return [[0,0,.55,.55]]

static func stem(g,a,b,r,tint,dark,fine):
	g.rod(a,b,r,tint,.86,8)
	g.solid(b,Vector3(r*1.75,r*1.3,r*1.75),tint,.45,Vector3.ZERO,8)
	if not fine:return
	for i in 7:
		var d=Vector3(cos(i*TAU/7.),0,sin(i*TAU/7.))*r
		g.rod(a+d*.98,b+d*.84,.022,dark,1.,3)
	g.solid(b+Vector3(0,r*.72,0),Vector3(r*.9,.09,r*.9),"d9b04a" if int(b.y*7.)%2 else "c4563c",.5,Vector3.ZERO,6)

# Layered red rock. Hard pale bands stick out over the soft ones.
# Layered rock on one ragged outline. Each row is [height, radius] as a share.
const SPIRE=[[0,1.3],[.07,1.08],[.2,.8],[.31,.88],[.42,.64],[.52,.71],[.63,.5],[.7,.4],[.74,.68],[.87,.74],[.96,.6],[1.,.38]]
const BUTTE=[[0,1.62],[.14,1.36],[.3,1.12],[.42,1.],[.46,.93],[.62,.91],[.65,.97],[.78,.92],[.81,.86],[.95,.85],[1.,.79]]
const BANDS=["9c5233","a85c38","8a4429","b86c42","96492d","aa5a36","c07848","8c452a"]
static func rock(g,rows,size,n,sides=14):
	var last=[]
	for k in rows.size():
		var ring=[]
		for i in sides:
			var a=TAU*i/sides
			var r=rows[k][1]*(1.+.15*sin(a*2.+n)+.09*sin(a*5.-n*1.7)+(.07 if i%2 else -.05)*sin(n+k*.35)+.045*sin(i*3.1+k*1.9+n))
			var y=rows[k][0]+(.025*sin(i*2.3+k+n) if k>0 and k<rows.size()-1 else 0.)
			ring.append(g.frame*Vector3(cos(a)*r*size.x,y*size.y,sin(a)*r*size.z))
		for i in sides:
			var j=(i+1)%sides
			if k==0:continue
			var c=Color(BANDS[(k+int(absf(n)*3.))%8]).darkened(.1*absf(sin(i*1.7+n)))
			g.tri(last[i],last[j],ring[j],c)
			g.tri(last[i],ring[j],ring[i],c)
			if k==rows.size()-1:g.tri(g.frame*Vector3(0,size.y,0),ring[i],ring[j],Color("bd7a4c"))
		last=ring

static func hoodoo(g,k,n,count):
	rock(g,SPIRE,Vector3(.76,3.3,.66)*k,n,12)
	if count>8:
		for i in 9:P.rock(g,Vector3(cos(i*2.4+n)*1.15*k,0,sin(i*2.4+n)*1.*k),Vector3.ONE*(.18+.16*absf(sin(i*3.)))*k,"a5502f",i+n)
	return [[0,0,1.9*k,1.6*k]]

static func butte(g,h,n):
	rock(g,BUTTE,Vector3(h*.95,h*.8,h*.72),n,18)
	for i in 12:P.rock(g,Vector3(cos(i*2.4+n)*h*1.45,0,sin(i*2.4+n)*h*1.1),Vector3.ONE*h*(.06+.07*absf(sin(i*3.))),"a5502f",i+n)
	return []

static func trailer(g,tint):
	# Aluminium travel trailer on one flat tyre, awning still pegged out.
	var c=Color(tint)
	g.box(Vector3(0,.42,0),Vector3(4.6,.12,1.7),P.IRON)
	for i in 9:
		var x=-2.24+.56*i
		var k=1.-.17*pow(absf(i-4)/4.,4.)
		g.solid(Vector3(x,.98,0),Vector3(.57,1.,2.05*k),c.darkened(.04*(i%2)),1.,Vector3.ZERO,4)
		g.solid(Vector3(x,1.68,0),Vector3(.57,.42*k,2.05*k),c.lightened(.04*(i%2)),.72,Vector3.ZERO,4)
		g.solid(Vector3(x,1.68+.25*k,0),Vector3(.57,.16,1.5*k),c.lightened(.09),.6,Vector3.ZERO,4)
	for s in [-1,1]:
		g.box(Vector3(0,.72,1.03*s),Vector3(4.3,.16,.03),"b0522f")
		g.box(Vector3(0,.88,1.035*s),Vector3(4.3,.05,.03),"d9c391")
		for x in [-1.55,-.5,1.55]:
			if s>0 and x==-.5:continue
			g.box(Vector3(x,1.34,1.03*s),Vector3(.72,.42,.05),"2e4247")
			g.box(Vector3(x,1.12,1.07*s),Vector3(.8,.05,.08),P.CHROME)
		for j in 12:g.solid(Vector3(-2.1+.38*j,1.58,1.02*s),Vector3(.035,.035,.03),P.CHROME,1.,Vector3.ZERO,4)
		P.wheel(g,Vector3(-.35,.32,0),.32,.1) if s>0 else null
	for s in [-1,1]:
		for x in [-.45,.35]:
			g.rod(Vector3(x,.32,.86*s),Vector3(x,.32,1.04*s),.32 if s<0 or x<0. else .24,P.RUBBER,1.,12)
			g.rod(Vector3(x,.32,.9*s),Vector3(x,.32,1.06*s),.17,P.CAST,1.,9)
	g.box(Vector3(.55,1.02,1.04),Vector3(.66,1.36,.05),"8a8d86")
	g.box(Vector3(.55,1.3,1.075),Vector3(.4,.4,.03),"2e4247")
	g.box(Vector3(.55,.2,1.35),Vector3(.7,.16,.4),P.WOOD)
	# Striped awning on two poles, camp chair, cooler, gas bottles.
	for i in 7:g.box(Vector3(-1.75+.42*i,1.86,1.72),Vector3(.42,.04,1.45),"b0522f" if i%2 else "d6c8a0",Vector3(.2,0,0))
	for x in [-1.9,.72]:g.rod(Vector3(x,0,2.4),Vector3(x,1.72,2.4),.03,P.CHROME)
	g.box(Vector3(-1.2,.42,1.75),Vector3(.5,.05,.46),"3f6a78")
	g.box(Vector3(-1.2,.72,1.54),Vector3(.5,.52,.05),"3f6a78",Vector3(-.2,0,0))
	for x in [-1.4,-1.]:g.rod(Vector3(x,0,1.95),Vector3(x,.45,1.55),.022,P.CHROME)
	g.box(Vector3(-.35,.2,1.75),Vector3(.55,.38,.36),"c9c2ac")
	g.box(Vector3(-.35,.41,1.75),Vector3(.58,.06,.4),"b0432a")
	g.rod(Vector3(-2.4,.42,0),Vector3(-3.1,.34,0),.06,P.IRON)
	g.rod(Vector3(-3.05,0,0),Vector3(-3.05,.5,0),.05,P.CAST)
	for s in [-1,1]:g.solid(Vector3(-2.68,.68,.17*s),Vector3(.28,.55,.28),"d6d0bb",.86)
	g.solid(Vector3(.9,2.04,0),Vector3(.5,.16,.5),"7f827b",.8)
	g.rod(Vector3(1.7,1.9,-.5),Vector3(1.75,2.9,-.5),.018,P.CHROME,1.,4)
	for i in 6:P.scab(g,Vector3(sin(i*2.4)*1.9,2.075,.5*cos(i*1.9)),.5,.16,"8a6a4a",i,PI*.5)
	P.grime(g,Vector3(-2.1,1.1,1.05),Vector3(.1,1.1,1.05),.4,7,"8a6a4a")
	return [[-.15,0,5.3,2.1]]

static func lighthouse(g):
	for i in 3:g.solid(Vector3(0,.18+.24*i,0),Vector3(4.2-.45*i,.26,4.2-.45*i),["7d7a70","8c887c","9a9688"][i],.97,Vector3.ZERO,10)
	for i in 6:
		var w=2.7-.2*i
		g.solid(Vector3(0,1.2+.95*i,0),Vector3(w,.97,w),"d6cfba" if i%2==0 else "a63f2c",.93,Vector3.ZERO,14)
		if i%2==0:
			for k in 4:P.scab(g,Vector3(cos(k*1.7+i)*w*.49,1.2+.95*i,sin(k*1.7+i)*w*.49),.4,.14,"8a6a4a",k)
	g.box(Vector3(0,1.3,1.32),Vector3(.8,1.4,.16),"4a5a5c")
	g.box(Vector3(0,2.08,1.32),Vector3(1.,.14,.3),"8c887c")
	for i in 2:g.box(Vector3(0,3.1+1.75*i,1.12-.17*i),Vector3(.32,.5,.12),"26343a")
	g.solid(Vector3(0,6.7,0),Vector3(2.5,.16,2.5),"5a5f5c",1.,Vector3.ZERO,14)
	for i in 12:
		var d=Vector3(cos(i*TAU/12.),0,sin(i*TAU/12.))*1.18
		g.rod(Vector3(0,6.75,0)+d,Vector3(0,7.25,0)+d,.025,"3f4442",1.,4)
	P.ring(g,Vector3(0,7.25,0),1.18,.03,"3f4442",14,Vector3.UP,0.,TAU,4)
	g.solid(Vector3(0,7.25,0),Vector3(1.05,.95,1.05),"ffe9ad",1.,Vector3.ZERO,10)
	for i in 6:g.rod(Vector3(cos(i*TAU/6.)*.58,6.75,sin(i*TAU/6.)*.58),Vector3(cos(i*TAU/6.)*.58,7.8,sin(i*TAU/6.)*.58),.04,"3f4442",1.,4)
	g.solid(Vector3(0,8.05,0),Vector3(1.6,.6,1.6),"a63f2c",.2,Vector3.ZERO,12)
	g.rod(Vector3(0,8.3,0),Vector3(0,9.,0),.03,P.IRON)
	return [[0,0,3.4,3.4]]

static func cypress(g,h,n,fine=true):
	g.rod(Vector3.ZERO,Vector3(0,h*.25,0),.13,"5f4733",.9,6)
	var lean=Vector3(.12*sin(n),0,.1*cos(n))
	for i in (6 if fine else 3):
		var count=6. if fine else 3.
		var t=i/count
		var w=h*.24*[.72,.98,1.,.86,.64,.4][i if fine else i*2]
		g.solid(lean*t*3.+Vector3(0,h*(.2+.78*t),0),Vector3(w,h*.8/count*1.55,w),["3c4d2c","4a5c33","55683a"][i%3],.52,Vector3(.05*sin(i+n),n+i,.04),8)
		if fine:
			for k in 4:
				var a=k*1.57+i+n
				g.solid(lean*t*3.+Vector3(cos(a)*w*.36,h*(.25+.76*t),sin(a)*w*.36),Vector3(w*.36,h*.2,w*.36),"5f7340" if k%2 else "46582f",.1,Vector3.ZERO,5)
	return [[0,0,.6,.6]]

static func olive(g,n,fine=true):
	var bark="74634c"
	var last=Vector3.ZERO
	for i in 3:
		var next=Vector3(.2*sin(n+i*2.),.42*(i+1),.16*cos(n+i))
		g.rod(last,next,.27-.05*i,bark,.85,7)
		last=next
	for k in 6 if fine else 3:
		var a=k*TAU/(6. if fine else 3.)+n
		var tip=last+Vector3(cos(a)*.95,.55+.25*sin(k*2.),sin(a)*.9)
		g.rod(last,tip,.09,bark,.5,5)
		g.solid(tip+Vector3(0,.12,0),Vector3(1.25,.72,1.1),["7f8c62","959f74","6c7a54"][k%3],.5,Vector3(.2,k,.1),7)
		if fine:g.solid(tip+Vector3(.2*cos(a),.42,.2*sin(a)),Vector3(.7,.42,.7),"a5ad84",.4,Vector3(.1,k,0),6)
	return [[0,0,.6,.6]]

static func cask(g,p,r):
	var old=P.turn(g,p)
	for v in [[-.52,-.3,.84,1.],[-.3,0.,1.,1.08],[0.,.3,1.08,1.],[.3,.52,1.,.84]]:
		g.rod(Vector3(0,0,v[0]),Vector3(0,0,v[1]),r*v[2]*.93,"8a5c37" if v[0]<0. else "966640",v[3]/v[2],12)
	for z in [-.44,-.2,.2,.44]:P.ring(g,Vector3(0,0,z),r*(.88 if absf(z)>.3 else .99),.022,P.IRON,12,Vector3.BACK,0.,TAU,4)
	g.rod(Vector3(0,0,.515),Vector3(0,0,.53),r*.74,"b08a58",1.,12)
	for i in 4:g.box(Vector3(0,(i-1.5)*r*.36,.535),Vector3(r*1.2,.012,.012),"6b472e")
	g.solid(Vector3(0,-r*.35,.55),Vector3(.09,.09,.06),"5a2030",.8,Vector3.ZERO,6)
	g.frame=old

static func vista(g,kind,i,rng,near):
	var n=i*1.37
	var h=rng.randf_range(2.8,5.8)
	match kind:
		"mesa":
			if near:
				match i%5:
					0,3:return hoodoo(g,h*.26,n,9)
					1:return saguaro(g,h*.8,n,true)
					2:
						draw(g,"agave",[],n)
						return []
				return draw(g,"stocktank",[],n) if i==9 else hoodoo(g,h*.2,n,9)
			if i%3==0:return butte(g,h,n)
			return saguaro(g,h*.72,n,false)
		"coast":
			if near:
				match i%5:
					0:return draw(g,"saltheap",[h*.24],n)
					1,3:return draw(g,"marram",[],n)
					2:return draw(g,"driftwood",[],n)
				return preload("res://old/street_props.gd").draw(g,"boulder",[h*.2],n)
			if i%5==0:return draw(g,"saltheap",[h*.3],n)
			if i%5==1:return preload("res://old/street_props.gd").draw(g,"boulder",[h*.32],n)
			return draw(g,"marram",[],n)
		"terraces":
			if near:
				match i%4:
					0,2:return cypress(g,h*.95,n)
					1:return olive(g,n)
				return draw(g,"drystone",[],n)
			match i%4:
				0:return villa(g,i)
				1:return cypress(g,h,n,false)
				2:return draw(g,"vines",[[3.6,2]],n)
			return olive(g,n,false)
	return []

static func villa(g,i):
	var wall=["cba878","d3b88b","bd9266","c9a27c"][i/4%4]
	g.box(Vector3(0,1.5,0),Vector3(5.2,3.,4.),wall)
	g.box(Vector3(1.5,2.4,-.3),Vector3(2.3,4.8,3.),Color(wall).lightened(.05))
	for s in [-1,1]:
		g.box(Vector3(-1.1,3.3,s*1.1),Vector3(3.5,.16,2.6),"a9553a",Vector3(s*.36,0,0))
		g.box(Vector3(1.5,5.05,s*.8),Vector3(2.7,.16,1.95),"b4603f",Vector3(s*.36,0,0))
	for k in 3:
		g.box(Vector3(-1.9+.95*k,1.75,2.02),Vector3(.5,.85,.06),"4f6a5f" if k!=1 else "33302b")
	g.box(Vector3(1.5,3.6,1.22),Vector3(.55,.85,.06),"4f6a5f")
	return [[0,0,5.3,4.1]]
