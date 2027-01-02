extends RefCounted
const Geo=preload("res://old/geometry.gd")
var flying=[]
static var models={}
var piles={}
var landed=[]
var terrain
var loose_cells={}
var bouncing={}
var resting_batches={}
const Actor=preload("res://old/actor.gd")
const Garage=preload("res://old/garage.gd")
const Sever=preload("res://old/sever.gd")
var targets=[]
var rng=RandomNumberGenerator.new()
var broken_drums=[]
var dirty=false
# Region landmarks give way without a fuel explosion.
const LANDMARKS=["rig","works","timber","growth"]
const MATERIALS=["473a31","ae885c","b18553","806146","b9cbc8","76999d","3b4248","a79575","964226","5d6048"]

func register(arena,first,parts,kind,health,paint,p):
	var source=arena.walls.slice(first)
	arena.walls.resize(first)
	var yaw=source[0][1]
	var t={"parts":parts,"kind":kind,"paint":paint,"pos":p,"bounds":[],"yaw":yaw,"hp":[],"max":0.,"hits":[],"surface":null,"seeds":[],"intact":true,"ignited":false}
	for w in source:
		var horizontal=w[2].x>w[2].y
		var width=2.*(w[2].x if horizontal else w[2].y)
		var count=maxi(1,roundi(width/1.72))
		if kind=="house" and width<2.6:count=2
		if kind=="pump":count=2
		var along=Vector2.RIGHT if horizontal else Vector2.DOWN
		var span=w[2]-along*width*.5*(1.-1./count)
		var columns=2 if kind=="car" else 1
		span.x/=columns
		for j in count*columns:
			var center=w[0]+along.rotated(-yaw)*width*((floori(float(j)/columns)+.5)/count-.5)
			if columns==2:center+=Vector2((j%2*2-1)*span.x,0).rotated(-yaw)
			var wall=[center,yaw,span,targets.size(),t.bounds.size()]
			arena.walls.append(wall)
			t.bounds.append(wall)
			t.max=70. if kind=="house" else maxf(27.,health*.64)
			t.hp.append(t.max)
			t.hits.append(center)
			t.seeds.append(rng.randf_range(1.,89.))
	var paint_material=Geo.Paint.surface(Geo.Paint.object_type(kind))
	for part in parts:
		if part is MeshInstance3D and not part.has_meta("coat"):part.material_override=paint_material
	targets.append(t)
	return t

func export_state():
	var saved=[]
	for t in targets:saved.append([t.hp.duplicate(),t.hits.duplicate(),t.ignited,t.seeds.duplicate()])
	var shards=landed.duplicate()
	# Save a stable landing pose for fragments still in flight when the checkpoint fires.
	for f in flying:
		var final_pose=rest_pose(f)
		var items=[]
		capture(f[0],final_pose,items)
		shards.append_array(items)
	return {"sections":saved,"drums":broken_drums.duplicate(),"salvage":var_to_bytes(shards)}

func restore(game,data):
	var saved=data.get("sections",[])
	# Optional lots and motor pool targets are appended after the original targets.
	if saved.size()>targets.size():return
	for i in saved.size():
		var t=targets[i]
		var legacy=t.kind=="car" and saved[i][0].size()*2==t.bounds.size()
		if not legacy and saved[i][0].size()!=t.bounds.size():continue
		t.ignited=saved[i][2]
		if saved[i].size()>=4 and not legacy:t.seeds=saved[i][3].duplicate()
		for j in t.bounds.size():
			var k=j/2 if legacy else j
			if legacy and saved[i].size()>=4:t.seeds[j]=saved[i][3][k]
			var damage=t.max-saved[i][0][k]
			if damage>0:hit(game,t,j,saved[i][1][k],damage,Vector2.ZERO,true)
		if legacy and breached(t):collapse(game,t,true)
	if data.has("salvage"):
		var entries=bytes_to_var(data.salvage)
		if entries is Array:
			for entry in entries:
				# With blood off, parts from an older save lie there dry.
				if entry[0][0]=="body" and not game.blood and entry[0].size()<3 and not entry[0][1].begins_with("#"):entry[0]=["body",entry[0][1],"dry"]
				store_mesh(game,entry[0],entry[1])
	for item in game.arena.barrels.duplicate():
		if data.get("drums",[]).has(item[0]):
			game.arena.barrels.erase(item)
			broken_drums.append(item[0])
			item[1].queue_free()

