extends RefCounted
# What each class does with the gun combination. One sentence each, always on.
# Everything hooks into combo.gd, nothing here has a button or a meter.
#   0 fresh gun, stronger reactions     8 reactions heal the team
#   1 turrets share your element        9 low health, stronger element
#   2 drones share your shape          10 the risen carry what felled them
#   3 squad shares your element        11 reactions leave a pool
#   4 being hit bursts your element    12 dashing through foes passes it on
#   5 living parts one rank higher     13 current reaches one more
#   6 full health: the shape twice     14 one more part per region
#   7 grenades take the gun's element  15 a new element with every reload
const WAY=[
	["Reactions are 50% stronger for 3 s after changing guns","Vừa đổi súng xong, phản ứng mạnh hơn 50% trong 3 giây"],
	["Turrets fire the element of your gun","Ụ súng bắn cùng hệ với súng đang cầm"],
	["Drones fire the shape of your gun","Drone bắn cùng dạng với súng đang cầm"],
	["The squad fires the element of your gun","Đồng đội bắn cùng hệ với súng đang cầm"],
	["Being hit bursts your element around you","Bị đánh thì hệ của súng nổ ra xung quanh"],
	["Living parts work one rank higher","Bộ phận zombie mạnh hơn một bậc"],
	["Hits on healthy targets set off the shape twice","Bắn địch còn đầy máu, dạng của súng ra hai lần"],
	["Grenades take the element of your gun","Lựu đạn cùng hệ với súng đang cầm"],
	["Reactions heal you and your team","Phản ứng hồi máu cho cả đội"],
	["The lower your health, the stronger your element","Càng ít máu, hệ càng mạnh"],
	["The risen carry the element that felled them","Zombie sống lại mang hệ đã hạ nó"],
	["Reactions leave a pool on the ground","Phản ứng để lại vũng trên đất"],
	["Dashing through foes passes on your element","Lướt xuyên địch thì truyền hệ của súng"],
	["Shock always reaches one more","Điện luôn giật thêm một con"],
	["One more gun part in every region","Mỗi khu có thêm một món đồ gắn súng"],
	["Every reload brings a random element","Mỗi lần nạp đạn đổi sang một hệ ngẫu nhiên"]]
const FAMILY={1:0,2:1,3:2,10:3}

var fresh=0.
var rest=0.
var wild=-1
var passed={}

func job(g):return g.op.build.job if g.bag.on else -1

func clear():
	fresh=0.
	rest=0.
	wild=-1
	passed.clear()

func tick(g,dt):
	fresh=maxf(0.,fresh-dt)
	rest=maxf(0.,rest-dt)
	if job(g)!=12:return
	if g.dash_time<=0.:
		passed.clear()
		return
	var el=g.mix.elements(g.gun)
	if not el:return
	var p=g.flat(g.player)
	for z in g.enemies.duplicate():
		if passed.has(z.get_instance_id()) or p.distance_to(g.flat(z))>1.35:continue
		passed[z.get_instance_id()]=true
		g.mix.burst(g,g.flat(z),el[0][0],el[0][1],16.,.7,null,.7)
		g.mix.touch(g,z,el[0][0],el[0][1],g.dash_dir)

func drawn(g):
	if job(g)==0:fresh=3.

func reloaded(g):
	if job(g)!=15:return
	var last=wild
	while wild==last:wild=randi()%4

func heat(g):
	if job(g)!=9:return 1.
	return 1.+.6*clampf(1.-g.player.health/g.max_health(),0.,1.)

func reaction(g):return 1.5 if fresh>0. and job(g)==0 else 1.

# After any reaction at p.
func reacted(g,p,key,sup):
	match job(g):
		8:
			g.heal(2.)
			for u in g.op.team.units:u.hp=minf(u.maxhp,u.hp+6.)
		11:
			# The stronger half of the pair stays on the ground.
			var e=3 if key%4==3 else key/4
			g.mix.pool(g,e,p,p,1.35,3.2,sup)

