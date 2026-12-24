extends "color.gd"
# The combinations as a player meets them: a real street, real zoom, one hour.
#   QA_HOUR day or night, QA_TAG names the sheet, QA_LOOK combos, react or arms
#   QA_ONLY picks elements ("03"), QA_AT seconds after the hit
const CELL=Vector2i(480,270)
var home=Vector2.ZERO
var ahead=Vector2.ZERO
var c

func clean():
	for l in [g.enemies,g.fallen]:
		for z in l:z.queue_free()
		l.clear()
	c.sweep()
	g.sparks.clear()
	g.numbers.clear()
	for d in g.drops.duplicate():g.remove_drop(d)
	g.fx_field.fires.clear()
	g.fx_field.burning_debris.clear()
	g.fx_field.smoke.clear()
	g.pyro.reset()
	for l in g.pyro.fire_lights:
		if l is Light3D:l.light_energy=0.
	g.toast=0.
	g.message_time=0.
	g.player.health=120.

func pack(n=7,far=5.4,health=500.,gap=2.3):
	clean()
	seed(11)
	g.player.position=g.surface(home)
	g.aim=ahead
	g.player.rotation.y=atan2(g.aim.x,g.aim.y)
	for i in n:
		var row=i/3
		var at=home+ahead*(far+row*gap*1.1)+ahead.orthogonal()*((i%3)-1+.25*(row%2))*gap
		g.feel.looks.seed=40+i*7
		g.spawn([1,2,3,1,5,3,2][i%7],g.resolve(at,.45),0,true)
		var z=g.enemies[-1]
		z.position=g.surface(g.resolve(at,.45))
		z.visible=true
		z.airborne=0.
		z.health=health
		z.vitality=health
		z.cooldown=99.
		z.rotation.y=atan2(-ahead.x,-ahead.y)
		g.feel.Rags.dress(g,z)

func go(seconds):
	for i in int(seconds*60.):
		for z in g.enemies:z.cooldown=99.
		g.player.health=120.
		g.toast=0.
		g.message_time=0.
		g.tick(1./60.)
		await process_frame

func pull(gun):
	g.ammo[gun]=g.CAPACITY[gun]
	g.reload_time=0.
	g.shot_time=0.
	g.aim=ahead
	g.shoot()

func cut(at,cell=CELL,zoom=1.):
	g.hud.visible=false
	var im=await grab()
	im.convert(Image.FORMAT_RGB8)
	var k=float(im.get_width())/g.get_viewport().get_visible_rect().size.x
	var p=Vector2i(g.camera.unproject_position(g.surface(at,.8))*k)
	var size=Vector2i(Vector2(cell)/zoom)
	var r=Rect2i((p-size/2).clamp(Vector2i.ZERO,im.get_size()-size),size)
	im=im.get_region(r)
	if zoom!=1.:im.resize(cell.x,cell.y,Image.INTERPOLATE_LANCZOS)
	return im

func board(cells,columns,name_):
	var cell=cells[0].get_size()
	var out=Image.create(cell.x*columns,cell.y*ceili(cells.size()/float(columns)),false,Image.FORMAT_RGB8)
	for i in cells.size():out.blit_rect(cells[i],Rect2i(Vector2i.ZERO,cell),Vector2i(i%columns,i/columns)*cell)
	out.save_png(ProjectSettings.globalize_path("res://../qa/look-%s.png"%name_))

func set_gun(gun,e=-1,f=-1,shell=-1):
	c.core=e
	c.core2=-1
	c.form=f
	c.form2=-1
	c.under=0
	c.shells.clear()
	if shell>=0:c.shells[gun]=shell
	if gun:g.primary=gun
	g.gun=gun
	g.player.equip(gun,g.parts)

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=false
	g.mouse_mode=false
	g.language=1
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	visit(int(option("QA_MAPS","0")))
	c=g.mix
	g.op.director.withdraw(g)
	var hour=option("QA_HOUR","day")
	home=g.resolve(Road.street(-3.5,.7),.42)
	ahead=Road.FORWARD.normalized()
	g.player.position=g.surface(home)
	g.player.Wardrobe.tick(g,0.)
	sky(12. if hour=="day" else 0.)
	var tag=option("QA_TAG","x")+"-"+hour
	var what=option("QA_LOOK","combos")
	await call(what,tag)
	print("PASS ",errors)
	quit()

