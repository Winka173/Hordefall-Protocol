extends "balance.gd"
# One run as a person would play it: look for the guns, take one, hunt the
# foe that carries a part, search nearby houses, answer the call, then fight,
# step away and throw. Between regions it takes cards, fits, scraps, buys.
#   QA_JOB 0..15, QA_BATTLE_SEED, QA_DANGER, QA_ROOMS how many regions to play
#   QA_MAP=<id> opens in that region, for a player who has been here before
#   QA_RHYTHM=0 plain regions, QA_BEAT=front,nest,... the middle part by region
# Prints one BOT line of JSON.
const TASTE=["frame","fo","el","regen","nade2","nadefast"]
var cost=[0,0,0]
var shun=[]
var headed=null
var still=0.
var still_at=Vector2.ZERO
var bot={"gun2":-1,"kit":[],"rooms":[]}

func shop():
	var b=g.bag
	while b.cards(g):
		var rows=b.cards(g)
		var best=0
		for i in rows.size():
			if TASTE.any(func(t):return rows[i][0].begins_with(t)):
				best=i
				break
		b.pick(g,best)
	for i in range(b.s.hold.size()-1,-1,-1):
		var id=b.s.hold[i][0]
		var key=b.ITEMS[id][0]
		var worn=b.fitted(key)
		if worn==null or b.ITEMS[worn[0]][2]*2+worn[1]<b.ITEMS[id][2]*2+b.s.hold[i][1]:b.place(g,key,i)
	for i in range(b.s.hold.size()-1,-1,-1):
		if b.fitted("nade")==null and b.accepts("nade",b.s.hold[i][0]):b.place(g,"nade",i)
	if b.can_merge(g) and b.s.guns:
		var row=b.guns_all().filter(func(r):return not(r[0]=="guns" and r[1]==0))
		if row:b.merge(g,0,row[0])
	b.scrap_all(g)
	if g.player.health<g.max_health()*.7:b.buy(g,"heal")
	for what in ["gun","armor","gun","pack","armor","boots","gun"]:
		b.buy(g,what,b.next_packs()[0] if what=="pack" and b.next_packs() else -1)
	b.s.tray.clear()

func p0(x):return x.flat(x.player).round()

# Open the run in a given region instead of the drawn one.
func visit(id):
	g.op.s.map=id
	g.op.s.zones=[id]
	g.op.s.beats=[]
	g.story.zone=g.op.FORMS[id]
	g.expedition=g.Expedition.new()
	g.op.team=g.op.Squad.new()
	g.op.director=g.op.Events.new()
	g.op.threat=g.op.Threat.new()
	g.begin(g.player.health)
	if g.state=="flight":g.choice("skip")

func goal(p):
	var b=g.bag
	var best=null
	var far=INF
	for r in b.s.ground:
		if r.n in shun:continue
		var d=p.distance_to(r.pos)*(1. if r.kind in ["item","gun","gear"] else 2.5)
		if r.kind in ["scrap","med","plate"] and d>22.:continue
		if d<far:
			far=d
			best=r.pos
	for z in g.enemies:
		if z.has_meta("carry") and p.distance_to(g.flat(z))-6.<far:
			best=g.flat(z)+g.flat(z).direction_to(p)*5.
			far=p.distance_to(g.flat(z))-6.
	return best

