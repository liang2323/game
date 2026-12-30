extends RefCounted
const STORY = preload("res://story_extra.gd")

const PATHS = [
	["任脉", "气血", 14], ["督脉", "内力", 10], ["冲脉", "攻势", 3], ["带脉", "身法", 2],
	["阴维", "气血", 10], ["阳维", "内力", 8], ["阴跷", "身法", 2], ["阳跷", "攻势", 2]
]
const CHANNEL = [0,1,2,3,0,1,3,2]
const BRANCHES = [
	[["回春","每回合回复 3% 气血"],["护体","受到的伤害 -12%"]],
	[["潮生","内力上限 +15"],["泉涌","每回合开始回 4 内力"]],
	[["破阵","破阵掌伤害 +25%"],["先声","开场行动条 +20%"]],
	[["踏浪","身法速度 +4"],["燕回","飞燕步多留两成行动"]],
	[["养元","治疗效果 +25%"],["回风","抱元式额外回 10 气血"]],
	[["蓄潮","五气引回血 +15%"],["凝气","回气招式额外回 3 内力"]],
	[["轻身","身法速度 +4"],["藏锋","每场第一次出手伤害 +20%"]],
	[["破势","所有招式伤害 +8%"],["借力","受击后行动条 +10%"]]
]
const DAILY_NAMES = ["守灯问石","听雨观潮","站桩抄谱"]
const SCHOOL_CAP = 30
const BRONZE = Color("91603c")
const CINNABAR = Color("963a2b")
var tab := 0
var meridian := 0
var previous := "world"
var school_view := false
var school_feedback := ""

func ensure(state: Dictionary) -> void:
	if not state.has("channels"):
		state["channels"] = [0,0,0,0,0,0,0,0]
	if not state.has("practice"):
		state["practice"] = 2
	if not state.has("field_exp"):
		state["field_exp"] = 0
	if not state.has("master"):
		state["master"] = ""
	if not state.has("familiarity"):
		state["familiarity"] = 25
	if not state.has("school_days"):
		state["school_days"] = 0
	if not state.has("branches"):
		state["branches"] = [-1,-1,-1,-1,-1,-1,-1,-1]
	while state["branches"].size() < 8:
		state["branches"].append(-1)
	if not state.has("daily_day"):
		state["daily_day"] = -1
	if not state.has("exam"):
		state["exam"] = 0

func gain(state: Dictionary, experience: int, points: int) -> void:
	ensure(state)
	state.field_exp = int(state.field_exp) + experience
	state.practice = int(state.practice) + points

func bonus(state: Dictionary) -> Array:
	ensure(state)
	var out := [0,0,0,0]
	for i in PATHS.size():
		out[CHANNEL[i]] += int(state.channels[i]) * PATHS[i][2]
	if int(state.branches[1]) == 0: out[1] += 15
	if int(state.branches[3]) == 0: out[3] += 4
	if int(state.branches[6]) == 0: out[3] += 4
	return out

func branch_of(state: Dictionary, i: int) -> int:
	ensure(state)
	return int(state.branches[i]) if i >= 0 and i < BRANCHES.size() else -1

func choose_branch(g, i: int, b: int) -> void:
	var state: Dictionary = g.s
	ensure(state)
	if i < 0 or i >= BRANCHES.size() or int(state.channels[i]) < 3 or int(state.branches[i]) >= 0:
		return
	state.branches[i] = b
	var line: Array = BRANCHES[i][b]
	g.log_entry("%s贯通第三关，择「%s」：%s。"%[PATHS[i][0],line[0],line[1]])
	g.save()
	g.message("%s · %s　%s"%[PATHS[i][0],line[0],line[1]])

func cultivate(game, channel: int) -> void:
	var state: Dictionary = game.s
	ensure(state)
	var rank: int = int(state.channels[channel])
	var cost := rank + 1
	if rank >= 3 or int(state.practice) < cost:
		game.message("修为点不足，或此脉已全通。")
		return
	state.practice = int(state.practice) - cost
	state.channels[channel] = rank + 1
	var line: Array = PATHS[channel]
	game.log_entry("贯通%s第%d关，%s +%d。"%[line[0], rank+1, line[1], line[2]])
	game.save()
	game.message("%s通第%d关　%s +%d"%[line[0], rank+1,line[1],line[2]])

