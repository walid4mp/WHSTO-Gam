extends Node
## Player state, saved on the device only. Nothing is sent to a server.

signal changed

const PATH := "user://save.json"
const ADULT := 18

const CLASSES := {
	"warrior": {"name": "المحارب", "hp": 130, "atk": 16, "spd": 300, "ranged": false, "cd": 0.34, "desc": "قوي ويتحمل الضربات", "bars": [9, 5, 3]},
	"archer": {"name": "الرامية", "hp": 125, "atk": 21, "spd": 330, "ranged": true, "cd": 0.32, "desc": "سهام سريعة من بعيد", "bars": [6, 8, 4]},
	"mage": {"name": "الساحرة", "hp": 125, "atk": 28, "spd": 290, "ranged": true, "cd": 0.5, "desc": "كرات سحرية قوية", "bars": [8, 4, 10]},
	"rogue": {"name": "الظل", "hp": 112, "atk": 12, "spd": 370, "ranged": false, "cd": 0.22, "desc": "الأسرع في الضرب والحركة", "bars": [6, 10, 5]},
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
	"o_viking": {"name": "الفايكنج", "cat": "outfit", "price": 900, "icon": "shirt", "col": "gold", "skin": "viking", "desc": "قرون وفراء الشمال"},
	"o_doctor": {"name": "الطبيب", "cat": "outfit", "price": 600, "icon": "shirt", "col": "blue", "skin": "doctor", "desc": "معطف أبيض وقبعة"},
	"o_tux": {"name": "بدلة السهرة", "cat": "outfit", "price": 950, "icon": "shirt", "col": "gray", "skin": "tux", "desc": "قبعة عالية وأناقة"},
	"o_bee": {"name": "النحلة المرحة", "cat": "outfit", "price": 1000, "icon": "shirt", "col": "gold", "skin": "bee", "desc": "أجنحة وقرون استشعار"},
	"o_racer": {"name": "بطل السباق", "cat": "outfit", "price": 1250, "icon": "shirt", "col": "red", "skin": "racer", "desc": "خوذة وبدلة سباق"},
	"o_assassin": {"name": "ظل القلعة", "cat": "outfit", "price": 1700, "icon": "shirt", "col": "gray", "skin": "assassin", "desc": "قلنسوة وعباءة"},
	"o_toxic": {"name": "صائد السموم", "cat": "outfit", "price": 1900, "icon": "shirt", "col": "green", "skin": "toxic", "desc": "قناع ومحرك نفاث"},
	"o_pharaoh": {"name": "الفرعون", "cat": "outfit", "price": 2400, "icon": "shirt", "col": "gold", "skin": "pharaoh", "desc": "تاج الذهب القديم"},
	"o_king": {"name": "ملك الممالك", "cat": "outfit", "price": 3000, "icon": "shirt", "col": "red", "skin": "king", "desc": "تاج مرصّع وعباءة"},
	"o_titan": {"name": "العملاق الفولاذي", "cat": "outfit", "price": 3800, "icon": "shirt", "col": "gray", "skin": "titan", "desc": "درع ثقيل وعباءة"},
	"o_shadow": {"name": "سيد الظلال", "cat": "outfit", "price": 120, "cur": "gem", "icon": "shirt", "col": "purple", "skin": "shadow", "desc": "زي نادر بالجواهر"},
	"o_ice": {"name": "ملكة الجليد", "cat": "outfit", "price": 140, "cur": "gem", "icon": "shirt", "col": "blue", "skin": "ice", "desc": "تاج من الجليد"},
	"o_phoenix": {"name": "طائر النار", "cat": "outfit", "price": 150, "cur": "gem", "icon": "shirt", "col": "red", "skin": "phoenix", "desc": "أجنحة من لهب"},
	"o_mecha": {"name": "الآلي المجنح", "cat": "outfit", "price": 180, "cur": "gem", "icon": "shirt", "col": "blue", "skin": "mecha", "desc": "أقوى مظهر آلي"},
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
	"w_trident": {"name": "رمح البحار", "cat": "weapon", "price": 1300, "icon": "swords", "col": "blue", "kind": "melee", "dmg": 34, "cd": 0.4, "reach": 158, "desc": "ثلاث شعب وطول كبير"},
	"w_deagle": {"name": "المسدس الذهبي", "cat": "weapon", "price": 1300, "icon": "crosshair", "col": "gold", "kind": "gun", "dmg": 34, "cd": 0.36, "spd": 1350, "shot": "bullet", "tip": 38, "snd": "gun", "desc": "طلقة ثقيلة ودقيقة"},
	"w_twinblade": {"name": "النصل المزدوج", "cat": "weapon", "price": 1800, "icon": "swords", "col": "gold", "kind": "melee", "dmg": 20, "cd": 0.2, "reach": 108, "desc": "ضربات متلاحقة"},
	"w_smg": {"name": "رشاش خفيف", "cat": "weapon", "price": 2000, "icon": "crosshair", "col": "red", "kind": "gun", "dmg": 10, "cd": 0.09, "spd": 1200, "shot": "bullet", "tip": 40, "snd": "smg", "spread": 0.09, "desc": "سريع وخفيف"},
	"w_mace": {"name": "صولجان الشوك", "cat": "weapon", "price": 2100, "icon": "swords", "col": "gray", "kind": "melee", "dmg": 60, "cd": 0.62, "reach": 118, "fx": "quake", "desc": "يهز الأرض مع كل ضربة"},
	"w_scythe": {"name": "منجل الليل", "cat": "weapon", "price": 2600, "icon": "swords", "col": "purple", "kind": "melee", "dmg": 47, "cd": 0.44, "reach": 154, "fx": "ice", "desc": "واسع ويجمّد الوحوش"},
	"w_grenade": {"name": "قاذف القنابل", "cat": "weapon", "price": 2700, "icon": "bomb", "col": "green", "kind": "gun", "dmg": 72, "cd": 0.8, "spd": 760, "shot": "grenade", "tip": 50, "snd": "rocket", "boom": 125, "desc": "قنبلة تطير بقوس"},
	"w_sniper": {"name": "بندقية القناص", "cat": "weapon", "price": 3000, "icon": "crosshair", "col": "green", "kind": "gun", "dmg": 125, "cd": 1.1, "spd": 2100, "shot": "bullet", "tip": 76, "snd": "sniper", "pierce": true, "desc": "طلقة واحدة تكفي"},
	"w_flame": {"name": "قاذف اللهب", "cat": "weapon", "price": 3400, "icon": "flame", "col": "red", "kind": "gun", "dmg": 9, "cd": 0.07, "spd": 540, "shot": "flame", "tip": 54, "snd": "flame", "spread": 0.12, "life": 0.42, "pierce": true, "fx": "fire", "desc": "نار متواصلة من قريب"},
	"w_saber": {"name": "سيف الضوء", "cat": "weapon", "price": 4500, "icon": "zap", "col": "green", "kind": "melee", "dmg": 34, "cd": 0.24, "reach": 132, "snd": "saber", "desc": "شعاع يقطع كل شيء"},
	"w_plasma": {"name": "مدفع البلازما", "cat": "weapon", "price": 100, "cur": "gem", "icon": "crosshair", "col": "pink", "kind": "gun", "dmg": 40, "cd": 0.26, "spd": 1050, "shot": "plasma", "tip": 56, "snd": "plasma", "pierce": true, "desc": "كرات طاقة تخترق"},
	"w_dragon": {"name": "ناب التنين", "cat": "weapon", "price": 120, "cur": "gem", "icon": "flame", "col": "red", "kind": "melee", "dmg": 60, "cd": 0.36, "reach": 140, "fx": "fire", "desc": "سيف أسطوري يحرق"},
	"h_none": {"name": "بدون إضافة", "cat": "hat", "price": 0, "icon": "ban", "col": "gray", "desc": "بلا تاج أو أجنحة"},
	"h_crown": {"name": "تاج الملك", "cat": "hat", "price": 1000, "art": "crown", "icon": "crown", "col": "gold", "desc": "يظهر فوق رأسك"},
	"h_wings": {"name": "أجنحة النصر", "cat": "hat", "price": 1500, "art": "wings", "icon": "zap", "col": "blue", "desc": "تظهر خلف ظهرك"},
	"d_wave": {"name": "رقصة الموجة", "cat": "dance", "price": 300, "icon": "waves", "col": "blue", "desc": "حركة تعبيرية جديدة"},
	"d_robot": {"name": "رقصة الروبوت", "cat": "dance", "price": 450, "icon": "zap", "col": "purple", "desc": "حركة تعبيرية مضحكة"},
	"d_clap": {"name": "رقصة التصفيق", "cat": "dance", "price": 400, "icon": "hand", "col": "gold", "desc": "رقصة خاصة للساحات والمعارك"},
	"d_floss": {"name": "رقصة الأرجحة", "cat": "dance", "price": 500, "icon": "shuffle", "col": "pink", "desc": "رقصة خاصة للساحات والمعارك"},
	"d_moon": {"name": "مشية القمر", "cat": "dance", "price": 600, "icon": "footprints", "col": "navy", "desc": "رقصة خاصة للساحات والمعارك"},
	"d_spin": {"name": "دوران البطل", "cat": "dance", "price": 700, "icon": "rotate-cw", "col": "blue", "desc": "رقصة خاصة للساحات والمعارك"},
	"d_disco": {"name": "رقصة الديسكو", "cat": "dance", "price": 800, "icon": "sparkles", "col": "purple", "desc": "رقصة خاصة للساحات والمعارك"},
	"d_shuffle": {"name": "الأقدام السريعة", "cat": "dance", "price": 900, "icon": "zap", "col": "green", "desc": "رقصة خاصة للساحات والمعارك"},
	"d_dabke": {"name": "الدبكة", "cat": "dance", "price": 1000, "icon": "users", "col": "red", "desc": "رقصة خاصة للساحات والمعارك"},
	"d_victory": {"name": "رقصة الأبطال", "cat": "dance", "price": 40, "cur": "gem", "icon": "trophy", "col": "gold", "desc": "رقصة نادرة بالجواهر"},
	"x_five": {"name": "كفك!", "cat": "duo", "price": 0, "icon": "hand", "col": "gold", "desc": "رقصة ثنائية مع صديق"},
	"x_mirror": {"name": "رقصة المرآة", "cat": "duo", "price": 400, "icon": "repeat", "col": "blue", "desc": "رقصة ثنائية مع صديق"},
	"x_train": {"name": "قطار الأصدقاء", "cat": "duo", "price": 500, "icon": "users-round", "col": "green", "desc": "رقصة ثنائية مع صديق"},
	"x_bump": {"name": "رقصة الأكتاف", "cat": "duo", "price": 600, "icon": "party-popper", "col": "pink", "desc": "رقصة ثنائية مع صديق"},
	"x_spin": {"name": "الدوران معاً", "cat": "duo", "price": 700, "icon": "rotate-cw", "col": "purple", "desc": "رقصة ثنائية مع صديق"},
	"l_hands": {"name": "يداً بيد", "cat": "love", "price": 0, "icon": "heart-handshake", "col": "pink", "desc": "رقصة ثنائية مع شريكك"},
	"l_hug": {"name": "عناق دافئ", "cat": "love", "price": 500, "icon": "hand-heart", "col": "pink", "desc": "رقصة ثنائية مع شريكك"},
	"l_kiss": {"name": "قبلة على الخد", "cat": "love", "price": 800, "icon": "heart", "col": "pink", "desc": "رقصة ثنائية مع شريكك"},
	"l_waltz": {"name": "رقصة الفالس", "cat": "love", "price": 1000, "icon": "music", "col": "pink", "desc": "رقصة ثنائية مع شريكك"},
}

