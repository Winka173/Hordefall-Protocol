extends RefCounted
# What makes each of the 80 radio calls its own encounter. events.gd owns the
# queue, the clock and the outcome. This file owns the objective, the people and
# machines on site, the hazard and the reward. Everything that matters is kept in
# the job row, so a checkpoint can rebuild the scene in the middle of a call.
const Road=preload("res://old/district.gd")
const Under=preload("res://old/underground.gd")
const Props=preload("res://old/encounter_props.gd")
const Deals=preload("res://old/deals.gd")
const Marks=preload("res://old/ground_marks.gd")
enum {HOLD,KILL,FREE,WALK,WORK,GATHER,BOSS,DEAL,CALL,TAKE,ENDURE,SMASH,CHASE}
# Verb on the HUD, objective, amount, set piece, options.
#  squad: soldiers who fight here   men: soldiers to save   folk: civilians
#  camp: infected already on site   foes: what keeps coming, batch at a time
#  gift: rewards on top of the 9 scrap every success pays
#  ok / bad: the call that can follow a success or a failure
# In a normal run a row may carry "back": the event of an earlier region that
# comes home here, "who": the soldier it was, "look": his clothes.
const PLAN=[
	["HOLD THE LINE",HOLD,16,"post",{"squad":[0,0,2],"foes":[0,3,10,9,4],"lanes":1,"gift":[["armor",1]]}],
	["FREE THE SOLDIERS",FREE,1,"flare",{"men":[0,1],"camp":[0,3,9,0,10],"ok":15}],
	["FIND THE PATROL",FREE,1,"flare",{"men":[0,14],"camp":[0,9,10,13],"hidden":true,"gift":[["scan",25]],"ok":76}],
	["COVER THE LANDING",KILL,6,"post",{"squad":[0,15],"lift":[6,[1,2]],"foes":[0,3,10,4],"batch":4,"crowd":true}],
	["REACH THE LAST SOLDIER",FREE,1,"stand",{"men":[15],"camp":[0,4,10,5,9],"stay":true,"gift":[["item",0]]}],
	["PROTECT THE MEDICS",HOLD,16,"medtent",{"squad":[9,0],"men":[1,3],"foes":[0,9,3,10],"lanes":2,"gift":[["heal",45],["item",3]]}],
	["PROTECT THE ENGINEER",HOLD,15,"generator",{"squad":[10,0],"foes":[4,0,10,13],"lanes":2,"gift":[["tools",1]],"ok":55}],
	["COVER THE SNIPER",KILL,3,"tower",{"squad":[4],"foes":[20,22,27],"batch":2,"pace":3.,"gift":[["item",2]]}],
	["ESCORT THE CONVOY",WALK,1,"",{"fleet":3,"foes":[0,10,9,24],"lanes":2,"gift":[["tools",2],["item",-1]],"bad":46}],
	["RETAKE THE OUTPOST",KILL,7,"ruin",{"camp":[0,5,5,6,0,9,20],"foes":[5,6,0],"batch":3,"gift":[["item",0],["ammo",1]],"ok":3}],
	["GUARD THE BARRICADES",HOLD,18,"planks",{"squad":[10,8],"foes":[0,4,23,10],"lanes":2,"gift":[["armor",1]]}],
	["GUARD THE TURRET",HOLD,16,"ammo",{"squad":[13],"foes":[10,9,0,11],"lanes":2,"gift":[["ammo",1],["item",1]]}],
	["REPAIR THE DRONE",WORK,3,"drone",{"foes":[10,13,9],"batch":3,"gift":[["scan",20]],"ok":24}],
	["FIGHT WITH SPECIAL FORCES",KILL,8,"beacon",{"lift":[6,[16,16]],"foes":[0,10,20,3,25],"batch":5,"crowd":true,"gift":[["item",2]]}],
	["FIGHT WITH THE ARMOR",KILL,9,"beacon",{"lift":[2,[]],"foes":[0,3,20,4,22],"batch":5,"crowd":true,"gift":[["armor",1]]}],
	["COVER THE RETREAT",WALK,1,"",{"men":[0,0,2],"foes":[10,9,11,0],"lanes":1,"march":1.5,"gift":[["item",4]],"ok":0}],

	["OPEN THE SUPPLY CRATE",TAKE,1,"crate",{"plane":true,"gift":[["tools",2],["item",-1],["ammo",1]]}],
	["MARK FOR THE GUNSHIP",CALL,1.2,"beacon",{"air":"gunship"}],
	["MARK THE AIRSTRIKE",CALL,1.2,"beacon",{"air":"strike"}],
	["HOLD THE EVAC HELICOPTER",HOLD,12,"lz",{"folk":["civ0","civ2","civ1"],"foes":[0,9,10,3],"lanes":2,"gift":[["item",3],["scrap",6]]}],
	["LAUNCH THE RECON DRONE",CALL,1.2,"beacon",{"air":"recon","ok":29}],
	["SEARCH THE WRECK",GATHER,3,"plane",{"part":"box","dwell":.5,"camp":[42,0,3],"gift":[["part",-1],["tools",2],["ammo",1]]}],
	["CLEAR THE LANDING ZONE",KILL,8,"lz",{"camp":[0,3,0,4],"foes":[0,10,9,4],"batch":4,"gift":[["heal",30],["item",-1]]}],
	["OPEN THE AIRDROP",TAKE,1,"crate",{"plane":true,"camp":[10,9,10,0],"gift":[["heal",40],["ammo",1],["tools",2]]}],
	["CALL THE DRONE STRIKE",CALL,1.2,"beacon",{"air":"uav"}],
	["CALL THE AIR WING",CALL,2.,"beacon",{"air":"wing","gift":[["scan",15]]}],

	["KILL THE ALPHA",BOSS,1,"",{"gift":[["item",-1]]}],
	["STOP THE APEX",BOSS,1,"post",{"squad":[0,2,6],"gift":[["item",-1],["part",-1],["scrap",14]]}],
	["KILL THE ELITE PACK",KILL,4,"",{"foes":[10,20,30,13],"batch":4,"paid":true,"gift":[["item",-1]]}],
	["BREAK THE MIGRATION",CHASE,6,"",{"herd":[0,3,1,9,0,4,2,3,0,10],"gift":[["scrap",10]]}],
	["DESTROY THE NEST",SMASH,1,"",{"gift":[["part",13]],"ok":58}],
	["KILL THE ESCAPED MUTANT",CHASE,1,"cell",{"prey":[60,63,69,71,76],"gift":[["part",-1]]}],
	["KILL THE INVADER",BOSS,1,"",{"foes":[10,0,20],"batch":3,"gift":[["item",-1]]}],
	["KILL BOTH ALPHAS",BOSS,2,"",{"gift":[["item",-1],["item",-1]]}],
	["KILL THE PREDATOR",CHASE,1,"",{"prey":[17,19],"gift":[["part",7],["item",6]]}],
	["BREAK THE ARMORED SWARM",KILL,6,"",{"foes":[25,21,22,5],"batch":4,"paid":true,"gift":[["armor",2]]}],
	["SILENCE THE SCREAMER",KILL,1,"",{"foes":[50],"batch":1,"paid":true,"gift":[["item",7]]}],
	["CLEAR THE OUTBREAK",KILL,8,"sacs",{"camp":[41,43,45],"foes":[40,41,43,45,49],"batch":4,"paid":true,"gift":[["part",3]],"ok":71}],
	["KILL THE PARASITE HOSTS",KILL,3,"",{"camp":[48,48],"foes":[48],"batch":3,"paid":true,"gift":[["part",13]]}],
	["DEFEND THE BUILDING",HOLD,18,"door",{"folk":["civ1","civ3"],"foes":[0,4,28,10,20],"lanes":2,"gift":[["item",4],["scrap",6]]}],
	["SURVIVE ON EVERY ROAD",KILL,16,"",{"foes":[0,10,3,9,4,20],"batch":8,"pace":.45,"lanes":4,"paid":true,"gift":[["item",-1],["item",-1]]}],
	["KILL THE BOSSES",BOSS,2,"",{"gift":[["item",-1],["item",-1],["part",-1]]}],

	["FIND THE BURIED CACHE",TAKE,1,"buried",{"hidden":true,"gift":[["item",-1],["item",-1],["scrap",5]]}],
	["OPEN THE ARMORY",DEAL,1,"rack",{"deal":"armory","camp":[5,6,5],"ok":0}],
	["OPEN THE TEST CRATE",DEAL,1,"testcrate",{"deal":"trial","plane":true}],
	["MEET THE TRADER",DEAL,1,"stall",{"deal":"trader"}],
	["COLLECT THE SUPPLIES",GATHER,4,"dray",{"part":"box","camp":[9,0,3],"gift":[["tools",2],["scrap",6]]}],
	["USE THE WORKSHOP",DEAL,1,"bench",{"deal":"workshop"}],
	["USE THE EVOLUTION STATION",DEAL,1,"tank",{"deal":"evolve"}],
	["CHOOSE A MUTATION",DEAL,1,"pods",{"deal":"pods"}],
	["DOWNLOAD THE RESEARCH",WORK,6,"desk",{"foes":[0,9,4],"batch":3,"gift":[["skill",1],["sample",1]]}],
	["COLLECT THE FILES",GATHER,3,"",{"part":"cabinet","dwell":1.2,"gift":[["scan",40],["call",7],["scrap",14]]}],
	["INSPECT THE CACHE",DEAL,1,"chest",{"deal":"cursed"}],
	["TAKE THE PROTOTYPE",TAKE,1,"case",{"camp":[20,5,25],"hard":true,"gift":[["gun",0]],"ok":68}],

	["REPLACE THE FUSES",WORK,5,"fusebox",{"dark":true,"foes":[0,9,17],"batch":3}],
	["RESET THE BREAKERS",GATHER,3,"",{"part":"breaker","dwell":1.4,"dark":true,"gift":[["scan",20]],"ok":47}],
	["CLOSE THE FUEL VALVE",WORK,4,"fuel",{"gift":[["tools",2]]}],
	["NEUTRALIZE THE SPILL",WORK,4,"chem",{"gift":[["part",3]]}],
	["KILL THE TEST SUBJECTS",KILL,4,"cells",{"foes":[60,62,68,69,72],"batch":2,"pace":4.,"paid":true,"gift":[["part",-1]],"ok":49}],
	["STAY CLEAR OF THE COLLAPSE",ENDURE,16,"",{"foes":[4,0,3],"batch":4,"gift":[["scrap",10],["tools",1]]}],
	["CUT THE CURRENT",WORK,5,"junction",{"dark":true,"gift":[["item",5]]}],
	["SHUT THE MACHINE DOWN",WORK,5,"press",{"gift":[["scrap",10]]}],
	["CLOSE THE FLOODGATE",WORK,5,"gate",{"foes":[2,0,47],"batch":3,"gift":[["item",6]]}],
	["OPEN THE HYDRANTS",GATHER,2,"",{"part":"hydrant","dwell":1.,"gift":[["item",4]]}],
	["SHUT DOWN BOTH CONSOLES",GATHER,2,"",{"part":"console","dwell":2.4,"time":42.,"gift":[["scrap",14],["tools",1]]}],
	["LOWER THE CONTROL RODS",WORK,6,"reactor",{"dark":true,"gift":[["item",5],["scrap",14]]}],

	["FREE THE TRAPPED SURVIVORS",FREE,1,"boards",{"folk":["civ0","civ1","civ3"],"camp":[0,3,8],"ok":67}],
	["ESCORT THE SURVIVORS",WALK,1,"",{"folk":["civ2","civ0","civ1","civ3"],"foes":[0,9,10],"lanes":1,"march":2.3,"gift":[["item",3],["scrap",6]],"ok":71}],
	["BANDAGE THE SURVIVOR",WORK,4,"stretcher",{"folk":["civ2"],"foes":[0,3],"batch":2,"gift":[["heal",25],["item",3]]}],
	["DEFEND THE SHELTER",HOLD,18,"shelter",{"folk":["civ0","civ1","civ2"],"foes":[0,3,9,10],"lanes":2,"gift":[["heal",30],["scrap",8]]}],
	["MEET THE MERCHANT",DEAL,1,"cart",{"deal":"merchant"}],
	["FREE THE SCIENTIST",FREE,1,"samples",{"folk":["doctor"],"camp":[40,41,0,9],"gift":[["sample",2],["scrap",20]],"ok":50}],
	["FREE THE MECHANIC",FREE,1,"parts",{"folk":["mechanic"],"camp":[4,4,0,10],"gift":[["gear",-1],["scrap",8]],"ok":47}],
	["FREE THE RADIO OPERATOR",FREE,1,"mast",{"men":[11],"camp":[0,5,9,10],"ok":13}],

	["FIGHT WITH THE TASK FORCE",KILL,14,"post",{"squad":[16,2,6],"lift":[2,[]],"storm":true,"foes":[0,10,20,3,4,30],"batch":7,"pace":.55,"crowd":true,"lanes":2,"gift":[["item",-1],["item",-1],["call",11]]}],
	["BREAK THE ICE",BOSS,1,"cryo",{"gift":[["part",-1],["item",-1],["sample",1]]}],
	["RELIEVE THE BATTALION",KILL,12,"post",{"men":[0,0,2,0,1],"squad":[15,2],"foes":[0,3,10,4,20],"batch":6,"pace":.6,"crowd":true,"lanes":2,"gift":[["armor",2],["item",0]]}],
	["OPEN THE VAULT",GATHER,3,"vault",{"part":"lock","dwell":1.4,"camp":[25,20,46],"hard":true,"gift":[["gun",0],["gear",-1]]}],
	["DESTROY THE SOURCES",SMASH,3,"",{"gift":[["part",16],["part",3],["item",-1]]}],
	["WIN THE LAST OFFENSIVE",KILL,16,"post",{"squad":[0,2,16,9],"lift":[2,[]],"storm":true,"foes":[0,10,3,20,9,4],"batch":8,"pace":.5,"crowd":true,"lanes":3,"gift":[["item",-1],["item",-1],["part",-1],["call",2]]}]]
