extends RefCounted
const C=preload("res://catalog.gd")
var profile={}
var lab=preload("res://encounter_lab.gd").new()
var weapon=1
var part=0
var stack=0
var enemy=0
var boss=0
var family=0
var unit=0
var support=0
var since=0.
var message=""

func enter(g):
	if profile or g.state!="brief" or not g.expedition_saved.is_empty() or not g.job in g.account.classes:return
	for key in ["account","saved","expedition_saved","best","condition","pilot","tool","achievements","bestiary","recovered","unlocked","high_combo","mastery","records","album","finds","insured"]:
		var value=g.get(key)
		profile[key]=value
		if value is Dictionary or value is Array:g.set(key,value.duplicate(true))
	g.condition=0
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	g.op.director.withdraw(g)
	g.op.s.calls=99
	g.op.build.s.points=12
	g.scrap=5000
	g.tools=99
	weapon=g.primary
	family=g.op.build.s.family
	unit=0
	since=g.run_time_total
	message=""
	g.op.panel(g,"drill")

func leave(g):
	for key in profile:g.set(key,profile[key])
	profile.clear()
	lab=preload("res://encounter_lab.gd").new()

func spawn(g,alpha):
	var t=g.op.threat
	if alpha and (t.count(g)+7>t.budget or g.enemies.size()>=t.cap or g.enemies.any(func(z):return z.kind==7)):return false
	var h=g.expedition.horde
	for i in 4:
		var p=h.point(g,i)
		if p==null:continue
		if not alpha:return t.spawn(g,p,0,false,enemy)
		g.op.s.boss_adds=4
		t.boss(g,p,boss,900)
		return true
	return false

func choose(g,a):
	if not profile or g.state!="drill":return
	var t=g.op.team
	var b=g.op.build
	message=""
	match a:
		"testgun":
			weapon=weapon%(g.GUNS.size()-1)+1
			g.primary=weapon
			g.ammo[weapon]=g.CAPACITY[weapon]
			g.op.panel(g,"play")
			g.switch_gun(weapon)
			g.op.panel(g,"drill")
		"testpart":
			part=(part+1)%g.PARTS.size()
			if part==4:part+=1
		"testfit":
			if g.parts.size()>=3 and part not in g.parts:message="SLOTS FULL"
			else:g.attach(part)
		"testclear":
			g.parts.clear()
			g.ranks.clear()
			g.player.equip(g.gun,g.parts)
		"teststack":stack=(stack+1)%b.LOOT.size()
		"testadd":b.loot(g,stack)
		"testenemy":enemy=(enemy+1)%C.ENEMIES.size()
		"testboss":boss=(boss+1)%C.BOSSES.size()
		"testspawn","testalpha":
			if not spawn(g,a=="testalpha"):message="DEPLOYMENT BLOCKED"
		"testwave":
			for i in 12:
				if not g.op.threat.send(g,1):break
		"testtier":
			g.op.s.tier=(g.op.s.tier+1)%11
			g.op.threat.set_limits(g)
		"testunit":
			unit+=1
			if unit>=t.NAMES[family].size():
				unit=0
				family=(family+1)%4
		"testally":
			var pos=g.resolve(g.flat(g.player)+g.aim*2.,.55)
			if not t.add(g,family,unit,pos,60.,"class"):message="DEPLOYMENT BLOCKED"
		"testcall":support=(support+1)%C.SUPPORT.size()
		"testair":g.op.support(g,support)
		"testreset":
			g.op.s.sources.clear()
			g.op.s.damage_taken=0
			b.s.cool=0.
			g.player.health=120.
			g.ammo[g.gun]=g.CAPACITY[g.gun]
			since=g.run_time_total
		"testexit":
			g.menu()
			g.desk.open(g,"brief")
		_:lab.choose(g,self,a)

func render(h,c,desk):
	var g=h.game
	var o=g.op
	var b=o.build
	var total=0
	for row in o.s.sources.values():total+=row[0]
	var dps=roundi(total/maxf(.1,g.run_time_total-since))
	h.label("NO PROGRESSION",c-Vector2(0,227),22,h.GOLD)
	h.label("%d DPS     /     %d DMG     /     -%d HP     /     %d   ×   %d"%[dps,total,o.s.damage_taken,g.enemies.size(),o.threat.cap],c-Vector2(0,193),25,h.LIME)
	var slots=[]
	for i in g.parts.size():slots.append(g.PARTS[g.parts[i]]+" ×"+str(g.ranks[i]))
	desk.key(h,c+Vector2(-156,252),313,"BUILD" if lab.page else "ENCOUNTERS","testlab")
	desk.key(h,c+Vector2(195,252),314,"LEAVE TRAINING","testexit")
	if lab.page:
		if message:h.label(message,c-Vector2(0,158),20,h.GOLD)
		lab.render(h,c,desk,self)
		return
	h.label(message if message else "   /   ".join(slots),c-Vector2(0,158),20,h.GOLD)
	var entries=[
		[g.GUNS[weapon]+"   >","testgun"],[g.PARTS[part]+"   >","testpart"],["ATTACH / FUSE","testfit"],
		["CLEAR PARTS","testclear"],[b.LOOT[stack]+" ×"+str(b.s.loot[stack])+"   >","teststack"],["ADD STACK","testadd"],
		["TIER    %d    >"%o.s.tier,"testtier"],[C.ENEMIES[enemy][0]+"   >","testenemy"],["SPAWN ENEMY","testspawn"],
		["SPAWN WAVE","testwave"],[C.BOSSES[boss][0]+"   >","testboss"],["SPAWN ALPHA","testalpha"],
		["RESET STATS","testreset"],[o.team.NAMES[family][unit][0]+"   >","testunit"],["DEPLOY ALLY","testally"],
		["SPECIALIZATION","skills"],[C.SUPPORT[support][0]+"   >","testcall"],["CALL SUPPORT","testair"]]
	for i in entries.size():desk.key(h,c+Vector2(-509+345*(i%3),-138+63*(i/3)),327,entries[i][0],entries[i][1])
