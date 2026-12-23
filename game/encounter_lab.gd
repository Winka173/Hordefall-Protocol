extends RefCounted
# Lives only in the build test. All spawns go through the normal budget checks.
const C=preload("res://catalog.gd")
var page=false
var inspect=false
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
	var slots=[
		[C.ENEMIES[d.enemy][0]+"  >","testenemy"],[C.ELITES[elite][0]+"  >","teststrain"],["SPAWN ELITE","testelite"],
		[C.BOSSES[d.boss][0]+"  >","testboss"],["SPAWN ALPHA","testalpha"],["TIER    %d    >"%o.s.tier,"testtier"],
		["PHASE   %d    >"%(phase+1),"testphase"],["SET PHASE","testadvance"],[STAGES[pace]+"  >","testpace"],
		[C.HORDES[wave][0]+"  >","testpack"],[g.expedition.horde.HEADINGS[lane]+"  >","testlane"],["SEND HORDE","testsend"],
		[C.EVENTS[event][0]+"  >","testevent"],["START EVENT","testradio"],["INSPECT ON" if inspect else "INSPECT OFF","testinspect"],
		[C.EXTRACTIONS[evacuation][0]+"  >","testevac"],["TEST EXTRACTION","testsignal"],["RESET STATS","testreset"]]
	for i in slots.size():
		var v=slots[i]
		desk.key(h,c+Vector2(-509+345*(i%3),-138+63*(i/3)),327,v[0],v[1],inspect and i==14)
	if not d.message:
		var msg=("ÁP LỰC" if vi else "THREAT")+"    %d / %d     •     "%[t.count(g),t.budget]+STAGES[o.director.stage]
		h.label(msg,c-Vector2(0,158),20,h.GOLD)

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
