extends "operation.gd"
# Combat feel: every death, reaction, arrival, class effect, unit state, blood
# level, camera push, direction hint, loot light and wardrobe rule.
const Body=preload("res://reactions_body.gd")
const Rags=preload("res://rags.gd")
const OUT="feel-"
var ended=""

func place(kind,p,variant=0,face=null):
	g.spawn(kind,p,variant,true)
	var z=g.enemies.back()
	z.position=g.surface(p)
	z.stride=1.
	z.feel.erase("enter")
	var to=(face if face!=null else g.flat(g.player))-p
	z.rotation.y=atan2(to.x,to.y)
	Rags.dress(g,z)
	z.feel.gait=0
	z.animate(0.,0.,0.)
	return z

func clean():
	for z in g.enemies+g.fallen:
		if is_instance_valid(z):z.queue_free()
	for d in g.drops.duplicate():g.remove_drop(d)
	g.enemies.clear()
	g.fallen.clear()
	g.numbers.clear()
	g.feel.gore.marks.clear()

func frames(n,dt=1./60.):
	for i in n:
		g.update_fallen(dt)
		g.update_effects(dt)
		g.feel.tick(g,dt)
	g.track(.1)

# Several moments of one event, side by side.
func strip(label,moments,advance,zoom=6.4):
	if DisplayServer.get_name()=="headless":
		for t in moments:advance.call(t)
		return
	var tiles=[]
	for t in moments:
		advance.call(t)
		g.track(.1)
		g.camera.size=zoom
		g.hud.visible=false
		await process_frame
		await RenderingServer.frame_post_draw
		var im=root.get_texture().get_image()
		tiles.append(im.get_region(Rect2i(im.get_width()/2-250,im.get_height()/2-190,500,400)))
	g.hud.visible=true
	var sheet=Image.create(500*tiles.size(),400,false,tiles[0].get_format())
	for i in tiles.size():sheet.blit_rect(tiles[i],Rect2i(0,0,500,400),Vector2i(500*i,0))
	sheet.save_png(ProjectSettings.globalize_path("res://../qa/"+OUT+label+".png"))

func enter():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.016)

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	enter()
	clean()
	var only=OS.get_environment("QA_PART")
	for part in ["deaths","reactions","arrivals","walls","wardrobe","rules","units","classes","options","sound"]:
		if only=="" or part in only.split(","):
			ended=""
			await call(part)
			check(ended==part,"part stopped early: "+part)
	await done()

func open_ground():
	# A clear stretch of road, away from the relay.
	for x in [6.,-6.,12.,-12.,18.,-18.,24.,-24.]:
		var p=g.expedition.Horde.District.street(x,0.)
		var ok=true
		for i in 12:
			var q=p+Vector2.from_angle(i*TAU/12)*3.2
			if not g.resolve(q,.5).is_equal_approx(q):ok=false
		if ok:return p
	return g.flat(g.player)

