extends "atmosphere.gd"
# Side events of a normal run: what is drawn over many runs, and whether each
# newly opened one starts by walking in, survives a load, can be finished and
# can be left. Then the threads that come home in a later region.
#   QA_PART = d l r t p (draw, life, reactions, threads, places in all regions)
const NEW=[0,5,9,11,15,22,23,24,25,28,37,46,50,53,55,58,68,71,72,73,74,75,76,79]
const TRADE=[43,44,45,47,48,49,52,70]
var P
var e

func fresh(id,thread={}):
	e=g.op.director
	e.withdraw(g)
	for n in e.leaving:if is_instance_valid(n[0]):n[0].queue_free()
	e.leaving.clear()
	wipe()
	g.pools.clear()
	g.op.team.units.map(func(u):u.life=.01)
	for u in g.op.team.units:
		u.node.queue_free()
		u.ring.queue_free()
	g.op.team.units.clear()
	g.fx_field.fires.clear()
	g.bag.s.erase("event_part")
	g.dark_time=0.
	if thread:g.op.s.due=thread
	e.make(g,[id],true)
	return e.current()

# Only the event runs. Whole seconds of the game would take minutes.
func step(n,at=null,kill=true):
	for i in n:
		var j=e.current()
		if not j:return
		if at!=null or j.has("goal"):g.player.position=g.surface(g.resolve(at if at!=null else j.pos+Vector2(.5,.6),.34))
		g.player.health=100.
		g.op.dt=.1
		g.run_time+=.1
		if kill and i%6==0:
			for z in g.enemies.duplicate():
				z.shield=0.
				g.damage(z,99999,Vector2.UP,true)
		e.tick(g,.1)

func shoot_at(at,el,n):
	g.mix.core=el
	for i in n:
		g.player.position=g.surface(g.resolve(at+Vector2(0,4.6),.34))
		g.aim=g.flat(g.player).direction_to(at)
		g.shot_time=.2 if i%2 else -.1
		g.op.dt=.1
		e.tick(g,.1)
	g.mix.core=-1

func wake():
	var j=e.current()
	step(3,j.pos+Vector2(3,2),false)
	return e.current()

func draws():
	var s=g.op.s
	var early=[7,2,10,0,3,4,5,13,14,15,16,17]
	var late=[6,8,9,11,18,19,20,21,22,23,24,26,27,28]
	var room=g.room
	var map=s.map
	var seed_id=g.run_seed
	var count={}
	var fit=0
	var homes=0
	var shared=0
	var home=0
	var runs=400
	var last=[]
	var rare=0
	g.account["calls"]=[]
	g.chosen_seed=0
	for n in runs:
		g.run_seed=20000+n*37
		for key in ["stale","thread","due","told","lent"]:s.erase(key)
		s.heard=[]
		s.beats=[]
		var mine=[]
		for r in 4:
			g.room=r
			s.map=[early[n%12],late[(n*5+r)%14],late[(n*3+7)%14],29][r]
			var id=g.op.director.plain(g,[])[0]
			check(id not in TRADE and P.POOL.has(id),"drew %d"%id)
			check(id not in mine,"twice in a run %d"%id)
			var due=s.get("due",{})
			if due:home+=1
			else:
				var row=P.POOL[id]
				check(r>=row[0] and r<=row[1],"%d in region %d"%[id,r])
				if row[2]:
					homes+=1
					fit+=int(g.op.tactics.HABITAT[s.map] in row[2])
				if id in P.RARE or id in P.HEAVY:
					rare+=1
					check(r>1,"big one early %d"%id)
			mine.append(id)
			s.heard.append(id)
			count[id]=count.get(id,0)+1
			g.op.director.lend(g,id)
			check(s.beats.size()<=1,"beats pile up")
			# Everybody else finishes what he finds, a nest is left one time in two.
			var j={"id":id,"folk":[[Vector2.ZERO,80.,0,1]]}
			if due:j["back"]=due.back
			s.erase("due")
			g.op.director.weave(g,j,"skipped" if id==30 and n%2 else "success")
		shared+=mine.filter(func(id):return id in last).size()
		last=mine
		if n%40==0:
			# The same seed with the same memory tells the same story.
			var again=[]
			var stale=s.stale.duplicate()
			var written=g.account.calls.duplicate()
			for key in ["thread","due","told","lent"]:s.erase(key)
			s.heard=[]
			s.stale=stale
			for r in 4:
				g.room=r
				s.map=[early[n%12],late[(n*5+r)%14],late[(n*3+7)%14],29][r]
				var id=g.op.director.plain(g,[])[0]
				var j={"id":id,"folk":[[Vector2.ZERO,80.,0,1]]}
				if s.get("due",{}):j["back"]=s.due.back
				s.erase("due")
				again.append(id)
				s.heard.append(id)
				g.op.director.weave(g,j,"skipped" if id==30 and n%2 else "success")
			check(again==mine,"seed not kept %s %s"%[mine,again])
			g.account.calls=written
	for id in NEW:check(count.get(id,0)>0,"never drawn %d"%id)
	var top=count.values().max()
	check(count.size()>=57,"only %d different"%count.size())
	check(top<runs*4*.07,"one event too often %d"%top)
	check(shared/float(runs)<.35,"runs repeat %.2f"%(shared/float(runs)))
	check(fit>homes*.72,"region fit %.2f"%(fit/float(homes)))
	check(home>runs*.3,"threads %d"%home)
	print("NOTE draws ",runs*4," different ",count.size()," most ",top," least ",count.values().min()," at home ",snappedf(fit/float(homes),.01)," shared with the run before ",snappedf(shared/float(runs),.01)," came home ",home," rare ",rare)
	var rows=count.keys()
	rows.sort_custom(func(a,b):return count[a]>count[b])
	print("NOTE counts ",rows.map(func(i):return "%d:%d"%[i,count[i]]))
	g.room=room
	s.map=map
	g.run_seed=seed_id
	s.heard=[]
	s.beats=[]
	for key in ["stale","thread","due","told","lent"]:s.erase(key)

