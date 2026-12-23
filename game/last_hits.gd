extends RefCounted

const C=preload("res://catalog.gd")
const LIMIT=4
const WINDOW=12.
const RED="ff8060"
const MUTED="c7bca7"
const MOVES={
	"slam":"NỆN ĐẤT","wave":"SÓNG XUNG KÍCH","sweep":"QUÉT","execute":"KẾT LIỄU",
	"drain":"HÚT MÁU","bleed":"RẠCH","jam":"NHIỄU","freeze":"ĐÓNG BĂNG",
	"charge":"HÚC","rush":"LAO TỚI","leap":"NHẢY VỒ","ambush":"PHỤC KÍCH",
	"blink":"DỊCH CHUYỂN","burrow":"ĐÀO ĐẤT","bash":"ĐẬP","breach":"PHÁ VỠ",
	"siege":"CÔNG PHÁ","crush":"NGHIỀN","bolt":"TIA ĐIỆN","shock":"ĐIỆN GIẬT",
	"chain":"NỔ LIÊN HOÀN","fuel":"NHIÊN LIỆU","ignite":"CHÂM LỬA","inferno":"BIỂN LỬA",
	"acid":"AXIT","corrode":"ĂN MÒN","spore":"BÀO TỬ","plague":"DỊCH BỆNH",
	"frost":"BĂNG GIÁ","hail":"MƯA ĐÁ","fire":"LỬA","spores":"BÀO TỬ",
	"rupture":"NỨT ĐẤT","pull":"KÉO","impact":"VA ĐẬP","melee":"CẬN CHIẾN",
	"volley":"ĐẠN MÁU","emp":"EMP"
}
var hits=[]
var fatal={}

func reset(saved=[]):
	hits=saved.duplicate(true)
	fatal={}

func record(g,loss,reason,attacker,move):
	var now=g.run_time_total
	while hits and (hits.size()>=LIMIT or now-hits.back().time>WINDOW):hits.pop_back()
	hits.push_front({"time":now,"loss":loss,"reason":reason,"attacker":attacker,"move":move})
	# Capture before theft, automatic weapon changes or other end-of-tick effects.
	if g.player.health<=0:
		fatal={"hits":hits.duplicate(true),"weapon":g.gun,"parts":g.parts.duplicate(),"ranks":g.ranks.duplicate()}
	else:fatal={}

static func source_name(key):
	var id=key.get_slice(".",1)
	match key.get_slice(".",0):
		"enemy":return C.ENEMIES[int(id)][0]
		"boss":return C.BOSSES[int(id)][0]
		"mutant":return id
	return id

static func hp_text(value):
	return str(roundi(value)) if is_equal_approx(float(value),roundf(value)) else String.num(value,1)

static func elapsed_text(seconds):
	# Round ties identically across desktop and Android printf implementations.
	var tenths=roundi(seconds*10.)
	return "−%d.%d s"%[tenths/10,tenths%10]

static func killer_name(recap):
	var killer=recap.hits[0]
	return source_name(killer.attacker) if killer.attacker else killer.reason

