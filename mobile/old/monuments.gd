extends RefCounted
# One signature landmark per region, indexed like Catalog.MAPS. Each entry
# is a single destructible object with collision strips in local space.
const Geo=preload("res://old/geometry.gd")
const Hoist=preload("res://old/landmarks.gd")
const Civic=preload("res://old/landmarks_civic.gd")
const Works=preload("res://old/landmarks_works.gd")
const Military=preload("res://old/landmarks_military.gd")
const Wilds=preload("res://old/landmarks_wilds.gd")
const Far=preload("res://old/landmarks_far.gd")
# Script, function, wreck kind, health, height, collision [x, z, width, depth].
const LIST=[
	[Civic,"playground","rig",82,3.4,[[-3.25,-.55,.34,1.9],[-.15,-.55,.34,1.9],[2.05,-.75,1.6,1.55],[2.05,1.1,.86,2.2],[-1.6,1.72,2.5,1.72]]],
	[Civic,"signals","rig",105,5.4,[[-2.5,-.45,1.05,1.05],[-.95,-.8,1.05,.8],[2.68,-.88,1.25,.6],[1.35,-.8,.8,.6]]],
	[Civic,"triage","rig",70,3.2,[[.95,-.1,2.1,.9],[-.62,-1.05,.8,.75],[-2.,-1.26,1.,.5],[-1.4,-.1,2.4,.55],[2.35,-1.15,.7,.7],[1.8,2.05,1.9,1.]]],
	[Civic,"carousel","rig",160,5.4,[[0,-1.95,4.,1.9],[0,0,5.7,2.1],[0,1.95,4.,1.9]]],
	[Civic,"school_bus","rig",190,3.2,[[-.15,0,7.7,2.5]]],
	[Military,"sally_gate","works",170,4.2,[[-1.6,-.2,3.5,.85],[2.65,-.1,1.45,.95]]],
	[Hoist,"","rig",140,3.,[[-1.15,-.4,6.9,2.4],[4.3,-.1,1.5,2.7]]],
	[Civic,"forecourt","rig",150,5.,[[.6,.1,6.6,1.5],[-3.35,-.7,1.9,.8],[2.85,.1,1.7,3.6]]],
	[Works,"dock_crane","rig",210,8.,[[0,-.75,3.6,2.],[0,1.05,3.6,1.6],[4.75,.45,3.7,2.1]]],
	[Works,"signal_post","works",170,6.8,[[0,0,6.7,2.3]]],
	[Civic,"toll_booth","rig",140,5.4,[[-.05,.05,7.3,1.95]]],
	[Works,"sluice","works",240,4.9,[[0,-.1,5.7,3.1]]],
	[Wilds,"camp","timber",62,3.1,[[-1.15,-.9,2.9,1.9],[1.35,.55,1.5,1.5],[3.2,-.2,.85,.95],[-1.35,1.15,.8,.55]]],
	[Works,"auger","rig",130,5.8,[[-3.2,.42,1.35,1.3],[-.2,0,1.,2.9],[2.75,0,3.5,2.9]]],
	[Wilds,"airboat","rig",120,3.4,[[-.35,-.05,5.6,2.4],[2.5,1.35,1.1,1.]]],
	[Works,"excavator","rig",230,4.1,[[-.7,0,4.2,3.],[2.75,-.45,2.7,1.6],[4.35,-.4,1.9,2.4]]],
	[Wilds,"snowcat","rig",200,3.3,[[-.2,0,5.2,3.3],[3.3,.1,1.7,4.1]]],
	[Wilds,"lookout","timber",110,6.4,[[0,-.1,3.7,3.3],[1.1,1.75,2.2,.8]]],
	[Military,"radar","rig",150,5.4,[[-.2,0,5.1,2.4],[-3.4,-.5,1.15,.95]]],
	[Military,"howitzer","rig",180,3.6,[[-3.48,-.4,.75,3.2],[0,-2.28,6.6,.7],[3.48,-.5,.75,3.],[-.6,0,4.4,2.3],[2.4,-1.42,1.3,.9]]],
	[Military,"specimen","works",170,5.4,[[0,-.2,3.1,3.1],[-2.15,.75,1.3,1.],[2.1,-.65,.9,1.3]]],
	[Military,"decon","rig",80,3.3,[[-.0,-1.2,6.2,.55],[-.7,1.2,4.6,.4],[3.75,-.1,1.4,2.],[-3.7,.2,.95,.9]]],
	[Works,"reactor","works",260,4.6,[[0,0,3.7,3.7],[2.35,.5,1.2,1.2],[-2.35,.5,1.2,1.2]]],
	[Works,"robot_cell","rig",150,3.6,[[-1.95,-.35,1.5,1.5],[.75,.05,2.9,1.9],[2.68,-.2,1.05,3.2]]],
	[Military,"depot","rig",150,3.2,[[-2.1,0,3.9,1.45],[1.65,-.1,2.7,2.],[3.6,-.3,1.4,2.3]]],
	[Military,"vault","works",280,4.3,[[0,-1.2,6.8,3.4],[1.25,1.35,1.5,1.4],[.35,2.35,1.4,1.4],[-2.2,1.65,1.2,.8]]],
	[Civic,"checkpoint","works",150,4.7,[[-1.9,-.5,3.3,1.3],[.55,.55,1.7,2.4],[2.75,-.35,2.6,1.9],[-1.4,1.35,3.2,1.8]]],
	[Military,"launcher","rig",230,6.6,[[-.2,0,7.9,2.6],[2.35,1.72,1.,1.]]],
	[Wilds,"nest","growth",210,5.8,[[0,-.9,4.6,1.9],[0,.7,4.6,1.7],[0,1.75,4.,.7]]],
	[Military,"airstairs","rig",170,4.5,[[-.2,0,6.4,1.95],[-4.1,.2,1.1,1.5]]],
	[Far,"pumpjack","rig",190,6.4,[[-1.2,0,5.8,2.],[3.05,.2,1.3,1.6]]],
	[Far,"trawler","rig",240,6.6,[[-2.3,-.2,4.2,2.9],[1.2,-.2,3.4,2.6],[3.4,-.2,1.6,1.4],[-1.8,2.,1.9,.8]]],
	[Far,"campanile","works",290,8.,[[0,0,3.,2.8],[2.1,.95,1.7,2.1]]]]

