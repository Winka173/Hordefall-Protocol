extends "persistence.gd"
# Marks against hits, a walking way out for every Alpha and for pairs, shapes,
# saves and clean-up. With a window it also checks pixels and takes pictures.
#   QA_PAIRS   how many seeded pairs to play (default 60)
#   QA_ONLY    hits | solo | pairs | town | state | look
const STEP=1./30.
const SPEED=5.1
const REACT=.35
var Mark
var alpha
var th
var home
var only=OS.get_environment("QA_ONLY")

func clear():
	for z in g.enemies.duplicate():
		if z.has_meta("alpha_state"):alpha.cleanup(z)
		z.queue_free()
	g.enemies=[]
	g.current_boss=null
	for a in th.pending:a[5].queue_free()
	th.pending=[]
	for p in g.pools:
		p[2].queue_free()
		p[3].queue_free()
	g.pools=[]
	g.incidents=[]
	g.fx_field.fires=[]
	g.fx_field.smoke=[]
	g.fx_field.warnings=[]
	alpha.shared=0.
	alpha.moves.clear(g)
	dry()
	g.op.s.slow=0.
	g.op.s.wound=0.
	g.op.build.s.cool=0.

# Water left by one attack would conduct the next one.
func dry():
	for f in g.op.elements.fields.duplicate():
		if f.k in ["puddle","rain"]:g.op.elements.drop(f)

func fresh():
	g.player.health=100000.
	g.hurt=0.
	g.armor=0
	g.gear=-1
	g.dash_time=0.

func boss(id,p,phase=0,incursion=-1):
	th.boss(g,p,id,incursion)
	var z=g.current_boss
	z.vitality=1000000.
	z.health=z.vitality*[1.,.58,.23][phase]
	z.set_meta("ability",0.)
	var a=z.get_meta("alpha_state")
	a.phase=phase
	a.organs=[9999.,9999.]
	return z

func marks():
	return g.level.find_children("*","MeshInstance3D",true,false).filter(func(n):return n.get_script()==Mark and not n.is_queued_for_deletion())

# The shape the shader draws, rebuilt from the values it was given.
func painted(n,p):
	var get_value=func(key):return n.mat.get_shader_parameter(key)
	var d=p-get_value.call("origin")
	if n.shape==Mark.FAN:
		var rays=get_value.call("crack")
		for i in get_value.call("cracks"):
			var along=d.dot(Vector2(rays[i].x,rays[i].y))
			if along>.5 and along<rays[i].z and absf(Vector2(rays[i].x,rays[i].y).cross(d))<Mark.thin(along):return true
		return false
	var table=Array(get_value.call("rim_at")).map(func(v):return v.length()) if n.shape<=Mark.STAY or n.shape==Mark.SWEEP else [0.]
	if table.size()==1:return false
	var at=(d.angle()/TAU+1.)*64.
	var r=lerpf(table[int(at)%64],table[(int(at)+1)%64],fposmod(at,1.))
	var inside=d.length()<r
	if n.shape==Mark.LANE:
		var axis=get_value.call("axis")
		var q=Vector2(d.dot(axis),axis.cross(d))
		var tooth=absf(fposmod(q.x*.83+(.37 if q.y<0. else 0.),1.)-.5)*2.
		inside=inside or (q.x<0. and q.x>-get_value.call("span")-.7+.35*absf(q.y) and absf(q.y)<.91*(.76+.24*tooth))
	return inside

func every_move():
	var found={}
	for id in 40+alpha.Titan.PACE.size():
		for list in (alpha.Titan.DECK[id-40] if id>=40 else (alpha.FINAL[id-36] if id>=36 else [alpha.DECK[id]])):
			for move in list:
				if not found.has(move):found[move]=id
	for id in alpha.Moves.RAGE.size():
		for move in alpha.Moves.RAGE[id]:
			if not found.has(move) and not alpha.Moves.CHAINS.has(move):found[move]=id
	return found

