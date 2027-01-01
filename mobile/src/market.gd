extends Node
## Real money and adverts. Live only in the Android build with its two plugins; on a desk nothing reaches the
## network. A test switches `fake` on so that every answer comes at once. Autoload "Market".

signal changed               ## prices, ownership or advert readiness changed
signal message(text: String)
signal _ad_done

## One-time goods carry "flag"; the others are consumed and can be bought again.
## No price is written here: the shop shows what Play answers.
const GOODS := {
	"hordefall_noads": {"vi": "Gỡ quảng cáo", "en": "Remove ads", "flag": "noads", "art": "ico_star",
		"note_vi": "Hết quảng cáo xen kẽ. Quà quảng cáo nhận ngay, vẫn theo lượt mỗi ngày.",
		"note_en": "No more interstitial ads. Ad rewards come at once, daily limits stay."},
	"hordefall_starter": {"vi": "Gói khởi đầu", "en": "Starter pack", "flag": "starter", "gem": 60, "scrap": 2000, "art": "ico_chest",
		"note_vi": "60 kim cương và 2.000 phế liệu", "note_en": "60 gems and 2,000 scrap"},
	"hordefall_hero_pack": {"vi": "Gói Bắn Tỉa", "en": "Sharpshooter pack", "flag": "hero_pack", "hero": "sniper", "gem": 100,
		"instead": 200, "art": "face_hero_sniper",
		"note_vi": "Tướng Bắn Tỉa ngay và 100 kim cương (đã có tướng: thêm 200 kim cương)",
		"note_en": "The Sharpshooter now and 100 gems (already yours: 200 more gems)"},
	"hordefall_gems_s": {"vi": "Túi kim cương", "en": "Bag of gems", "gem": 30, "art": "ico_gem", "note_vi": "30 kim cương", "note_en": "30 gems"},
	"hordefall_gems_m": {"vi": "Hòm kim cương", "en": "Chest of gems", "gem": 180, "art": "ico_gem", "note_vi": "180 kim cương", "note_en": "180 gems"},
	"hordefall_gems_l": {"vi": "Kho kim cương", "en": "Hoard of gems", "gem": 400, "art": "ico_gem", "note_vi": "400 kim cương", "note_en": "400 gems"},
	"hordefall_gems_xl": {"vi": "Núi kim cương", "en": "Mountain of gems", "gem": 900, "art": "ico_gem", "note_vi": "900 kim cương", "note_en": "900 gems"},
}
const ORDER := ["hordefall_noads", "hordefall_starter", "hordefall_hero_pack",
	"hordefall_gems_s", "hordefall_gems_m", "hordefall_gems_l", "hordefall_gems_xl"]
# Google's public test units. The owner's own units replace these and the app id before the public release.
const UNITS := {"reward": "ca-app-pub-3940256099942544/5224354917", "between": "ca-app-pub-3940256099942544/1033173712"}
const GEMS_A_DAY := 3        # claims
const GEMS_EACH := 2
const SCRAP_A_DAY := 3       # claims
const BETWEEN_AFTER := 5     # stages cleared before the first interstitial
const BETWEEN_EVERY := 3     # result screens left
const BETWEEN_GAP := 150.0   # seconds

var fake := false
var fake_finish := true      # a test sets false: the advert is closed before its end
var fake_shown := 0          # interstitials a test would have seen
var store := false           # Play Billing is there
var ads := false             # the advert plugin is there
var client
var prices := {}
var reward_ad
var between_ad
var loading := {}
var again := {}
var earned := false
var busy := false
var last_between := -9999.0
var beat := 0.0
var ready_ads := false
var starting := false
var revived := false         # one rescue a stage
var doubled := false         # one doubling a result screen


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if "--fake-store" in OS.get_cmdline_user_args():
		use_fake()
		return
	if OS.get_name() != "Android":
		return
	store = Engine.has_singleton("GodotGooglePlayBilling")
	ads = Engine.has_singleton("PoingGodotAdMob")
	if store:
		client = BillingClient.new()
		add_child(client)
		client.connected.connect(func(): _on_connected.call_deferred())
		client.disconnected.connect(func(): again["store"] = _now() + 20.0)
		client.connect_error.connect(func(_code, _text): again["store"] = _now() + 40.0)
		client.query_product_details_response.connect(func(a): _on_details.call_deferred(a))
		client.query_purchases_response.connect(func(a): on_purchases.call_deferred(a))
		client.on_purchase_updated.connect(func(a): on_purchases.call_deferred(a))
		client.consume_purchase_response.connect(func(a): _on_consumed.call_deferred(a))
		client.start_connection()
	if ads:
		_ask_consent()


