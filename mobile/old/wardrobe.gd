extends RefCounted
# What a person wears, as data, and one merged mesh per bone built from it.
# Every drawn layer is cached by key, so a pickup only redraws the bone it
# changes and a fully geared hero costs the same draw calls as a bare one.
const T=preload("res://old/tailor.gd")
const A=preload("res://old/attire.gd")
const Flesh=preload("res://old/flesh.gd")
const Heads=preload("res://old/heads.gd")
const Gear=preload("res://old/trappings.gd")
const Physique=preload("res://old/physique.gd")
const Paint=preload("res://old/art/materials.gd")
const CLOTH=preload("res://old/art/wear.gdshader")
const BONES=["torso","head","upper0","upper1","fore0","fore1","thigh0","thigh1","calf0","calf1"]
const SQUAD=[0,2,4,3,9,10,6,8,14,15]
const ARMED=[0,8,9,19]
# ffe9c0 as light, and its strength.
const HALO=Vector4(1.,.81,.53,1.5)
static var drawn={}
static var meshes={}
static var calm=false

static func bare(id):
	return {"id":id,"tone":-1,"rank":0,"medal":false,"gear":[1,1,1,1,1],"rise":[0,0,0,0,0],"loot":[],"pacts":[],"parts":[],"kit":-1,"armor":0,"tool":0,"tools":0,"flare":-1,"calls":0,"relic":-1,"serum":false,"hurt":0,"dress":0}

# Everything visible on the player right now.
static func spec(g):
	var on=g.op.enabled
	var o=bare(("j%d"%g.op.s.job) if on else ("p%d"%clampi(g.pilot,0,10)))
	for i in g.parts.size():o.parts.append([g.parts[i],mini(5,g.ranks[i]) if i<g.ranks.size() else 1])
	if g.state!="menu":
		o.armor=clampi(g.armor,0,4)
		o.tool=g.tool
		o.tools=clampi(g.tools,0,3)
	o.serum=g.supply.infection
	var relic=g.story.relics
	if g.story_mode and relic.active and relic.active.done:o.relic=relic.slot
	if on:
		var job=g.op.s.job
		var b=g.op.build
		var Rank=preload("res://old/mastery.gd")
		var skin=g.account.uniforms.get(job,0)
		o.rank=skin if skin>=0 and skin<4 and Rank.zones(g.account,job)>=Rank.MINIMUM[skin] else 0
		o.medal=g.account.service.get(job,{}).get("cross",false)
		o.gear=b.s.gear.duplicate()
		for i in 5:o.rise[i]=mini(2,b.s.rise.gear[i])
		for i in b.s.loot.size():
			if b.s.loot[i]>0:o.loot.append([i,mini(3,b.s.loot[i])])
		var cursed=b.s.get("pacts",[])
		for i in cursed.size():
			if cursed[i]:o.pacts.append(i)
		if g.op.s.calls>0 and g.state!="menu":
			o.flare=g.op.s.support
			o.calls=mini(3,g.op.s.calls)
	else:o.kit=g.gear
	var state=g.player.wear
	if state:
		# Open wounds follow the blood option. Bandages stay either way.
		o.hurt=state.hurt if g.blood else 0
		o.dress=state.dress
	return o

