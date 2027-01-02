extends RefCounted
# Meshes for the hidden rooms: cellar, room behind the shelf, sealed container
# and bunker, plus the small scene that each of the twelve stories leaves behind.
const Parts=preload("res://old/annex_parts.gd")
const Rooms=preload("res://old/rooms.gd")
const WOOD="80593a"
const PLANK="a77e57"
const DARK="342f2b"
const STEEL="5f6260"
const RUST="84492f"
const PALE="cdbf9f"
const CONCRETE="8b867a"

static func fit(g,kit,p,yaw,id):
	var old=g.frame
	g.frame=old*Transform3D(Basis(Vector3.UP,yaw),p)
	Rooms.fit(g,kit,id)
	g.frame=old

static func jars(g,p,n,seed_id):
	for i in n:
		var q=p+Vector3((i-(n-1)*.5)*.2,.13,.02*sin(i*4.))
		g.solid(q,Vector3(.15,.24,.15),["a5562d","8f9a3e","c39236","7c2f2b"][(i+seed_id)%4],.95,Vector3.ZERO,7)
		g.solid(q+Vector3.UP*.14,Vector3(.13,.05,.13),PALE,1.,Vector3.ZERO,7)

static func bedroll(g,p,yaw,tint):
	var old=g.frame
	g.frame=old*Transform3D(Basis(Vector3.UP,yaw),p)
	g.solid(Vector3(0,.07,0),Vector3(.62,.12,1.6),tint,.92)
	g.solid(Vector3(0,.17,-.62),Vector3(.5,.14,.32),PALE,.8)
	g.box(Vector3(.05,.15,.3),Vector3(.6,.06,.8),Color(tint).lightened(.14),Vector3(0,.06,0))
	g.frame=old

static func book(g,p,yaw,tint):
	g.box(p,Vector3(.42,.03,.3),PALE,Vector3(0,yaw,0))
	g.box(p-Vector3.UP*.02,Vector3(.46,.02,.34),tint,Vector3(0,yaw,0))
	for i in 4:g.box(p+Vector3(-.09,.018,-.09+.06*i).rotated(Vector3.UP,yaw),Vector3(.14,.004,.012),DARK,Vector3(0,yaw,0))