func arm(z,move,to,left=-1.):
	var a=z.get_meta("alpha_state")
	if is_instance_valid(z.marker) or a.cast:alpha.cleanup(z)
	a.act=0.
	a.ran=0.
	a.queue=[]
	a.cast=move
	a.from=g.flat(z)
	a.to=to
	if move in alpha.Moves.KINDS and move!="trail":
		var facing=to if to.distance_to(a.from)>.1 else a.from+Vector2(1,.2)
		var end=alpha.moves.aim(g,z,a,move,a.from,facing)
		if move in alpha.Moves.OWN:a.to=end
	if move in alpha.Titan.KINDS:a.aim=a.from.direction_to(to if to.distance_to(a.from)>.1 else a.from+Vector2(1,.2)).angle()
	a.duration=1.54 if move in alpha.MOVE else 1.35
	a.time=a.duration if left<0. else left
	alpha.marker(g,z,a)
	return a

func edge(table,turn):
	var at=(turn/TAU+1.)*64.
	return lerpf(table[int(at)%64],table[(int(at)+1)%64],fposmod(at,1.))

func samples(centre,r,rng,table):
	var list=[]
	for i in 14:
		var turn=TAU*i/14.+.1
		for d in [-.03,.03]:list.append(centre+Vector2.from_angle(turn)*(edge(table,turn)+d))
	for i in 16:list.append(centre+Vector2.from_angle(rng.randf()*TAU)*rng.randf()*r*1.4)
	return list

func hits():
	# An ally in the way takes a shot for the player.
	for u in g.op.team.units:
		u.node.queue_free()
		u.ring.queue_free()
	g.op.team.units=[]
	var rng=RandomNumberGenerator.new()
	rng.seed=6471
	var moves=every_move()
	check(moves.size()==44+alpha.Moves.KINDS.size()+alpha.Titan.KINDS.size(),"%d actions"%moves.size())
	var checked=0
	var harmless=0
	for move in moves:
		if OS.has_environment("QA_MOVES") and move not in OS.get_environment("QA_MOVES").split(","):continue
		clear()
		var z=boss(moves[move],home+Vector2(-3.4,.6))
		var from=g.flat(z)
		var to=from if move in alpha.LOCAL or move in alpha.AURA else home+Vector2(.7,-.3)
		if move in alpha.Moves.OWN or alpha.Titan.ARC.has(move):to=from
		var r=alpha.RANGE.get(move,1.94)
		if move in alpha.Moves.OWN:r=alpha.Moves.BEAM if move=="beam" else 4.
		arm(z,move,to)
		var points=samples(to,r,rng,z.marker.table if z.marker.table else Mark.outline(to,r))
		if move in alpha.Moves.OWN:
			points=[]
			for i in 60:points.append(from+Vector2.from_angle(rng.randf_range(-1.35,1.6))*rng.randf_range(.7,8.))
		if move in alpha.RUN or move in alpha.Titan.LASH:
			for i in 24:
				var way=from.direction_to(to)
				var side=way.orthogonal()*(1. if i%2 else -1.)
				points.append(from.lerp(to,i/24.)+side*(.8+(.1 if i%4<2 else -.1)))
			for i in 8:points.append(from-from.direction_to(to)*(.35+.09*i))
		for p in points:
			g.player.position=g.surface(p)
			fresh()
			z.position=g.surface(from)
			var a=arm(z,move,to)
			var mark=z.marker
			var expected=(mark.shape<Mark.BOOST or mark.shape>=Mark.FAN) and painted(mark,p)
			while a.cast:
				# A held player is dragged along. The first contact is what counts here.
				if a.get("caught",false):break
				alpha.tick(g,z,.031)
			while alpha.moves.salvos and g.player.health>=100000.:alpha.moves.tick(g,.031)
			var hurt=g.player.health<100000. or g.hurt>0.
			if hurt!=expected:errors.append("%s drawn %s hit %s at %.2f %s"%[move,expected,hurt,p.distance_to(to),(p-from).rotated(-a.get("aim",0.)).snapped(Vector2.ONE*.01)])
			checked+=1
			harmless+=int(not is_instance_valid(mark) or mark.shape>=Mark.BOOST and mark.shape<Mark.FAN)
			a.caught=false
			alpha.moves.clear(g)
			dry()
			for row in th.pending:row[5].queue_free()
			th.pending=[]
			for pool in g.pools:
				pool[2].queue_free()
				pool[3].queue_free()
			g.pools=[]
			g.fx_field.fires=[]
			g.fx_field.warnings=[]
			g.incidents=[]
			for foe in g.enemies.duplicate():
				if foe!=z:
					g.enemies.erase(foe)
					foe.queue_free()
			g.op.s.boss_adds=4
		await process_frame
	for effect in Mark.LOOK:
		clear()
		for p in samples(home,1.7,rng,Mark.outline(home,1.7,Mark.LOOK[effect][2],effect=="acid")):
			fresh()
			g.player.position=g.surface(p)
			th.add_alert(g,home,effect,1.7,1.,0 if effect=="phase" else 8,"enemy.1")
			var row=th.pending.pop_back()
			var expected=row[5].shape<Mark.BOOST and painted(row[5],p)
			th.resolve_alert(g,row)
			alpha.moves.clear(g)
			var hurt=g.player.health<100000.
			if hurt!=expected:errors.append("%s drawn %s hit %s at %.2f"%[effect,expected,hurt,p.distance_to(home)])
			checked+=1
			for extra in th.pending:extra[5].queue_free()
			th.pending=[]
			for pool in g.pools:
				pool[2].queue_free()
				pool[3].queue_free()
			g.pools=[]
			g.fx_field.fires=[]
		await process_frame
	# Cover. The table must agree with the ray used by bullets.
	var shaded=0
	var spots=g.arena.walls.filter(func(w):return w[0].distance_to(home)<30.).slice(0,24)
	for wall in spots:
		var p=g.resolve(wall[0]+Vector2(1.7,1.2),.5)
		var table=Mark.cover(g,p,4.2)
		var open=Mark.outline(p,4.2)
		for i in table.size():
			var limit=g.shot_limit(p,Vector2.from_angle(TAU*i/64.),4.2)
			if absf(table[i]-minf(open[i],limit+.1))>.002:errors.append("cover differs %.2f"%(table[i]-limit))
			shaded+=int(table[i]<open[i])
	check(shaded>50,"no cover sampled")
	print("Hit samples ",checked,"   harmless ",harmless,"   shaded rays ",shaded)
	clear()