func distance_to_wall(point,wall):
	var local=(point-wall[0]).rotated(wall[1]).abs()
	return (local-wall[2]).max(Vector2.ZERO).length()

func shot(game,point,dir,amount):
	if game.arena.setpiece.shot(game,point,dir,amount):return "works"
	if game.op.enabled:
		var contact=game.op.front.shot(game,point,dir,amount)
		if contact:return contact
		contact=game.op.threat.alpha.moves.struck(game,point,dir,amount)
		if contact:return contact
	var closest
	var best=.023
	for wall in (game.arena.area.walls(point) if game.arena.area else game.arena.walls):
		if wall.size()<5:continue
		var d=distance_to_wall(point+dir*.004,wall)
		if d<best:
			best=d
			closest=wall
	if closest:
		var target=targets[closest[3]]
		hit(game,target,closest[4],point,amount,dir)
		return target.kind
	return "stone"

func pressure(game,point,r,amount):
	if game.op.enabled:game.op.threat.alpha.moves.pressure(game,point,r,amount)
	game.arena.timber.pressure(game,point,r,amount)
	game.arena.setpiece.pressure(game,point,r,amount)
	for t in targets:
		if not t.intact or t.pos.distance_to(point)>r+8:continue
		var dist=r
		var nearest=-1
		for w in t.bounds:
			if t.hp[w[4]]<=0:continue
			var d=distance_to_wall(point,w)
			if d<dist:
				dist=d
				nearest=w[4]
		if nearest<0:continue
		var wall=t.bounds[nearest]
		var local=(point-wall[0]).rotated(t.yaw).clamp(-wall[2],wall[2])
		var impact=wall[0]+local.rotated(-t.yaw)
		hit(game,t,nearest,impact,amount*(1.23-.92*dist/r),point.direction_to(wall[0]))

# Independent collision strips share a structural bay at each corner.
# A front corner carries the window, a return wall and the floor above its footing.
const BAYS=[[0,4],[1,2],[3,7],[5],[8],[6,10,11],[9,12,13]]
func bay(t,index):
	if t.kind=="house":
		for group in BAYS:
			if index in group:return group
	return [index]

func cut_box(t,index):
	var w=t.bounds[index]
	var center=(w[0]-t.pos).rotated(t.yaw)
	var span=w[2]+Vector2(.027,.027)
	if t.kind=="house":
		var cell=bay(t,index)[0]
		var col=-1 if cell in [0,5,6] else (0 if cell==1 else 1)
		var row=-1 if cell in [0,1,3] else (0 if cell in [5,8] else 1)
		var inner=1.835 if row==-1 else 1.22
		center=Vector2(col*(4.31+inner)*.5,row*2.683)
		span=Vector2(1.864 if col==0 else (4.31-inner)*.5, .965 if row==0 else 1.79)
		var scale=t.get("footprint",Vector2.ONE)
		center*=scale
		span*=scale
	elif t.kind=="car":
		center.x+=signf(center.x)*.19
		span.x+=.27
		span.y+=.073
		if index<2 or index>=t.bounds.size()-2:
			center.y+=signf(center.y)*.23
			span.y+=.23
	elif t.kind=="plane":
		span+=Vector2(.23,.21)
	else:
		if span.x>span.y:span.y+=.51
		else:span.x+=.51
		if index==0 or index==t.bounds.size()-1:
			var axis=Vector2.RIGHT if w[2].x>w[2].y else Vector2.DOWN
			center+=axis*(-.166 if index==0 else .166)
			span+=axis*.173
	return Vector4(center.x,center.y,span.x,span.y)

