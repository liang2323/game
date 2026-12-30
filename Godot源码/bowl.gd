extends RefCounted
const DAY=preload("res://art/eastbank.png")
const DUSK=preload("res://art/eastbank_dusk.png")
const TITLE="第七只碗"
const NAMES=["灶台","车辕","桥脚"]
const DETAILS=[
	"灶火正旺。六副碗筷旁，多出一只白碗。碗里有豆子、粟米，还有一小撮葱。",
	"车辕上系着六小包粮。每包都少了一勺，扎口却各有各的手法。",
	"一个跛脚人来回走了十几趟。脚印贴着桥沿，每到松动的木板就停下。"
]
const ENDS=["","一人一夜","认印还债","六户联保"]
const AFTER=[
	"",
	"桥头挂了块值夜牌。头一个是你。丁九把灯擦净了，搁在最顺手的地方。",
	"丁九把经手的八笔路钱逐笔认了。守兵把他带去对账。今晚，村里另找了人替班。",
	"六户人家各在保书上按了个手印。丁九领工钱，一半还债，一半留着过日子。"
]
var last=-1
func init(s):
	for k in ["bowl","b_marks","b_end","b_due","b_job","b_gift"]:
		s[k]=int(s.get(k,0))

func task(g,b):
	var s=g.s
	var state=["可接","查访","守候","待定夺","待回访","已完成"][s.bowl]
	var dst="老冯茶肆 · 老冯" if s.bowl==0 else "东坡粥棚 · 镇中"
	var hint=["问老冯，六户人家为何洗七只碗。","点镇上的东坡粥棚。查灶台、车辕和桥脚。","酉时在东坡粥棚看谁来拿碗。","回东坡粥棚，决定谁来守桥。","第%d日再去东坡粥棚看值夜牌。"%s.b_due,ENDS[s.b_end]+"。往后可在东坡做短工。"][s.bowl]
	if s.bowl==4 and g.day(s.tick)>=s.b_due:state="可回访"
	return b.row("bowl",TITLE,state,dst,hint)

func enter(g):
	if g.s.rice!=6:return
	last=-1
	g.tw=0.
	g.go("bowl")

func leave(g):
	if g.screen=="bowl":g.go("world")

func spots(g):
	var s=g.s
	var points=[Vector2(627,346),Vector2(245,400),Vector2(978,482)]
	for i in 3:
		var pos=points[i]
		var seen=bool(s.b_marks & (1<<i))
		var active=last==i
		var r=Rect2(pos.x-77,pos.y-25,154,50)
		var hover=g.hot(r.grow(11),inspect_spot.bind(g,i))
		g.box(r,g.RED if active or hover else (g.TEAL if seen else Color("392c20e8")))
		g.border(r,g.GOLD,2)
		g.label(("✓ " if seen else "◇ ")+NAMES[i],r.position.x+3,pos.y,24,g.LIGHT,148)
		g.seg(pos+Vector2(0,25),pos+Vector2(0,62),g.GOLD,2)
		g.draw_circle(pos+Vector2(0,62),5.+sin(g.tm*4),g.GOLD)
		g.hot(Rect2(pos.x-71,pos.y+28,142,87),inspect_spot.bind(g,i))
func inspect_spot(g,i):
	if g.screen!="bowl" or g.s.bowl not in [1,2] or i not in range(3):return
	var s=g.s
	last=i
	g.tw=0.
	g.hits.clear()
	g.sound_mark("page")
	if s.b_marks & (1<<i):return
	s.b_marks=s.b_marks|(1<<i)
	if s.b_marks in [3,5,6,7]:s.bowl=2
	g.log_entry("东坡 · "+NAMES[i]+"　"+DETAILS[i])
	g.save()
func options(g):
	var s=g.s
	var hour=int(s.tick)%6
	var a=[]
	match s.bowl:
		0:a=[["去东坡看碗","start","不耗时"],["先放一放","leave","回镇"]]
		1,2:
			if s.bowl==2:
				a.append(["等提灯人现身" if hour==5 else "守到酉时","watch","不耗时" if hour==5 else "耗%d格"%[5-hour]])
			a.append(["暂时离开","leave","保留线索"])
		3:
			a=[["我先替你守一夜，请六户轮班。","replace","耗一格 · 善德加一"],["把旧路簿交给守兵，请丁九去认印。","account","名望加二"]]
			if s.b_marks==7 or s.r_rope>=3:a.append(["请六户作保，拿守桥的工钱还债。","bond","善德、名望各加一"])
			else:a.append(["再查一处线索","more","回桥边"])
		4:
			if g.day(s.tick)<s.b_due:a=[["守到天亮","sleep","耗%d格"%[6-hour]],["先去别处","leave","次日再来"]]
			else:a=[["看看桥头的值夜牌","read","领取十二文谢礼"]]
		5:
			if s.b_job!=g.day(s.tick):
				a=[["替粥棚挑两担水","work","耗一格 · 十二文"]]
				if not s.b_gift:a.append(["把这回的工钱留给粥棚","donate","耗一格 · 善德加一"])
			else:a=[["回镇","leave","明日再来"]]
	return a