# Heavy fights and full-size support never share the field with another call.
const HEAVY=[26,27,28,32,33,34,40,41,74,75,76,78,79]
const AIR=[3,13,14,17,18,19,20,22,24,25,74,79]
const DARK=[54,55,60,65]
const RARE=[25,41,53,74,75,76,77,78,79]
# Set pieces the player walks around in rather than up to.
const OPEN=["post","ruin","flare","stand","lz","shelter","planks","ammo","sacs","boards","stretcher","samples","parts","buried","door","medtent","plane","dray"]
const LURE=[HOLD,FREE,WALK,WORK]
# Runs with a bag draw from this list only: first and last region, home ground
# (Tactics.HABITAT, empty for anywhere) and the elements it goes well with.
# Left out: the eight traders, and thirteen that repeat another one or what a
# region does anyway (extra Alphas, one more horde). See docs/Events.md.
const POOL={
	0:[0,3,[3],[]],5:[0,3,[0,2,3],[1]],9:[1,3,[3,5],[0]],11:[1,3,[1,3,7],[1]],15:[1,3,[0,3,5,7],[]],22:[1,3,[3,5,7,8],[]],
	23:[2,3,[],[]],24:[2,3,[1,3,6],[1]],25:[2,3,[3],[]],28:[2,3,[],[]],37:[0,3,[2,4,6],[0,3]],46:[0,3,[0,7,8,9],[]],50:[1,3,[1,2,6],[1]],
	53:[2,3,[3,6],[]],55:[0,3,[0,1,9],[1]],58:[1,3,[1,2,6],[2]],68:[0,3,[0,2,5,7,8,9],[]],71:[0,3,[2,6],[]],72:[0,3,[0,1,7],[]],73:[2,3,[1,3,5],[]],
	74:[3,3,[3],[]],75:[2,3,[1,2,3,6],[2]],76:[2,3,[3,5],[]],79:[3,3,[3],[]],
	1:[0,3,[],[]],2:[1,3,[3,5,7,9],[]],4:[1,3,[0,3],[]],66:[0,3,[0,8,9],[]],
	6:[0,3,[0,1,6],[1]],10:[0,2,[0,5,9],[]],19:[1,3,[0,2,4,8],[]],39:[1,3,[0,9],[]],
	8:[1,3,[0,1,3,7],[]],67:[1,3,[0,4,9],[]],
	12:[0,3,[1,3,6],[1]],54:[0,3,[0,1,2,6],[1]],56:[0,3,[0,1,7],[0,2]],57:[1,3,[1,2,6],[2,3]],60:[1,3,[1,3,6],[1]],
	61:[0,3,[1],[2]],62:[1,3,[4,8],[1,2]],65:[2,3,[1,6],[2]],
	21:[0,3,[5,7,8,9],[0]],63:[0,3,[0,1,5],[0,2]],64:[2,3,[1,6],[]],77:[2,3,[3,6],[]],
	16:[0,1,[],[]],42:[0,3,[0,5,7,9],[]],17:[2,3,[],[]],18:[2,3,[0,1,3],[]],
	7:[1,3,[3,5,9],[]],14:[2,3,[0,3,7],[]],35:[2,3,[3],[3]],36:[1,3,[],[]],
	29:[0,3,[4,5,7,9],[]],31:[1,3,[2,6],[]],30:[1,3,[1,2,4,6],[0]],78:[3,3,[2,4,6],[0]],59:[1,3,[0,1,9],[]]}
# Soldiers on site. They stay away under "no reinforcement".
const TROOPS=[0,5,11,15,74,76]
# What one region starts and a later one brings back: the freed man on watch,
# the mended drone, the nest nobody burned, the expert and what he has built.
const RETURNS={1:0,2:0,68:0,12:24,72:11,71:50}
const REGROWN={30:78}
const HOME={0:"THE MAN YOU SAVED STANDS WATCH",24:"THE DRONE YOU MENDED IS BACK",78:"THE NEST YOU LEFT HAS SPREAD",11:"THE MECHANIC BUILT YOU A GUN",50:"THE SCIENTIST KNOWS YOUR GUN"}
# The part an event was about, by index of bag.gd ITEMS. An empty list hands out
# what the gun still lacks. Events that are not here pay as before.
const GIVES={0:[],6:[5],7:[14],9:[14,16],11:[15],12:[5],14:[16],16:[13,15],21:[4,16],23:[13,15],24:[5],28:[0,1,2,3],29:[8],30:[9,12],31:[8,12],35:[14],36:[10],37:[3],42:[],46:[13,15],
	50:[],53:[15,16],54:[5],55:[5],56:[4],57:[7],58:[2,3],60:[5],61:[6],62:[6],63:[4],64:[5],65:[5,6],75:[2],77:[14,16],78:[9,3]}
# The gun lends a hand: standing at the work with this element doubles its pace.
const HELP={5:[1],11:[1],50:[1],55:[1],64:[1],6:[1],12:[1],54:[1],60:[1],56:[2],57:[2],61:[2],62:[2],65:[2],63:[2]}
# What shows from afar. Colour and sound tell the kind, no words.
const SIGNS={0:"flare",5:"flare",15:"flare",68:"flare",71:"flare",72:"flare",73:"flare",76:"flare",9:"smoke",11:"smoke",22:"smoke",23:"smoke",24:"smoke",25:"smoke",74:"smoke",79:"smoke",
	50:"spark",53:"spark",55:"spark",37:"toxic",58:"toxic",28:"beast",46:"beast",75:"frost",
	1:"flare",2:"flare",4:"flare",66:"flare",67:"flare",19:"flare",39:"flare",8:"smoke",14:"smoke",17:"smoke",18:"smoke",7:"smoke",10:"smoke",
	6:"spark",12:"spark",54:"spark",60:"spark",64:"spark",56:"burn",61:"steam",63:"burn",21:"burn",62:"steam",65:"steam",57:"toxic",
	29:"beast",30:"beast",31:"beast",35:"beast",36:"beast",78:"beast"}
const WAKE=21.

static func opt(j,key,other=null):return PLAN[j.id][4].get(key,other)
static func back(j):return j.get("back",-1)>=0
static func title(j):return "KILL THE EXPERIMENT" if j.id==75 and j.get("thaw",1.)>=1. else PLAN[j.id][0]

static func compatible(a,b):
	if a.id==b.id or a.id in HEAVY or b.id in HEAVY:return false
	if a.id in AIR and b.id in AIR or a.id in DARK and b.id in DARK:return false
	return a.pos.distance_to(b.pos)>7.

# --- laying out a call ------------------------------------------------------

static func clear_spot(g,p,room,away=[],reach=48):
	g.recent_flow(g.flat(g.player))
	for pass_id in 2:
		for i in reach:
			var q=g.resolve(p+Vector2.from_angle(i*2.4)*(.15*i),room if pass_id==0 else .56)
			if not g.flow.has(g.nav_cell(q)) or q.length()<3.:continue
			if g.arena.barrels.any(func(b):return b[0].distance_to(q)<1.45):continue
			if pass_id==0 and (away.any(func(v):return v.distance_to(q)<3.4) or g.story.spots.any(func(v):return v.pos.distance_to(q)<1.9) or g.arena.setpiece.taken(q)):continue
			if pass_id==0 and not g.resolve(q,room).is_equal_approx(q):continue
			return q
	return null

static func houses(g):
	return g.story.district.buildings.filter(func(b):return b[4].intact and b[0].length()>8.)

static func front_of(b,out):
	return b[0]+Vector2(0,2.67*b[4].footprint.y+out).rotated(-b[3])

# Fill in everything a job row lacks. Rows from older checkpoints pass through
# here as well and keep their place, their clock and the kills already made.
static func fit(g,j,old=false):
	var row=PLAN[j.id]
	if old and not j.has("sent"):j["sent"]=mine(g,j).size()
	var base={"goal":row[1],"age":0.,"t":0.,"u":0,"sent":0,"spots":[],"got":[],"folk":[],"camp":row[4].get("camp",[]).duplicate(),"path":[],"run":0.,"depth":0,"fly":0.,"seen":not row[4].get("hidden",false),"lanes":[],"house":-1,"reinforce":0.}
	j.merge(base)
	if not old or row[1] not in [HOLD,BOSS]:
		j.need=float(row[2])
		if old:j.work=0.
	if row[4].has("fleet"):
		for i in row[4].fleet:j.folk.append([Vector2.ZERO,100.,0,i])
	for role in row[4].get("men",[]):j.folk.append([Vector2.ZERO,100.,0,role])
	for look in row[4].get("folk",[]):j.folk.append([Vector2.ZERO,100.,0,look])
	if back(j) and j.id in [11,50]:j.folk.append([Vector2.ZERO,100.,0,"mechanic" if j.id==11 else "doctor"])
	# The wounded of the tent lie down until the medic has seen to them.
	if j.id==5:for f in j.folk:f[2]=2
	if j.id==75 and not old:j["thaw"]=0.
	settle(g,j)
	return j

static func settle(g,j):
	var row=PLAN[j.id]
	match j.id:
		39,59:
			# A real building of this region is the thing under siege or coming down.
			var best=INF
			for b in houses(g):
				var gap=front_of(b,0.).distance_to(j.pos)+(20. if j.id==59 and g.story.spots.any(func(s):return not s.get("done",false) and s.pos.distance_to(b[0])<4.) else 0.)
				if gap>=best:continue
				var at=clear_spot(g,front_of(b,1.7 if j.id==39 else 4.4),.5)
				if at==null or at.distance_to(b[0])>9.:continue
				best=gap
				j.house=g.story.district.buildings.find(b)
				j.pos=at
	if row[1]==WALK:
		if row[4].has("fleet"):
			var axis=Road.FORWARD.normalized()
			var x=clampf(j.pos.dot(axis),-g.arena.half_length+18. if g.arena.region>=0 else -4.,g.arena.half_length-18. if g.arena.region>=0 else 4.)
			var way=1. if x<0. else -1.
			var best=INF
			var road=g.arena.area.street(j.pos) if g.arena.area else null
			if road:
				x=clampf(road.find(j.pos),14.,maxf(14.,road.hi-14.))
				way=1. if j.pos.x<0. else -1.
			var at=func(u,lane):return road.at(clampf(u,0.,road.hi),lane) if road else Road.street(u,lane)
			for lane in [1.9,-1.9,0.,2.6,-2.6]:
				var bad=0
				for i in 13:
					var q=at.call(x+way*(i*2.-12.),lane)
					if g.resolve(q,1.05).distance_squared_to(q)>.02:bad+=1
				if bad<best:
					best=bad
					j.path=[Road.street(x-way*12.,lane),Road.street(x+way*12.,lane)] if road==null else range(5).map(func(k):return at.call(x+way*(k*6.-12.),lane))
		else:j.path=trail(g,j.pos,Vector2.ZERO,19. if j.id==15 else 24.)
		j.pos=along(j.path,0.)
	if j.id==46:
		# Grain ran out all along the way. The last box lies by the cart.
		for way in [Vector2.ZERO,j.pos+j.pos.rotated(1.6).normalized()*20.,j.pos-j.pos.rotated(1.6).normalized()*20.]:
			var line=trail(g,j.pos,g.resolve(way,.5),21.)
			if span(line)<13.:continue
			j.path=line
			for i in 4:
				var q=g.resolve(along(line,.2+i*(span(line)-.4)/3.),.8)
				if j.spots.all(func(v):return v.distance_to(q)>2.7):j.spots.append(q)
			break
	if row[1]==GATHER or j.id==78:
		var n=row[2]
		var start=int(j.id*3+g.run_seed)
		for i in 40:
			if j.spots.size()>=n:break
			var q=clear_spot(g,j.pos+Vector2.from_angle((start+i)*2.4)*(3.7+.5*(i%7)),1.2,[],9)
			if q!=null and q.distance_to(j.pos)>2.3 and j.spots.all(func(v):return v.distance_to(q)>2.7):j.spots.append(q)
		while j.spots.size()<n:j.spots.append(j.pos+Vector2.from_angle(j.spots.size()*2.1)*.8)
		for i in n:j.got.append(false)
		if j.id!=21 and j.id!=77:j.pos=j.spots[0]
	if j.id==60:
		for i in 3:j.spots.append(g.resolve(j.pos+Vector2.from_angle(i*TAU/3.+.5)*3.3,.3))
	if j.id==57:j.spots.append(g.resolve(j.pos+(-j.pos).normalized()*3.3,.2))
	for i in j.folk.size():
		if j.folk[i][0]==Vector2.ZERO:j.folk[i][0]=stand(g,j,i)