const REGIONS := [
	{"id": "forest", "story": "الغيلان قطعت طريق القرية، والملك يجلس فوق الغنائم.", "name": "الغابة", "need": 0, "mobs": ["goblin", "green", "goblin", "bat", "spider"], "boss": "orc", "bn": "ملك الغيلان", "boss_shot": "rock"},
	{"id": "desert", "story": "تحت الرمال صوت حفر... والعقرب لا ينام.", "name": "الصحراء", "need": 2, "mobs": ["mummy", "scorpion", "fire", "skeleton"], "boss": "scorpion", "bn": "العقرب العملاق", "boss_shot": "venom"},
	{"id": "swamp", "story": "خيوط العناكب غطّت الأشجار. لا تلمس شيئاً لزجاً.", "name": "المستنقع", "need": 4, "mobs": ["zombie", "spider", "purple", "ghost"], "boss": "spider", "bn": "ملكة العناكب", "boss_shot": "venom"},
	{"id": "ice", "story": "العاصفة لا تهدأ ما دام اليتي غاضباً.", "name": "أرض الجليد", "need": 6, "mobs": ["yeti", "ice", "skeleton", "bat"], "boss": "yeti", "bn": "اليتي الجبار", "boss_shot": "frost"},
	{"id": "cave", "story": "البلور يضيء الطريق، والعظام تتحرك وحدها.", "name": "كهف البلور", "need": 8, "mobs": ["bat", "spider", "purple", "bones"], "boss": "bones", "bn": "ملك العظام", "boss_shot": "orb"},
	{"id": "city", "story": "رحل الجميع وبقيت الآلات تعمل.", "name": "المدينة المهجورة", "need": 10, "mobs": ["zombie", "drone", "robot", "zombie"], "boss": "robot", "bn": "الآلي المدمّر", "boss_shot": "plasma"},
	{"id": "grave", "story": "الليلة يجتمع الأشباح، وأنت الضيف.", "name": "وادي الأشباح", "need": 12, "mobs": ["ghost", "bones", "zombie", "skeleton"], "boss": "ghost", "bn": "ملك الأشباح", "boss_shot": "orb"},
	{"id": "volcano", "story": "التنين استيقظ جائعاً، والأرض تغلي.", "name": "البركان", "need": 14, "mobs": ["imp", "fire", "orc", "imp"], "boss": "dragon", "bn": "تنين النار", "boss_shot": "fire"},
	{"id": "sky", "story": "جزر معلّقة وعاصفة لها أجنحة.", "name": "الجزر الطائرة", "need": 16, "mobs": ["bat", "ghost", "knight", "imp"], "boss": "ice", "bn": "تنين العاصفة", "boss_shot": "frost"},
	{"id": "fortress", "story": "وراء هذه البوابة ينام الحارس القديم.", "name": "القلعة القديمة", "need": 18, "mobs": ["knight", "orc", "imp", "robot"], "music": "battle", "boss": "golem", "bn": "حارس القلعة", "boss_shot": "rock"},
	{"id": "jungle", "story": "معبد منسي وسط الأدغال، وصنم فتح عينيه.", "name": "الأدغال", "need": 20, "mobs": ["monkey", "plant", "monkey", "parrot", "spider"], "boss": "idol", "bn": "صنم المعبد", "boss_shot": "fire"},
	{"id": "sea", "story": "سفينة غارقة وكنز يحرسه ألف مجس... أو ستة.", "name": "أعماق البحر", "need": 23, "grav": 1300.0, "music": "sea", "mobs": ["crab", "piranha", "jelly", "crab", "ice"], "boss": "kraken", "bn": "الأخطبوط العملاق", "boss_shot": "orb"},
	{"id": "pirate", "story": "القراصنة رسوا في الخليج، والمدافع جاهزة.", "name": "خليج القراصنة", "need": 26, "music": "pirate", "mobs": ["pirate", "gunner", "parrot", "pirate", "crab"], "boss": "captain", "bn": "القبطان الأسود", "boss_shot": "rock"},
	{"id": "candy", "story": "كل شيء هنا يؤكل، وكل شيء هنا يحاول أكلك.", "name": "مملكة الحلوى", "need": 29, "music": "candy", "mobs": ["ginger", "lolly", "cupcake", "ginger", "purple"], "boss": "cake", "bn": "ملك الكعك", "boss_shot": "plasma"},
	{"id": "mine", "story": "حفروا عميقاً جداً، فاستيقظت الصخور.", "name": "منجم الذهب", "need": 32, "music": "cave", "mobs": ["mole", "rocky", "bat", "mole", "spider"], "boss": "mole", "bn": "ملك المناجم", "boss_shot": "rock"},
	{"id": "space", "story": "الإشارة جاءت من القمر: تعالوا إن كنتم تجرؤون.", "name": "محطة الفضاء", "need": 35, "grav": 1180.0, "music": "space", "mobs": ["alien", "ufo", "brute", "alien", "brute"], "boss": "alien", "bn": "إمبراطور الفضاء", "boss_shot": "laser"},
]
const START := {"warrior": "w_sword", "archer": "w_bow", "mage": "w_staff", "rogue": "w_dagger"}