func refresh(t):
	if not t.surface:
		preload("res://old/bundle.gd").loosen(t)
		t.surface=ShaderMaterial.new()
		t.surface.shader=preload("res://old/breach.gdshader")
		Geo.Paint.bind(t.surface,t.get("finish",Geo.Paint.object_type(t.kind)))
		for part in t.parts:
			if not part is MeshInstance3D:continue
			part.material_override=t.surface
			if part.has_meta("coat"):Garage.dress(t.surface,part.get_meta("coat"))
	t.surface.set_shader_parameter("axis",Vector2.from_angle(-t.yaw))
	t.surface.set_shader_parameter("anchor",t.pos)
	var cuts=PackedVector4Array()
	var strikes=PackedVector4Array()
	var n=0
	var intact=0
	cuts.resize(20)
	strikes.resize(20)
	for j in t.bounds.size():
		if t.hp[j]>0:intact+=1
		if t.hp[j]>=t.max:continue
		var w=t.bounds[j]
		var hit_at=(t.hits[j]-t.pos).rotated(t.yaw)
		if t.hp[j]<=0 and j!=bay(t,j)[0]:continue
		cuts[n]=cut_box(t,j)
		strikes[n]=Vector4(hit_at.x,hit_at.y,.108+.356*(1.-t.hp[j]/t.max),t.seeds[j] if t.hp[j]<=0 else 0.)
		n+=1
	t.surface.set_shader_parameter("cuts",cuts)
	t.surface.set_shader_parameter("strikes",strikes)
	t.surface.set_shader_parameter("count",n)
	t.intact=intact>0
	if not t.intact:
		for part in t.parts:part.visible=false

func hit(game,t,index,point,amount,dir,silent=false):
	if t.hp[index]<=0:return
	t.hp[index]=maxf(0,t.hp[index]-amount)
	t.hits[index]=point
	if t.hp[index]>0:refresh(t)
	var building=t.kind=="house"
	var w=t.bounds[index]
	if not silent:
		for i in clampi(int(amount/12),1,5):
			var tint=t.paint if i==0 else MATERIALS[rng.randi_range(1,6)]
			fragment(game,game.surface(point,1.15),-dir.rotated(rng.randf_range(-1.37,1.37))*rng.randf_range(1.6,5.),rng.randf_range(1.5,3.9),0,tint,rng.randf_range(.14,.37),3.)
	if not silent:game.fx_field.impact(game,t,index,point,dir,t.hp[index]<=0)
	if t.hp[index]>0:return
	var section=bay(t,index)
	var box=cut_box(t,index)
	if not silent and (building or t.kind in ["car","pump","plane"] or t.kind in LANDMARKS):
		eject(game,t,box,dir,t.seeds[section[0]])
		if t.has("model"):Garage.spill(self,game,t,box,index,dir)
	for j in section:
		t.hp[j]=0.
		game.arena.walls.erase(t.bounds[j])
	if building and section[0] in [0,3]:
		game.arena.walls.erase(t.cabinets[0 if section[0]==0 else 1])
	refresh(t)
	if not t.has("tiny"):reveal_frame(game,t,box,index)
	dirty=true
	var rubble=Geo.new()
	var along=Vector2.RIGHT if w[2].x>w[2].y else Vector2.DOWN
	for i in 13:
		var v=along*rng.randf_range(-.85,.85)+along.orthogonal()*rng.randf_range(-.41,.41)
		var size=rng.randf_range(.09,.344)*(.5 if t.has("tiny") else 1.)
		rubble.solid(Vector3(v.x,.096,v.y),Vector3(size,.19,size*.73),t.paint if i%3==0 else MATERIALS[i%7],.46,Vector3(.18,i*.73,.21),5)
	if building:
		for s in [-1,1]:
			var rim=along*s*(w[2].dot(along)-.037)
			rubble.solid(Vector3(rim.x,.219,rim.y),Vector3(.134,.429,.144),"534033",.62,Vector3(.1,0,.13))
		rubble.solid(Vector3(0,.087,0),Vector3(1.41,.019,1.17),"392d26",.87,Vector3.ZERO,7)
	var remains=rubble.build(game.level,Geo.Paint.SCORCHED)
	remains.position=game.surface(w[0])
	remains.rotation.y=t.yaw
	if silent:return
	if breached(t):
		collapse(game,t,false)
		return
	var fuel=t.kind in ["car","pump"] and index==0 and not t.ignited
	var source=game.surface(point,1.16 if building else .6)
	scatter(game,source,dir,t.kind,t.paint,29 if building else 18)
	var linked=game.pyro.recent.any(func(entry):return entry[0].distance_to(game.world(point,.49+game.footing(point)))<6.)
	game.burst(point,.79 if building else .55,linked or t.kind not in ["house","car","pump"])
	if (building or t.kind in ["car","pump"]) and t.get("state",0)!=Garage.BURNT and not t.has("tiny"):
		game.fx_field.kindle(game,point,1.38 if building else .93,16. if building else 10.)
		if building:
			var axis=along.rotated(-t.yaw)
			for s in [-1,1]:game.fx_field.kindle(game,point+axis*s*.84,.79,9.+s*1.7)
	game.sound.play("boom" if building or fuel else "crush")
	if building:
		game.sound.play("planks",-6.,.9)
		for i in (3 if game.reduced else 7):
			var off=Vector2.from_angle(i*2.4)
			fragment(game,game.surface(point+off*.43,2.87),off*3+dir*1.9,rng.randf_range(2.16,5.26),1,t.paint,rng.randf_range(.46,1.01),7.)


