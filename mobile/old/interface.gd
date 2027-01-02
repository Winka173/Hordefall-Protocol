extends RefCounted
const C=preload("res://old/catalog.gd")
const Ops=preload("res://old/operation.gd")
const PANELS=["brief","archive","skills","forge","paths","decision","research","records18","database","atlas","service","links","drill","preferences","ascend","board","locker","spoils","mods","deal","looks","fitting","bag"]
# Totals beside each codex group, in the order the pages appear.
const CODEX=[110,32,46,80,33,30,40,12,20,5,30,24,33,16,33,44,16,22,8,8,12,32,8,20,8,10,8,12,32,38]
# The pages of the collection book. The other groups are still counted.
const BOOK=[28,29,14,0,2,30,4,12,10]
# Three difficulties stand for the older danger steps.
const LEVELS=[0,3,8]
# Nightmare grows with the player: a win opens step 9, the next one step 10.
func steep(g,i):return clampi(int(g.account.danger),LEVELS[2],10) if i==2 else LEVELS[i]
const Gallery=preload("res://old/art/gallery.gd")
const Post=preload("res://old/post.gd")
const Desk=preload("res://old/post_desk.gd")
const Archive=preload("res://old/archive.gd")
const Mastery=preload("res://old/mastery.gd")
var favorites=false
var details=false
var breakdown=false
var incoming_page=-1
var show_hits=false
const Research=preload("res://old/research.gd")
var utility=0
var preference=0
var blueprint=0
var weapon=0
var page=0
var filter=0
var message=""
var parent="play"
const Spoils=preload("res://old/spoils.gd")
const Codex=preload("res://old/codex.gd")
const Looks=preload("res://old/cosmetics.gd")
const Rulebook=preload("res://old/rulebook.gd")
const Showcase=preload("res://old/showcase.gd")
var show
var mods=[]
var rule=0
var split=0
var held=["item",0]
var fitting_room:SubViewport
var fitting=preload("res://old/fitting.gd").new()
var bags=preload("res://old/post_bag.gd").new()
# The chosen row of a list, the second page of a screen, and where that page
# was left. A result keeps the run it was opened for.
var pick={}
var more=false
var came=false
var origin={}
var afterword=-1.
var tab=0

func open(g,which):
	if is_instance_valid(fitting_room):
		fitting_room.queue_free()
		fitting_room=null
	if which=="service" and DisplayServer.get_name()!="headless":
		fitting_room=Mastery.preview(g)
	if which=="fitting":
		fitting.clear(g)
		if DisplayServer.get_name()!="headless":fitting_room=fitting.open(g)
	message=""
	page=0
	bags.reset()
	if which in ["skills","forge"] and g.state in ["play","paths","drill"]:parent=g.state
	if g.state=="forge" and which!=g.state:came=more
	if which in ["service","looks"] and g.state in PANELS and g.state!="looks":origin[which]=g.state
	more=false
	pick.erase(which)
	if which=="brief" and (g.danger==0 or g.danger>=LEVELS[2]):g.danger=steep(g,clampi(int(g.account.get("level",0)),0,2))
	if which=="database" and not filter in BOOK:filter=BOOK[0]
	g.op.panel(g,which)
	if which=="service":g.focus=g.account.uniforms.get(g.job,0)

