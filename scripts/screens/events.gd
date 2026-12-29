extends Screen

const SEASON := ["مهرجان الشتاء", "مهرجان الشتاء", "عيد الربيع", "عيد الربيع", "عيد الزهور", "صيف الشاطئ", "صيف الشاطئ", "صيف الشاطئ", "سوق الخريف", "سوق الخريف", "ليلة الفوانيس", "مهرجان الثلج"]
const GAMES := {"race": "السباق المجنون", "dance": "تحدي الرقص", "jump": "برج القفز", "pie": "معركة الكعك"}
const RIVAL := {"race": [980, 860, 740, 600, 450], "dance": [2900, 2300, 1700, 1100, 600], "jump": [420, 330, 250, 160, 90], "pie": [60, 48, 36, 24, 12]}

func build() -> void:
	bg("party")
	header("الفعاليات والمسابقات")
	var m := int(Time.get_date_dict_from_system().month) - 1
	var g: String = GAMES.keys()[m % 4]
	var b := panel(root, Rect2(500, 74, 750, 170), "#5a1fa8f0", "#ffc83a")
	img(b, Rect2(20, 6, 150, 158), "art/trophy2.png")
	label(b, Rect2(170, 10, 560, 52), SEASON[m], 38, "#ffd650")
	label(b, Rect2(170, 62, 560, 32), "مسابقة الشهر: " + GAMES[g], 22)
	btn(b, Rect2(330, 102, 240, 56), "شارك الآن", "gold", Nav.go.bind(g), "play", 24)
	var t := panel(root, Rect2(500, 258, 750, 300))
	label(t, Rect2(0, 6, 750, 34), "مهام اليوم", 24, "#ffd77a")
	btn(t, Rect2(12, 4, 170, 38), "كل المهام", "purple", Nav.go.bind("missions"), "", 17)
	var d := Game.daily()
	for i in mini(3, d.size()):
		var k: String = d[i]
		var q: Array = Game.TASKS[k]
		var v := mini(int(Game.s.tasks.get(k, 0)), q[1])
		var r := panel(t, Rect2(14, 46 + i * 82, 722, 74), "#1c2858f0", "#3b4f9c", 12)
		rlabel(r, Rect2(300, 4, 408, 36), q[0], 20)
		bar(r, Rect2(300, 44, 408, 18), v / float(q[1]), "#35c96f")
		label(r, Rect2(196, 34, 96, 34), "%d/%d" % [v, q[1]], 18)
		if Game.s.claimed.has(k):
			btn(r, Rect2(12, 12, 176, 50), "تم الاستلام", "gray", func(): pass, "", 18)
		else:
			btn(r, Rect2(12, 12, 176, 50), "+%d عملة" % q[2], "gold" if v >= q[1] else "navy", _claim.bind(k, v >= q[1]), "", 19)
	var l := panel(root, Rect2(30, 74, 455, 484))
	label(l, Rect2(0, 6, 455, 34), "ترتيب " + GAMES[g], 23, "#ffd77a")
	var e := []
	var ids := ["zaki", "sara", "khaled", "nini", "reem"]
	for i in 5:
		e.append([ids[i], npc_name(ids[i]), RIVAL[g][i]])
	e.append([Game.s.cls, Game.s.name, int(Game.s.score.get(g, 0))])
	e.sort_custom(func(a, c): return a[2] > c[2])
	for i in 6:
		var me: bool = e[i][0] == Game.s.cls
		var r := panel(l, Rect2(12, 46 + i * 66, 431, 60), "#2f6ae8" if me else "#1c2858f0", "#9cc4ff" if me else "#3b4f9c", 12)
		label(r, Rect2(384, 0, 40, 58), str(i + 1), 24, "#ffd650")
		avatar(r, Vector2(330, 5), e[i][0], 50)
		rlabel(r, Rect2(130, 0, 192, 58), e[i][1], 20)
		label(r, Rect2(10, 0, 110, 58), str(e[i][2]), 21, "#9fe8ff")
	label(l, Rect2(10, 446, 435, 32), "المنافسون شخصيات داخل اللعبة", 15, "#cdd6ff")

func _claim(k: String, ok: bool) -> void:
	if not ok:
		toast("أكمل المهمة أولاً", "info"); return
	if not Game.claim_day(k):
		return
	Snd.sfx("win")
	rebuild()