# Corners can carry two or three wall strips. Count structural bays once.
func breached(t):
	if t.kind=="house":
		var lost=0
		for group in BAYS:
			if t.hp[group[0]]<=0:lost+=1
		return lost>=4
	return (t.kind in ["car","plane"] or t.kind in LANDMARKS) and t.hp.count(0.)*2>=t.hp.size()

func collapse(game,t,silent):
	if not t.intact:return
	var house=t.kind=="house"
	var radius=4.9 if house else 3.56
	for i in t.hp.size():
		if t.hp[i]<=0.:continue
		var point=t.bounds[i][0]
		var dir=t.pos.direction_to(point)
		if not silent:
			eject(game,t,cut_box(t,i),dir,t.seeds[bay(t,i)[0]])
			scatter(game,game.surface(point,1.),dir,t.kind,t.paint,6 if game.reduced else 12)
			if (house or i%2==0) and not t.kind in LANDMARKS and t.get("state",0)!=Garage.BURNT and not t.has("tiny"):game.fx_field.kindle(game,point,1.23,12.)
		hit(game,t,i,point,t.max,dir,true)
	if silent:return
	game.air.collapse(game,t)
	if t.kind in LANDMARKS:
		game.sound.play("metal")
		return
	# Nothing is left to burn in a bicycle or a wreck that already burnt out.
	if t.get("state",0)==Garage.BURNT or t.get("model","") in ["bicycle","drone"]:
		game.sound.play("crush")
		return
	if t.has("tiny"):
		game.fx_field.kindle(game,t.pos,.9,9.)
		game.detonate(t.pos,2.1,74,true)
		return
	game.fx_field.kindle(game,t.pos,1.77,17.)
	game.detonate(t.pos,radius,149,true)

func excavate(game,p,size):
	var old_cells=loose_near(p,4.9,landed.size())
	var before=PackedFloat32Array()
	for item in old_cells:
		var pos=landed[item[0]][1].origin
		before.append(terrain.height(Vector2(pos.x,pos.z)))
	terrain.impact(p,size)
	for i in old_cells.size():
		var id=old_cells[i][0]
		var pose=landed[id][1]
		var location=Vector2(pose.origin.x,pose.origin.z)
		var change=terrain.height(location)-before[i]
		if absf(change)<.001:continue
		pose.origin.y+=change
		landed[id][1]=pose
		if bouncing.has(id):bouncing[id][0]=pose
		var slot=resting_batches[id]
		slot[0].set_instance_transform(slot[1],pose)
	# Newly torn road chips stay batched with existing debris after they land.
	var road=absf(p.dot(Vector2(-.65,.76)))<4.9
	var colors=["433d42","796e67","a39889"] if road else ["755035","ae8056","c0955b"]
	for i in (7 if game.reduced else 15):
		var d=Vector2.from_angle(i*2.4+size)
		var r=clampf(size*2.13,.97,3.36)
		var pos=game.surface(p+d*r*rng.randf_range(.53,.87),.19)
		fragment(game,pos,d*rng.randf_range(.58,1.2)*r,rng.randf_range(1.27,3.24),0,colors[i%3],rng.randf_range(.22,.75),0.)

