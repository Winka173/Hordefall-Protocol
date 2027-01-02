extends RefCounted
# One source of area attacks and at most one defensive and one movement
# modifier. This keeps secondary mutations from multiplying hazard counts.
const PLATE=[8,9,12,13,14,15]
const RUSH=[16,17,21,22]
const HUES=["df6428","73cfda","b5bc44","8acedf","b3bb46","ea7343","b83234","b28d42","808575","759aab","94b84c","deb863","a18362","97785b","d0b586","91897a","eb8e44","d64c35","a94f5e","e56b27","af613e","a48841","be8557","d74729","a86b87","80669a","cdb45f","bb6572","648aac","957398","94a436","daaa45"]
const LABELS=["EMBER","ARC","TOXIC","FROST","ACID","VOLATILE","BLOOD","SPORE","ARMOR","SHIELD","REGEN","MIRROR","FORT","ADAPT","BONE","RESIST","FRENZY","RAGE","DRAIN","BLAST","CRUSH","HASTE","HUNTER","RUPTURE","SPLIT","PULL","LEADER","BROOD","JAM","PHASE","LEECH","APEX"]
static func roll(g,id,spare):
	if id<0:return []
	var r=g.op.rng
	var s=g.op.s
	var ids=[id]
	var limit=preload("res://old/tactics.gd").tier(s.tier)[2] if s.endless else 2
	if limit<2 or spare<1 or (not s.endless and (g.room<2 and s.danger<7 or r.randf()>(.45 if s.danger>=7 else .21))):return ids
	var plate=PLATE[r.randi_range(0,PLATE.size()-1)]
	var rush=RUSH[r.randi_range(0,RUSH.size()-1)]
	if limit>=3 and spare>=2 and id not in PLATE and id not in RUSH:
		ids.append(plate)
		ids.append(rush)
	elif id in PLATE:ids.append(rush)
	elif id in RUSH:ids.append(plate)
	else:ids.append(rush if r.randf()<.5 else plate)
	return ids

static func list(z):
	return z.get_meta("strains",[z.get_meta("elite",-1)])

static func mark(z,ids,restore=false):
	z.set_meta("elite",ids[0])
	z.set_meta("strains",ids)
	if not restore:
		for id in ids:
			if id in [8,9,12,14,31]:z.shield+=80
			if id in [16,21,22]:z.stride*=1.15
			if id==9:z.set_meta("veil",7.)
		z.set_meta("heal_left",roundi(.42*z.vitality))
	var label=PackedStringArray()
	for i in ids.size():
		var id=ids[i]
		label.append(LABELS[id])
		if i==0:
			# Drawn for a man, worn by something larger.
			var top=z.piece(z.torso,"crest%d"%id,func(m):z.Forms.crest(m,id))
			top.scale=Vector3.ONE*1.24
			top.position.y=-.12
			continue
		var node=z.piece(z.torso,"strain-%d-%d"%[id,i],func(m):
			var c=HUES[id]
			var x=(i-1)*.205
			if id in PLATE:
				for side in [-1,1]:
					var p=Vector3(.265*side,.53,-.02)
					m.solid(p,Vector3(.26,.24,.48),c,.75,Vector3(0,0,-side*.37),6)
					m.box(p+Vector3(0,.098,0),Vector3(.081,.061,.39),"49423d",Vector3(0,0,-side*.37))
			elif id in RUSH:
				for j in 3:
					var p=Vector3(x,.32+j*.125,-.23)
					m.rod(p,p+Vector3(x*.35,.197,-.26),.077,c,.11,5)
			else:
				for j in 4:
					var p=Vector3(.084*sin(j*2.5),.32+.084*j,-.27)
					m.solid(p,Vector3(.258,.246,.249),"593b38",.76)
					m.solid(p+Vector3(0,.068,-.076),Vector3(.184,.208,.18),c,.59)
				m.rod(Vector3(-.186,.57,.143),Vector3(-.22,.76,.07),.069,c,.28))
		# This overlay has no standalone physics body.
		node.remove_meta("salvage")
	z.set_meta("title"," + ".join(label))

static func recover(z,amount):
	var actual=minf(z.vitality-z.health,minf(amount,z.get_meta("heal_left",0.)))
	if actual<=0.:return
	z.health+=actual
	z.set_meta("heal_left",z.get_meta("heal_left")-actual)

static func tick(z,dt):
	if z.has_meta("veil"):
		var left=z.get_meta("veil")-dt
		if left<=0:
			z.shield=0.
			z.remove_meta("veil")
		else:z.set_meta("veil",left)
	if z.has_meta("adapt_time"):
		var left=z.get_meta("adapt_time")-dt
		if left<=0:
			z.remove_meta("adapt_time")
			z.remove_meta("guard_gun")
		else:z.set_meta("adapt_time",left)

static func strike(g,z,p,hp):
	var ids=list(z)
	if 16 in ids:z.cooldown*=.68
	if 21 in ids:z.cooldown*=.74
	if hp<=g.player.health:return
	if 18 in ids:recover(z,12.)
	if 6 in ids:
		g.op.s.wound=maxf(g.op.s.wound,2.8)
		g.op.s.wound_owner=g.attack_id(z)
	if 30 in ids:g.op.s.slow=maxf(g.op.s.slow,1.6)
	if 20 in ids:g.player.position=g.surface(g.resolve(g.flat(g.player)+p.direction_to(g.flat(g.player))*.76,.34))

static func resistance(g,z,amount,critical,shatter):
	for id in list(z):
		match id:
			11:
				if not critical and amount>12 and z.get_meta("mirror",0.)<=0.:
					z.set_meta("mirror",3.)
					g.op.threat.add_alert(g,g.flat(g.player),"impact",1.25,1.32,6,g.attack_id(z))
			13:
				if z.get_meta("guard_gun",-1)==g.gun and not critical:amount*=.7
				z.set_meta("guard_gun",g.gun)
				z.set_meta("adapt_time",2.5)
			15:
				z.frozen=0.
				z.poison=0.
				if not shatter:amount*=.82
			17:
				if z.health-amount<z.vitality*.5:z.stride=maxf(z.stride,1.65)
			29:
				if not critical and g.flat(g.player).distance_to(g.flat(z))>6.:amount*=.6
	return maxi(1,roundi(amount))
