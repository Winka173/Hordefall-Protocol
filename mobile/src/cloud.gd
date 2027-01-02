extends Node
## Optional account: Google sign-in through Supabase (PKCE in the browser) and one save row per player.
## The game never waits for the network. Autoload "Cloud".

signal changed          ## the account page should redraw
signal adopted          ## G.s was replaced by the cloud save: rebuild the screen
signal conflict         ## the phone and the cloud disagree: the player has to choose (Settings)

# Public values that ship in the app. The secret and service-role keys are never here.
const URL := "https://eebyhdrgdijvtumbpjui.supabase.co"
const KEY := "sb_publishable_GbfZ91S-Tbk1Toxui-Sljg_YRa0naVV"
const SCHEME := "com.apps.winka.hordefall://login-callback"
const GET := HTTPClient.METHOD_GET
const POST := HTTPClient.METHOD_POST
## Keys of the save that belong to this phone, not to the player's progress.
const LOCAL_KEYS := ["lang", "sound", "music", "blood", "buzz"]
const PUSH_EVERY := 30.0

var url := URL
var key := KEY
var file := "user://cloud.cfg"
var session := {}        # refresh, access, until, id, email
var verifier := ""       # half of the sign-in handshake, kept until the browser returns
var waiting := false     # the browser is open for sign-in
var busy := false
var note := ""           # one line for the account page
var choice := {}         # the cloud save, while it and this phone disagree
var pending := {}        # a cloud save that waits for the battle to end
var dirty := false
var synced := ""         # mark of the progress both sides last agreed on
var saved_at := 0
var last_push := -999.0
var beat := 0.0
var seen_link := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if G.path != "user://save.json":     # a test run keeps its own account file
		file = "user://cloud_%s.cfg" % G.path.get_file().get_basename()
	var f := ConfigFile.new()
	if f.load(file) == OK:
		session = {"refresh": str(f.get_value("cloud", "refresh", "")), "id": str(f.get_value("cloud", "id", "")),
			"email": str(f.get_value("cloud", "email", "")), "access": "", "until": 0.0}
		verifier = str(f.get_value("cloud", "verifier", ""))
		seen_link = str(f.get_value("cloud", "seen", ""))
		synced = str(f.get_value("cloud", "synced", ""))
		saved_at = int(f.get_value("cloud", "saved_at", 0))
	G.changed.connect(func(): dirty = true)
	if signed():
		_resume()


func enabled() -> bool:
	return url != "" and key != ""


func signed() -> bool:
	return str(session.get("refresh", "")) != ""


func email() -> String:
	return str(session.get("email", ""))


func _now() -> float:
	return Time.get_ticks_msec() * 0.001


func _store() -> void:
	var f := ConfigFile.new()
	for k in ["refresh", "id", "email"]:
		f.set_value("cloud", k, str(session.get(k, "")))
	f.set_value("cloud", "verifier", verifier)
	f.set_value("cloud", "seen", seen_link)
	f.set_value("cloud", "synced", synced)
	f.set_value("cloud", "saved_at", saved_at)
	f.save(file)


func forget() -> void:
	session = {}
	verifier = ""
	waiting = false
	choice = {}
	pending = {}
	dirty = false
	synced = ""
	saved_at = 0
	_store()
	changed.emit()


func _process(dt: float) -> void:
	beat += dt
	if beat < 0.5:
		return
	beat = 0.0
	if not enabled() or busy:
		return
	var at := _link()
	if at != "" and at != seen_link and at.begins_with(SCHEME):
		seen_link = at
		take(at)
	elif not pending.is_empty() and not in_battle():
		adopt(pending)
	elif dirty and signed() and choice.is_empty() and pending.is_empty() and _now() - last_push > PUSH_EVERY:
		push()


func _notification(what: int) -> void:
	if not signed() or busy or not choice.is_empty():
		return
	if what == NOTIFICATION_APPLICATION_PAUSED and dirty:
		push()
	elif what == NOTIFICATION_APPLICATION_RESUMED and not waiting:
		meet()


func in_battle() -> bool:
	var main := get_tree().current_scene
	if main == null or not "screen" in main or main.screen == null:
		return false
	return main.screen.get_script().resource_path.ends_with("battle.gd")


# ---------------------------------------------------------------- the wire
func ask(method: int, path: String, body = null, token := "") -> Array:
	var http := HTTPRequest.new()
	http.timeout = 20.0
	add_child(http)
	var head := PackedStringArray(["apikey: " + key, "Content-Type: application/json",
		"Authorization: Bearer " + (token if token != "" else key)])
	if method == POST and path.begins_with("/rest/v1/saves"):
		head.append("Prefer: resolution=merge-duplicates,return=minimal")
	if http.request(url + path, head, method, "" if body == null else JSON.stringify(body)) != OK:
		http.queue_free()
		return [0, null]
	var answer: Array = await http.request_completed
	http.queue_free()
	var text: String = answer[3].get_string_from_utf8()
	return [answer[1] if answer[0] == HTTPRequest.RESULT_SUCCESS else 0, JSON.parse_string(text) if text != "" else null]