# What is left in the room. p is free floor beside the stash.
static func tale(g,id,p):
	match id:
		0:
			g.box(p+Vector3(0,.62,0),Vector3(.13,1.24,.13),PLANK)
			for i in 6:g.box(p+Vector3(.02,.35+.14*i,.07),Vector3(.12-.01*i,.018,.01),"7c2f2b")
			g.solid(p+Vector3(.3,.12,.1),Vector3(.2,.22,.16),"b06a4a",.7)
			g.solid(p+Vector3(.3,.3,.1),Vector3(.16,.16,.15),"b98a64",.9)
		1:
			g.box(p+Vector3(0,.2,0),Vector3(.56,.4,.34),"4f5a45")
			for i in 4:g.box(p+Vector3(-.1,.12+.06*i,.18),Vector3(.24,.02,.02),DARK)
			g.rod(p+Vector3(.2,.4,0),p+Vector3(.26,1.1,0),.018,STEEL,1.,4)
			for i in 5:g.solid(p+Vector3(-.5+.02*i,.06,-.3+.12*i),Vector3(.09,.12,.09),"c49a3e",1.,Vector3.ZERO,6)
		2:
			Parts.lantern(g,p)
			for i in 3:g.solid(p+Vector3(.35+.14*i,.05,.1*sin(i*3.)),Vector3(.12,.1,.24),["6b4636","8a5a43","4f3b31"][i],.8)
		3:
			bedroll(g,p,.1,"576a78")
			book(g,p+Vector3(.62,.05,.3),.4,"7c2f2b")
		4:
			for i in 3:
				g.box(p+Vector3(.1*sin(i*2.),.08+.14*i,0),Vector3(.5,.13,.34),"9a865f",Vector3(0,.12*i,0))
				g.box(p+Vector3(.1*sin(i*2.),.08+.14*i,.18),Vector3(.2,.08,.01),PALE,Vector3(0,.12*i,0))
			book(g,p+Vector3(-.5,.05,.2),-.3,"41556a")
		5:
			for i in 5:
				var q=p+Vector3(-.4+.26*i,.045,.18*sin(i*2.))
				g.box(q,Vector3(.36,.012,.28),PALE,Vector3(0,.5*sin(i*3.),0))
				g.box(q+Vector3.UP*.01,Vector3(.26,.006,.02),["b8432c","41708a","5f7a35"][i%3],Vector3(0,i,0))
			for i in 4:g.rod(p+Vector3(.5+.05*i,.05,.3),p+Vector3(.62+.07*i,.05,.42),.016,["b8432c","d39c3e","41708a","5f7a35"][i],1.,4)
		6:
			for i in 7:g.box(p+Vector3(-.5+.16*i,.75+.1*sin(i*3.),-.02),Vector3(.02,.6,.01),PALE,Vector3(0,0,.12*sin(i*2.)))
			g.solid(p+Vector3(0,.03,.3),Vector3(1.1,.02,.6),"4a211d",.7,Vector3.ZERO,8)
			g.solid(p+Vector3(.4,.05,.34),Vector3(.12,.09,.28),"5a4032",.8,Vector3(0,.7,0))
		7:
			for i in 6:g.solid(p+Vector3(-.3+.3*(i%3),.13+.24*(i/3),0),Vector3(.3,.24,.42),"d2c39c",.86,Vector3(0,.08*i,0),7)
			g.box(p+Vector3(.75,.05,.25),Vector3(.3,.02,.4),PALE,Vector3(0,.4,0))
			g.box(p+Vector3(.75,.065,.32),Vector3(.18,.01,.06),"b8432c",Vector3(0,.7,0))
		8:
			for i in 2:
				g.box(p+Vector3(.6*i-.3,.2,0),Vector3(.5,.38,.4),"6f8a83")
				g.box(p+Vector3(.6*i-.3,.41,-.12),Vector3(.5,.04,.2),PALE,Vector3(-.5,0,0))
				for k in 5:g.rod(p+Vector3(.6*i-.48+.09*k,.4,.02),p+Vector3(.6*i-.48+.09*k,.4,.17),.03,"c49a3e",.6,6)
		9:
			for i in 3:g.rod(p+Vector3(-.3,.05,-.2+.2*i),p+Vector3(.5,.1+.1*i,-.2+.2*i),.05,STEEL,1.,6)
			g.box(p+Vector3(.75,.05,.3),Vector3(.3,.015,.4),PALE,Vector3(0,-.4,0))
			g.box(p+Vector3(.75,.065,.2),Vector3(.2,.01,.07),"b8432c",Vector3(0,-.4,0))
		10:
			for s in [-1,1]:
				g.box(p+Vector3(.42*s,.42,0),Vector3(.44,.07,.42),"4c5b4e")
				g.box(p+Vector3(.42*s,.74,-.2),Vector3(.44,.56,.06),"4c5b4e",Vector3(-.1,0,0))
				for k in [-1,1]:g.rod(p+Vector3(.42*s+.17*k,0,.12),p+Vector3(.42*s+.17*k,.42,.12),.025,DARK,1.,4)
				g.solid(p+Vector3(.42*s,.5,.05),Vector3(.09,.05,.16),"d9b554" if s<0 else STEEL)
		11:
			g.box(p+Vector3(0,.3,0),Vector3(.7,.6,.42),"5c6547")
			g.rod(p+Vector3(0,.9,-.02),p+Vector3(0,.9,.06),.28,PALE,1.,12)
			g.rod(p+Vector3(0,.9,-.03),p+Vector3(0,.9,.05),.31,DARK,1.,12)
			g.rod(p+Vector3(0,.9,.07),p+Vector3(.02,1.1,.07),.018,DARK,1.,4)
			g.rod(p+Vector3(0,.9,.07),p+Vector3(.15,.84,.07),.018,"b8432c",1.,4)