func back(g):
	if not g.state in PANELS:return false
	if more and g.state in ["forge","board"]:
		more=false
		g.focus=0
		return true
	var kept=came
	if g.state in ["paths","bag"] and bags.over:
		bags.over=""
		return true
	match g.state:
		"bag":g.op.panel(g,origin.get("bag","pause"))
		"atlas","drill","deal":g.op.panel(g,"play")
		"brief","archive":
			# The scene behind these pages is the one of the title: walk back to it.
			if g.stage.on(g) and not g.op.enabled:g.op.panel(g,"menu")
			else:g.menu()
		"service":open(g,origin.get("service","archive"))
		"preferences","mods":open(g,"brief")
		"links","ascend","fitting":
			open(g,"forge")
			more=kept
		"records18","database","research","board":open(g,"archive")
		"locker":open(g,"preferences")
		"looks":open(g,origin.get("looks","service"))
		"spoils":Spoils.back(g)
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
	if bags.choose(g,a):return true
	if Showcase.choose(g,self,a):return true
	if a=="bag":
		if not g.state in ["pause","decision"] or not bags.live(g):return true
		origin["bag"]=g.state
	if a in ["preferences","mods"] and g.state!="brief":return true
	if o.enabled and Spoils.choose(g,a) or Rulebook.choose(g,self,a):return true
	if a.begins_with("bag_"):
		held=[["item","pact","part"][i],int(a.get_slice("_",2))]
		return true
	if a.begins_with("see_"):
		if g.state=="skills" and pick.get("skills",-1)==i and b.eligible(i):b.learn(g,i)
		pick[g.state]=i
		return true
	if a=="extras":
		more=g.state in ["forge","board"]
		g.focus=0
		return true
	if a=="afterword":
		afterword=-1. if afterword==g.run_time_total else g.run_time_total
		g.focus=0
		return true
	if a.begins_with("tab_"):
		tab=i
		return true
	if a in ["spoils","deal"] or Looks.choose(g,a):return true
	if a=="looks" and not g.state in ["locker","service"]:return true
	if a=="fitting" and g.state!="forge":return true
	if a=="splitview":
		split+=1
		return true
	if g.state=="deal" and o.director.Deals.choose(g,a):return true
	if a=="locker" and g.state!="preferences" or a=="ascend" and not b.Ascend.on(g):return true
	if a in ["kitsupply","kitcall","kitform","kitfinish","kittitle"]:
		if g.state=="locker" or a=="kitfinish" and g.state=="looks":g.Prestige.cycle(g,a)
		return true
	if a in ["pact","apexfuse"]:
		if g.state=="ascend":
			if a=="pact":b.Ascend.pact(g)
			else:b.Ascend.fuse(g)
		return true
	if a.begins_with("level_"):
		if g.state=="brief" and i in [0,1,2]:
			g.danger=steep(g,i)
			ac["level"]=i
			g.save_game()
		return true
	if a=="practice_build":
		if g.state=="archive":
			if not g.job in ac.classes:g.job=ac.classes[0]
			g.state="brief"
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
	if a=="again":
		# Straight back out: the same class, the same difficulty, no film.
		if not o.enabled or not g.state in ["death","victory"] or not g.expedition_saved.is_empty():return true
		if o.s.job in ac.classes:g.job=o.s.job
		g.danger=o.s.danger
		g.launching=true
		g.start(false,"expedition")
		if g.state=="flight":g.extra_choice("skip")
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
			if g.state!="brief" or not Ops.Rules.valid(ac,Rulebook.chosen(g)) or not g.job in ac.classes or not g.expedition_saved.is_empty():return true
			g.launching=true
			g.start(false,"expedition")
		"prev","forward":
			g.job=wrapi(g.job+(-1 if a=="prev" else 1),0,16)
			weapon=0
			utility=0
			message=""
			if is_instance_valid(fitting_room):
				fitting_room.queue_free()
				fitting_room=Mastery.preview(g)
		"danger":
			g.danger=(g.danger+1)%(ac.danger+1)
			message="DANGER %d    /    "%g.danger+(g.Prestige.DANGERS_VI if g.language else g.Prestige.DANGERS)[g.danger]
		"condition":
			g.condition=(g.condition+1)%Ops.CONDITIONS.size()
			mods=[]
			message=""
		"lasthits":show_hits=true
		"buildview":
			breakdown=false
			details=false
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
				mods=r.get("mods",[]).duplicate()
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
		"trade":
			if g.state=="research":Research.trade(g)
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
			filter=BOOK[wrapi(BOOK.find(filter)-1,0,BOOK.size())]
			page=0
		"supporttype":o.s.support=o.auxiliary.cycle(g)
		"newgroup":
			filter=BOOK[(BOOK.find(filter)+1)%BOOK.size()]
			page=0
		"refit":
			if g.scrap>=6:
				g.scrap-=6
				b.s.mod=(b.s.mod+1)%4
				g.refresh_outfit()
		"heal18":
			if g.scrap>=12 and g.player.health<g.max_health():
				g.scrap-=12
				g.heal(45.)
		"recycle":
			if b.s.mod or b.s.gear[0]>1:
				b.s.mod=0
				b.s.gear[0]=1
				g.refresh_outfit()
				g.scrap+=5
		"subtype":
			b.s.subtype=(b.s.subtype+1)%o.team.NAMES[b.s.family].size()
			if b.job==2:o.team.refit_drone(g,b.s.subtype)
		"swaproute":o.Routes.reroll(g)
		_:
			if a.begins_with("focus_") and g.state=="preferences" and i>=0 and i<o.Focus.TITLES.size():preference=i
			elif a.begins_with("wear_") and g.state=="service":
				if i>=0 and i<Mastery.LOOKS.size() and Research.zones(ac,g.job)>=Mastery.MINIMUM[i]:
					ac.uniforms[g.job]=i
					g.focus=i
					g.save_game()
			elif a.begins_with("node_") and g.state=="skills":b.learn(g,i)
			elif a.begins_with("gear_") and g.state=="forge":b.upgrade(g,i)
			elif a.begins_with("fit_") and g.state=="fitting":fitting.choose(g,a)
			elif a.begins_with("rise_") and g.state=="ascend":b.Ascend.upgrade(g,i)
			elif a.begins_with("core_") and g.state=="ascend":b.Ascend.learn(g,i)
			elif a.begins_with("travel_") and g.state=="paths":o.departure.start(g,i)
			elif a.begins_with("tier_") and g.state=="research":page=clampi(i,0,3)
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
	if report:
		preload("res://old/post_front.gd").ending(h,c)
		return true
	if g.state=="bag" or g.state=="paths" and bags.live(g):
		bags.render(h,c,g.state=="paths")
		return true
	elif g.state!="brief" or not g.stage.on(g):Post.panel(h,c)
	if not g.state in ["forge","board"]:more=false
	var titles=["EXPEDITION",Post.w(h,"BASE","CĂN CỨ"),"SKILLS","WORKSHOP","NEXT SECTOR",Post.w(h,"YOU WON","THẮNG RỒI"),"RESEARCH","RUN HISTORY",Post.w(h,"COLLECTION","SỔ SƯU TẬP"),"FIELD MAP",Post.w(h,"CLASSES AND LOOKS","LỚP VÀ NGOẠI HÌNH"),"SYNERGIES","BUILD TEST","RESEARCH FOCUS","ADVANCED GEAR",Post.w(h,"GOALS","MỤC TIÊU"),"STARTING KIT","ALPHA REWARD","RULES",o.director.Deals.TITLE.get(o.director.counter.get("kind",""),"") if o.enabled else "","COSMETICS","FITTING ROOM",""]
	var title=titles[PANELS.find(g.state)]
	if g.state=="atlas":title=C.MAPS[o.s.map][0]
	if g.state!="brief":Post.header(h,c,{"forge":Post.w(h,"MORE","KHÁC"),"board":Post.w(h,"RECORDS","KỶ LỤC")}[g.state] if more else title)
	match g.state:
		"atlas":
			preload("res://old/atlas.gd").render(h,c)
			h.label(("KHU" if g.language==1 else "SECTOR")+" %d / 4"%(g.room+1),c+Vector2(526,-285),28,Post.FADED,1,0)
			if o.s.calls and not o.Rules.active(o.s,o.Rules.ISOLATED):key(h,c+Vector2(238,252),288,preload("res://old/underground.gd").support(g,o.s.support)+"   >", "supporttype")
		"preferences":
			o.Focus.render(h,c,self)
		"ascend":b.Ascend.render(h,c,self)
		"spoils":Spoils.render(h,c,self)
		"deal":o.director.Deals.render(h,o.director.counter,c,self)
		"mods":Rulebook.render(h,c,self)
		"board":g.Prestige.board(h,c,self)
		"locker":g.Prestige.locker(h,c,self)
		"looks":Looks.render(h,c,self)
		"fitting":fitting.render(h,c,self)
		"drill":g.drill.render(h,c,self)
		"service":Mastery.render(h,c,self)
		"links":g.Adapt.render(h,c,self)
		"brief":Desk.brief(h,c,self)
		"skills":Desk.skills(h,c,self)
		"forge":Desk.forge(h,c,self)
		"decision":Desk.decision(h,c)
		"archive":Desk.archive(h,c,self)
		"paths":
			o.Routes.render(h,c,self)
			if o.s.picks:Post.key(h,c+Vector2(-206,-306),300,"REWARD READY    ×%d"%o.s.picks.size(),"claim",true)
		"research":Research.render(h,c,self)
		"records18":Archive.render(h,c,self)
		"database" when Showcase.render(h,c,self):pass
		"database":
			var rows=[]
			var groups=["enemy","elite","boss","event","map","item","building","extraction","mutation","evolution","badges","sites","secret","class","weapon","ally","support","horde","synergy","reaction","room","branch","corrupt","fusion","variant","form","status","material","mix","part"]
			if filter==10:rows.assign(preload("res://old/honors.gd").rows(g))
			for id in a.codex:
				if id.get_slice(".",0)!=groups[filter]:continue
				var k=int(id.get_slice(".",1))
				if filter in [0,2]:rows.append(id)
				elif filter==5:rows.append(b.LOOT[k]+"   /   "+b.detail(g,k))
				elif filter==8:rows.append(g.PARTS[k]+"    /    "+g.TRAITS[k])
				elif filter==9:rows.append(b.KIT[k]+"    /    "+b.EVOLVED[k])
				elif filter==12:rows.append(C.MAPS[k][0]+"    /    "+preload("res://old/logs.gd").line(k,g.language))
				elif filter==11:rows.append(preload("res://old/fixtures.gd").SITES[k].to_upper())
				elif filter==6:rows.append(C.BUILDINGS[k][0])
				elif filter==13:rows.append(C.CLASSES[k].name+"    /    "+C.CLASSES[k].active)
				elif filter==14:rows.append(g.GUNS[k])
				elif filter==15:rows.append("    /    ".join([C.TURRETS,C.DRONES,C.ALLIES,C.MINIONS][k/100][k%100]))
				elif filter==16:rows.append("    /    ".join(C.SUPPORT[k]))
				elif filter==17:rows.append("    /    ".join(C.HORDES[k]))
				elif filter==18:rows.append(g.Adapt.TITLES[k]+"    /    "+g.Adapt.BONUS[k])
				elif filter==19:rows.append("    /    ".join(o.elements.REACTIONS[k]))
				elif filter==20:
					var tales=preload("res://old/hidden_tales.gd")
					rows.append(tales.title(k)+"    /    "+tales.line(k,g.language))
				elif filter>20:continue
				elif filter==7:rows.append("    /    ".join(C.EXTRACTIONS[k]))
				else:rows.append("    /    ".join([C.ENEMIES,C.ELITES,C.BOSSES,C.EVENTS,C.MAPS][filter][k]))

			var seen=rows.size() if filter<21 else (Codex.parts_seen(g).size() if filter==29 else Codex.found(g,groups[filter]).size())
			for side in 2:
				var at=c+Vector2(-526+side*598,-236)
				Post.slab(h,at,70,54,["prevgroup","newgroup"][side])
				Post.chevron(h,at+Vector2(35,26),Post.PEN,side*2-1,1.2)
			h.fit(h.caps(Codex.title(groups[filter])),c+Vector2(-193,-209),500,28,Post.PEN,.5,0)
			h.label("%d / %d"%[mini(seen,CODEX[filter]),CODEX[filter]],c+Vector2(526,-209),28,Post.FADED,1,0)
			if filter==28:Codex.mixes(h,c,self)
			elif filter==29:Codex.parts(h,c,self)
			elif filter in [0,2]:Codex.portraits(h,c,self,rows,CODEX[filter])
			else:Codex.list(h,c,self,groups[filter],CODEX[filter],rows)
	Post.back(h,c)
	return true

