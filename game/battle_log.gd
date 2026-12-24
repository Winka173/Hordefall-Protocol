extends RefCounted
# Bounded local counters. No per-shot history, files or network requests.
var data={"casualties":0,"zones":[0.,0.,0.,0.],"waves":[0.,0.,0.,0.],"boss":[0.,0.,0.,0.],"pop":[0,0],"seen":{},"kills":{},"outcomes":{},"incoming":{},"injuries":{},"contact":{},"sources":{},"frames":0,"slow":0,"longest":0.}

func restore(record):
	data.merge(record.get("review",{}).duplicate(true),true)

func add(field,id,value=1):
	var totals=data[field]
	totals[id]=totals.get(id,0)+value

func sample(g,dt):
	if dt<=0.:return
	data.frames+=1
	if dt>.034:data.slow+=1
	data.longest=maxf(data.longest,dt)

func tick(g,dt):
	data.pop[0]=maxi(data.pop[0],g.enemies.size())
	data.pop[1]=maxi(data.pop[1],g.op.team.units.size())
	if g.op.s.endless or g.room<0 or g.room>3:return
	data.zones[g.room]+=dt
	if g.expedition.phase==4:data.waves[g.room]+=dt
	if g.expedition.phase==5:data.boss[g.room]+=dt

static func render(h,c,r):
	if not r.has("review"):
		h.label("NO COMBAT LOG",c+Vector2(0,105),23)
		return
	var d=r.review
	var x=[-299,5,196,380]
	for i in 4:
		h.label(["SECTOR","ZONE TIME","HORDE","ALPHA"][i],c+Vector2(x[i],10),18,h.GOLD)
	for j in mini(4,r.zones.size()):
		var y=36+j*25
		h.label(h.game.op.C.MAPS[r.zones[j]][0],c+Vector2(x[0],y),20,h.PAPER)
		for i in 3:
			var time=roundi([d.zones,d.waves,d.boss][i][j])
			h.label("%d:%02d"%[time/60,time%60],c+Vector2(x[i+1],y),20,h.PAPER if i==0 else h.LIME)
	var results=d.outcomes
	var events="SỰ KIỆN   /   %d XONG   /   %d MỘT PHẦN   /   %d THẤT BẠI   /   %d BỎ QUA" if h.game.language==1 else "EVENTS   /   %d OK   /   %d PARTIAL   /   %d FAILED   /   %d SKIPPED"
	h.label(events%[results.get("success",0),results.get("partial",0),results.get("failed",0),results.get("skipped",0)],c+Vector2(0,141),20)
	var peak="CAO NHẤT   /   %d ĐỊCH    •    %d ĐỒNG ĐỘI     /     MẤT %d HP     /     %d HÒM" if h.game.language==1 else "PEAK   /   %d HOSTILES    •    %d ALLIES     /     %d HP LOST     /     %d BOXES"
	h.label(peak%[d.pop[0],d.pop[1],r.get("damage_taken",0),r.get("caches",0)],c+Vector2(0,168),20,h.GOLD)
	if d.has("unpaid"):
		var report="ĐỊCH KHÔNG THƯỞNG   %d     /     MẤT   %d ĐỒNG ĐỘI     /     YỂM TRỢ   %d LẦN" if h.game.language==1 else "NO-REWARD KILLS   %d     /     ALLIES LOST   %d     /     SUPPORT CALLS   %d"
		h.label(report%[d.unpaid,d.get("casualties",0),r.get("support",0)],c+Vector2(0,195),19,"abdaef")
	var best="—"
	var high=0
	for key in d.sources:
		if d.sources[key]>high:
			best=key
			high=d.sources[key]
	h.label("ALPHA DMG   /   "+best+"   ×"+str(high)+"      /      "+h.game.op.Focus.TITLES[r.get("preference",0)],c+Vector2(0,222),19,h.LIME)