## Keeps the session a token answer carries. False when it carries none.
func keep(answer: Array) -> bool:
	var d = answer[1]
	if answer[0] != 200 or not d is Dictionary or str(d.get("refresh_token", "")) == "":
		return false
	var who = d.get("user", {})
	if not who is Dictionary:
		who = {}
	session = {"refresh": str(d.refresh_token), "access": str(d.get("access_token", "")),
		"until": Time.get_unix_time_from_system() + float(d.get("expires_in", 3600)) - 60.0,
		"id": str(who.get("id", session.get("id", ""))), "email": str(who.get("email", session.get("email", "")))}
	_store()
	return true


## A pass that is still good, or "" when none can be had right now.
func bearer() -> String:
	if not signed():
		return ""
	if Time.get_unix_time_from_system() < float(session.get("until", 0.0)) and str(session.get("access", "")) != "":
		return session.access
	var answer := await ask(POST, "/auth/v1/token?grant_type=refresh_token", {"refresh_token": session.refresh})
	if keep(answer):
		return session.access
	# The account was removed, or signed out everywhere: this phone forgets it too.
	if answer[0] in [400, 401, 403]:
		forget()
	return ""


# ---------------------------------------------------------------- signing in
func begin() -> void:
	if not enabled() or busy:
		return
	verifier = _web64(Crypto.new().generate_random_bytes(48))
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(verifier.to_ascii_buffer())
	var challenge := _web64(h.finish())
	waiting = true
	note = ""
	_store()
	changed.emit()
	OS.shell_open(url + "/auth/v1/authorize?provider=google&redirect_to=" + SCHEME.uri_encode()
		+ "&code_challenge=" + challenge + "&code_challenge_method=s256&prompt=select_account")


func _web64(bytes: PackedByteArray) -> String:
	return Marshalls.raw_to_base64(bytes).replace("+", "-").replace("/", "_").replace("=", "")


func cancel() -> void:
	waiting = false
	verifier = ""
	_store()
	changed.emit()


## The link the game was last opened with, on Android.
func _link() -> String:
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"):
		return ""
	var activity = Engine.get_singleton("AndroidRuntime").getActivity()
	if activity == null:
		return ""
	var intent = activity.getIntent()
	if intent == null:
		return ""
	var data = intent.getDataString()
	return "" if data == null else str(data)


func take(at: String) -> void:
	var q := {}
	for part in at.get_slice("?", 1).get_slice("#", 0).split("&", false):
		q[part.get_slice("=", 0)] = part.get_slice("=", 1).uri_decode()
	if not q.has("code") or verifier == "":
		waiting = false
		note = T.t("Đăng nhập chưa xong. Thử lại.", "Sign-in did not finish. Try again.")
		_store()
		changed.emit()
		return
	busy = true
	changed.emit()
	var answer := await ask(POST, "/auth/v1/token?grant_type=pkce", {"auth_code": q.code, "code_verifier": verifier})
	verifier = ""
	waiting = false
	busy = false
	if not keep(answer):
		note = T.t("Đăng nhập chưa xong. Thử lại.", "Sign-in did not finish. Try again.")
		_store()
		changed.emit()
		return
	note = ""
	synced = ""
	await meet(true)
	changed.emit()


# ---------------------------------------------------------------- the save
## The part of a save that is progress, written the same way whether it came from memory or from JSON.
func _core(save: Dictionary) -> String:
	var d: Dictionary = JSON.parse_string(JSON.stringify(save))
	for k in LOCAL_KEYS:
		d.erase(k)
	if d.get("stats") is Dictionary:
		d.stats.erase("time")
	return JSON.stringify(d)


## How far a save has gone: stages cleared and stars.
func score(save: Dictionary) -> Array:
	var stars := 0
	var per = save.get("stars", {})
	if per is Dictionary:
		for k in per:
			stars += int(per[k])
	return [int(save.get("cleared", 0)), stars]


func _untouched() -> bool:
	return int(G.s.get("cleared", 0)) == 0 and int(G.s.stats.get("kills", 0)) == 0 \
		and G.s.get("owned", {}).is_empty() and G.s.get("tokens", []).is_empty()


## The save inside a cloud row, or {} when it cannot be read.
func unpack(row: Dictionary) -> Dictionary:
	var d = JSON.parse_string(str(row.get("text", "")))
	return d if d is Dictionary and d.has("cleared") else {}