# In the middle part of a region somebody who plays along walks to the work.
func follow(p,away,dest):
	var call=g.expedition.beat.aim(g)
	if call==null or p.distance_to(call)<1.6:return dest
	var way=path(call)
	if way==null:way=call
	return p+away.limit_length(1.5)+p.direction_to(way)*minf(2.2,p.distance_to(call))

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.reduced=true
	g.blood=0
	g.mobile=true
	g.mouse_mode=false
	g.account.classes=range(16)
	g.account.danger=10
	g.job=int(option("QA_JOB",0))
	g.chosen_seed=int(option("QA_BATTLE_SEED",5247))
	g.danger=int(option("QA_DANGER",3))
	seed(g.chosen_seed)
	var danger=g.danger
	var Rhythm=preload("res://rhythm.gd")
	Rhythm.always=option("QA_RHYTHM","1")!="0"
	var beats=option("QA_BEAT","").split(",",false)
	var told=true
	if option("QA_MAP","")!="":g.account.wins=1
	g.choice("hq")
	g.danger=danger
	g.choice("deploy")
	g.choice("skip")
	if option("QA_MAP","")!="":visit(int(option("QA_MAP",0)))
	var o=g.op
	var b=g.bag
	var last=int(option("QA_ROOMS",4))
	var mark=0.
	var hurt=0
	var lag=0.
	var target=null
	var frame=0
	var walls=Time.get_ticks_msec()
	var center=Vector2.ZERO
	var prev=-1
	var budget=int(option("QA_WALL",600))*1000
	while frame<72000 and Time.get_ticks_msec()-walls<budget:
		frame+=1
		if frame%60==0 and OS.has_environment("QA_TALK"):printerr(frame," ",g.state," t ",roundi(g.run_time_total)," wall ",(Time.get_ticks_msec()-walls)/1000," ",p0(g)," hp ",roundi(g.player.health)," near ",g.story.near.kind if g.story.near else "-"," foes ",g.enemies.size()," cost ",cost.map(func(v):return v/1000)," cells ",g.flow.size()," errand ",[errand.get("kind"),errand.get("status"),errand.pos.round()] if errand else "-"," to ",headed)
		var ex=g.expedition
		if g.state in ["paths","decision"]:
			bot.rooms.append([roundi(g.run_time_total-mark),o.s.damage_taken-hurt,roundi(g.player.health),g.scrap,b.s.found.size(),ex.beat.s.kind,ex.beat.s.get("won",true)])
			mark=g.run_time_total
			hurt=o.s.damage_taken
			if g.state=="decision" or g.room+1>=last:break
			shop()
			g.choice("travel_0")
			g.choice("skip")
			skipped.clear()
			errand=null
			prev=-1
			await process_frame
			continue
		if g.state!="play":break
		Rhythm.want=beats[g.room%beats.size()] if beats else ""
		if ex.phase!=prev:
			prev=ex.phase
			center=g.flat(g.player)
			print("room ",g.room," map ",o.s.map," phase ",prev," t ",roundi(g.run_time_total)," hp ",roundi(g.player.health)," kills ",g.kills," wall ",(Time.get_ticks_msec()-walls)/1000," at ",p0(g)," ",g.mix.title(g))
			if prev<=3:told=false
			if prev==3 and ex.beat.live():print("beat ",ex.beat.s.kind," path ",roundi(ex.beat.Play.span(ex.beat.s.path))," spots ",ex.beat.s.spots.map(func(v):return v.round()))
		if not told and ex.beat.s.get("done",false):
			told=true
			print("beat over ",ex.beat.s.kind," won ",ex.beat.s.won," after ",roundi(ex.beat.s.t)," s, issued ",ex.horde.issued,"/",ex.horde.total)
		if bot.gun2<0 and b.s.guns:bot.gun2=roundi(g.run_time_total)
		var p=g.flat(g.player)
		var u0=Time.get_ticks_usec()
		if frame%12==1:g.refresh_flow(p)
		cost[0]+=Time.get_ticks_usec()-u0
		lag-=1./30.
		if lag<=0. or not is_instance_valid(target) or target.health<=0:
			target=g.nearest(p,12.)
			lag=.35
		g.firing=target!=null and g.shot_limit(p,p.direction_to(g.flat(target)),p.distance_to(g.flat(target)))>=p.distance_to(g.flat(target))-.4
		if target:
			# A thumb is never exact.
			g.aim=p.direction_to(g.flat(target)).rotated(sin(g.run_time_total*2.3)*.05)
			if g.mix.stock>0 and g.enemies.filter(func(z):return g.flat(z).distance_to(g.flat(target))<2.6).size()>=3 and p.distance_to(g.flat(target))<7.:g.mix.throw(g,g.aim)
		if g.enemies.size()>3 and o.build.s.cool<=0:g.choice("cast")
		if g.reload_time<=0. and not target and g.ammo[g.gun]<g.capacity(g.gun)*.5:g.reload()
		var dest=null
		var near=g.nearest(p,4.2)
		if ex.phase<=2 or ex.phase==6:
			dest=goal(p)
			if dest==null and ex.phase==6:dest=ex.evac.destination(g)
			elif dest==null and not ex.available():dest=scouting(p)
			elif dest==null:dest=ex.evac.destination(g)
			headed=dest.round() if dest!=null else null
			if dest!=null:
				if p.distance_to(dest)>1.:dest=path(dest)
			if g.story.near and g.story.near.kind=="bag":
				# The gun of the class first, any other otherwise.
				var rows=b.s.ground.filter(func(r):return r.set==g.story.near.row.set and r.kind=="gun")
				g.bag.touch(g,rows[0] if rows else g.story.near.row)
			if (ex.available() or ex.phase==6) and p.distance_to(ex.evac.destination(g))<2.:g.interact()
			if near and dest!=null and p.distance_to(g.flat(near))<2.4:dest=p+g.flat(near).direction_to(p)*2.
		else:
			var away=Vector2.ZERO
			for z in g.enemies:
				var gap=p-g.flat(z)
				if gap.length()<5.5:away+=gap.normalized()*(5.5-gap.length())
			dest=p+away.limit_length(2.)+(center-p)*.12+Vector2.from_angle(g.run_time_total*.7)*.7
			if ex.lull>0. and goal(p)!=null:dest=path(goal(p))
			dest=follow(p,away,dest)
		var step=dodge(p)
		if step!=null:dest=step
		if g.state!="play":continue
		g.move_id=0
		g.stick=Vector2.ZERO
		if dest!=null:
			var way=dest-p
			if way.length()>.15:g.stick=Vector2(way.x,way.y/1.48).normalized()*minf(1.,way.length())
		# Whoever makes no headway gives up on that errand and on that thing.
		if p.distance_to(still_at)>1.5:
			still_at=p
			still=0.
		still+=1./30.
		if still>2.5:careful=true
		elif p.distance_to(still_at)>1.2:careful=false
		if still>8. and ex.phase<=2 or still>8. and ex.phase==6:
			still=0.
			bot.stuck=bot.get("stuck",0)+1
			if bot.stuck%25==0:print("stuck at ",p.round()," to ",headed," exit ",ex.evac.destination(g)," path ",path(ex.evac.destination(g))," carry ",g.enemies.filter(func(z):return z.has_meta("carry")).map(func(z):return g.flat(z).round())," ground ",b.s.ground.map(func(r):return [r.kind,r.pos.round(),r.n in shun]))
			if errand and not (errand.has("status") and p.distance_to(errand.pos)<4.):skipped.append(errand)
			for r in b.s.ground:
				if headed!=null and r.pos.distance_to(headed)<1.5:shun.append(r.n)
		if near and p.distance_to(g.flat(near))<1.3 and g.dash_wait<=0.:g.dash()
		var u1=Time.get_ticks_usec()
		cost[1]+=u1-u0
		var purse=g.scrap
		var was_near=g.story.near
		g.tick(1./30.)
		if g.scrap!=purse and OS.has_environment("QA_TALK"):printerr("SCRAP ",g.scrap-purse," t ",roundi(g.run_time_total)," toast ",g.toast_text if "toast_text" in g else ""," near ",was_near.label if was_near else "-"," kills ",g.kills)
		cost[2]+=Time.get_ticks_usec()-u1
		if frame%240==0:await process_frame
	bot.kit=[g.mix.title(g),b.s.found.size(),b.s.pack,b.s.cards.size(),o.build.s.gear.slice(0,3)]
	print("BOT ",JSON.stringify({"job":g.job,"seed":g.chosen_seed,"danger":g.danger,"end":g.state,"room":g.room,"time":roundi(g.run_time_total),"kills":g.kills,"reason":g.death_reason if g.state=="death" else "","phase":g.expedition.phase,"bot":bot,"wall":(Time.get_ticks_msec()-walls)/1000}))
	print("PASS []")
	quit()
