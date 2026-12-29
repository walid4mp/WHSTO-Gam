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
	"o_blue": {"name": "الزي الأصلي", "cat": "outfit", "price": 0, "art": "jacket", "icon": "shirt", "col": "blue", "desc": "ملابس شخصيتك الأصلية"},
	"o_royal": {"name": "زي الملك", "cat": "outfit", "price": 600, "icon": "shirt", "col": "purple", "skin": "royal", "desc": "بنفسجي وذهبي مع عباءة"},
	"o_fire": {"name": "درع اللهب", "cat": "outfit", "price": 800, "icon": "shirt", "col": "red", "skin": "fire", "desc": "قرون وعباءة من نار"},
	"o_snow": {"name": "زي الثلج", "cat": "outfit", "price": 500, "icon": "shirt", "col": "blue", "skin": "snow", "desc": "دافئ بعباءة سماوية"},
	"o_ninja": {"name": "نينجا الليل", "cat": "outfit", "price": 700, "icon": "shirt", "col": "navy", "skin": "ninja", "desc": "وشاح أحمر وعصابة رأس"},
	"o_soldier": {"name": "جندي القوات الخاصة", "cat": "outfit", "price": 800, "icon": "shirt", "col": "green", "skin": "soldier", "desc": "خوذة وسترة ميدان"},
	"o_football": {"name": "نجم الكرة", "cat": "outfit", "price": 400, "icon": "shirt", "col": "green", "skin": "football", "desc": "القميص رقم 10"},
	"o_cowboy": {"name": "راعي البقر", "cat": "outfit", "price": 650, "icon": "shirt", "col": "gold", "skin": "cowboy", "desc": "قبعة وسترة جلد"},
	"o_chef": {"name": "الشيف", "cat": "outfit", "price": 350, "icon": "shirt", "col": "gray", "skin": "chef", "desc": "قبعة الطباخ"},
	"o_police": {"name": "شرطي المدينة", "cat": "outfit", "price": 750, "icon": "shirt", "col": "blue", "skin": "police", "desc": "قبعة وشارة ذهبية"},
	"o_desert": {"name": "فارس الصحراء", "cat": "outfit", "price": 900, "icon": "shirt", "col": "gold", "skin": "desert", "desc": "شماغ وعباءة"},
	"o_santa": {"name": "زي الشتاء", "cat": "outfit", "price": 700, "icon": "shirt", "col": "red", "skin": "santa", "desc": "قبعة حمراء دافئة"},
	"o_pirate": {"name": "قرصان البحار", "cat": "outfit", "price": 1000, "icon": "shirt", "col": "red", "skin": "pirate", "desc": "قبعة القراصنة"},
	"o_wizard": {"name": "الساحر الأزرق", "cat": "outfit", "price": 1100, "icon": "shirt", "col": "blue", "skin": "wizard", "desc": "قبعة طويلة ونجوم"},
	"o_knight": {"name": "فارس المملكة", "cat": "outfit", "price": 1200, "icon": "shirt", "col": "blue", "skin": "knight", "desc": "درع لامع وعباءة"},
	"o_vampire": {"name": "أمير الظلام", "cat": "outfit", "price": 1300, "icon": "shirt", "col": "purple", "skin": "vampire", "desc": "عباءة حمراء عالية"},
	"o_neon": {"name": "نيون المستقبل", "cat": "outfit", "price": 1400, "icon": "shirt", "col": "pink", "skin": "neon", "desc": "نظارة مضيئة"},
	"o_samurai": {"name": "الساموراي", "cat": "outfit", "price": 1600, "icon": "shirt", "col": "red", "skin": "samurai", "desc": "خوذة بهلال ذهبي"},
	"o_astro": {"name": "رائد الفضاء", "cat": "outfit", "price": 1800, "icon": "shirt", "col": "gray", "skin": "astro", "desc": "خوذة زجاجية ومحرك نفاث"},
	"o_robot": {"name": "الروبوت الحديدي", "cat": "outfit", "price": 2000, "icon": "shirt", "col": "blue", "skin": "robot", "desc": "قلب من الطاقة"},
	"o_angel": {"name": "حارس النور", "cat": "outfit", "price": 2300, "icon": "shirt", "col": "gold", "skin": "angel", "desc": "أجنحة بيضاء وهالة"},
	"o_dragon": {"name": "محارب التنين", "cat": "outfit", "price": 2600, "icon": "shirt", "col": "green", "skin": "dragon", "desc": "أجنحة وقرون تنين"},
	"o_demon": {"name": "سيد البركان", "cat": "outfit", "price": 2900, "icon": "shirt", "col": "pink", "skin": "demon", "desc": "درع داكن وأجنحة"},
	"o_galaxy": {"name": "بطل المجرة", "cat": "outfit", "price": 3500, "icon": "shirt", "col": "purple", "skin": "galaxy", "desc": "عباءة من النجوم"},
	"o_gold": {"name": "الأسطورة الذهبية", "cat": "outfit", "price": 5000, "icon": "shirt", "col": "gold", "skin": "gold", "desc": "أندر زي في اللعبة"},
	"w_sword": {"name": "سيف الفارس", "cat": "weapon", "price": 0, "icon": "swords", "col": "blue", "kind": "melee", "dmg": 16, "cd": 0.34, "reach": 106, "desc": "سيف متوازن"},
	"w_bow": {"name": "قوس الصياد", "cat": "weapon", "price": 0, "icon": "target", "col": "green", "kind": "bow", "dmg": 21, "cd": 0.32, "spd": 950, "shot": "arrow", "desc": "سهام سريعة"},
	"w_staff": {"name": "عصا السحر", "cat": "weapon", "price": 0, "icon": "target", "col": "purple", "kind": "staff", "dmg": 28, "cd": 0.5, "spd": 660, "shot": "orb", "desc": "كرات سحرية"},
	"w_dagger": {"name": "خنجر الظل", "cat": "weapon", "price": 0, "icon": "swords", "col": "red", "kind": "melee", "dmg": 12, "cd": 0.22, "reach": 92, "desc": "ضربات خاطفة"},
	"w_pistol": {"name": "مسدس", "cat": "weapon", "price": 0, "icon": "crosshair", "col": "gray", "kind": "gun", "dmg": 12, "cd": 0.26, "spd": 1150, "shot": "bullet", "tip": 32, "snd": "gun", "desc": "سلاحك الناري الأول"},
	"w_katana": {"name": "كاتانا", "cat": "weapon", "price": 700, "icon": "swords", "col": "red", "kind": "melee", "dmg": 22, "cd": 0.28, "reach": 122, "desc": "سريعة وطويلة"},
	"w_spear": {"name": "رمح التنين", "cat": "weapon", "price": 900, "icon": "swords", "col": "gold", "kind": "melee", "dmg": 30, "cd": 0.42, "reach": 160, "desc": "يضرب من بعيد"},
	"w_xbow": {"name": "قوس آلي", "cat": "weapon", "price": 1100, "icon": "target", "col": "gold", "kind": "bow", "dmg": 46, "cd": 0.55, "spd": 1100, "shot": "arrow", "pierce": true, "desc": "سهمه يخترق الوحوش"},
	"w_axe": {"name": "فأس الحرب", "cat": "weapon", "price": 1200, "icon": "swords", "col": "red", "kind": "melee", "dmg": 44, "cd": 0.56, "reach": 114, "desc": "ضربة ثقيلة"},
	"w_rifle": {"name": "بندقية آلية", "cat": "weapon", "price": 1500, "icon": "crosshair", "col": "green", "kind": "gun", "dmg": 12, "cd": 0.12, "spd": 1250, "shot": "bullet", "tip": 62, "snd": "gun", "spread": 0.05, "desc": "إطلاق متواصل"},
	"w_shotgun": {"name": "بندقية الانتشار", "cat": "weapon", "price": 1700, "icon": "crosshair", "col": "gold", "kind": "gun", "dmg": 15, "cd": 0.62, "spd": 1000, "shot": "bullet", "tip": 50, "snd": "shotgun", "n": 6, "spread": 0.3, "life": 0.34, "desc": "ست طلقات من قريب"},
	"w_ice": {"name": "سيف الجليد", "cat": "weapon", "price": 1900, "icon": "swords", "col": "blue", "kind": "melee", "dmg": 30, "cd": 0.34, "reach": 116, "fx": "ice", "desc": "يجمّد الوحوش لحظة"},
	"w_fire": {"name": "سيف النار", "cat": "weapon", "price": 2200, "icon": "swords", "col": "red", "kind": "melee", "dmg": 32, "cd": 0.34, "reach": 118, "fx": "fire", "desc": "يحرق الوحوش"},
	"w_hammer": {"name": "مطرقة الرعد", "cat": "weapon", "price": 2400, "icon": "swords", "col": "blue", "kind": "melee", "dmg": 74, "cd": 0.8, "reach": 116, "fx": "quake", "desc": "تهز الأرض حولك"},
	"w_laser": {"name": "مدفع الليزر", "cat": "weapon", "price": 2800, "icon": "crosshair", "col": "purple", "kind": "gun", "dmg": 27, "cd": 0.22, "spd": 1500, "shot": "laser", "tip": 60, "snd": "laser", "pierce": true, "desc": "شعاع يخترق الجميع"},
	"w_rocket": {"name": "قاذف الصواريخ", "cat": "weapon", "price": 3200, "icon": "crosshair", "col": "green", "kind": "gun", "dmg": 88, "cd": 0.95, "spd": 720, "shot": "rocket", "tip": 70, "snd": "rocket", "boom": 135, "desc": "انفجار كبير"},
	"w_minigun": {"name": "الرشاش الدوّار", "cat": "weapon", "price": 4000, "icon": "crosshair", "col": "gray", "kind": "gun", "dmg": 12, "cd": 0.07, "spd": 1300, "shot": "bullet", "tip": 58, "snd": "gun", "spread": 0.1, "desc": "أسرع سلاح في اللعبة"},
	"w_galaxy": {"name": "سيف المجرة", "cat": "weapon", "price": 6000, "icon": "swords", "col": "pink", "kind": "melee", "dmg": 48, "cd": 0.3, "reach": 134, "fx": "wave", "desc": "يطلق موجة مع كل ضربة"},
	"h_none": {"name": "بدون إضافة", "cat": "hat", "price": 0, "icon": "ban", "col": "gray", "desc": "بلا تاج أو أجنحة"},
	"h_crown": {"name": "تاج الملك", "cat": "hat", "price": 1000, "art": "crown", "icon": "crown", "col": "gold", "desc": "يظهر فوق رأسك"},
	"h_wings": {"name": "أجنحة النصر", "cat": "hat", "price": 1500, "art": "wings", "icon": "zap", "col": "blue", "desc": "تظهر خلف ظهرك"},
	"d_wave": {"name": "رقصة الموجة", "cat": "dance", "price": 300, "icon": "waves", "col": "blue", "desc": "حركة تعبيرية جديدة"},
	"d_robot": {"name": "رقصة الروبوت", "cat": "dance", "price": 450, "icon": "zap", "col": "purple", "desc": "حركة تعبيرية مضحكة"},
}