# ---- cellar -------------------------------------------------------------------
# Drawn below the floor and shown through the hatch by cellar.gdshader.
static func pit(g,half,depth,id):
	var brick="8a5f48"
	g.box(Vector3(0,-depth-.05,0),Vector3(half.x*2.+1.6,.1,half.y*2.+1.6),"6d5b46")
	for i in 5:g.box(Vector3(0,-depth+.01,(i-2)*.42),Vector3(half.x*2.+1.4,.02,.36),["7d6a51","73614a"][i%2])
	for face in 4:
		var a=face*PI*.5
		var out=Vector3(0,0,-half.y-.2) if face%2==0 else Vector3(0,0,-half.x-.2)
		var width=(half.x if face%2==0 else half.y)*2.+.5
		var old=g.frame
		g.frame=old*Transform3D(Basis(Vector3.UP,a),Basis(Vector3.UP,a)*out)
		for i in 5:
			for j in int(width/.46):
				var x=(j-(int(width/.46)-1)*.5)*.46+(.2 if i%2 else 0.)
				g.box(Vector3(x,-depth+(i+.5)*depth/5.,-.05),Vector3(.44,depth/5.-.025,.12),Color(brick).darkened(.08+.13*absf(sin(i*3.+j*5.+face))))
		# Shelves on the long sides, a ladder on the third, bare brick on the last.
		if face!=1:
			for k in 2:
				g.box(Vector3(0,-depth+.34+.38*k,.17),Vector3(width-.3,.05,.32),PLANK)
				jars(g,Vector3(-.2+.2*k,-depth+.36+.38*k,.19),6-k,id+k+face)
			g.solid(Vector3(width*.33,-depth+.15,.24),Vector3(.4,.3,.36),"9a7a50")
			for i in 2:g.solid(Vector3(-width*.36+.3*i,-depth+.12,.26),Vector3(.28,.24,.3),["c2a673","a98a5a"][i],.85,Vector3(0,i,0),7)
		elif face==1:
			for s in [-1,1]:g.rod(Vector3(.2*s,-depth,.3),Vector3(.2*s,.02,.02),.035,PLANK,1.,5)
			for i in 5:g.rod(Vector3(-.2,-depth+.16+.2*i,.26-.05*i),Vector3(.2,-depth+.16+.2*i,.26-.05*i),.03,WOOD,1.,5)
		g.frame=old
	Parts.lantern(g,Vector3(.35,-depth+.02,.1))
	tale(g,id,Vector3(-.4,-depth+.02,-.05))

static func rug(g,half):
	var a="7d3a30"
	var b="b78d52"
	g.box(Vector3(0,.108,0),Vector3(half.x*2.+.5,.02,half.y*2.+.42),a,Vector3(0,.05,0))
	for i in 5:g.box(Vector3((i-2)*half.x*.52,.121,0),Vector3(.11,.01,half.y*2.+.3),b if i%2 else "5a2b26",Vector3(0,.05,0))
	for s in [-1,1]:
		for i in 9:g.box(Vector3(s*(half.x+.33),.105,(i-4)*half.y*.24),Vector3(.16,.012,.03),b,Vector3(0,.05+.1*sin(i*3.),0))
	# One corner is folded back. The plank edge and the pull ring show under it.
	g.box(Vector3(half.x-.05,.122,half.y-.1),Vector3(.86,.02,.78),"4b3626")
	for i in 3:g.box(Vector3(half.x-.3+.26*i,.135,half.y-.1),Vector3(.235,.014,.74),"6d5038")
	g.box(Vector3(half.x-.42,.17,half.y-.42),Vector3(.9,.05,.34),"8d4a3c",Vector3(.2,.8,0))
	for i in 6:
		var u=i*TAU/6.
		var v=(i+1)*TAU/6.
		g.rod(Vector3(half.x+.03+.12*cos(u),.16,half.y+.02+.12*sin(u)),Vector3(half.x+.03+.12*cos(v),.16,half.y+.02+.12*sin(v)),.022,"b9b3a2",1.,5)