func sheet(g, r: Rect2) -> void:
	g.box(r.grow(9), Color("21170fe4"))
	g.frame(r)
	g.border(r.grow(-14),BRONZE,2)
	g.border(r.grow(-19),Color("b68d58"),1)
	for corner in [Vector2(1,1), Vector2(-1,1), Vector2(1,-1), Vector2(-1,-1)]:
		var at: Vector2 = r.get_center()+corner*(r.size*.5-Vector2(23,23))
		for j in range(3):
			var offset: Vector2 = corner*Vector2(-j*5,-j*5)
			g.seg(at+offset,at+offset+corner*Vector2(-34+j*4,0),BRONZE,1)
			g.seg(at+offset,at+offset+corner*Vector2(0,-34+j*4),BRONZE,1)

func section(g, text: String, x: int, y: int, width: int) -> void:
	g.seg(Vector2(x,y+16),Vector2(x+width,y+16),Color("a27a4d"),1)
	g.label(text,x,y,24,CINNABAR,width,g.brush,HORIZONTAL_ALIGNMENT_LEFT)

func choose_tab(index: int) -> void:
	tab = index

func choose_path(index: int) -> void:
	meridian = index

func show_person(g) -> void:
	var state: Dictionary = g.s
	ensure(state)
	g.bg("village",-1,.39)
	sheet(g,Rect2(213,64,854,832))
	g.box(Rect2(234,85,812,56),Color("4f3827"))
	g.label("人物卷宗",435,112,35,g.LIGHT,410,g.brush)
	g.button("合卷",950,94,81,39,g.close_person,2,true,18)
	var channel_locked: bool = str(state.get("master","")).is_empty()
	var tabnames: Array = ["角色属性","江湖小传","周身经脉" if not channel_locked else "周身经脉 · 未开"]
	for i in 3:
		g.button(tabnames[i],245+i*263,156,249,49,choose_tab.bind(i),1 if tab==i else 2,true,24)
	match tab:
		0: attributes(g,state)
		1: biography(g,state)
		2: channels_page(g,state)

func attributes(g,state: Dictionary) -> void:
	var values: Array = g.power()
	var in_fight := previous == "battle" and is_instance_valid(g.fight)
	var added := bonus(state)
	var exp := int(state.field_exp)
	var rows := [["气血",values[0],added[0]],["内力",values[1],added[1]],["攻势",values[2],added[2]],["身法速度",values[3],added[3]]]
	if in_fight:
		rows[0][1] = "%d / %d"%[g.fight.hero.hp,values[0]]
		rows[1][1] = "%d / %d"%[g.fight.mp,values[1]]
	section(g,"气血与实战",269,249,740)
	for i in rows.size():
		var x := 271+(i%2)*375
		var y := 300+floori(i/2.0)*64
		g.box(Rect2(x,y-22,355,47),Color("64452a1b"))
		g.label(rows[i][0],x+16,y,23,g.INK,112,g.font,HORIZONTAL_ALIGNMENT_LEFT)
		g.label(str(rows[i][1]),x+137,y,27,g.TEAL,90,g.ui)
		g.label("经脉 +"+str(rows[i][2]),x+225,y,17,BRONZE,119,g.font)
	g.label("实战等级  %d      经验  %d / 30      可用修为点  %d"%[1+floori(exp/30.0), exp%30,int(state.practice)],270,426,25,g.TEAL,739,g.font)
	section(g,"资质与武学",269,491,740)
	for i in 4:
		var x := 270+(i%2)*373
		var y := 544+floori(i/2.0)*62
		g.label(g.T.STATS[i],x+12,y,26,g.INK,113,g.font,HORIZONTAL_ALIGNMENT_LEFT)
		g.label(str(int(state.stats[i])),x+120,y,27,g.TEAL,162,g.ui)
		g.seg(Vector2(x,y+25),Vector2(x+350,y+25),Color("8b653e65"))
	g.label("已学武功  %d 门   ·   累积修为  %d"%[state.known.size(),int(state.xp)],272,694,28,g.INK,735)
	if not in_fight:
		g.button("查看武学与配招",484,758,312,56,g.book.bind("people"),0)

func biography(g,state: Dictionary) -> void:
	var a: Dictionary = g.T.ERAS[g.era]
	g.face(state.skin,274,259,226)
	g.label(state.hero,274,516,37,CINNABAR,226,g.brush)
	g.label(a.year+" · "+a.land,271,563,22,g.TEAL,232)
	section(g,"行走江湖",545,249,460)
	var teacher: String = state.master if not state.master.is_empty() else "尚未拜师"
	var root_text: String = g.T.ROOTS[int(state.root)][0] if int(state.get("reveal",0))==1 else "未显"
	var rows: Array = [
		["出身",g.T.ORIGINS[int(state.origin)][0]],["灵根",root_text],
		["师承",teacher],["师门",a.place if not state.master.is_empty() else "江湖散人"],
		["门中身份",rank(state)],["师门亲近",str(int(state.familiarity))+" / 100"],
		["同行",a.friend if state.friend else "独行"],["钱囊",str(int(state.coin))+" 文"]
	]
	for i in rows.size():
		var y := 299+i*58
		g.label(rows[i][0],546,y,22,g.MUTED,101,g.font,HORIZONTAL_ALIGNMENT_LEFT)
		g.label(rows[i][1],675,y,25,g.INK,327,g.font,HORIZONTAL_ALIGNMENT_LEFT)
		g.seg(Vector2(545,y+23),Vector2(1009,y+23),Color("8b653e65"))

