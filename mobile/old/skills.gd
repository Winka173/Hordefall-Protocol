extends RefCounted
const Talents=preload("res://old/talents.gd")
const Adapt=preload("res://old/adaptation.gd")
const C=preload("res://old/catalog.gd")
const Ascend=preload("res://old/ascend.gd")
const Passives=preload("res://old/passives.gd")
const Pacts=preload("res://old/pacts.gd")
const Identity=preload("res://old/identity.gd")
const Variety=preload("res://old/variety.gd")
const START=[1,6,7,1,9,24,10,15,19,2,32,3,6,18,17,5]
const KIT=["WEAPON","VEST","BOOTS","RELAY","SUMMON"]
const EVOLVED=["STORM","REACTIVE","PHANTOM","MEDICAL","TESLA"]
const LOOT=Passives.LOOT
var job=0
var field
var items=Passives.new()
var host
const RAISE=7
const AURAS={8:"8bce86",11:"bfdb42",13:"71cae6"}
var s={"supplied":-1,"bank":0,"energy":0,"discharge":0,"frenzy":0,"raises":0,"adrenal":0.,"points":1,"nodes":[],"loot":[0,0,0,0,0,0,0,0],"gear":[1,1,1,1,1],"cool":0.,"active":0.,"burst":0.,"charge":0,"pulse":0.,"revived":false,"perk":{},"mod":0,"family":0,"subtype":0,"heal":0.,"ultimate":false,"extra":0.,"rage":0.,"sustain":0.,"focus":0,"focus_time":0.,"counter":0.,"tissue":0.,"haste":0.,"evade":0.,"riposte":0.,"sip":0.,"react":0.,"overclock":0.,"combined":0.,"spare_dash":true,"dashes":0,"trail":[],"relief":-1,"over":0.,"nested":false,"variant":0,"loaded":0.,"pacts":[],"first_aid":-1,"precision":0,"precision_time":0.,"surge":0,"storm":0.,"guard_step":0,"stakes":0,"rise":Ascend.fresh()}
func has_skill(i):return i in s.nodes
func perk(name):return s.perk.get(name,0)

func eligible(i):
	if i<0 or i>=12 or has_skill(i) or s.points<1:return false
	return i%6==0 or has_skill(i-1)

func learn(game,i):
	if not eligible(i):return
	s.points-=1
	s.nodes.append(i)
	var key=Talents.key(job,i)
	s.perk[key]=perk(key)+1
	if i%6==5:game.op.discover(game,"branch",job*2+i/6)
	if key=="frame":game.heal(30.)
	if key=="radio":game.op.s.calls+=1
	if key=="supply":game.tools+=2
	if key=="scan":game.op.s.scan=40.
	if key=="health":game.armor+=1
	if key=="reroll":game.op.s.rerolls+=2
	s.ultimate=s.nodes.size()>=7 and (has_skill(5) or has_skill(11))
	game.sound.play("pickup")

# Effects follow the node, so a checkpoint from an older tree gains the new ones.
func rebuild():
	s.perk={}
	for i in s.nodes:
		var key=Talents.key(job,i)
		s.perk[key]=perk(key)+1
	s.nested=false
	while s.loot.size()<LOOT.size():s.loot.append(0)
	while s.pacts.size()<Pacts.LOOT.size():s.pacts.append(0)

# Runs saved before the wider item list hold shorter arrays.
# Longest wait since the last cast, for the dial on the button.
var full=0.
func count(id):return s.loot[id] if id<s.loot.size() else 0
func cursed(id):return s.pacts[id] if id<s.pacts.size() else 0
func detail(game,id):return Passives.text(id,game.language==1)
func total():return s.loot.reduce(func(a,v):return a+v,0)

func storage():return 18 if perk("storage") else 12
func raise_cost():return RAISE-2 if perk("biomass") else RAISE
func max_health():return 120.+30.*perk("frame")+Ascend.health(self)+items.health(self)+Pacts.health(self)
func healing(game,n):
	n*=(1.+.3*perk("recovery"))*items.healing(self,game)*Pacts.healing(self)
	var room=maxf(0.,max_health()-game.player.health)
	if perk("overheal") and n>room and game.armor<3:
		s.over+=n-room
		if s.over>=25.:
			s.over=0.
			game.armor+=1
	if perk("stimulant") and n>=4. and room>0.:s.adrenal=maxf(s.adrenal,3.)
	return n

