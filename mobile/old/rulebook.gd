extends RefCounted
# Pick up to three operation rules for one expedition. The first stays in
# Main.condition and the others in Interface.mods, so older code and older
# records that know a single rule keep working.
const Post=preload("res://old/post.gd")
const Rules=preload("res://old/protocols.gd")

static func chosen(g):
	return ([g.condition] if g.condition else [])+g.desk.mods.filter(func(i):return i!=g.condition)

static func store(g,ids):
	g.condition=ids[0] if ids else 0
	g.desk.mods=ids.slice(1)

static func choose(g,desk,a):
	if g.state!="mods":return false
	if a=="modclear":
		store(g,[])
		desk.message=""
		return true
	if not a.begins_with("mod_"):return false
	var id=int(a.trim_prefix("mod_"))
	var ids=chosen(g)
	if id<1 or id>=Rules.NAMES.size():return true
	desk.rule=id
	desk.message=""
	if id in ids:
		ids.erase(id)
		store(g,ids)
		return true
	var foe=Rules.clash(ids,id)
	var vi=g.language==1
	if not Rules.unlocked(g.account,id):desk.message=("CẦN NGUY HIỂM %d" if vi else "REQUIRES DANGER %d")%(Rules.RATING[id]-2)
	elif foe:desk.message=("KHÔNG ĐI CÙNG    /    " if vi else "DOES NOT MIX WITH    /    ")+(g.hud.Locale.vi(Rules.NAMES[foe]) if vi else Rules.NAMES[foe])
	elif ids.size()>=Rules.MOST:desk.message="TỐI ĐA %d LUẬT"%Rules.MOST if vi else "%d RULES AT MOST"%Rules.MOST
	else:store(g,ids+[id])
	return true

static func summary(g):
	var ids=chosen(g)
	if not ids:return Rules.NAMES[0]
	return Rules.NAMES[ids[0]]+("    +%d"%(ids.size()-1) if ids.size()>1 else "")

static func render(h,c,desk):
	var g=h.game
	var ids=chosen(g)
	var vi=g.language==1
	var pay=Rules.weight(ids)*10
	Post.purse(h,c,[["credit","+%d%%"%pay]])
	for id in range(1,Rules.NAMES.size()):
		var i=id-1
		var p=c+Vector2(-526+353*(i%3),-236+58*(i/3))
		var on=id in ids
		var open=Rules.unlocked(g.account,id)
		var blocked=not on and Rules.clash(ids,id)>0
		var tint=Post.slab(h,p,345,54,"mod_%d"%id,false,on,not open or blocked)
		if on:Post.tick(h,p+Vector2(28,26),h.LIME)
		elif not open:Post.icon(h,p+Vector2(28,27),"lock",.9)
		h.fit(h.caps(Rules.NAMES[id]),p+Vector2(52,26),282,21,tint,0,0)
	var shown=desk.rule if desk.rule>0 else (ids[0] if ids else 0)
	if shown or desk.message:
		var p=c+Vector2(-526,176)
		if desk.message:h.fit(desk.message,p+Vector2(526,34),1040,23,Post.RED,.5,0)
		else:h.fit((h.Locale.vi(Rules.DETAILS[shown]) if vi else Rules.DETAILS[shown])+"   +%d%%"%(Rules.RATING[shown]*10),p+Vector2(526,34),1040,23,Post.PEN,.5,0)
	if ids:Post.key(h,c+Vector2(250,248),276,"BỎ HẾT" if vi else "CLEAR ALL","modclear",false,58)