func deaths():
	var spot=open_ground()
	g.player.position=g.surface(spot)
	var axis=Vector2(1,0)
	var seen=[]
	for style in Body.ENDS.size():
		clean()
		var z=place(8 if style==Body.HOUND else [1,2,3,4,5][style%5],spot+Vector2(0,1.4),0)
		if style==Body.SLUMP:
			z.crippled=true
			z.animate(0.,0.,0.)
		g.kills=1
		var hp=z.health
		g.damage(z,hp+5.,Vector2(.3,1.).normalized(),false,false,"FIELD")
		check(z in g.fallen and z.feel.has("end"),"no fall "+Body.ENDS[style])
		z.feel.end.style=style
		z.feel.end.len=Body.LENGTH[style]
		z.feel.end.from=g.feel.body.grab(z)
		if style==Body.FIRE:g.feel.body.coat(z,"burn")
		if style==Body.ICE:g.feel.body.coat(z,"ice")
		var last=[0.]
		var length=Body.LENGTH[style]
		await strip("death-"+Body.ENDS[style].to_lower(),[.12,.38,.62,.85,1.,2.2],func(t):
			frames(maxi(1,roundi((t-last[0])*length*60.)))
			last[0]=t)
		# Recorded falls last as long as they were danced.
		for k in 5:
			if not z.feel.end.has("still"):frames(60)
		check(z.feel.end.has("still"),"never settles "+Body.ENDS[style])
		check(z.position.y<.6,"hangs in the air %s %.2f"%[Body.ENDS[style],z.position.y])
		if style!=Body.WALL:
			var top=z.head.global_position.y if is_instance_valid(z.head) and z.head.get_parent()==z.torso else 0.
			# A recorded fall moves the bones, the joints stay where they were.
			if z.flesh and not z.flesh.rigid and not z.flesh.puppet:top=(z.flesh.bones.global_transform*z.flesh.bones.get_bone_global_pose(z.flesh.HEAD)).origin.y
			check(top<.95,"does not lie down %s %.2f"%[Body.ENDS[style],top])
	# The source picks the style.
	clean()
	for row in [["burning",Body.FIRE],["frozen",Body.ICE],["poison",Body.ACID]]:
		var z=place(1,spot+Vector2(0,1.4))
		z.set(row[0],2.)
		z.health=9
		g.damage(z,14,Vector2.DOWN,false,false,"STATUS")
		check(z.feel.end.style==row[1],"style "+row[0])
	var a=place(1,spot+Vector2(0,1.4))
	g.damage(a,9000,Vector2.DOWN,false,false,"ARC")
	check(a.feel.end.style==Body.SHOCK,"arc style")
	var b=place(1,spot+Vector2(0,1.4))
	g.damage(b,9000,Vector2.DOWN,false,false,"GRENADE")
	check(b.feel.end.style==Body.BLAST,"blast style")
	var kinds={}
	for i in 100:
		var z=place(1+i%5,spot+Vector2(0,1.4))
		z.health=20
		z.hit_side=[-.8,.8,.1][i%3]
		g.damage(z,22,Vector2.from_angle(i*.7),i%7==0,false,"FIELD")
		kinds[z.feel.end.style]=true
	check(kinds.size()>=5,"bullet deaths repeat "+str(kinds.keys()))
	ended="deaths"

func reactions():
	var spot=open_ground()
	g.player.position=g.surface(spot)
	for kind in 5:
		clean()
		var z=place(1+kind%3,spot+Vector2(0,1.2))
		var before=[z.stagger,z.cooldown,z.knock,z.scale]
		z.feel.hit=[kind,0.,.5,1.,1.,1.]
		var last=[0.]
		await strip("hit-"+["head","shoulder","gut","knee","reel"][kind],[.02,.1,.2,.34,.52],func(t):
			var dt=t-last[0]
			last[0]=t
			z.position=g.surface(g.flat(z))
			z.animate(dt,0.,0.)
			g.feel.posed(g,z,dt)
			frames(1,dt))
		check(before==[z.stagger,z.cooldown,z.knock,z.scale],"reaction changed combat values")
		check(not z.feel.has("hit"),"reaction never ends")
	clean()
	# Damage, stagger and knock-back numbers are those of the shared formula.
	var z=place(1,spot+Vector2(0,1.4))
	var hp=z.health
	g.damage(z,10,Vector2.DOWN)
	check(z.health==hp-10 and is_equal_approx(z.stagger,.61) and is_equal_approx(z.knock.length(),1.26/z.scale.x),"hit numbers")
	check(z.feel.has("hit"),"no reaction")
	ended="reactions"