# A plain player. It reads only what is painted, reacts late and never rolls.
var seen={}
func warnings(now):
	var list=[]
	var alive={}
	for n in marks():
		if n.shape>Mark.STAY and n.shape<Mark.FAN:continue
		var key=n.get_instance_id()
		alive[key]=true
		if not seen.has(key):seen[key]=now
		# Landed acid was announced by the stripes of the mark before it.
		if now-seen[key]<REACT and not (n.source is Array and n.source.size()==6):continue
		var v=func(k):return n.mat.get_shader_parameter(k)
		var left=n.source.time if n.source is Dictionary else (n.source[4] if n.source.size()==6 else n.source[0])
		var p=v.call("origin")
		if n.shape==Mark.FAN:
			left-=n.source.get("ran",0.)
			var rays=v.call("crack")
			for i in v.call("cracks"):
				if rays[i].z<.6:continue
				var way=Vector2(rays[i].x,rays[i].y)
				for k in 3:
					var t=left+(rays[i].w+rays[i].z*k/3.)/n.pace
					if t+rays[i].z/3./n.pace>0.:list.append([maxf(0.,t-.08),t+rays[i].z/3./n.pace+.08,p+way*rays[i].z*(k+1)/3.,.43,p+way*rays[i].z*k/3.])
			continue
		if n.shape==Mark.SWEEP:
			left-=n.source.get("ran",0.)
			var arc=v.call("span")
			for k in 18:
				var t=left+absf(arc)/n.pace*k/18.
				if t+absf(arc)/n.pace/18.<-.09:continue
				list.append([maxf(0.,t-.1),t+absf(arc)/n.pace/18.+.1,p+v.call("axis").rotated(arc*((k+.5)/18.-.5))*v.call("radius"),.42,p])
			continue
		if n.source is Array and n.source.size()==6:
			list.append([maxf(0.,left),left+1.29,p,1.96,null])
			continue
		var rim=Array(v.call("rim_at")).map(func(q):return q.length())
		if n.shape==Mark.LEAVE and rim.min()<.1:
			# A blow in one direction. Read the drawn edge ray by ray.
			for i in range(0,64,2):
				var far=maxf(rim[i],rim[(i+1)%64])
				if far>.1:list.append([left,left+.04,p+Vector2.from_angle(TAU*(i+.5)/64.)*far,far*.1,p])
		else:list.append([left,left+.04,p,v.call("radius"),null])
		if n.shape==Mark.LANE:list.append([maxf(0.,left-.35*n.source.duration),left,p,.91,p-v.call("axis")*v.call("span")])
		# A strip with the sign of fire goes on burning.
		if n.shape==Mark.LANE and v.call("glyph")==5:list.append([left,left+3.2,p,.87,p-v.call("axis")*v.call("span")])
		if n.shape==Mark.STAY:list.append([left,left+4.,p,.87,null] if v.call("glyph")==4 else [left,left+1.9,p,1.96,null])
	for f in g.fx_field.fires:list.append([0.,f[1],f[0],.87,null])
	for key in seen.keys():
		if not alive.has(key):seen.erase(key)
	return list