## The player's row: null when the network fails, {} when there is none yet.
func pull() -> Variant:
	var token := await bearer()
	if token == "":
		if signed():
			note = T.t("Chưa kết nối được. Sẽ thử lại.", "Cannot connect. Will try again.")
		return null
	var answer := await ask(GET, "/rest/v1/saves?select=data&user_id=eq." + str(session.id), null, token)
	if answer[0] != 200 or not answer[1] is Array:
		note = T.t("Chưa kết nối được. Sẽ thử lại.", "Cannot connect. Will try again.")
		return null
	if answer[1].is_empty() or not answer[1][0].get("data") is Dictionary:
		return {}
	return answer[1][0].data


func push() -> bool:
	if busy or not signed():
		return false
	busy = true
	last_push = _now()
	var text := JSON.stringify(G.s)
	var mark := _core(G.s).md5_text()
	var here := score(G.s)
	var token := await bearer()
	var ok := false
	if token != "":
		var answer := await ask(POST, "/rest/v1/saves", {"user_id": str(session.id),
			"data": {"v": 1, "cleared": here[0], "stars": here[1], "text": text},
			"updated_at": Time.get_datetime_string_from_system(true) + "Z"}, token)
		ok = answer[0] in [200, 201, 204]
	busy = false
	if ok:
		dirty = _core(G.s).md5_text() != mark
		synced = mark
		saved_at = int(Time.get_unix_time_from_system())
		note = ""
		_store()
	elif signed():
		note = T.t("Chưa lưu được lên mây. Sẽ thử lại.", "Cloud save failed. Will try again.")
	changed.emit()
	return ok


## Puts a cloud save in place of this phone's. Purchases made on this phone are never dropped.
func adopt(row: Dictionary) -> bool:
	var theirs := unpack(row)
	if theirs.is_empty():
		return false
	var mine: Dictionary = G.s
	var next: Dictionary = G.fresh()
	G._merge(next, theirs)
	for k in LOCAL_KEYS:
		next[k] = mine[k]
	var owned: Dictionary = next.get("owned", {})
	owned.merge(mine.get("owned", {}))
	next.owned = owned
	var tokens: Array = next.get("tokens", [])
	for t in mine.get("tokens", []):
		if not t in tokens:
			tokens.append(t)
	next.tokens = tokens
	G.s = next
	choice = {}
	pending = {}
	synced = _core(theirs).md5_text()
	saved_at = int(Time.get_unix_time_from_system())
	G.save()
	dirty = _core(G.s).md5_text() != synced
	_store()
	adopted.emit()
	changed.emit()
	return true


func _take_cloud(row: Dictionary) -> void:
	if in_battle():
		pending = row
	else:
		adopt(row)


## Bring the phone and the cloud together. Right after sign-in nothing is overwritten without asking;
## on a phone already signed in the one further along wins, and a split is asked about.
func meet(fresh_login := false) -> void:
	var row = await pull()
	if row == null:
		changed.emit()
		return
	var theirs: Dictionary = unpack(row) if not row.is_empty() else {}
	if theirs.is_empty():
		await push()
		return
	var here := _core(G.s).md5_text()
	var there := _core(theirs).md5_text()
	if here == there:
		synced = here
		dirty = false
		saved_at = maxi(saved_at, 1)
		_store()
		changed.emit()
		return
	if _untouched():
		_take_cloud(row)
		return
	var a := score(G.s)
	var b := score(theirs)
	var local_further: bool = a != b and a[0] >= b[0] and a[1] >= b[1]
	var cloud_further: bool = a != b and b[0] >= a[0] and b[1] >= a[1]
	if not fresh_login and local_further:
		await push()
	elif not fresh_login and cloud_further:
		_take_cloud(row)
	elif not fresh_login and a == b and here == synced:
		_take_cloud(row)
	elif not fresh_login and a == b and there == synced:
		await push()
	else:
		choice = row
		conflict.emit()
		changed.emit()


func _resume() -> void:
	await get_tree().create_timer(2.0).timeout
	await meet()


func keep_here() -> void:
	choice = {}
	await push()


func keep_cloud() -> void:
	if not choice.is_empty():
		_take_cloud(choice)
		choice = {}
		changed.emit()


func sign_out() -> void:
	if busy:
		return
	var token := str(session.get("access", ""))
	if token != "":
		ask(POST, "/auth/v1/logout", null, token)
	note = ""
	forget()


## Removes the account and its cloud save for good.
func erase() -> bool:
	if busy or not signed():
		return false
	busy = true
	changed.emit()
	var token := await bearer()
	var answer := [0, null]
	if token != "":
		answer = await ask(POST, "/functions/v1/delete-account", {}, token)
	busy = false
	if answer[0] != 200:
		note = T.t("Chưa xóa được. Thử lại sau.", "Could not delete. Try again later.")
		changed.emit()
		return false
	note = T.t("Đã xóa tài khoản và bản lưu trên mây.", "Account and cloud save deleted.")
	forget()
	return true
