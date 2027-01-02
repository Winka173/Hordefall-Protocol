extends RefCounted
# What each Alpha does that no other does, written as a list of blows on a
# clock. A blow is a star, a cut (wedges around a point, or all but a wedge), a
# lane, a grave, or a move of the body without harm. alpha_signs.gd draws the
# warning, plays the blow and keeps the way out. Everything here is plain data.
const OWN={0:"plough",1:"cell",2:"cleaver",3:"topple",4:"recall",5:"press",6:"freight",7:"verdict",8:"fuse",9:"hunt",
	10:"miasma",11:"whiteout",12:"sump",13:"loop",14:"clap",15:"charges",16:"clutch",17:"leech",18:"inhale",19:"loom",
	20:"scourge",21:"drift",22:"limb",23:"crossing",24:"feint",25:"tunnel",26:"shred",27:"shades",28:"images",29:"hound",
	30:"crescendo",31:"crossfire",32:"march",33:"raze",34:"ward",36:"heads",37:"rise",38:"roots",39:"omega"}
# pose, cue, its pitch, what breaks it, matter, harm, reach, needs an open line, recovery
enum {POSE,CUE,PITCH,WEAK,MATTER,HARM,REACH,LINE,REST}
const ROW={
	"plough":["shove","scrape",.6,"cold","earth",20,9.,true,1.5],
	"cell":["smash","metal",.6,"cold","metal",19,10.5,false,1.4],
	"cleaver":["throw","scrape",1.2,"cold","metal",20,8.4,true,1.5],
	"topple":["fall","bear_roar",.7,"cold","earth",28,6.8,true,3.],
	"recall":["pull","crack_ice",.7,"cold","bone",18,9.,false,1.6],
	"press":["clap","scrape",.5,"shock","earth",21,10.5,false,1.5],
	"freight":["run","howl",.7,"shock","earth",24,10.5,false,1.6],
	"verdict":["smash","scrape",.8,"cold","metal",32,7.2,true,2.8],
	"fuse":["throw","gurgle",.8,"fire","fire",18,8.5,true,1.6],
	"hunt":["sky","shock",.7,"cold","shock",15,10.5,false,1.5],
	"miasma":["roar","maw_inhale",.8,"cold","acid",17,6.2,false,1.6],
	"whiteout":["roar","crack_ice",.6,"fire","ice",20,7.2,false,1.8],
	"sump":["smash","gurgle",.9,"cold","acid",15,10.5,false,1.4],
	"loop":["run","howl",1.1,"cold","fire",19,9.5,false,1.6],
	"clap":["clap","shock",.6,"cold","shock",21,5.,false,1.6],
	"charges":["throw","rattle",.8,"cold","boom",22,10.5,false,1.5],
	"clutch":["birth","squish",.7,"fire","flesh",14,10.,false,1.4],
	"leech":["throw","spider_hiss",.8,"fire","blood",9,7.6,true,1.6],
	"inhale":["gape","maw_inhale",.7,"cold","blood",24,7.8,true,1.8],
	"loom":["pull","spider_web",.7,"fire","flesh",18,10.5,false,1.5],
	"scourge":["whip","snarl",1.1,"cold","blood",15,6.6,true,1.5],
	"drift":["roar","maw_inhale",1.1,"fire","acid",9,10.5,false,1.2],
	"limb":["throw","gore_tear",.8,"fire","flesh",17,9.,true,1.2],
	"crossing":["point","voice_mutant",.8,"shock","flesh",17,10.,false,1.4],
	"feint":["run","snarl",.9,"shock","claw",20,9.,false,1.5],
	"tunnel":["dig","scrape",.5,"cold","earth",20,10.,false,1.5],
	"shred":["whip","snarl",1.3,"shock","claw",17,9.,false,1.7],
	"shades":["hug","pw_ghost",.7,"shock","dark",19,9.5,false,1.4],
	"images":["hug","pw_tech",.8,"shock","dark",18,9.5,false,1.4],
	"hound":["run","bear_roar",.9,"cold","claw",20,10.5,false,2.5],
	"crescendo":["roar","howl",1.2,"cold","air",18,6.2,false,1.6],
	"crossfire":["point","alarm",1.2,"shock","flesh",15,10.,false,1.4],
	"march":["smash","thud",.6,"cold","earth",21,8.5,true,1.6],
	"raze":["point","far_horn",.9,"shock","boom",22,10.5,false,1.5],
	"ward":["clap","metal",.7,"cold","metal",14,10.,false,1.2],
	"heads":["whip","bear_roar",1.1,"cold","blood",19,5.,false,1.5],
	"rise":["roar","rasp0",.6,"fire","flesh",15,10.,false,1.4],
	"roots":["pull","spider_web",.5,"fire","flesh",17,10.5,false,1.4],
	"omega":["clap","re_overload",.7,"shock","shock",20,6.4,false,1.8]}