func arrivals():
	clean()
	g.player.position=g.surface(open_ground())
	g.refresh_flow(g.flat(g.player))
	var ent=g.feel.entrances
	var found={}
	var steps=range(-36,37,3).map(func(x):return g.expedition.Horde.District.street(x,0.))
	if g.arena.area:
		# A wide region has no single street: walk its doors
		steps=g.story.district.buildings.map(func(b):return b[0]+Vector2.DOWN.rotated(-b[3])*7.)
	for q in steps:
		g.player.position=g.surface(g.resolve(g.within_map(q),.4))
		g.refresh_flow(g.flat(g.player))
		for s in ent.spots(g):
			check(s.p.distance_to(g.flat(g.player))>ent.NEAR and g.flow.has(g.nav_cell(s.p)),"arrival place")
			# Prefer a spot no roof hides from the camera.
			var clear=1e9
			for b in g.story.district.buildings:clear=minf(clear,b[0].distance_to(s.p))
			if not found.has(s.kind) or s.kind=="car" and clear>found[s.kind][1]:found[s.kind]=[s,clear]
	print("arrival kinds ",found.keys())
	check(found.has("car") and found.has("door"),"places "+str(found.keys()))
	for kind in ["dig","rise","car","door","vault","feed"]:
		clean()
		var row={}
		var p=open_ground()+Vector2(0,1.)
		if found.has(kind):
			row=found[kind][0].duplicate()
			p=row.p
		elif kind in ["car","door","vault"]:
			if kind!="vault":continue
			row={"kind":"vault","p":p,"from":p-Vector2(0,2.2),"key":-1}
		elif kind=="feed":row={"from":p+Vector2(.7,.2)}
		g.player.position=g.surface(p)
		var z=place(2,p)
		if kind=="feed":
			z.set_meta("sleep",4.5)
			Rags.carcass(g,row.from,.6)
		ent.begin(g,z,kind,row)
		if kind=="feed":z.rotation.y=atan2(row.from.x-p.x,row.from.y-p.y)
		g.player.visible=false
		var last=[0.]
		var total=ent.TIME[kind] if kind!="feed" else 4.
		var marks=[.1,.35,.55,.7,.85,1.02]
		await strip("enter-"+kind,marks,func(t):
			while last[0]<t:
				last[0]+=.02
				ent.step(g,z,.02*total)
				frames(1,.02*total))
		g.player.visible=true
		if kind=="feed":
			g.damage(z,3,Vector2.UP)
			ent.step(g,z,.02)
			check(z.feel.enter[0]=="rise","meal does not end")
		else:
			check(not z.feel.has("enter") and z.visible and g.flat(z).distance_to(p)<.1,"arrival unfinished "+kind)
	# The wave keeps its count and budget while arrivals are used.
	clean()
	# Wrecks and house doors are the gates of a wide region: stand near one.
	for t in g.arena.wreckage.targets:
		if t.kind!="car" and t.kind!="house":continue
		g.player.position=g.surface(g.resolve(t.pos+Vector2(0,12),.4))
		g.refresh_flow(g.flat(g.player))
		if ent.spots(g):break
	var h=g.expedition.horde
	h.lane=0
	h.issued=3
	ent.used={}
	var before=g.enemies.size()
	var at=ent.offer(g,g.flat(g.player)+Vector2(11,0),3)
	check(ent.gate!=null,"no gate offered")
	h.deploy(g,at,1,true)
	ent.admit(g,before)
	check(g.enemies.size()<=before+1 and h.issued<=4,"budget")
	ended="arrivals"

func walls():
	clean()
	var b=g.story.district.buildings[0]
	var face=b[0]+(Vector2(2.4,2.67+.9)*b[4].footprint).rotated(-b[3])
	var into=Vector2(0,-1).rotated(-b[3])
	g.player.position=g.surface(face-into*1.3)
	for i in 3:
		var z=place(1+i,face+into.orthogonal()*(i-1)*.9,0)
		g.damage(z,9000,into,i==1,false,"FIELD")
	print("wall marks ",g.feel.gore.marks.map(func(m):return m[4]))
	check(g.feel.gore.marks.any(func(m):return m[7]!=null),"no wall blood")
	var last=[0.]
	await strip("wall",[.2,1.,3.,7.],func(t):
		frames(roundi((t-last[0])*30.),1./30.)
		last[0]=t)
	# Marks leave with the wall that carried them.
	var shown=g.feel.gore.marks.filter(func(m):return m[7]!=null and m[9]).size()
	b[4].intact=false
	frames(60)
	check(shown>0 and g.feel.gore.marks.filter(func(m):return m[7]!=null and m[9]).is_empty(),"blood floats")
	b[4].intact=true
	ended="walls"