const REGIONS := [
	{"id": "forest", "name": "الغابة", "need": 0, "mobs": ["goblin", "green", "goblin", "bat", "spider"], "boss": "orc", "bn": "ملك الغيلان", "boss_shot": "rock"},
	{"id": "desert", "name": "الصحراء", "need": 2, "mobs": ["mummy", "scorpion", "fire", "skeleton"], "boss": "scorpion", "bn": "العقرب العملاق", "boss_shot": "venom"},
	{"id": "swamp", "name": "المستنقع", "need": 4, "mobs": ["zombie", "spider", "purple", "ghost"], "boss": "spider", "bn": "ملكة العناكب", "boss_shot": "venom"},
	{"id": "ice", "name": "أرض الجليد", "need": 6, "mobs": ["yeti", "ice", "skeleton", "bat"], "boss": "yeti", "bn": "اليتي الجبار", "boss_shot": "frost"},
	{"id": "cave", "name": "كهف البلور", "need": 8, "mobs": ["bat", "spider", "purple", "bones"], "boss": "bones", "bn": "ملك العظام", "boss_shot": "orb"},
	{"id": "city", "name": "المدينة المهجورة", "need": 10, "mobs": ["zombie", "drone", "robot", "zombie"], "boss": "robot", "bn": "الآلي المدمّر", "boss_shot": "plasma"},
	{"id": "grave", "name": "وادي الأشباح", "need": 12, "mobs": ["ghost", "bones", "zombie", "skeleton"], "boss": "ghost", "bn": "ملك الأشباح", "boss_shot": "orb"},
	{"id": "volcano", "name": "البركان", "need": 14, "mobs": ["imp", "fire", "orc", "imp"], "boss": "dragon", "bn": "تنين النار", "boss_shot": "fire"},
	{"id": "sky", "name": "الجزر الطائرة", "need": 16, "mobs": ["bat", "ghost", "knight", "imp"], "boss": "ice", "bn": "تنين العاصفة", "boss_shot": "frost"},
	{"id": "fortress", "name": "القلعة القديمة", "need": 18, "mobs": ["knight", "orc", "imp", "robot"], "boss": "golem", "bn": "حارس القلعة", "boss_shot": "rock"},
]
const START := {"warrior": "w_sword", "archer": "w_bow", "mage": "w_staff", "rogue": "w_dagger"}

