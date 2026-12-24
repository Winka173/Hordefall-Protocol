extends RefCounted
const Adapt=preload("res://adaptation.gd")
const C=preload("res://catalog.gd")
const START=[1,6,7,1,9,24,10,15,19,2,32,3,6,18,17,5]
const KIT=["WEAPON","VEST","BOOTS","RELAY","SUMMON"]
const EVOLVED=["STORM","REACTIVE","PHANTOM","MEDICAL","TESLA"]
const LOOT=["JACKETED ROUNDS","FAST MAG","OPTICS","MED GEL","KEVLAR","CAPACITOR","LIGHT FRAME","RECOVERY CHIP"]
const DETAILS=["+6% DAMAGE","FASTER RELOAD","CRITICAL CHANCE","HEAL ON KILLS","DAMAGE RESIST","CHAIN ON CRIT","MOVE SPEED","FASTER SKILLS"]
const PERKS=[
	"power reload duration freeze reload_power speed ammo crit critical execute elite rate",
	"ally health cooldown extra repair guard crit splash rate blast elite evolve",
	"ally duration cooldown ally extra health speed health power shock elite evolve",
	"ally health cooldown ally extra heal rate cooldown power splash supply evolve",
	"guard guard health reflect speed reflect shield close push reflect revive power",
	"power heal poison cooldown spread guard splash health heal craft elite critical",
	"crit crit critical pierce power mark range pierce rate speed elite execute",
	"power radius blast power splash duration extra breach splash burn push elite",
	"heal heal shield regen radius repair guard rate shield health revive cooldown",
	"rate close heal guard bleed heal execute push speed rate revive power",
	"supply cooldown health ally extra ally ally elite health poison splash evolve",
	"power duration poison acid spread guard splash burn shock freeze cooldown evolve",
	"speed cooldown crit speed dash decoy speed power crit pierce burn revive",
	"duration power cooldown freeze pierce shock splash shield reflect rate radius evolve",
	"supply supply scan supply scan crit elite craft heal power craft shield",
	"crit reroll guard crit supply supply revive poison power rate splash elite"]
var job=0
var field
const AURAS={8:"8bce86",11:"bfdb42",13:"71cae6"}
var s={"supplied":-1,"bank":0,"energy":0,"discharge":0,"frenzy":0,"raises":0,"adrenal":0.,"xp":0,"level":1,"points":0,"nodes":[],"loot":[0,0,0,0,0,0,0,0],"gear":[1,1,1,1,1],"cool":0.,"active":0.,"burst":0.,"charge":0,"pulse":0.,"revived":false,"perk":{},"mod":0,"family":0,"subtype":0,"heal":0.,"ultimate":false,"extra":0.}
func has_skill(i):return i in s.nodes
func perk(name):return s.perk.get(name,0)

func eligible(i):
	if i<0 or i>=12 or has_skill(i) or s.points<1:return false
	return i%6==0 or has_skill(i-1)

func learn(game,i):
	if not eligible(i):return
	s.points-=1
	s.nodes.append(i)
	var key=PERKS[job].split(" ")[i]
	s.perk[key]=perk(key)+1
	if key=="supply":game.tools+=2
	if key=="scan":game.op.s.scan=40.
	if key=="health":game.armor+=1
	if key=="reroll":game.op.s.rerolls+=2
	s.ultimate=s.nodes.size()>=7 and (has_skill(5) or has_skill(11))
	game.sound.play("pickup")

func need():return 52+(s.level-1)*12

func gain(game,xp):
	if s.level>=11 and not game.op.s.endless:return
	s.xp+=xp
	while s.xp>=need() and (s.level<11 or game.op.s.endless):
		s.xp-=need()
		s.level+=1
		var point=s.nodes.size()+s.points<12
		if point:s.points+=1
		else:game.scrap+=15
		game.notify_player(("LEVEL %d    /    +1 SP" if point else "LEVEL %d    /    +15 SCRAP")%s.level)
		game.sound.play("pickup")