static func stand(g,j,i):
	var n=j.folk.size()
	if PLAN[j.id][1]==WALK:return along(j.path,-i*(4.9 if opt(j,"fleet") else 1.15))
	if j.id==39 and j.house>=0:return front_of(g.story.district.buildings[j.house],-1.4)+Vector2(i*.9-.4,0)
	if j.id==19:return g.resolve(j.pos+Vector2.from_angle(1.2+i*.5)*5.4,.32)
	if j.id==68:return j.pos+Vector2(0,-1.2)
	if j.id==5:return g.resolve(j.pos+Vector2(-2.1+4.2*i,.9),.3)
	if j.id==76:return g.resolve(j.pos+Vector2.from_angle(i*TAU/n+.4)*2.5,.3)
	if j.id==69:return g.resolve(j.pos+Vector2(-1.+i,-.95),.2)
	return g.resolve(j.pos+Vector2.from_angle(PI*1.2+i*.85)*(.95 if n>1 else .85),.3)

static func trail(g,from,to,limit):
	var out=[from]
	if g.arena.area:
		# The flow only reaches so far. Aim for a point on the road there.
		for q in g.arena.area.way(from,to):
			if q.distance_to(from)>limit+4.:
				to=g.resolve(q,.5)
				break
	var flow=g.lead(from,to)
	var cell=g.nav_cell(from)
	var length=0.
	for i in 300:
		if not flow.has(cell) or flow[cell]==cell or length>limit:break
		cell=flow[cell]
		var q=g.nav_point(cell)
		length+=out[-1].distance_to(q)
		out.append(q)
	if out.size()<2:out.append(from.move_toward(to,2.))
	# The enemies' own flow field is rebuilt for the player on the next step.
	return out

static func span(path):
	var n=0.
	for i in path.size()-1:n+=path[i].distance_to(path[i+1])
	return n

static func along(path,run):
	if run<=0.:return path[0]+path[1].direction_to(path[0])*-run
	for i in path.size()-1:
		var step=path[i].distance_to(path[i+1])
		if run<=step:return path[i].move_toward(path[i+1],run)
		run-=step
	return path[-1]

# --- seen from afar, started by walking in ------------------------------------

static func mark_far(g,e,j):
	var kind=SIGNS.get(j.id,"smoke")
	if j.id==24 and back(j):e.scene.flyer=Props.node(g.level,"flyer")
	if kind=="beast" or g.reduced:return
	e.scene.sign=g.fx_field.marker(g,j.pos,{"frost":"8fd0ff","flare":"ff3a22","spark":"8fc4ff","burn":"ff8a34","toxic":"b8e020","steam":"cfe6ea"}.get(kind,"8fe39a"),2.4)

static func beckon(g,e,j,dt):
	var gap=g.flat(g.player).distance_to(j.pos)
	if gap>46.:return
	var kind=SIGNS.get(j.id,"smoke")
	var was=j.get("beat",0.)
	var t=was+dt
	j["beat"]=t
	var due=func(period):return floori(t/period)>floori(was/period)
	var lamp=e.scene.get("sign")
	var off=j.pos-g.flat(g.player)
	var way=Vector3(-.55,1.7,.15)
	circle(g,e,j)
	match kind:
		"frost":
			# Cold air runs off the block along the ground.
			if due.call(.2):
				var out=Vector2.from_angle(t*2.4)
				g.air.puff(g.surface(j.pos+out*.8,.25),g.world(out*.9,.12),g.air.STEAM,.5,1.8,3.8,Color("cfeaf4"),.42)
			if is_instance_valid(lamp):lamp.light_energy=1.1+.3*sin(t*1.3)
			if due.call(6.5):g.sound.warning("crack_ice",off,-14.-.3*gap,.6)
		"flare":
			# One ball climbs, hangs and drops. Its light runs over the roofs.
			var u=fmod(t,6.)
			var high=.6+7.5*smoothstep(0.,1.4,u)-2.2*smoothstep(1.6,4.6,u)
			if u<4.6:
				if due.call(.07):g.particle(g.surface(j.pos+Vector2(.35*u,0),high),Vector3(0,.5,0),.2,"ff5a35",.5,false)
				if due.call(.2):g.air.puff(g.surface(j.pos+Vector2(.35*u,0),high),way*.4,g.air.SMOKE,.3,1.,2.4,Color("c98a80"),.4)
			if is_instance_valid(lamp):
				lamp.position=g.surface(j.pos+Vector2(.35*u,0),minf(high,4.4))
				lamp.omni_range=11.
				lamp.light_energy=2.6*float(u<4.6)*(1.-.25*sin(t*31.))
			if due.call(6.):g.sound.warning("el_shot_fire",off,-13.-.3*gap,.7)
		"smoke":
			if due.call(.22):g.air.puff(g.surface(j.pos,.3),way*1.25,g.air.SMOKE,.55,1.5,5.,Color("7fcf6e"),.62)
			if due.call(7.):g.sound.warning("radio",off,-15.-.25*gap)
		"spark":
			var on=fmod(t,1.9)<.24 or fmod(t,3.1)<.16
			if is_instance_valid(lamp):lamp.light_energy=3.4 if on and fmod(t,.08)<.05 else .15
			if on and due.call(.06):g.particle(g.surface(j.pos+Vector2(0,-1.2),1.6),Vector3(sin(t*41.)*2.6,3.4,cos(t*29.)*2.),.07,"bfe0ff",.8,true)
			if due.call(1.9):g.sound.warning("el_hit_shock",off,-14.-.35*gap,.85)
		"burn":
			if due.call(.24):g.air.puff(g.surface(j.pos,.7),way*1.35,g.air.SMOKE,.7,2.,5.,Color("2c2826"),.75)
			if due.call(.3):g.particle(g.surface(j.pos,.5),Vector3(sin(t*7.)*.6,2.6,.2),.07,"ff9b36",1.1,false)
			if is_instance_valid(lamp):lamp.light_energy=1.3+.5*sin(t*13.)
			if due.call(5.):g.sound.warning("sizzle",off,-16.-.3*gap)
		"steam":
			if due.call(.2):g.air.puff(g.surface(j.pos,.8),way*1.6,g.air.STEAM,.5,1.7,3.6,Color("dbe6e8"),.55)
			if due.call(4.):g.sound.warning("jet",off,-17.-.3*gap,1.2)
		"toxic":
			if due.call(.26):g.air.puff(g.surface(j.pos,.3),way*.8,g.air.SMOKE,.6,1.8,4.6,Color("a5c431"),.5)
			if due.call(5.):g.sound.warning("gurgle",off,-15.-.3*gap)
		"beast":
			if due.call(8.):g.sound.warning("howl",off,-13.-.25*gap,.75)
			if due.call(5.):
				for i in 3:g.air.puff(g.surface(j.pos,.3),g.world(Vector2.from_angle(t+i*2.)*3.4,2.4),g.air.CROW,.62,1.05,3.4,Color(.05,.055,.075),1.,.05,.8)

# The mended drone turns above the man who sent for it.
static func circle(g,e,j):
	var n=e.scene.get("flyer")
	if not is_instance_valid(n):return
	var t=g.run_time
	n.position=g.surface(j.pos+Vector2.from_angle(t*1.15)*2.2,2.7+.2*sin(t*2.3))
	n.rotation=Vector3(0,-t*1.15,.16)

# What reaches a place right now: -1 any shot, 0 fire, 1 shock, 2 frost, 3 acid.
# A shot counts when the gun points there and nothing stands between.
static func felt(g,at,r,fresh):
	var out=[]
	var off=at-g.flat(g.player)
	var far=off.length()
	if far>22.:return out
	if fresh and g.aim.dot(off)>0. and absf(g.aim.cross(off))<r and (far<6.4 or g.gun not in g.mix.CONE) and g.shot_limit(g.flat(g.player),g.aim,far)>=far-r-.2:
		out.append(-1)
		for el in g.mix.elements(g.gun):out.append(el[0])
	for l in g.mix.pools:
		if l.e not in out and Geometry2D.get_closest_point_to_segment(at,l.a,l.b).distance_to(at)<l.r+r*.6:out.append(l.e)
	if not 0 in out:
		for f in g.fx_field.fires:
			if f[0].distance_to(at)<r+.5:
				out.append(0)
				break
	return out

# Standing at the place is enough in a run with a bag. No button.
static func arrived(g,j,dt):
	if g.convoy.driving or not j.seen or g.flat(g.player).distance_to(j.pos)>2.2 or not ready(g,j):
		j.erase("dwell")
		return false
	if j.goal in [FREE,TAKE]:
		j["dwell"]=j.get("dwell",0.)+dt
		return j.dwell>.7
	return j.goal in [HOLD,WORK,CALL] and j.status=="active"

static func helped(g,e,j,at,dt):
	if not g.bag.on or not HELP.has(j.id):return 1.
	var mine=g.mix.elements(g.gun).map(func(row):return row[0])
	for el in HELP[j.id]:
		if not el in mine:continue
		if fmod(j.age,.42)<dt:
			var from=g.player.position+Vector3.UP*1.2+g.world(g.aim*.7)
			var to=g.surface(at,1.1)
			if el==1:
				var mid=(from+to)*.5+Vector3(sin(j.age*31.)*.4,.4,cos(j.age*27.)*.4)
				g.beam(from,mid,.035,"c5edff",.12)
				g.beam(mid,to,.035,"c5edff",.12)
			else:
				for i in 3:g.air.puff(from,(to-from)*1.5+Vector3(0,.4,0),g.air.STEAM,.16,.6,.6,Color("c9f2ff"),.6)
		if fmod(j.age,1.3)<dt:g.sound.warning("el_hit_shock" if el==1 else "el_hit_ice",at-g.flat(g.player),-16.)
		return 2.
	return 1.

# The reward lies on the spot and flies to whoever is near.
static func pay(g,j):
	var b=g.bag
	var heat=g.expedition.heat
	var ring=func(i):return g.resolve(j.pos+Vector2.from_angle(i*1.7+j.id)*1.3,.3)
	var part=token(g,j)
	if part>=0:b.spill(g,ring.call(6),"item",part,2 if j.id==75 else 1)
	for i in (3 if part<0 else 1):b.spill(g,ring.call(i),"scrap",0,3+g.room+heat)
	if j.goal in [GATHER,TAKE,SMASH,CHASE] and b.s.house and b.s.house[0][0]=="gear":b.find(g)
	elif j.goal in [FREE,WALK]:b.spill(g,ring.call(3),"med")
	else:b.spill(g,ring.call(3),"plate")
	if j.id in [77,78,65,8]:
		b.spill(g,ring.call(4),"plate")
		b.spill(g,ring.call(5),"med")
	for i in (4 if g.reduced else 9):g.particle(g.surface(j.pos,.6),g.world(Vector2.from_angle(i*.7)*1.8,3.2),.08,"ffd98a",.8,true)
	g.sound.play("loot")

# The part itself, or -1. A region hands out no more parts than bag.gd BUDGET
# allows, with everything it still owes counted, and its event pays one of them.
static func token(g,j):
	var b=g.bag.s
	var o=g.op
	if o.s.endless or not GIVES.has(j.id) or b.get("event_part",-1)==g.room:return -1
	var owed=b.given+b.plan.size()-int(o.build.job==14)+int(g.room==0 and o.s.has("first"))
	for z in g.enemies:owed+=int(z.has_meta("carry") and z.health>0)
	if owed>=g.bag.BUDGET[clampi(g.room,0,3)]:return -1
	b["event_part"]=g.room
	var native=g.bag.NATIVE.get(o.s.map,0)
	var list=GIVES[j.id]
	if not list:
		list=[native if j.id==50 else 4+native] if not g.bag.has("core") else [13,14,15]
		if j.id==50 and g.bag.has("core"):list=[8,10,12]   # the scientist grows his own
	list=list.filter(func(i):return g.room>0 or g.bag.ITEMS[i][2]<2)
	if not list:return -1
	# An empty slot first, then anything the gun does not wear yet.
	for want in [func(i):return not g.bag.has(g.bag.ITEMS[i][0]),func(i):return not b.fit.values().any(func(r):return r and r[0]==i)]:
		var fit=list.filter(want)
		if fit:
			list=fit
			break
	return list[o.stream(g,977+j.id).randi_range(0,list.size()-1)]

# --- the scene --------------------------------------------------------------

static func seat(j):
	var key=PLAN[j.id][3]
	if j.id==39 or key in OPEN:return j.pos
	return j.pos+Vector2(0,-1.25)

# The counter of a trade and whoever stands behind it.
static func dress(g,kind,p):
	var n=Props.node(g.level,Deals.PROP[kind])
	n.position=g.surface(p+Vector2(0,-1.25))
	var out=[n]
	if kind in ["trader","merchant"]:out.append(Props.person(g,p+Vector2(.5,-1.95),kind))
	return out