func channels_page(g,state: Dictionary) -> void:
	if str(state.get("master","")).is_empty():
		g.label("经脉未开",545,383,43,g.TEAL,560,g.brush)
		g.label("尚未拜师。到师门拜师之后，才可查看八脉、冲开三关。",545,474,26,g.MUTED,560,g.font)
		return
	for i in PATHS.size():
		var x := 270+(i%4)*188
		var y := 241+floori(i/4.0)*48
		g.button("%s · %d/3"%[PATHS[i][0],int(state.channels[i])],x,y,174,40,choose_path.bind(i),1 if meridian==i else 2,true,21)
	var area := Rect2(270,359,377,419)
	g.box(area,Color("18302d"));g.border(area,BRONZE,3)
	var center := area.position + Vector2(187,209)
	g.draw_circle(center+Vector2(0,-144),26,Color("87856d"))
	g.draw_colored_polygon(PackedVector2Array([
		center+Vector2(-27,-116),center+Vector2(-63,-88),center+Vector2(-90,29),center+Vector2(-67,51),
		center+Vector2(-43,-12),center+Vector2(-39,87),center+Vector2(-53,165),center+Vector2(-16,166),
		center+Vector2(0,100),center+Vector2(17,166),center+Vector2(55,165),center+Vector2(37,84),
		center+Vector2(40,-12),center+Vector2(68,52),center+Vector2(91,29),center+Vector2(63,-88),center+Vector2(28,-117)
	]),Color("777b63"))
	var nodes: Array[Vector2] = []
	for i in 3:
		var side: float = float(meridian%3-1)
		nodes.append(center + Vector2(side*(10+i*14)+sin(float(i+meridian))*22,-101+float(i)*104))
	var level := int(state.channels[meridian])
	for i in range(2):
		g.seg(nodes[i],nodes[i+1],Color("a8b579"),4)
	for i in 3:
		g.draw_circle(nodes[i],19,Color("1a2520"))
		g.draw_circle(nodes[i],13,Color("ebc66e") if i<level else Color("7ea69d"))
		g.label(str(i+1),nodes[i].x-15,nodes[i].y,17,g.INK,30,g.ui)
	var data: Array = PATHS[meridian]
	g.label(data[0],683,407,40,CINNABAR,306,g.brush)
	g.label("贯通 %d / 3"%level,682,474,25,g.TEAL,307,g.font)
	g.label("每关  %s +%d"%[data[1],data[2]],670,519,25,g.INK,326)
	g.label("可用修为点   %d"%int(state.practice),670,584,26,g.TEAL,326)
	if level < 3:
		g.button("冲下一关 · %d 点"%(level+1),677,648,312,60,cultivate.bind(g,meridian),1,level<3 and int(state.practice)>level and previous!="battle")
		g.label("回镇后可冲穴" if previous=="battle" else "实战、练功与研习可获修为点",669,754,18,g.MUTED,329)
	elif int(state.branches[meridian]) < 0:
		g.label("第三关已通，择一脉理",665,622,24,CINNABAR,333,g.font)
		for b in 2:
			var bd: Array = BRANCHES[meridian][b]
			g.button(bd[0],677+b*160,662,150,58,choose_branch.bind(g,meridian,b),1 if previous!="battle" else 3,previous!="battle",22)
			g.label(bd[1],665+b*160,735,18,g.INK,180,g.font)
		g.label("选定后不可更改",669,772,18,g.MUTED,329)
	else:
		var bd2: Array = BRANCHES[meridian][int(state.branches[meridian])]
		g.label("此脉已通 · "+bd2[1],665,655,24,g.TEAL,333,g.font)
		g.label("回镇后可冲穴" if previous=="battle" else "实战、练功与研习可获修为点",669,754,18,g.MUTED,329)