func draw(g):
	var s=g.s
	var n=s.bowl
	var hour=int(s.tick)%6
	if n==0:g.village_closeup("tea")
	elif n==3:g.draw_texture_rect(DUSK,Rect2(-56,-84,1392,1044),false)
	else:g.draw_texture_rect(DUSK if hour==5 and n!=5 else DAY,Rect2(0,0,1280,960),false)
	g.frame(Rect2(32,28,466,75),false)
	g.label(TITLE+"　·　"+("老冯茶肆" if n==0 else "东坡粥棚"),48,65,30,g.GOLD,431,g.brush)
	g.button("回镇",1060,37,174,54,leave.bind(g),2,true,22)
	var title="老冯"
	var line=""
	match n:
		0:
			line=["","桥这头只有六户。每晚收摊，偏偏要洗七只碗。","那天按了六个手印。给你看，打粥的碗怎么有七只？","你帮忙搭了桥，粥也送到了。可桥头六户，每晚都要多洗一只碗。"][s.r_end]
		1,2:
			spots(g)
			title="桥头所见" if last<0 else NAMES[last]
			line="粥棚旁留着第七只碗。看看灶台、车辕和桥脚。" if last<0 else DETAILS[last]
		3:
			title="提灯人 · 丁九"
			line="每家匀我一勺，换我守桥。以前我守的也是这座桥。过一个人，收八文。你要拿我，这本路簿给你。"
		4:
			title="东坡 · "+ENDS[s.b_end]
			line="鸡还没叫。先忙别的，天亮再来看。" if g.day(s.tick)<s.b_due else "灶上升起炊烟。六户的碗都齐了，多出来的那只，旁边放了十二文。"
		5:
			title="值夜牌 · "+ENDS[s.b_end]
			line=AFTER[s.b_end] if s.b_job!=g.day(s.tick) else ("灶边多了一小袋新米。今天的活儿干完了。" if s.b_gift==s.b_job else "十二文脚钱，当面结清。今天的水缸已经满了。")
	var a=options(g)
	var y=794-(a.size()-1)*60
	var top=y-153
	g.frame(Rect2(60,top,1160,903-top))
	var x=106
	if n==0:
		g.draw_portrait("laofeng",Rect2(107,top+24,106,106))
		x=245
	g.label(title,x,top+42,31,g.RED,445,g.brush,HORIZONTAL_ALIGNMENT_LEFT)
	var sub=g.clock_label()+"　"+str(s.coin)+" 文"
	if n in [1,2]:sub+="　·　已查 %d / 3"%[int(bool(s.b_marks&1))+int(bool(s.b_marks&2))+int(bool(s.b_marks&4))]
	g.label(sub,687,top+42,22,g.TEAL,472,g.font,HORIZONTAL_ALIGNMENT_RIGHT)
	g.seg(Vector2(x,top+65),Vector2(1160,top+65),g.EDGE)
	g.para(line.substr(0,int(g.tw*g.TWSPD)),x,top+91,1160-x,25,g.INK,2)
	for i in a.size():
		var yy=y+i*60
		g.button("",106,yy,1068,52,pick.bind(g,a[i][1]),0,true)
		g.label(a[i][0],128,yy+26,24,g.LIGHT,645,g.font,HORIZONTAL_ALIGNMENT_LEFT)
		g.label(a[i][2],785,yy+26,21,g.GOLD,358,g.font,HORIZONTAL_ALIGNMENT_RIGHT)
	var hint="行动会推进其他限时差事。" if n!=1 else "点击画面上的地点，先查两处。"
	if n==2 and s.b_marks!=7:hint="还可细查最后一处。"
	if n==5:hint="短工每天可做一次，留钱给粥棚的机会只有一次。"
	if g.c1v() in [1,2,3] and g.case_remaining()>0:hint+="　阿牛距押送还剩%d格。"%g.case_remaining()
	g.label(hint,104,862,19,g.MUTED,1070)

func pick(g,key,confirmed=false):
	if g.screen!="bowl" or not options(g).any(func(row):return row[1]==key):return
	var s=g.s
	if not confirmed and key in ["sleep","watch"] and g.rules.ask(g,"守候粥棚",(6 if key=="sleep" else 5)-s.tick%6,pick.bind(g,key,true)):return
	g.hits.clear()
	g.tw=0.
	g.sound_mark("reply")
	match key:
		"leave":leave(g);return
		"start":
			s.bowl=1
			g.log_entry("第七只碗 · 前往东坡，在粥棚和桥边找线索。")
		"watch":
			s.bowl=3
			var delta=5-int(s.tick)%6
			g.log_entry("第七只碗 · 来取粥的是丁九，他竟替私卡收过钱。")
			g.travel(delta)
			return
		"more":
			s.bowl=2
			last=-1
		"replace","account","bond":
			s.b_end={"replace":1,"account":2,"bond":3}[key]
			s.bowl=4
			s.b_due=g.day(s.tick)+1
			g.repute(int(key!="account"),0,[0,0,2,1][s.b_end],0)
			g.log_entry("第七只碗 · "+ENDS[s.b_end]+"。次日回东坡。")
			if key=="replace":
				g.travel(1)
				return
		"sleep":
			g.travel(6-s.tick%6)
			return
		"read":
			s.bowl=5
			s.coin+=12
			g.log_entry("第七只碗 · "+ENDS[s.b_end]+"。收十二文谢礼，东坡可做短工。")
			g.sound_mark("reward")
		"work","donate":
			s.b_job=g.day(s.tick)
			if key=="donate":
				s.b_gift=s.b_job
				g.repute(1,0,0,0)
				g.log_entry("东坡挑水 · 把工钱留作米钱。善德加一。")
			else:
				s.coin+=12
				g.sound_mark("reward")
				g.log_entry("东坡挑水 · 挑满一缸水，得十二文。")
			g.travel()
			g.go("world")
			g.message("工钱已换成了米。善德加一。" if key=="donate" else "挑水得十二文。")
			return
	g.save()