func loot(game,id):
	s.loot[id]+=1
	game.notify_player(LOOT[id]+"    x"+str(s.loot[id]))
	game.op.discover(game,"item",id)

# Bias drops toward the current class or an immediate need without locking the pool.
func smart_loot(game):
	var rng=game.op.loot_rng
	var roll=rng.randf()
	var item=rng.randi_range(0,7)
	if roll<.35:item=[1,7,0,4,4,3,2,0,3,3,7,5,6,5,1,2][job]
	elif roll<.57:
		if game.player.health<60:item=3
		elif not game.armor:item=4
		else:item=s.loot.find(s.loot.min())
	loot(game,game.op.Focus.passive(game,item))

func cost(i):
	return maxi(5,8*s.gear[i]-perk("craft")*2-(3 if job in [1,14] else 0))

func upgrade(game,i):
	if i<0 or i>=5 or s.gear[i]>=4 or game.scrap<cost(i):return
	if s.gear[i]==3 and not game.parts and not s.loot.max():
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
	return 1.+.13*perk("ally")+.1*(s.gear[4]-1)+.06*s.loot[0]*ratio+(.18 if job==family+1 or (job==10 and family==3) else 0.)
func movement():return 1.+minf(.34,.03*s.loot[6]+.045*perk("speed")+.055*(s.gear[2]-1))+(.2 if job==12 and s.active>0 else 0.)
func fire_rate():
	return 1.+(.22 if s.adrenal>0 else 0.)+.07*perk("rate")+(.032*s.charge if job==0 else 0.)+((.8 if s.ultimate else .46) if job in [0,9,15] and s.active>0. else 0.)
func reload_rate():
	return 1.+.12*perk("reload")+.45*(1.-pow(.81,s.loot[1]))+(.55 if job==0 and s.active>0 else 0.)
func crit_bonus():return minf(.45,.042*perk("crit")+.025*s.loot[2]+(.15 if job==6 else 0.))+(.85 if job==6 and s.active>0 else 0.)
func damage(game,z,critical):
	var bonus=.06*s.loot[0]+.09*(s.gear[0]-1)+.09*perk("power")+.04*perk("mark")
	var dist=game.flat(z).distance_to(game.flat(game.player))
	if dist<=4.:bonus+=.18*perk("close")
	if dist>=6.:bonus+=.23*perk("range")
	if critical:bonus+=.18*perk("critical")
	if z.health<z.vitality*.35:bonus+=.34*perk("execute")
	if z.kind in [6,7] or z.has_meta("elite"):bonus+=.21*perk("elite")
	if job==9:bonus+=(1.-game.player.health/120.)*.74
	if job==5:bonus+=.054*game.parts.size()+(.51 if s.active>0 else 0.)
	if job==6 and s.ultimate and s.active>0 and (z.kind==7 or z.has_meta("elite")):bonus+=.42
	if job==15 and s.active>0:bonus+=.35+.05*s.bank
	if s.burst>0:bonus+=.31
	return 1.+bonus

func hit(game,z,critical):
	if job==13:s.energy=mini(12,s.energy+(2 if critical else 1))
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
	var point=game.flat(z)
	if critical and (s.loot[5] or job==13 or perk("shock")) or s.gear[0]==4 and game.ammo[game.gun]%4==0:
		game.chain(point,10+mini(s.loot[5],5)*3,2+perk("pierce"),z)
	if perk("splash") and critical:game.blast(point,2.,12,z)