func rank(state: Dictionary) -> String:
	if str(state.get("master","")).is_empty():return "未入门"
	var score=int(state.get("contrib",0))+int(state.get("spent",0))
	if score>=85 and int(state.get("storm",0))>=5:return "亲传弟子"
	if score>=38 and int(state.get("errands",0))>=1:return "内门弟子"
	if score>=12 and (int(state.get("admission",0)) or int(state.get("errands",0)) or int(state.get("exam",0))):return "外门弟子"
	return "记名弟子"

func enter_school() -> void:
	school_view = false
	school_feedback = ""

func school_page(g) -> void:
	var a: Dictionary = g.T.ERAS[g.era]
	var state: Dictionary = g.s
	ensure(state)
	g.bg("scenes",2,.17)
	g.frame(Rect2(32,24,424,73),false)
	g.label(a.place+"　·　"+g.clock_label(),50,61,29,g.LIGHT,386,g.brush)
	g.button("返回师门" if school_view else ("返回山河图" if g.source_map else "回到镇上"),1056,32,177,55,g.close_school,2)
	sheet(g,Rect2(178,145,931,280))
	g.draw_portrait("chenmochi",Rect2(883,181,169,169))
	g.label("陈墨池",883,377,27,CINNABAR,169,g.brush)
	g.label("相识  %d / 100"%int(state.familiarity),679,370,23,CINNABAR,159)
	var speech := "江湖的功夫贵在常练。你要是愿意留下，我便从站桩和吐纳教起。"
	if not state.master.is_empty():
		speech = "你如今是%s。可在书房用功，也可到石坪切磋。" % rank(state)
	if school_view:
		speech = "研习包饭。五日得三点修为、三点贡献。选好日数，再看会错过什么。"
	if not school_feedback.is_empty():
		speech = school_feedback
	g.para("「"+speech+"」",227,223,614,27,g.INK,4)
	if not state.master.is_empty():
		g.button("听雨堂　·　领命复命",183,441,301,55,g.go.bind("orders"),1,true,22)
		g.button("传功阁　·　兑换",500,441,301,55,g.go.bind("exchange"),0,true,22)
		g.box(Rect2(812,441,298,55),g.DARK)
		g.label("贡献 %d　·　%s"%[int(state.get("contrib",0)),rank(state)],811,468,22,g.LIGHT,310)
	sheet(g,Rect2(165,513,964,367))
	g.face(state.skin,212,579,159)
	g.label(state.hero,211,771,25,g.TEAL,163,g.brush)
	g.label("择一事请教",416,553,25,CINNABAR,598,g.brush,HORIZONTAL_ALIGNMENT_LEFT)
	var choices=school_options(g)
	for i in choices.size():
		var pick: Array = choices[i]
		var col := i%2
		var row := int(i/2.0)
		g.button("%d　%s"%[i+1,pick[0]],410+col*318,585+row*58,303,45,pick[1],2,pick[2],21)

func school_options(g)->Array:
	var state:Dictionary=g.s
	var choices: Array = []
	var can_lesson:bool = int(state.get("lesson_day",-1)) != g.day(int(state.tick))
	if school_view:
		for days in [5,10,15]:
			choices.append(["研习 %d 日 · 修为 +%d"%[days,3*floori(days/5.0)],g.rules.study.bind(g,days),int(state.get("school_days",0))+days <= SCHOOL_CAP])
		choices.append(["回话",reading.bind(false),true])
	elif state.master.is_empty():
		choices = [["拜入门下",apprentice.bind(g),true]]
	else:
		choices = [["请益 · "+g.T.SKILLS[g.teaching()].name if g.teaching()>=0 else "本阶已尽授",g.study,can_lesson and g.teaching()>=0],["入书房研习",reading.bind(true),true],["到石坪切磋",g.spar,true],["行礼问候",chat.bind(g),true]]
		choices.append(["今日日课 · "+DAILY_NAMES[g.era],daily.bind(g),int(state.get("daily_day",-1)) != g.day(int(state.tick))])
		choices.append(["门中考校",exam.bind(g),int(state.get("exam",0)) < exam_level(state)])
		choices.append(["潜心静修 · 力道 +1",g.train,int(state.get("focus",0)) < 3])
		if g.era==1 and int(state.stage)==1 and int(state.get("school_event",0))==0 and int(state.familiarity)>=30:
			choices.append(["灯下旧账",night_ledger.bind(g),true])
	return choices

func select_option(g,idx:int):
	var options=school_options(g)
	if idx>=0 and idx<options.size() and options[idx][2]:
		g.hits.clear()
		options[idx][1].call()
		g.queue_redraw()