static func show(g,e,j):
	var row=PLAN[j.id]
	var scene=e.scene
	if row[1] not in [BOSS,CHASE] or row[3]:
		e.marker=Props.pointer(g.level)
		e.marker.position=g.surface(j.pos,.05)
		if row[1] in [BOSS,CHASE,SMASH] or not j.seen:e.marker.visible=false
	if row[1]==DEAL:
		scene.desk=dress(g,opt(j,"deal"),j.pos)
		e.prop=scene.desk.pop_front()
	elif row[3]:
		e.prop=Props.node(g.level,row[3])
		e.prop.position=g.surface(seat(j))
		e.prop.rotation.y=.22*sin(j.id*1.7)
		if j.id==39 and j.house>=0:e.prop.rotation.y=g.story.district.buildings[j.house][3]
		if j.id==46:e.prop.position=g.surface(g.resolve(j.spots[-1]+Vector2(.6,-1.7),.6))
		if j.id==75:e.prop.visible=j.sent==0
		if j.id==37:e.prop.visible=j.get("sac",1.)>0.
	if opt(j,"plane") and j.age<3.2 and not Under.at(g.arena):
		scene.plane=Props.plane(g)
		scene.chute=Props.node(e.prop,"chute")
		scene.chute.position.y=.5
	if opt(j,"part"):
		scene.parts=[]
		for i in j.spots.size():
			var n=Props.node(g.level,opt(j,"part"))
			n.position=g.surface(j.spots[i]+Vector2(0,0. if opt(j,"part") in ["box","hydrant"] else -.6))
			n.rotation.y=.5*sin(i*2.+j.id)
			n.visible=not (j.got[i] and opt(j,"part")=="box")
			scene.parts.append(n)
	if j.folk:
		scene.folk=[]
		for i in j.folk.size():
			var f=j.folk[i]
			var n
			if opt(j,"fleet"):n=Props.vehicle(g,i)
			elif f[3] is int:
				n=g.make_actor(0,f[0])
				n.scale=Vector3.ONE*.88
				var u={"node":n,"family":2,"soldier":0,"role":"","hp":0,"maxhp":0}
				g.op.team.uniform(u,f[3])
			else:n=Props.person(g,f[0],f[3])
			scene.folk.append(n)
			n.position=g.surface(f[0])
			n.rotation.y=.5*sin(i*2.+j.id)
			if f[1]<=0. or j.id==68 or f[2]==2:Props.lie(n) if not opt(j,"fleet") else null
			if j.id==68:n.weapon.visible=true
			if j.id==68 or f[2]==2:n.position=g.surface(f[0],.32 if j.id==68 else .12)
			if f[2]==1:n.visible=false
	match j.id:
		19,22:
			if not Under.at(g.arena):
				scene.bird=Props.bird(g)
				scene.bird.visible=j.fly>0.
		0:
			if j.has("look"):
				for u in crew(g,j):u.node.Wardrobe.outfit(u.node,j.look)
		24:
			if back(j):scene.flyer=Props.node(g.level,"flyer")
		46:
			for i in int(span(j.path)/.8) if j.path else 0:g.stain(along(j.path,i*.8)+Vector2(sin(i*2.4),cos(i*1.7))*.22,.16+.13*absf(sin(i*3.1)),"bda565",90.)
		55:
			scene.lamps=[]
			for i in j.spots.size():
				if j.got[i]:glow(g,e,j.spots[i])
		78:
			# The one that was left behind towers over its young, after a load as well.
			if back(j):
				for z in mine(g,j):
					if z.vitality>300 and z.scale.x<1.4:z.scale*=1.75
		37:
			scene.gas=g.disc(j.pos,2.7,"a9cf3c",.26,"pool")
		57:
			scene.gas=g.disc(j.spots[0],4.6,"c3d437",.34,"pool")
		60:
			scene.parts=[]
			for q in j.spots:
				var n=Props.node(g.level,"pylon")
				n.position=g.surface(q)
				scene.parts.append(n)
		61:
			scene.jet=Props.fan(g.level,4.6,.3,"ffb26a",.5)
			scene.jet.visible=false
		62:
			scene.water=Props.water(g.level,Vector2(13.,6.4))
			scene.water.rotation.y=-Road.FORWARD.angle()
			scene.pools=[]
			for i in [-1,0,1]:
				var q=g.flat(e.prop)+Road.FORWARD.normalized()*i*3.6+Vector2(0,1.6)
				scene.pools.append(q)
				g.fx_field.wet.append(q)
		65:
			scene.arms=[]
			for i in 2:scene.arms.append(Props.fan(g.level,5.4,.13,"7df7e4",.62))
		59:
			if j.house>=0:scene.gas=g.disc(front_of(g.story.district.buildings[j.house],.8),2.8,"d8a45a",.3,"crack")
	if j.id in [50,54,58,60,65,64]:scene.lamp=g.fx_field.marker(g,g.flat(e.prop) if e.prop else j.pos,"ff6a3c" if j.id in [58,64] else "8fdcff",2.2)

static func glow(g,e,at):
	var n=g.fx_field.marker(g,at,"ffd79a",2.6)
	n.omni_range=8.
	e.scene.lamps.append(n)

# Things that happen once, when the call goes out.
static func begin(g,e,j):
	j.left=opt(j,"time",95. if j.id in HEAVY or j.goal==WALK else 65.)
	if opt(j,"dark"):g.dark_time=maxf(25.,g.dark_time)
	var free=g.op.s.condition!=g.op.Rules.ISOLATED
	if free:
		if j.id==0 and back(j):
			# One man holds the post. He has been through worse.
			post_soldier(g,j,j.get("who",0))
			for u in crew(g,j):
				u.maxhp*=3
				u.hp=u.maxhp
		elif not (j.id==11 and back(j)):
			for role in opt(j,"squad",[]):post_soldier(g,j,role)
	if j.id==11 and free:g.op.team.add(g,0,1,g.resolve(j.pos+Vector2(.2,-.2),.4),80.,"military")
	if j.id==54:
		for a in g.op.front.sites:
			if a.s.on:
				a.s.on=false
				g.op.front.indicate(g,a)
	if j.id==56:g.fx_field.leak(g,j.pos+Vector2(1.4,.7),j.pos.direction_to(Vector2.ZERO))
	if j.id==63:
		for i in 2:g.fx_field.fire(g,g.resolve(j.pos+Vector2.from_angle(i*2.+1.)*2.4,.2),26.)
	if j.id==21:g.fx_field.kindle(g,j.pos+Vector2(-.4,.2),1.2,24.)
	if j.goal in [HOLD,KILL,WALK,ENDURE]:lanes(g,j)

static func post_soldier(g,j,role):
	var team=g.op.team
	if not team.add(g,2,team.BASE[role],j.pos+Vector2.from_angle(role*1.7)*1.1,j.left+6.,"front"):return
	team.uniform(team.units.back(),role)
	team.units.back()["call"]=j.id
	j["crew"]=j.get("crew",0)+1

static func crew(g,j):return g.op.team.units.filter(func(u):return u.owner=="front" and u.get("call",-1)==j.id and u.hp>0)

static func lanes(g,j):
	if j.lanes:return
	var h=g.expedition.horde
	h.align_sector(g)
	for i in 8:
		if j.lanes.size()>=opt(j,"lanes",2):break
		var side=[0,2,1,3,4,6,5,7][(i+j.id+g.room)%8]
		if h.point(g,side)!=null:j.lanes.append(side)

# --- infected ----------------------------------------------------------------

static func mine(g,j):return g.enemies.filter(func(z):return z.get_meta("objective",-1)==j.id and z.health>0)

static func foe(g,j,id,at=null,origin="event"):
	if at==null:
		lanes(g,j)
		var h=g.expedition.horde
		var list=j.lanes if j.lanes else [0,1,2,3]
		for i in list.size():
			at=h.point(g,list[(j.sent+i)%list.size()])
			if at!=null:break
	if at==null or not g.op.threat.spawn(g,at,0,false,id,-1,origin):return null
	var z=g.enemies.back()
	z.set_meta("objective",j.id)
	return z

static func elite(g,z,ids):
	z.health=roundi(z.health*1.5)
	z.vitality=z.health
	z.set_meta("weight",z.get_meta("weight",1)+ids.size())
	g.op.threat.Strains.mark(z,ids)

# Infected already on site rise around it while the player is still on the way.
static func camp(g,j):
	if not j.camp or j.age<.12*(j.sent+1):return
	var player=g.flat(g.player)
	var hard=opt(j,"hard",false)
	for i in 6:
		var at=g.resolve(j.pos+Vector2.from_angle(j.sent*2.4+i*.9+j.id)*(2.5+.35*(j.sent%4)),.5)
		if at.distance_to(player)<4.6 or not g.flow.has(g.nav_cell(at)):continue
		var z=foe(g,j,j.camp[0],at)
		if z and hard and j.sent%2==0:elite(g,z,[[8,9,1][j.sent%3]])
		if z:
			j.camp.pop_front()
			j.sent+=1
			return
		break
	if j.age>2.:
		# The player is standing on the spot, or the field is full.
		foe(g,j,j.camp.pop_front())
		j.sent+=1

static func supply(g,j,dt,limit):
	var list=opt(j,"foes",[])
	j.reinforce-=dt
	if j.reinforce>0. or not list:return
	j.reinforce=opt(j,"pace",.8)
	if mine(g,j).size()>=limit or g.enemies.size()>=g.op.threat.cap-1:return
	var at=null
	if j.id==58 or j.id==37 and j.get("sac",1.)>0.:
		at=g.resolve(j.pos+Vector2.from_angle(j.sent*2.4)*2.6,.5)
		if at.distance_to(g.flat(g.player))<3.2:at=null
	var z=foe(g,j,list[j.sent%list.size()],at,"hunt" if opt(j,"paid") else "event")
	if not z:return
	j.sent+=1
	match j.id:
		37:
			if at!=null:
				j["heave"]=1.
				g.sound.warning("squish",j.pos-g.flat(g.player),-9.,.8)
		58:
			# Another pane gives way.
			var pane=g.surface(seat(j),1.1)
			for i in 7:g.particle(pane,g.world(Vector2.from_angle(i*.9)*2.6,1.8+.3*(i%3)),.08,"bfe8ea",.7,true)
			g.sound.warning("ice",j.pos-g.flat(g.player),-5.,.8)
			if j.get("cold",0.)>0.:
				# Whoever comes out of a frozen cell comes out stiff.
				z.frozen=1.8
				z.health=roundi(z.health*.65)
		7:
			z.health=roundi(z.health*1.2)
			z.vitality=z.health
		28:elite(g,z,[[1],[0],[3],[2]][j.sent%4])
		35:z.shield+=60.
		36:
			z.health=roundi(z.health*2.6)
			z.vitality=z.health

# Where an infected that belongs to a call walks. Null keeps its own mind.
static func steer(g,j,z,p,dist):
	var player=g.flat(g.player)
	match j.id:
		29:
			if not z.has_meta("lead") and not z.has_meta("goal"):return null
			if z.health<z.vitality or dist<4.2:return null
			var goal=z.get_meta("goal",Vector2.ZERO)
			return p.direction_to(goal) if p.distance_to(goal)>1. else Vector2.ZERO
		31:
			if dist<2.1 or dist>13.:return Vector2.ZERO if dist>13. else null
			return flee(g,p,player,z)
		34:
			if j.t>0.:return flee(g,p,player,z)
			return null
	if j.goal in [FREE,HOLD,WALK] and dist>4.4:
		var goal=j.pos
		if j.goal in [FREE,WALK]:
			var best=INF
			for f in j.folk:
				if f[1]>0. and p.distance_to(f[0])<best:
					best=p.distance_to(f[0])
					goal=f[0]
		var gap=p.distance_to(goal)
		if gap<1.:return Vector2.ZERO
		if gap<13. and g.shot_limit(p,p.direction_to(goal),gap)>=gap-.5:return p.direction_to(goal)
	return null

static func flee(g,p,from,z):
	var away=from.direction_to(p)
	var best=away
	var score=-INF
	for i in 7:
		var dir=away.rotated([0.,.5,-.5,1.,-1.,1.5,-1.5][i])
		var reach=g.shot_limit(p,dir,5.)
		var value=reach+dir.dot(away)*1.6-float(not g.flow.has(g.nav_cell(p+dir*2.)))*6.
		if value>score:
			score=value
			best=dir
	z.set_meta("haste",.3)
	return best

static func killed(g,e,j,z):
	var tagged=z.get_meta("objective",-1)==j.id
	match j.goal:
		KILL:
			if j.id==79 and z.get_meta("incursion",-1)==79:
				j.u=2
				return
			if not tagged and not (opt(j,"crowd") and g.flat(z).distance_to(j.pos)<10.):return
			j.work+=1
			if j.status=="active":j.status="engaged"
			if j.id==38:
				for side in [-1,1]:g.op.threat.spawn(g,g.flat(z)+Vector2(.55*side,.2),0,false,2,-1,"split")
		CHASE,SMASH:
			if tagged:j.work+=1
		BOSS:
			if z.get_meta("incursion",-1)==j.id:j.work+=1

# --- one step ----------------------------------------------------------------