func use_fake() -> void:
	fake = true
	for id in ORDER:
		prices[id] = "TEST"
	changed.emit()


func _now() -> float:
	return Time.get_ticks_msec() * 0.001


func _process(dt: float) -> void:
	beat += dt
	if beat < 2.0 or fake:
		return
	beat = 0.0
	if store and again.get("store", INF) < _now():
		again.erase("store")
		client.start_connection()
	if ready_ads and not busy:
		for kind in ["reward", "between"]:
			if again.get(kind, 0.0) < _now() and (reward_ad if kind == "reward" else between_ad) == null:
				_fetch(kind)


func _notification(what: int) -> void:
	# A purchase that was waiting for payment, or made outside the game, shows up on the way back.
	if what == NOTIFICATION_APPLICATION_RESUMED and store and client and client.is_ready():
		client.query_purchases(BillingClient.ProductType.INAPP)


func tell(text: String) -> void:
	message.emit(text)
	var main := get_tree().current_scene
	if main and "screen" in main and main.screen and main.screen.has_method("toast"):
		main.screen.toast(text)


# ---------------------------------------------------------------- consent, then the adverts
func _ask_consent() -> void:
	UserMessagingPlatform.consent_information.update(ConsentRequestParameters.new(),
		func(): _consent_known.call_deferred(),
		func(_e): _start_ads.call_deferred())


func _consent_known() -> void:
	var info = UserMessagingPlatform.consent_information
	if not info.get_is_consent_form_available() or info.get_consent_status() != ConsentInformation.ConsentStatus.REQUIRED:
		_start_ads()
		return
	UserMessagingPlatform.load_consent_form(
		func(form): _show_form.call_deferred(form),
		func(_e): _start_ads.call_deferred())


func _show_form(form) -> void:
	form.show(func(_e): _start_ads.call_deferred())


# The SDK must say it is ready before the first advert is asked for.
func _start_ads() -> void:
	if starting:
		return
	starting = true
	var done := OnInitializationCompleteListener.new()
	done.on_initialization_complete = func(_status): _ads_ready.call_deferred()
	MobileAds.initialize(done)


func _ads_ready() -> void:
	ready_ads = true
	_fetch("reward")
	_fetch("between")


## True when the player may change the advert privacy choice (needed in Europe).
func privacy_choice() -> bool:
	return ads and UserMessagingPlatform.consent_information.get_privacy_options_requirement_status() \
		== ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED


func open_privacy() -> void:
	if ads:
		UserMessagingPlatform.show_privacy_options_form()


func _fetch(kind: String) -> void:
	if not ads or not ready_ads or loading.get(kind, false):
		return
	if kind == "between" and no_ads():
		return
	loading[kind] = true
	if kind == "reward":
		var back := RewardedAdLoadCallback.new()
		back.on_ad_loaded = func(ad): _fetched.call_deferred(kind, ad)
		back.on_ad_failed_to_load = func(_e): _fetched.call_deferred(kind, null)
		RewardedAdLoader.new().load(UNITS.reward, AdRequest.new(), back)
	else:
		var back := InterstitialAdLoadCallback.new()
		back.on_ad_loaded = func(ad): _fetched.call_deferred(kind, ad)
		back.on_ad_failed_to_load = func(_e): _fetched.call_deferred(kind, null)
		InterstitialAdLoader.new().load(UNITS.between, AdRequest.new(), back)


func _fetched(kind: String, ad) -> void:
	loading[kind] = false
	if ad == null:
		again[kind] = _now() + 30.0
	elif kind == "reward":
		reward_ad = ad
		changed.emit()
	else:
		between_ad = ad


func _mute(on: bool) -> void:
	AudioServer.set_bus_mute(0, on)


