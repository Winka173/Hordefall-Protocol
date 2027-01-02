extends RefCounted
# Lives only in the build test. All spawns go through the normal budget checks.
const C=preload("res://old/catalog.gd")
var page=false
var inspect=false
var sample_time=0.
var samples=0
var cpu=0
var metrics=""
var wave=0
var lane=0
var elite=0
var event=0
var evacuation=0
var phase=0
var pace=0
const STAGES=["RELAX","BUILD UP","PEAK","RECOVERY"]

func choose(g,d,a):
	if not d.profile or g.state!="drill":return
	var ex=g.expedition
	var h=ex.horde
	var o=g.op
	var t=o.threat
	var director=o.director
	match a:
		"testlab":page=not page
		"testinspect":inspect=not inspect
		"teststrain":elite=(elite+1)%C.ELITES.size()
		"testphase":phase=(phase+1)%3
		"testadvance":
			var z=g.current_boss
			if not is_instance_valid(z) or z.health<=0 or not z.has_meta("alpha_state"):
				d.message="SPAWN ALPHA"
				return
			var state=z.get_meta("alpha_state")
			t.alpha.cleanup(z)
			state.cast=""
			state.rest=0.
			state.phase=phase
			state.cycle=0
			z.health=roundi(z.vitality*[1.,.62,.28][phase])
			z.set_meta("ability",.65)
		"testpack":wave=(wave+1)%C.HORDES.size()
		"testlane":lane=(lane+1)%8
		"testelite","testsend":
			h.align_sector(g)
			var pool=t.POOLS[wave]
			var count=0
			for j in (1 if a=="testelite" else 10):
				var p=h.point(g,lane)
				if p==null:break
				var id=d.enemy if a=="testelite" else pool[j%pool.size()]
				if not t.spawn(g,p,0,true,id,elite if a=="testelite" else -1):break
				count+=1
			if count==0:d.message="DEPLOYMENT BLOCKED"
			else:d.message=h.HEADINGS[lane]+"   /   +"+str(count)
		"testevent":event=(event+1)%C.EVENTS.size()
		"testradio":
			if ex.phase>2:
				d.message="EXTRACTION ACTIVE"
				return
			director.withdraw(g)
			director.make(g,[event])
		"testevac":evacuation=(evacuation+1)%C.EXTRACTIONS.size()
		"testsignal":
			if ex.phase>2 or is_instance_valid(g.current_boss):
				d.message="DEPLOYMENT BLOCKED"
				return
			ex.evac.contracts[0]=evacuation
			ex.prepare(g,true)
			t.wave=wave
			if h.point(g,lane)!=null:h.lane=lane
		"testpace":
			pace=(pace+1)%4
			director.stage=pace
			director.recovery=8. if pace==3 else 0.
			director.pressure=[0.,.51,1.,.2][pace]

func render(h,c,desk,d):
	var g=h.game
	var o=g.op
	var t=o.threat
	var vi=g.language==1
	d.bench(h,c+Vector2(-526,-236),"MỤC TIÊU" if vi else "TARGETS",[
		[["ENEMY",C.ENEMIES[d.enemy][0],"testenemy"]],
		[["ELITE",C.ELITES[elite][0],"teststrain"],["SPAWN ELITE","testelite"]],
		[["ALPHA",C.BOSSES[d.boss][0],"testboss"],["SPAWN ALPHA","testalpha"]],
		[["PHASE",str(phase+1),"testphase"],["SET PHASE","testadvance"]],
		[["TIER",str(o.s.tier),"testtier"],["RESET STATS","testreset"]]])
	d.bench(h,c+Vector2(8,-236),"TÌNH HUỐNG" if vi else "ENCOUNTER",[
		[["HORDE",C.HORDES[wave][0],"testpack"],["SEND HORDE","testsend"]],
		[["HƯỚNG" if vi else "DIRECTION",g.expedition.horde.HEADINGS[lane],"testlane"]],
		[["EVENT",C.EVENTS[event][0],"testevent"],["START EVENT","testradio"]],
		[["EXTRACTION",C.EXTRACTIONS[evacuation][0],"testevac"],["TEST EXTRACTION","testsignal"]],
		[["NHỊP TRẬN" if vi else "PACE",STAGES[pace],"testpace"],["INSPECT ON" if inspect else "INSPECT OFF","testinspect",inspect]]])
	if inspect and not d.message:
		var msg=("ĐE DỌA" if vi else "THREAT")+"    %d / %d     •     "%[t.count(g),t.budget]+STAGES[o.director.stage]
		h.label(msg,c+Vector2(0,208),20,h.GOLD)

func sample(g,dt,micros):
	if not inspect or dt<=0.:return
	sample_time+=dt
	cpu+=micros
	samples+=1
	if sample_time<1.:return
	var calls=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	metrics="%.1f FPS    /    %.1f MS SIM    /    %d DRAW    /    %d%% 3D"%[samples/sample_time,cpu*.001/samples,calls,roundi(100.*g.get_viewport().scaling_3d_scale)]
	if OS.is_debug_build() and OS.has_feature("android"):print("Training   ",metrics)
	sample_time=0.
	samples=0
	cpu=0

func overlay(h):
	var g=h.game
	if not inspect or not g.drill.profile:return
	var o=g.op
	var t=o.threat
	var horde=g.expedition.horde
	var p=g.flat(g.player)
	var heading=horde.entry(lane)-p
	var mark=h.view*.5+Vector2(heading.x,heading.y*.65).normalized()*195.
	h.label("▲  "+horde.HEADINGS[lane],mark,20,h.LIME)
	if metrics:h.label(metrics,Vector2(h.view.x*.5,h.bottom-139),18,h.PAPER)
	var z=g.nearest(p,22.)
	var text="THREAT    %d / %d    •    %d / %d    •    "%[t.count(g),t.budget,g.enemies.size(),t.cap]+STAGES[o.director.stage]
	h.label(text,Vector2(h.view.x*.5,h.bottom-169),20,h.GOLD)
	if not is_instance_valid(z):return
	var target=g.screen(g.flat(z),2.38)
	var stats="HP %d    /    %.1fs"%[ceili(z.health),maxf(0.,z.get_meta("ability",0.))]
	if z.has_meta("core_hp"):stats+="     CORE  %d"%z.get_meta("core_hp")
	if z.has_meta("alpha_state"):
		var a=z.get_meta("alpha_state")
		stats+="     P%d    %d + %d"%[a.phase+1,ceili(a.organs[0]),ceili(a.organs[1])]
	h.label(stats,target,19,h.LIME)