static func tick(g,e,j,dt):
	var p=g.flat(g.player)
	var gap=p.distance_to(j.pos)
	var close=0
	for z in g.enemies:
		if g.flat(z).distance_squared_to(j.pos)<10.9:close+=1
	j.age+=dt
	if j.status=="active" and gap<9. and j.goal in [KILL,FREE,WALK,GATHER,ENDURE]:j.status="engaged"
	if not j.seen:
		if gap<6.5:
			j.seen=true
			if is_instance_valid(e.marker):e.marker.visible=true
			g.sound.play("pickup")
		elif j.id==42 and g.bag.on:
			# A detector: the closer, the quicker it ticks.
			if g.op.dt>0. and fmod(j.age,clampf((gap-5.)*.09,.12,1.5))<dt:g.sound.warning("click",j.pos-p,-7.,1.+clampf(1.-gap/20.,0.,.8))
		else:flare(g,j)
	elif g.bag.on and j.status=="active":beckon(g,e,j,dt)
	camp(g,j)
	twist(g,e,j,dt,p,gap,close)
	people(g,e,j,dt,p,close)
	match j.goal:
		HOLD:
			if j.status=="engaged":
				if gap<=6.8 and close<4:j.work+=dt*helped(g,e,j,j.pos,dt)
				wound(g,j,close,dt)
				waves(g,j,dt)
		KILL:
			if j.id==37 and j.get("sac",1.)<=0.:
				if mine(g,j).is_empty():j.work=j.need
			elif j.status=="engaged" or opt(j,"paid") or j.age>6.:supply(g,j,dt,mini(opt(j,"batch",4),maxi(1,ceili(j.need-j.work))))
			if j.has("crew") and j.status=="engaged":wound(g,j,close,dt*.5)
		WALK:walk(g,e,j,dt,gap,close)
		WORK:
			if j.status=="engaged":
				if gap<2.6:j.work+=dt*(1. if close<2 else .45)*helped(g,e,j,g.flat(e.prop) if is_instance_valid(e.prop) else j.pos,dt)
				if j.id!=57:wound(g,j,close,dt*.4)
				supply(g,j,dt,opt(j,"batch",3))
		CALL:
			if j.status=="engaged":j.work+=dt
		GATHER:gather(g,e,j,dt,p)
		ENDURE:
			if j.status=="engaged" or j.age>7.:
				j.status="engaged"
				j.work+=dt
				if j.age>5.:supply(g,j,dt,4)
		BOSS:alphas(g,j,dt)
		CHASE:chase(g,e,j,dt,p)
		SMASH:smash(g,e,j,dt)
	if j.id==79 and j.work>=j.need and j.u<2:j.work=j.need-.5
	if is_instance_valid(e.marker):e.marker.position=g.surface(j.pos,.05)
	if g.bag.on:return
	if j.status=="active" and j.goal in [HOLD,WORK,CALL,DEAL,TAKE] and gap<1.95 and not g.convoy.driving and ready(g,j):
		g.story.near={"kind":"op_event","label":PLAN[j.id][0]}
	if j.goal==FREE and gap<1.95 and not g.convoy.driving and ready(g,j):g.story.near={"kind":"op_event","label":PLAN[j.id][0]}

static func ready(g,j):
	if opt(j,"plane") and j.age<3.2:return false
	if j.goal in [FREE,TAKE,DEAL] and (j.camp or mine(g,j).any(func(z):return g.flat(z).distance_to(j.pos)<9.)):return false
	return true

# Returns "" or the outcome of a press.
static func press(g,e,j):
	if not ready(g,j):return ""
	match j.goal:
		FREE,TAKE:return "success"
		DEAL:
			var nodes=[e.prop]+e.scene.get("desk",[])
			e.prop=null
			e.scene.erase("desk")
			e.root().station(g,opt(j,"deal"),j.pos,nodes)
			return "success"
		HOLD,WORK,CALL:
			if j.status=="active":
				j.status="engaged"
				g.sound.play("radio")
	return ""

static func wound(g,j,close,dt):
	var hit=close*(2.5+g.op.s.danger*.17)*.62
	if j.id==27:
		for z in g.enemies:
			if z.kind==7 and g.flat(z).distance_to(j.pos)<4.4:hit+=9.
	j.health-=hit*dt
	# A position without anyone left to hold it is lost.
	if j.get("crew",0)>0 and crew(g,j).is_empty() and g.op.team.units.all(func(u):return u.get("call",-1)!=j.id) and j.age>2.:j.health-=dt*14.

static func waves(g,j,dt):
	j.reinforce-=dt
	if j.reinforce>0. or g.enemies.size()>=mini(13+g.op.s.danger/3,g.op.threat.cap-2):return
	# Two quick arrivals, then a breath long enough to reload.
	j.reinforce=.5 if j.sent%2==0 else 3.4
	if j.id==19:j.reinforce+=.9
	var list=opt(j,"foes",[0])
	foe(g,j,list[j.sent%list.size()])
	j.sent+=1

static func gather(g,e,j,dt,p):
	# A shock round throws a switch from across the street.
	if j.id in [55,64]:
		for i in j.spots.size():
			if not j.got[i] and 1 in felt(g,j.spots[i],1.,j.get("fresh",false)):
				j.status="engaged"
				took(g,e,j,i)
				if j.work>=j.need:return
	var at=-1
	for i in j.spots.size():
		if not j.got[i] and p.distance_to(j.spots[i])<1.9:at=i
	if at>=0 and not (opt(j,"hard") and not ready(g,j) and j.camp):
		if j.u!=at:j.t=0.
		j.u=at
		j.t+=dt*helped(g,e,j,j.spots[at],dt)
		j.status="engaged"
		if j.t>=opt(j,"dwell",.35):took(g,e,j,at)
	# The waypoint follows the nearest one that is left.
	if at<0:
		var best=INF
		for i in j.spots.size():
			if not j.got[i] and p.distance_to(j.spots[i])<best:
				best=p.distance_to(j.spots[i])
				j.pos=j.spots[i]
	else:j.pos=j.spots[at]

static func took(g,e,j,at):
	j.got[at]=true
	j.work+=1
	j.t=0.
	j.u=-1
	g.sound.play("pickup" if opt(j,"part")=="box" else "servo")
	if not g.bag.on:g.add_float(j.spots[at],"%d / %d"%[j.work,j.need],"b9f4ff",30)
	if e.scene.has("parts"):
		var n=e.scene.parts[at]
		if opt(j,"part")=="box":n.visible=false
		else:g.particle(n.position+Vector3.UP*1.4,Vector3.UP*1.2,.3,"9df08a",.6,false)
	match j.id:
		51:foe(g,j,[9,10,13][int(j.work)%3])
		55:
			# One street lamp after another comes on again.
			glow(g,e,j.spots[at])
			g.dark_time=minf(g.dark_time,g.dark_time*.55)
			g.sound.warning("el_hit_shock",j.spots[at]-g.flat(g.player),-6.,.8)
			for i in 6:g.particle(g.surface(j.spots[at],1.8),g.world(Vector2.from_angle(i*1.05)*2.,2.),.07,"ffe6a8",.6,true)
		63:
			g.op.front.water(g,j.spots[at])
			g.fx_field.extinguish(j.spots[at],6.)

static func alphas(g,j,dt):
	# It sleeps in the ice until somebody lets it out.
	if j.id==75 and j.get("thaw",1.)<1.:return
	j.reinforce-=dt
	var t=g.op.threat
	if j.sent<j.need and j.reinforce<=0.:
		j.reinforce=1.
		var h=g.expedition.horde
		var entry=null
		for i in 8:
			entry=h.point(g,(j.id+j.sent*3+i)%8) if not j.has("thaw") else g.resolve(j.pos,.6)
			if entry!=null:break
		if entry!=null and g.enemies.size()<=t.cap:
			t.boss(g,entry,alpha_id(g,j,j.sent),j.id)
			var z=g.enemies.back()
			if j.id in [33,41]:
				z.health=roundi(z.health*.72)
				z.vitality=z.health
			if j.get("warm",0.)>.5:
				# Fire was quicker than the ice, and it did not only burn the ice.
				z.health=roundi(z.health*.78)
				z.burning=4.
			if j.id==75 and not z.has_meta("strain"):g.op.tactics.strain(z,(g.run_seed+g.room)%g.op.tactics.STRAINS.size())
			j.sent+=1
			j.reinforce=4.5
			j.status="engaged"
	elif j.sent>0 and j.work<j.need and not g.enemies.any(func(z):return z.get_meta("incursion",-1)==j.id) and j.work<j.sent:j.work=j.sent
	if j.id==27:wound(g,j,0,dt)
	if j.id==32 and j.sent:supply(g,j,dt,3)

static func alpha_id(g,j,n):
	match j.id:
		27,75:return 36+(g.run_seed+g.room+j.id)%4
		33,41:
			var pair=g.op.tactics.DUOS[(g.run_seed+g.op.s.map+j.id)%g.op.tactics.DUOS.size()]
			return pair[n%2] if n<2 else (g.op.s.map+7)%36
	return (g.op.s.map+n+j.id)%36

static func chase(g,e,j,dt,p):
	if j.id==29:
		var herd=opt(j,"herd")
		var h=g.expedition.horde
		if not j.path:
			h.align_sector(g)
			var a=h.point(g,j.id%2)
			var b=h.point(g,1-j.id%2)
			if a==null or b==null:return
			j.path=[a,b]
		j.reinforce-=dt
		if j.sent<herd.size() and j.reinforce<=0.:
			j.reinforce=.55
			var side=(j.path[1]-j.path[0]).orthogonal().normalized()*((j.sent%3)-1)*1.1
			var z=foe(g,j,herd[j.sent],g.resolve(j.path[0]+side,.5),"hunt")
			if z:
				j.sent+=1
				z.stride*=.82
				z.set_meta("goal",g.resolve(j.path[1]+side,.5))
		for z in mine(g,j):
			if not z.has_meta("goal"):z.set_meta("goal",j.path[1])
			if g.flat(z).distance_to(z.get_meta("goal"))<1.6 and g.flat(z).distance_to(p)>9.:
				g.enemies.erase(z)
				z.queue_free()
				j.u+=1
		var left=mine(g,j)
		if left:
			j.pos=g.flat(left[left.size()/2])
			if p.distance_to(j.pos)<9.:j.status="engaged"
		elif j.sent>=herd.size() and j.work<j.need:j.left=0.
		return
	var list=mine(g,j)
	if not list:
		if j.sent and j.work<j.need:
			# Lost to a reload or another explosion: bring it back once.
			j.sent=0
		if j.sent:return
		j.reinforce-=dt
		if j.reinforce>0.:return
		j.reinforce=.6
		var prey=opt(j,"prey")
		var at=g.resolve(j.pos,.5) if j.id==31 and p.distance_to(j.pos)>4. else null
		var z=foe(g,j,prey[(g.run_seed+g.room)%prey.size()],at,"hunt")
		if not z:return
		j.sent=1
		z.health=roundi(z.health*(2.2 if j.id==31 else 3.4))
		z.vitality=z.health
		if j.id==34:elite(g,z,[21])
		return
	var z=list[0]
	j.pos=g.flat(z)
	j.health=100.*z.health/z.vitality
	var dist=j.pos.distance_to(p)
	if dist<13. or z.health<z.vitality:j.status="engaged"
	if j.id==31:
		if j.status=="engaged" and j.age>24. and dist>15.:
			g.enemies.erase(z)
			z.queue_free()
			j.left=0.
			if not g.bag.on:g.notify_player("THE MUTANT GOT AWAY")
		return
	# The predator breaks off twice and comes back from the player's blind side.
	if j.u<2 and z.health<z.vitality*[.66,.33][j.u]:
		j.u+=1
		j.t=3.4
		g.burst(j.pos,.3)
		g.sound.warning("howl",j.pos-p,-8.,1.3)
	if j.t>0.:
		j.t-=dt
		if j.t<=0.:
			for i in 8:
				var at=g.resolve(p-g.aim.rotated((i%2*2-1)*.3*i)*7.6,.5)
				if at.distance_to(p)<5.5 or not g.flow.has(g.nav_cell(at)):continue
				z.position=g.surface(at)
				z.cooldown=.7
				g.burst(at,.28)
				g.sound.warning("howl",at-p,-5.,1.45)
				break

static func smash(g,e,j,dt=0.):
	var list=mine(g,j)
	var spots=j.spots if j.spots else [j.pos]
	if j.sent<j.need:
		var at=spots[j.sent%spots.size()]
		if g.op.threat.spawn(g,at,0,false,0,-1,"nest"):
			var z=g.enemies.back()
			z.set_meta("objective",j.id)
			z.health=170 if j.id==30 else 130
			var old=back(j) and j.sent==0
			if old:
				z.health=roundi(520*(1.+.3*g.room))
				z.scale*=1.75
			z.vitality=z.health
			z.set_meta("nest",[7. if j.id==30 else 3.4+j.sent,4 if j.id==30 else (6 if old else 3)])
			g.op.threat.alpha.nest_mesh(z)
			j.sent+=1
	elif list.size()<j.need-j.work:j.work=j.need-list.size()
	# Nests are dry inside: once lit they keep burning down.
	if g.bag.on and dt>0. and fmod(j.age,.5)<dt:
		for z in list:
			if z.burning<=0.:continue
			g.particle(z.position+Vector3.UP*.8,Vector3.UP*2.2,.24,"ff9b36",.5,false)
			g.damage(z,9,Vector2.ZERO,false,false,"STATUS")
			if z.health<=0.:return
	if list:
		j.pos=g.flat(list[0])
		for z in list:
			if g.flat(z).distance_to(g.flat(g.player))<g.flat(g.player).distance_to(j.pos):j.pos=g.flat(z)
		j.health=100.*list[0].health/list[0].vitality
		if g.flat(g.player).distance_to(j.pos)<9.:j.status="engaged"
	if j.id==78:
		j.t-=g.op.dt
		if j.t<=0. and list:
			j.t=2.6
			var z=list[int(j.age)%list.size()]
			var q=g.resolve(g.flat(z)+Vector2.from_angle(j.age*2.4)*1.9,.1)
			if g.pools.size()<4:
				# The mark follows the clock in this row, so it needs the whole row.
				var row=[q,q,null,g.object("abef38"),.4,""]
				row[2]=g.op.threat.alpha.Mark.pool(g,row)
				g.pools.append(row)