static func hatch(g,half,open):
	for s in [-1,1]:
		g.box(Vector3(0,.13,s*(half.y+.09)),Vector3(half.x*2.+.36,.12,.18),WOOD)
		g.box(Vector3(s*(half.x+.09),.13,0),Vector3(.18,.12,half.y*2.),WOOD)
	if not open:return
	# The leaf rests against the wall side and the rug lies in a roll.
	g.box(Vector3(0,.6,-half.y-.3),Vector3(half.x*1.9,1.1,.08),"6d5038",Vector3(-.28,0,0))
	for i in 4:g.box(Vector3((i-1.5)*half.x*.46,.62,-half.y-.25),Vector3(half.x*.42,1.06,.03),["7d5f42","6a4e35"][i%2],Vector3(-.28,0,0))
	g.box(Vector3(0,.4,-half.y-.17),Vector3(half.x*1.8,.09,.05),STEEL,Vector3(-.28,0,0))
	g.rod(Vector3(-half.x,.22,half.y+.36),Vector3(half.x*.8,.22,half.y+.42),.14,"7d3a30",1.,8)
	g.rod(Vector3(half.x*.8,.22,half.y+.42),Vector3(half.x*.8+.02,.22,half.y+.42),.1,"b78d52",1.,8)

# ---- room behind the shelf ------------------------------------------------------
static func lean_room(g,low,high,roof,w,d,tint,id):
	# Origin is the middle of the house wall, the room runs towards -Z.
	g.box(Vector3(0,.035,-d*.5),Vector3(w,.07,d),"76644f")
	for i in 7:g.box(Vector3((i-3)*w/7.,.075,-d*.5),Vector3(w/7.-.03,.02,d-.2),["8d7354","82694d","977c5b"][i%3])
	for run in [[Vector3(-w*.5+.1,0,-d+.1),Vector3(w*.5-.1,0,-d+.1)],[Vector3(-w*.5+.1,0,-.1),Vector3(-w*.5+.1,0,-d+.1)],[Vector3(w*.5-.1,0,-d+.1),Vector3(w*.5-.1,0,-.1)]]:
		Parts.planks(low,run[0],run[1],0.,.5,tint,.25)
		Parts.planks(high,run[0],run[1],.5,1.75,tint,.25)
	for s in [-1,1]:high.box(Vector3(s*(w*.5-.08),1.3,-d+.08),Vector3(.24,1.9,.24),"6c5f4e")
	# No door outside. A lit vent and a warm stovepipe are the only sign of life.
	high.box(Vector3(w*.22,1.62,-d-.01),Vector3(.8,.46,.08),DARK)
	for i in 4:high.box(Vector3(w*.22,1.48+.1*i,-d-.06),Vector3(.7,.045,.05),"ffcf7a",Vector3(.4,0,0))
	high.box(Vector3(-w*.24,1.2,-d-.02),Vector3(1.1,.9,.05),"6f563d",Vector3(0,0,.05))
	roof.box(Vector3(0,2.42,-d*.5-.05),Vector3(w+.36,.13,d+.3),"6a5f52",Vector3(-.12,0,0))
	for i in 11:roof.box(Vector3((i-5)*w/10.,2.5,-d*.5-.05),Vector3(.08,.07,d+.3),"554c42",Vector3(-.12,0,0))
	roof.rod(Vector3(-w*.32,2.4,-d*.6),Vector3(-w*.32,3.2,-d*.6),.12,"6d6a64",1.,8)
	roof.solid(Vector3(-w*.32,3.28,-d*.6),Vector3(.38,.12,.38),DARK,.4)
	fit(g,"cot",Vector3(-w*.5+.72,0,-d+1.2),PI*.5,3)
	fit(g,"books",Vector3(w*.5-.6,0,-d+1.2),-PI*.5,6)
	tale(g,id,Vector3(0,.09,-d+.55))
	Parts.lantern(g,Vector3(-w*.5+.45,.09,-.45))