# There are no levels. A finished goal (the first event of a region, the horde,
# an alpha) pays one skill point, or scrap once every skill is learned.
func train(game):
	if game.bag.on:
		game.bag.earn(game)
		return
	var open=s.nodes.size()+s.points<12 or game.op.s.endless and s.rise.node.min()<Ascend.NODE_CAP
	if open:s.points+=1
	else:game.scrap+=15
	game.notify_player("+1 SKILL POINT" if open else "+15 SCRAP")
	game.sound.play("pickup")

func loot(game,id):
	if game.bag.on:
		game.bag.find(game)
		return
	while s.loot.size()<=id:s.loot.append(0)
	s.loot[id]+=1
	game.notify_player(LOOT[id]+"    x"+str(s.loot[id]))
	game.op.discover(game,"item",id)
	if id==21:game.heal(6.)
	if s.loot[id] in [1,3]:game.refresh_outfit()

# Bias drops toward the current class or an immediate need without locking the pool.
func smart_loot(game):
	if game.bag.on:
		game.bag.find(game)
		return
	var rng=game.op.loot_rng
	var roll=rng.randf()
	var item=rng.randi_range(0,7)
	if roll<.35:item=[1,7,0,4,4,3,2,0,3,3,7,5,6,5,1,2][job]
	elif roll<.57:
		if game.player.health<60:item=3
		elif not game.armor:item=4
		else:
			var core=s.loot.slice(0,Passives.CORE)
			item=core.find(core.min())
	loot(game,Passives.widen(self,game,game.op.Focus.passive(game,item)))
	if perk("quality") and rng.randf()<.25:loot(game,Passives.widen(self,game,rng.randi_range(0,7)))

func cost(i):
	return maxi(5,8*s.gear[i]-perk("craft")*2-(3 if job in [1,14] else 0))

func upgrade(game,i):
	if i>=0 and i<5 and s.gear[i]>=4 and Ascend.upgrade(game,i):return
	if i<0 or i>=5 or s.gear[i]>=4 or game.scrap<cost(i):return
	if s.gear[i]==3 and not game.parts and not s.loot.max() and not perk("workshop"):
		game.notify_player("FIND A PART OR PASSIVE")
		return
	game.scrap-=cost(i)
	s.gear[i]+=1
	game.refresh_outfit()
	if i==1:game.armor+=1
	if s.gear[i]==4:game.op.discover(game,"evolution",i)
	game.sound.play("pickup")

func durability():return 1.+.25*perk("health")+.1*(s.gear[4]-1)
func friend_power(family,ratio):
	return 1.+Ascend.ally(self)+items.ally(self)+Pacts.ally(self)+.13*perk("ally")+.1*(s.gear[4]-1)+.06*s.loot[0]*ratio+(.18 if job==family+1 or (job==10 and family==3) else 0.)
func movement():return 1.+minf(.34,.03*s.loot[6]+.045*perk("speed")+.055*(s.gear[2]-1))+Ascend.move(self)+Pacts.move(self)+(.2 if job==12 and s.active>0 else 0.)+(.25 if Identity.branch(self,9,1) else 0.)+(.18 if s.haste>0. else 0.)
func fire_rate():
	return 1.+Ascend.rate(self)+items.rate(self)+Pacts.rate(self)+(.22 if s.adrenal>0 else 0.)+.147*s.sustain*perk("relentless")+.07*perk("rate")+(.032*s.charge if job==0 else 0.)+((.8 if s.ultimate else .46) if job in [0,9,15] and s.active>0. else 0.)
func magazine(size):
	if perk("magazine"):size=ceili(size*1.3)
	return maxi(1,roundi(size*items.magazine(self)*Pacts.magazine(self)))
func reload_rate():
	return 1.+.12*perk("reload")+.45*(1.-pow(.81,s.loot[1]))+(.55 if job==0 and s.active>0 else 0.)
func crit_bonus():return minf(.45,.04*s.focus+.042*perk("crit")+.025*s.loot[2]+(.15 if job==6 else 0.))+(.85 if job==6 and s.active>0 else 0.)+items.crit(self)
# Three of the same item unlock one extra effect.
func reloaded():
	if s.loot[1]>=3:s.loaded=3.
	items.reloaded(self,host)