func apprentice(g) -> void:
	if not g.s.master.is_empty():return
	g.s.master="陈墨池"
	g.learn(0)
	g.learn(3)
	g.s.familiarity=mini(100,int(g.s.familiarity)+5)
	school_feedback="先教你太祖长拳与抱元式。找顾长风切磋，或去听雨堂接第一件差事。"
	g.log_entry("拜%s为师，入%s。"%[g.s.master,g.T.ERAS[g.era].place])
	g.save()

func reading(on: bool) -> void:
	school_view = on
	school_feedback = ""

func study_days(g, days: int) -> void:
	if g.s.master.is_empty() or days not in [5,10,15]:
		return
	if int(g.s.get("school_days",0))+days > SCHOOL_CAP:
		school_feedback="这一世的功课已到%s日，剩下的日子该去江湖里走走了。"%SCHOOL_CAP
		return
	var units := floori(days/5.0)
	g.s.tick = int(g.s.tick)+days*6
	g.s.food_at=g.s.tick
	g.rules.reset_meal(g.s)
	g.s.school_days = int(g.s.school_days)+days
	g.credit(units*3)
	g.c1_tick()
	g.s.familiarity = mini(100,int(g.s.familiarity)+units*4)
	gain(g.s, 0, units*3)
	school_view=false
	school_feedback="这%d日的功课算学完了。你已是%s，得%d点修为。"%[days,rank(g.s),units*3]
	g.log_entry("师门研习 %d 日，修为点 +%d。"%[days,units*3])
	g.save()

func chat(g) -> void:
	if g.s.get("greet_day",-1)==g.day(int(g.s.tick)):
		school_feedback="今日已经见过你了。先练功吧。"
		return
	g.s.greet_day=g.day(int(g.s.tick))
	g.s.familiarity=mini(100,int(g.s.familiarity)+3)
	school_feedback="你来得早。待会去院里看看师兄们怎么站桩。"
	g.save()

func exam_level(state: Dictionary) -> int:
	if int(state.get("school_days",0)) >= 15 and int(state.get("familiarity",0)) >= 55: return 3
	if int(state.get("school_days",0)) >= 10: return 2
	if int(state.get("school_days",0)) >= 5: return 1
	return 0

func daily(g) -> void:
	var state: Dictionary = g.s
	ensure(state)
	if state.master.is_empty(): return
	var today : int = g.day(int(state.tick))
	if int(state.get("daily_day",-1)) == today:
		school_feedback = "今日的日课已经做过了，明日再来。"
		return
	state["daily_day"] = today
	g.credit(4)
	var line := ""
	match g.era:
		0:
			state.stats[1] += 1; line = "守着石灯听了半个时辰的雾声，根骨 +1。"
		1:
			state.stats[3] += 1; line = "在听雨楼檐下听潮、记账，悟性 +1。"
		2:
			state.stats[0] += 1; line = "在石坪站桩、替师父抄了一页拳谱，力道 +1。"
	gain(state,1,1)
	state.familiarity = mini(100,int(state.familiarity)+3)
	state.tick = int(state.tick)+1
	school_feedback = "日课已毕，贡献 +4。"+line+" 修为 +1，师门亲近 +3。"
	g.log_entry("行%s日课：%s 修为 +1，亲近 +3。"%[DAILY_NAMES[g.era],line])
	g.save()

func exam(g) -> void:
	var state: Dictionary = g.s
	ensure(state)
	var lv : int = int(state.get("exam",0)) + 1
	if lv > exam_level(state):
		school_feedback = "眼下尚未到下一场考校的时候，先把日课与研习做足。"
		return
	state["exam"] = lv
	g.credit(8)
	var label : String = ["初试","复试","终试"][clampi(lv-1,0,2)]
	gain(state, 15, 2)
	state.familiarity = mini(100,int(state.familiarity)+6)
	state.xp += 1
	school_feedback = "门中%s通过，贡献 +8。你的根基稳了一分。经验 +15，修为点 +2，亲近 +6。"%label
	g.log_entry("通过师门%s，修为点 +2，亲近 +6。"%label)
	g.save()

func night_ledger(g) -> void:
	var state: Dictionary = g.s
	ensure(state)
	if g.era!=1 or str(state.master).is_empty() or int(state.stage)!=1 or int(state.get("school_event",0))!=0:
		return
	var ev: Dictionary = STORY.SCHOOL_EVENT
	state.school_event=1
	state.boat_roster=1
	state.stats[int(ev.stat)]+=int(ev.value)
	gain(state,0,int(ev.practice))
	state.familiarity=mini(100,int(state.familiarity)+int(ev.familiarity))
	g.log_entry(ev.log)
	g.save()
	g.converse(ev.lines.duplicate(true),"school",0)