static func shelf(g,w):
	# A bookcase that is a little too heavy for the wall it stands against.
	g.box(Vector3(0,1.1,-.13),Vector3(w,2.2,.07),"5a412d")
	for s in [-1,0,1]:g.box(Vector3(s*(w*.5-.04),1.1,.02),Vector3(.08,2.2,.36),WOOD)
	for j in 5:
		g.box(Vector3(0,.08+.52*j,.02),Vector3(w,.06,.38),PLANK)
		if j==4:continue
		for i in int(w/.17):
			if (i*3+j*5)%7<2:continue
			var h=.26+.12*absf(sin(i*2.+j))
			g.box(Vector3(-w*.5+.16+i*.165,.12+.52*j+h*.5,.04),Vector3(.11,h,.24),["7c3a2f","41556a","a5833f","55653f","8a8172"][(i+j*2)%5],Vector3(0,0,.05*sin(i*4.)))
	g.box(Vector3(w*.36,2.34,.05),Vector3(.5,.24,.3),"6f563d",Vector3(0,.2,0))

# Curved scratches and a line of light on the floor in front of the shelf.
static func scrapes(g,w):
	for k in 3:
		for i in 7:
			var a=.2+i*.17
			g.box(Vector3(-w*.5+(w*.72-.2*k)*cos(a),.112,.12+(w*.72-.2*k)*sin(a)),Vector3(.045,.008,.3),"d8c79b",Vector3(0,-a,0))
	g.box(Vector3(0,.108,.23),Vector3(w*.92,.012,.07),"ffcf7a")
	for i in 3:g.solid(Vector3(w*(.1+.12*i),.115,.42+.1*sin(i*3.)),Vector3(.2,.01,.12),"4f4133",.7,Vector3(0,i,0),6)

# ---- container ------------------------------------------------------------------
static func container(g,low,high,roof,w,d,tint,id):
	g.box(Vector3(0,.07,0),Vector3(w,.14,d),"5b4a3a")
	for i in 9:g.box(Vector3((i-4)*w/9.,.15,0),Vector3(w/9.-.03,.02,d-.2),["7a624a","6c5640"][i%2])
	for run in [[Vector3(-w*.5,0,d*.5-.05),Vector3(w*.5,0,d*.5-.05)],[Vector3(w*.5,0,-d*.5+.05),Vector3(-w*.5,0,-d*.5+.05)],[Vector3(-w*.5+.05,0,-d*.5),Vector3(-w*.5+.05,0,d*.5)]]:
		Parts.corrugated(low,run[0],run[1],0.,.52,tint,.27)
		Parts.corrugated(high,run[0],run[1],.52,1.98,tint,.27)
	for x in [-1,1]:
		for z in [-1,1]:
			low.box(Vector3(x*(w*.5-.06),.26,z*(d*.5-.06)),Vector3(.2,.52,.2),DARK)
			high.box(Vector3(x*(w*.5-.06),1.51,z*(d*.5-.06)),Vector3(.2,1.98,.2),DARK)
	for z in [-1,1]:
		roof.box(Vector3(0,2.52,z*(d*.5-.06)),Vector3(w+.04,.16,.18),DARK)
		high.box(Vector3(-w*.12,1.55,z*(d*.5+.045)),Vector3(1.7,.66,.03),PALE)
		for i in 4:high.box(Vector3(-w*.12-.6+.4*i,1.55,z*(d*.5+.07)),Vector3(.2,.4,.02),Color(tint).darkened(.35))
	roof.box(Vector3(0,2.53,0),Vector3(w,.08,d),tint)
	for i in 16:roof.box(Vector3((i-7.5)*w/16.,2.59,0),Vector3(.1,.06,d-.2),Color(tint).darkened(.16))
	for i in 6:roof.box(Vector3(w*.4*sin(i*2.4),2.63,d*.3*cos(i*1.9)),Vector3(.6,.015,.34),RUST,Vector3(0,i,0))
	for i in 2:fit(g,"freight",Vector3(-w*.5+1.25+1.75*i,.14,-d*.5+.55),0.,16)
	tale(g,id,Vector3(w*.5-1.5,.16,-d*.5+.42))
	Parts.lantern(g,Vector3(w*.5-.9,.16,d*.5-.4))