func combat(h):
	var g=h.game
	var o=g.op
	var b=o.build
	var hero=C.CLASSES[b.job]
	var p=Vector2(h.left+20,h.top+73)
	var desk=not g.mobile and not g.controller
	# Only what can be used now: points to spend, a reward to pick, the squad order.
	var spot=Vector2(h.left+50,h.top+49)
	if b.s.points>0 and not g.drill.profile and not g.bag.on:
		h.badge(spot,28,"skillpoint","","skills",true,0.,0.,b.s.points,"B" if desk else "")
		spot.x+=74
	if not g.convoy.driving and o.taught(g,1):
		var at=Vector2(h.action_edge()+44,h.bottom-121)
		b.full=maxf(b.full,b.s.cool)
		if b.s.cool<=0.:b.full=0.
		h.badge(at,42,"ultimate" if b.s.ultimate else "skill",hero.ultimate if b.s.ultimate else hero.active,"cast",b.s.cool<=0.,clampf(b.s.cool/maxf(.1,b.full),0.,1.),b.s.cool,-1,"C" if desk else "")
		if b.s.ultimate and g.bag.on:preload("res://old/crest.gd").badge(h,at+Vector2(28,-33),13.,b.job,b.Identity.side(b))
		if b.job in [9,10,13]:
			var meter=b.s.energy/float(b.storage()) if b.job==13 else (float(b.s.raises)/b.raise_cost() if b.job==10 else b.s.rage*.01)
			h.arc_band(at,44.,-PI*.5,-PI*.5+TAU*clampf(meter,.001,1.),40,Color("6bcfec" if b.job==13 else ("b887e1" if b.job==10 else "ff6146")),5.)
	if g.drill.profile:
		key(h,p+Vector2(0,151),236,Post.w(h,"COMBINE","KẾT HỢP"),"drill")
		g.drill.lab.overlay(h)
	elif o.s.picks and not g.bag.on:
		h.badge(spot,28,"gift","","claim",true,0.,0.,o.s.picks.size())
		spot.x+=74
	if o.team.units:
		o.team.draw_order(h)
		if not g.bag.on:h.badge(spot,28,"order%d"%o.team.command,o.team.ORDERS[o.team.command],"order",false,0.,0.,-1,"T" if desk else "")
		for u in o.team.units:
			var loc=g.screen(g.flat(u.node),2.4)
			h.rect(loc-Vector2(18,2),36,4,"171614")
			h.rect(loc-Vector2(18,2),36*maxf(u.hp,0.)/u.maxhp,4,"6ffad2")
			if u.shield>0.:h.rect(loc-Vector2(18,7),36*minf(1.,u.shield/maxf(16.,u.maxshield)),3,"9fd8ee")
	if o.s.calls and not g.bag.on and not o.Rules.active(o.s,o.Rules.ISOLATED):
		h.badge(Vector2(h.right-51,h.top+130),32,"air",preload("res://old/underground.gd").support(g,o.s.support),"call",o.s.cool<=0,0.,maxf(0.,o.s.cool),o.s.calls,"V" if desk else "")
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
	o.auxiliary.overlay(h)
	o.director.Play.hud(h,o.director,86 if is_instance_valid(g.current_boss) and g.current_boss.health>0 else 0)
	for z in g.enemies:
		if z.has_meta("nest"):h.label("NEST",g.screen(g.flat(z),1.77),17,h.LIME)
		elif o.s.scan>0 and z.kind!=7:h.label("+",g.screen(g.flat(z),2.5),17,h.LIME)