func on_kill(game,z):
	Adapt.killed(game,z)
	gain(game,52 if z.kind==7 else (12 if z.has_meta("elite") else 3))
	if job==0:
		s.charge=mini(s.charge+1,8)
		s.extra=3.6
		if s.active>0 and s.ultimate:s.active=minf(9.,s.active+.18)
	if job==10 and z.get_meta("last_hit","") not in ["MINION","DEVOUR"]:
		s.raises=mini(9,s.raises+1)
		if s.raises==9 and game.op.team.add(game,3,s.subtype%8,game.flat(z),15.,"raised"):s.raises=0
	if job==9 and s.active>0 and s.ultimate and s.frenzy>0:
		s.frenzy-=1
		game.player.health=minf(120.,game.player.health+4.)
	var credited=game.kills-game.op.s.unpaid
	if job==14 or (perk("supply") and credited%4==0):game.scrap+=1
	if job==15 and credited%8==0:smart_loot(game)
	if credited%4==0:
		if game.hurt<=0 and game.player.health>0:game.player.health=minf(120.,game.player.health+mini(5,s.loot[3]+perk("heal")+(2 if job==8 else 0)))
		if perk("ammo"):game.ammo[game.gun]=mini(game.CAPACITY[game.gun],game.ammo[game.gun]+4)
	if z.has_meta("elite"):
		smart_loot(game)
	if perk("spread") and z.poison>0:
		for enemy in game.enemies:
			if game.flat(enemy).distance_to(game.flat(z))<3.:enemy.poison=2.5

func defense(game,n,reason):
	if s.active>0 and job in [4,12]:
		if job==4 and s.ultimate and s.heal<=0.:
			s.heal=1.25
			game.blast(game.flat(game.player),3.6,24+12*perk("reflect"),null,"COUNTER")
		return 0
	if s.gear[1]==4 or perk("reflect"):game.chain(game.flat(game.player),18,2)
	if Adapt.active(Adapt.tags(game),4):
		for z in game.enemies:
			if game.flat(z).distance_to(game.flat(game.player))<2.5:z.knock=game.flat(game.player).direction_to(game.flat(z))*9.
	var resist=.05*game.power(12)+(.18 if job==4 else 0.)+.056*(s.gear[1]-1)+.06*perk("guard")+.23*(1.-pow(.74,s.loot[4]))
	if reason in ["BLAST","FIRE","ACID"]:resist+=.16*perk("blast")+(.26 if job in [7,11] else 0.)
	if job==12 and game.dash_wait>.57:resist+=.21
	n=maxi(1,roundi(n*(1.-minf(.73,resist))))
	if game.armor<=0 and n>=game.player.health and not s.revived and (perk("revive") or (job==8 and s.ultimate)):
		s.revived=true
		game.player.health=55.
		game.hurt=2.
		return 0
	return n

func field_radius():return 4.74 if job==13 else 6.+float(perk("radius"))

func tick(game,dt):
	s.heal=maxf(0.,s.heal-dt)
	s.cool=maxf(0.,s.cool-dt)
	s.active=maxf(0.,s.active-dt)
	if s.active>0 and job in AURAS:
		if not is_instance_valid(field):field=game.disc(game.flat(game.player),field_radius(),AURAS[job],.073)
		field.position=game.surface(game.flat(game.player),.058)
	elif is_instance_valid(field):
		field.queue_free()
		field=null
	s.burst=maxf(0.,s.burst-dt)
	s.adrenal=maxf(0.,s.adrenal-dt)
	s.extra=maxf(0.,s.extra-dt)
	if s.extra<=0:s.charge=0
	s.pulse-=dt
	if s.pulse<=0:
		s.pulse=1.
		var hp=0 if game.hurt>0 else game.power(17)+perk("regen")+(1 if s.gear[3]==4 else 0)
		if job==8 and s.active>0:hp+=7 if s.ultimate else 4
		game.player.health=minf(120.,game.player.health+hp)
		if perk("repair") or (job==8 and s.active>0):
			for u in game.op.team.units:
				var local=job==8 and s.active>0 and game.flat(u.node).distance_to(game.flat(game.player))<=field_radius()
				if local or perk("repair"):u.hp=mini(u.maxhp,u.hp+(8 if local and s.ultimate else 3))
		if job==11 and s.active>0:
			for z in game.enemies:
				if game.flat(z).distance_to(game.flat(game.player))<field_radius():
					z.poison=3.
					if s.ultimate:
						z.shield=maxf(0.,z.shield-13.)
						if z.shield==0. and z.guard:z.guard.visible=false
						if z.kind!=7:z.frozen=maxf(z.frozen,.27)
		if job==13 and s.active>0:game.chain(game.flat(game.player),29+s.discharge,3+int(s.ultimate))
		if job==2 and game.op.team.units.is_empty():game.op.team.add(game,1,s.subtype%14,game.flat(game.player),-1.,"class")