func clash(list,p,dir,d,margin):
	var stop=d/SPEED
	for h in list:
		var points=[]
		if h[1]>=stop:points.append(p+dir*d)
		var t=h[0]
		while t<minf(h[1],stop):
			points.append(p+dir*minf(d,t*SPEED))
			t+=.05
		for q in points:
			var c=h[2] if h[4]==null else Geometry2D.get_closest_point_to_segment(q,h[4],h[2])
			if q.distance_to(c)<h[3]+margin:return true
	return false

func route(list,p):
	if not clash(list,p,Vector2.ZERO,0.,.05):return Vector2.ZERO
	for margin in [.12,.03]:
		for d in [.4,.8,1.2,1.7,2.3,3.,3.8,4.7,5.6,6.6]:
			for i in 32:
				var dir=Vector2.from_angle(TAU*i/32.)
				if g.shot_limit(p,dir,d+.4)<d+.38 or g.resolve(p+dir*d,.34).distance_to(p+dir*d)>.02:continue
				if not clash(list,p,dir,d,margin):return dir
	return null

# Caught on bad ground: the shortest walk off it.
func bail(list,p):
	for d in [.5,1.,1.5,2.,2.6,3.4,4.4]:
		for i in 32:
			var dir=Vector2.from_angle(TAU*i/32.)
			if not clash(list,p+dir*d,Vector2.ZERO,0.,.05):return dir
	return Vector2.ZERO

var trapped=0
var casts=0
var held=0
var crowd=0
func play(bosses,casts_wanted,hug,label):
	seen={}
	var now=0.
	var made=0
	var last={}
	var hurt=0
	var stuck=0
	while made<casts_wanted and now<casts_wanted*5.5:
		now+=STEP
		fresh()
		g.op.s.boss_adds=4
		var p=g.flat(g.player)
		var list=warnings(now)
		var dir=route(list,p)
		if dir==null:
			stuck+=1
			dir=bail(list,p)
		if hug and dir==Vector2.ZERO and list.is_empty():
			var goal=g.flat(bosses[0])
			if goal.distance_to(p)>.3:dir=p.direction_to(goal)
		# Stay on open ground so that every sector is sampled.
		g.player.position=g.surface(g.resolve(p+dir*SPEED*STEP,.34))
		g.walking=dir
		for z in bosses:z.get_meta("alpha_state").age=0.
		th.tick(g,STEP)
		g.update_enemies(STEP)
		g.fx_field.track(g,STEP)
		g.arena.terrain.flush()
		for pool in g.pools.duplicate():
			pool[4]-=STEP
			if pool[4]<=0. and pool[4]>-1.29 and g.flat(g.player).distance_to(pool[1])<1.96:g.injure(9,"ACID",pool[1])
			if pool[4]<-1.29:
				pool[2].queue_free()
				pool[3].queue_free()
				g.pools.erase(pool)
		for foe in g.enemies.duplicate():
			if foe not in bosses:
				g.enemies.erase(foe)
				foe.queue_free()
		for z in bosses:
			var a=z.get_meta("alpha_state")
			if a.cast and last.get(z,"")=="":made+=1
			held+=int(a.get("held",0)>last.get(str(z),0))
			last[str(z)]=a.get("held",0)
			last[z]=a.cast
		crowd=maxi(crowd,th.pending.size()+bosses.filter(func(z):return z.get_meta("alpha_state").cast!="").size())
		if g.player.health<100000.:
			hurt+=1
			if OS.has_environment("QA_TRACE"):print(label," t %.2f "%now,g.death_reason," ",bosses.map(func(z):return [z.get_meta("boss"),z.get_meta("alpha_state").cast,z.get_meta("alpha_state").cycle])," ",th.pending.map(func(r):return [r[2],r[0]]))
	casts+=made
	trapped+=stuck
	if made<casts_wanted:errors.append(label+" only %d casts"%made)
	if hurt:errors.append(label+" hit %d"%hurt)

