extends RefCounted
const C=preload("res://catalog.gd")
const Ops=preload("res://operation.gd")
const PANELS=["brief","archive","skills","forge","paths","decision","research","records18","database","atlas","service","links","drill","preferences"]
const Gallery=preload("res://art/gallery.gd")
const Archive=preload("res://archive.gd")
const Mastery=preload("res://mastery.gd")
var favorites=false
var details=false
var breakdown=false
var incoming_page=-1
var show_hits=false
const Research=preload("res://research.gd")
var utility=0
var preference=0
var blueprint=0
var weapon=0
var page=0
var filter=0
var message=""
var parent="play"
var fitting_room:SubViewport

func open(g,which):
	if is_instance_valid(fitting_room):
		fitting_room.queue_free()
		fitting_room=null
	if which=="service" and DisplayServer.get_name()!="headless":
		fitting_room=Mastery.preview(g)
	message=""
	page=0
	if which in ["skills","forge"] and g.state in ["play","paths","drill"]:parent=g.state
	g.op.panel(g,which)
	if which=="service":g.focus=g.account.uniforms.get(g.job,0)

func back(g):
	if not g.state in PANELS:return false
	match g.state:
		"atlas","drill":g.op.panel(g,"play")
		"brief","archive":g.menu()
		"service","preferences":open(g,"brief")
		"links":open(g,"forge")
		"records18","database","research":open(g,"archive")
		"skills","forge":
			if not g.preview:g.checkpoint()
			g.op.panel(g,parent)
		"decision","paths":
			g.op.s.stage=""
			g.op.panel(g,"play")
	return true