static func layers(bone,o):
	var st=A.look(o.id)
	if o.tone>=0:
		st=st.duplicate()
		st.tone=o.tone
		st.hair=o.tone
	var id="%s:%d:%d"%[o.id,o.rank,o.tone]
	var rank=o.rank
	var list=[]
	var side=bone.right(1).to_int() if bone[-1] in ["0","1"] else 0
	var s=2*side-1
	var worn={}
	for row in o.loot:worn[row[0]]=row[1]
	var gear=o.gear
	var rise=o.rise
	var mutant=o.id=="j5"
	var add=func(key,fn):list.append([key,fn])
	var spot=bone.left(-1) if bone[-1] in ["0","1"] else bone
	match spot:
		"torso":
			var w=st.get("w",1.)
			var fit=func(key,fn):list.append(["%.2f:"%w+key,func(g):
				g.stretch(w,1.,w)
				fn.call(g)])
			fit.call("body"+id,func(g):
				if not Flesh.on:A.torso(g,st,rank)
				A.tail(g,st,rank))
			if gear[1]<3 or st.pad in ["massive","growth","bone"]:fit.call("pads"+id,func(g):A.pads(g,st,rank))
			add.call("pack"+id,func(g):
				g.stretch(w,1.,1.)
				A.pack(g,st,rank))
			fit.call("vest%s%d%d"%[st.c,gear[1],rise[1]],func(g):Gear.vest(g,st,gear[1],rise[1]))
			add.call("set%d%d"%[gear[3],rise[3]],func(g):Gear.relay_pack(g,gear[3],rise[3]))
			add.call("frame%d%d"%[gear[4],rise[4]],func(g):Gear.summon(g,gear[4],rise[4]))
			if rank or o.medal:fit.call("badge%d%s"%[rank,o.medal],func(g):Gear.badge(g,st,rank,o.medal))
			if o.armor:fit.call("tile%d"%o.armor,func(g):Gear.plates(g,o.armor))
			var tips=[]
			var rounds=0
			for i in ARMED:
				if worn.has(i):
					tips.append(Gear.TIPS[i])
					rounds+=worn[i]
			if tips:
				fit.call("sling%s%d"%[tips,mini(2,rounds)],func(g):Gear.sling(g,1,tips,1))
				if rounds>=3:fit.call("sling-%s"%[tips],func(g):Gear.sling(g,-1,tips,1))
			for i in worn:
				if i in ARMED or i in Gear.ON_HEAD or i in Gear.ON_RIGHT or i in Gear.ON_LEFT or i in Gear.ON_THIGH or i in Gear.ON_CALF:continue
				fit.call("item%d-%d"%[i,worn[i]],func(g):Gear.item(g,i,worn[i]))
			if o.tools:fit.call("tool%d-%d"%[o.tool,o.tools],func(g):Gear.tool(g,o.tool,o.tools))
			if o.flare>=0:fit.call("call%d-%d"%[o.flare,o.calls],func(g):Gear.beacon(g,o.flare,o.calls))
			if o.relic>=0:fit.call("relic%d"%o.relic,func(g):Gear.relic(g,o.relic))
			if o.serum:fit.call("serum",func(g):Gear.serum(g))
		"head":
			add.call("face"+id,func(g):Heads.draw(g,st,rank))
			add.call("comm%s%d%d"%[st.head,gear[3],rise[3]],func(g):Gear.relay_head(g,st,gear[3],rise[3]))
			for i in Gear.ON_HEAD:
				if worn.has(i):add.call("item%d-%d"%[i,worn[i]],func(g):Gear.item(g,i,worn[i]))
		"upper":
			if Flesh.keeps(st,s):add.call("arm%s:%d"%[id,s],func(g):A.upper(g,st,s,rank))
		"fore":
			if Flesh.keeps(st,s):add.call("fore%s:%d"%[id,s],func(g):A.fore(g,st,s,rank))
			add.call("glove%d%d:%d"%[gear[0],rise[0],s],func(g):Gear.glove(g,s,gear[0],rise[0]))
			for i in (Gear.ON_LEFT if side else Gear.ON_RIGHT):
				if worn.has(i):add.call("item%d-%d"%[i,worn[i]],func(g):Gear.item(g,i,worn[i],s))
		"thigh":
			if not Flesh.on:add.call("thigh%s:%d"%[id,s],func(g):A.thigh(g,st,s,rank))
			add.call("cuisse%s%d%d:%d"%[st.c,gear[1],rise[1],s],func(g):Gear.leg_plate(g,st,s,gear[1],rise[1]))
			if worn.has(6):add.call("item106-%d:%d"%[worn[6],s],func(g):Gear.item(g,106,worn[6],s))
			if worn.has(22) and side:add.call("item22-%d"%worn[22],func(g):Gear.item(g,22,worn[22],s))
		"calf":
			if not Flesh.on:add.call("shin%s:%d"%[id,s],func(g):A.shin(g,st,s,rank))
			add.call("boot%d%d:%d"%[gear[2],rise[2],s],func(g):Gear.boots(g,s,gear[2],rise[2]))
			for i in Gear.ON_CALF:
				if worn.has(i) and (i!=29 or not side):add.call("item%d-%d:%d"%[i,worn[i],s],func(g):Gear.item(g,i,worn[i],s))
	# Pieces that name the one bone they grow on.
	var here={"torso":"torso","head":"head","upper1":"left","fore0":"right","thigh0":"thigh","calf0":"calf"}.get(bone,"")
	for row in o.parts:
		if Gear.PART_BONE.get(row[0],"torso")==here:add.call("organ%d-%d%s"%[row[0],row[1],mutant],func(g):Gear.organ(g,row[0],row[1],mutant))
	for i in o.pacts:
		if Gear.PACT_BONE[i]==here:add.call("pact%d"%i,func(g):Gear.pact(g,i))
	if o.kit>=0:
		var at=Gear.KIT_BONE[o.kit]
		if at==here or (at=="left" and bone=="fore1") or (at=="calf" and spot=="calf"):add.call("kit%d"%o.kit,func(g):Gear.kit(g,o.kit))
	if here and (o.hurt or o.dress):
		var tone=A.skin(st)
		add.call("wound%s%d%d%s"%[here,o.hurt,o.dress,tone],func(g):Gear.wound(g,here,o.hurt,o.dress,tone))
	return list

