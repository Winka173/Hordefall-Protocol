extends RefCounted

# Attach batched meshes to the existing skeleton. The two weak points are
# separate meshes (alpha_points.gd), so a broken side stays missing after a
# checkpoint. PAINT is the colour of the scraps that fly off.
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
	if id>=40:preload("res://old/titan_rig.gd").dress(z,id)
	else:preload("res://old/alpha_forms.gd").dress(z,id)
	preload("res://old/alpha_points.gd").attach(z,id)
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