func lives():
	for id in NEW:
		var j=fresh(id)
		check(j!=null and j.get("far",false),"does not wait %d"%id)
		if j==null:continue
		j=wake()
		check(j!=null and j.has("goal"),"does not wake %d"%id)
		if j==null:continue
		step(12,j.pos+Vector2(2.6,1.8),false)
		j=e.current()
		if j:
			# Into a checkpoint and out of it.
			var before=[j.id,j.status,j.pos,snappedf(j.work,.01),j.need,j.folk.size(),j.spots.size()]
			var data=bytes_to_var(var_to_bytes(e.pack()))
			e.clear_call()
			var other=g.op.Events.new()
			other.restore(g,data)
			g.op.director=other
			e=other
			j=e.current()
			check(j!=null and [j.id,j.status,j.pos,snappedf(j.work,.01),j.need,j.folk.size(),j.spots.size()]==before,"load changed %d"%id)
			check(e.prop!=null or not P.PLAN[id][3],"nothing there after a load %d"%id)
		var won=g.op.s.events
		step(900)
		check(g.op.s.events==won+1,"cannot be finished %d %s"%[id,e.jobs[0].status])
		if not e.jobs[0].status=="success":print("NOTE stuck ",id," ",e.jobs[0].status," work ",e.jobs[0].work,"/",e.jobs[0].need," foes ",g.enemies.size()," left ",e.jobs[0].left," sent ",e.jobs[0].sent)
		check(e.marker==null and e.scene.is_empty(),"left things behind %d"%id)
		# And walked away from.
		j=fresh(id)
		wake()
		e.withdraw(g)
		check(e.jobs[0].status in ["skipped","partial","success"] and e.scene.is_empty() and e.prop==null,"cannot be left %d %s"%[id,e.jobs[0].status])
		if id%4==0:await process_frame

func reactions():
	var j=fresh(37)
	wake()
	step(14,e.current().pos+Vector2(3,3),false)
	j=e.current()
	shoot_at(j.pos,0,12)
	for i in 90:
		if j.sac<=0.:break
		step(1,j.pos+Vector2(5,5),false)
	check(j.sac<=0. and not e.prop==null and not e.prop.visible or j.status=="success","sac does not burn %s"%str(j.get("sac")))
	step(60)
	check(j.status=="success","outbreak goes on without its sac")
	j=fresh(9)
	wake()
	shoot_at(j.pos+Vector2(-.7,-.2),0,6)
	check(j.has("cook"),"belts do not cook off")
	j=fresh(50)
	wake()
	for i in 120:
		if j.u==1:break
		step(1,null,true)
	check(j.u==1,"power never went")
	shoot_at(P.seat(j),1,4)
	check(j.u==2,"a jolt does not help")
	j=fresh(55)
	wake()
	var had=j.work
	shoot_at(j.spots[1],1,4)
	check(j.work>had,"breaker ignores a shock round")
	j=fresh(75)
	wake()
	step(40,j.pos+Vector2(6,5),false)
	check(j.thaw<.05 and not g.enemies.any(func(z):return z.kind==7),"woke alone")
	shoot_at(P.seat(j),0,14)
	check(j.thaw>=1. and g.enemies.any(func(z):return z.kind==7 and z.get_meta("incursion",-1)==75),"nothing in the ice %.2f"%j.thaw)
	j=fresh(5)
	wake()
	check(j.folk.all(func(f):return f[2]==2),"wounded already up")
	step(260)
	check(g.op.team.units.filter(func(u):return u.owner=="rescue").size()>0,"nobody got up")
	j=fresh(58)
	wake()
	shoot_at(P.seat(j),2,4)
	check(j.get("cold",0.)>0.,"cells ignore frost")