static func mesh(bone,o):
	var list=layers(bone,o)
	# Clothes of a class are cut to its own body, see physique.gd.
	var own=o.id if o.id[0]=="j" or Flesh.on else ""
	var key=own+bone+"|"+"|".join(list.map(func(row):return row[0]))
	if meshes.has(key):return meshes[key]
	var v=PackedVector3Array()
	var n=PackedVector3Array()
	var c=PackedColorArray()
	for row in list:
		var id=own+bone+row[0]
		if not drawn.has(id):
			var g=T.new()
			row[1].call(g)
			Physique.fit(g,o.id,bone,row[0])
			if Flesh.on:Flesh.tailor(g,o.id,bone,row[0])
			drawn[id]=[g.vertices,g.normals,g.colors]
		var part=drawn[id]
		v.append_array(part[0])
		n.append_array(part[1])
		c.append_array(part[2])
	if v.is_empty():
		meshes[key]=ArrayMesh.new()
		return meshes[key]
	var data=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=v
	data[Mesh.ARRAY_NORMAL]=n
	data[Mesh.ARRAY_COLOR]=c
	var result=ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	result.surface_set_material(0,Paint.surface(Paint.UNIFORM))
	# Long runs pass through many looks. Bodies in use keep their own reference.
	if meshes.size()>200:forget()
	meshes[key]=result
	return result

static func forget():
	meshes.clear()
	drawn.clear()

static func bone(a,name):
	var i=name.right(1).to_int()
	match name.left(-1):
		"upper":return a.arms[i]
		"fore":return a.fores[i]
		"thigh":return a.thighs[i]
		"calf":return a.calves[i]
	return a.head if name=="head" else a.torso

static func dress(a,o):
	if a.look==o:return false
	if not a.fabric:
		a.fabric=ShaderMaterial.new()
		a.fabric.shader=CLOTH
		Paint.bind(a.fabric,Paint.UNIFORM)
	for name in BONES:
		var node=bone(a,name)
		node.mesh=mesh(name,o)
		node.material_override=a.fabric
	a.look=o.duplicate(true)
	Physique.shape(a,o.id)
	if Flesh.on:Flesh.clothe(a,o)
	var orbs=o.rise[4]
	while a.orbs.size()>orbs:a.orbs.pop_back().queue_free()
	while a.orbs.size()<orbs:
		var node=MeshInstance3D.new()
		if not meshes.has("minion"):
			var g=T.new()
			Gear.minion(g)
			meshes["minion"]=g.mesh(Paint.MACHINE)
		node.mesh=meshes["minion"]
		node.material_override=a.fabric
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		a.add_child(node)
		a.orbs.append(node)
	return true

static func outfit(a,id,tone=-1,rank=0):
	var o=bare(id)
	o.tone=tone
	o.rank=rank
	dress(a,o)
	# The squad is teal at a glance.
	if id.begins_with("a"):a.fabric.set_shader_parameter("clan",Vector4(.24,.66,.53,.5))

# Loose cloth trails behind the body and swings through when it stops or turns.
static func motion(a,dt):
	if not a.fabric:return
	for i in a.orbs.size():
		var t=a.breath*.8+i*PI
		a.orbs[i].position=Vector3(sin(t)*.7,2.02+.07*sin(a.breath*1.7+i*2.),cos(t)*.62)
		a.orbs[i].rotation.y=t+PI*.5
	if dt<=0.:return
	var p=a.global_position
	var v=(p-a.last_place)/dt if a.last_place!=Vector3.INF else Vector3.ZERO
	a.last_place=p
	if v.length_squared()>400.:v=Vector3.ZERO
	var turn=clampf(wrapf(a.rotation.y-a.last_turn,-PI,PI)/dt,-7.,7.)
	a.last_turn=a.rotation.y
	var goal=-v*.052+Vector3(cos(a.rotation.y),0,-sin(a.rotation.y))*turn*.016
	goal=goal.limit_length(.34)
	# A light spring: overshoots once, then settles.
	a.drift_speed+=((goal-a.drift)*95.-a.drift_speed*11.)*minf(dt,.034)
	a.drift+=a.drift_speed*minf(dt,.034)
	a.drift=a.drift.limit_length(.42)
	var k=.35 if calm else 1.
	a.fabric.set_shader_parameter("sway",a.drift*k)
	a.fabric.set_shader_parameter("flutter",(.011+.006*minf(5.,v.length()))*k)
	a.fabric.set_shader_parameter("ground",p.y)