const TASKS := {
	"kill": ["اهزم 10 وحوش", 10, 120], "coin": ["اجمع 40 عملة في المغامرات", 40, 100],
	"mini": ["العب لعبتين مصغرتين", 2, 120], "chat": ["تحدث مع 3 شخصيات", 3, 80],
	"emote": ["استخدم 5 حركات تعبيرية", 5, 60], "stage": ["أكمل مرحلة واحدة", 1, 150],
}

const ACHV := {
	"first": ["الخطوة الأولى", "أكمل أول مرحلة", "footprints"], "k50": ["صائد الوحوش", "اهزم 50 وحشاً", "swords"],
	"war": ["بطل الحرب", "اصمد 10 موجات", "shield"], "arms": ["مخزن السلاح", "امتلك 5 أسلحة", "axe"],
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
		"inv": {"potion": 3, "o_blue": 1, "h_none": 1, "flower": 1, "w_pistol": 1}, "weapon": "", "outfit": "o_blue", "hat": "h_none",
		"friends": {}, "requests": ["sara", "khaled"], "best": "", "muted": [], "blocked": [], "reports": [],
		"chats": {}, "love": {"partner": "", "since": 0, "memories": [], "asked": {}, "pref": ""},
		"done": {}, "score": {}, "stats": {"kill": 0, "stages": 0, "pie": 0, "emotes": 0, "dates": 0, "waves": 0}, "achv": [],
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
	Mic.wipe()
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
	if weapons().size() >= 5: award("arms")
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

## Weapons the player can use: the class weapon first, then the rest by price.
func weapons() -> Array:
	var out := [START[s.cls]]
	for id in ITEMS:
		if ITEMS[id].cat == "weapon" and count(id) > 0 and not out.has(id): out.append(id)
	return out

func weapon() -> String:
	return s.weapon if s.weapon != "" and weapons().has(s.weapon) else START[s.cls]

## Damage of one hit. Levels add the same damage per second to every weapon.
func atk(id := "") -> float:
	var w: Dictionary = ITEMS[id if id != "" else weapon()]
	return w.dmg + (s.lvl - 1) * 6.0 * w.cd / w.get("n", 1)

## Strength of skills and companions, independent of the weapon.
func power() -> float:
	return 17.0 + (s.lvl - 1) * 2.0

func region(id: String) -> Dictionary:
	for g in REGIONS:
		if g.id == id: return g
	return REGIONS[0]

func region_open(g: Dictionary) -> bool:
	return stages_done() >= g.need or s.done.has(g.id + "1")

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
