extends RefCounted
const Post=preload("res://old/post.gd")
const COLORS=["a94329","c38532","467a78","7c7243","70645a","829351","576951","9a5a3c","b7c7a4","995837","875975","99823e","507279","508396","a89c7e","2f8a62"]
const LOOKS=["STANDARD","FIELD STRIPES","VETERAN","COMMANDER"]
# Class rewards open with the regions cleared by that class.
const MINIMUM=[0,4,12,24]
const CROSS=8
const GUN=20
const SPARE=[2,5,12]
const LOADOUT=[5,9,18,10,2,23,21,16,19,14,27,3,25,26,22,28]

const ORDERS=["KILLS","TURRET KILLS","DRONE KILLS","SUPPORT CALLS","ARMOR UPGRADES","FUSIONS","CRITICAL HITS","ALPHA PARTS BROKEN","RESCUES","ELITES","MINION KILLS","STATUS KILLS","DASHES","ALPHAS","CACHES","EVENTS"]
const GOAL=[350,24,24,3,4,3,45,4,2,14,20,15,32,3,4,7]

static func progress(g):
	var s=g.op.s
	var totals=s.sources
	var crit=0
	for row in totals.values():crit+=row[2]
	return [g.kills,totals.get("TURRET",[0,0])[1],totals.get("DRONE",[0,0])[1],s.support_count,g.op.build.s.gear[1],s.mutations,crit,s.breaks,s.rescued,s.elite,totals.get("MINION",[0,0])[1],totals.get("STATUS",[0,0])[1],s.rolls,s.bosses,s.caches,s.events][s.job]

static func evaluate(g):
	var a=g.account
	var s=g.op.s
	if g.drill.profile or zones(a,s.job)<CROSS:return
	var r=a.service.get(s.job,{})
	r.order_best=maxi(r.get("order_best",0),progress(g))
	if not r.get("cross",false) and s.cleared>=1 and progress(g)>=GOAL[s.job]:
		s.order=true
		r.cross=true
		a.samples+=3
	a.service[s.job]=r

static func zones(account,job):
	return int(account.mastery.get(job,0)/10)

static func finish(g):
	var a=g.account
	var s=g.op.s
	var r=a.service.get(s.job,{})
	r.runs=r.get("runs",0)+1
	r.wins=r.get("wins",0)+int(s.won)
	r.kills=maxi(r.get("kills",0),g.kills)
	r.time=maxi(r.get("time",0),int(s.overtime))
	r.score=maxi(r.get("score",0),g.score)
	r.events=maxi(r.get("events",0),s.events)
	if s.won and s.won_at>0:r.fastest=mini(r.get("fastest",s.won_at),s.won_at)
	a.service[s.job]=r

const Wardrobe=preload("res://old/wardrobe.gd")

static func equip(g):
	var a=g.player
	if a.wear.is_empty():Wardrobe.restore(g)
	Wardrobe.dress(a,Wardrobe.spec(g))
	if not g.op.enabled:return
	var build=g.op.build.s
	a.gun_tier=build.gear[0]
	a.gun_long=g.op.build.perk("magazine")>0 or a.gun_tier>=3
	var paint=g.Prestige
	a.gun_finish=paint.FINISH_TINT[paint.pick(g.account,"finish",paint.finishes(g.account))]
	a.gun_mod=build.mod

static func dress(actor,job,skin,medal):
	var o=Wardrobe.bare("j%d"%job)
	o.rank=skin
	o.medal=medal
	Wardrobe.dress(actor,o)