static func walk(g,e,j,dt,gap,close):
	var length=span(j.path)
	var go=0.
	if opt(j,"fleet"):
		if gap<9.5 and close<3:go=2.7
	elif j.id==15:go=1.55 if close<3 else .5
	elif gap<6.5 and close==0:go=2.3
	if j.status!="engaged":return
	j.run=minf(length,j.run+go*dt)
	j.work=j.run/length*(1. if j.run<length else 1.01)
	if g.enemies.size()<g.op.threat.cap-3:waves(g,j,dt*.8)
	j.pos=along(j.path,j.run)
	for i in j.folk.size():
		if j.folk[i][1]>0.:j.folk[i][0]=along(j.path,j.run-i*(4.9 if opt(j,"fleet") else 1.15))
	if e.scene.has("folk"):
		for i in j.folk.size():
			if j.folk[i][1]<=0.:continue
			var n=e.scene.folk[i]
			var ahead=along(j.path,j.run-i*(4.9 if opt(j,"fleet") else 1.15)+.5)
			var dir=j.folk[i][0].direction_to(ahead)
			n.position=g.surface(j.folk[i][0])
			if dir.length()>.1:n.rotation.y=lerp_angle(n.rotation.y,atan2(dir.x,dir.y),1.-exp(-dt*7.))
			if opt(j,"fleet"):
				var q=g.flat(g.player)-j.folk[i][0]
				if q.length()<1.5 and go>0. and not g.convoy.driving:g.player.position=g.surface(g.resolve(j.folk[i][0]+q.normalized()*1.5,.34))
				if go>0.:g.blast(j.folk[i][0],1.2,int(40*dt)+1,null,"CONVOY")

# Civilians and stranded soldiers. Row: place, HP, 0 here / 1 aboard, who.
static func people(g,e,j,dt,p,close):
	if not j.folk:return
	var alive=0
	var fleet=opt(j,"fleet",0)>0
	for i in j.folk.size():
		var f=j.folk[i]
		if f[1]<=0.:continue
		alive+=1
		if f[2]>0 or (j.status!="engaged" and p.distance_to(f[0])>18.):continue
		var bites=0
		for z in g.enemies:
			if g.flat(z).distance_squared_to(f[0])<(4.4 if fleet else 1.7):
				bites+=1
				if z.cooldown<=0. and z.kind!=7:
					z.swipe=.35
					z.cooldown=.95
		if bites:
			f[1]-=bites*dt*(3.6 if fleet else 5.2)
			if f[1]<=0.:fall(g,e,j,i)
		if not e.scene.has("folk"):continue
		var n=e.scene.folk[i]
		if fleet:continue
		if j.id!=68 and n.pivot.rotation.x<-.04:
			# On his feet again, slowly.
			n.pivot.rotation.x=move_toward(n.pivot.rotation.x,0.,dt*1.5)
			n.pivot.position.y=move_toward(n.pivot.position.y,0.,dt*.75)
			n.position=g.surface(f[0],-.08*n.pivot.rotation.x)
			continue
		if f[3] is int:shoot(g,j,n,f,i,dt)
		if j.id!=68:n.animate(dt,2.3 if j.goal==WALK and j.status=="engaged" and close==0 else 0.,0.)
	if alive==0:j.health=0.
	elif j.goal in [FREE,WALK]:
		var total=0.
		for f in j.folk:total+=maxf(0.,f[1])
		j.health=maxf(1.,total/j.folk.size())

static func fall(g,e,j,i):
	var f=j.folk[i]
	f[1]=0.
	if opt(j,"fleet"):
		g.fx_field.fire(g,f[0],14.)
		g.burst(f[0],.8)
		g.sound.play("boom")
		return
	g.stain(f[0],.9,"5d2620",29.)
	g.sound.play("hurt")
	if e.scene.has("folk"):Props.lie(e.scene.folk[i])

static func shoot(g,j,n,f,i,dt):
	var foe=null
	var best=8.
	for z in g.enemies:
		var d=g.flat(z).distance_to(f[0])
		if z.health>0 and d<best:
			best=d
			foe=z
	if not foe:return
	var dir=f[0].direction_to(g.flat(foe))
	n.rotation.y=lerp_angle(n.rotation.y,atan2(dir.x,dir.y),1.-exp(-dt*12.))
	# One shot a second for the whole group, in turn.
	var before=int((j.age-dt)*1.3+i*.37)
	if int(j.age*1.3+i*.37)==before or g.shot_limit(f[0],dir,best)<best-.1:return
	g.beam(n.position+Vector3.UP,foe.position+Vector3.UP,.025,"ffd98c",.07)
	g.damage(foe,11,dir,false,false,"INFANTRY")

# --- hazards and arrivals ------------------------------------------------------

static func flare(g,j):
	if fmod(j.age,5.)<.9:
		g.particle(g.surface(j.pos,.6+8.*fmod(j.age,5.)),Vector3(.2,3.4,0),.24,"ff5a35" if j.id==2 else "ffd36a",.7,false)

static func lift(g,j):
	var plan=opt(j,"lift")
	if not plan or j.u!=0 or g.op.s.condition==g.op.Rules.ISOLATED:return
	if j.age>12.:
		j.u=1
		return
	if fposmod(j.age,1.)>g.op.dt+.02 or g.op.military.busy(g):return
	for id in ([2,1,5] if plan[0]==2 else [plan[0]]):
		if g.op.military.deploy(g,id,plan[1]):
			j.u=1
			break
	if j.u==0 and plan[0]==2 and j.age>4.:
		g.op.gunship.launch(g)
		j.u=1

static func air(g,j):
	var o=g.op
	if o.s.condition==o.Rules.ISOLATED:
		g.scrap+=9
		return
	o.s.support_count+=1
	var target=crowd(g,j.pos)
	var axis=j.pos.direction_to(target).orthogonal() if target.distance_to(j.pos)>1. else Road.FORWARD.normalized()
	var used=false
	match opt(j,"air"):
		"gunship":
			if not is_instance_valid(o.gunship.chopper):
				o.gunship.launch(g)
				o.gunship.s.center=j.pos
				used=true
		"strike":
			if g.convoy.run==null:
				g.convoy.launch(g,target,axis,0.)
				used=true
		"recon":
			used=o.military.deploy(g,9)
			o.s.scan=maxf(o.s.scan,30.)
			for a in o.front.sites:a.s.seen=true
		"uav":used=o.military.deploy(g,11)
		"wing":
			o.military.deploy(g,14)
			if not is_instance_valid(o.gunship.chopper):o.gunship.launch(g)
			if g.convoy.run==null:g.convoy.launch(g,target,axis,0.)
			used=true
	# Everything is already in the air: keep the call for later.
	if not used:
		o.s.calls+=1
		o.s.support={"gunship":2,"strike":0,"recon":7,"uav":1}.get(opt(j,"air"),11)

static func crowd(g,p):
	var best=p+Vector2(4.,2.)
	var top=0
	for z in g.enemies:
		var q=g.flat(z)
		if q.distance_to(p)>17. or q.distance_to(g.flat(g.player))<4.8:continue
		var n=0
		for other in g.enemies:n+=int(g.flat(other).distance_to(q)<3.4)
		if n>top:
			top=n
			best=q
	return best.limit_length(g.world_limit-3.) if not g.arena.area else g.within_map(best)

static func pulse(j,dt,period):
	j.t-=dt
	if j.t>0.:return false
	j.t+=period
	return true

static func segment(p,a,b):return Geometry2D.get_closest_point_to_segment(p,a,b).distance_to(p)