func ground():
	g.arena.terrain.cells.fill(0)
	g.fx_field.wet=[]

func solo():
	casts=0
	for id in 40+alpha.Titan.PACE.size():
		for phase in 3:
			clear()
			ground()
			g.player.position=g.surface(home)
			play([boss(id,home+Vector2.from_angle(id*1.7+phase)*3.6,phase)],5,phase==1,"solo %d/%d"%[id,phase])
			await process_frame
	print("Alone: ",3*(40+alpha.Titan.PACE.size())," fights, ",casts," casts, held ",held,", no route ",trapped," steps, at most ",crowd," marks")

func pairs():
	casts=0
	held=0
	trapped=0
	crowd=0
	var rng=RandomNumberGenerator.new()
	rng.seed=int(OS.get_environment("QA_PAIR_SEED")) if OS.has_environment("QA_PAIR_SEED") else 90133
	var count=int(OS.get_environment("QA_PAIRS")) if OS.has_environment("QA_PAIRS") else 60
	for i in count:
		clear()
		ground()
		g.player.position=g.surface(home)
		if i%5==0:g.fx_field.wet=[home+Vector2(1.,1.)]
		var one=rng.randi_range(0,43)
		var two=(one+rng.randi_range(1,43))%44
		var turn=rng.randf()*TAU
		var pair=[boss(one,home+Vector2.from_angle(turn)*rng.randf_range(2.,6.),rng.randi_range(0,2)),boss(two,home+Vector2.from_angle(turn+rng.randf_range(.6,5.6))*rng.randf_range(2.,6.),rng.randi_range(0,2),1)]
		play(pair,10,i%3==1,"pair %d+%d #%d"%[one,two,i])
		await process_frame
	print("Pairs: ",count," fights, ",casts," casts, held ",held,", no route ",trapped," steps, at most ",crowd," marks")

# The same fights between real walls, cars and houses. Rooms are included, so
# this reports how often a walker is cornered and only fails when it is common.
func town():
	casts=0
	held=0
	trapped=0
	var rng=RandomNumberGenerator.new()
	rng.seed=5512
	var centre=home
	var sore=0
	var kept=errors
	var District=preload("res://district.gd")
	for i in 40:
		clear()
		ground()
		home=g.resolve(g.story.spots[i%g.story.spots.size()].pos if i%4==0 else District.street(rng.randf_range(-26.,26.),rng.randf_range(-7.,7.)),.5)
		g.player.position=g.surface(home)
		errors=[]
		var one=rng.randi_range(0,43)
		var spot=func(k):return g.resolve(home+Vector2.from_angle(k)*4.5,.6)
		play([boss(one,spot.call(i*1.1),i%3),boss((one+7+i)%44,spot.call(i*1.1+2.4),(i+1)%3,1)],8,false,"town %d"%i)
		if errors:
			sore+=1
			print("   ",errors," at ",home.snapped(Vector2.ONE*.1))
		await process_frame
	errors=kept
	home=centre
	check(sore<=4,"cornered in %d of 40 fights"%sore)
	print("Town: 40 fights, ",casts," casts, held ",held,", hit in ",sore)

func state_of(n):
	var v=func(k):return n.mat.get_shader_parameter(k)
	return [n.shape,v.call("origin").snapped(Vector2.ONE*.01),snappedf(v.call("radius"),.001),snappedf(v.call("span"),.01),snappedf(v.call("left"),.01),v.call("owner"),n.table.slice(0,9),snappedf(v.call("live"),.1)]

