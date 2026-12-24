extends RefCounted

# Attach batched meshes to the existing skeleton. The two weak points are
# separate meshes so that a broken side stays missing after a checkpoint.
const PAINT=[
	"ad6639","687886","bb4333","bc8053","afac83","db8830","6a774c","635758",
	"cf4929","4bbfd5","8fab33","83c8e3","9ad14a","fb7339","5a88df","ce5e39",
	"b45066","9bab43","a24036","a38869","c13b41","87b135","bc7798","b17a36",
	"bf7547","8e755a","862a29","525075","8874b0","865834","e07845","937c52",
	"b04232","d69a37","5c8073","53b4b9","c68842","d4453c","a173a5","d44b37",
	"a07f36","4c716f","626b4c","c4bfae","9a4c40","6d3b33"]
const BONE="d7be91"
const STEEL="393940"

static func attach(z,id):
	if id>=40:return preload("res://titan_rig.gd").dress(z,id)
	preload("res://alpha_forms.gd").dress(z,id)
	for side in [-1,1]:
		var part=z.piece(z.torso,"socket%d/%d"%[id,side],func(g):component(g,id,side))
		part.position=Vector3(.5*side,.84,.1)
		z.sockets.append(part)
	if id==1:
		z.guard=z.piece(z.torso,"riot",shield)
		z.guard.position=Vector3(-.068,.217,.467)
	if id in [3,14,21,32,39]:z.scale*=1.17

static func shield(g):
	for i in [-1,0,1]:
		g.at(Vector3(.255*i,0,-.05*abs(i)),.37*i)
		g.solid(Vector3.ZERO,Vector3(.28,.99,.109),STEEL,.96)
		g.box(Vector3(0,-.086,.061),Vector3(.239,.716,.041),"677068")
		for j in 3:
			g.box(Vector3(0,-.26+j*.158,.086),Vector3(.25,.075,.015),"c69949" if j==0 else "454647",Vector3(0,0,.33))
		for y in [-.42,.45]:
			g.box(Vector3(0,y,.078),Vector3(.262,.047,.047),"988a6d")
			for x in [-.088,.088]:g.solid(Vector3(x,y,.109),Vector3.ONE*.033,STEEL)
		g.box(Vector3(0,.353,.056),Vector3(.21,.056,.031),"161b20")

static func component(g,id,side):
	var paint=PAINT[id]
	var hot="ffc65c" if id not in [9,11,14,35] else "a5fcff"
	if id in [8,13,15,33]:
		g.solid(Vector3.ZERO,Vector3(.28,.76,.335),paint,.97)
		for y in [-.313,0,.312]:g.solid(Vector3(0,y,0),Vector3(.304,.055,.363),STEEL)
		g.solid(Vector3(0,.396,0),Vector3(.139,.119,.157),"b7a990")
		g.rod(Vector3(-.089,.459,0),Vector3(.089,.459,0),.029,hot)
		g.box(Vector3(0,.148,.171),Vector3(.12,.118,.021),hot,Vector3(0,0,.78))
	elif id in [9,14,35]:
		g.solid(Vector3.ZERO,Vector3(.19,.82,.218),STEEL)
		for j in 6:
			g.solid(Vector3(0,j*.096-.122,0),Vector3(.323-.022*j,.056,.335-.022*j),paint if j%2 else hot)
		g.rod(Vector3(0,.39,0),Vector3(.083*side,.61,0),.038,hot,.38)
	elif id in [30,31]:
		g.rod(Vector3(0,-.164,-.14),Vector3(.16*side,.334,.152),.064,paint,2.84)
		g.rod(Vector3(.16*side,.331,.15),Vector3(.171*side,.37,.177),.15,STEEL)
	elif id<8 or id in [32,34]:
		g.solid(Vector3.ZERO,Vector3(.29,.288,.427),paint,.81)
		for j in 3:
			g.rod(Vector3(0,.094,.119*j-.14),Vector3(.15*side,.264+(.14 if j==1 else 0),.17*j-.19),.067,BONE,.07)
		g.box(Vector3(0,0,.222),Vector3(.185,.065,.025),hot)
	else:
		for i in range(3+id%3):
			var a=Vector3(.071*side*i,.14*sin(i*2.4),-.08*i)
			var b=a+Vector3(.061*side,.19+i*.032,.052)
			g.rod(a-Vector3.UP*.12,b,.134,paint,.73)
			g.rod(b,b+Vector3.UP*.063,.092,hot,.28)
