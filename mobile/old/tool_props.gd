extends RefCounted
# What the player throws or sets down, drawn once per kind and then shared.
# Index follows main.TOOL_NAMES. Barricades keep their planks in main.gd.
const Geo=preload("res://old/geometry.gd")
static var made={}

static func mesh(id):
	if made.has(id):return made[id]
	var g=Geo.new()
	match id:
		"grenade":
			# Segmented iron body, fuse head, spoon and ring.
			for i in 4:
				var h=-.3+i*.17
				var r=[.25,.31,.31,.24][i]
				g.rod(Vector3(0,h,0),Vector3(0,h+.145,0),r,"4c5636",1.,8)
				if i<3:g.rod(Vector3(0,h+.145,0),Vector3(0,h+.17,0),r*.86,"2f3624",1.,8)
			g.rod(Vector3(0,.38,0),Vector3(0,.55,0),.12,"8d8a72",.8,8)
			g.box(Vector3(.13,.38,0),Vector3(.045,.5,.12),"a19c80",Vector3(0,0,.26))
			for i in 6:
				var a=TAU*i/6.
				var b=TAU*(i+1)/6.
				g.rod(Vector3(-.2+cos(a)*.1,.52+sin(a)*.1,0),Vector3(-.2+cos(b)*.1,.52+sin(b)*.1,0),.02,"c4b678",1.,4)
		"round":
			# A launched grenade: brass base, painted band, blunt nose along the flight.
			g.rod(Vector3(0,0,-.5),Vector3(0,0,-.16),.25,"b08a45",1.,9)
			g.rod(Vector3(0,0,-.16),Vector3(0,0,.12),.27,"4a5139",1.,9)
			g.rod(Vector3(0,0,.12),Vector3(0,0,.19),.275,"d9a53a",1.,9)
			g.rod(Vector3(0,0,.19),Vector3(0,0,.5),.25,"6b6f66",.35,9)
		"bomb":
			g.rod(Vector3(0,0,-.32),Vector3(0,0,.3),.24,"596154",.92,9)
			g.rod(Vector3(0,0,.3),Vector3(0,0,.62),.22,"8a3c2c",.2,9)
			g.rod(Vector3(0,0,-.72),Vector3(0,0,-.32),.1,"3d443c",2.2,7)
			for i in 4:g.box(Vector3(cos(i*PI*.5)*.18,sin(i*PI*.5)*.18,-.66),Vector3(.24 if i%2==0 else .03,.03 if i%2==0 else .24,.24),"2f3530")
		"mine":
			# Curved plate on two scissor legs, face toward +Z, wire to a clacker.
			for i in 5:
				var x=(i-2)*.115
				g.box(Vector3(x,.27,.05-x*x*.62),Vector3(.125,.24,.085),"5a6239" if i%2 else "525a35",Vector3(0,-x*1.15,0))
			g.box(Vector3(0,.29,.1),Vector3(.3,.055,.012),"c9b878")
			g.box(Vector3(0,.42,.03),Vector3(.09,.07,.04),"2c2f24")
			for s in [-1,1]:
				g.rod(Vector3(s*.21,.17,.03),Vector3(s*.27,.01,.17),.014,"3a3d36",1.,5)
				g.rod(Vector3(s*.21,.17,.03),Vector3(s*.17,.01,-.13),.014,"3a3d36",1.,5)
				g.rod(Vector3(s*.17,.38,.02),Vector3(s*.17,.47,.02),.024,"8c8b77",1.,6)
			g.rod(Vector3(.17,.47,.02),Vector3(.33,.02,-.34),.008,"b05a35",1.,4)
			g.rod(Vector3(.33,.02,-.34),Vector3(.12,.02,-.6),.008,"b05a35",1.,4)
		"fire":
			# The bottle broke here: neck, shards and a charred rag.
			g.rod(Vector3(-.2,.05,.1),Vector3(.04,.07,.19),.075,"5f7a41",.45,8)
			for i in 7:
				var a=i*2.4
				g.box(Vector3(cos(a)*(.22+.05*(i%3)),.025,sin(a)*(.2+.06*(i%4))),Vector3(.11,.018,.055),"7d9a55" if i%2 else "4f6b39",Vector3(.2*(i%2),a,.12))
			g.box(Vector3(.12,.05,-.12),Vector3(.19,.045,.12),"3a2a20",Vector3(.1,.6,.15))
		"flare":
			g.rod(Vector3(-.26,.055,0),Vector3(.12,.075,0),.045,"b3372b",1.,8)
			g.rod(Vector3(-.3,.052,0),Vector3(-.26,.055,0),.05,"2c2a28",1.,8)
			g.rod(Vector3(-.1,.062,0),Vector3(-.04,.066,0),.047,"e4d8b8",1.,8)
			g.rod(Vector3(.12,.075,0),Vector3(.2,.085,0),.05,"fff2c4",1.5,8)
		"decoy":
			# A radio taped to a car battery with a horn on top.
			g.box(Vector3(0,.13,0),Vector3(.42,.24,.28),"2b2e33")
			g.box(Vector3(0,.255,0),Vector3(.43,.03,.29),"b0503a")
			for s in [-1,1]:g.rod(Vector3(s*.13,.27,.07),Vector3(s*.13,.32,.07),.028,"a9a58f",1.,6)
			g.box(Vector3(0,.35,-.04),Vector3(.32,.17,.13),"6d7a55")
			g.box(Vector3(-.06,.36,.03),Vector3(.14,.1,.012),"23251f")
			g.rod(Vector3(.09,.36,.028),Vector3(.09,.36,.045),.03,"d6c27c",1.,7)
			g.rod(Vector3(-.13,.43,-.05),Vector3(-.2,.86,-.08),.008,"a9a58f",1.,4)
			g.rod(Vector3(.03,.48,-.02),Vector3(.03,.55,.17),.045,"c6bfa4",2.7,9)
			g.box(Vector3(0,.2,.0),Vector3(.45,.05,.3),"8d8b80")
		"turret":
			# Tripod, turntable, armoured receiver with a belt box. Barrel along +Z.
			for i in 3:
				var a=TAU*i/3.+PI*.5
				var foot=Vector3(cos(a)*.52,.03,-sin(a)*.52)
				g.rod(Vector3(0,.55,0),foot,.045,"4f5048",.8,6)
				g.solid(foot,Vector3(.17,.05,.17),"33342f")
			g.rod(Vector3(0,.48,0),Vector3(0,.72,0),.11,"3a3c36",1.,9)
			g.rod(Vector3(0,.72,0),Vector3(0,.78,0),.2,"5b5d52",1.,10)
			g.box(Vector3(0,.95,.02),Vector3(.25,.29,.62),"715738")
			g.box(Vector3(0,1.12,-.05),Vector3(.18,.07,.4),"5b4630")
			for s in [-1,1]:g.box(Vector3(s*.24,.96,.2),Vector3(.035,.42,.36),"80633d",Vector3(0,s*.2,0))
			g.box(Vector3(.25,.86,-.14),Vector3(.22,.28,.3),"495039")
			for i in 4:g.rod(Vector3(.12,1.03-.01*i,-.1+.05*i),Vector3(.22,1.02-.02*i,-.1+.05*i),.016,"c79a45",.6,5)
			g.rod(Vector3(0,.95,.33),Vector3(0,.95,.86),.075,"2f3033",1.,9)
			for i in 4:g.rod(Vector3(0,.95,.42+i*.1),Vector3(0,.95,.46+i*.1),.09,"46484b",1.,9)
			g.rod(Vector3(0,.95,.86),Vector3(0,.95,1.24),.045,"26252a",1.,8)
			g.rod(Vector3(0,.95,1.22),Vector3(0,.95,1.36),.068,"3b3c40",1.,8)
			g.box(Vector3(-.09,1.19,.12),Vector3(.09,.08,.13),"24272b")
			g.rod(Vector3(-.09,1.19,.18),Vector3(-.09,1.19,.2),.03,"d8512f",1.,7)
		"mag":
			# Longer box and rubber pad under the magazine, one unit wide.
			g.box(Vector3(0,-.32,0),Vector3(.96,.64,.96),"34383c")
			for i in 2:g.box(Vector3(0,-.18-.24*i,0),Vector3(1.03,.07,1.03),"5b6168")
			g.box(Vector3(0,-.7,0),Vector3(1.12,.14,1.1),"c0672f")
	made[id]=g.mesh(Geo.Paint.MACHINE)
	return made[id]

static func node(id,parent):
	var n=MeshInstance3D.new()
	n.mesh=mesh(id)
	parent.add_child(n)
	return n

static func shell(source):
	if source in ["GRENADE","SKILL","DELAY"]:return "grenade"
	return "bomb" if source in ["AIR SUPPORT","GUNSHIP","CLUSTER MORTAR"] else "round"