func state():
	clear()
	g.player.position=g.surface(home)
	# One class per verb.
	var classes={}
	var z=boss(39,home+Vector2(-3,0))
	for move in every_move():
		arm(z,move,home if move not in alpha.LOCAL and move not in alpha.AURA and not alpha.Titan.ARC.has(move) else g.flat(z))
		classes[z.marker.shape]=classes.get(z.marker.shape,[])+[move]
		var harmless=move in alpha.AURA or move in alpha.SUMMON
		check((z.marker.shape>=Mark.BOOST and z.marker.shape<Mark.FAN)==harmless,"class of "+move)
	check(classes.size()==7,"seven classes on casts")
	# Tips and notches must stay in order wherever a blow lands.
	for i in 400:
		var spot=Vector2(i*.37-70.,i*.91-180.)
		for kind in [[0,false],[4,false],[3,true]]:
			var line=Array(Mark.outline(spot,1.94,kind[0],kind[1]))
			if line.min()<1.94*.55 or line.max()>1.941:
				check(false,"torn outline %s %s"%[spot,kind])
				break
	for r in [1.25,1.94,3.2,5.]:
		for kind in [[0,false],[4,false],[3,true]]:
			var line=Array(Mark.outline(home+Vector2(r,kind[0]),r,kind[0],kind[1]))
			check(line.max()<=r+.001 and line.max()>r*.86 and line.min()<line.max()*.88,"outline too round %s %s"%[r,kind])
	print("Classes ",classes)
	clear()
	for low in [true,false]:
		g.reduced=low
		z=boss(0,home+Vector2(-4,0))
		arm(z,"charge",home)
		check(z.marker.shape==Mark.LANE and z.marker.visible,"reduced mark")
		clear()
	# Two Alphas, one lane, one follow-up, acid in the air and on the ground.
	var one=boss(0,home+Vector2(-4.4,.8))
	var two=boss(9,home+Vector2(3.6,-2.2),1,1)
	arm(one,"charge",home+Vector2(1.4,0),.9)
	th.add_alert(g,home+Vector2(2,2),"shock",1.7,1.1,10,"boss.9")
	th.add_alert(g,home+Vector2(-2,2),"acid",1.9,.8,7,"enemy.43")
	alpha.spill(g,g.flat(two),home+Vector2(0,-3),.4,"boss.9",1)
	alpha.spill(g,g.flat(two),home+Vector2(3,-4),-.5,"boss.9",1)
	alpha.shared=.7
	fresh()
	var before=marks().filter(func(n):return n.shape!=Mark.TRACE).map(state_of)
	await disk()
	th=g.op.threat
	alpha=th.alpha
	for foe in g.enemies:
		if foe.has_meta("alpha_state") and foe.get_meta("alpha_state").cast:alpha.tick(g,foe,0.)
	var after=marks().filter(func(n):return n.shape!=Mark.TRACE).map(state_of)
	before.sort()
	after.sort()
	check(before.size()==5 and str(before)==str(after),"marks differ after a save %s %s"%[before,after])
	check(marks().filter(func(n):return n.shape==Mark.TRACE).size()==1,"trace after a save")
	check(is_equal_approx(alpha.shared,.7),"shared after a save")
	# Death in the middle of a cast takes its mark along and leaves the others.
	one=g.enemies.filter(func(foe):return foe.has_meta("boss") and foe.get_meta("boss")==0)[0]
	var old=one.marker
	g.damage(one,100000000,Vector2.UP,true)
	check(old.is_queued_for_deletion() and one.marker==null,"mark outlives its Alpha")
	check(th.pending.size()==2,"pending of the other Alpha")
	await process_frame
	var count=marks().size()
	check(count==5,"left over marks %d"%count)
	clear()
	await process_frame
	check(marks().is_empty(),"marks after clearing")
	# Materials are taken from a pool and frames allocate nothing.
	z=boss(8,home+Vector2(3,0))
	var stock=0
	for i in 30:
		arm(z,"fuel",home)
		await process_frame
		if i==3:stock=Mark.spare.size()
	var mat=z.marker.mat
	var mesh=z.marker.mesh
	for i in 12:
		alpha.tick(g,z,.02)
		z.marker.refresh()
	check(z.marker.mat==mat and z.marker.mesh==mesh and Mark.spare.size()<=stock,"allocations %d"%(Mark.spare.size()-stock))
	clear()

func frame():
	for i in 2:await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func prep(p):
	g.player.position=g.surface(p)
	g.track(0.)
	g.camera.size=13.9
	g.hud_arrival=0.
	g.story.radio_time=0.
	g.message_time=0.
	g.banner=0.
	g.toast=0.
	g.numbers.clear()