func scatter(game,origin,dir,kind,paint,count):
	for i in (count/2 if game.reduced else count):
		var out=Vector2.from_angle(i*2.39996)
		var material=paint if i%3==0 else MATERIALS[rng.randi_range(0,9)]
		var style=0
		var size=rng.randf_range(.21,.86)
		if i%4==1:
			style=1
			size*=1.56
		if kind=="car" and i<1:style=2
		if kind=="heli" and i<6:
			style=3 if i<4 else 2
			size=1.46
		if i%6==5:
			style=4
			material="94b8be"
		if kind=="house" and i%5==0:
			style=5
			material="875834"
		var speed=rng.randf_range(2.31,10.8)/(size*.36+.73)
		var source=origin+game.world(out*rng.randf_range(.1,.63 if kind=="house" else .52),rng.randf_range(0,1.42))
		fragment(game,source,out*speed+dir*2.21,rng.randf_range(2.6,9.32),style,material,size,28 if kind=="heli" else 10.)
		if i%8==0:game.pyro.emit(game.Pyro.SMOKE,source,game.world(out*2.17,1.55),1.38,1.93,.35,.55)

func model(style,paint):
	var key=str(style,paint)
	if not models.has(key):
		var geo=Geo.new()
		match style:
			0:geo.solid(Vector3.ZERO,Vector3(.331,.28,.731),paint,.371,Vector3(.13,0,.32),5,Vector3(.13,.086,.21))
			1:
				geo.box(Vector3.ZERO,Vector3(.921,.047,1.12),paint)
				for i in [-1,0,1]:geo.box(Vector3(i*.31,.042,0),Vector3(.057,.081,1.12),Color(paint).lightened(.084))
			2:
				geo.rod(Vector3(0,-.158,0),Vector3(0,.158,0),.473,"252328",1,12)
				geo.rod(Vector3(0,-.168,0),Vector3(0,.168,0),.277,"746f66",1,10)
			3:
				geo.box(Vector3.ZERO,Vector3(.237,.051,1.96),"2e3034")
				geo.box(Vector3(0,0,.918),Vector3(.243,.058,.168),"ffd339")
			4:geo.solid(Vector3.ZERO,Vector3(.45,.078,.659),paint,.09,Vector3(.18,.3,.12),3)
			6,7,8:Garage.panel(geo,style,paint)
			5:
				geo.box(Vector3.ZERO,Vector3(.224,.211,2.166),paint)
				geo.box(Vector3(0,0,.671),Vector3(.247,.23,.187),"433a30")
		models[key]=geo.mesh(Geo.Paint.STRUCTURE if style==5 else Geo.Paint.VEHICLE)
	return models[key]

func fragment(game,source,velocity,rise,style,paint,size,_life):
	var node=MeshInstance3D.new()
	node.mesh=model(style,paint)
	node.set_meta("salvage",["fragment",style,paint])
	game.level.add_child(node)
	node.position=source
	node.scale=Vector3.ONE*size
	if size<.59:node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	launch(game,node,velocity,rise,0.,.05+size*.082)

func launch(game,node,velocity,rise,_life,floor_height):
	if flying.size()>=(74 if game.reduced else 188):settle(game,flying.pop_front())
	var axis=Vector3(rng.randf_range(-1,1),rng.randf_range(-1,1),rng.randf_range(-1,1)).normalized()
	flying.append([node,game.world(velocity,rise),axis,rng.randf_range(3.8,12.6),0.,floor_height,node.scale])

func rest_pose(f):
	var node=f[0]
	var center=node.position
	var drop_time=(f[1].y+sqrt(f[1].y*f[1].y+31.6*maxf(0,center.y-f[5])))/15.8
	center+=f[1]*drop_time
	center.y=f[5]
	var scale3=f[6]
	var tilt=PI*.5 if f[5]==.16 else 0.
	if node.has_meta("large_piece"):
		# Crushed bodywork and roof sheets settle low enough to see over.
		scale3=Vector3(.76,.28,.76)
		center.y=.19
	center.y+=terrain.height(Vector2(center.x,center.z))
	var rotation=Basis.from_euler(Vector3(tilt,node.rotation.y,0))
	return Transform3D(rotation*Basis.from_scale(scale3),center)