func choose(g,a):
	if a in ["records18","breakdown","details","losses","dealt","filterruns","nextpage","favorite"]:show_hits=false
	var o=g.op
	var b=o.build
	var ac=g.account
	var i=int(a.get_slice("_",1)) if "_" in a and a.get_slice("_",1).is_valid_int() else -1
	if a=="preferences" and g.state!="brief":return true
	if a=="practice_build":
		g.drill.enter(g)
		return true
	if a.begins_with("test"):
		g.drill.choose(g,a)
		return true
	if a=="drill" and not g.drill.profile:return true
	if a in PANELS:
		if a=="records18":
			favorites=false
			details=false
			breakdown=false
		open(g,a)
		return true
	if a=="retry" and o.enabled:
		g.menu()
		open(g,"brief")
		return true
	match a:
		"hq":
			if not g.expedition_saved.is_empty():g.start(true,"expedition")
			else:open(g,"brief")
		"return":back(g)
		"deploy":
			if g.state!="brief" or not Ops.Rules.unlocked(ac,g.condition) or not g.job in ac.classes or not g.expedition_saved.is_empty():return true
			g.launching=true
			g.start(false,"expedition")
		"prev","forward":
			g.job=wrapi(g.job+(-1 if a=="prev" else 1),0,16)
			weapon=0
			utility=0
			message=""
		"danger":g.danger=(g.danger+1)%(ac.danger+1)
		"condition":
			g.condition=(g.condition+1)%Ops.CONDITIONS.size()
			message=""
		"lasthits":show_hits=true
		"losses":incoming_page=0
		"morelosses":incoming_page+=1
		"dealt":incoming_page=-1
		"breakdown":
			incoming_page=-1
			details=false
			breakdown=not breakdown
		"details":
			breakdown=false
			details=not details
		"filterruns":
			incoming_page=mini(0,incoming_page)
			favorites=not favorites
			page=0
		"favorite","replayseed":
			var records=ac.history.filter(func(row):return row.get("favorite",false)) if favorites else ac.history
			if not records:return true
			var r=records[page%records.size()]
			if a=="favorite":
				r["favorite"]=not r.get("favorite",false)
				if ac.history.filter(func(row):return row.get("favorite",false)).size()>10:
					r.favorite=false
					g.notify_player("10 FAVORITES MAX")
				g.save_game()
			elif g.expedition_saved.is_empty():
				g.chosen_seed=r.seed
				preference=r.get("preference",0)
				blueprint=r.get("blueprint",0) if r.get("blueprint",0) in o.Focus.plans(g) else 0
				g.job=r.job
				g.condition=r.get("rule",0)
				g.danger=mini(r.danger,ac.danger)
				var gun=r.get("start",0)
				weapon=gun if gun in Research.options(ac,g.job,false) else 0
				var kit=r.get("utility",0)
				utility=kit if kit in Research.options(ac,g.job,true) else 0
				open(g,"brief")
		"rerun":g.chosen_seed=0 if g.chosen_seed else (ac.history[0].seed if ac.history else randi_range(10000,99999))
		"loadout","utility":
			var options=Research.options(ac,g.job,a=="utility")
			if a=="loadout":weapon=options[(options.find(weapon)+1)%options.size()]
			else:utility=options[(options.find(utility)+1)%options.size()]
		"blueprint":
			if g.state=="preferences":
				var choices=o.Focus.plans(g)
				blueprint=choices[(choices.find(blueprint)+1)%choices.size()]
		"unlock":
			if ac.credits>=35 and not g.job in ac.classes:
				ac.credits-=35
				ac.classes.append(g.job)
				g.save_game()
			else:message="35 CREDITS REQUIRED"
		"cast":b.activate(g)
		"order":o.team.order(g)
		"call":o.request_support(g)
		"stay":o.stay(g)
		"evacuate":
			if g.state=="decision":o.departure.start(g,-1)
		"nextpage":
			incoming_page=mini(0,incoming_page)
			page+=1
		"prevpage":page-=1
		"prevgroup":
			filter=wrapi(filter-1,0,13)
			page=0
		"supporttype":o.s.support=(o.s.support+1)%C.SUPPORT.size()
		"newgroup":
			filter=(filter+1)%13
			page=0
		"refit":
			if g.scrap>=6:
				g.scrap-=6
				b.s.mod=(b.s.mod+1)%4
				g.refresh_outfit()
		"heal18":
			if g.scrap>=12 and g.player.health<120:
				g.scrap-=12
				g.player.health=minf(120.,g.player.health+45.)
		"recycle":
			if b.s.mod or b.s.gear[0]>1:
				b.s.mod=0
				b.s.gear[0]=1
				g.refresh_outfit()
				g.scrap+=5
		"subtype":
			b.s.subtype=(b.s.subtype+1)%o.team.NAMES[b.s.family].size()
			if b.job==2:o.team.refit_drone(g,b.s.subtype)
		"swaproute":
			if o.s.rerolls>0 and o.s.route.size()>1:
				o.s.rerolls-=1
				var n=o.rng.randi_range(0,28)
				while n in o.s.route or n in o.s.zones:n=(n+1)%29
				o.s.route[1]=n
				if not g.preview:g.checkpoint()
		_:
			if a.begins_with("focus_") and g.state=="preferences" and i>=0 and i<o.Focus.TITLES.size():preference=i
			elif a.begins_with("wear_") and g.state=="service":
				if i>=0 and i<Mastery.LOOKS.size() and Research.level(ac,g.job)>=Mastery.MINIMUM[i]:
					ac.uniforms[g.job]=i
					g.focus=i
					g.save_game()
			elif a.begins_with("node_") and g.state=="skills":b.learn(g,i)
			elif a.begins_with("gear_") and g.state=="forge":b.upgrade(g,i)
			elif a.begins_with("travel_") and g.state=="paths":o.departure.start(g,i)
			elif a.begins_with("tech_") and g.state=="research":
				Research.buy(g,i)
			else:return false
	return true

func key(h,p,w,title,action,highlight=false):
	var selected=h.game.state!="play" and h.game.focus==h.actions.size()
	h.small(p,w,title,action,selected or highlight)
	if selected:h.rect(p+Vector2(6,9),5,36,"9b341d")

