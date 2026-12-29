extends Node
## Player state, saved on the device only. Nothing is sent to a server.

signal changed

const PATH := "user://save.json"
const ADULT := 18

const CLASSES := {
	"warrior": {"name": "المحارب", "hp": 130, "atk": 16, "spd": 300, "ranged": false, "cd": 0.34, "desc": "قوي ويتحمل الضربات", "bars": [9, 5, 3]},
	"archer": {"name": "الرامية", "hp": 125, "atk": 21, "spd": 330, "ranged": true, "cd": 0.32, "desc": "سهام سريعة من بعيد", "bars": [6, 8, 4]},
	"mage": {"name": "الساحرة", "hp": 125, "atk": 28, "spd": 290, "ranged": true, "cd": 0.5, "desc": "كرات سحرية قوية", "bars": [8, 4, 10]},
	"rogue": {"name": "الظل", "hp": 100, "atk": 12, "spd": 370, "ranged": false, "cd": 0.22, "desc": "الأسرع في الضرب والحركة", "bars": [6, 10, 5]},
}

## In-game characters. All of them are adults; they are not real players.
const NPC := {
	"sara": {"name": "سارة", "f": true, "age": 23, "bio": "تحب البحر والرقص", "like": "flower"},
	"reem": {"name": "ريم", "f": true, "age": 24, "bio": "تضحك على كل شيء", "like": "cake"},
	"nini": {"name": "نيني", "f": true, "age": 22, "bio": "موسيقى وألعاب حتى الفجر", "like": "headset"},
	"zaki": {"name": "زاكي", "f": false, "age": 25, "bio": "هادئ... إلا في السباق", "like": "cake"},
	"khaled": {"name": "خالد", "f": false, "age": 27, "bio": "طباخ ومقاتل وملك المقالب", "like": "flower"},
}

const ITEMS := {
	"potion": {"name": "جرعة شفاء", "cat": "use", "price": 60, "icon": "heart", "col": "red", "desc": "تعيد 50 نقطة صحة أثناء المغامرة"},
	"flower": {"name": "باقة ورد", "cat": "gift", "price": 80, "icon": "trees", "col": "pink", "desc": "هدية لطيفة لصديق"},
	"cake": {"name": "كعكة", "cat": "gift", "price": 100, "icon": "cake-slice", "col": "gold", "desc": "هدية لذيذة لصديق"},
	"headset": {"name": "سماعات", "cat": "gift", "price": 180, "icon": "music", "col": "blue", "desc": "لمن يحب الموسيقى"},
	"o_blue": {"name": "الزي الأصلي", "cat": "outfit", "price": 0, "art": "jacket", "icon": "shirt", "col": "blue", "desc": "ملابس شخصيتك الأصلية", "tint": []},
	"o_royal": {"name": "زي ملكي", "cat": "outfit", "price": 600, "icon": "shirt", "col": "purple", "desc": "بنفسجي وذهبي", "tint": ["#6a2bd0", "#ffc83a", "#2a1560"]},
	"o_fire": {"name": "زي اللهب", "cat": "outfit", "price": 800, "icon": "shirt", "col": "red", "desc": "أحمر ناري", "tint": ["#d8322f", "#ffb52e", "#3a1414"]},
	"o_snow": {"name": "زي الثلج", "cat": "outfit", "price": 800, "icon": "shirt", "col": "blue", "desc": "أبيض وسماوي", "tint": ["#e8f4ff", "#5cc8ff", "#35507e"]},
	"h_none": {"name": "بدون إضافة", "cat": "hat", "price": 0, "icon": "ban", "col": "gray", "desc": "بلا تاج أو أجنحة"},
	"h_crown": {"name": "تاج الملك", "cat": "hat", "price": 1000, "art": "crown", "icon": "crown", "col": "gold", "desc": "يظهر فوق رأسك"},
	"h_wings": {"name": "أجنحة النصر", "cat": "hat", "price": 1500, "art": "wings", "icon": "zap", "col": "blue", "desc": "تظهر خلف ظهرك"},
	"d_wave": {"name": "رقصة الموجة", "cat": "dance", "price": 300, "icon": "waves", "col": "blue", "desc": "حركة تعبيرية جديدة"},
	"d_robot": {"name": "رقصة الروبوت", "cat": "dance", "price": 450, "icon": "zap", "col": "purple", "desc": "حركة تعبيرية مضحكة"},
}