func capture(node,pose,out):
	if node.has_meta("salvage"):out.append([node.get_meta("salvage"),pose])
	for child in node.get_children():
		if child is Node3D and child.visible:capture(child,pose*child.transform,out)

func settle(game,f):
	var items=[]
	capture(f[0],rest_pose(f),items)
	for item in items:store_mesh(game,item[0],item[1])
	# A static instance now draws the same object without a physics tick.
	f[0].visible=false
	f[0].queue_free()

func actor_mesh(id):
	if id.contains("#"):return Sever.mesh(self,id)
	if not Actor.models.has(id) and id.contains(":"):preload("res://old/flesh.gd").restore(id)
	if not Actor.models.has(id) and id.contains("/") and id.get_slice("/",1).count(".")==2:preload("res://old/rags.gd").restore(id)
	if not Actor.models.has(id):
		var temp=Actor.new()
		temp.create(int(id.left(1)))
		var key=id.substr(1)
		if key.begins_with("boss"):temp.alpha(key.to_int())
		elif key.begins_with("mantle") or key.begins_with("socket") or key=="riot":
			var alpha_id=1 if key=="riot" else key.get_slice("/",0).to_int()
			if alpha_id in range(46):preload("res://old/alpha_rig.gd").attach(temp,alpha_id)
		elif key.begins_with("breed"):
			var type=key.get_slice("/",0).to_int()
			(preload("res://old/breed_rig.gd") if type<90 else (preload("res://old/beast_rig.gd") if type<100 else preload("res://old/horror_rig.gd"))).dress(temp,type)
		elif key.begins_with("form") or key.begins_with("crest"):temp.Forms.rebuild(temp,key)
		elif key.begins_with("hat") or key.begins_with("armor") or key.begins_with("gear"):temp.costume(key.to_int())
		temp.free()
	return Actor.models.get(id)

func store_mesh(game,spec,pose):
	if spec[0]=="chunk":
		if spec[1]>=targets.size():return
		var t=targets[spec[1]]
		if spec[2]>=t.parts.size():return
		var copy=clipped(t,spec[2],spec[3],spec[4])
		game.level.add_child(copy)
		copy.transform=pose
		copy.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		landed.append([spec,pose])
		return
	var key=str(spec)
	if not piles.has(key) or piles[key].visible_instance_count==256:
		var mesh=model(spec[1],spec[2]) if spec[0]=="fragment" else actor_mesh(spec[1])
		if not mesh:return
		var batch=MultiMeshInstance3D.new()
		game.level.add_child(batch)
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var buffer=MultiMesh.new()
		buffer.transform_format=MultiMesh.TRANSFORM_3D
		buffer.mesh=mesh
		buffer.instance_count=256
		buffer.visible_instance_count=0
		batch.multimesh=buffer
		if spec[0]=="body":batch.material_override=Sever.coat(spec[2]) if spec.size()>2 else preload("res://old/reactions_body.gd").resting(mesh.surface_get_material(0),3)
		piles[key]=buffer
	var mm=piles[key]
	if spec[0]=="fragment":
		var cell=Vector2i(Vector2(pose.origin.x,pose.origin.z).floor())
		if not loose_cells.has(cell):loose_cells[cell]=[]
		loose_cells[cell].append(landed.size())
		resting_batches[landed.size()]=[mm,mm.visible_instance_count,cell]
	mm.set_instance_transform(mm.visible_instance_count,pose)
	mm.visible_instance_count+=1
	landed.append([spec,pose])

func update(game,dt):
	bounce(dt)
	game.arena.timber.tick(game,dt)
	game.arena.setpiece.tick(game,dt)
	if dirty:
		game.reroute()
		game.origin=Vector2i(99,99)
		dirty=false
	for i in range(flying.size()-1,-1,-1):
		var f=flying[i]
		var node=f[0]
		f[1].y-=dt*15.8
		node.position+=f[1]*dt
		node.rotate(f[2],dt*f[3])
		var floor_y=f[5]+terrain.height(game.flat(node))
		if node.position.y<=floor_y and f[1].y<0:
			if f[5]!=.16:game.pyro.debris_hit(game,node.position,-f[1].y,node.has_meta("large_piece"))
			node.position.y=floor_y
			f[1]*=Vector3(.55,-.31,.55)
			f[3]*=.6
			if f[1].y<.7:
				flying.remove_at(i)
				settle(game,f)