func draw(h,c):
	var g=h.game
	var o=g.op
	var a=g.account
	var b=o.build
	var report=o.enabled and g.state in ["death","victory"]
	if not report and not g.state in PANELS:return false
	h.rect(Vector2.ZERO,h.view.x,h.view.y,"100e11cc")
	h.panel(c-Vector2(566,327),1132,655,11)
	var titles=["EXPEDITION","HEADQUARTERS","SPECIALIZATION","WORKSHOP","NEXT SECTOR","DAWN FIELD","RESEARCH","RUN HISTORY","CODEX","FIELD MAP","SERVICE RECORD","SYNERGIES","BUILD TEST","RESEARCH FOCUS"]
	var title=("OPERATION CLEAR" if o.s.won else "OVERRUN") if report else titles[PANELS.find(g.state)]
	h.banner(title,c-Vector2(0,302),45)
	var hero=C.CLASSES[b.job if o.enabled else g.job]
	var resources="%d CR    /    %d SAMPLES"%[a.credits,a.samples]
	if report:
		if g.last_hits.fatal:
			g.LastHits.results(h,c)
			return true
		h.label(hero.name+"    /    "+g.GUNS[g.primary],c-Vector2(0,200),35,h.GOLD)
		h.label("%d ZONES     /     %d KILLS     /     %d ALPHAS     /     %d EVENTS"%[o.s.cleared,g.kills,o.s.bosses,o.s.events],c-Vector2(0,136),27)
		h.label("%d s    /    ENDLESS %d s    /    SEED %d"%[int(g.run_time_total),int(o.s.overtime),g.run_seed],c-Vector2(0,79),24)
		h.label("+"+str(o.s.reward)+" CR      /      "+resources,c-Vector2(0,10),28,h.LIME)
		if o.s.order:h.label("FIELD CROSS   /   +3 SAMPLES",c+Vector2(0,78),21,h.GOLD)
		if g.state=="death" and g.death_reason:h.label("FINAL HIT    /    "+g.death_reason,c+Vector2(0,44),22)
		key(h,c+Vector2(-255,108),510,"NEW RUN","retry")
		key(h,c+Vector2(-255,185),510,"MAIN MENU","menu")
		return true
	match g.state:
		"atlas":
			preload("res://atlas.gd").render(h,c)
			if o.s.calls and o.s.condition!=o.Rules.ISOLATED:key(h,c+Vector2(238,248),288,C.SUPPORT[o.s.support][0]+"   >", "supporttype")
		"preferences":o.Focus.render(h,c,self)
		"drill":g.drill.render(h,c,self)
		"service":Mastery.render(h,c,self)
		"links":g.Adapt.render(h,c,self)
		"brief":
			Gallery.portrait(h,"operators",g.job,c+Vector2(-470,-163),104,h.GOLD)
			h.label("%02d / 16"%[g.job+1]+"    •    "+hero.name,c-Vector2(0,204),43,h.GOLD)
			key(h,c+Vector2(-496,-230),149,"<","prev")
			key(h,c+Vector2(347,-230),149,">","forward")
			h.label(hero.summary,c+Vector2(68,-141),23)
			h.label(hero.passive+"     /     "+hero.active+"    >    "+hero.ultimate,c+Vector2(68,-94),26,h.LIME)
			var gun=weapon if weapon>0 else b.START[g.job]
			key(h,c+Vector2(-483,-42),467,g.GUNS[gun],"loadout")
			h.weapon_art(c+Vector2(-410,-15),gun,.74)
			key(h,c+Vector2(16,-42),467,"DANGER   %d   /   %d"%[g.danger,a.danger],"danger")
			key(h,c+Vector2(-483,33),467,o.CONDITIONS[g.condition],"condition")
			key(h,c+Vector2(16,33),467,"SEED    /    "+(str(g.chosen_seed) if g.chosen_seed else "RANDOM"),"rerun")
			var rating=o.Rules.RATING[g.condition]
			var eligible=o.Rules.unlocked(a,g.condition)
			h.label(o.Rules.DETAILS[g.condition]+"    /    +%d%% CR"%(rating*10),c+Vector2(0,109),19)
			var rank=Research.level(a,g.job)
			var progress=("MASTER" if rank==30 else "LV %d   /   %d XP"%[rank,a.mastery.get(g.job,0)])
			var next="ALT AT 40" if rank<3 else ("UTILITY AT 80" if rank<5 else ("BARRICADE AT 180" if rank<10 else "FIELD KIT"))
			h.label(message if message else resources+"    /    "+progress+"    /    "+next,c+Vector2(0,149),21,h.GOLD)
			key(h,c+Vector2(264,183),243,g.TOOL_NAMES[utility]+"  >","utility")
			h.part(c+Vector2(296,210),20+utility,36.)
			key(h,c+Vector2(-484,183),220,"MASTERY","service")
			var ready=g.job in a.classes
			key(h,c+Vector2(-207,252),378,"LOOT   /   "+o.Focus.TITLES[preference],"preferences")
			if ready:key(h,c+Vector2(190,252),317,"BUILD TEST","practice_build")
			if not eligible:key(h,c+Vector2(-242,183),484,"REQUIRES DANGER %d"%(rating-2),"condition")
			else:key(h,c+Vector2(-242,183),484,"DEPLOY" if ready else "UNLOCK    /    35 CR","deploy" if ready else "unlock",true)
		"skills":
			h.label(hero.name+"    /    LV %d     •     %d SP     /     %d XP"%[b.s.level,b.s.points,b.s.xp],c-Vector2(0,234),28,h.GOLD)
			for col in 2:
				var x=-516+col*532
				h.label(hero.branch[col],c+Vector2(x+251,-187),25,h.LIME)
				for j in 6:
					var i=col*6+j
					var p=c+Vector2(x,-155+j*62)
					if j:h.rect(p+Vector2(249,-6),4,8,h.GOLD)
					key(h,p,500,("✓  " if b.has_skill(i) else ("+  " if b.eligible(i) else ""))+hero.skill[i]+"    /    "+b.PERKS[b.job].split(" ")[i].to_upper(),"node_"+str(i),b.has_skill(i))
			key(h,c+Vector2(170,253),337,"WORKSHOP","forge")
			h.label(hero.ultimate if b.s.ultimate else "ULT   /   7 SP + 1 BRANCH",c+Vector2(0,278),20,h.GOLD)
		"forge":
			h.label(str(g.scrap)+" SCRAP",c-Vector2(0,225),28,h.GOLD)
			for i in 5:
				var label=b.KIT[i]+"    /    "+("LV %d     +    %d SCRAP"%[b.s.gear[i],b.cost(i)] if b.s.gear[i]<4 else b.EVOLVED[i])
				key(h,c+Vector2(-516,-177+i*70),474,label,"gear_"+str(i))
			for i in 8:
				h.label(b.LOOT[i]+"   x%d    /    "%b.s.loot[i]+b.DETAILS[i],c+Vector2(245,-163+i*36),19,h.LIME if b.s.loot[i]>0 else "a89f93")
			key(h,c+Vector2(4,109),492,"MOD    /    "+["NONE","TOXIN","FROST","FIRE"][b.s.mod]+"    >    6 SCRAP","refit")
			key(h,c+Vector2(-516,178),474,"HEAL  +45    /    12","heal18")
			key(h,c+Vector2(4,178),492,o.team.NAMES[b.s.family][b.s.subtype][0]+"    >","subtype")
			key(h,c+Vector2(-191,252),317,"SYNERGIES","links")
			key(h,c+Vector2(168,252),334,"RECYCLE MOD   /   +5","recycle")
		"paths":
			h.label("SALVAGE SECURED    /    "+str(g.scrap)+" SCRAP",c-Vector2(0,214),28,h.LIME)
			for i in o.s.route.size():
				var id=o.s.route[i]
				var y=-163+i*151
				var art=c+Vector2(-496,y-6)
				Gallery.portrait(h,"sector",id,art,116,h.GOLD)
				key(h,c+Vector2(-352,y),848,C.MAPS[id][0].to_upper()+"    /    "+b.LOOT[id%8],"travel_"+str(i))
				h.actions.back()[0]=h.actions.back()[0].merge(Rect2(art,Vector2.ONE*116))
				h.label(C.MAPS[id][1],c+Vector2(72,y+87),18)
			key(h,c+Vector2(-362,165),350,"SKILLS    /    %d SP"%b.s.points,"skills")
			key(h,c+Vector2(12,165),350,"WORKSHOP","forge")
			if o.s.rerolls and o.s.route.size()>1:key(h,c+Vector2(144,250),360,"REROLL ROUTE","swaproute")
		"decision":
			h.label("VICTORY SECURED",c-Vector2(0,166),45,h.LIME)
			h.label("Keep fighting here or return with your rewards.",c-Vector2(0,89),25)
			key(h,c+Vector2(-282,-4),564,"EXTRACT","evacuate")
			key(h,c+Vector2(-282,80),564,"STAY & FIGHT","stay")
			h.label("Endless continues on this battlefield. Your victory is permanent.",c+Vector2(0,194),23,h.GOLD)
		"archive":
			h.label(resources,c-Vector2(0,204),32,h.GOLD)
			h.label("%d WINS     /     %d CLASSES     /     %d DISCOVERIES     /     BEST %ds"%[a.wins,a.classes.size(),a.codex.size(),a.best],c-Vector2(0,137),23)
			for i in 3:key(h,c+Vector2(-252,-60+i*80),504,["RESEARCH","RUN HISTORY","CODEX"][i],["research","records18","database"][i])
		"research":Research.render(h,c,self)
		"records18":Archive.render(h,c,self)
		"database":
			var rows=[]
			var groups=["enemy","elite","boss","event","map","item","building","extraction","mutation","evolution","badges","sites","secret"]
			key(h,c+Vector2(-191,-243),382,groups[filter].to_upper()+"     >","newgroup")
			if filter==10:rows.assign(g.achievements)
			for id in a.codex:
				if id.get_slice(".",0)!=groups[filter]:continue
				var k=int(id.get_slice(".",1))
				if filter in [0,2]:rows.append(id)
				elif filter==5:rows.append(b.LOOT[k]+"   /   "+b.DETAILS[k])
				elif filter==8:rows.append(g.PARTS[k]+"    /    "+g.TRAITS[k])
				elif filter==9:rows.append(b.KIT[k]+"    /    "+b.EVOLVED[k])
				elif filter==12:rows.append(C.MAPS[k][0]+"    /    BLACK BOX")
				elif filter==11:rows.append(preload("res://fixtures.gd").SITES[k].to_upper())
				elif filter==6:rows.append(C.BUILDINGS[k][0])
				elif filter==7:rows.append("    /    ".join(C.EXTRACTIONS[k]))
				else:rows.append("    /    ".join([C.ENEMIES,C.ELITES,C.BOSSES,C.EVENTS,C.MAPS][filter][k]))
			if not rows:h.label("NO RECORDS",c,28)
			elif filter in [0,2]:o.threat.Specimens.show(h,c,self,rows)
			else:
				page=page%ceili(rows.size()/8.)
				for i in mini(8,rows.size()-page*8):h.label(rows[page*8+i],c+Vector2(0,-148+i*48),20)
				if rows.size()>8:key(h,c+Vector2(168,252),333,"NEXT PAGE","nextpage")
	key(h,c+Vector2(-510,252),285,"BACK","return")
	return true

