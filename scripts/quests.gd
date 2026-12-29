class_name Quests
extends RefCounted
## Side goals of every stage and the chains of requests given by the in-game characters.

## Three side goals per stage, always the same ones for the same stage: [kind, value].
static func goals(region: String, stage: int) -> Array:
	var ri := Game.REGIONS.find(Game.region(region))
	var boss := stage == 3 or region == "fortress"
	var pool := [["coins", 30 + ri * 2], ["combo", 10 + ri / 2], ["nofall", 0], ["chests", 1 if boss else 2], ["fast", 100 + ri * 6], ["nopotion", 0], ["hp", 60], ["star", 2]]
	if not boss: pool.append(["sweep", 85])
	var r := RandomNumberGenerator.new()
	r.seed = hash(region + str(stage) + "goals")
	var out := []
	while out.size() < 3: out.append(pool.pop_at(r.randi() % pool.size()))
	return out

static func goal_text(g: Array) -> String:
	match g[0]:
		"coins": return "اجمع %d عملة" % g[1]
		"combo": return "حقق كومبو %d" % g[1]
		"nofall": return "لا تسقط في أي حفرة"
		"chests": return "افتح %s" % ("صندوقاً" if g[1] == 1 else "صندوقين")
		"fast": return "أنهِ المرحلة في %d ثانية" % g[1]
		"nopotion": return "لا تستخدم أي جرعة"
		"hp": return "أنهِ وصحتك فوق %d%%" % g[1]
		"star": return "استخدم ضربة النجمة مرتين"
	return "اهزم %d%% من الوحوش" % g[1]

const ITEM := {"herb": "زهرة برية", "pearl": "لؤلؤة", "scroll": "خريطة كنز", "bonbon": "حلوى", "ore": "حجر ذهب", "chip": "رقاقة"}

## Chains: [kind, what, region, count, words]. Kinds: gather, hunt, rescue, war (reach a wave), boss.
const CHAIN := {
	"sara": [
		["gather", "herb", "forest", 4, "أريد زهوراً برية من الغابة لأزيّن ساحة اللقاء. هل تجمعها لي؟"],
		["hunt", "spider", "", 8, "العناكب خرّبت نزهتي وأكلت شطيرتي! أبعدها عن الطريق."],
		["rescue", "reem", "ice", 1, "ريم خرجت لتصنع رجل ثلج ولم تعد. ابحث عنها في أرض الجليد!"],
		["gather", "pearl", "sea", 6, "سمعت أن في أعماق البحر لآلئ تضيء. أحضر لي بعضها."],
		["hunt", "jelly", "", 10, "قناديل البحر لا تتركني أسبح بهدوء!"],
		["boss", "", "sea", 1, "الأخطبوط العملاق يظن أن البحر له وحده. أقنعه بالعكس."]],
	"khaled": [
		["hunt", "goblin", "", 8, "الغيلان سرقت قدر الطبخ. لا عشاء حتى تهزمهم!"],
		["gather", "herb", "swamp", 5, "حسائي السري يحتاج زهور المستنقع. لا تسأل عن الرائحة."],
		["boss", "", "desert", 1, "عقرب الصحراء جلس على فرن الخبز. تصرّف!"],
		["gather", "bonbon", "candy", 6, "سأصنع أكبر كعكة في التاريخ. ينقصني القليل من الحلوى."],
		["rescue", "zaki", "candy", 1, "زاكي أكل نصف القلعة فحبسه حراس الحلوى. أنقذه قبل أن يأكل النصف الآخر."],
		["boss", "", "candy", 1, "ملك الكعك يقول إن وصفته أفضل من وصفتي. هذه حرب!"]],
	"zaki": [
		["hunt", "scorpion", "", 6, "العقارب تثقب إطارات سباقي. ستة منها تكفي درساً."],
		["gather", "ore", "cave", 5, "محركي الجديد يحتاج معدناً نادراً من كهف البلور."],
		["war", "", "city", 5, "أراهن أنك لن تصمد خمس موجات في المدينة المهجورة."],
		["rescue", "khaled", "jungle", 1, "خالد ذهب يبحث عن موز للكعكة، فأمسكت به القرود!"],
		["gather", "chip", "space", 6, "أبني سيارة تطير. الرقاقات موجودة في محطة الفضاء فقط."],
		["boss", "", "space", 1, "إمبراطور الفضاء يتحداني في سباق. اهزمه أنت أولاً."]],
	"reem": [
		["hunt", "zombie", "", 8, "قلت نكتة للزومبي فلم يضحك أحد. علّمهم الأدب."],
		["rescue", "nini", "grave", 1, "نيني ذهبت تسجّل أصوات الأشباح... والأشباح أعجبها صوتها!"],
		["gather", "scroll", "desert", 5, "أوراق خريطتي طارت في الصحراء. اجمعها قبل العاصفة."],
		["hunt", "pirate", "", 10, "القراصنة سرقوا كتاب نكاتي. هذا أغلى كنز!"],
		["gather", "scroll", "pirate", 6, "في الخليج قطع خريطة كنز. نقتسم النصف بالنصف؟"],
		["boss", "", "pirate", 1, "القبطان يخفي المفتاح تحت قبعته. لا تسألني كيف عرفت."]],
	"nini": [
		["gather", "chip", "city", 5, "سماعاتي تعطلت. في المدينة المهجورة قطع تصلحها."],
		["hunt", "ghost", "", 8, "الأشباح تصرخ خارج الإيقاع. لا أحتمل هذا!"],
		["war", "", "forest", 8, "سأعزف لك لحناً. اصمد ثماني موجات في الغابة لأنهيه."],
		["hunt", "robot", "", 8, "الآليون يشغّلون أغنية واحدة منذ مئة سنة. أوقفهم."],
		["rescue", "sara", "mine", 1, "سارة تتبّعت صوت الصدى داخل المنجم وضاعت هناك."],
		["boss", "", "mine", 1, "ملك المناجم يحفر وقت نومي. أحتاج ليلة هادئة واحدة."]],
}

static func goal_line(c: Array) -> String:
	match c[0]:
		"gather": return "اجمع %s من %s" % [ITEM[c[1]], Game.region(c[2]).name]
		"hunt": return "اهزم: %s" % MOB_NAME.get(c[1], c[1])
		"rescue": return "أنقذ %s من القفص في %s" % [Game.NPC[c[1]].name, Game.region(c[2]).name]
		"war": return "صل إلى الموجة %d في حرب %s" % [c[3], Game.region(c[2]).name]
	return "اهزم %s في %s" % [Game.region(c[2]).bn, Game.region(c[2]).name]

const MOB_NAME := {"spider": "العناكب", "jelly": "قناديل البحر", "goblin": "الغيلان", "scorpion": "العقارب", "zombie": "الزومبي", "pirate": "القراصنة", "ghost": "الأشباح", "robot": "الآليون"}