static func twist(g,e,j,dt,p,gap,close):
	var scene=e.scene
	var fresh=g.shot_time>j.get("trig",9.)
	j["trig"]=g.shot_time
	j["fresh"]=fresh
	circle(g,e,j)
	lift(g,j)
	if scene.has("plane"):
		var t=j.age/3.2
		var axis=Road.FORWARD.normalized()
		if t<1.:
			scene.plane.position=g.world(j.pos+axis*(t*44.-20.),8.4)
			scene.plane.rotation.y=atan2(axis.x,axis.y)
			for prop in scene.plane.get_children():prop.rotation.z=j.age*38.
			e.prop.position=g.surface(seat(j),7.4*pow(1.-t,1.4))
			e.prop.visible=t>.4
			scene.chute.visible=t>.45
		else:
			scene.plane.queue_free()
			scene.erase("plane")
			scene.chute.queue_free()
			scene.erase("chute")
			e.prop.position=g.surface(seat(j))
			g.burst(j.pos,.36)
			g.sound.play("crush")
			if j.id==23:
				# It comes down on whoever waited below.
				for i in 10:g.pyro.emit(g.pyro.DUST,g.surface(j.pos,.1),g.world(Vector2.from_angle(i*.63)*4.6,.5),.9,1.2,.04,.45)
				g.blast(j.pos,2.9,170,null,"CONVOY")
				g.shake=maxf(g.shake,.12)
			if j.id==16:
				g.drop(g.resolve(j.pos+Vector2(2.1,.5),.34),4)
				g.drop(g.resolve(j.pos+Vector2(-1.9,.9),.34),g.random_part())
	match j.id:
		5:
			if gap<4.2 and pulse(j,dt,1.) and j.status=="engaged":g.heal(2.5)
			for i in j.folk.size():
				var f=j.folk[i]
				if f[2]!=2 or f[1]<=0. or j.work<j.need*(i+1)*.32:continue
				f[2]=0
				g.sound.warning("reload",f[0]-p,-5.)
				for k in 6:g.particle(g.surface(f[0],.5),g.world(Vector2.from_angle(k*1.05)*.9,1.7),.08,"9df0c0",.8,false)
		9:
			# Fire in the crates: the outpost empties its last belts by itself.
			if not j.has("cook") and 0 in felt(g,j.pos+Vector2(-.7,-.2),1.,fresh):
				j["cook"]=3.4
				g.fx_field.kindle(g,j.pos+Vector2(-.7,-.2),1.2,14.)
			if j.get("cook",0.)>0.:
				var was=j.cook
				j.cook=maxf(0.,was-dt)
				if int(was*9.)!=int(j.cook*9.):
					var from=j.pos+Vector2(-.7,-.2)
					var dir=Vector2.from_angle(int(was*9.)*2.4)
					var hit=null
					for z in g.enemies:
						var v=g.flat(z)-from
						if z.health>0 and v.length()<8. and (hit==null or v.length()<g.flat(hit).distance_to(from)):hit=z
					# Every other round finds somebody, the rest go wild.
					if hit!=null and int(was*9.)%2:dir=from.direction_to(g.flat(hit))
					g.beam(g.surface(from,.7),g.surface(from+dir*7.,1.1+.6*sin(was*31.)),.03,"ffcf7a",.08)
					g.sound.warning("gun_rifle",from-p,-13.,1.+.2*sin(was*17.))
					if hit!=null and int(was*9.)%2:g.damage(hit,38,dir,false,false,"FIELD")
		11:
			# Current in the turret jumps on to whoever is near.
			var gun=j.pos+Vector2(.2,-.2)
			if 1 in felt(g,gun,1.1,fresh):j["live"]=3.5
			if j.get("live",0.)>0.:
				j.live-=dt
				if fmod(j.age,.12)<dt:g.particle(g.surface(gun,1.1),Vector3(sin(j.age*31.)*2.,2.,cos(j.age*23.)*2.),.06,"9fdcff",.3,true)
				if pulse(j,dt,.55):g.chain(gun,30,3)
		10:
			var stage=int(j.work/j.need*3.)
			if stage>j.u:
				var side=Vector2.from_angle(j.u*2.1+.6)
				g.place_tool(6,g.resolve(j.pos+side*3.,.31),1.37,"bb9d77",side,70.,0.)
				g.sound.play("planks")
				j.u=stage
		12:
			if pulse(j,dt,.7) and e.prop:g.particle(e.prop.position+Vector3.UP*.5,Vector3(sin(j.age*9.),2.2,.3),.07,"9fe8ff",.4,true)
		19:bird(g,e,j,dt,close)
		36:
			var list=mine(g,j)
			if list and pulse(j,dt,4.6) and list[0].health>0:
				var q=g.flat(list[0])
				g.op.threat.noise(q,"howl",18.,3.,2.4)
				g.sound.warning("howl",q-p,-4.,1.6)
				for i in 6:g.particle(list[0].position+Vector3.UP*1.7,g.world(Vector2.from_angle(i*1.05)*3.4,.6),.16,"f0d070",.45,false)
				for z in g.enemies:
					if g.flat(z).distance_to(q)<7.:z.set_meta("haste",2.4)
				for i in 2:g.op.threat.send(g,0,[10,9][i],"event")
				j.status="engaged"
			if list:j.pos=g.flat(list[0])
		22:bird(g,e,j,dt,close)
		50:
			# The power goes once. It comes back by itself, or at once with a jolt.
			if j.u==0 and j.work>=j.need*.45:
				j.u=1
				j.t=3.2
				g.sound.warning("el_hit_shock",j.pos-p,-4.,.6)
				for i in 6:g.particle(g.surface(seat(j),1.3),g.world(Vector2.from_angle(i*1.05)*2.2,2.),.07,"bfe0ff",.6,true)
			if j.u==1:
				j.t-=dt
				j.work=minf(j.work,j.need*.45)
				if j.t<=0. or 1 in felt(g,seat(j),1.,fresh):
					j.u=2
					g.sound.warning("pw_tech",j.pos-p,-7.)
			if scene.has("lamp"):scene.lamp.light_energy=.05 if j.u==1 else 1.5+.5*sin(j.age*9.)*sin(j.age*5.3)
		58:
			var cage=seat(j)
			var hit=felt(g,cage,1.9,fresh)
			if scene.has("lamp"):scene.lamp.light_energy=2.6*float(fmod(j.age,.9)<.45)
			if j.status=="engaged" and fmod(j.age,3.6)<dt:g.sound.warning("alarm",cage-p,-15.,.8)
			if 2 in hit:
				if j.get("cold",0.)<=0.:g.sound.warning("crack_ice",cage-p,-5.)
				j["cold"]=4.
			if j.get("cold",0.)>0.:
				# Frozen shut: nobody comes while it lasts.
				j.cold-=dt
				j.reinforce=maxf(j.reinforce,.3)
				if fmod(j.age,.3)<dt:g.air.puff(g.surface(cage+Vector2(sin(j.age*5.)*1.6,.3),1.),Vector3(0,-.2,.5),g.air.STEAM,.4,1.2,1.6,Color("d4eef6"),.5)
			if 1 in hit and j.age>j.get("zap",0.):
				j["zap"]=j.age+.6
				for x in [-1.35,0.,1.35]:g.chain(cage+Vector2(x,.4),26,1)
		68:
			# He cannot stand, but he can shoot.
			if j.folk[0][1]>0. and (j.status=="engaged" or gap<9.) and pulse(j,dt,.8):
				var from=j.folk[0][0]
				var foe=null
				for z in g.enemies:
					var d=g.flat(z).distance_to(from)
					if z.health>0 and d<8. and (foe==null or d<g.flat(foe).distance_to(from)) and g.shot_limit(from,from.direction_to(g.flat(z)),d)>=d-.2:foe=z
				if foe:
					var dir=from.direction_to(g.flat(foe))
					g.beam(g.surface(from+dir*.5,.6),foe.position+Vector3.UP*.9,.025,"ffd98c",.07)
					g.sound.warning("gun_pistol",from-p,-15.)
					g.damage(foe,18,dir,false,false,"INFANTRY")
		75:thaw(g,e,j,dt,p,gap,fresh)
		37:
			sac(g,e,j,dt,p,fresh)
			if j.get("sac",1.)>0. and pulse(j,dt,.8):poison(g,j.pos,2.5,p)
		56:
			if pulse(j,dt,3.) and j.u<7:
				j.u+=1
				g.fx_field.add_oil(g,g.resolve(j.pos+Vector2.from_angle(j.u*.8+1.2)*(1.2+.45*j.u),.1))
			if j.left<20. and fmod(j.age,.5)<dt:g.particle(g.surface(j.pos+Vector2(1.4,.2),1.),Vector3(.4,1.9,.2),.06,"ffb14a",.35,true)
			if not g.fx_field.oil.size() and j.u>=2:j.left=minf(j.left,1.2)
		57:
			var reach=lerpf(1.4,4.6,clampf(j.age/34.,0.,1.))
			if scene.has("gas"):scene.gas.scale=Vector3(reach/4.6,1.,reach/4.6)
			if pulse(j,dt,.8):poison(g,j.spots[0],reach*.86,p)
		59:collapse(g,e,j,dt)
		60:
			if scene.has("lamp"):scene.lamp.light_energy=1.2+1.4*absf(sin(j.age*17.))
			var k=j.u%3
			var a=j.spots[k]
			var b=j.spots[(k+1)%3]
			j.t+=dt
			var lead=j.t
			if lead<.95:
				if fmod(j.age,.14)<dt:g.beam(g.surface(a,2.5),g.surface(b,2.5),.014,"6fb6d8",.13)
			else:
				j.t=-.5
				j.u+=1
				var last=g.surface(a,2.5)
				for i in range(1,6):
					var q=g.surface(a.lerp(b,i/5.)+Vector2(sin(i*9.+j.age),cos(i*7.+j.age))*.34*float(i<5),2.5-1.5*sin(PI*i/5.))
					g.beam(last,q,.06,"c5f2ff",.2)
					last=q
				g.sound.warning("shock",a-p,-11.)
				if segment(p,a,b)<.85:g.injure(9,"SHOCK",a)
				for z in g.enemies.duplicate():
					if segment(g.flat(z),a,b)<1.2:g.damage(z,46,a.direction_to(b),false,false,"SHOCK")
		61:
			j.t+=dt
			var dir=Vector2.from_angle(j.u*2.2+.8)
			var root=g.flat(e.prop) if e.prop else j.pos
			if scene.has("jet"):
				scene.jet.visible=j.t>.6
				scene.jet.position=g.surface(root,.07)
				scene.jet.rotation.y=atan2(dir.x,dir.y)
			if j.t>1.6:
				for i in 2:g.pyro.smoke(g.surface(root+dir*(1.+i*1.6),.6),1.5,g.world(dir*4.2,1.))
				if fmod(j.t,.3)<dt:
					strike_fan(g,root,dir,4.4,.34,p,6,16,"IMPACT")
			if j.t>2.5:
				j.t=0.
				j.u+=1
		62:
			var rise=smoothstep(0.,14.,j.age)
			if scene.has("water"):
				var mid=g.flat(e.prop)+Vector2(0,1.6)
				scene.water.position=g.surface(mid,lerpf(-.06,.15,rise))
				scene.water.scale=Vector3(lerpf(.35,1.,rise),1.,lerpf(.45,1.,rise))
				var axis=Road.FORWARD.normalized()
				if inside_flood(p,mid,rise) and not g.convoy.driving:
					g.op.s.slow=maxf(g.op.s.slow,.3)
					g.player.position=g.surface(g.resolve(p+axis*dt*(.5+.6*rise),.34))
				for z in g.enemies:
					if z.kind!=7 and inside_flood(g.flat(z),mid,rise):z.knock+=axis*dt*9.
				if fmod(j.age,.2)<dt:g.particle(e.prop.position+Vector3(sin(j.age*9.)*1.1,1.,.3),g.world(axis*2.6,.9),.13,"a8dce4",.5,true)
		63:
			# The hydrants already use the row's timer, so the fire keeps its own count.
			var burnt=int(j.age/2.6)
			if burnt>j.get("burnt",0):
				j["burnt"]=burnt
				var own=g.fx_field.fires.filter(func(f):return f[0].distance_to(j.pos)<11.)
				if own.size()<9:
					var from=own[burnt%own.size()][0] if own else j.pos+Vector2(1.8,0)
					g.fx_field.fire(g,g.resolve(from+Vector2.from_angle(burnt*2.4)*1.5,.1),18.)
		64:
			if scene.has("lamp"):scene.lamp.light_energy=2.4 if fmod(j.age,maxf(.24,j.left*.03))<.12 else .2
			if j.left<12. and fmod(j.left,1.)<dt:g.sound.warning("alarm",j.pos-p,-12.)
		65:
			var spin=j.age*.72
			var root=g.flat(e.prop) if e.prop else j.pos
			for i in 2:
				if scene.has("arms"):
					scene.arms[i].position=g.surface(root,.08)
					scene.arms[i].rotation.y=spin+i*PI
				if fmod(j.age,.24)<dt and j.age>1.5:
					var a=spin+i*PI
					strike_fan(g,root,Vector2(sin(a),cos(a)),5.2,.15,p,7,14,"SHOCK")
			if scene.has("lamp"):scene.lamp.light_energy=1.6+.8*sin(j.age*6.)
		74,79:
			if opt(j,"storm") and j.work>=5. and not j.has("wing") and g.op.s.condition!=g.op.Rules.ISOLATED:
				j["wing"]=true
				g.op.gunship.launch(g)
				if g.convoy.run==null:g.convoy.launch(g,crowd(g,j.pos),Road.FORWARD.normalized(),0.)
			if j.id==79 and j.work>=6. and not j.has("alpha"):
				var h=g.expedition.horde
				for i in 8:
					var at=h.point(g,(i+2)%8)
					if at==null:continue
					g.op.threat.boss(g,at,(g.op.s.map+g.room*5)%36,79)
					j["alpha"]=true
					break
			if j.id==79 and j.has("alpha") and j.u<2 and not g.enemies.any(func(z):return z.get_meta("incursion",-1)==79):j.u=2

# The bag everybody crawls out of. Burn it, freeze it, burst it with acid or just
# shoot it: once it is gone nobody follows, and only those outside are left.
static func sac(g,e,j,dt,p,fresh):
	if not j.has("sac"):j["sac"]=1.
	if j.sac<=0.:return
	var hit=felt(g,j.pos,1.05,fresh)
	var was=j.sac
	if 2 in hit:j["cold"]=3.5
	var cold=j.get("cold",0.)>0.
	if cold:
		j.cold-=dt
		j.reinforce=maxf(j.reinforce,.3)
	if -1 in hit:j.sac-=.045*(2.4 if cold else 1.)   # brittle
	if 3 in hit:j.sac-=.34 if fresh else dt*.5
	if 0 in hit:j["lit"]=6.
	if j.get("lit",0.)>0.:
		j.lit-=dt
		j.sac-=dt*.2
		if fmod(j.age,.12)<dt:g.particle(g.surface(j.pos+Vector2(sin(j.age*19.),cos(j.age*13.))*.4,.9),Vector3(-.3,2.4,.1),.2,"ff9b36",.5,false)
	j["heave"]=maxf(0.,j.get("heave",0.)-dt*2.2)
	if is_instance_valid(e.prop):
		var beat=0. if cold else .045*sin(j.age*4.)+.2*j.heave
		e.prop.scale=Vector3(1.+beat,1.-beat*.6,1.+beat)
	if int(was*5.)!=int(j.sac*5.):g.sound.warning("squish",j.pos-p,-7.,.7)
	if j.sac>0.:return
	j.sac=0.
	j.status="engaged"
	if is_instance_valid(e.prop):e.prop.visible=false
	if e.scene.has("gas"):e.scene.gas.visible=false
	g.sound.warning("splat",j.pos-p,-2.,.7)
	g.sound.warning("gore_tear",j.pos-p,-6.,.8)
	g.arena.wreckage.scatter(g,g.surface(j.pos,.8),Vector2.ZERO,"drum","744036",9)
	for i in 12:g.particle(g.surface(j.pos,.9),g.world(Vector2.from_angle(i*.52)*(2.+i%3),2.4+.4*(i%4)),.14,"b4c94f",.9,true)
	for i in 5:g.stain(j.pos+Vector2.from_angle(i*1.3)*.9,.6,"5d6a24",60.)
	g.blast(j.pos,3.,70,null,"TOXIN")
	j.camp.clear()
	j.need=j.work+mine(g,j).size()
	if j.work>=j.need:j.need=j.work

# Something stands in the ice. Shots crack it, fire eats it, frost heals it and
# whoever stays close warms it. Left alone it never wakes.
static func thaw(g,e,j,dt,p,gap,fresh):
	if j.get("thaw",1.)>=1.:return
	var at=seat(j)
	var hit=felt(g,at,1.1,fresh)
	var was=j.thaw
	if 0 in hit:
		j.thaw+=.3 if fresh else dt*.3
		j["warm"]=j.get("warm",0.)+(.3 if fresh else dt*.3)
	elif 2 in hit:j.thaw=maxf(0.,j.thaw-(.2 if fresh else dt*.2))
	elif -1 in hit:j.thaw+=.085
	if gap<2.2 and not g.convoy.driving:j.thaw+=dt*.24
	if fmod(j.age,.3)<dt:g.air.puff(g.surface(at+Vector2(sin(j.age*3.),.6),.25),Vector3(sin(j.age*3.)*.6,.12,.7),g.air.STEAM,.4,1.5,2.6,Color("d4eef6"),.45)
	if int(was*5.)!=int(j.thaw*5.) and j.thaw>was:
		g.sound.warning("crack_ice",at-p,-3.,1.-.25*j.thaw)
		g.sound.warning("heartbeat",at-p,-6.,.7)
		for i in 5:g.particle(g.surface(at,1.+.3*i),g.world(Vector2.from_angle(i*1.3)*1.9,1.6),.1,"d8f2f8",.8,true)
	if is_instance_valid(e.prop):e.prop.rotation.z=.012*sin(j.age*47.)*smoothstep(.35,1.,j.thaw)
	if j.thaw<1.:return
	j.thaw=1.
	j.left=130.
	j.reinforce=0.
	j.status="engaged"
	if is_instance_valid(e.prop):e.prop.visible=false
	g.sound.warning("re_shatter",at-p,0.,.7)
	g.sound.warning("howl",at-p,-2.,.7)
	g.shake=maxf(g.shake,.2)
	g.arena.wreckage.scatter(g,g.surface(at,1.2),Vector2.ZERO,"drum","bcdbe0",12)
	for i in 14:g.particle(g.surface(at,1.2),g.world(Vector2.from_angle(i*.45)*(3.+i%3),2.6+.4*(i%4)),.17,"d8f2f8",1.1,true)
	for i in 6:g.air.puff(g.surface(at,.6),g.world(Vector2.from_angle(i*1.05)*2.6,.4),g.air.STEAM,.8,2.4,2.4,Color("e2f3f8"),.6)
	for z in g.enemies:
		if g.flat(z).distance_to(at)<4.:z.frozen=maxf(z.frozen,1.6)

static func inside_flood(p,mid,rise):
	var local=(p-mid).rotated(-Road.FORWARD.angle())
	return absf(local.x)<6.2*lerpf(.35,1.,rise) and absf(local.y)<2.9*lerpf(.45,1.,rise)

static func strike_fan(g,root,dir,length,half,p,hurt,harm,reason):
	var to=p-root
	if to.length()<length and to.length()>.4 and absf(dir.angle_to(to))<half:
		g.injure(hurt,reason,root)
	for z in g.enemies.duplicate():
		var v=g.flat(z)-root
		if v.length()<length and absf(dir.angle_to(v))<half:
			g.damage(z,harm,dir,false,false,"FIELD")
			z.knock+=dir*2.4

static func poison(g,at,r,p):
	if p.distance_to(at)<r:g.injure(5,"TOXIN",at)
	for z in g.enemies:
		if z.kind!=7 and z.get_meta("type_id",0) not in range(40,50) and g.flat(z).distance_to(at)<r:z.poison=maxf(z.poison,1.4)

