extends RefCounted
const COLORS=["a94329","c38532","467a78","7c7243","70645a","829351","576951","b4683e","b7c7a4","995837","875975","99823e","507279","508396","8e7341","904535"]
const LOOKS=["STANDARD","FIELD STRIPES","VETERAN","COMMANDER"]
const MINIMUM=[1,5,20,30]
const LOADOUT=[5,9,18,10,2,23,21,16,19,14,27,3,25,26,22,28]

const ORDERS=["KILLS","TURRET KILLS","DRONE KILLS","SUPPORT CALLS","ARMOR LEVEL","FUSIONS","CRITICAL HITS","ALPHA PARTS BROKEN","RESCUES","ELITES","MINION KILLS","STATUS KILLS","DODGE ROLLS","ALPHAS","CACHES","EVENTS"]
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
	if g.drill.profile or level(a,s.job)<10:return
	var r=a.service.get(s.job,{})
	r.order_best=maxi(r.get("order_best",0),progress(g))
	if not r.get("cross",false) and s.cleared>=1 and progress(g)>=GOAL[s.job]:
		s.order=true
		r.cross=true
		a.samples+=3
	a.service[s.job]=r

static func level(account,job):
	return mini(30,1+int(account.mastery.get(job,0)/20))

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

static func equip(g):
	if not g.op.enabled:return
	var job=g.op.s.job
	var skin=g.account.uniforms.get(job,0)
	if skin<=0 or skin>=LOOKS.size() or level(g.account,job)<MINIMUM[skin]:return
	var actor=g.player
	var c=COLORS[job]
	var medal=g.account.service.get(job,{}).get("cross",false)
	var gold="e7b84c" if skin==3 else "a99369"
	var key="badge-%d-%d-%d"%[job,skin,int(medal)]
	actor.piece(actor.torso,key,func(m):
		m.box(Vector3(0,.418,-.59),Vector3(.416,.342,.073),c,Vector3(-.05,0,0))
		for side in [-1,1]:
			m.rod(Vector3(.19*side,.65,.134),Vector3(.19*side,.683,-.234),.052,c)
			m.box(Vector3(.18*side,.413,-.63),Vector3(.036,.333,.025),"484334")
			for i in skin:m.box(Vector3(.068*side,.326+.074*i,-.636),Vector3(.152,.029,.024),gold,Vector3(0,0,.46*side))
		if medal:
			for axis in 2:m.box(Vector3(0,.47,-.659),Vector3(.049,.182,.035),"f3df96",Vector3(0,0,axis*PI*.5))
		m.rod(Vector3(-.142,.664,-.404),Vector3(.142,.664,-.404),.095,c))
	if skin<2:return
	actor.piece(actor.head,key+"-helm",func(m):
		m.loft([[.108,.47,.493,0],[.187,.454,.472,-.016],[.285,.324,.388,-.023],[.322,.215,.25,-.057]],c,10)
		m.solid(Vector3(0,.145,0),Vector3(.481,.048,.508),"363635",.99,Vector3.ZERO,10)
		m.box(Vector3(0,.144,.233),Vector3(.328,.042,.15),"433d32",Vector3(.124,0,0))
		m.box(Vector3(0,.318,-.05),Vector3(.075,.034,.259),gold)
		for side in [-1,1]:
			m.box(Vector3(.223*side,.116,-.04),Vector3(.062,.164,.18),"524c41")
			m.solid(Vector3(.234*side,.212,.031),Vector3(.041,.039,.044),gold)
			m.rod(Vector3(.187*side,.177,-.152),Vector3(.064*side,.295,-.167),.013,"3c4139")
			m.box(Vector3(.145*side,.207,-.168),Vector3(.065,.051,.033),gold,Vector3(-.37,-side*.46,.31)))

static func render(h,c,desk):
	var g=h.game
	var a=g.account
	var job=g.job
	var rank=level(a,job)
	var r=a.service.get(job,{})
	h.label(desk.C.CLASSES[job].name+"    /    LV "+str(rank),c-Vector2(0,218),34,h.GOLD)
	for i in 30:h.rect(c+Vector2(-450+30*i,-177),26,7,COLORS[job] if i<rank else "595345")
	var stats=["RUNS","WINS","BEST SCORE","MOST KILLS","FASTEST WIN","BEST ENDLESS"]
	var values=[r.get("runs",0),r.get("wins",0),r.get("score",0),r.get("kills",0),("%ds"%r.fastest) if r.has("fastest") else "—","%ds"%r.get("time",0)]
	for i in 6:
		var p=c+Vector2(-325+(i%3)*325,-134+(i/3)*83)
		h.label(stats[i],p,18)
		h.label(str(values[i]),p+Vector2(0,32),28,h.LIME)
	h.label("UNIFORM",c+Vector2(0,44),21,h.GOLD)
	for i in 4:
		var label=h.Locale.vi(LOOKS[i]) if g.language else LOOKS[i]
		if rank<MINIMUM[i]:label+="   /   LV "+str(MINIMUM[i])
		if a.uniforms.get(job,0)==i:label="✓  "+label
		desk.key(h,c+Vector2(-504+254*i,73),245,label,"wear_"+str(i))
	h.label("LV 25    /    "+g.GUNS[LOADOUT[job]],c+Vector2(0,156),23,h.LIME if rank>=25 else h.PAPER)

	var order=ORDERS[job]
	if g.language:order=h.Locale.vi(order)
	h.label(order+"    %d / %d"%[r.get("order_best",0),GOAL[job]],c+Vector2(0,197),22,h.GOLD)
	h.label("FIELD CROSS" if r.get("cross",false) else "LV 10  /  CLEAR ONE ZONE  /  +3 SAMPLES",c+Vector2(0,230),18,h.LIME if rank>=10 else h.PAPER)
