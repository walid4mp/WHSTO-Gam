extends Node
## Optional Google ads. A reward ad starts only when the player presses its button.
## Without AdMob ids in ads.cfg the game uses Google's public test ads, which earn nothing.
## The Google Play build (feature "play") never shows test ads: without ids it has no ads at all.

signal changed
signal closed(earned: bool)

const TEST_REWARDED := "ca-app-pub-3940256099942544/5224354917"
const TEST_FULL := "ca-app-pub-3940256099942544/1033173712"
## Offers: rewards a day and what the player gets.
const OFFERS := {"gold": [5, "150 ذهب"], "gem": [3, "3 جواهر"], "spin": [2, "لفة مجانية"], "revive": [6, "فرصة ثانية"], "double": [6, "ضعف العملات"]}
const EVERY := 4             # one full-screen ad at most after this many finished rounds
const GAP := 240.0           # and never sooner than this many seconds after the last ad

var test := true
var fake := -1               # tests: 0 closes early, 1 earns the reward
var _c := ConfigFile.new()
var _p = null
var _on := false
var _ready_r := false
var _busy := false
var _rounds := 0
var _last := -GAP
var _retry := 0.0

func _ready() -> void:
	_c.load("res://ads.cfg")
	test = _c.get_value("admob", "rewarded", "") == "" or _c.get_value("admob", "app_id", "") == ""
	process_mode = Node.PROCESS_MODE_ALWAYS
	if Engine.has_singleton("WhstoAds"):
		_p = Engine.get_singleton("WhstoAds")
		_p.connect("rewarded_ready", func(ok): _ready_r = ok; _retry = 45.0; changed.emit())
		_p.connect("rewarded_closed", func(e): _ready_r = false; closed.emit(e))
		_p.connect("full_closed", func(): closed.emit(false))

func offered() -> bool:
	return not (test and OS.has_feature("play"))

## Called from the main menu, once the age is known.
func start() -> void:
	if _on or _p == null or not offered() or Game.s.birth <= 0: return
	_on = true
	var r: String = _c.get_value("admob", "rewarded", "")
	var f: String = _c.get_value("admob", "interstitial", "")
	_p.start(TEST_REWARDED if test else r, TEST_FULL if test else f, not Game.is_adult(), test)

func _process(d: float) -> void:
	if not _on or _ready_r: return
	_retry -= d
	if _retry <= 0:              # try again after a failed load, but slowly
		_retry = 60.0
		_p.refresh()

func left(k: String) -> int:
	var a: Dictionary = Game.s.ads
	return OFFERS[k][0] - (int(a.n.get(k, 0)) if a.day == Game.today() else 0)

func can(k: String) -> bool:
	return (_ready_r or fake >= 0) and not _busy and left(k) > 0

## Shows a reward ad. True only when it was watched to the end.
func watch(k: String) -> bool:
	if not can(k): return false
	_busy = true
	var ok := fake == 1
	if fake < 0:
		_p.showRewarded()
		ok = await closed
	_busy = false
	_last = Time.get_ticks_msec() / 1000.0
	if ok:
		if Game.s.ads.day != Game.today(): Game.s.ads = {"day": Game.today(), "n": {}}
		Game.s.ads.n[k] = int(Game.s.ads.n.get(k, 0)) + 1
		match k:
			"gold": Game.add_coins(150)
			"gem": Game.add_gems(3)
		Game.save()
	changed.emit()
	return ok

## True when a full-screen ad may appear between rounds: never for minors, beginners or automatic play.
func due() -> bool:
	return _rounds >= EVERY and Game.is_adult() and int(Game.s.lvl) >= 3 and Time.get_ticks_msec() / 1000.0 - _last >= GAP

func round_over(automatic: bool) -> void:
	if automatic: return
	_rounds += 1
	if not due() or _p == null or _busy or not _p.fullReady(): return
	_rounds = 0
	_busy = true
	_p.showFull()
	await closed
	_last = Time.get_ticks_msec() / 1000.0
	_busy = false

func privacy_needed() -> bool:
	return _p != null and _on and not test and _p.privacyNeeded()

func privacy() -> void:
	if _p: _p.showPrivacy()