static func seal(g,d):
	# Double doors facing +X, four lock bars, a new chain on an old box.
	for s in [-1,1]:
		g.box(Vector3(0,1.27,s*d*.245),Vector3(.1,2.3,d*.47),"7d4a34")
		for k in [-1,1]:
			g.rod(Vector3(.1,.2,s*d*.245+k*.26),Vector3(.1,2.4,s*d*.245+k*.26),.035,"a9a28f",1.,5)
			g.box(Vector3(.12,1.15,s*d*.245+k*.26),Vector3(.07,.1,.36),"a9a28f")
	for i in 7:g.solid(Vector3(.17,1.24-.08*absf(sin(i*.5)),(i-3)*.14),Vector3(.09,.07,.12),"c9c6b8",1.,Vector3(i,0,0),6)
	g.box(Vector3(.2,1.02,0),Vector3(.1,.22,.2),"d9b554")
	g.box(Vector3(.07,1.75,0),Vector3(.02,.34,.6),"b8432c")
	g.box(Vector3(.085,1.75,0),Vector3(.02,.1,.46),PALE)
	for i in 5:g.box(Vector3(.07,.5+.06*i,-.5+.1*i),Vector3(.02,.44,.03),PALE,Vector3(.5+.1*i,0,0))

static func drag_marks(g,x):
	# Two grooves and boot prints lead up to doors that nobody should have opened.
	for s in [-1,1]:
		for i in 6:g.box(Vector3(x+.3+.34*i,.03,s*.3+.05*sin(i*2.)),Vector3(.36,.02,.1),"3f3127",Vector3(0,.1*sin(i*2.),0))
	for i in 5:g.solid(Vector3(x+.5+.42*i,.035,.62-.2*(i%2)),Vector3(.26,.015,.12),"352a22",.8,Vector3.ZERO,6)

# ---- bunker -----------------------------------------------------------------------
static func bunker(g,low,high,roof,w,d,id):
	g.box(Vector3(0,.04,0),Vector3(w,.08,d),"706c63")
	for i in 4:g.box(Vector3(0,.085,(i-1.5)*d*.24),Vector3(w-.7,.012,.03),"57534b")
	var gap=.95
	for run in [[Vector2(-w*.5+.18,0),Vector2(.36,d)],[Vector2(w*.5-.18,0),Vector2(.36,d)],[Vector2(0,-d*.5+.18),Vector2(w-.72,.36)],[Vector2(-(w*.5+gap)*.5-.09,d*.5-.18),Vector2(w*.5-gap-.18,.36)],[Vector2((w*.5+gap)*.5+.09,d*.5-.18),Vector2(w*.5-gap-.18,.36)]]:
		low.box(Vector3(run[0].x,.27,run[0].y),Vector3(run[1].x,.54,run[1].y),CONCRETE)
		high.box(Vector3(run[0].x,1.27,run[0].y),Vector3(run[1].x,1.46,run[1].y),Color(CONCRETE).darkened(.05))
		for y in [.9,1.4]:high.box(Vector3(run[0].x,y,run[0].y),Vector3(run[1].x+.02,.03,run[1].y+.02),"6b665c")
	high.box(Vector3(0,1.9,d*.5-.18),Vector3(gap*2.+.2,.22,.44),"6b665c")
	for i in 7:high.box(Vector3((i-3)*.26,1.9,d*.5+.06),Vector3(.13,.2,.03),"d39c3e" if i%2 else DARK,Vector3(0,0,-.5))
	roof.solid(Vector3(0,2.16,0),Vector3(w+.5,.34,d+.5),Color(CONCRETE).darkened(.1),.94,Vector3.ZERO,4)
	roof.solid(Vector3(0,2.38,-.1),Vector3(w-.2,.16,d-.5),"5f6b3c",.86,Vector3.ZERO,8)
	for i in 14:
		var p=Vector3(w*.4*sin(i*2.4),2.46,-.1+d*.33*cos(i*3.1))
		for k in 3:roof.rod(p,p+Vector3(.14*sin(k*2.+i),.34,.12*cos(k*2.+i)),.05,["8b8a45","6f7a3a","a89c5a"][k],.1,4)
	roof.rod(Vector3(w*.28,2.4,-d*.2),Vector3(w*.28,3.05,-d*.2),.13,"6d6a64",1.,8)
	roof.solid(Vector3(w*.28,3.12,-d*.2),Vector3(.44,.16,.44),"4f5249",.6)
	# Earth is banked against three sides.
	for s in [-1,1]:
		for i in 4:low.solid(Vector3(s*(w*.5+.18),.3,(i-1.7)*d*.23),Vector3(.75,.62,1.1),["6a5a3e","5f6b3c","74633f"][(i+1)%3],.4,Vector3(0,i,0),7)
	for i in 5:low.solid(Vector3((i-2)*w*.2,.32,-d*.5-.16),Vector3(1.15,.66,.75),["6a5a3e","5f6b3c","74633f"][i%3],.4,Vector3(0,i,0),7)
	fit(g,"files",Vector3(-w*.5+.82,0,-.35),PI*.5,26)
	fit(g,"radio",Vector3(w*.5-.86,0,-.35),-PI*.5,27)
	tale(g,id,Vector3(-.15,.09,-d*.5+.62) if id==10 else Vector3(.95,.09,-d*.5+.72))
	Parts.lantern(g,Vector3(-w*.5+.6,.09,d*.5-.62))