func shove(game):
	game.dash_wait*=Pacts.dash(self)
	items.dashed(self,game)
	if s.loot[6]<3:return
	var p=game.flat(game.player)
	for z in game.enemies.duplicate():
		if z.kind!=7 and p.distance_to(game.flat(z))<2.4:
			z.knock=p.direction_to(game.flat(z))*7.
			game.damage(z,12,z.knock.normalized(),false,false,"SHOCKWAVE")

func damage(game,z,critical):
	var bonus=(.2 if s.loaded>0. else 0.)+.06*s.loot[0]+(.22 if game.bag.on else .09)*(s.gear[0]-1)+(.08*int(game.bag.s.get("over",0)) if game.bag.on else 0.)+.09*perk("power")
	var dist=game.flat(z).distance_to(game.flat(game.player))
	bonus+=game.bag.damage(z,dist)
	if dist<=4.:bonus+=.18*perk("close")
	if dist>=6.:bonus+=.23*perk("range")
	if critical:bonus+=.18*perk("critical")
	if z.health<z.vitality*.35:bonus+=.34*perk("execute")
	if z.kind in [6,7] or z.has_meta("elite"):bonus+=.21*perk("elite")
	bonus+=Talents.damage(self,game,z)+Ascend.damage(self,game)+Identity.damage(self,game,z)+items.damage(self,game,z,dist)+Pacts.damage(self)
	if job==6 and (z.kind==7 or z.has_meta("elite")):bonus+=.35
	if job==7:bonus+=.32
	if job==11:bonus+=.1
	if job==9:bonus+=clampf(1.-game.player.health/max_health(),0.,1.)*.42
	if job==5:bonus+=.054*game.bag.organs(game)+(.51 if s.active>0 else 0.)
	if job==6 and s.ultimate and s.active>0 and (z.kind==7 or z.has_meta("elite")):bonus+=.42
	if job==15 and s.active>0:bonus+=.35+.05*s.bank
	if s.burst>0:bonus+=.31
	return 1.+bonus

func hit(game,z,critical):
	Talents.hit(self,game,z,critical)
	Identity.hit(self,game,z,critical)
	if job==13:s.energy=mini(storage(),s.energy+(2 if critical else 1))
	if z.health>0:
		if perk("poison") or s.mod==1 or job==11:z.poison=maxf(z.poison,1.6)
		if perk("bleed") or job==9:z.bleed=1.2
		if perk("freeze") or s.mod==2:z.frozen=maxf(z.frozen,.23)
		if perk("burn") or s.mod==3:z.burning=maxf(z.burning,1.45)
		if perk("push"):z.knock+=game.aim*2.1
		if perk("acid"):
			z.shield=maxf(0.,z.shield-7)
			if z.guard and z.shield==0:z.guard.visible=false
	Adapt.hit(game,z,critical)
	items.hit(self,game,z,critical)
	var point=game.flat(z)
	if critical and (s.loot[5] or job==13 or perk("shock")) or s.gear[0]==4 and game.ammo[game.gun]%4==0:
		game.chain(point,10+mini(s.loot[5],5)*3,2+perk("pierce")+2*int(Ascend.has(self,0,1))+int(s.loot[5]>=3),z)
	Ascend.shot(self,game,point,z)
	if perk("splash") and critical:game.blast(point,2.,12,z)

func on_kill(game,z):
	preload("res://old/cosmetics.gd").fallen(game,z)
	Adapt.killed(game,z)
	if z.kind==7 and not game.bag.on:train(game)
	if job==0:
		s.charge=mini(s.charge+1,11 if perk("momentum") else 8)
		s.extra=6. if perk("momentum") else 3.6
		if s.active>0 and s.ultimate:s.active=minf(9.,s.active+.18)
	if job==10 and z.get_meta("last_hit","") not in ["MINION","DEVOUR"]:
		s.raises=mini(raise_cost(),s.raises+1)
		if s.raises>=raise_cost() and game.op.team.add(game,3,5 if perk("heavy") else Variety.kind(game,3,z),game.flat(z),22.,"raised"):
			s.raises=0
			game.op.team.units.back()["el"]=game.mix.calling.mark(game,z)
	Talents.killed(self,game,z)
	items.killed(self,game,z)
	Pacts.killed(self,game,z)
	Identity.killed(self,game,z)
	if job==9 and s.active>0 and s.ultimate and s.frenzy>0:
		s.frenzy-=1
		game.heal(4.)
	var credited=game.kills-game.op.s.unpaid
	if (credited%5==0 if game.bag.on else true) and job==14 or perk("supply") and credited%(8 if game.bag.on else 4)==0:game.scrap+=1
	if job==15:
		s.stakes+=1
		if s.stakes>=Identity.stake(self,game):
			s.stakes=0
			smart_loot(game)
	if credited%4==0:
		if game.hurt<=0 and game.player.health>0:game.heal(mini(5,s.loot[3]+perk("heal")+(2 if job==8 else 0)))
		if perk("ammo"):game.ammo[game.gun]=mini(game.capacity(game.gun),game.ammo[game.gun]+4)
	if z.has_meta("elite") and not game.bag.on:
		smart_loot(game)
		items.lucky(self,game)
	if perk("spread") and z.poison>0:
		for enemy in game.enemies:
			if game.flat(enemy).distance_to(game.flat(z))<3.:enemy.poison=2.5