func wardrobe():
	clean()
	var spot=open_ground()
	var first=Rags.PLACES
	for set_id in first.size():
		clean()
		g.feel.ambience.place=set_id
		for i in 12:
			g.spawn(1+i%5,spot+Vector2(-3.6+1.45*(i%6),-1.3 if i<6 else 1.),0,true)
			var z=g.enemies.back()
			z.position=g.surface(spot+Vector2(-3.6+1.45*(i%6),-1.3 if i<6 else 1.))
			z.set_meta("look",i*7919+set_id*31+i)
			z.rotation.y=.2*sin(i)
			Rags.dress(g,z)
			z.animate(.2,2.,0.)
			g.feel.posed(g,z,.016)
		g.player.visible=false
		g.player.position=g.surface(spot)
		await strip("wardrobe-%d"%set_id,[0],func(_t):frames(1),7.6)
		var size=g.enemies.map(func(z):return z.scale)
		check(g.enemies.all(func(z):return z.feel.has("fit")),"undressed")
		for z in g.enemies:check(is_equal_approx(z.scale.x,[1.,1.,1.06,.94,.98,1.04][z.kind]),"hit width")
	g.player.visible=true
	g.feel.ambience.setup(g)
	# Same look, same mesh. A severed sleeve can be rebuilt after a load.
	clean()
	var a=place(1,spot)
	var b=place(1,spot+Vector2(1.5,0))
	b.feel.erase("seed")
	b.set_meta("look",a.get_meta("look"))
	Rags.dress(g,b)
	check(a.torso.mesh==b.torso.mesh,"meshes are not shared")
	var id=a.arms[1].get_meta("salvage")[1]
	g.Actor.models.erase(id)
	check(g.arena.wreckage.actor_mesh(id)!=null,"sleeve lost")
	var look=a.get_meta("look")
	g.expedition.dirty=false
	resume()
	await process_frame
	check(g.enemies.any(func(z):return z.get_meta("look",-1)==look),"clothes change after a load")
	ended="wardrobe"

func rules():
	clean()
	# Hit stop and camera pushes respect the options.
	g.preview=false
	g.reduced=false
	var z=place(1,g.flat(g.player)+Vector2(3,0))
	z.set_meta("elite",3)
	z.set_meta("strains",[3])
	g.damage(z,90000,Vector2.RIGHT)
	check(g.feel.hold>0. and g.feel.flow(g,.016)<.016,"no hit stop")
	g.feel.hold=0.
	g.reduced=true
	g.feel.stop(g,.1)
	check(g.feel.hold==0.,"hit stop with reduced motion")
	g.reduced=false
	g.preview=true
	g.shake_setting=0
	g.feel.push=Vector2.ZERO
	g.feel.speed=Vector2.ZERO
	g.feel.nudge(g,Vector2.RIGHT,1.)
	check(g.feel.speed==Vector2.ZERO,"push with shake off")
	g.shake_setting=2
	g.feel.nudge(g,Vector2.RIGHT,.1)
	var far=0.
	for i in 60:
		g.feel.tick(g,1./60.)
		far=maxf(far,g.feel.push.length())
	check(far>.01 and far<.2 and g.feel.push.length()<.01,"push %.3f rest %.4f"%[far,g.feel.push.length()])
	g.feel.wounds.clear()
	g.hurt=0.
	g.dash_time=0.
	g.injure(12,"INFECTED",g.flat(g.player)+Vector2(4,0))
	g.hurt=0.
	g.injure(24,"INFECTED",g.flat(g.player)+Vector2(-3,-4))
	check(g.feel.wounds.size()==2,"direction hints")
	g.player.health=80
	await snap("feel-hints")
	# Loot light.
	g.bag.on=false
	for i in 5:g.drop(g.flat(g.player)+Vector2(-3.+i*1.5,-2.4),[0,5,12,19,4][i])
	g.feel.tick(g,.016)
	check(g.feel.beams.size()>=5,"loot light")
	for i in 30:g.update_sparks(.016)
	await snap("feel-loot")
	for d in g.drops.duplicate():g.remove_drop(d)
	g.feel.tick(g,.016)
	check(g.feel.beams.is_empty(),"light without loot")
	for part in 20:check(g.feel.rank(g,part) in range(1,5),"rank")
	ended="rules"

