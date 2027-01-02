extends RefCounted
const Post=preload("res://old/post.gd")
const C=preload("res://old/catalog.gd")
var profile={}
var table=preload("res://old/combo_desk.gd").new()
var more=false
var lab=preload("res://old/encounter_lab.gd").new()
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
	if profile or g.state!="brief" or not g.job in g.account.classes:return
	for key in ["account","saved","expedition_saved","best","condition","pilot","tool","achievements","bestiary","recovered","unlocked","high_combo","mastery","records","album","finds","insured"]:
		var value=g.get(key)
		profile[key]=value
		if value is Dictionary or value is Array:g.set(key,value.duplicate(true))
	# A run in progress waits in the profile and comes back on leaving.
	g.expedition_saved={}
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
	more=false
	g.mix.clear()
	g.op.panel(g,"drill")

func leave(g):
	g.mix.clear()
	for key in profile:g.set(key,profile[key])
	profile.clear()
	lab=preload("res://old/encounter_lab.gd").new()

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
	if a=="testmixmore":
		more=not more
		return
	if a.begins_with("testmix"):
		table.choose(g,a)
		return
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
			g.desk.open(g,"brief" if g.expedition_saved.is_empty() else "archive")
		_:lab.choose(g,self,a)

func render(h,c,desk):
	var g=h.game
	if not more:
		table.render(h,c)
		return
	var o=g.op
	var b=o.build
	var total=0
	for row in o.s.sources.values():total+=row[0]
	var dps=roundi(total/maxf(.1,g.run_time_total-since))
	var tags=[["%d"%dps,"DPS"],["%d"%total,Post.w(h,"DAMAGE","SÁT THƯƠNG")],["-%d"%o.s.damage_taken,"HP"],["%d / %d"%[g.enemies.size(),o.threat.cap],Post.w(h,"HOSTILES","ĐỊCH")]]
	for i in 4:Post.tag(h,c+Vector2(2+i*132,-306),126,tags[i][0],tags[i][1])
	if lab.page:lab.render(h,c,desk,self)
	else:
		var left=[[["WEAPON",g.GUNS[weapon],"testgun"],["CLEAR PARTS","testclear"]],
			[["BODY PART",g.PARTS[part],"testpart"],["ATTACH / FUSE","testfit"]],
			[["ITEM",b.LOOT[stack]+" ×"+str(b.s.loot[stack]),"teststack"],["ADD STACK","testadd"]],
			[["ALLY",o.team.NAMES[family][unit][0],"testunit"],["DEPLOY ALLY","testally"]],
			[["SUPPORT",C.SUPPORT[support][0],"testcall"],["CALL SUPPORT","testair"]]]
		var right=[[["ENEMY",C.ENEMIES[enemy][0],"testenemy"],["SPAWN ENEMY","testspawn"]],
			[["ALPHA",C.BOSSES[boss][0],"testboss"],["SPAWN ALPHA","testalpha"]],
			[["TIER",str(o.s.tier),"testtier"],["SPAWN WAVE","testwave"]]]
		bench(h,c+Vector2(-526,-236),Post.w(h,"YOUR BUILD","ĐỒ CỦA BẠN"),left)
		bench(h,c+Vector2(8,-236),Post.w(h,"TARGETS","MỤC TIÊU"),right)
		var p=c+Vector2(8,34)
		Post.key(h,p,254,"SPECIALIZATION","skills",false,66)
		Post.key(h,p+Vector2(264,0),254,"RESET STATS","testreset",false,66)
		Post.paper(h,p+Vector2(0,80),518,90,false)
		var slots=[]
		for i in g.parts.size():slots.append(g.PARTS[g.parts[i]]+" ×"+str(g.ranks[i]))
		h.fit(Post.w(h,"BOLTED ON","ĐANG GẮN") if not message else Post.w(h,"NOTE","GHI CHÚ"),p+Vector2(20,102),470,17,Post.FADED,0,0)
		h.fit(message if message else ("   +   ".join(slots) if slots else "—"),p+Vector2(20,132),478,22,Post.PEN,0,0)
	if message and lab.page:h.fit(message,c+Vector2(0,208),1000,20,h.GOLD,.5,0)
	Post.key(h,c+Vector2(-458,254),320,Post.w(h,"COMBINATIONS","KẾT HỢP SÚNG"),"testmixmore")
	Post.key(h,c+Vector2(-126,254),320,"BUILD" if lab.page else "ENCOUNTERS","testlab",true)
	Post.key(h,c+Vector2(206,254),320,"LEAVE TRAINING","testexit")

# Pick on the left, do it on the right.
static func bench(h,p,title,rows,pitch=76):
	h.tape(p,230,title)
	for i in rows.size():
		var at=p+Vector2(0,42+i*pitch)
		var row=rows[i]
		Post.field(h,at,330 if row.size()>1 else 518,pitch-10,row[0][0],row[0][1],row[0][2])
		if row.size()>1:Post.key(h,at+Vector2(338,0),180,row[1][0],row[1][1],false,pitch-10,20,row[1].size()>2 and row[1][2])