# The helicopter drops in, waits with its rotor turning and lifts off.
static func bird(g,e,j,dt,close):
	if not e.scene.has("bird"):return
	var b=e.scene.bird
	if j.status=="engaged" and (j.id==19 or j.work>=j.need-3.):j.fly=minf(3.2,j.fly+dt)
	b.visible=j.fly>0.
	b.rotor.rotation.y=j.age*31.
	b.tail.rotation.y=j.age*50.
	var h=smoothstep(0.,1.,j.fly/3.2)
	b.position=g.surface(j.pos+Vector2(lerpf(-13.,0.,h),lerpf(-7.,-.6,h)),lerpf(10.,1.08,h))
	b.rotation.y=.9
	if b.visible and j.fly<3.2 and fmod(j.age,.12)<dt:g.pyro.emit(g.pyro.DUST,g.surface(j.pos,.1),g.world(Vector2.from_angle(j.age*9.)*4.,.4),.8,1.1,.04,.4)
	if j.id!=19 or j.fly<3.1:return
	for i in j.folk.size():
		var f=j.folk[i]
		if f[1]<=0. or f[2]==1:continue
		var door=j.pos+Vector2(.4,.7)
		if f[0].distance_to(door)>.7:
			f[0]=f[0].move_toward(door,dt*2.7)
			if e.scene.has("folk"):
				var n=e.scene.folk[i]
				n.position=g.surface(f[0])
				n.rotation.y=atan2(door.x-f[0].x,door.y-f[0].y)
				n.animate(dt,2.7,0.)
		else:
			f[2]=1
			if e.scene.has("folk"):e.scene.folk[i].visible=false

# One bay after another gives way, dust first, then the roof.
static func collapse(g,e,j,dt):
	if j.house<0 or j.house>=g.story.district.buildings.size():return
	var b=g.story.district.buildings[j.house]
	var t=b[4]
	if fmod(j.age,.5)<dt and t.intact:
		g.pyro.smoke(g.surface(b[0]+Vector2.from_angle(j.age*3.)*2.6,.6),1.7)
		g.particle(g.surface(front_of(b,.4)+Vector2(sin(j.age*7.)*2.,0),2.8),Vector3(0,-1.6,.6),.12,"b9a47f",.6,true)
	if e.scene.has("gas"):Marks.open(e.scene.gas,clampf(j.age/5.,0.,1.))
	if j.age<5. or not t.intact:return
	if not pulse(j,dt,1.7):return
	var order=[4,0,2,8,3,5,6,1,9,10,11,12,13,7]
	while j.u<order.size():
		var k=order[j.u]
		j.u+=1
		if k>=t.hp.size() or t.hp[k]<=0.:continue
		var at=t.bounds[k][0]
		g.arena.wreckage.hit(g,t,k,at,400,b[0].direction_to(at))
		g.sound.play("wreck")
		g.shake=maxf(g.shake,.16)
		if g.flat(g.player).distance_to(at)<2.1:g.injure(16,"BLAST",at)
		g.blast(at,2.3,120)
		break

# --- endings -------------------------------------------------------------------

static func won(g,e,j):
	var o=g.op
	if g.bag.on:pay(g,j)
	for row in ([] if g.bag.on else opt(j,"gift",[])):
		if row[0]=="gun":
			var guns=range(15,g.GUNS.size()).filter(func(i):return i!=g.primary)
			Deals.grant(g,"gun",guns[o.loot_rng.randi_range(0,guns.size()-1)],j.pos)
		else:Deals.grant(g,row[0],row[1],j.pos)
	match j.goal:
		CALL:air(g,j)
	if j.id==6 and o.s.condition!=o.Rules.ISOLATED:o.team.add(g,0,0,g.resolve(j.pos+Vector2(1.7,.4),.4),70.,"military")
	if j.id==12 or j.id==24 and back(j):o.team.add(g,1,1,j.pos,75.,"rescue")
	if j.id==22 and o.s.condition!=o.Rules.ISOLATED and not Under.at(g.arena):
		# The cleared ground is used at once: two men jump out before it climbs.
		for i in 2:
			if o.team.add(g,2,o.team.BASE[[1,2][i]],g.resolve(j.pos+Vector2(1.6*i-.8,1.7),.4),50.,"rescue"):o.team.uniform(o.team.units.back(),[1,2][i])
	if j.id==9:
		var n=Props.node(g.level,"colours")
		n.rotation.y=.22*sin(9*1.7)
		n.position=g.surface(j.pos+Vector2(-1.5,-.4).rotated(-n.rotation.y),-1.9)
		e.root().leaving.append([n,"raise",0.])
		g.sound.warning("rattle",j.pos-g.flat(g.player),-10.,1.3)
	if j.id in [56,63]:g.fx_field.extinguish(j.pos,9.)
	if j.id==56:
		for s in g.fx_field.oil.duplicate():
			if s[0].distance_to(j.pos)<9.:
				g.fx_field.oil.erase(s)
				s[1].queue_free()
	if opt(j,"dark") and not g.arena.blackout:g.dark_time=0.
	# Saved soldiers fight on for a while. The last one of a squad stays for good.
	if j.folk and (j.goal!=HOLD or j.id==5):
		for f in j.folk:
			if f[1]<=0. or not (f[3] is int) or opt(j,"fleet"):continue
			if o.team.add(g,2,o.team.BASE[f[3]],f[0],-1. if opt(j,"stay") else 60.,"rescue"):
				o.team.uniform(o.team.units.back(),f[3])
	if j.id in [66,67]:o.team.add(g,2,4 if j.id==66 else 0,j.pos,55.,"rescue")
	for u in crew(g,j):
		# Whoever held the position joins the player for a while.
		if o.team.units.filter(func(v):return v.family==2 and v.owner!="front").size()<4:
			u.owner="military"
			u.life=40.

static func lost(g,e,j,status):
	var o=g.op
	for u in crew(g,j):u.life=minf(u.life,3.)
	if status=="skipped":return
	match j.id:
		56:g.detonate(j.pos+Vector2(1.4,.4),4.2,130,true)
		64:g.detonate(j.pos,4.6,150,true)
		65:
			g.chain(j.pos,60,6)
			g.detonate(j.pos,4.,120,true)
		57:o.s.slow=maxf(o.s.slow,2.)
		36,39,69,0:
			for i in 3:o.threat.send(g,1,-1,"event")

# Nodes that should not vanish in front of the player are handed over instead.
static func farewell(g,e,j,status):
	var out=e.root().leaving
	var scene=e.scene
	if scene.has("bird") and j.fly>.2:
		out.append([scene.bird,"lift",0.])
		scene.erase("bird")
	if scene.has("folk"):
		for i in scene.folk.size():
			var n=scene.folk[i]
			var f=j.folk[i]
			if opt(j,"fleet"):out.append([n,"drive" if status=="success" and f[1]>0. else "stay",0.,j.path[-2].direction_to(j.path[-1])])
			elif f[1]<=0.:out.append([n,"stay",0.])
			elif status=="success" and not (f[3] is int) and f[2]==0:
				if j.id==68:
					n.pivot.rotation.x=0.
					n.pivot.position.y=0.
				out.append([n,"walk",0.])
			else:n.queue_free()
		scene.erase("folk")
	if status=="success":
		for n in scene.get("lamps",[]):out.append([n,"stay",0.])
		scene.erase("lamps")
	if status=="success" and j.goal!=DEAL:
		if is_instance_valid(e.prop):out.append([e.prop,"stay",0.])
		e.prop=null
		if scene.has("parts"):
			for n in scene.parts:out.append([n,"stay",0.])
			scene.erase("parts")

static func depart(g,list,dt):
	var p=g.flat(g.player)
	for i in range(list.size()-1,-1,-1):
		var row=list[i]
		var n=row[0]
		if not is_instance_valid(n):
			list.remove_at(i)
			continue
		row[2]+=dt
		var gone=false
		match row[1]:
			"stay":gone=row[2]>4. and g.flat(n).distance_to(p)>14.
			"raise":
				# The flag goes up the pole.
				n.position.y+=dt*1.27*float(row[2]<1.5)
				gone=row[2]>4. and g.flat(n).distance_to(p)>14.
			"lift":
				n.position+=Vector3(5.,2.2+row[2]*1.4,-3.)*dt*minf(1.,row[2])
				n.rotor.rotation.y+=dt*31.
				gone=row[2]>4.5
			"drive":
				n.position=g.surface(g.flat(n)+row[3]*dt*4.4)
				gone=row[2]>1. and (g.flat(n).distance_to(p)>15. or row[2]>9.)
			"walk":
				var at=g.flat(n)
				var to=Vector2.ZERO if at.length()>3. else Road.street(-20.,3.)
				var next=g.resolve(at.move_toward(to,dt*2.5),.3)
				var dir=next-at
				n.position=g.surface(next)
				if dir.length()>.001:n.rotation.y=lerp_angle(n.rotation.y,atan2(dir.x,dir.y),1.-exp(-dt*6.))
				n.animate(dt,2.5,0.)
				gone=at.distance_to(p)>13. or row[2]>14.
		if gone:
			n.queue_free()
			list.remove_at(i)

# --- HUD -----------------------------------------------------------------------

static func line(j):
	match j.goal:
		KILL,CHASE,BOSS,SMASH:
			if j.need>1:return "   /   %d OF %d"%[mini(int(j.work),int(j.need)),int(j.need)]
			return "   /   %d%% HP"%ceili(j.health) if j.goal in [CHASE,SMASH] else ""
		GATHER:return "   /   %d OF %d"%[int(j.work),int(j.need)]
		TAKE,DEAL:return ""
	if j.status!="engaged":return ""
	var out="   %d%%"%roundi(100.*clampf(j.work/j.need,0.,1.)) if j.goal!=FREE else ""
	if j.goal in [HOLD,FREE,WALK]:out+="   /   %d HP"%ceili(j.health)
	return out

# In a run with a bag: a verb of two or three words and one bar.
static func brief(h,e,shift):
	var g=h.game
	var j=e.current()
	if not j or j.status not in ["active","engaged"]:return
	var gap=g.flat(g.player).distance_to(j.pos)
	if j.get("far",false):
		if g.expedition.explored>8.:h.waypoint(j.pos,"","88efff",true)
		return
	if not j.has("goal"):return
	var y=h.top+(166 if g.story.radio_time>0. else 92)+(40 if shift else 0)
	if gap<16. or j.status=="engaged":
		var hot=j.left<10. and j.status=="engaged"
		h.label(title(j),Vector2(h.view.x*.5,y),22,"ff8a5c" if hot else "88efff")
		if j.goal not in [FREE,TAKE,CALL] and j.status=="engaged":
			var part=clampf(j.work/j.need,0.,1.) if j.goal not in [CHASE,SMASH] or j.need>1 else 1.-clampf(j.health*.01,0.,1.)
			h.rect(Vector2(h.view.x*.5-91,y+17),182,8,"171614")
			h.rect(Vector2(h.view.x*.5-89,y+19),178.*part,4,"ff8a5c" if hot else "88efff")
	if j.seen and (j.goal!=BOSS or j.get("thaw",1.)<1.) and gap>2.:h.waypoint(j.pos,"","88efff")
	if j.goal in [FREE,WALK] and not opt(j,"fleet") or j.id==39:
		for f in j.folk:
			if f[1]<=0. or f[2]==1 or f[1]>=100.:continue
			var at=g.screen(f[0],2.3)
			h.rect(at-Vector2(18,2),36,4,"171614")
			h.rect(at-Vector2(18,2),36*f[1]*.01,4,"88efff")

static func hud(h,e,shift):
	var g=h.game
	if g.bag.on:return brief(h,e,shift)
	var p=g.flat(g.player)
	var y=h.top+(166 if g.story.radio_time>0. else 92)+(40 if shift else 0)
	var list=e.active()
	for i in list.size():
		var j=list[i]
		var row=PLAN[j.id]
		var name=g.op.C.EVENTS[j.id][0].to_upper()+"    /    %d s"%ceili(j.left)
		if i==0:
			h.label(name if line(j).is_empty() else row[0]+line(j)+"    /    %d s"%ceili(j.left),Vector2(h.view.x*.5,y),21,"88efff")
		else:h.label(row[0]+line(j)+"    /    %d s"%ceili(j.left),Vector2(h.view.x*.5,y+26),18,"bfe9c0")
		var tint="88efff" if i==0 else "bfe9c0"
		if not j.seen:
			# No waypoint. The flare shows a direction, the readout only the distance.
			var gap=p.distance_to(j.pos)
			h.label(["COLD","WARM","HOT"][int(gap<22.)+int(gap<12.)],Vector2(h.view.x*.5,y+(28 if list.size()<2 else 54)),20,["8fc7e8","f0c060","ff7a45"][int(gap<22.)+int(gap<12.)])
			if fmod(j.age,5.)<1.1:h.waypoint(j.pos,"FLARE","ff8a5c")
		elif j.goal!=BOSS and j.pos.distance_to(p)>2.:h.waypoint(j.pos,"",tint)
		if j.goal in [FREE,WALK] and not opt(j,"fleet") or j.id==69:
			for f in j.folk:
				if f[1]<=0. or f[2]==1 or f[1]>=100.:continue
				var at=g.screen(f[0],2.3)
				h.rect(at-Vector2(18,2),36,4,"171614")
				h.rect(at-Vector2(18,2),36*f[1]*.01,4,"88efff")