func units():
	clean()
	var spot=open_ground()
	g.player.position=g.surface(spot)
	var team=g.op.team
	for u in team.units.duplicate():
		u.node.queue_free()
		u.ring.queue_free()
		team.units.erase(u)
	team.add(g,0,1,spot+Vector2(-1.9,1.),-1.,"class")
	team.add(g,1,0,spot+Vector2(1.7,1.),-1.,"class")
	team.add(g,2,1,spot+Vector2(0,2.),-1.,"class")
	team.add(g,3,0,spot+Vector2(3.2,-.6),-1.,"class")
	g.feel.tick(g,.016)
	for u in team.units:
		u.node.position=g.surface(g.flat(u.node),.71 if u.family==1 else 0.)
	var home=team.units[0].node.position
	var last=[0.]
	var step=[0]
	await strip("units",[0.,.03,.2,.6,1.2,2.6],func(t):
		if step[0]==1:
			for u in team.units:u["rounds"]=u.get("rounds",0)+1
		if step[0]==2:
			for u in team.units:u.hp=roundi(u.maxhp*.2)
		if step[0]==3:
			for u in team.units.duplicate():
				u.hp=0
			team.tick(g,.016)
		step[0]+=1
		frames(maxi(1,roundi((t-last[0])*60.)))
		last[0]=t,7.4)
	# Soldiers have their own last pose, see poses.gd bury.
	check(team.units.is_empty() and g.feel.machines.wrecks.size()==2 and g.fallen.size()==1,"lost units %d %d"%[g.feel.machines.wrecks.size(),g.fallen.size()])
	ended="units"

func classes():
	clean()
	var spot=open_ground()
	g.player.position=g.surface(spot)
	var b=g.op.build
	var used={}
	for job in 16:
		clean()
		for i in 3:place(1+i,spot+Vector2(3.4*cos(i*2.1+.4),2.3*sin(i*2.1+.4)))
		for u in g.op.team.units.duplicate():
			u.node.queue_free()
			u.ring.queue_free()
			g.op.team.units.erase(u)
		b.job=job
		b.s.ultimate=job%2==1
		b.s.cool=0.
		b.s.active=0.
		g.job=job
		g.refresh_outfit()
		g.feel.powers.rows.clear()
		b.activate(g)
		check(b.s.active>0. and not g.feel.powers.rows.is_empty(),"class effect %d"%job)
		var shapes={}
		for r in g.feel.powers.rows:shapes[r[0]]=true
		var keys=shapes.keys()
		keys.sort()
		used[str(keys)+g.feel.powers.HUE[job]]=true
		var last=[0.]
		await strip("class-%02d"%job,[.12,.45,1.1],func(t):
			for i in roundi((t-last[0])*60.):
				b.tick(g,1./60.)
				frames(1)
			last[0]=t,8.6)
		check(g.feel.powers.rows.size()<=151,"effect budget")
		for i in 260:g.feel.powers.tick(g,.05) if b.s.active<=0. else b.tick(g,.05)
		b.s.active=0.
		for i in 60:g.feel.powers.tick(g,.05)
		check(g.feel.powers.rows.is_empty(),"effect stays %d"%job)
	check(used.size()==16,"classes share a look")
	ended="classes"

func options():
	clean()
	for level in 3:
		g.blood=level
		clean()
		var z=place(1,g.flat(g.player)+Vector2(2,0))
		g.damage(z,9000,Vector2.RIGHT,false,false,"FIELD")
		check(g.feel.gore.marks.is_empty()==(level==0),"blood option %d"%level)
	g.blood=2
	g.reduced=true
	for i in 90:g.feel.gore.pool(g,Vector2(i*.9-40.,2.),.5,"5b120f")
	check(g.feel.gore.marks.size()<=g.feel.gore.LOW,"low budget")
	g.reduced=false
	ended="options"