func clipped(t,index,box,fracture):
	var source=t.parts[index]
	var copy=MeshInstance3D.new()
	copy.mesh=source.mesh
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://old/breach.gdshader")
	Geo.Paint.bind(mat,t.get("finish",Geo.Paint.object_type(t.kind)))
	mat.set_shader_parameter("axis",Vector2.from_angle(-t.yaw))
	mat.set_shader_parameter("anchor",t.pos)
	mat.set_shader_parameter("assembled",source.global_transform)
	mat.set_shader_parameter("detached",true)
	mat.set_shader_parameter("piece",box)
	mat.set_shader_parameter("fracture",fracture)
	if source.has_meta("coat"):Garage.dress(mat,source.get_meta("coat"))
	copy.material_override=mat
	return copy

# The tumbling chunks sample the same mesh as the standing structure. Their
# clipping coordinates stay in the original frame as the chunk spins away.
func eject(game,t,box,dir,fracture):
	var center=t.pos+Vector2(box.x,box.y).rotated(-t.yaw)
	for i in t.parts.size():
		var source=t.parts[i]
		if not source is MeshInstance3D or not source.visible:continue
		if t.kind=="house" and i>=2:continue
		var building=t.kind=="house"
		var origin=game.world(center,(3.18 if i==0 else 1.43) if building else .81)
		var pivot=Node3D.new()
		game.level.add_child(pivot)
		pivot.position=origin
		var copy=clipped(t,i,box,fracture)
		pivot.set_meta("large_piece",true)
		copy.set_meta("salvage",["chunk",t.bounds[0][3],i,box,fracture])
		pivot.add_child(copy)
		copy.global_transform=source.global_transform
		var out=t.pos.direction_to(center)
		var velocity=out*3.4+dir*(1.42 if i else 3.61)+out.orthogonal()*(1.8 if i else -2.6)
		launch(game,pivot,velocity,4.71 if i else 6.3,1.64 if building else 2.13,.33)
		flying.back()[3]=rng.randf_range(2.2,4.81)