const TASKS := {
	"kill": ["اهزم 10 وحوش", 10, 120], "coin": ["اجمع 40 عملة في المغامرات", 40, 100],
	"mini": ["العب لعبتين مصغرتين", 2, 120], "chat": ["تحدث مع 3 شخصيات", 3, 80],
	"emote": ["استخدم 5 حركات تعبيرية", 5, 60], "stage": ["أكمل مرحلة واحدة", 1, 150],
	"boss": ["اهزم زعيماً", 1, 220], "wave": ["اصمد 5 موجات في الحرب", 5, 180], "door": ["اخرج من متاهة", 1, 130],
	"chest": ["افتح صندوقين", 2, 130], "voice": ["أطلق صرخة الحرب بالمايك أو الزر", 1, 70], "kill2": ["اهزم 40 وحشاً", 40, 260],
	"goal": ["حقق 3 أهداف جانبية", 3, 200], "gather": ["اجمع 5 أغراض للشخصيات", 5, 150], "contract": ["أنجز طلباً لإحدى الشخصيات", 1, 240], "trap": ["تجاوز 15 فخاً", 15, 120], "far": ["أكمل مرحلة في خريطة جديدة عليك", 1, 260],
}

## Weekly missions: text, goal, gold, gems. They count the same events as the daily ones.
const WEEK := {
	"kill": ["اهزم 250 وحشاً هذا الأسبوع", 250, 900, 12], "stage": ["أكمل 15 مرحلة", 15, 900, 12], "boss": ["اهزم 4 زعماء", 4, 1000, 14],
	"chest": ["افتح 20 صندوقاً", 20, 700, 10], "door": ["اخرج من 8 متاهات", 8, 700, 10], "wave": ["اصمد 25 موجة", 25, 900, 12],
	"goal": ["حقق 15 هدفاً جانبياً", 15, 1000, 15], "contract": ["أنجز 3 طلبات", 3, 1000, 15], "emote": ["ارقص 25 مرة", 25, 500, 8], "mini": ["العب 10 ألعاب مصغرة", 10, 700, 10],
}
## Seven welcome gifts. Missing a day never takes anything away.
const GIFTS := [["coin", 100], ["gem", 3], ["potion", 2], ["coin", 300], ["gem", 6], ["cake", 1], ["gem", 15]]