## True when a reward can be had now: buttons are off otherwise.
func can_watch() -> bool:
	return not busy and (fake or no_ads() or (ads and reward_ad != null))


## Shows a rewarded advert. True only when it was watched to the end (at once with "Remove ads").
func watch() -> bool:
	var seen: bool = await _watch()
	if seen:
		G.s.stats["ads"] = int(G.s.stats.get("ads", 0)) + 1
	return seen


func _watch() -> bool:
	if not can_watch():
		tell(T.t("Chưa có quảng cáo. Thử lại sau.", "No ad yet. Try again later."))
		return false
	if no_ads():
		return true
	if fake:
		return fake_finish
	var ad = reward_ad
	reward_ad = null
	earned = false
	busy = true
	_mute(true)
	changed.emit()
	ad.full_screen_content_callback.on_ad_dismissed_full_screen_content = func(): _closed.call_deferred(ad)
	ad.full_screen_content_callback.on_ad_failed_to_show_full_screen_content = func(_e): _closed.call_deferred(ad)
	var got := OnUserEarnedRewardListener.new()
	got.on_user_earned_reward = func(_item): earned = true
	ad.show(got)
	await _ad_done
	return earned


func _closed(ad) -> void:
	# The reward can arrive a moment after the advert shuts.
	await get_tree().create_timer(0.35, true, false, true).timeout
	ad.destroy()
	busy = false
	_mute(false)
	_ad_done.emit()
	changed.emit()


# ---------------------------------------------------------------- hooks of the result screen and the battle
func can_revive() -> bool:
	return not revived and can_watch()


## One rescue a stage. True: bring the hero back.
func offer_revive() -> bool:
	if not can_revive():
		return false
	revived = true
	var ok := await watch()
	if not ok:
		revived = false
	return ok


func can_double() -> bool:
	return not doubled and can_watch()


## `reward` is the scrap the stage just paid (already added). True: the same amount was added again.
func offer_double(reward: int) -> bool:
	if reward <= 0 or not can_double():
		return false
	doubled = true
	var ok := await watch()
	if not ok:
		doubled = false
		return false
	G.add("scrap", reward)
	G.save()
	return true


## Call when the player leaves the result screen. Shows an interstitial when the rules allow one,
## and returns once it is closed.
func after_result() -> void:
	revived = false
	doubled = false
	var d := day()
	d.rounds = int(d.get("rounds", 0)) + 1
	G.save()
	if no_ads() or busy or int(G.s.cleared) < BETWEEN_AFTER or int(d.rounds) % BETWEEN_EVERY != 0 \
			or _now() - last_between < BETWEEN_GAP:
		return
	if fake:
		last_between = _now()
		fake_shown += 1
		return
	if not ads or between_ad == null:
		return
	last_between = _now()
	var ad = between_ad
	between_ad = null
	busy = true
	_mute(true)
	ad.full_screen_content_callback.on_ad_dismissed_full_screen_content = func(): _closed.call_deferred(ad)
	ad.full_screen_content_callback.on_ad_failed_to_show_full_screen_content = func(_e): _closed.call_deferred(ad)
	ad.show()
	await _ad_done


# ---------------------------------------------------------------- the free gifts of the day
func today() -> String:
	return Time.get_date_string_from_system()


## Counters in the save; a later date clears the day's claims (turning the clock back does not).
func day() -> Dictionary:
	if not G.s.get("ads") is Dictionary:
		G.s.ads = {"day": "", "gem": 0, "scrap": 0, "rounds": 0}
	var d: Dictionary = G.s.ads
	if today() > str(d.get("day", "")):
		d.day = today()
		d.gem = 0
		d.scrap = 0
	return d


func gems_left() -> int:
	return maxi(0, GEMS_A_DAY - int(day().get("gem", 0)))


func scrap_left() -> int:
	return maxi(0, SCRAP_A_DAY - int(day().get("scrap", 0)))


func free_scrap() -> int:
	return 200 + 20 * int(G.s.cleared)


func claim_gems() -> bool:
	if gems_left() <= 0 or not await watch():
		return false
	var d := day()
	d.gem = int(d.gem) + 1
	G.add("gem", GEMS_EACH)
	G.save()
	changed.emit()
	tell(T.t("+%d kim cương", "+%d gems") % GEMS_EACH)
	return true