# Seconds a sequence is stretched by, one for each phase: a hurt Alpha hurries.
const FAST=[1.08,1.,.92]

static func has(move):return ROW.has(move)
static func user(move):return OWN.find_key(move)

static func reach(g,p,dir,length):return p+dir*maxf(.6,g.shot_limit(p,dir,length)-.4)
# A point off to the side, null when something solid lies between.
static func beside(g,q,v):
	if v.length()<.05:return q
	return null if g.shot_limit(q,v.normalized(),v.length())<v.length()-.05 else q+v

static func add(s,kind,x,more):
	var b={"k":kind,"t":s.now+x,"w":x,"done":false}
	b.merge(more,true)
	s.blows.append(b)
	return b
static func star(s,x,p,r,more={}):
	more.merge({"p":p,"r":r})
	return add(s,"star",x,more)
static func cut(s,x,p,r,parts,more={}):
	more.merge({"p":p,"r":r,"parts":parts})
	return add(s,"cut",x,more)
static func lane(s,x,from,to,more={}):
	if from.distance_to(to)<1.:return null
	more.merge({"from":from,"to":to,"run":.5})
	return add(s,"lane",x,more)
# The body goes there without striking: a jump, or a blink when it takes no time.
static func shift(s,x,p,blink=false):return add(s,"hop",x,{"p":p,"blink":blink})

# Two ends of a lane through c along way.
static func across(g,s,x,c,way,half,more={}):
	if c==null:return null
	return lane(s,x,reach(g,c,-way,half),reach(g,c,way,half),more)

