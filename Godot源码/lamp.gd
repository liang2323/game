extends RefCounted
const TITLE="借一盏灯"
const ENDS=["","两张收条","从刀下抢回","留下半箱","灯灭之后"]
var who=""
var text=""
var actions=[]
func init(s):
	for k in ["lamp_job","lamp_due","lamp_seen","lamp_end","lamp_fail"]:
		s[k]=int(s.get(k,0))
func late(g):
	return g.s.lamp_due<g.s.tick
func when(g):
	var t=g.s.lamp_due
	return "第%d日%s时"%[g.day(t),g.ways.HOURS[t%6]]
func task(g,b):
	var s=g.s
	var state=["可接","待取药","待接应","可交差","已完成"][s.lamp_job]
	var place="听雨楼 · 顾长风"
	var line="找顾师兄问问，他为何在借船灯。"
	if s.lamp_job in [1,2]:
		place="渡口 · 小六"
		if late(g):
			line="船已走，去渡口找小六认领留下的药。"
		else:
			line="最迟"+when(g)+"找小六。"+("药单已核，可凭收条取药。" if s.lamp_seen else "可先去听雨楼找沈青禾查药单。")
	elif s.lamp_job==3:line="回听雨楼找顾长风交药。"
	elif s.lamp_job==4:line=ENDS[s.lamp_end]+"。旧灯还在师兄手里。"
	return b.row("lamp",TITLE,state,place,line,1)

func topics(g,id,out):
	var s=g.s
	if s.master.is_empty():return
	if id=="guchangfeng" and g.site=="hall":
		out.append([["师兄 · 借一盏灯","师兄 · 再问船灯","师兄 · 再问船灯","师兄 · 交回药匣","师兄 · 旧灯后话"][s.lamp_job],"lantern"])
	if s.lamp_job in [1,2]:
		if id=="shenqinghe" and g.site=="hall" and not s.lamp_seen and not late(g):out.push_front(["借一盏灯 · 核药单","lantern"])
		if id=="xiaoliu" and g.site=="dock":out.push_front(["借一盏灯 · 去接船","lantern"])

func show(g,npc,line,opts):
	who=npc
	text=line
	actions=opts
	g.tw=0.
	g.tiptime=0.
	g.go("lantern")

func enter(g):
	var s=g.s
	if s.master.is_empty() or g.screen!="meet":return
	var id=g.local_person
	if id=="guchangfeng":
		match s.lamp_job:
			0:show(g,id,"借你一盏灯。去渡口找小六接药。瞧仔细了，有人冒用咱们楼里的灯。",[["接下船灯，三格内去渡口。","take"],["等我腾出手。","leave"]])
			1,2:show(g,id,"人没回来？去找小六，误了船也要去。" if late(g) else "沈师妹留了底单。你若有空，先看一眼。",[["告辞。","leave"]])
			3:
				var lines=["","你叫两家都签了字？给我看看……两张收条，怎么盖着同一枚私印？","药拿回来了。可这刀鞘上，刻的是我们听雨楼的号。","你把一半留给船户？好。这半箱记在我名下，明日我去解释。","人走了，药留下了。灯上缺的那片铜，倒在匣底找着了。"]
				show(g,id,lines[s.lamp_end],[["把灯和药匣放到案上。","report"]])
			4:show(g,id,"再看这盏灯。灯罩能换，竹骨上的字却刮不净。是我的旧字。",[["等你想说时，我再来。","leave"]])
	elif id=="shenqinghe" and not s.lamp_seen:
		show(g,id,"两家订药，各付一半。你拿着这张底单，请两边的领药人当面画押。",[["收下底单。用一格核对药数。","proof"]])
	elif id=="xiaoliu":
		if late(g):
			show(g,id,"船已经走了。有人把药放在了岸上，湿布底下还压着你师兄的灯穗。",[["捡起灯穗，把剩药带回去。","miss"]])
		else:
			var opts=[]
			if s.lamp_seen:opts.append(["摊开底单，请两家当面签收。","sign"])
			opts.append(["挡开截药的刀客。交手耗一格。","fight"])
			opts.append(["先让船户拿一半，我向师兄交代。","half"])
			show(g,id,"那人又来了。这回认得他手里的刀吧？" if s.lamp_fail else "两盏灯，一样的印。船户说付过钱，带刀的却要把药全押走。",opts)