func combat(h):
	var g=h.game
	var o=g.op
	var b=o.build
	var hero=C.CLASSES[b.job]
	var p=Vector2(h.left+20,h.top+113)
	h.rect(p,234,6,"201c19")
	h.rect(p,234*minf(1.,float(b.s.xp)/b.need()),6,h.LIME)
	key(h,p+Vector2(0,13),236,"LV %d    /    %d SP"%[b.s.level,b.s.points]+("" if g.mobile or g.controller else "   [B]"),"skills",b.s.points>0)
	if not g.convoy.driving:
		key(h,Vector2(h.action_edge(),h.bottom-227),292,(hero.ultimate if b.s.ultimate else hero.active)+("    %.1f"%b.s.cool if b.s.cool>0 else ("" if g.mobile or g.controller else "   [C]")),"cast",b.s.cool<=0)
	if b.job==13 or b.job==10:
		var meter=b.s.energy/12. if b.job==13 else b.s.raises/9.
		var pos=Vector2(h.action_edge()+4,h.bottom-166)
		h.rect(pos,284,5,"211c1b")
		h.rect(pos,284*meter,5,"6bcfec" if b.job==13 else "b887e1")
	if g.drill.profile:
		key(h,p+Vector2(0,151),236,"BUILD TEST","drill")
		g.drill.lab.overlay(h)
	if o.team.units:
		key(h,p+Vector2(0,82),236,o.team.ORDERS[o.team.command]+("" if g.mobile or g.controller else "    [T]"),"order")
		for u in o.team.units:
			var loc=g.screen(g.flat(u.node),2.4)
			h.rect(loc-Vector2(18,2),36,4,"171614")
			h.rect(loc-Vector2(18,2),36*maxf(u.hp,0.)/u.maxhp,4,"6ffad2")
	if o.s.calls and o.s.condition!=o.Rules.ISOLATED:
		var status="  %ds"%ceili(o.s.cool) if o.s.cool>0 else "  x%d"%o.s.calls
		key(h,Vector2(h.right-307,h.top+112),284,C.SUPPORT[o.s.support][0]+status,"call")
	for r in o.front.grid.groups.values():
		if r.fuses!=3:continue
		if r.mode<0:
			if g.flat(g.player).distance_to(r.p)<4.:
				h.label("STARTING   /   %d%%"%int(r.work*100./o.front.grid.HOLD),g.screen(r.p,2.87),20,h.GOLD)
			else:h.waypoint(r.p,"SWITCHBOARD","ffcd65")
		elif g.flat(g.player).distance_to(r.p)<4.:
			h.label(o.front.grid.MODES[r.mode],g.screen(r.p,2.54),18,o.front.grid.COLORS[r.mode])
	var branch=g.arena.detour
	if branch.active and branch.s.phase in [1,2]:
		var trace=branch.s.phase==1
		var loc=branch.nodes[0 if trace else 1]
		if trace and loc.distance_to(g.flat(g.player))<5.5:
			h.label("SIGNAL   %d%%"%int(branch.s.progress*10),g.screen(loc,3.2),20,h.LIME)
		else:h.waypoint(loc,"TRANSMITTER" if trace else "BLACK BOX","8adac0")
	var j=o.director.current()
	if j:
		var shift=65 if is_instance_valid(g.current_boss) and g.current_boss.health>0 else 0
		var label=C.EVENTS[j.id][0].to_upper()+"    /    %ds"%ceili(j.left)
		h.label(label,Vector2(h.view.x*.5,h.top+181+shift),21,"88efff")
		if j.status=="engaged" or j.kind in [3,10,11]:
			var progress="  %d%%"%roundi(100*j.work/j.need)
			if j.kind in [o.director.INTERCEPT,o.director.DESTROY]:progress="   /   %d%% HP"%ceili(j.health)
			elif j.kind!=o.director.SURVIVE:progress+="   /   %d HP"%ceili(j.health)
			h.label(o.director.ACTIONS[j.kind]+progress,Vector2(h.view.x*.5,h.top+207+shift),19)
		if j.kind!=3 and j.pos.distance_to(g.flat(g.player))>2.:
			h.waypoint(j.pos,o.director.ACTIONS[j.kind],"88efff")
	for z in g.enemies:
		if z.has_meta("nest"):h.label("NEST",g.screen(g.flat(z),1.77),17,h.LIME)
		elif z.has_meta("elite"):h.label(z.get_meta("title",C.ELITES[z.get_meta("elite")][0]),g.screen(g.flat(z),2.85),16 if z.get_meta("strains",[]).size()>1 else 18,"ffba69")
		elif o.s.scan>0 and z.kind!=7:h.label("+",g.screen(g.flat(z),2.5),17,h.LIME)