func struck(g):
	if job(g)!=4 or rest>0.:return
	var el=g.mix.elements(g.gun)
	if not el:return
	rest=2.5
	g.mix.burst(g,g.flat(g.player),el[0][0],el[0][1],40.,1.2,null,1.3)

func grenade(g):
	if job(g)!=7:return -1
	var el=g.mix.elements(g.gun)
	return el[0][0] if el else -1

# The colour a friend's shots take from the gun, or "" when they take nothing.
const SHAPE="8fe3ff"
func tint(g,u):
	var j=job(g)
	if not FAMILY.has(j) or FAMILY[j]!=u.family:return ""
	if j==2:return SHAPE if g.mix.form>=0 else ""
	var e=u.get("el",-1)
	if j!=10:
		var el=g.mix.elements(g.gun)
		e=el[0][0] if el else -1
	return g.mix.look.TINT[e] if e>=0 else ""

# A friend's shot landed. Kept rare, so the gun in your own hands leads.
func ally(g,u,foe,dir):
	var j=job(g)
	if not FAMILY.has(j) or FAMILY[j]!=u.family or not is_instance_valid(foe) or foe.health<=0:return
	if u.get("kin",0.)>g.run_time_total:return
	var m=g.mix
	if j==2:
		if m.form<0:return
		u["kin"]=g.run_time_total+2.2
		var at=g.flat(foe)
		match m.form:
			m.BURST:m.burst(g,at,-1,false,20.,.6,foe,.8)
			m.SPREAD:m.spread(g,foe,-1,false,24.,.7)
			m.BOUNCE:
				# From one body to the next and the one after.
				var used={foe.get_instance_id():true}
				var from=foe
				for i in 2:
					var next=m.near(g,g.flat(from),5.6,used)
					if not next:break
					used[next.get_instance_id()]=true
					ray(g,g.flat(from),g.flat(next))
					m.strike(g,next,14.,g.flat(from).direction_to(g.flat(next)),false,"DRONE")
					from=next
			m.PIERCE:
				# Straight on through whoever stands behind.
				var far=g.shot_limit(at,dir,6.)
				ray(g,at,at+dir*far)
				var left=3
				for z in g.enemies.duplicate():
					var gap=g.flat(z)-at
					if left<=0:break
					if z==foe or z.health<=0 or gap.dot(dir)<0. or gap.dot(dir)>far or absf(gap.cross(dir))>.75:continue
					left-=1
					m.strike(g,z,16.,dir,false,"DRONE")
			_:
				# Three splinters fan out from the body that was hit.
				var used={foe.get_instance_id():true}
				for i in 3:
					var d=dir.rotated((i-1)*.6)
					var end=at+d*g.shot_limit(at,d,3.6)
					for z in g.enemies.duplicate():
						var gap=g.flat(z)-at
						if used.has(z.get_instance_id()) or z.health<=0 or gap.length()>4.2 or absf(d.angle_to(gap))>.42:continue
						used[z.get_instance_id()]=true
						end=g.flat(z)
						m.strike(g,z,13.,d,false,"DRONE")
						break
					ray(g,at,end)
		return
	var e=u.get("el",-1)
	var sup=false
	if j!=10:
		var el=m.elements(g.gun)
		if not el:return
		e=el[0][0]
		sup=el[0][1]
	if e<0:return
	u["kin"]=g.run_time_total+.9
	m.touch(g,foe,e,sup,dir)

func ray(g,a,b):g.beam(g.surface(a,1.),g.surface(b,1.),.05,SHAPE,.2)

# What the fallen was last touched by.
func mark(g,z):
	var m=g.mix.marks.get(z.get_instance_id())
	if m:
		var best=m.t.find(m.t.max())
		if m.t[best]>0.:return best
	if z.burning>0.:return 0
	if z.frozen>0.:return 1 if z.get_meta("jolt",false) else 2
	return 3 if z.poison>0. else -1