func picture(label):
	g.hud.queue_redraw()
	(await frame()).save_png(ProjectSettings.globalize_path("res://../qa/telegraphs-13-"+OS.get_environment("QA_TAG")+label+".png"))

# The bright rim must end where the hit test ends, on flat and on broken ground.
func pixels():
	g.hud.visible=false
	g.player.visible=false
	var worst=1.
	var spill=0
	var tested=0
	for part in 4:
		clear()
		prep(home)
		var z=boss([9,0,12,8][part],home+Vector2(-3.4,.6))
		z.visible=false
		if part==3:
			g.arena.terrain.impact(home+Vector2(1.,0),1.3)
			g.arena.terrain.flush()
			prep(home)
		var bare=await frame()
		var a=arm(z,["bolt","charge","corrode","ignite"][part],home+Vector2(.5,0),.6)
		var drawn=await frame()
		var from=a.from
		var way=from.direction_to(a.to)
		var good=0
		var total=0
		for i in 72:
			var pair=[]
			var turn=TAU*i/72.
			for d in [-.045,.19]:pair.append(a.to+Vector2.from_angle(turn)*(edge(z.marker.table,turn)+d))
			if part!=1 and painted(z.marker,pair[1]):continue
			if part==1 and painted(z.marker,pair[1]):
				var side=way.orthogonal()*(1. if i%2 else -1.)
				var at=from.lerp(a.to,i/144.)
				var x=-from.distance_to(a.to)*(1.-i/144.)
				pair=[at+side*(Mark.torn(x,way.cross(side))-.045),at+side*1.07]
			var change=[]
			for p in pair:
				var at=g.camera.unproject_position(g.surface(p))*drawn.get_width()/g.get_viewport().get_visible_rect().size.x
				var u=drawn.get_pixelv(Vector2i(at))
				var v=bare.get_pixelv(Vector2i(at))
				change.append(absf(u.r-v.r)+absf(u.g-v.g)+absf(u.b-v.b))
			total+=1
			good+=int(change[0]>.16)
			spill+=int(change[1]>.12)
		worst=minf(worst,float(good)/total)
		tested+=total
		print("   ",a.cast," %d / %d"%[good,total])
	print("Pixels ",tested,"   rim found %.2f"%worst,"   outside ",spill)
	check(worst>.9 and spill<tested*.05,"painted edge is off")
	g.hud.visible=true
	g.player.visible=true
	ground()
	g.arena.terrain.flush()
	clear()

func face(z):
	var d=g.flat(g.player)-g.flat(z)
	z.rotation.y=atan2(d.x,d.y)

func scene(kind,p):
	clear()
	prep(p)
	var x
	var y
	match kind:
		"duel":
			x=boss(0,p+Vector2(-5.2,-2.2))
			y=boss(9,p+Vector2(4.8,-3.4),0,1)
			arm(x,"charge",p+Vector2(1.6,.6),.95)
			arm(y,"bolt",p+Vector2(.4,.4),.55)
			th.add_alert(g,p+Vector2(2.6,2.2),"shock",1.7,.9,10,"boss.9")
		"mix":
			x=boss(12,p+Vector2(-4.2,2.2))
			y=boss(8,p+Vector2(3.4,-3.4),0,1)
			arm(x,"corrode",p+Vector2(-.5,.5),.7)
			arm(y,"wave",p+Vector2(3.4,-3.4),.4)
			th.add_alert(g,p+Vector2(-3.6,-2.6),"fire",1.46,1.3,10,"boss.8")
			th.add_alert(g,p+Vector2(1.6,2.4),"frost",1.48,.6,10,"boss.8")
		"harmless":
			x=boss(31,p+Vector2(-3.6,-1.2))
			y=boss(16,p+Vector2(4.4,-1.6),0,1)
			arm(x,"rally",g.flat(x),.7)
			arm(y,"nest",p+Vector2(2.6,1.6),.7)
			th.add_alert(g,p+Vector2(-1.,2.4),"impact",1.56,.7,8,"enemy.39")
		"smoke":
			x=boss(24,p+Vector2(-4.4,-1.2))
			y=boss(21,p+Vector2(4.4,1.6),0,1)
			arm(x,"leap",p+Vector2(-.8,-.4),.1)
			arm(y,"spore",p+Vector2(1.2,.6),.75)
			g.fx_field.fire(g,p+Vector2(-1,-3),9.,"")
			g.burst(p+Vector2(1.6,-1.),.9)
			for i in 14:
				g.update_effects(.033)
				g.fx_field.track(g,.033)
	for z in g.enemies:face(z)