static func title(id):return LIST[id][1] if id!=6 else "engine_hoist"

static func draw(id):
	var g=Geo.new()
	if id==6:
		Works.donor(g)
		g.at(Vector3(4.3,0,-.35),PI)
		Hoist.hoist_floor(g)
		Hoist.hoist_frame(g)
		g.at()
	else:LIST[id][0].call(LIST[id][1],g)
	return g

# Returns the wreckage target. The hoisted engine is its only second mesh.
static func place(arena,id,p,yaw):
	var row=LIST[id]
	var first=arena.walls.size()
	for v in row[5]:arena.walls.append([p+Vector2(v[0],v[1]).rotated(-yaw),yaw,Vector2(v[2],v[3])*.5])
	var root=draw(id).build(arena)
	root.position=Vector3(p.x,0,p.y)
	root.rotation.y=yaw
	var parts=[root]
	if id==6:
		var load=Geo.new()
		Hoist.v8(load)
		var engine=load.build(root)
		engine.position=Vector3(4.3,2.2,-1.225)
		engine.rotation.y=PI
		parts.append(engine)
	var tint=["9c4637","5c6356","b9b193","a2432f","bf9035","5a656b","6c7a63","c9c1a6","a5532f","7f8478","b7ab8a","8d877a","6d6c45","9c4631","7c8a7c","b98a30","b4552c","4a3a30","66694f","626246","a7aba0","c79a35","6d7672","bd6a2c","b8892f","8d8677","98917f","5d6350","7a3b42","b7ab8a","4f7a6c","2e6470","c9b48b"][id]
	var target=arena.wreckage.register(arena,first,parts,row[2],row[3],tint,p)
	target["landmark"]=id
	arena.set_meta("landmark",{"id":id,"pos":p,"yaw":yaw,"height":row[4],"target":target,"root":root})
	return target