func defense(game,n,reason):
	if s.active>0 and job in [4,12]:
		# Fortress absorbs most of a hit. Only the evasive class ignores it.
		if job==4 and s.ultimate and s.heal<=0.:
			s.heal=2.5
			var answer=Identity.counter(self,game,3.6,24+12*perk("reflect"))
			game.blast(game.flat(game.player),answer[0],answer[1],null,"COUNTER")
		if job==12:return 0
		n=maxi(1,roundi(n*.55))
	if perk("evasion") and randf()<.15:
		game.add_float(game.flat(game.player),"DODGE","9fe6ff",28)
		return 0
	if s.gear[1]==4 or perk("reflect"):game.chain(game.flat(game.player),18,2)
	if Adapt.active(Adapt.tags(game),4):
		for z in game.enemies:
			if game.flat(z).distance_to(game.flat(game.player))<2.5:z.knock=game.flat(game.player).direction_to(game.flat(z))*9.
	var resist=.05*game.power(12)+(.1 if job==4 else 0.)+.056*(s.gear[1]-1)+.06*perk("guard")+Talents.resist(self,game)+Ascend.resist(self)+.23*(1.-pow(.74,s.loot[4]))+items.resist(self,game,reason)+Pacts.resist(self)
	match job:
		# A pack draws blows away, and poisoned or blasted foes hit less hard.
		10:resist+=.06*mini(4,game.op.team.units.size())
		11:resist+=.08+.05*mini(4,game.enemies.filter(func(z):return z.poison>0. and game.flat(z).distance_squared_to(game.flat(game.player))<36.).size())
		7:resist+=.27
		6:resist+=.16
		5:resist+=.08
	if reason in ["BLAST","FIRE","ACID"]:resist+=.16*perk("blast")+(.26 if job in [7,11] else 0.)
	if job==12 and game.dash_wait>.57:resist+=.21
	n=items.absorb(self,game,maxi(1,roundi(n*(1.-minf(.73,resist)))))
	if game.armor<=0 and n>=game.player.health and not s.revived and (perk("revive") or (job==8 and s.ultimate)):
		s.revived=true
		game.player.health=55.
		game.hurt=2.
		return 0
	return n

func field_radius():return 4.74 if job==13 else 6.+float(perk("radius"))+(2. if Identity.branch(self,11,0) else 0.)