func threads():
	# opener, its end, what comes back
	for row in [[2,"success",0],[68,"success",0],[12,"success",24],[72,"success",11],[71,"success",50],[30,"skipped",78]]:
		g.room=1
		var s=g.op.s
		for key in ["thread","due","told","lent"]:s.erase(key)
		s.heard=[row[0]]
		s.beats=[]
		var j=fresh(row[0])
		wake()
		j=e.current()
		if row[1]=="skipped":e.withdraw(g)
		else:e.resolve_call(g,row[1])
		check(s.get("thread",{}).get("id",-1)==row[2],"no thread from %d: %s"%[row[0],s.get("thread",{})])
		var data=bytes_to_var(var_to_bytes(s.thread))
		s.thread=data
		g.room=2
		g.bag.s.given=0
		g.bag.s.plan=[]
		var ids=e.plain(g,[])
		check(ids==[row[2]],"%d brought back %s"%[row[0],ids])
		check(not s.has("thread"),"thread kept")
		j=fresh(row[2],s.due)
		check(P.back(j) and j.back==row[0],"came as a stranger %d"%row[2])
		if row[2]==24:check(is_instance_valid(e.scene.get("flyer")),"no drone in the sky")
		g.story.message=""
		wake()
		j=e.current()
		check(g.story.message==P.HOME[row[2]],"said nothing: "+g.story.message)
		match row[2]:
			0:check(P.crew(g,j).size()==1 and (row[0]!=68 or j.get("look","")=="c5"),"nobody on watch")
			11,50:check(j.folk.size()==1,"nobody at the bench")
			78:
				step(4,j.pos+Vector2(5,4),false)
				check(P.mine(g,j).any(func(z):return z.scale.x>1.4),"the nest did not grow")
		# A real save in the middle of it.
		if row[2] in [0,78]:
			g.preview=false
			g.keep()
			g.preview=true
			g.start(true,"expedition")
			h=g.feel.haunt
			e=g.op.director
			j=e.current()
			check(j!=null and P.back(j) and j.back==row[0],"forgot who it was %d"%row[2])
			if row[2]==78:check(P.mine(g,j).any(func(z):return z.scale.x>1.4),"small again after a load")
		var lying=g.bag.s.ground.size()
		step(900)
		check(e.jobs[0].status=="success","return not finished %d %s"%[row[2],e.jobs[0].status])
		check(g.bag.s.ground.slice(lying).any(func(r):return r.kind=="item"),"no part for %d"%row[2])
		for r in g.bag.s.ground.duplicate():g.bag.remove(r)
		await process_frame
	# One part in a region, never more than the region may give.
	g.bag.s.given=3
	g.bag.s.erase("event_part")
	check(P.token(g,{"id":54,"pos":Vector2.ZERO})<0,"more parts than the region has")

# Every region puts its event within reach, in the open and off the story spots.
func places():
	var gaps=[]
	# All 33 take minutes: QA_FROM starts somewhere, every fourth is the rule.
	var from=int(OS.get_environment("QA_FROM"))
	for map in range(from,33,4):
		go(map%4,map,5247+map)
		e=g.op.director
		var me=g.flat(g.player)
		for id in [68,11]:
			var q=e.place(g,id,e.kind_of(id),0)
			var gap=q.distance_to(me)
			gaps.append(roundi(gap))
			check(gap>15. and gap<48.,"map %d event %d at %.1f m"%[map,id,gap])
			check(g.flow.has(g.nav_cell(q)),"map %d event %d out of reach"%[map,id])
			check(g.resolve(q,1.9).distance_to(q)<.1,"map %d event %d in a corner"%[map,id])
			check(g.story.spots.all(func(v):return v.pos.distance_to(q)>2.),"map %d event %d on a story spot"%[map,id])
	printerr("NOTE distances ",gaps,errors)

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	P=g.op.director.Play
	go(2,19,5247)
	e=g.op.director
	var want=OS.get_environment("QA_PART")
	for row in [["d",draws],["l",lives],["r",reactions],["t",threads],["p",places]]:
		if want and not row[0] in want:continue
		var n=errors.size()
		await row[1].call()
		print("NOTE part ",row[0]," ",Time.get_ticks_msec()/1000," s ",errors.slice(n))
	await done()