# Peak and loudness of each sample, then a long burst for the voice cap.
func level(key):
	# Imported samples are compressed, so read the source file.
	var d=FileAccess.get_file_as_bytes("res://sounds/"+key+".wav").slice(44)
	var top=0
	var sum=0.
	for i in range(0,d.size()-1,2):
		var v=absi(d.decode_s16(i))
		top=maxi(top,v)
		sum+=float(v)*v
	return [linear_to_db(top/32768.),linear_to_db(sqrt(sum/maxf(1.,d.size()/2.))/32768.)]

func sound():
	clean()
	var a=g.sound
	a.settings(true,false)
	var low=0.
	var high=-99.
	var count=0
	for key in a.samples:
		if not FileAccess.file_exists("res://sounds/"+key+".wav"):continue
		var l=level(key)
		count+=1
		low=minf(low,l[1])
		high=maxf(high,l[1])
		check(l[0]<=.01 and l[1]>-40.,"level %s %s"%[key,l])
	check(count>60,"samples %d"%count)
	print("note samples %d, rms %.1f to %.1f dB"%[count,low,high])
	a.peak_voices=0
	for i in 400:
		a.gun(i%33)
		a.warning(["die0","splat","knock","step_road0"][i%4],Vector2.from_angle(i)*5.,-14.)
		a.step(i%6,false)
		if i%8==0:OS.delay_msec(6)
		a.busy()
	print("note peak voices ",a.peak_voices)
	check(a.peak_voices<=a.VOICES+a.PLACES+12,"voices %d"%a.peak_voices)
	for row in [[1,"hunter"],[6,"heavy"],[8,"hound"]]:check(g.feel.voice(place(row[0],g.flat(g.player)+Vector2(4,0)))=="voice_"+row[1],"voice %d"%row[0])
	for k in ["hunter","heavy","spit","caller","mutant","hound"]:check(a.samples.has("voice_"+k),"no voice "+k)
	clean()
	# Danger rises with company and falls again.
	var calm=g.feel.ambience.danger(g)
	for i in 8:place(1,g.flat(g.player)+Vector2.from_angle(i)*3.)
	check(g.feel.ambience.danger(g)>calm+.2,"danger does not rise")
	clean()
	check(g.feel.ambience.danger(g)<=calm+.01,"danger does not fall")
	a.settings(false,false)
	# Every gun has a report, and the groups really differ.
	var groups={}
	for i in g.GUNS.size():
		var key="gun_"+a.REPORT[i] if a.samples.has("gun_"+a.REPORT[i]) else a.REPORT[i]
		check(a.samples.has(key),"silent gun %d"%i)
		groups[key]=true
	check(groups.size()>=12,"gun groups %d"%groups.size())
	# Indoors the world bus is muffled, outdoors it is open.
	var bus=AudioServer.get_bus_index("World")
	for inside in [true,false]:
		a.room(inside)
		check(bus>=0 and AudioServer.is_bus_effect_enabled(bus,0)==inside,"room %s"%inside)
	# Regions carry their own bed, and the score follows danger both ways.
	a.settings(true,true)
	var beds={}
	for row in a.scape.LAND:beds[row[0]]=true
	for k in 20:g.feel.ambience.tick(g,.05)
	check(beds.size()>=14,"beds "+str(beds.keys()))
	g.feel.ambience.setup(g)
	a.mood=0.
	a.danger=1.
	for i in 300:a.mix_threat(.05,0,false)
	var top=a.mood
	a.danger=0.
	for i in 900:a.mix_threat(.05,0,false)
	check(top>.7 and a.mood<.1,"score %.2f %.2f"%[top,a.mood])
	print("note guns %d groups, beds %d, mood %.2f to %.2f"%[groups.size(),beds.size(),top,a.mood])
	a.settings(false,false)
	# Vibration: weak and strong events differ and the option silences all.
	g.preview=false
	var f=g.feel
	for on in [false,true]:
		g.vibration=on
		f.rumble=0
		f.buzz(g,"hurt")
		check((f.rumble>0)==on,"vibration %s"%on)
	check(f.BUZZ.alpha[0]>f.BUZZ.hurt[0] and f.BUZZ.hurt[0]>f.BUZZ.heavy_shot[0],"vibration weights")
	g.preview=true
	ended="sound"