static func build(g,z,s,step):
	var p=g.flat(z)
	var q=g.flat(g.player) if step else s.q
	if q.distance_to(p)>.15 and s.key not in ["loop","shred","topple","tunnel"]:s.aim=(q-p).angle()
	var dir=Vector2.from_angle(s.aim)
	var side=dir.orthogonal()
	var f=s.f
	var k=FAST[f]
	var turn=1. if s.seed%2 else -1.
	match s.key:
		# A wall of torn earth with one gap. The gap changes sides.
		"plough":
			var gap=2+int(turn)*(1 if step%2 else -1)
			for i in 5:
				if i==gap:continue
				var from=beside(g,p+dir*.5,side*(i-2)*1.72)
				if from!=null:lane(s,1.5 if step==0 else 1.4,from,reach(g,from,dir,8.6),{"run":.6,"heavy":60.,"leave":"slab" if f>1 and step==f and i in [0,4] else ""})
			if step<f:s.steps=[s.now+1.3]
		# Three gratings fall around the player. The open side faces the Warden.
		"cell":
			for v in [[dir*2.35,side],[side*2.4,dir],[-side*2.4,dir]]:
				var c=q+v[0]
				lane(s,1.45,c-v[1]*2.3,c+v[1]*2.3,{"run":.14,"bar":true})
			star(s,2.95,q,1.5 if f else 2.2,{"w":1.6,"heavy":60.})
			if f:lane(s,2.95,p,reach(g,p,dir,p.distance_to(q)+1.3),{"run":.4,"w":1.6,"body":true})
		# Out in a line, home over the place where the player stands by then.
		"cleaver":
			if step==0:
				s.ends=[]
				for turned in [[0.],[-.26,.26],[-.42,0.,.42]][f]:
					var to=reach(g,p,dir.rotated(turned),8.6)
					lane(s,1.4,p,to,{"run":.55,"prop":"cleaver"})
					s.ends.append(to)
				s.steps=[1.5]
			else:
				for i in s.ends.size():
					var e=s.ends[i]
					if i==0 and e.distance_to(q)>1.4 and q.distance_to(p)>1.4:
						lane(s,1.1,e,q,{"run":.4,"prop":"cleaver"})
						lane(s,1.5,q,p,{"run":.36,"prop":"cleaver"})
					else:lane(s,1.35,e,p,{"run":.55,"prop":"cleaver"})
		# The whole giant falls over, then rolls to one side. It lies open after that.
		"topple":
			for off in [-1.5,0.,1.5]:
				var from=beside(g,p+dir*.6,side*off)
				if from!=null:lane(s,2.*k,from,reach(g,from,dir,6.6),{"run":.2,"heavy":190.})
			for way in [[],[turn],[turn,-turn]][f]:
				for off in [3.2,4.8]:
					var from=beside(g,p+dir*.6,side*off*way)
					if from!=null:lane(s,2.*k+1.05+.16*float(off>4.),from,reach(g,from,dir,6.),{"run":.2,"w":1.4,"heavy":90.})
		# Ribs planted behind the player fly home. A broken one stays away.
		"recall":
			if step==0:
				s.ends=[]
				var n=3+f
				for i in n:
					# One stands straight behind the player, so there is always one to dodge.
					var c=g.resolve(q+dir.rotated([0.,-1.,1.,-1.75,1.75][i]*(.85 if n>3 else 1.))*3.1,.6)
					star(s,1.35,c,1.05,{"prop":"rib","leave":"bone","life":9.})
					s.ends.append(c)
				s.steps=[1.45]
			else:
				for i in s.ends.size():lane(s,1.3+.2*i,s.ends[i],p,{"run":.5,"prop":"rib","need":[s.ends[i]],"take":true})
		# Closes from both sides. The end of the corridor stays open.
		"press":
			var way=dir if step==0 else side
			for row in [[3.5,1.45],[1.85,1.45+.6*k],[0.,1.45+1.2*k]]:
				if step and row[0]>3.:continue
				for one in ([0.] if row[0]==0. else [row[0],-row[0]]):
					across(g,s,row[1]-(.35 if step else 0.),beside(g,q,way.orthogonal()*one),way,4.6,{"run":.26,"heavy":70.})
			if step==0 and f>1:s.steps=[2.8]
		# Does not stop until something solid does it.
		"freight":
			var way=dir
			var to=p+way*maxf(.6,g.shot_limit(p,way,13.)-.75)
			lane(s,1.5 if step==0 else 1.15,p,to,{"run":.75 if step==0 else .55,"body":true,"heavy":170.,"wall":p.distance_to(to)<12.})
			if step<=f:s.steps=[s.now+(1.6 if step==0 else 1.25)]
		# The line follows the player, then it locks.
		"verdict":
			if step==0:
				lane(s,2.1,p,reach(g,p,dir,7.4),{"run":.1,"track":1.1,"heavy":130.})
				s.steps=[[],[1.05],[1.05,2.2]][f]
			elif step==1:across(g,s,2.1-s.now,q,side,3.8,{"run":.1})
			else:
				var tip=s.blows[0].to
				for one in [-.62,.62]:lane(s,1.,tip,reach(g,tip,Vector2.from_angle((tip-p).angle()+one),4.2),{"run":.2})
		# A trail of fuel runs to the player, forks and burns from his end.
		"fuse":
			var fork=reach(g,p,dir,p.distance_to(q)+.4)
			lane(s,1.6,p,fork,{"run":.9,"burn":3.4,"oil":true})
			for one in [[-.8,.8],[-1.1,0.,1.1],[-1.7,-.6,.6,1.7]][f]:lane(s,2.3,fork,reach(g,fork,dir.rotated(one),4.6),{"run":.5,"burn":3.4,"oil":true})
		# Lightning falls where the player stands. Running on is the answer.
		"hunt":
			star(s,1.4 if step==0 else 1.08,q,1.75,{"sky":true})
			if f>1 and step and g.walking.length()>.4:star(s,1.3,g.resolve(q+g.walking.limit_length(1.)*3.6,.4),1.5,{"sky":true})
			if step<4+f:s.steps=[s.now+.62*k]
		# One slice of clean air. Everything else around it is poison.
		"miasma":
			var gap=s.aim+turn*(1. if step%2==0 else -1.)
			cut(s,1.95 if step==0 else 1.6,p,6.6,[[gap+PI,TAU-1.2]],{"spill":step==f})
			if step<f:s.steps=[s.now+2.]
		# Pillars of ice rise. Behind one of them the storm does not reach.
		"whiteout":
			if step==0:
				s.ends=[]
				for v in [side*2.3,-side*2.3,dir*2.5].slice(0,2+int(f>0)):
					var c=g.resolve(q+v,.6)
					star(s,1.35,c,1.,{"leave":"ice","life":12.,"rise":true})
					s.ends.append(c)
				s.steps=[1.4]
			elif step==1:
				cut(s,1.9,p,8.,[[0.,TAU+.2]],{"veil":true})
				if f:s.steps=[s.now+1.95]
			else:
				# The shelter comes down next.
				for c in s.ends.slice(0,1+f):star(s,1.1,c,1.9,{"prop":"icicle","sky":true,"heavy":90.})
		# The ground gives way like a chessboard, first one colour, then the other.
		"sump":
			for j in 2+int(f>0):
				for x in 3:
					for y in 3:
						if (x+y)%2!=j%2:continue
						var c=beside(g,q,dir*(x-1)*2.5+side*(y-1)*2.5)
						if c!=null:star(s,1.45+1.05*k*j,c,1.45,{"w":1.45,"tint":true})
		# It runs around the player and closes a square of fire, one side last.
		"loop":
			var from=p
			for i in 4+int(f>1):
				var to=g.resolve(q+dir.rotated(PI+PI*.25+turn*i*PI*.5)*3.3,.6)
				to=from+from.direction_to(to)*maxf(.6,g.shot_limit(from,from.direction_to(to),from.distance_to(to)+.3)-.3)
				# Three sides burn. It only runs through the fourth, that one stays a way out.
				var side_=lane(s,1.45+.52*k*i,from,to,{"run":.45,"body":true})
				if i<4 and side_!=null:side_.burn=3.2
				from=to
			star(s,1.45+.52*k*(3+int(f>1))+1.05,q,2.4,{"hop":true,"w":1.5,"heavy":70.})
		# Left hand, right hand: half of the ground each time.
		"clap":
			for j in 2+f:cut(s,1.5+1.08*k*j,p,5.6,[[s.aim+turn*.85+(PI if j%2 else 0.),PI+.06]],{"w":1.5})
		# Charges go off one after the other. A fresh crater is the safe place.
		"charges":
			for i in 4+f:
				var c=beside(g,q,dir.rotated(turn*TAU*i/(4.+f)+.6)*2.6)
				if c!=null:star(s,1.55+.6*k*i,c,2.2,{"w":1.55,"prop":"canister","stand":true,"pop":true,"heavy":60.})
			star(s,1.55+.6*k*(4+f),q,2.3,{"w":1.55,"prop":"canister","stand":true,"pop":true})
		# Eggs that hatch unless somebody comes for them.
		"clutch":
			for i in 3+int(f>0)+int(f>1):
				var c=g.resolve(q+dir.rotated(TAU*i/(3.+int(f>0)+int(f>1))+.9)*(3.+.5*(i%2)),.4)
				star(s,1.4+.12*i,c,1.05,{"prop":"egg","thing":"egg"})
		# A tendril that holds on. Distance or a wall tears it.
		"leech":lane(s,1.4,p,reach(g,p,dir,minf(8.,p.distance_to(q)+1.6)),{"run":.4,"tie":true})
		# Draws everything in, then bites what is near.
		"inhale":
			s.pull=[.5,2.65]
			star(s,2.7,p+dir*1.4,2.4,{"heavy":60.,"feed":true})
			if f:cut(s,2.7,p,4.4,[[s.aim,1.15]])
		# Pillars around the player, strands between them. Fire burns the strands.
		"loom":
			var n=3+int(f>0)
			s.ends=[]
			for i in n:
				var c=g.resolve(q+dir.rotated(TAU*i/n+.5)*3.,.6)
				star(s,1.4,c,1.,{"leave":"flesh","life":7.,"rise":true})
				s.ends.append(c)
			# The strands show once the pillars stand.
			for i in n:lane(s,2.95,s.ends[i],s.ends[(i+1)%n],{"run":.3,"need":[s.ends[i],s.ends[(i+1)%n]],"web":true,"strand":true,"w":1.45})
			if f>1:
				for i in 2:lane(s,3.4,s.ends[i],s.ends[i+2],{"run":.3,"need":[s.ends[i],s.ends[i+2]],"web":true,"strand":true,"w":1.5})
			star(s,4.1,q,1.9,{"need":[s.ends[0]],"w":1.4})
		# Lash after lash, each at the place where the player is now.
		"scourge":
			lane(s,1.4 if step==0 else 1.08,p,reach(g,p,dir,6.8),{"run":.14,"lash":true})
			if step<2+f:s.steps=[s.now+.66*k]
		# A cloud that follows. It burns.
		"drift":
			s.until=1.6
			if step==0:s.steps=[1.45]
			else:s.release=[["cloud",1+f]]
		# Throws its own arm, which goes on fighting alone.
		"limb":star(s,1.45,g.resolve(q+dir*.4,.4),1.5,{"prop":"arm","thing":"arm"})
		# Its brood runs through in rows, left and right by turns.
		"crossing":
			var n=3+f
			for i in n:
				var c=beside(g,q,dir*(i-(n-1)*.5)*1.95)
				across(g,s,1.55+.58*k*i,c,side*(1. if (i%2==0)==(turn>0.) else -1.),6.,{"run":.75,"prop":"crawler","w":1.55+.2*i})
		# Jumps past the player first. The rush comes from there.
		"feint":
			if step%2==0:
				var c=reach(g,q,side*turn*(1. if step%4==0 else -1.),3.6)
				star(s,1.4 if step==0 else 1.,c,1.15,{"hop":true})
				s.steps=[s.now+(1.45 if step==0 else 1.05)]
			else:
				lane(s,1.05,p,reach(g,p,dir,7.4),{"run":.36,"body":true})
				if step/2<f:s.steps=[s.now+1.12]
		# Under the ground it bends after the player, leg by leg.
		"tunnel":
			var tip=p if step==0 else s.tip
			var way=tip.direction_to(q) if tip.distance_to(q)>.3 else dir
			s.aim=way.angle()
			if step<3+f:
				var to=reach(g,tip,way,clampf(tip.distance_to(q)+1.1,2.6,5.2))
				lane(s,1.45 if step==0 else 1.25,tip,to,{"run":.5,"body":true,"under":true})
				s.tip=to
				s.steps=[s.now+(1.3 if step==0 else 1.1)]
			else:star(s,1.12,g.resolve(q,.5),2.2,{"hop":true,"under":true,"heavy":80.})
		# Five cuts draw a star. The first goes through the player, the heart is a step away.
		"shred":
			var spots=[]
			var way=dir.rotated(.35*turn)
			var heart=q+way.orthogonal()*turn*1.27
			var tip=q-way*3.9-heart
			var arc=tip.angle_to(q+way*3.9-heart)
			for i in 6:spots.append(g.resolve(heart+tip.rotated(arc*i),.5))
			shift(s,1.05,spots[0])
			for i in 3+f:lane(s,1.5+.42*k*i,spots[i],spots[i+1],{"run":.28,"body":true})
		# The light goes. Three of them meet where the player stood.
		"shades":
			for i in 3:
				var way=dir.rotated(TAU*i/3.+(PI/3. if step%2 else 0.)+.35*turn)
				var from=reach(g,q,way,5.4)
				lane(s,1.65 if step==0 else 1.3,from,q-way*.8,{"run":.5,"prop":"" if i==0 else "shade","body":i==0,"from_body":false})
				if i==0:shift(s,.45,from,true)
			if step<f:s.steps=[s.now+1.75]
		# Copies run around the player: stand still. Then it falls in the middle: go.
		"images":
			if step%2==0:
				var spots=[]
				for i in 3:spots.append(g.resolve(q+dir.rotated(TAU*i/3.+.4)*4.4,.5))
				shift(s,.4,spots[0],true)
				for i in 3:lane(s,1.55 if step==0 else 1.25,spots[i],spots[(i+1)%3],{"run":.42,"prop":"image" if i else "","body":i==0})
				s.home=q
				s.steps=[s.now+(1.6 if step==0 else 1.3)]
			else:
				star(s,1.15,s.home,2.3,{"hop":true})
				if step/2<f:s.steps=[s.now+1.25]
		# Never stops coming.
		"hound":
			s.until=5.+.6*f
			s.left=2+f
		# First what is in front, then everything else.
		"crescendo":
			for j in 2+f:cut(s,1.5+1.2*k*j,p,6.5,[[s.aim+(PI if j%2 else 0.),(TAU-1.5) if j%2 else 1.6]],{"w":1.5})
		# Its pods and its people fire on one mark.
		"crossfire":
			if step==0:
				for i in 2+int(f>1):
					var c=g.resolve(q+[side*3.7,-side*3.7,dir*3.9][i],.4)
					star(s,1.35,c,.95,{"prop":"pod","thing":"pod"})
				s.steps=[1.45]
			else:
				s.volley=true
				if step<=f:s.steps=[s.now+1.5]
		# Row after row in front of its feet, and it walks behind them.
		"march":
			for i in 5+f:
				var c=beside(g,p,dir*(1.5+1.7*i))
				across(g,s,1.45+.44*k*i,c,side*(1. if i%2 else -1.),2.5 if f<2 else 3.1,{"run":.13,"w":1.6,"heavy":40.,"walk":p+dir*1.7*i*.8})
		# Shells for everything the player could hide behind.
		"raze":
			var spots=cover(g,q,3+f)
			for i in spots.size():star(s,1.55+.5*k*i,spots[i],2.1,{"prop":"rock","sky":true,"heavy":240.,"w":1.6})
		# Ties itself to one of its own. While that one lives, it hardly bleeds.
		"ward":
			cut(s,1.5,p,3.3,[[s.aim,2.3]],{"push":2.2})
			if step==0:s.steps=[1.4]
			else:s.release=[["ward",1]]
		# Four heads bite around it in turn.
		"heads":
			var list=[[0],[1],[2],[3]] if f<2 else [[0,2],[1,3],[0,2]]
			for j in list.size():
				var parts=list[j].map(func(i):return [s.aim+turn*(-1. if f==1 else 1.)*i*PI*.5,1.5])
				cut(s,1.5+(.62 if f<2 else 1.05)*k*j,p,4.9,parts,{"w":1.5,"fx":["blood","fire","bone","acid"][list[j][0]]})
		# The dead near it get up again.
		"rise":
			cut(s,1.5,p,3.1,[[0.,TAU+.2]])
			for c in graves(g,p,2+f):add(s,"grave",2.1,{"p":c})
		# Roots tear the ground into squares, then the lines between.
		"roots":
			var way=dir.rotated(PI*.25*(step/2))
			if step%2==0:
				s.home=q
				for one in [-1.85,1.85]:
					across(g,s,1.5 if step==0 else 1.2,beside(g,q,way.orthogonal()*one),way,4.8,{"run":.32,"web":true,"root":true})
					across(g,s,1.5 if step==0 else 1.2,beside(g,q,way*one),way.orthogonal(),4.8,{"run":.32,"web":true,"root":true})
				s.steps=[s.now+(1.55 if step==0 else 1.25)]
			else:
				across(g,s,1.15,s.home,way,4.8,{"run":.32,"web":true,"root":true})
				across(g,s,1.15,s.home,way.orthogonal(),4.8,{"run":.32,"web":true,"root":true})
				if step/2<mini(1,f):s.steps=[s.now+1.2]
		# The one safe slice wanders around it, beat after beat.
		"omega":
			for j in 3+f:
				var gap=s.aim+turn*(.85+.9*j)
				cut(s,1.9+1.4*k*j,p,6.8,[[gap+PI,TAU-1.1]],{"w":1.9 if j==0 else 1.4,"fx":"fire" if j%2 else "shock"})