func draw(g):
	g.place_bg()
	g.frame(Rect2(30,30,540,74),false)
	g.label("听雨楼　·　"+TITLE,56,67,29,g.LIGHT,484,g.brush)
	g.button("先告辞",1042,35,185,57,leave.bind(g),2,true,23)
	var y=789-64*(actions.size()-1)
	var top=y-175
	g.frame(Rect2(58,top,1164,903-top))
	g.draw_portrait(who,Rect2(102,top+22,125,125))
	g.label(g.CH.SPEAKERS[who].name,268,top+42,33,g.RED,323,g.brush,HORIZONTAL_ALIGNMENT_LEFT)
	var label=g.clock_label()
	if g.s.lamp_job in [1,2]:label+="　·　"+("误船，可取余药" if late(g) else "最迟"+when(g)+"接应")
	g.label(label,598,top+42,22,g.TEAL,558,g.font,HORIZONTAL_ALIGNMENT_RIGHT)
	g.seg(Vector2(268,top+67),Vector2(1163,top+67),g.EDGE)
	g.para(text.substr(0,int(g.tw*g.TWSPD)),270,top+94,877,25,g.INK,2)
	for i in actions.size():
		var a=actions[i]
		g.button(a[0],106,y+64*i,1064,55,act.bind(g,a[1]),1 if a[1]=="fight" else 0,true,24)
	g.label(g.ways.clock_hint(g),107,867,19,g.MUTED,1059)
func leave(g):
	if g.screen=="lantern":g.at_place(g.site)
func act(g,key):
	if g.screen!="lantern" or not actions.any(func(a):return a[1]==key):return
	actions=[]
	var s=g.s
	g.sound_mark("reply")
	match key:
		"leave":leave(g);return
		"take":
			s.lamp_job=1
			s.lamp_due=s.tick+3
			g.log_entry("借一盏灯 · 最迟"+when(g)+"去渡口找小六。沈青禾可核药单。")
			g.save()
			g.at_place("hall")
			g.message("船灯在手。可先找沈青禾核单，或去渡口找小六。")
		"proof":
			s.lamp_seen=1
			s.lamp_job=2
			g.log_entry("沈青禾取出两家的底单。")
			g.travel()
			g.go("world")
			g.message("去渡口找小六。"+("船已开，去领回余药。" if late(g) else "最迟"+when(g)+"。"))
		"sign","half","miss":
			finish(g,{"sign":1,"half":3,"miss":4}[key])
		"fight":
			g.route_kind="lamp_raid"
			g.road_return="world"
			g.enemies_out=["劫路刀客"]
			g.road_line="有人拔刀截药。小六把灯塞进你怀里，转身去护船。"
			g.go("road")
		"report":
			if s.lamp_job!=3:return
			s.lamp_job=4
			var merit=[0,12,9,7,4][s.lamp_end]
			var rel=[0,6,3,4,1][s.lamp_end]
			g.credit(merit)
			if s.lamp_end==3:g.repute(2,0,0,0)
			g.chat_apply({"aff":{"guchangfeng":rel},"log":"借一盏灯 · "+ENDS[s.lamp_end]+"。贡献加%d，顾长风好感加%d。"%[merit,rel]})
			g.at_place("hall")
			g.message("交回船灯 · 贡献 +%d，顾长风好感 +%d"%[merit,rel]+("，善德 +2" if s.lamp_end==3 else ""))
func finish(g,id):
	g.s.lamp_end=id
	g.s.lamp_job=3
	g.log_entry("借一盏灯 · "+ENDS[id]+"。回听雨楼找顾长风。")
	g.save()
	g.go("world")
	g.message("药已带回。回听雨楼找顾长风。")
func result(g,win,items):
	g.enemies_out=[]
	if win:
		g.s.items=items.duplicate()
		g.discipline.gain(g.s,8,1)
		g.travel()
		finish(g,2)
	else:
		g.s.lamp_fail=1
		g.travel()
		g.go("world")
		g.message("受了轻伤。可回渡口找小六，或去行脚治伤。")
