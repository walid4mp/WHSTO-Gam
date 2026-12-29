extends Screen
## Creates a profile stored on this phone only. No password, e-mail or real name is asked for.

var _name: LineEdit
var _year: LineEdit

func build() -> void:
	bg("castle", 0.15)
	foot(img(root, Rect2(112, 40, 420, 540), "art/zayd.png"))
	img(root, Rect2(8, 6, 210, 110), "art/logo.png")
	var p := panel(root, Rect2(470, 40, 760, 500))
	label(p, Rect2(0, 14, 760, 48), "مرحباً بك في WHSTO", 32, "#ffd77a")
	rlabel(p, Rect2(400, 78, 320, 30), "اسمك داخل اللعبة (اسم مستعار)", 18)
	_name = field(p, Rect2(400, 110, 320, 52), "مثال: بطل النجوم", 14)
	rlabel(p, Rect2(40, 78, 320, 30), "سنة الميلاد", 18)
	_year = field(p, Rect2(40, 110, 320, 52), "مثال: 2000", 4)
	_year.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	var q := panel(p, Rect2(40, 184, 680, 116), "#17306ecc", "#5b8cff", 14)
	img_icon(q, Rect2(622, 34, 44, 44), "shield", "#7fe0ff")
	rlabel(q, Rect2(16, 6, 592, 104), "لا نطلب اسمك الحقيقي أو بريدك أو كلمة مرور. بياناتك محفوظة على هاتفك فقط، وسنة الميلاد لضبط المحتوى المناسب لعمرك.", 18, "#dbe6ff", true)
	btn(p, Rect2(210, 320, 340, 70), "إنشاء الشخصية", "gold", _create, "user-plus", 28)
	btn(p, Rect2(250, 408, 260, 54), "اللعب كضيف", "blue", _guest, "gamepad-2", 22)

func _create() -> void:
	var n := _name.text.strip_edges()
	if n.length() < 2:
		toast("اكتب اسماً من حرفين على الأقل", "triangle-alert"); return
	var bad := Game.check_message(n)
	if bad != "":
		toast(bad, "shield"); return
	var digits := ""
	for c in _year.text:
		var i := "٠١٢٣٤٥٦٧٨٩".find(c)
		digits += str(i) if i >= 0 else c
	var now := int(Time.get_date_dict_from_system().year)
	if not digits.is_valid_int() or int(digits) < now - 100 or int(digits) > now - 5:
		toast("اكتب سنة ميلاد صحيحة", "triangle-alert"); return
	Game.s.name = n
	Game.s.birth = int(digits)
	Game.save()
	Nav.go("character_select", {}, false)

func _guest() -> void:
	# No birth year: the game treats guests as minors, so romance stays locked.
	Game.s.name = "ضيف%d" % randi_range(100, 999)
	Game.s.birth = 0
	Game.save()
	Nav.go("character_select", {}, false)

func on_back() -> void:
	Nav.go("splash", {}, false)