func activate(game):
	if game.state!="play" or s.cool>0 or game.convoy.driving:return
	var p=game.flat(game.player)
	var ult=s.ultimate
	s.active=(9. if ult else 5.)+perk("duration")*1.8
	s.cool=maxf(7.,[19.,16.,17.,25.,20.,20.,16.,22.,26.,18.,24.,19.,14.,20.,28.,25.][job]-1.7*perk("cooldown")-minf(5.,s.loot[7])-.7*(s.gear[3]-1))
	if job in [4,12]:s.cool=maxf(s.cool,s.active+4.)
	if perk("shield"):game.armor+=1
	var count=1+perk("extra")+int(ult)
	var team=game.op.team
	var radius=5.+perk("radius")+(2. if ult else 0.)
	match job:
		0:game.ammo[game.gun]=game.CAPACITY[game.gun]
		1,2,3,10:
			var family=3 if job==10 else job-1
			var id=s.subtype%team.NAMES[family].size()
			if s.gear[4]==4 or perk("evolve"):id=[2,3,6,7][family]
			if job==10:count+=1
			if ult and job==1 and s.gear[4]!=4:id=2 if has_skill(5) else 3
			for j in count:team.add(game,family,id,p+game.aim.rotated((j-(count-1)*.5)*.8)*1.9,22.+perk("duration")*4.,"class")
			if job==3 and ult:game.op.support(game,11)
		4:
			game.armor+=2
			game.blast(p,radius,46,null,"SKILL")
		5:
			for z in game.enemies:
				if p.distance_to(game.flat(z))>radius+2.:continue
				z.poison=4.
				if ult:
					if game.power(14):z.burning=3.
					if game.power(16):z.frozen=1.44
					if game.power(8):z.bleed=3.
			if ult and game.power(11):game.chain(p,39,5)
			game.player.health=minf(120.,game.player.health+15.)
		6:
			game.op.s.scan=s.active
			if ult:
				for z in game.enemies:
					if z.kind==7 or z.has_meta("elite"):game.add_float(game.flat(z),"MARK","ffcc5c",23)
		7:
			for i in range(7 if ult else 4):
				game.lob(p,p+game.aim*5.5+Vector2.from_angle(i*2.4)*(1.+i*.34),150,.52+i*.18,"SKILL")
		8:game.player.health=minf(120.,game.player.health+30.)
		9:
			s.frenzy=6 if ult else 0
			game.blast(p,radius,95,null,"SKILL")
		11:
			for z in game.enemies:
				if p.distance_to(game.flat(z))<radius+1.:z.poison=6.
		12:
			game.dash_wait=0.
			game.dash()
			if perk("decoy"):game.place_tool(4,p,2.,"96dade",game.aim,5.,0.)
		13:
			s.discharge=s.energy*(2 if ult else 1)
			s.energy=0
			for z in game.enemies:
				if p.distance_to(game.flat(z))<radius:
					z.frozen=2.
					z.shield=0.
					if z.guard:z.guard.visible=false
		14:
			game.ammo[game.gun]=game.CAPACITY[game.gun]
			s.burst=4.
			var window=4+game.op.s.tier if game.op.s.endless else game.room
			if window!=s.supplied:
				s.supplied=window
				game.scrap+=5
				game.tools+=1
				if ult:smart_loot(game)
		15:
			var window=4+game.op.s.tier if game.op.s.endless else game.room
			s.bank=mini(5,maxi(s.bank,game.op.s.risk))
			if window!=s.supplied:
				s.supplied=window
				if ult or game.op.loot_rng.randf()<.6:game.scrap+=12
				else:
					game.scrap=maxi(0,game.scrap-6)
					s.bank=mini(5,s.bank+1)
	game.sound.play("shock")
	game.notify_player(C.CLASSES[job].ultimate if ult else C.CLASSES[job].active)