# One transparent render for the four uniforms. Released when leaving Service.
static func preview(g):
	var view=SubViewport.new()
	view.size=Vector2i(1524,228)
	view.transparent_bg=true
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	view.msaa_3d=Viewport.MSAA_2X
	g.add_child(view)
	var camera=Camera3D.new()
	view.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=2.37
	camera.position=Vector3(0,3.16,8.)
	camera.look_at(Vector3(0,1.03,0))
	var env=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ccd8e6")
	env.ambient_light_energy=.73
	camera.environment=env
	for s in [-1,1]:
		var light=DirectionalLight3D.new()
		view.add_child(light)
		light.rotation_degrees=Vector3(-38,32 if s<0 else -139,0)
		light.light_color=Color("ffe1b2" if s<0 else "85abba")
		light.light_energy=1.29
	for rank in 4:
		var a=preload("res://old/actor.gd").new()
		view.add_child(a)
		a.create(0)
		a.equip(LOADOUT[g.job],[])
		dress(a,g.job,rank,g.account.service.get(g.job,{}).get("cross",false))
		a.position.x=(rank-1.5)*camera.size*view.size.x/view.size.y/4.-.16
		a.rotation.y=.84
		a.draw_motion=.61
		a.animate(0.,0.,0.)
	return view

# One class at a time: hire it, dress it.
static func render(h,c,desk):
	var g=h.game
	var a=g.account
	var job=g.job
	var hero=desk.C.CLASSES[job]
	var ready=job in a.classes
	var done=zones(a,job)
	var vi=g.language==1
	Post.purse(h,c,[["credit",a.credits]])
	var p=c+Vector2(-526,-236)
	for i in 2:
		var at=p+Vector2(i*310,80)
		Post.slab(h,at,58,110,["prev","forward"][i])
		Post.chevron(h,at+Vector2(29,54),Post.PEN,i*2-1,1.6)
	Post.photo(h,p+Vector2(66,0),Vector2(236,270),"operators",job)
	if not ready:
		h.rect(p+Vector2(67.5,1.5),233,267,Color(.07,.065,.06,.6))
		Post.icon(h,p+Vector2(184,130),"lock",3.4)
	h.fit(h.caps(hero.name),p+Vector2(184,306),366,36,Post.PEN,.5,0)
	if ready:
		Post.words(h,hero.summary,p+Vector2(184,346),360,21,Post.FADED,2,.5)
		h.fit(("%d khu đã dọn" if vi else "%d zones cleared")%done,p+Vector2(184,420),360,22,h.GOLD,.5,0)
	else:
		var rich=a.credits>=35
		var at=p+Vector2(0,342)
		var tint=Post.slab(h,at,368,72,"unlock",rich,false,not rich)
		h.fit(Post.w(h,"HIRE","TUYỂN"),at+Vector2(24,35),200,30,tint,0,0)
		Post.icon(h,at+Vector2(290,35),"credit",1.2)
		h.label("35",at+Vector2(346,35),30,tint if rich else Post.RED,1,0)
		var note=preload("res://old/feats.gd").line(g,job)
		if note:Post.words(h,Post.w(h,"Or: ","Hoặc: ")+note.replace("    •    "," (").replace(" / ","/")+(")" if "•" in note else ""),p+Vector2(184,436),366,19,Post.FADED,2,.5)
	var worn=a.uniforms.get(job,0)
	var tex=desk.fitting_room.get_texture() if is_instance_valid(desk.fitting_room) else null
	for i in 4:
		var at=c+Vector2(-134+(i%2)*336,-236+(i/2)*238)
		var open=done>=MINIMUM[i]
		var tint=Post.slab(h,at,324,226,"wear_%d"%i,false,worn==i,not open)
		if tex:
			var cell=tex.get_size()/Vector2(4,1)
			h.draw_texture_rect_region(tex,Rect2(at+Vector2(26,6),Vector2(272,163)),Rect2(Vector2(cell.x*i,0),cell),Color(1,1,1,1. if open else .35))
		if open:h.fit(h.caps(h.Locale.vi(LOOKS[i]) if vi else LOOKS[i]),at+Vector2(162,197),300,24,tint,.5,0)
		else:
			Post.icon(h,at+Vector2(162,88),"lock",2.)
			h.fit(("Dọn %d khu để mở" if vi else "Clear %d zones to open")%MINIMUM[i],at+Vector2(162,197),300,21,Post.FADED,.5,0)
	Post.key(h,c+Vector2(202,248),324,Post.w(h,"EFFECTS AND BADGES","HIỆU ỨNG VÀ HUY HIỆU"),"looks",false,58)
