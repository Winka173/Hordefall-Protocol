extends "landmarks.gd"
# Can squad mates and foes walk to the back of every house of Black Pine? Floods
# each house on the navigation grid over many seeds (QA_COUNT) and prints, for a
# site that fails, the small shift that joins it on every seed.
func flood(b,shift,spots):
	var size=b[4].footprint*Vector2(3.1,3.1)
	var solid=[]
	for w in g.arena.walls:
		if w[0].distance_to(b[0])>12.:continue
		var q=(w[0]-b[0]).rotated(b[3]).abs()
		solid.append([w[0]+shift if q.x<size.x and q.y<size.y else w[0],w[1],w[2]+Vector2.ONE*.415])
	var front=Vector2.DOWN.rotated(-b[3])
	var free=func(c):
		var p=g.nav_point(c)
		if p.distance_to(b[0])>9.:return false
		for w in solid:
			var d=(p-w[0]).rotated(w[1]).abs()
			if d.x<w[2].x and d.y<w[2].y:return false
		return true
	var home=g.nav_cell(b[0]+shift+front*5.4)
	var seen={}
	var todo=[]
	for x in range(-2,3):
		for y in range(-2,3):
			var c=home+Vector2i(x,y)
			if free.call(c):
				seen[c]=true
				todo.append(c)
	while todo:
		var c=todo.pop_back()
		for d in g.NEIGHBORS:
			var n=c+d
			if seen.has(n) or not free.call(n):continue
			if d.x and d.y and (not free.call(c+Vector2i(d.x,0)) or not free.call(c+Vector2i(0,d.y))):continue
			seen[n]=true
			todo.append(n)
	var bad=0
	for p in spots:
		var ok=false
		for c in seen:
			if g.nav_point(c).distance_to(p+shift)<1.2:
				ok=true
				break
		bad+=int(not ok)
	return bad

func run():
	g.sound.settings(false,false)
	var count=int(OS.get_environment("QA_COUNT")) if OS.has_environment("QA_COUNT") else 12
	var tries=[Vector2.ZERO]
	for r in [.2,.4]:
		for i in 8:tries.append(Vector2.from_angle(i*TAU/8)*r)
	var sites={}
	var seen={}
	for k in count:
		g.chosen_seed=[53808,7292,190411,4415,9021][k] if k<5 else 1000+k*7919
		g.launching=true
		g.start(false,"expedition")
		g.choice("skip")
		visit(12)
		for b in g.story.district.buildings:
			# Boards are meant to be shot or blasted open first.
			if not b[4].has("address") or g.op.front.lots.blocked(b[4].address):continue
			var spots=[]
			for s in g.story.spots:
				if s.has("address") and s.pos.distance_to(b[0])<4.5:spots.append(s.pos)
			var key=b[0].snapped(Vector2.ONE*.1)
			if not sites.has(key):
				sites[key]=[]
				sites[key].resize(tries.size())
				sites[key].fill(0)
				seen[key]=[]
			for i in tries.size():
				var n=flood(b,tries[i],spots)
				sites[key][i]+=n
				if i==0 and n:seen[key].append([g.chosen_seed,b[4].address])
		print("seed ",g.chosen_seed)
	var bad=0
	for key in sites:
		if sites[key][0]==0:continue
		bad+=1
		var best=[]
		for i in tries.size():
			if sites[key][i]==0:best.append(tries[i].snapped(Vector2.ONE*.01))
		print("SITE ",key," fails ",seen[key]," shifts that work ",best," all ",sites[key])
	print("PINE HOUSES ","FAIL" if bad else "PASS"," sites ",sites.size())
	quit(int(bad>0))
