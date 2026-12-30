extends RefCounted
# 统一内容总表（只登记，不替代各系统自己的数据/存档字段）
# 该进的进：可消耗品→s.items；武器→s.bag/blade；遗物→s.relic；
# 武学→s.known/slots；经脉→s.channels；出身→s.origin；灵根→s.root/s.reveal；
# 支线→s.token；时代→era/profile.saves；剧情文字→T.ERAS/T.SIDE 原文。
# 解锁不是“全都开局可见”：灵根首胜后问灵才显，经脉拜师后开。

const T = preload("res://tales.gd")
const D = preload("res://discipline.gd")

const CONSUMABLES := [
	{"id":"jinchuang","name":"金疮药","effect":"气血 +60","price":12},
	{"id":"yangqi","name":"养气散","effect":"内力 +40","price":10},
	{"id":"jiuhua","name":"九花丸","effect":"气血、内力全部恢复","price":38},
	{"id":"jifeng","name":"疾风露","effect":"立即获得行动机会，下一招后保留六成行动","price":20},
]
const WEAPONS := [
	{"id":"qingshuang","name":"青霜剑","kind":"sword","shape":"青色剑身 · 金色护手 · 剑穗","effect":"流光剑额外迟滞 0.22 行动条"},
	{"id":"zhaoxia","name":"照霞剑","kind":"sword","shape":"橙色剑身 · 金色护手 · 剑穗","effect":"流光剑伤害 +20%"},
	{"id":"yanling","name":"雁翎刀","kind":"saber","shape":"长柄单刃","effect":"普攻重斩，伤害增加三成"},
	{"id":"qimei","name":"齐眉棍","kind":"staff","shape":"硬木长棍","effect":"普通棍击略微推迟目标行动"},
]
const RELICS := [

	{"id":"muyin","name":"半枚木印","era":1},

]
const NARRATIVE_PROPS := ["旧布包","渡票","领米单","真账","船契"]
const NARRATIVE_ERAS := [-1,1,1,1,1]
const SIDE_REWARDS := [4, 7, 7]

static func root_system_unlocked(state: Dictionary) -> bool:
	# 首场主线胜利（stage>=1）后，问灵/灵根入口才出现。
	return int(state.get("stage",-1)) >= 1

static func root_revealed(state: Dictionary) -> bool:
	return int(state.get("reveal",0)) == 1

static func meridians_unlocked(state: Dictionary) -> bool:
	# 拜师（s.master 非空）后才开八脉三关。
	return not str(state.get("master","")).is_empty()

static func root_outcome(root: int, fate: int, era: int, origin: int) -> int:
	# 首胜后的第一次问灵。0=随缘，1=五行灵根，2=水系天灵根。
	if int(root) != 0: return int(root)
	if int(fate) <= 3 or int(era) == 0: return 1
	if int(origin) == 1 or int(fate) >= 8: return 2
	return 0

static func side_unlocked(state: Dictionary, era: int) -> bool:
	return int(state.get("era", -1)) == era or era == 0

static func _entry(kind: String, id: String, name: String, bucket: String, unlocked: bool, extra: Dictionary = {}) -> Dictionary:
	var e := {"kind":kind, "id":id, "name":name, "bucket":bucket, "unlocked":unlocked}
	e.merge(extra, true)
	return e