# --- Weather, blood and wounds -----------------------------------------------
static func fresh(g):
	return {"blood":0.,"dust":.06,"wet":0.,"soot":0.,"hurt":0,"dress":0,"low":1.,"hp":g.player.health,"kills":g.kills,"booms":g.fx_field.stats.explosions,"rolls":0.,"wait":0.}

static func restore(g):
	# Every level draws its people afresh, so old looks are let go here.
	if meshes.size()>60:forget()
	var state=fresh(g)
	var old=g.op.s.get("wear",{}) if g.op.enabled else {}
	# A new sector means a wash and clean dressings.
	if old.get("place",[])==[g.room,g.op.s.map]:
		for key in ["blood","dust","wet","soot","hurt","dress"]:state[key]=old.get(key,state[key])
	g.player.wear=state

static func rain(g):
	var sky=g.op.weather
	return clampf(sky.now.get("wet",0.),0.,1.) if g.op.enabled and sky.active else 0.

static func tick(g,dt):
	var a=g.player
	if a.wear.is_empty():restore(g)
	var w=a.wear
	calm=g.reduced
	a.fabric.set_shader_parameter("halo",HALO)
	var ratio=a.health/maxf(1.,g.max_health())
	var lost=w.hp-a.health
	if lost>0.:
		w.blood+=lost*.005
		if g.death_reason in ["FIRE","BLAST","BARREL"]:w.soot+=.22
	elif a.health-w.hp>=10.:a.Poses.play(a,"mend","needle")
	if g.op.enabled:
		var up=g.op.build.s.revived
		if up and not w.get("up",true):a.Poses.play(a,"rise")
		w["up"]=up
	a.Poses.tick(dt)
	w.hp=a.health
	if g.kills>w.kills:
		w.kills=g.kills
		if g.fallen and is_instance_valid(g.fallen[-1]) and g.flat(g.fallen[-1]).distance_squared_to(g.flat(a))<8.5:w.blood+=.05
	if g.fx_field.stats.explosions!=w.booms:
		w.booms=g.fx_field.stats.explosions
		if g.fx_field.smoke:
			var d=g.fx_field.smoke[-1][0].distance_to(g.flat(a))
			w.dust+=.22*maxf(0.,1.-d/7.5)
			w.soot+=.3*maxf(0.,1.-d/4.5)
	var pour=rain(g)
	w.wet=move_toward(w.wet,pour,dt*(.16 if pour>w.wet else .035))
	w.dust+=dt*.0032*a.stride_weight*(1.-w.wet)+(dt*.32 if a.roll_elapsed>=0. else 0.)
	var wash=dt*.012*pour
	w.dust=clampf(w.dust-wash*2.,0.,.85)
	w.blood=clampf(w.blood-wash,0.,.42)
	w.soot=clampf(w.soot-wash*.5,0.,.85)
	var hurt=2 if ratio<.25 else (1 if ratio<.5 else 0)
	if hurt>w.hurt:w.hurt=hurt
	elif hurt<w.hurt:
		w.dress=maxi(w.dress,w.hurt)
		w.hurt=hurt
	a.limp=move_toward(a.limp,float(hurt==2),dt*2.)
	a.fabric.set_shader_parameter("grime",Vector4(w.blood*[0.,.55,1.][clampi(int(g.blood),0,2)],w.dust,w.wet,w.soot))
	w.wait-=dt
	if w.wait<=0.:
		w.wait=.1
		dress(a,spec(g))
		if g.op.enabled:g.op.s["wear"]={"place":[g.room,g.op.s.map],"blood":w.blood,"dust":w.dust,"wet":w.wet,"soot":w.soot,"hurt":w.hurt,"dress":w.dress}