# Solid things near the player that would hide him, then open spots.
static func cover(g,q,n):
	var out=[]
	for t in g.arena.wreckage.targets:
		if not t.intact or t.pos.distance_to(q)>16.:continue
		for w in t.bounds:
			if t.hp[w[4]]<=0.:continue
			var c=q+(w[0]-q).limit_length(maxf(0.,w[0].distance_to(q)-w[2].length()*.5))
			if c.distance_to(q)<5.6:out.append(c)
	for w in g.op.threat.alpha.moves.wrecks:
		if w.solid and w.p.distance_to(q)<6.:out.append(w.p)
	out.sort_custom(func(a,b):return a.distance_squared_to(q)<b.distance_squared_to(q))
	var far=[]
	for c in out:
		if far.size()<n-1 and far.all(func(o):return o.distance_to(c)>2.4):far.append(c)
	var i=0
	while far.size()<n and i<8:
		var c=g.resolve(q+Vector2.from_angle(i*2.4+q.x)*(0. if i==0 else 2.9),.4)
		if far.all(func(o):return o.distance_to(c)>2.):far.append(c)
		i+=1
	return far

# Bodies that lie still nearby. Where there are none the soil gives some up.
static func graves(g,p,n):
	var out=[]
	for z in g.fallen:
		if is_instance_valid(z) and z.visible and z.kind!=7 and z.kind!=8 and g.flat(z).distance_to(p)<9. and out.size()<n:out.append(g.flat(z))
	var i=0
	while out.size()<n and i<9:
		var c=g.resolve(p+Vector2.from_angle(i*2.4+p.y)*(3.4+.3*i),.5)
		if c.distance_to(g.flat(g.player))>1.8 and out.all(func(o):return o.distance_to(c)>1.5):out.append(c)
		i+=1
	return out
