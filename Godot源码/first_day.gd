extends RefCounted
# 每个开场只决定当前的差事。没有新的存档槽，也不提前启动押解倒计时。
const START=[
	["茶肆","laofeng","一张干票","你来卸粮？船沉了。江六浑身滴着水，拿来抵酒钱的渡票倒是干的。",
		["替老冯拿票去认船","渡口 · 周小舟","你带着干票去问周小舟。","票别沾水。江六还欠我六文。"],
		["给茶肆搬柴","挣十二文 · 留在茶肆","你替老冯搬了半垛湿柴，得十二文。","柴靠灶放。你的工钱在碗底。"]],
	["听雨楼","shenqinghe","带泥的伤布","郎中，借把剪子！脚夫伤口里有竹刺，门外两个人却只要他的裹脚布。",
		["先替脚夫清创","用一包金疮药 · 去渡口找船工","你替脚夫清创，沈青禾记下这份情。","伤口换过药了。伤布我替你留着。"],
		["把伤布交给沈青禾","得一包养气散 · 留在听雨楼","你护住伤布，沈青禾回赠养气散。","那块布收好了。你来得正好。"]],
	["城门","guchangfeng","封门一刻","武馆来的？守兵追着小六，说要搜他替脚夫送的信。帮个忙？",
		["架住枪杆，放孩子去渡口","得小六信任 · 跟去渡口","你替小六挡住了枪杆。","那一枪拦得好。小六还惦记着你。"],
		["记下追人的腰牌","名望加一 · 留在城门","你当众念出腰牌，守兵放下了枪。","听说你一嗓子，连守兵都记住了。"]],
	["货栈","zhouxiaozhou","两份脚钱","昨儿你家铺子付了脚钱，脚夫却没收到。今早又来张收条，连指印都一样。",
		["垫付一份脚钱，去找领工人","付二十五文 · 渡口船工领情","你垫付一份脚钱，周小舟替你送到。","你垫的脚钱，那家人已经领了。"],
		["替货栈当面核账","挣八文 · 去茶肆查票","你核出一笔重账，领了八文账钱。","账上少了一笔，渡口多了个明白人。"]]
]
const NEXT=["tea","hall","gate","tea"]
const CONTACTS=["laofeng","shenqinghe","xiaoliu","zhouxiaozhou"]

static func view(g):
	var i=int(g.s.origin)
	var d=START[i]
	match i:
		0:g.village_closeup("tea")
		1:g.bg("scenes",2,.05)
		2:g.bg("gate_close",-1,.06)
		3:g.draw_texture_rect(preload("res://art/bg_hq.png"),Rect2(0,0,1280,960),false)
	g.frame(Rect2(34,34,558,74),false)
	g.label("云汀渡　·　"+d[0]+"　 /　"+d[2],56,71,26,g.LIGHT,514)
	g.button("回卷首",1056,38,172,56,g.quit_to_title,2,true,22)
	g.frame(Rect2(62,540,1156,384))
	g.draw_portrait(d[1],Rect2(104,587,158,158))
	g.label(g.CH.SPEAKERS[d[1]].name,297,594,34,g.RED,320,g.brush,HORIZONTAL_ALIGNMENT_LEFT)
	g.label(g.T.ORIGINS[i][0]+"　·　"+str(g.s.coin)+" 文",782,594,23,g.MUTED,378,g.font,HORIZONTAL_ALIGNMENT_RIGHT)
	g.seg(Vector2(296,625),Vector2(1166,625),g.EDGE,1)
	g.para(d[3].substr(0,int(g.tw*g.TWSPD)),297,655,870,26,g.INK,3)
	for n in 2:
		var p=d[4+n]
		var y=763+68*n
		g.button("",104,y,1072,58,choose.bind(g,n),0,true)
		g.label(p[0],132,y+29,25,g.LIGHT,530,g.font,HORIZONTAL_ALIGNMENT_LEFT)
		g.label(p[1],665,y+29,22,g.GOLD,481,g.font,HORIZONTAL_ALIGNMENT_RIGHT)

static func choose(g,n):
	if g.screen!="arrival" or g.s.has("first_act") or n not in [0,1]:return
	var s=g.s
	var i=int(s.origin)
	var p=START[i][4+n]
	var fx=[
		[{},{"coin":12}],
		[{"aff":{"shenqinghe":5}},{"item":{"1":1}}],
		[{"aff":{"xiaoliu":5}},{}],
		[{"coin":-25,"aff":{"zhouxiaozhou":6}},{"coin":8}]
	][i][n].duplicate(true)
	if (i==1 and n==0 and s.items[0]<1) or int(s.coin)+int(fx.get("coin",0))<0:
		g.message("药物或钱文不足。")
		return
	g.sound_mark("reply")
	s.first_act=n
	s.stage=0
	if i==2 and n==1:g.repute(0,0,1,0)
	if i==1 and n==0:g.repute(1,0,0,0)
	fx.log=p[2]
	if i==1 and n==0:s.items[0]=int(s.items[0])-1
	g.chat_apply(fx)
	g.tiptime=0.
	if n==0:
		g.at_place("dock")
		g.story_do("intro")
	else:
		g.at_place(NEXT[i])
		g.message(p[2]+"　查沉船可去渡口。")

static func greeting(g,id):
	var s=g.s
	var i=int(s.origin)
	if s.has("first_act") and (id==CONTACTS[i] or (i==2 and id=="guchangfeng")) and g.c1v()<2:
		if i==2 and id=="xiaoliu":return "哥，方才多亏了你。"
		return START[i][4+int(s.first_act)][3]
	if id=="laofeng" and s.gorge==5:return "给你留了座。"
	return {"laofeng":"茶刚沏好。","zhouxiaozhou":"当心青苔。","shenqinghe":"手伸来，瞧瞧伤。","guchangfeng":"来过两招？","xiaoliu":"我听着呢。","chenmochi":"坐。","guard":"慢些走。","aniu":"劳你惦记。"}.get(id,"")

static func dock(g,default_line):
	if not g.s.has("first_act"):return default_line
	var opener=[
		["这票上的船，昨夜沉了。","老冯叫你来的？"],
		["伤口你看过了，再瞧这截绳。","伤布交给沈姑娘了？再瞧这绳。"],
		["小六刚跑过去，信还在。","守兵的腰牌你记清了？"],
		["钱我送去了。脚夫们都说没按过印。","重复的收条我看到了。"]
	][int(g.s.origin)][int(g.s.first_act)]
	return opener+"巡河卒李顺说是失足，腕上的绳子却叫人割断了。"