static func blast_door(g):
	g.box(Vector3(0,.92,0),Vector3(1.9,1.8,.2),"59624f")
	for x in [-.72,0.,.72]:g.box(Vector3(x,.92,.11),Vector3(.13,1.74,.05),"464e40")
	for y in [.3,1.55]:g.box(Vector3(0,y,.12),Vector3(1.86,.12,.05),"464e40")
	for k in 6:
		var a=k*TAU/6.
		var b=(k+1)*TAU/6.
		g.rod(Vector3(-.2+.24*cos(a),.95+.24*sin(a),.22),Vector3(-.2+.24*cos(b),.95+.24*sin(b),.22),.035,"a9a28f",1.,5)
		g.rod(Vector3(-.2,.95,.22),Vector3(-.2+.24*cos(a),.95+.24*sin(a),.22),.022,"a9a28f",1.,4)

static func keypad(g,p,ready):
	g.box(p,Vector3(.3,.46,.1),DARK)
	g.box(p+Vector3(0,.13,.06),Vector3(.22,.1,.02),"8cde86" if ready else "e2553a")
	for i in 9:g.box(p+Vector3(-.07+.07*(i%3),.02-.075*(i/3),.06),Vector3(.045,.045,.03),PALE)

# The officer who carried the code sits against a wall with his clipboard.
static func courier(g):
	g.solid(Vector3(0,.03,.35),Vector3(1.3,.02,1.),"4a211d",.7,Vector3.ZERO,9)
	g.solid(Vector3(0,.5,.02),Vector3(.48,.62,.3),"5c6547",.82,Vector3(-.22,0,.06))
	g.solid(Vector3(.02,.94,.05),Vector3(.25,.28,.26),"a88a6c",.85,Vector3(.35,.2,.1))
	g.solid(Vector3(.02,1.07,.05),Vector3(.33,.16,.35),"4a5239",.6,Vector3(.3,.2,.1))
	for s in [-1,1]:
		g.rod(Vector3(.14*s,.18,.1),Vector3(.24*s,.2,.6),.1,"4f5740",.9,6)
		g.rod(Vector3(.24*s,.2,.6),Vector3(.26*s,.09,1.02),.08,"4f5740",.9,6)
		g.solid(Vector3(.27*s,.12,1.1),Vector3(.15,.24,.17),DARK)
		g.rod(Vector3(.27*s,.7,.05),Vector3(.32*s,.36,.34),.07,"5c6547",.9,6)
	g.box(Vector3(.3,.36,.5),Vector3(.34,.03,.46),WOOD,Vector3(.35,.2,0))
	g.box(Vector3(.3,.385,.5),Vector3(.28,.02,.38),"f3e7c4",Vector3(.35,.2,0))
	g.box(Vector3(.3,.45,.38),Vector3(.12,.03,.05),"b8432c",Vector3(.35,.2,0))
	g.solid(Vector3(-.62,.16,.3),Vector3(.44,.3,.3),"6f563d")