func claim_scrap() -> bool:
	if scrap_left() <= 0 or not await watch():
		return false
	var d := day()
	d.scrap = int(d.scrap) + 1
	var sum := free_scrap()
	G.add("scrap", sum)
	G.save()
	changed.emit()
	tell(T.t("+%d phế liệu", "+%d scrap") % sum)
	return true


# ---------------------------------------------------------------- the shop
func price(id: String) -> String:
	return prices.get(id, "")


func has(id: String) -> bool:
	return GOODS[id].has("flag") and bool(G.s.get("owned", {}).get(GOODS[id].flag, false))


func no_ads() -> bool:
	return bool(G.s.get("owned", {}).get("noads", false))


## The shop sells only when Play has answered with prices.
func open() -> bool:
	return fake or (store and client.is_ready() and not prices.is_empty())


func _on_connected() -> void:
	client.query_product_details(PackedStringArray(ORDER), BillingClient.ProductType.INAPP)
	client.query_purchases(BillingClient.ProductType.INAPP)


func _on_details(answer: Dictionary) -> void:
	if answer.get("response_code", -1) != BillingClient.BillingResponseCode.OK:
		again["store"] = _now() + 40.0
		return
	for item in answer.get("product_details", []):
		var offers = item.get("one_time_purchase_offer_details_list", null)
		if offers is Array and not offers.is_empty():
			prices[item.product_id] = str(offers[0].get("formatted_price", ""))
	changed.emit()


func buy(id: String) -> void:
	if not GOODS.has(id) or has(id):
		return
	if fake:
		_grant(id)
		return
	if not open() or not prices.has(id):
		tell(T.t("Cửa hàng chưa sẵn sàng. Kiểm tra mạng.", "The shop is not ready. Check your connection."))
		return
	var answer = client.purchase(id)
	if answer is Dictionary and answer.get("response_code", 0) != BillingClient.BillingResponseCode.OK:
		tell(T.t("Chưa mua được. Thử lại sau.", "Purchase failed. Try again later."))


## Every paid purchase Play knows about comes through here: a fresh one, one held up yesterday,
## or one made on an old phone.
func on_purchases(answer: Dictionary) -> void:
	if answer.get("response_code", -1) != 0:   # OK
		return
	for bought in answer.get("purchases", []):
		var state := int(bought.get("purchase_state", 0))
		if state == 2:    # PENDING
			tell(T.t("Đang chờ thanh toán. Quà sẽ đến khi Google xác nhận.", "Payment pending. Items arrive once Google confirms."))
		if state != 1:    # PURCHASED
			continue
		var token := str(bought.get("purchase_token", ""))
		for id in bought.get("product_ids", []):
			if not GOODS.has(id):
				continue
			if GOODS[id].has("flag"):
				if not has(id):
					_grant(id)
				if not bought.get("is_acknowledged", false) and client:
					client.acknowledge_purchase(token)
			else:
				# Granted once per token; consumed until Play says it is used up.
				var mark := token.sha256_text().left(24)
				var seen: Array = G.s.get("tokens", [])
				if not mark in seen:
					seen.append(mark)
					G.s.tokens = seen.slice(maxi(0, seen.size() - 60))
					_grant(id)
				if client:
					client.consume_purchase(token)


func _on_consumed(answer: Dictionary) -> void:
	if answer.get("response_code", -1) != 0:
		again["store"] = _now() + 40.0   # reconnecting asks for purchases again and retries


func _grant(id: String) -> void:
	var goods: Dictionary = GOODS[id]
	if goods.has("flag"):
		var owned: Dictionary = G.s.get("owned", {})
		owned[goods.flag] = true
		G.s.owned = owned
	if id == "hordefall_noads":
		between_ad = null
	var gem := int(goods.get("gem", 0))
	if goods.has("hero"):
		var hero: Dictionary = G.s.heroes[goods.hero]
		if hero.own:
			gem += int(goods.instead)
		hero.own = true
	if gem > 0:
		G.add("gem", gem)
	if goods.has("scrap"):
		G.add("scrap", int(goods.scrap))
	G.save()
	changed.emit()
	tell(T.t("Đã nhận: ", "Received: ") + str(goods[T.lang]))