const ACHV := {
	"first": ["الخطوة الأولى", "أكمل أول مرحلة", "footprints"], "k50": ["صائد الوحوش", "اهزم 50 وحشاً", "swords"],
	"war": ["بطل الحرب", "اصمد 10 موجات", "shield"], "arms": ["مخزن السلاح", "امتلك 5 أسلحة", "axe"],
	"boss": ["حارس مهزوم", "اهزم زعيم القلعة", "crown"], "social": ["محبوب الجميع", "كوّن 4 صداقات", "users"],
	"dance": ["نجم الرقص", "اجمع 1500 في الرقص", "music"], "photo": ["مصور", "التقط أول صورة", "camera"],
	"combo": ["كومبو 20", "حقق سلسلة 20 ضربة", "zap"], "far": ["مستكشف", "أكمل مرحلة في العالم الثاني", "globe"], "space": ["بطل الفضاء", "اهزم إمبراطور الفضاء", "sparkles"],
	"goals": ["دقيق", "حقق 30 هدفاً جانبياً", "target"], "helper": ["صديق الجميع", "أنجز 10 طلبات", "hand-heart"],
	"prank": ["ملك المقالب", "أصب 25 هدفاً بالكعك", "cake-slice"],
}

## Long missions: title, icon, goals, coins and gems for the first goal (they grow with each step).
## Relationships are left out on purpose: nothing about them is ever rewarded.
const MISSIONS := {
	"kill": ["هزيمة الوحوش: %d", "swords", [25, 100, 300, 800, 2000], 100, 2], "stages": ["المراحل المكتملة: %d", "flag", [3, 8, 15, 22, 28, 37, 46], 150, 3],
	"boss": ["هزيمة الزعماء: %d", "skull", [1, 4, 10, 25], 200, 4], "waves": ["الوصول إلى الموجة %d", "shield", [5, 10, 15, 25], 150, 3],
	"door": ["الخروج من المتاهات: %d", "door-open", [1, 5, 15, 40], 120, 2], "chest": ["فتح الصناديق: %d", "key", [3, 12, 40, 100], 100, 2],
	"trap": ["تجاوز الفخاخ: %d", "triangle-alert", [20, 80, 250, 700], 100, 2], "arms": ["الأسلحة المملوكة: %d", "axe", [4, 8, 14, 22], 150, 3],
	"skins": ["السكنات المملوكة: %d", "shirt", [3, 7, 14, 25], 150, 3], "moves": ["الرقصات المملوكة: %d", "music", [2, 5, 9], 150, 3],
	"level": ["اصل إلى المستوى %d", "award", [5, 10, 20, 35], 150, 3], "combo": ["حقق كومبو %d", "zap", [15, 35, 70], 120, 2],
	"friends": ["عدد الأصدقاء: %d", "users", [2, 5], 100, 2], "emotes": ["مرات الرقص: %d", "party-popper", [10, 50, 200], 80, 1],
	"pie": ["إصابات الكعك: %d", "cake-slice", [10, 60, 200], 100, 2], "race": ["نقاط السباق: %d", "footprints", [500, 800, 950], 120, 2],
	"dance": ["نقاط تحدي الرقص: %d", "music", [600, 1500, 2600], 120, 2], "jump": ["ارتفاع برج القفز: %d", "chevrons-up", [80, 200, 380], 120, 2],
	"goals": ["الأهداف الجانبية: %d", "target", [5, 20, 50, 90, 138], 120, 3], "contracts": ["طلبات الشخصيات: %d", "messages-square", [2, 8, 18, 30], 200, 4],
	"gather": ["الأغراض المجموعة: %d", "backpack", [8, 30, 60], 100, 2], "rescue": ["الأصدقاء الذين أنقذتهم: %d", "key", [1, 3, 5], 200, 4],
	"maps": ["الخرائط المفتوحة: %d", "map", [3, 6, 10, 13, 16], 150, 3], "spins": ["لفات العجلات: %d", "ferris-wheel", [3, 15, 50], 80, 2], "gifts": ["الهدايا اليومية: %d", "gift", [3, 7, 21, 60], 100, 3],
}
const RARE := ["o_shadow", "o_ice", "o_phoenix", "o_mecha", "w_plasma", "w_dragon", "d_victory"]
## Prize wheels: [text, icon, colour, chance in percent, what, amount]. The chances are shown in the game.
const WHEELS := {
	"gold": {"name": "عجلة الذهب", "price": 200, "cur": "coin", "prizes": [["100", "coins", "#e0a020", 22, "coin", 100], ["جرعتان", "heart", "#d84a5e", 18, "potion", 2], ["250", "coins", "#3a7bd8", 18, "coin", 250], ["3 جواهر", "gem", "#2a9a6a", 16, "gem", 3], ["كعكة", "cake-slice", "#c85aa0", 8, "cake", 1], ["600", "coins", "#7a4ad8", 9, "coin", 600], ["8 جواهر", "gem", "#1a90b8", 7, "gem", 8], ["عشوائي", "gift", "#e8662a", 2, "item", 1]]},
	"gem": {"name": "عجلة الجواهر", "price": 10, "cur": "gem", "prizes": [["500", "coins", "#e0a020", 26, "coin", 500], ["5 جواهر", "gem", "#1a90b8", 20, "gem", 5], ["1200", "coins", "#3a7bd8", 16, "coin", 1200], ["5 جرعات", "heart", "#d84a5e", 14, "potion", 5], ["15 جوهرة", "gem", "#2a9a6a", 10, "gem", 15], ["رقصة", "music", "#c85aa0", 6, "dance", 1], ["نادر!", "sparkles", "#7a2ad8", 5, "rare", 1], ["40 جوهرة", "gem", "#e8662a", 3, "gem", 40]]},
}
const PITY := 20      # a rare prize is certain at the latest on this gem spin
const MODS := {
	"": ["بدون مفاجآت", "check"], "gold2": ["عملات مضاعفة", "coins"], "moon": ["جاذبية القمر", "sparkles"], "fury": ["ضربات أقوى للجميع", "flame"], "arms": ["سلاح مفاجئ", "axe"], "fast": ["سرعة خارقة", "zap"],
}