# Rows are fire, shock, ice, acid. Columns are bounce, spread, pierce, burst, split.
func combos(tag):
	var cells=[]
	for e in 4:
		if not str(e) in option("QA_ONLY","0123"):continue
		for f in 5:
			set_gun(5 if f!=2 else 10,e,f)
			pack()
			await go(.25)
			c.charge=9.
			pull(g.gun)
			await go(float(option("QA_AT",str([[.34,.62,.5,.3,.36],[.24,.2,.5,.2,.2],[.34,.5,.5,.26,.32],[.36,.4,.5,.36,.42]][e][f]))))
			if e==3 and f==1:print("sick ",c.sick," ",c.stats," items ",c.look.items.size())
			cells.append(await cut(home+ahead*5.2))
	print("sick ",c.sick.size()," pools ",c.pools.size())
	board(cells,5,"combos-"+tag)

func react(tag):
	var cells=[]
	for pair in [[0,1],[0,2],[0,3],[1,2],[1,3],[2,3]]:
		for wait in [.16,.34,.7]:
			set_gun(5)
			pack(6)
			await go(.2)
			var z=g.enemies[1]
			c.touch(g,z,pair[1],false,Vector2.ZERO)
			c.touch(g,z,pair[0],false,Vector2.ZERO)
			if not "look.event" in FileAccess.get_file_as_string("res://combo.gd"):
				await go(.09)
				c.look.event(g,pair[0]*4+pair[1],g.flat(z),1.,false)
				await go(wait-.09)
			else:await go(wait)
			cells.append(await cut(home+ahead*5.2))
	board(cells,6,"react-"+tag)

# The gun in the hero's hands: small crops are three times play zoom, the wide
# ones are untouched play zoom.
func arms(tag):
	var b=g.bag
	var near=[]
	var wide=[]
	pack(0)
	#      core form grip under gun shell
	for row in [] if OS.has_environment("QA_FILM") else [[null,null,null,null,1,-1],[4,13,22,null,1,-1],[7,16,24,null,9,-1],[5,14,25,null,4,-1],
			[0,11,20,null,1,-1],[1,9,21,null,9,-1],[2,12,19,null,4,-1],[3,10,18,29,10,-1],[30,33,35,null,1,-1],
			[null,null,null,26,1,-1],[null,null,null,27,9,-1],[null,null,null,28,4,-1],[null,null,null,29,1,-1],
			[null,null,null,null,4,20],[null,null,null,null,9,21],[0,16,22,27,1,10]]:
		b.s.guns=[{"id":row[4],"tier":1,"shell":row[5]}]
		var fit={"nade":null}
		for i in 4:fit[["core","form","grip","under"][i]]=[row[i],1] if row[i]!=null else null
		b.s.fit=fit
		g.primary=row[4]
		g.gun=row[4]
		b.apply(g)
		if row[5]>=0:c.shells[row[4]]=row[5]
		g.player.equip(g.gun,g.parts)
		g.player.position=g.surface(home)
		for i in 14:
			g.aim=Vector2(1,.25).normalized()
			g.toast=0.
			g.tick(1./60.)
			await process_frame
		near.append(await cut(home+Vector2(.5,0),Vector2i(480,270),3.))
	if near:board(near,4,"arms-"+tag)
	b.s.fit={"core":[0,1],"form":[11,1],"grip":[20,1],"under":null,"nade":null}
	b.s.guns=[{"id":1,"tier":1,"shell":-1}]
	g.primary=1
	g.gun=1
	b.apply(g)
	g.player.equip(g.gun,g.parts)
	var film=[]
	for i in 8:
		for k in 16:
			g.aim=Vector2(1,.25).normalized()
			g.tick(1./60.)
			await process_frame
		film.append(await cut(home+Vector2(.5,0),Vector2i(480,270),6.))
	board(film,4,"alive-"+tag)