func reveal_frame(game,t,box,index):
	if not t.kind in ["car","house"]:return
	var g=Geo.new()
	var charcoal="40332d"
	var beam="845534"
	var p=Vector2(box.x,box.y)
	var tips=[]
	if t.kind=="house":
		var along=absf(p.y)>.1
		var edge=-signf(p.y) if along else -signf(p.x)
		var half=box.w if along else box.z
		var width=box.z if along else box.w
		g.solid(Vector3(0,.022,0),Vector3(box.z*1.77,.039,box.w*1.59),"483932",.88,Vector3(0,rng.randf_range(-.48,.48),0),9)
		g.at(Vector3.ZERO,0 if along else PI*.5)
		for i in 8:
			var x=width*(-.89+1.78*i/7.)
			var len=rng.randf_range(.37,1.57)
			g.solid(Vector3(x,.089,edge*(half-.5*len)),Vector3(.169,.149,len),beam if i%2 else charcoal,.83,Vector3(.045,.033*i,.031),5)
		for side in [-1,1]:
			var post=Vector3(side*(width-rng.randf_range(.03,.28)),0,edge*(half-rng.randf_range(.17,.63)))
			var height=rng.randf_range(.68,1.59)
			g.rod(post,post+Vector3(.154*side,height,-.136),.094,charcoal,.61,5)
			tips.append(g.frame*(post+Vector3(.154*side,height,-.136)))
			g.rod(post+Vector3(0,.16,0),post+Vector3(-side*.68,.11,-.83*edge),.101,beam,.71,5)
			for i in 3:
				var end=Vector3(side*(width-.129),.17,-.179+.35*i)
				g.rod(end,end+Vector3(-side*.35,.154,.266),.073,"b6926b",.11,5)
		for i in 14:
			var x=rng.randf_range(-width*.9,width*.9)
			var z=rng.randf_range(-half*.9,half*.9)
			g.solid(Vector3(x,.167,z),Vector3(.198,.222,.342),[charcoal,"a0774e","7c7668"][i%3],.63,Vector3(.18,x,.26),5)
	else:
		var side=-1 if index<2 else 1
		var join_z=p.y-side*box.w
		if index>=2 and index<t.bounds.size()-2:join_z=p.y
		g.at(Vector3(0,0,join_z-p.y))
		for j in 9:
			g.solid(Vector3(.73*sin(j*2.4),.048,side*.26+.39*cos(j*2.4)),Vector3(.77+.32*cos(j),.059,.88),["362e29","3b302a","473127"][j%3],.78,Vector3(0,j*1.12,0),7)
		for s in [-1,1]:
			g.rod(Vector3(.68*s,.343,0),Vector3(.74*s,.207,side*.83),.076,"484444",.8,6)
			g.rod(Vector3(.69*s,.342,0),Vector3(.93*s,.746,side*.37),.049,"6a5644",.59)
			g.rod(Vector3(.94*s,.85,0),Vector3(1.18*s,.579,side*.42),.037,"9f6c46")
		for i in 7:
			var x=-.802+i*.25
			var curl=rng.randf_range(-.27,.46)
			g.solid(Vector3(x,.773+curl*.27,side*.164),Vector3(.243,.062,.473+curl),t.paint,.51,Vector3(curl*2,.04,curl),5)
			g.box(Vector3(x,.61,.026*side),Vector3(.238,.55,.103),["292727","50423b","60554a"][i%3],Vector3(.094,.084,.08))
			g.rod(Vector3(x,.765,.087*side),Vector3(x+.049,.326,side*rng.randf_range(.19,.59)),.026,"815439")
		g.solid(Vector3(0,.52,.156*side),Vector3(.85,.53,.545),"3e3936",.78)
		for i in 4:g.box(Vector3(.14*i-.213,.807,.171*side),Vector3(.079,.062,.414),"766959")
	var model=g.build(game.level)
	if t.kind=="car":model.scale.x=.48
	model.position=game.world(t.pos+p.rotated(-t.yaw))
	model.rotation.y=t.yaw
	for tip in tips:game.feel.spectacle.stake(model.transform*tip)


func loose_near(p,r,limit=42):
	var hits=[]
	var start=Vector2i((p-Vector2.ONE*r).floor())
	var span=ceili(2*r)+1
	for i in span:
		for j in span:
			for index in loose_cells.get(start+Vector2i(i,j),[]):
				var point=landed[index][1].origin
				var d=Vector2(point.x,point.z).distance_to(p)
				if d<r:hits.append([index,d,false])
				if hits.size()>=limit:return hits
	return hits

func kick(index,origin,force):
	if force<.06 or bouncing.has(index) or bouncing.size()>=64:return
	var pose=landed[index][1]
	var delta=Vector2(pose.origin.x,pose.origin.z)-origin
	var dir=delta.normalized() if delta.length()>.02 else Vector2.from_angle(index*2.4)
	var strength=minf(force,1.25)*(.61+.33*sin(index*2.13))
	bouncing[index]=[pose,dir*strength*2.62,0.,.39+strength*.42,strength]

func bounce(dt):
	for index in bouncing.keys():
		var b=bouncing[index]
		b[2]+=dt
		var t=minf(b[2]/b[3],1.)
		var pose=b[0]
		var displacement=b[1]*(1.-pow(1.-t,1.56))
		var y=absf(sin(t*PI*1.58))*(1.-t)*b[4]*1.82
		var from=Vector2(pose.origin.x,pose.origin.z)
		y+=terrain.height(from+displacement)-terrain.height(from)
		pose.origin+=Vector3(displacement.x,y,displacement.y)
		pose.basis=Basis(Vector3.UP,t*b[4]*5.34)*pose.basis
		var slot=resting_batches[index]
		slot[0].set_instance_transform(slot[1],pose)
		if t>=1.:
			landed[index][1]=pose
			var cell=Vector2i(Vector2(pose.origin.x,pose.origin.z).floor())
			if slot[2]!=cell:
				loose_cells[slot[2]].erase(index)
				if not loose_cells.has(cell):loose_cells[cell]=[]
				loose_cells[cell].append(index)
				slot[2]=cell
			bouncing.erase(index)