var s := {}

func _ready() -> void:
	s = _fresh()
	load_save()
	apply_settings()

func _fresh() -> Dictionary:
	return {
		"name": "", "birth": 0, "cls": "warrior", "lvl": 1, "xp": 0, "coins": 300, "gems": 20, "missions": {}, "wheel": {"day": "", "pity": 0}, "swap": {"day": "", "n": 0}, "goals": {}, "contracts": {}, "week": {"id": "", "n": {}, "claimed": []}, "gift": {"day": "", "n": 0}, "ads": {"day": "", "n": {}},
		"inv": {"potion": 3, "o_blue": 1, "h_none": 1, "flower": 1, "w_pistol": 1, "x_five": 1, "l_hands": 1}, "weapon": "", "outfit": "o_blue", "hat": "h_none",
		"friends": {}, "requests": ["sara", "khaled"], "best": "", "muted": [], "blocked": [], "reports": [],
		"chats": {}, "love": {"partner": "", "since": 0, "memories": [], "asked": {}, "pref": ""},
		"done": {}, "score": {}, "stats": {"kill": 0, "stages": 0, "pie": 0, "emotes": 0, "dates": 0, "waves": 0, "boss": 0, "door": 0, "chest": 0, "trap": 0, "gather": 0, "rescue": 0, "spins": 0}, "achv": [],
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
		s.lvl = int(s.lvl); s.coins = int(s.coins); s.gems = int(s.gems); s.xp = int(s.xp); s.birth = int(s.birth)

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

func add_gems(n: int) -> void:
	s.gems += n
	changed.emit()

## Exchange between the two currencies. Gold to gems is limited to twice a day.
func swap_gems() -> bool:
	if s.gems < 10: return false
	s.gems -= 10
	add_coins(400)
	save()
	return true

func swaps_left() -> int:
	return 2 - int(s.swap.n) if s.swap.day == today() else 2

func swap_coins() -> bool:
	if s.coins < 1000 or swaps_left() <= 0: return false
	s.swap = {"day": today(), "n": 3 - swaps_left()}
	s.coins -= 1000
	add_gems(5)
	save()
	return true

# --- wheels ---
func free_spin() -> bool:
	return s.wheel.day != today()

## Pays and picks a prize. Returns [index, text] or an empty array when the player cannot pay.
func spin(k: String, roll := -1.0, paid := false) -> Array:
	var w: Dictionary = WHEELS[k]
	if paid: pass               # this spin was already earned
	elif k == "gold" and free_spin(): s.wheel.day = today()
	elif (s.gems if w.cur == "gem" else s.coins) < w.price: return []
	elif w.cur == "gem": s.gems -= w.price
	else: s.coins -= w.price
	s.stats.spins += 1
	var i := 0
	var r := roll if roll >= 0 else randf() * 100.0
	for q in w.prizes.size():
		i = q
		r -= w.prizes[q][3]
		if r < 0: break
	if k == "gem":
		s.wheel.pity = int(s.wheel.pity) + 1
		if s.wheel.pity >= PITY: i = 6
		if w.prizes[i][4] == "rare": s.wheel.pity = 0
	var p: Array = w.prizes[i]
	var msg := ""
	match p[4]:
		"coin": s.coins += p[5]; msg = "%d عملة ذهبية" % p[5]
		"gem": s.gems += p[5]; msg = "%d جواهر" % p[5]
		"potion", "cake": s.inv[p[4]] = count(p[4]) + p[5]; msg = "%s ×%d" % [ITEMS[p[4]].name, p[5]]
		_:
			var pool: Array = RARE if p[4] == "rare" else ITEMS.keys().filter(func(id): return ITEMS[id].cat == "dance" if p[4] == "dance" else (ITEMS[id].cat in ["outfit", "weapon"] and ITEMS[id].price <= 1500))
			pool = pool.filter(func(id): return count(id) == 0 and (p[4] == "rare" or ITEMS[id].get("cur", "") == ""))
			if pool.is_empty():
				var alt: int = {"rare": 3000, "dance": 700, "item": 900}[p[4]]
				s.coins += alt; msg = "تملك كل الجوائز هنا، فأخذت %d عملة" % alt
			else:
				var id: String = pool.pick_random()
				s.inv[id] = 1; msg = ITEMS[id].name
	save()
	return [i, msg]

# --- missions ---
func mission_value(k: String) -> int:
	match k:
		"stages": return stages_done()
		"arms": return weapons().size()
		"skins": return ITEMS.keys().filter(func(i): return ITEMS[i].cat == "outfit" and count(i) > 0).size()
		"moves": return ITEMS.keys().filter(func(i): return ITEMS[i].cat in ["dance", "duo"] and count(i) > 0).size()
		"level": return int(s.lvl)
		"goals": return goals_done()
		"contracts": return contracts_done()
		"maps": return REGIONS.filter(region_open).size()
		"gifts": return int(s.gift.n)
		"friends": return s.friends.size()
		"combo", "race", "dance", "jump": return int(s.score.get(k, 0))
	return int(s.stats.get(k, 0))

## The current step of a mission: {step, goal, coins, gems, done (all steps), ready}.
func mission(k: String) -> Dictionary:
	var m: Array = MISSIONS[k]
	var st := int(s.missions.get(k, 0))
	var done: bool = st >= m[2].size()
	var q := mini(st, m[2].size() - 1)
	return {"step": st, "goal": m[2][q], "coins": m[3] * (q + 1) * (q + 1), "gems": m[4] * (q + 1), "done": done, "ready": not done and mission_value(k) >= m[2][q]}

func claim_mission(k: String) -> bool:
	var m := mission(k)
	if not m.ready: return false
	s.missions[k] = m.step + 1
	s.coins += m.coins
	add_gems(m.gems)
	save()
	return true

func claim_day(k: String) -> bool:
	if not daily().has(k) or s.claimed.has(k) or int(s.tasks.get(k, 0)) < TASKS[k][1]: return false
	s.claimed.append(k)
	s.coins += TASKS[k][2]
	add_gems(2)
	save()
	return true

# --- side goals ---
func goals_done() -> int:
	var n := 0
	for k in s.goals:
		for b in 3: n += (int(s.goals[k]) >> b) & 1
	return n

## Saves which goals were met and pays only for new ones. Returns how many are new.
func finish_goals(key: String, met: Array) -> int:
	var old := int(s.goals.get(key, 0))
	var now := old
	var fresh := 0
	for i in 3:
		if met[i] and not (old >> i) & 1:
			now |= 1 << i
			fresh += 1
	s.goals[key] = now
	s.gems += fresh * 2
	if now == 7 and old != 7: s.coins += 200
	if fresh > 0: task("goal", fresh)
	if goals_done() >= 30: award("goals")
	return fresh

# --- requests of the characters ---
func contracts_done() -> int:
	var n := 0
	for k in s.contracts: n += int(s.contracts[k].i)
	return n

## The current request of a character, or an empty dictionary when all are done.
func contract(who: String) -> Dictionary:
	var c: Dictionary = s.contracts.get(who, {"i": 0, "n": 0})
	var i := int(c.i)
	while i < Quests.CHAIN[who].size() and Quests.CHAIN[who][i][0] == "rescue" and s.blocked.has(Quests.CHAIN[who][i][1]): i += 1     # never brings back someone the player blocked
	if i >= Quests.CHAIN[who].size() or s.blocked.has(who): return {}
	var q: Array = Quests.CHAIN[who][i]
	var n: int = mini(int(c.n), q[3]) if i == int(c.i) else 0
	return {"i": i, "q": q, "n": n, "ready": n >= q[3], "coins": 150 + i * 90, "gems": 3 + i}

## Counts progress for every open request that matches. Returns true when something moved.
func contract_hit(kind: String, what: String, region_id: String, n := 1) -> bool:
	var any := false
	for who in Quests.CHAIN:
		var c := contract(who)
		if c.is_empty() or c.ready or c.q[0] != kind or (c.q[2] != "" and c.q[2] != region_id) or (c.q[1] != "" and c.q[1] != what): continue
		s.contracts[who] = {"i": c.i, "n": maxi(c.n, n) if kind == "war" else c.n + n}
		any = true
	return any

func contracts_ready() -> int:
	return Quests.CHAIN.keys().filter(func(w): return contract(w).get("ready", false)).size()

func claim_contract(who: String) -> bool:
	var c := contract(who)
	if c.is_empty() or not c.ready: return false
	s.contracts[who] = {"i": c.i + 1, "n": 0}
	s.coins += c.coins
	add_gems(c.gems)
	add_bond(who, 3)
	task("contract")
	if contracts_done() >= 10: award("helper")
	save()
	return true

# --- weekly missions ---
func week() -> Array:
	var id := str(int((Time.get_unix_time_from_datetime_string(today()) / 86400 + 3) / 7))     # weeks start on Monday
	if s.week.id != id: s.week = {"id": id, "n": {}, "claimed": []}
	var keys := WEEK.keys()
	var r := RandomNumberGenerator.new()
	r.seed = hash("w" + id)
	while keys.size() > 5: keys.remove_at(r.randi() % keys.size())
	return keys

func claim_week(k: String) -> bool:
	if not week().has(k) or s.week.claimed.has(k) or int(s.week.n.get(k, 0)) < WEEK[k][1]: return false
	s.week.claimed.append(k)
	s.coins += WEEK[k][2]
	add_gems(WEEK[k][3])
	save()
	return true

# --- daily gift ---
func gift_ready() -> bool:
	return s.gift.day != today()

func take_gift() -> Array:
	if not gift_ready(): return []
	var g: Array = GIFTS[int(s.gift.n) % 7]
	s.gift = {"day": today(), "n": int(s.gift.n) + 1}
	match g[0]:
		"coin": s.coins += g[1]
		"gem": s.gems += g[1]
		_: s.inv[g[0]] = count(g[0]) + g[1]
	changed.emit()
	save()
	return g

func ready_count() -> int:
	return week().filter(func(k): return not s.week.claimed.has(k) and int(s.week.n.get(k, 0)) >= WEEK[k][1]).size() + MISSIONS.keys().filter(func(k): return mission(k).ready).size() + daily().filter(func(k): return not s.claimed.has(k) and int(s.tasks.get(k, 0)) >= TASKS[k][1]).size()

## A random adventure among the open regions.
func random_args(auto: bool, loop: bool) -> Dictionary:
	var g: Dictionary = REGIONS.filter(region_open).pick_random()
	var a := {"region": g.id, "auto": auto, "loop": loop, "mod": MODS.keys().pick_random()}
	if randf() < 0.35: a.war = true
	else: a.stage = 1 if g.id == "fortress" else randi_range(1, mini(3, 1 + int(s.done.has(g.id + "1")) + int(s.done.has(g.id + "2"))))
	return a

func owned(cat: String) -> Array:
	return ITEMS.keys().filter(func(i): return ITEMS[i].cat == cat and count(i) > 0)

func add_xp(n: int) -> bool:
	s.xp += n
	var up := false
	while s.xp >= xp_need():
		s.xp -= xp_need()
		s.lvl += 1
		s.coins += 50
		s.gems += 2
		up = true
	return up

func xp_need() -> int:
	return 80 + int(s.lvl) * 40

func count(id: String) -> int:
	return int(s.inv.get(id, 0))

func buy(id: String) -> bool:
	var it: Dictionary = ITEMS[id]
	var gem: bool = it.get("cur", "") == "gem"
	if (s.gems if gem else s.coins) < it.price or (not it.cat in ["use", "gift"] and count(id) > 0):
		return false
	if gem: s.gems -= it.price
	else: s.coins -= it.price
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
	while keys.size() > 5:
		keys.remove_at(r.randi() % keys.size())
	return keys

func task(k: String, n := 1) -> void:
	daily()
	s.tasks[k] = int(s.tasks.get(k, 0)) + n
	week()
	s.week.n[k] = int(s.week.n.get(k, 0)) + n

func award(id: String) -> void:
	if s.achv.has(id):
		return
	s.achv.append(id)
	s.coins += 100
	s.gems += 5
	Snd.sfx("gem")
	var sc := get_tree().current_scene
	if sc is Screen:
		sc.toast("إنجاز جديد: %s  +100 و5 جواهر" % ACHV[id][0], "trophy")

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