# A small solid thing between the two, so the shadow behind it can be seen.
func cover_scene():
	for wall in g.arena.walls:
		if wall[2].length()>2.3 or wall[2].length()<.7 or wall[0].distance_to(home)>24. or g.story.district.buildings.any(func(b):return b[0].distance_to(wall[0])<6.4):continue
		for way in [Vector2(1,.35),Vector2(1,-.35),Vector2(-1,.35),Vector2(-1,-.35)]:
			var side=wall[0]+way.normalized()*(1.1+wall[2].length()*.8)
			var spot=wall[0]-way.normalized()*(.7+wall[2].length()*.6)
			if g.resolve(side,.5)!=side or g.resolve(spot,.36)!=spot:continue
			clear()
			prep(spot)
			var z=boss(32,side)
			arm(z,"wave",side,.6)
			face(z)
			if Mark.inside(side,Mark.outline(side,4.2),spot) and not Mark.inside(side,z.marker.table,spot):
				print("   cover at ",spot)
				return
	clear()

func look():
	if DisplayServer.get_name()=="headless":return
	g.reduced=OS.get_environment("QA_LOW")=="1"
	var D=preload("res://district.gd")
	await pixels()
	for kind in ["duel","mix","harmless","smoke"]:
		scene(kind,D.street(14.,0.))
		await picture("day-"+kind)
	scene("mix",D.street(16.,-12.))
	await picture("grass")
	cover_scene()
	await picture("cover")
	clear()
	g.op.s.route=[19]
	g.op.leave(g)
	g.bag.s.merge({"due":0,"tray":[]},true)
	g.choice("travel_0")
	g.choice("skip")
	await process_frame
	g.tick(.02)
	for kind in ["duel","mix","harmless","smoke"]:
		scene(kind,D.street(26.,-4.))
		await picture("night-"+kind)
	clear()

func cost():
	clear()
	g.player.position=g.surface(home)
	var one=boss(8,home+Vector2(-4,0),2)
	var two=boss(11,home+Vector2(4,0),2,1)
	var a=arm(one,"inferno",home+Vector2(.3,0))
	var began=Time.get_ticks_usec()
	for i in 50:alpha.escape(g,alpha.zones(g))
	var check_us=(Time.get_ticks_usec()-began)/50.
	var b=two.get_meta("alpha_state")
	began=Time.get_ticks_usec()
	for i in 50:
		arm(two,"freeze",g.flat(two))
	var mark_us=(Time.get_ticks_usec()-began)/50.
	began=Time.get_ticks_usec()
	for i in 200:
		a.time-=.001
		one.marker.refresh()
	print("Cost   way out %d us, new mark %d us, one frame %.1f us"%[check_us,mark_us,(Time.get_ticks_usec()-began)/200.])
	clear()

func deploy():
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	g.op.director.withdraw(g)
	th=g.op.threat
	alpha=th.alpha

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.blood=0
	g.chosen_seed=5247
	g.job=0
	deploy()
	Mark=preload("res://telegraph.gd")
	home=preload("res://district.gd").street(5.,0.)
	# Fights use open ground. Buildings are covered by the ray test.
	if only in ["","hits"]:await hits()
	var walls=g.arena.walls
	var barrels=g.arena.barrels
	var targets=g.arena.wreckage.targets
	if only in ["","solo","pairs"]:
		g.arena.walls=[]
		g.arena.barrels=[]
		g.arena.wreckage.targets=[]
		if only!="pairs":await solo()
		if only!="solo":await pairs()
	g.arena.walls=walls
	if only in ["","town"]:
		g.arena.barrels=[]
		g.arena.wreckage.targets=[]
		await town()
	g.arena.barrels=barrels
	g.arena.wreckage.targets=targets
	if only in ["","state"]:
		cost()
		await state()
	if only in ["","look"]:
		# The fights above leave more rubble than any real run.
		clear()
		g.menu()
		g.expedition_saved={}
		deploy()
		await look()
	errors=errors.slice(0,40)
	await done()