const REGIONS := [
	{"id": "forest", "name": "الغابة المظلمة", "enemy": "green", "need": 0},
	{"id": "desert", "name": "الصحراء", "enemy": "fire", "need": 2},
	{"id": "ice", "name": "الأراضي الجليدية", "enemy": "ice", "need": 4},
	{"id": "cave", "name": "الكهوف", "enemy": "purple", "need": 6},
	{"id": "fortress", "name": "القلعة القديمة", "enemy": "purple", "need": 8},
]

const TASKS := {
	"kill": ["اهزم 10 وحوش", 10, 120], "coin": ["اجمع 40 عملة في المغامرات", 40, 100],
	"mini": ["العب لعبتين مصغرتين", 2, 120], "chat": ["تحدث مع 3 شخصيات", 3, 80],
	"emote": ["استخدم 5 حركات تعبيرية", 5, 60], "stage": ["أكمل مرحلة واحدة", 1, 150],
}

const ACHV := {
	"first": ["الخطوة الأولى", "أكمل أول مرحلة", "footprints"], "k50": ["صائد الوحوش", "اهزم 50 وحشاً", "swords"],
	"boss": ["حارس مهزوم", "اهزم زعيم القلعة", "crown"], "social": ["محبوب الجميع", "كوّن 4 صداقات", "users"],
	"dance": ["نجم الرقص", "اجمع 1500 في الرقص", "music"], "photo": ["مصور", "التقط أول صورة", "camera"],
	"combo": ["كومبو 20", "حقق سلسلة 20 ضربة", "zap"], "prank": ["ملك المقالب", "أصب 25 هدفاً بالكعك", "cake-slice"],
}

var s := {}

func _ready() -> void:
	s = _fresh()
	load_save()
	apply_settings()

func _fresh() -> Dictionary:
	return {
		"name": "", "birth": 0, "cls": "warrior", "lvl": 1, "xp": 0, "coins": 300,
		"inv": {"potion": 3, "o_blue": 1, "h_none": 1, "flower": 1}, "outfit": "o_blue", "hat": "h_none",
		"friends": {}, "requests": ["sara", "khaled"], "best": "", "muted": [], "blocked": [], "reports": [],
		"chats": {}, "love": {"partner": "", "since": 0, "memories": [], "asked": {}, "pref": ""},
		"done": {}, "score": {}, "stats": {"kill": 0, "stages": 0, "pie": 0, "emotes": 0, "dates": 0}, "achv": [],
		"day": "", "tasks": {}, "claimed": [], "party": [],
		"settings": {"music": 0.7, "sfx": 0.9, "vibe": true, "fps": 60, "romance": false, "requests": true, "filter": true, "chat": "all"},
	}

func has_profile() -> bool:
	return s.name != ""

func load_save() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if d is Dictionary:
		_merge(s, d)
		s.lvl = int(s.lvl); s.coins = int(s.coins); s.xp = int(s.xp); s.birth = int(s.birth)

func _merge(a: Dictionary, d: Dictionary) -> void:
	for k in d:
		if a.has(k) and a[k] is Dictionary and d[k] is Dictionary:
			_merge(a[k], d[k])
		else:
			a[k] = d[k]

func save() -> void:
	var f := FileAccess.open(PATH + ".tmp", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(s))
	f.close()
	DirAccess.rename_absolute(ProjectSettings.globalize_path(PATH + ".tmp"), ProjectSettings.globalize_path(PATH))

func wipe() -> void:
	for p in photos():
		DirAccess.remove_absolute(p)
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	s = _fresh()
	apply_settings()

func apply_settings() -> void:
	Engine.max_fps = int(s.settings.fps)

func vibe(ms := 30) -> void:
	if s.settings.vibe:
		Input.vibrate_handheld(ms)

# --- age ---
func age() -> int:
	# Only the year is known, so count the year as not yet reached.
	return int(Time.get_date_dict_from_system().year) - int(s.birth) - 1