static func catalog(state: Dictionary = {}, profile: Dictionary = {}) -> Array:
	var out: Array = []
	var items: Array = state.get("items", [0,0,0,0])
	for i in CONSUMABLES.size():
		var c: Dictionary = CONSUMABLES[i]
		out.append(_entry("item.consumable", c.id, c.name, "s.items[]", int(items[i] if i < items.size() else 0) > 0,
			{"text":c.effect, "price":c.price}))
	for i in WEAPONS.size():
		var w: Dictionary = WEAPONS[i]
		var bag: Array = state.get("bag", [])
		out.append(_entry("item.weapon", w.id, w.name, "s.bag/blade", w.name in bag or int(state.get("blade",0)) == i+1,
			{"text":w.shape, "effect":w.effect}))
	for i in RELICS.size():
		var r: Dictionary = RELICS[i]
		out.append(_entry("item.relic", r.id, r.name, "s.relic/ERAS.relic", int(state.get("era",-1))==r.era and int(state.get("stage",-1))>0,
			{"era":T.ERAS[r.era].name, "note":"剧情遗物；取得后在总录留名，不进背包"}))
	for i in NARRATIVE_PROPS.size():
		var nour: bool = i == 0 or (int(state.get("stage",-1)) >= 1 and int(state.get("era",-1)) == NARRATIVE_ERAS[i])
		out.append(_entry("narrative_prop", "narr_%d"%i, NARRATIVE_PROPS[i], "tales.gd 原文", nour,
			{"note":"只在台词/叙事出现；读到后在总录解锁，非背包物品"}))
	for i in T.SKILLS.size():
		var sk: Dictionary = T.SKILLS[i]
		out.append(_entry("skill", "skill_%d"%i, sk.name, "s.known/slots", i in state.get("known",[]),
			{"text":sk.desc, "cost":sk.cost, "style_kind":sk.get("kind",""), "mastery":mini(8,int(state.get("mastery",[])[i])) if i < state.get("mastery",[]).size() else 0}))
	for i in D.PATHS.size():
		var p: Array = D.PATHS[i]
		out.append(_entry("meridian", "meridian_%d"%i, p[0], "s.channels[%d]"%i, meridians_unlocked(state),
			{"levels":3, "attribute":p[1], "per_level":p[2], "level":int(state.get("channels",[0,0,0,0,0,0,0,0])[i])}))
	for i in T.ORIGINS.size():
		var o: Array = T.ORIGINS[i]
		out.append(_entry("origin", "origin_%d"%i, o[0], "s.origin", int(state.get("origin",-1))==i, {"text":o[1], "cost":o[2]}))
	for i in T.ROOTS.size():
		var rt: Array = T.ROOTS[i]
		out.append(_entry("spirit_root", "root_%d"%i, rt[0], "s.root/s.reveal", root_revealed(state) and int(state.get("root",-1))==i,
			{"text":rt[1], "cost":rt[2], "note":"开局未显；首胜后问灵才可揭示"}))
	for i in T.ERAS:
		var e: Dictionary = T.ERAS[i]
		out.append(_entry("era", "era_%d"%i, e.name, "era/profile", int(state.get("era",-1))==i,
			{"text":e.title, "land":e.land, "year":e.year, "cost":e.cost, "relic":e.relic, "enemy":e.enemy, "chief":e.chief, "friend":e.friend, "sage":e.sage}))
	for i in T.SIDE:
		var q: Array = T.SIDE[i]
		out.append(_entry("side_quest", "side_%d"%i, q[0], "s.token/T.SIDE", int(state.get("era",-1))==i,
			{"text":q[2], "client":q[1], "reward":"身法 +1", "done": int(state.get("token",0))>0}))
	return out

static func count(kind: String, state: Dictionary = {}) -> int:
	var n := 0
	for e in catalog(state):
		if e.kind == kind: n += 1
	return n

static func check_static() -> Array:
	# number-of-content checks independent of runtime state
	var errs: Array = []
	var all := catalog({})
	if count("skill") != T.SKILLS.size(): errs.append("skills")
	if T.SKILLS.size()<14 or T.SKILLS[13].name!="金龙气劲": errs.append("skill_13")
	if count("meridian") != 8: errs.append("meridians")
	if count("origin") != 4: errs.append("origins")
	if count("spirit_root") != 3: errs.append("roots")
	if count("side_quest") != 3: errs.append("sides")
	if count("era") != 3: errs.append("eras")
	if count("item.consumable") != 4: errs.append("consumables")
	if count("item.weapon") != 4: errs.append("weapons")
	if count("item.relic") != 3: errs.append("relics")
	if root_system_unlocked({"stage":0}): errs.append("root unlocked at start")
	if root_revealed({"reveal":0,"root":1}): errs.append("root revealed at start")
	if meridians_unlocked({"master":""}): errs.append("meridians unlocked without master")
	if root_outcome(0, 1, 1, 0) != 1: errs.append("root outcome common")
	if root_outcome(0, 9, 1, 0) != 2: errs.append("root outcome water")
	if root_outcome(0, 5, 1, 0) != 0: errs.append("root outcome free")
	return errs