func tick(game,dt):
	s.heal=maxf(0.,s.heal-dt)
	s.cool=maxf(0.,s.cool-dt)
	s.active=maxf(0.,s.active-dt)
	if s.active>0 and job in AURAS:
		if not is_instance_valid(field):field=game.disc(game.flat(game.player),field_radius(),AURAS[job],.06,"pool")
		field.position=game.surface(game.flat(game.player),.058)
	elif is_instance_valid(field):
		field.queue_free()
		field=null
	s.burst=maxf(0.,s.burst-dt)
	Talents.tick(self,game,dt)
	host=game
	items.tick(self,game,dt)
	Identity.tick(self,game,dt)
	s.adrenal=maxf(0.,s.adrenal-dt)
	s.loaded=maxf(0.,s.loaded-dt)
	s.extra=maxf(0.,s.extra-dt)
	if s.extra<=0:s.charge=0
	s.pulse-=dt
	if s.pulse<=0:
		s.pulse=1.
		Talents.pulse(self,game)
		Identity.pulse(self,game)
		Ascend.pulse(self,game)
		items.pulse(self,game)
		var mask=Adapt.tags(game)
		for i in 8:
			if Adapt.active(mask,i):game.op.discover(game,"synergy",i)
		var hp=0 if game.hurt>0 else game.power(17)+perk("regen")+(1 if s.gear[3]==4 else 0)+int(Ascend.has(self,3,1))
		if job==8 and s.active>0:hp+=7 if s.ultimate else 4
		if hp>0:game.heal(hp)
		if perk("repair") or (job==8 and s.active>0):
			for u in game.op.team.units:
				var local=job==8 and s.active>0 and game.flat(u.node).distance_to(game.flat(game.player))<=field_radius()
				if local or perk("repair"):u.hp=mini(u.maxhp,u.hp+(8 if local and s.ultimate else 3))
		if job==11 and s.active>0:
			for z in game.enemies:
				if game.flat(z).distance_to(game.flat(game.player))<field_radius():
					z.poison=3.
					if perk("synthesis"):
						z.burning=maxf(z.burning,1.2)
						z.frozen=maxf(z.frozen,.24)
					if s.ultimate:
						z.shield=maxf(0.,z.shield-13.)
						if z.shield==0. and z.guard:z.guard.visible=false
						if z.kind!=7:z.frozen=maxf(z.frozen,.27)
		if job==13 and s.active>0:game.chain(game.flat(game.player),29+s.discharge,3+int(s.ultimate))
		if job==2 and game.op.team.units.is_empty():game.op.team.add(game,1,Variety.kind(game,1),game.flat(game.player),-1.,"class")