func is_adult() -> bool:
	return s.birth > 0 and age() >= ADULT

func romance_on() -> bool:
	return is_adult() and s.settings.romance

# --- economy ---
func add_coins(n: int) -> void:
	s.coins += n
	changed.emit()

func add_xp(n: int) -> bool:
	s.xp += n
	var up := false
	while s.xp >= xp_need():
		s.xp -= xp_need()
		s.lvl += 1
		s.coins += 50
		up = true
	return up

func xp_need() -> int:
	return 80 + int(s.lvl) * 40

func count(id: String) -> int:
	return int(s.inv.get(id, 0))

func buy(id: String) -> bool:
	var it: Dictionary = ITEMS[id]
	if s.coins < it.price or (not it.cat in ["use", "gift"] and count(id) > 0):
		return false
	s.coins -= it.price
	s.inv[id] = count(id) + 1
	save()
	changed.emit()
	return true

func use_item(id: String) -> bool:
	if count(id) <= 0:
		return false
	s.inv[id] = count(id) - 1
	return true

func max_hp() -> int:
	return CLASSES[s.cls].hp + (s.lvl - 1) * 8

func atk() -> int:
	return CLASSES[s.cls].atk + (s.lvl - 1) * 2

# --- friends ---
func is_friend(id: String) -> bool:
	return s.friends.has(id)

func bond(id: String) -> int:
	return int(s.friends.get(id, 0))

func add_friend(id: String) -> void:
	s.friends[id] = maxi(bond(id), 10)
	s.requests.erase(id)
	if s.friends.size() >= 4:
		award("social")
	save()

func remove_friend(id: String) -> void:
	s.friends.erase(id)
	s.party.erase(id)
	if s.best == id:
		s.best = ""
	if s.love.partner == id:
		end_love()
	save()

func add_bond(id: String, n: int) -> void:
	if is_friend(id):
		s.friends[id] = clampi(bond(id) + n, 0, 100)

func block(id: String) -> void:
	remove_friend(id)
	s.requests.erase(id)
	if not s.blocked.has(id):
		s.blocked.append(id)
	save()

func end_love() -> void:
	s.love.partner = ""
	s.love.since = 0
	save()

# --- progress ---
func stages_done() -> int:
	return s.done.size()

func today() -> String:
	return Time.get_date_string_from_system()

func daily() -> Array:
	if s.day != today():
		s.day = today()
		s.tasks = {}
		s.claimed = []
	var keys := TASKS.keys()
	var r := RandomNumberGenerator.new()
	r.seed = hash(s.day)
	while keys.size() > 3:
		keys.remove_at(r.randi() % keys.size())
	return keys

func task(k: String, n := 1) -> void:
	daily()
	s.tasks[k] = int(s.tasks.get(k, 0)) + n

func award(id: String) -> void:
	if s.achv.has(id):
		return
	s.achv.append(id)
	s.coins += 100
	Snd.sfx("win")
	var sc := get_tree().current_scene
	if sc is Screen:
		sc.toast("إنجاز جديد: %s  +100" % ACHV[id][0], "trophy")

func best_score(k: String, v: int) -> bool:
	if v > int(s.score.get(k, 0)):
		s.score[k] = v
		return true
	return false

func photos() -> Array:
	var out := []
	var d := DirAccess.open("user://photos")
	if d:
		for f in d.get_files():
			out.append(ProjectSettings.globalize_path("user://photos/" + f))
	out.sort()
	return out

## Blocks phone numbers, e-mails, links and insults before a message is shown.
func check_message(t: String) -> String:
	if not s.settings.filter:
		return ""
	var digits := 0
	for c in t:
		if c.is_valid_int() or c in "٠١٢٣٤٥٦٧٨٩":
			digits += 1
	if digits >= 7 or t.contains("@") or t.to_lower().contains("http") or t.to_lower().contains("www."):
		return "لا تشارك معلومات شخصية أو روابط"
	for w in ["غبي", "حقير", "كلب", "حمار", "اكرهك", "أكرهك", "stupid", "idiot"]:
		if t.contains(w):
			return "لنحافظ على كلام لطيف"
	return ""