# Loudness of a full fight, measured at the output. Start with --audio-driver Dummy.
func loud(_tag):
	var ear=AudioEffectCapture.new()
	ear.buffer_length=4.
	AudioServer.add_bus_effect(0,ear)
	g.setting_fx=true
	g.sound.settings(true,false)
	var base=0.
	for row in [["25 bodies, plain gun",9,-1,-1],["fire burst",9,0,3],["shock spread",9,1,1],["ice split",9,2,4],["acid burst",9,3,3],["fire + shock pierce",9,0,2]]:
		set_gun(row[1],row[2],row[3])
		if row[0].begins_with("fire + "):c.core2=1
		pack(25,5.,9000.,1.4)
		await go(.3)
		ear.clear_buffer()
		g.sound.peak_voices=0
		var sum=0.
		var count=0
		var top=0.
		for i in 240:
			pull_fast()
			for z in g.enemies:z.cooldown=99.
			g.tick(1./60.)
			g.sound.busy()
			await process_frame
			for v in ear.get_buffer(ear.get_frames_available()):
				sum+=v.x*v.x
				count+=1
				top=maxf(top,absf(v.x))
		var rms=linear_to_db(sqrt(sum/maxi(1,count)))
		if row[2]<0:base=rms
		print("note %s: rms %.1f dB (%+.1f), peak %.1f dB, voices %d"%[row[0],rms,rms-base,linear_to_db(top),g.sound.peak_voices])
	for key in g.sound.ANSWER:
		clean()
		await go(.8)
		ear.clear_buffer()
		g.sound.answer(key)
		var sum=0.
		var count=0
		for i in 60:
			await process_frame
			for v in ear.get_buffer(ear.get_frames_available()):
				sum+=v.x*v.x
				count+=1
		print("note %s alone: rms %.1f dB"%[g.sound.ANSWER[key],linear_to_db(sqrt(sum/maxi(1,count)))])
	g.sound.settings(false,false)

func pull_fast():
	g.ammo[g.gun]=g.CAPACITY[g.gun]
	g.reload_time=0.
	g.player.health=120.
	g.aim=ahead
	if g.shot_time<=0.:g.shoot()

# Frame time with 25 bodies, high and low. Everybody else on the machine
# slows this down, so the plain gun is measured in the same run.
func cost(_tag):
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	c.look.reset()
	c.look=preload("res://../qa/look_meter.gd").new()
	for low in [false,true]:
		g.reduced=low
		g.pyro.low=low
		c.look.reset()
		for row in [[9,-1,-1,-1],[9,0,1,21],[4,1,3,-1],[9,3,3,-1],[4,2,4,16],[9,0,2,-1],[21,1,0,-1]]:
			set_gun(row[0],row[1],row[2],row[3])
			pack(25,5.,9000.,1.4)
			await go(.5)
			c.look.spent.clear()
			var ticks=[]
			var frames=[]
			var last=Time.get_ticks_usec()
			for i in 200:
				pull_fast()
				for z in g.enemies:z.cooldown=99.
				var t=Time.get_ticks_usec()
				g.tick(1./60.)
				ticks.append(Time.get_ticks_usec()-t)
				await process_frame
				var now=Time.get_ticks_usec()
				frames.append(now-last)
				last=now
			ticks.sort()
			frames.sort()
			print("note %s %s: frame mid %.1f p95 %.1f max %.1f ms, tick mid %.1f max %.1f ms, items %d |%s"%["low" if low else "high",c.title(g),frames[100]*.001,frames[190]*.001,frames[-1]*.001,ticks[100]*.001,ticks[-1]*.001,c.look.items.size(),c.look.text()])
	g.reduced=false

# One body hit by a light gun, a heavy gun, then without an arm and a leg.
func hits(tag):
	var cells=[]
	for row in [[0,0],[4,0],[10,0],[0,1],[0,2]]:
		set_gun(row[0])
		pack(1,4.4,4000. if row[0] else 400.)
		var z=g.enemies[0]
		await go(.4)
		if row[1]:
			z.health=.3*z.vitality
			if row[1]==1:g.damage(z,2,ahead.rotated(.6),false,false,"FIELD")
			else:g.damage(z,2,ahead,false,true,"FIELD")
		else:
			pull(g.gun)
			g.shot_time=0.
			g.aim=home.direction_to(g.flat(z))
			g.shoot()
		for wait in [.09,.07,.12,.5]:
			await go(wait)
			cells.append(await cut(g.flat(z)-ahead*.4,Vector2i(480,270),3.))
	board(cells,4,"hits-"+tag)