static func results(h,c):
	var g=h.game
	var o=g.op
	var vi=g.language==1
	var r=g.last_hits.fatal
	var name=killer_name(r)
	var title="ĐÒN KẾT LIỄU" if vi else "KILLING BLOW"
	h.label(title,c-Vector2(0,226),19,RED)
	h.label(name,c-Vector2(0,186),43,h.PAPER)
	var clock="%d:%02d"%[int(g.run_time_total)/60,int(g.run_time_total)%60]
	var info="PHÒNG %d    /    HẠ %d    /    %d ĐIỂM" if vi else "ROOM %d    /    %d KILLS    /    %d PTS"
	var stats=info%[g.room+1,g.kills,g.score]
	var footer=("%d SÁT THƯƠNG    /    %d CHÍ MẠNG    /    %d VỤ NỔ" if vi else "%d DMG    /    %d CRIT    /    %d BLASTS")%[g.fx_field.stats.damage,g.fx_field.stats.crits,g.fx_field.stats.explosions]
	if o.enabled:
		info="%d KHU    /    HẠ %d    /    %d BOSS    /    %d SỰ KIỆN" if vi else "%d ZONES    /    %d KILLS    /    %d ALPHAS    /    %d EVENTS"
		stats=C.CLASSES[o.s.job].name+"    /    "+info%[o.s.cleared,g.kills,o.s.bosses,o.s.events]
		if o.s.endless:stats+=("    /    VÔ TẬN %ds" if vi else "    /    ENDLESS %ds")%int(o.s.overtime)
		footer=("+%d CR     /     TỔNG %d CR    •    %d MẪU" if vi else "+%d CR     /     TOTAL %d CR    •    %d SAMPLES")%[o.s.reward,g.account.credits,g.account.samples]
		if o.s.order:footer+="    /    HUÂN CHƯƠNG   +3 MẪU" if vi else "    /    FIELD CROSS   +3 SAMPLES"
	h.label(stats+"    /    "+clock+("    /    MÃ " if vi else "    /    SEED ")+str(g.run_seed),c-Vector2(0,140),21,h.GOLD)
	h.rect(c-Vector2(505,110),1010,2,"50443a")
	render(h,c+Vector2(-505,-80),r)
	h.rect(c+Vector2(-505,131),1010,2,"50443a")
	h.label(footer,c+Vector2(0,170),23,h.LIME)
	var w=430 if o.enabled else 296
	var start=c+Vector2(-w-12 if o.enabled else -w*1.5-24,220)
	g.desk.key(h,start,w,"NEW RUN","retry")
	g.desk.key(h,start+Vector2(w+24,0),w,"MAIN MENU","menu")
	if not o.enabled:g.desk.key(h,start+Vector2(2*w+48,0),w,"SETTINGS","options")

static func render(h,p,recap):
	var g=h.game
	var vi=g.language==1
	var rows=recap.hits
	var hp=0.
	for row in rows:hp+=row.loss
	var line="ĐÒN VỪA NHẬN" if vi else "RECENT HITS"
	h.label(line,p+Vector2(0,0),21,h.GOLD,0)
	h.label("−"+hp_text(hp)+" HP",p+Vector2(620,0),21,RED,1)
	h.label("KHI GỤC NGÃ" if vi else "EQUIPPED AT DEATH",p+Vector2(673,0),21,h.GOLD,0)
	h.rect(p+Vector2(646,-6),2,192,"50443a")
	for i in rows.size():
		var hit=rows[i]
		var pos=p+Vector2(0,40+42*i)
		var tint=RED if i==0 else h.PAPER
		h.bevel(pos-Vector2(0,18),620,37,4,"44241f" if i==0 else "27221f")
		if i==0:
			h.skull(pos+Vector2(20,0),RED)
			h.label("FINAL HIT",pos+Vector2(40,0),18,tint,0)
		else:
			h.label(elapsed_text(rows[0].time-hit.time),pos+Vector2(17,0),19,MUTED,0)
		var name=source_name(hit.attacker) if hit.attacker else hit.reason
		h.label(name,pos+Vector2(134,0),19,tint,0)
		if hit.attacker:
			var action=hit.reason
			if hit.move:action=MOVES.get(hit.move,hit.move.to_upper()) if vi else hit.move.to_upper()
			h.label(action,pos+Vector2(352,0),18,MUTED,0)
		h.label("−"+hp_text(hit.loss)+" HP",pos+Vector2(606,0),20,tint,1)
	var slot=p+Vector2(673,40)
	h.weapon_icon(slot+Vector2(50,1),recap.weapon,.71 if recap.weapon else .95)
	h.label(g.GUNS[recap.weapon],slot+Vector2(121,0),21,h.PAPER,0)
	for i in 3:
		slot.y+=42
		h.octagon(slot+Vector2(22,0),20,"493f35")
		if i>=recap.parts.size():
			h.octagon(slot+Vector2(22,0),16,"241f1c")
			h.rect(slot+Vector2(16,-1),12,2,"766655")
			continue
		var part=recap.parts[i]
		if part==4:
			h.rect(slot+Vector2(18,-12),8,24,h.LIME)
			h.rect(slot+Vector2(10,-4),24,8,h.LIME)
		else:h.part(slot+Vector2(22,0),part)
		h.label(g.PARTS[part],slot+Vector2(55,0),19,h.PAPER,0)
		h.label("×"+str(recap.ranks[i]),slot+Vector2(332,0),20,h.LIME,1)
