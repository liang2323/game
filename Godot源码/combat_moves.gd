extends RefCounted

# Each fighter draws a fresh set independently. Peeking at intent never consumes it.
const GROUPS = {
	0:["fist","kick","palm"], 1:["jian","slice","rise"],
	2:["jian","slice","rise"], 3:["chop","cut","draw"],
	4:["jab","swing","smash"], 9:["pierce","sweep","lift"]
}
const TITLES = {
	"fist":"冲拳","palm":"推掌","kick":"侧踢","pierce":"挺枪直刺","sweep":"横枪扫击","lift":"挑枪上撩",
	"jian":"进剑直刺","slice":"横剑平削","rise":"反剑斜挑","chop":"腾身劈刀","cut":"拦腰横斩",
	"draw":"反手撩刀","jab":"点棍","swing":"横扫长棍","smash":"力劈华山"
}
const SKILL = ["boxing","wave","whirl","brace","fly","tide","break","breath","","finger","clear","guard","step","dragon"]
const BLADED = ["jian","slice","rise","chop","cut","draw","pierce","sweep","lift"]
const ARC = ["slice","cut","swing","rise","draw","chop","smash","sweep","lift"]
const POSE = {"fist":"punch","kick":"kick","palm":"palm","boxing":"punch","wave":"palm","fly":"kick","break":"breaker","finger":"finger","heavy":"heavy"}
static func family(f) -> int:
	return 9 if f.body.has_meta("spear") else int(f.gear)

static func plan(f) -> String:
	var kind := family(f)
	if kind!=f.school:
		f.bag.clear()
		f.school=kind
	if f.bag.is_empty():
		f.bag=GROUPS.get(kind,GROUPS[0]).duplicate()
		f.bag.shuffle()
		# Show the signature overhead cut on first contact, then rotate the set.
		if f.turns==0 and f.body.has_meta("identity") and f.body.signature[0] in f.bag:
			f.bag.erase(f.body.signature[0])
			f.bag.push_front(f.body.signature[0])
		elif f.turns==0 and kind==3:
			f.bag.erase("chop")
			f.bag.push_front("chop")
		if f.bag.front()==f.previous:
			f.bag.push_back(f.bag.pop_front())
	return f.bag.front()

static func take(f,id:int) -> String:
	if id in [-1,8] or (family(f)==9 and id in [0,1,4,6]):
		var key := plan(f)
		f.bag.pop_front()
		f.previous=key
		return key
	if id==16:return "heavy"
	if id==17:return "quake"
	if id>=20:return "medicine"
	return SKILL[id]
