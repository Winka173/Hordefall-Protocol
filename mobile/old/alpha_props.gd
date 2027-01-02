extends RefCounted
# Small meshes for the signatures in alpha_signs.gd: what an Alpha throws,
# plants or sends. Made once, shared by all. They look along +Z.
const Geo=preload("res://old/geometry.gd")
const Grow=preload("res://old/growths.gd")
# Height of the middle of the things that fly along a lane.
const HIGH={"cleaver":.75,"rib":.8,"spine":.8,"crawler":.02,"shade":.05,"image":.05}
static var stock={}

static func mesh(key):
	if stock.has(key):return stock[key]
	var g=Geo.new()
	var kind=Geo.Paint.MUTATION
	match key:
		"cleaver":
			kind=Geo.Paint.MACHINE
			g.solid(Vector3(0,0,.34),Vector3(.62,.075,1.06),"8f8b84",.92,Vector3(0,.06,0),7)
			g.box(Vector3(.33,0,.36),Vector3(.09,.03,1.),"d9d2c2")
			g.solid(Vector3(-.1,.05,.52),Vector3(.3,.03,.42),"6b1813",.8,Vector3.ZERO,6)
			g.rod(Vector3(-.06,0,-.16),Vector3(-.1,0,-.78),.075,"5a3a28",.9,7)
			for i in 3:g.rod(Vector3(-.07,0,-.28-.16*i),Vector3(-.075,0,-.33-.16*i),.09,"2b2422",1.,7)
		"rib":
			Grow.rope(g,[Vector3(0,-.8,-.1),Vector3(0,-.3,.22),Vector3(0,.3,.28),Vector3(0,.85,-.05)],.15,Grow.BONE,.2,6)
			g.solid(Vector3(0,-.85,-.12),Vector3(.38,.26,.32),"a58a63",.8,Vector3.ZERO,7)
		"spine":
			g.rod(Vector3(0,0,-.35),Vector3(0,0,.5),.11,"b8ce5a",.08,6)
			for i in 3:g.rod(Vector3(0,0,-.3+.12*i),Vector3(.2*sin(i*2.1),.2*cos(i*2.1),-.52+.1*i),.035,"8a2a2c",.2,4)
		"icicle":
			Grow.crystals(g,Vector3(0,.9,0),Vector3.DOWN,5,1.7,.26)
			g.solid(Vector3(0,1.,0),Vector3(.8,.34,.7),"9cc3d6",.7,Vector3.ZERO,7)
		"canister":
			kind=Geo.Paint.MACHINE
			g.solid(Vector3(0,.5,0),Vector3(.62,1.,.62),"b3472c",1.,Vector3.ZERO,10)
			for y in [.12,.5,.88]:g.solid(Vector3(0,y,0),Vector3(.68,.06,.68),"3a2a26",1.,Vector3.ZERO,10)
			g.box(Vector3(0,.7,.315),Vector3(.34,.2,.03),"f0b840")
			g.solid(Vector3(0,1.08,0),Vector3(.2,.18,.2),Grow.lit("ff5a2a",1.),.7,Vector3.ZERO,7)
			for i in 3:g.rod(Vector3(.2*cos(i*2.1),1.,.2*sin(i*2.1)),Vector3(.42*cos(i*2.1),.1,.42*sin(i*2.1)),.04,"2b2422",.8,5)
		"egg":
			Grow.sac(g,Vector3(0,.5,0),Vector3(.36,.52,.36),"c4604a",.55,5)
			for i in 6:
				var a=i*TAU/6.
				g.rod(Vector3(cos(a)*.3,.3,sin(a)*.3),Vector3(cos(a)*.72,-.04,sin(a)*.72),.075,"6b2f2c",.3,5)
			g.solid(Vector3(0,.55,.28),Vector3(.2,.3,.14),"2a0c10",.6,Vector3(.2,0,0),6)
		"pod":
			g.rod(Vector3(0,-.1,0),Vector3(0,.7,-.06),.24,"6b4a3a",.75,8)
			Grow.fan(g,Vector3(0,.1,0),Vector3.UP,Vector3.RIGHT,7,1.5,.7,.06,"7d3d3c","b8ce5a")
			Grow.sac(g,Vector3(0,.95,-.05),Vector3(.33,.36,.33),"8fab33",.5,4)
			Grow.maw(g,Vector3(0,.95,.28),Vector3(.36,.36,.24),Vector3.BACK)
			Grow.eye(g,Vector3(0,1.35,.12),.12,"ffb347",Vector3(0,-.2,1.))
		"arm":
			# Stump behind, hand in front, resting on the knuckles.
			g.rod(Vector3(0,.3,-1.),Vector3(.1,.62,-.3),.24,"bc7798",1.1,8)
			g.solid(Vector3(0,.3,-1.04),Vector3(.44,.44,.2),"6b1813",.8,Vector3.ZERO,8)
			g.rod(Vector3(0,.3,-1.),Vector3(0,.31,-1.3),.09,Grow.BONE,.5,6)
			g.solid(Vector3(.1,.6,-.28),Vector3(.52,.46,.5),"95504a",.9,Vector3.ZERO,8)
			g.rod(Vector3(.1,.6,-.28),Vector3(0,.32,.5),.24,"bc7798",.75,8)
			g.solid(Vector3(0,.28,.62),Vector3(.62,.34,.5),"95504a",.85,Vector3.ZERO,8)
			for i in 4:Grow.horn(g,Vector3(-.24+.16*i,.32,.78),Vector3(0,.25,1.),Vector3(0,-1.,.3),.62,.085,Grow.BONE if i%2 else "7d3d3c",3)
			for i in 3:Grow.horn(g,Vector3(.05,.62-.1*i,-.6+.45*i),Vector3.UP,Vector3(0,.3,-1.),.4,.07,Grow.BONE,3)
		"crawler":
			g.solid(Vector3(0,.42,-.1),Vector3(.62,.42,.9),"9a6a4a",.75,Vector3(.1,0,0),8)
			g.solid(Vector3(0,.42,.5),Vector3(.44,.38,.42),"d7b89a",.8,Vector3.ZERO,8)
			Grow.maw(g,Vector3(0,.38,.72),Vector3(.26,.22,.16),Vector3.BACK,Grow.GORE,6)
			for s in [-1,1]:
				for i in 3:
					var a=Vector3(.22*s,.42,.3-.32*i)
					var knee=a+Vector3(.34*s,.22,.06)
					g.rod(a,knee,.07,"7d4a38",.8,5)
					g.rod(knee,knee+Vector3(.18*s,-.6,.12),.055,Grow.BONE,.2,5)
		"shade","image":
			# A running body without a face. Dark as a hole, or a cold afterimage.
			var ink="17141f" if key=="shade" else "53689c"
			var rim=Grow.lit("7a5cff" if key=="shade" else "9fd0ff",.9)
			var p=func(x,y,z):return Vector3(x,y,z)
			g.rod(p.call(0,.95,0),p.call(0,1.62,.28),.24,ink,1.2,8)
			g.solid(p.call(0,1.92,.42),Vector3(.32,.38,.36),ink,.8,Vector3.ZERO,8)
			g.rod(p.call(.13,.95,0),p.call(.16,.5,.42),.13,ink,.8,6)
			g.rod(p.call(.16,.5,.42),p.call(.16,.06,.26),.1,ink,.6,6)
			g.rod(p.call(-.13,.95,0),p.call(-.16,.55,-.36),.13,ink,.8,6)
			g.rod(p.call(-.16,.55,-.36),p.call(-.16,.34,-.84),.1,ink,.6,6)
			for s in [-1,1]:
				Grow.horn(g,p.call(.3*s,1.56,.26),Vector3(.5*s,-.4,1.),Vector3(-.1*s,.4,1.),1.05,.1,ink,4)
				g.solid(p.call(.075*s,1.95,.59),Vector3(.075,.05,.05),rim,.8)
			for i in 5:g.rod(p.call(.22*sin(i*2.4),1.5-.2*i,-.05),p.call(.4*sin(i*2.4),1.6-.2*i,-.75-.1*(i%2)),.075,ink if i%2 else rim,.05,4)
		"strand":
			var last=Vector3.ZERO
			for i in range(1,9):
				var next=Vector3(.05*sin(i*2.2),i/8.,.05*cos(i*1.7)) if i<8 else Vector3(0,1.,0)
				g.rod(last,next,.055,"d8b8a4" if i%2 else "a8606a",.9,5)
				last=next
		"root":
			var last=Vector3.ZERO
			for i in range(1,11):
				var next=Vector3(.13*sin(i*2.2),i/10.,.05*cos(i*1.7)) if i<10 else Vector3(0,1.,0)
				g.rod(last,next,.15-.008*i,"5a3a44" if i%2 else "8a4a5a",.92,6)
				if i<10:g.rod(next,next+Vector3(.3 if i%2 else -.3,.02,.26),.045,"d7be91",.1,4)
				last=next
		"rope":
			var last=Vector3.ZERO
			for i in range(1,8):
				var next=Vector3(.06*sin(i*1.9),i/7.,.06*cos(i*1.4)) if i<7 else Vector3(0,1.,0)
				g.rod(last,next,.085,"8a2a2c" if i%2 else "a8606a",.92,6)
				last=next
		_:
			g.solid(Vector3.ZERO,Vector3(.95,.82,.8),"5b5350",.6,Vector3(.4,.2,.3),6)
			g.solid(Vector3(.2,.24,.1),Vector3(.56,.5,.54),"433a3a",.4,Vector3(-.3,.6,.2),5)
	stock[key]=g.mesh(kind)
	return stock[key]