func activate(game):
	if game.state!="play" or s.cool>0 or game.convoy.driving or not game.op.taught(game,1):return
	var p=game.flat(game.player)
	var ult=s.ultimate
	s.active=(9. if ult else 5.)+perk("duration")*1.8
	s.cool=maxf(7.,[19.,16.,17.,25.,20.,20.,16.,22.,26.,18.,24.,19.,14.,20.,28.,25.][job]-1.7*perk("cooldown")-minf(5.,s.loot[7])-.7*(s.gear[3]-1))
	s.cool=maxf(6.,s.cool-Ascend.haste(self))*Pacts.recharge(self)
	items.activated(self)
	# Skill forms trade strength for recovery. Neither is simply better.
	var force=[1.,.7,1.4][s.variant]
	s.active*=force
	s.cool*=[1.,.65,1.4][s.variant]
	if job in [4,12]:s.cool=maxf(s.cool,s.active+4.)
	if Ascend.has(self,3,2):game.heal(20.)
	if perk("shield"):game.armor+=1
	var count=maxi(1,1+perk("extra")+int(ult)+int(s.variant==2)-int(s.variant==1))
	var team=game.op.team
	var radius=5.+perk("radius")+(2. if ult else 0.)
	match job:
		0:game.ammo[game.gun]=game.capacity(game.gun)
		1,2,3,10:
			var family=3 if job==10 else job-1
			var id=Variety.kind(game,family)
			var evolved=s.gear[4]==4 or perk("evolve")
			if job==10:count+=1
			var life=(22.+perk("duration")*4.)*force
			# Specialists take the first places so a full squad still has them.
			var special=[]
			if perk("medic"):special.append(4)
			if perk("gunner"):special.append(1)
			if perk("alpha"):special.append(7)
			var branch=Identity.side(self) if ult else -1
			var formation=branch if job==2 else -1
			if not game.bag.on:
				if evolved:id=[2,3,6,7][family]
				if ult and job==1 and s.gear[4]!=4:id=2 if has_skill(5) else 3
			else:
				# One advanced machine leads, the others still follow the gun.
				if evolved:special.append([Variety.SHIELD,Variety.CARRIER,6,7][family])
				if job==1 and branch==0:special.append(Variety.SHIELD)
				if job==1 and branch==1:special.append(3)
				if formation==0:special.append(Variety.CARRIER)
				if job==10 and branch==0:count+=2
				if job==10 and branch==1:special.append(7)
				# What is needed right now takes the place of one of them.
				var help=Variety.need(game,family)
				if help>=0 and Variety.fresh(game,family,help) and help not in special:
					special.push_front(help)
					count-=1
			if formation==0:
				id=1
				count+=2
			elif formation==1:id=2
			var once=[]
			for i in special:if i not in once:once.append(i)
			special=once
			for j in count+special.size():
				team.add(game,family,special[j] if j<special.size() else id,p+game.aim.rotated((j-(count+special.size()-1)*.5)*.8)*1.9,life,"class")
			if formation==1:
				for u in team.units:
					if u.family==1 and u.id==2 and u.owner=="class" and not u.get("armoured",false):
						u["armoured"]=true
						u.maxhp*=2
						u.hp=u.maxhp
			if job==10 and branch==1 and game.bag.on:
				for u in team.units:
					if u.family==3 and u.id==7 and u.owner=="class" and not u.get("armoured",false):
						u["armoured"]=true
						u.maxhp*=2
						u.hp=u.maxhp
			if perk("overclock"):s.overclock=7.
			if job==3 and ult:
				game.op.support(game,11)
				if branch==0:s.combined=10.
				else:
					for i in 6:game.lob(p,p+game.aim*(5.5+1.7*(i/2))+game.aim.orthogonal()*(i%2-.5)*2.6,120,.8+i*.22,"SKILL")
		4:
			game.armor=maxi(game.armor,1)
			game.blast(p,radius,46*force,null,"SKILL")
		5:
			for z in game.enemies:
				if p.distance_to(game.flat(z))>radius+2.:continue
				z.poison=4.
				if ult:
					if game.power(14):z.burning=3.
					if game.power(16):z.frozen=1.44
					if game.power(8):z.bleed=3.
			if ult and game.power(11):game.chain(p,39,5)
			game.heal(15.*force)
		6:
			game.op.s.scan=s.active
			if ult:
				for z in game.enemies:
					if z.kind==7 or z.has_meta("elite"):game.add_float(game.flat(z),"MARK","ffcc5c",23)
		7:
			for i in range(roundi(((7 if ult else 4)+2*perk("extra"))*force)):
				game.lob(p,p+game.aim*5.5+Vector2.from_angle(i*2.4)*(1.+i*.34),150,.52+i*.18,"SKILL")
				if ult and Identity.side(self)==1:game.lob(p,p+game.aim*5.5+Vector2.from_angle(i*2.4)*(1.+i*.34),85,1.3+i*.18,"SKILL")
			if ult and Identity.side(self)==0:
				for i in 5:game.lob(p,p+game.aim*9.5+Vector2.from_angle(i*2.4)*(.8+i*.42),130,1.7+i*.16,"SKILL")
		8:game.heal(30.*force)
		9:
			s.frenzy=6 if ult else 0
			game.blast(p,radius,95*force,null,"SKILL")
		11:
			for z in game.enemies:
				if p.distance_to(game.flat(z))<radius+1.:z.poison=6.*force
		12:
			game.dash_wait=0.
			game.dash()
			if perk("decoy"):game.place_tool(4,p,2.,"96dade",game.aim,5.,0.)
			if ult and Identity.side(self)==0:
				s.active+=2.
				s.cool=maxf(s.cool,s.active+4.)
				game.place_tool(4,game.resolve(p+game.aim.orthogonal()*2.,.4),2.,"96dade",game.aim,5.,0.)
		13:
			s.discharge=s.energy*(2 if ult else 1)
			s.energy=0
			if ult and Identity.side(self)==1:game.armor+=1
			if perk("storm"):game.blast(p,radius,46+3*s.discharge,null,"SKILL")
			for z in game.enemies:
				if p.distance_to(game.flat(z))<radius:
					z.frozen=2.*force
					z.shield=0.
					if z.guard:z.guard.visible=false
		14:
			game.ammo[game.gun]=game.capacity(game.gun)
			s.burst=4.
			var window=4+game.op.s.tier if game.op.s.endless else game.room
			if window!=s.supplied:
				s.supplied=window
				game.scrap+=5
				game.tools+=1
				if ult:
					smart_loot(game)
					if Identity.side(self)==0:game.scrap+=10
			if ult and Identity.side(self)==1:team.add(game,0,Variety.pick(game,0),p+game.aim*1.9,24.,"class")
		15:
			var window=4+game.op.s.tier if game.op.s.endless else game.room
			s.bank=mini(5,maxi(s.bank,game.op.s.risk))
			if window!=s.supplied:
				s.supplied=window
				if ult or game.op.loot_rng.randf()<(.85 if perk("odds") else .6):
					game.scrap+=12
					if ult and Identity.side(self)==0:smart_loot(game)
				else:
					game.scrap=maxi(0,game.scrap-6)
					s.bank=mini(5,s.bank+1)
	game.feel.powers.cast(game,job,ult)
	game.notify_player(C.CLASSES[job].ultimate if ult else C.CLASSES[job].active)
