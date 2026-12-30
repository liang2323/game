extends RefCounted
const EAST=preload("res://art/eastbank.png")
const ARCH=preload("res://art/shixia_pass.png")
const TITLE="一担米，过两道关"
const HOME="老冯茶肆 · 老冯"
const HOURS=["卯","辰","午","未","申","酉"]
const PLACE=["","挑担","马车","渡船","押车"]
const RESULT=["","照单交足","两岸分米","木板搭桥"]
var wharf=false
var visit=""
var who=""
var line=""
var actions=[]

func init(s):
	for k in ["rice","r_help","r_due","r_trip","r_check","r_end","r_pay","r_day","r_late","r_lost","r_rope"]:
		s[k]=int(s.get(k,0))

func deadline(g):
	var s=g.s
	var due=s.r_due if s.rice>0 else s.tick-s.tick%6+5+(6 if s.tick%6>=4 else 0)
	return due
func clock(g):
	var left=deadline(g)-g.s.tick
	return "第%d日酉时交 · 余%d格"%[g.day(deadline(g)),left] if left>=0 else "已误时 · 仍可送达"
func task(g,book):
	var s=g.s
	var state=["可接","待出发","第一关","第二关","可交差","待回访","已完成"][s.rice]
	var dest=HOME
	var text="问老冯谁去东坡送米。"
	match s.rice:
		1:
			text="茶肆挑担或雇车，渡口找小六行船。"+clock(g)
		2,3:
			dest="东坡 · 云汀渡镇中"
			text=("点镇上的「东坡路口」，查验关牌。" if s.rice==2 else "点「东坡断桥」，决定如何过溪。")+clock(g)
		4:text="带回米铺收条。老冯还欠你%d文脚钱。"%s.r_pay
		5:
			state="可回访" if g.day(s.tick)>=s.r_day else "待回访"
			text="第%d日起，再问老冯东坡的事。"%s.r_day
		6:text=RESULT[s.r_end]+"，"+("孩子有人照看。" if s.r_help else "东坡有了回信。")+("迟到。" if s.r_late else "如约送到。")
	return book.row("rice",TITLE,state,dest,text)
func topics(g,id,out):
	var s=g.s
	if rope_ready(s) and ((g.site=="dock" and id=="xiaoliu") or (s.r_rope==2 and g.site=="gate" and id=="guard")):
		out.append(["水上钉 · "+("交出钱匣" if id=="guard" else ["浮桩","去河滩","钱匣","新关牌","退还路钱"][s.r_rope]),"waterpost"])
	if g.site=="tea" and id=="laofeng":
		var name=["一担米，过两道关","东坡送米 · 选走法","东坡送米 · 回关口","东坡送米 · 回断桥","东坡送米 · 交收条","东坡送米 · 隔日回信","东坡后话"][s.rice]
		if s.rice in range(1,6):out.push_front([name,"rice"])
		else:out.append([name,"rice"])
	if s.rice==1 and g.site=="hall" and id=="shenqinghe" and s.r_help==0:out.push_front(["东坡送米 · 请她出诊","rice"])
	if s.rice==1 and g.site=="dock" and id in ["zhouxiaozhou","xiaoliu"]:out.push_front(["东坡送米 · 问船","rice"])
func start(g,water=false):
	wharf=water
	visit=g.local_person
	if wharf:post(g)
	else:open_page(g)
func lane(g):
	wharf=false
	if g.s.rice not in [2,3]:return
	visit=""
	open_page(g)
func travel_note(g,n):
	return "%d格 · "%n+("会误时" if g.s.tick+n>deadline(g) else HOURS[(g.s.tick+n)%6]+"时到")
func add(title,key,note="",ok=true):
	actions.append([title,key,note,ok])
func note(g,name,t):
	who=name
	line=t
	g.tw=0.
	g.tiptime=0.
	g.go("delivery")
func open_page(g):
	var s=g.s
	actions=[]
	match s.rice:
		0:
			add("接下这担米","take","足额三十文 · 迟到十八文")
			add("手头还有事","leave","暂不接")
			var intro="田七家闺女发热，他走不开。东坡的粥棚等着这担米下锅，肯跑一趟吗？"
			if s.gorge<5:intro="田七家闺女病了，东坡的米也没人送。你肯跑一趟吗？"
			if s.g_end==3 and not s.g_amends:intro="东坡又有人收路钱。上回的事我听说了。这回你肯把这担米平安送到吗？"
			note(g,"老冯",intro)
		1:
			if visit=="shenqinghe":
				add("领沈姑娘去田家","doctor","耗一格 · 不收诊金")
				note(g,"沈青禾","你带路。让家里人守着孩子，我去取药箱。")
			elif visit in ["xiaoliu","zhouxiaozhou"]:
				var fare=0 if s.friend and visit=="zhouxiaozhou" else 12
				add("随船过浅滩","boat",("周家旧船免钱" if fare==0 else "十二文")+" · "+travel_note(g,2),s.coin>=fare)
				add("替船家补缆，抵了船钱","mend",travel_note(g,3))
				note(g,"小六" if visit=="xiaoliu" else "周小舟","水浅，船只能停在关口下头。肯帮忙补缆就不收你钱。")
			else:
				add("自己挑担走山道","walk",travel_note(g,3))
				add("雇一辆马车","cart","十八文 · "+travel_note(g,1),s.coin>=18)
				add("替车行押货，抵掉车资","escort",travel_note(g,2))
				if s.origin==1 and not s.r_help:add("去田家替孩子看诊","doctor","郎中出身 · 耗一格")
				note(g,"老冯",("沈姑娘说孩子睡下了。" if s.r_help==1 else "孩子肯喝粥了。" if s.r_help else "想帮孩子，先去听雨楼请沈青禾。")+"也可去渡口问船。两道关都要留时间。")
		2:
			var known=s.r_trip==1 or s.g_signs==3 or s.g_notice>=2 or s.origin in [2,3] or s.r_help>0 or s.r_lost>0
			var evidence="挑担时看见旧车辙" if s.r_trip==1 else ("武馆认得关防" if s.origin==2 else ("商户认得假账" if s.origin==3 else ("田家捎来口信" if s.r_help else ("认出上次那人" if s.r_lost else "石峡旧线索"))))
			add("验明关牌，叫脚夫作证","check",evidence if known else "查过旧牌 · 耗一格")
			add("付八文，拿一张路票","pay","八文 · 不耗时",s.coin>=8)
			add("打掉私卡","fight","交手 · 耗一格")
			note(g,"拦路人","停！过桥一担八文。关牌虽旧，印是新的。")
		3:
			add("沿上游石滩绕过去，把米交足","whole","耗一格 · 东坡粥棚")
			add("给这头六户各留一升，其余用绳渡过去","split","当场交米 · 少收六文")
			add("卸车板搭桥，两岸一起抬米","bridge",("车夫帮忙 · 耗一格" if s.r_trip in [2,4] else "需雇车或押车"),s.r_trip in [2,4])
			var head=["","关牌背面是去年的戏榜，脚夫们拆了私卡。","路票背面那根缆桩……我们从没收过钱！","你赶走了那帮人？太好了！"][s.r_check]
			note(g,"粥棚管事",head+"桥断了，册上三十口都在对岸。你身后那几家，没在册上。")
		4:
			add("把收条递给老冯","collect","领脚钱 %d 文"%s.r_pay)
			note(g,"老冯",["","一担足数。你鞋上全是泥，绕到上游去了？","单子上怎么少了六升？……背面还有六个手印。","写的是米钱，怎么下面又添了一行『借车板两块』？"][s.r_end]+("粥棚熄过一次火，脚钱少了。" if s.r_late else ""))
		5:
			if g.day(s.tick)<s.r_day:
				add("帮老冯守铺到次日清晨","wait","耗%d格 · 其余限时差事照常计时"%(6-s.tick%6))
				note(g,"老冯","东坡的回船明早到。你有急事只管去忙。")
			else:
				add("收下回信","finish","记入行记")
				note(g,"老冯",["","东坡送回一只空锅。锅底写着，『下回把桥这头的人也算上。』","粥棚把花名册重抄了。末尾六家，拿手印当的名字。","今早头一辆车拉的是木匠。你借的那两块板，换成了一座桥。"][s.r_end])
		6:
			add("这就回去","leave")
			note(g,"老冯",("田家闺女好些了，托我给你留半碗甜粥。" if s.r_help else "田家托邻居请了郎中，闺女退热了。")+("茶叶运得进来，一包只收两文。" if discount(s) else "东坡的路钱还没撤，茶价照旧。"))

func discount(s):
	return s.rice==6 and (s.r_check!=2 or s.r_end==3 or s.r_rope==3)
func tea_price(g,it):
	if g.shop_id=="chasi" and str(it.id)=="tea" and discount(g.s):return 2
	return int(it.cost)
func leave(g):
	if g.screen!="delivery":return
	if visit!="" and g.s.rice not in [2,3]:g.at_place(g.site)
	else:g.go("world")
func draw(g):
	var s=g.s
	if wharf and s.r_rope in [1,2] and visit!="guard":g.draw_texture_rect(preload("res://art/bg_tan.png"),Rect2(-216,-318,1712,1284),false)
	elif s.rice in [2,3]:
		g.draw_texture_rect(ARCH if s.rice==2 else EAST,Rect2(0,0,1280,960),false)
	else:g.place_bg()
	g.frame(Rect2(32,28,485,76),false)
	g.label("水上钉" if wharf else TITLE,47,66,31,g.GOLD,455,g.brush)
	g.button("稍后再办" if s.rice<6 else "告辞",1035,37,194,55,leave.bind(g),2,true,22)
	var top=766-61*maxi(0,actions.size()-1)
	var y=top-155
	g.frame(Rect2(60,y,1160,910-y))
	var portraits={"老冯":"laofeng","小六":"xiaoliu","沈青禾":"shenqinghe","周小舟":"zhouxiaozhou","守城士兵":"guard","接防校尉":"guard","巡检弓手":"guard"}
	var x=109
	if portraits.has(who):
		g.draw_portrait(portraits[who],Rect2(106,y+29,103,103))
		x=242
	g.label(who,x,y+42,32,g.RED,250,g.brush,HORIZONTAL_ALIGNMENT_LEFT)
	var timing=clock(g) if s.rice<4 else ("迟到" if s.r_late else "如约")
	if wharf:timing="云汀渡 · "+("城门" if visit=="guard" else "河滩" if s.r_rope in [1,2] else "渡口")
	if s.rice in [2,3]:timing=PLACE[s.r_trip]+" · "+timing
	g.label(g.clock_label()+"　"+str(s.coin)+"文　｜　"+timing,490,y+42,21,g.TEAL,675,g.font,HORIZONTAL_ALIGNMENT_RIGHT)
	g.seg(Vector2(x,y+65),Vector2(1168,y+65),g.EDGE,1)
	g.para(line.substr(0,int(g.tw*g.TWSPD)),x,y+91,1168-x,25,g.INK,2)
	for i in actions.size():
		var a=actions[i]
		var yy=top+i*61
		g.button("",105,yy,1070,54,choose.bind(g,a[1]),0,a[3])
		g.label(a[0],129,yy+27,24,g.LIGHT if a[3] else g.INK,585,g.font,HORIZONTAL_ALIGNMENT_LEFT)
		g.label(a[2],725,yy+27,22,g.GOLD if a[3] else g.INK,420,g.font,HORIZONTAL_ALIGNMENT_RIGHT)
	var hint="镇上可暂离，回来继续。" if s.rice in [2,3] else "可先去别处办事。"
	if s.rice==1:hint="走法的用时只算到关口。"
	if s.rice==6:hint="去渡口找小六，问那根缆桩。" if rope_ready(s) and not s.r_rope else "东坡来信已记入行记。"
	if s.rice==6 and not s.bowl:hint="再问老冯「第七只碗」。"+hint
	if wharf:hint="离开后可回渡口找小六。"
	if g.c1v() in [1,2,3] and g.case_remaining()>0:hint+="　阿牛距押送还剩%d格。"%g.case_remaining()
	g.label(hint,102,857,20,g.MUTED,1070)
func choose(g,key,confirmed=false):
	if g.screen!="delivery" or not actions.any(func(a):return a[1]==key and a[3]):return
	if not confirmed and key=="wait" and g.rules.ask(g,"帮老冯守铺",6-g.s.tick%6,choose.bind(g,key,true)):return
	actions.clear()
	g.sound_mark("reply")
	var s=g.s
	if wharf and key!="leave":
		post_pick(g,key)
		return
	match key:
		"leave":leave(g);return
		"take":
			s.r_due=deadline(g)
			s.rice=1
			g.log_entry("东坡送米 · 第%d日酉时前后送到。可先请沈青禾出诊。"%g.day(s.r_due))
			g.save()
		"doctor":
			s.r_help=1 if visit=="shenqinghe" else 2
			g.repute(1,0,0,0)
			g.log_entry("田家 · "+("沈青禾带了药箱出诊。" if s.r_help==1 else "你替孩子看过诊，家人在旁照料。"))
			g.travel()
			if s.r_help==1:
				g.go("world")
				g.message("田家捎话：关牌是借来的。回茶肆找老冯，或去渡口。")
				return
		"walk","cart","escort","boat","mend":
			var fee=18 if key=="cart" else (12 if key=="boat" and not (s.friend and visit=="zhouxiaozhou") else 0)
			if s.coin<fee:open_page(g);return
			s.coin-=fee
			s.rice=2
			s.r_trip={"walk":1,"cart":2,"escort":4,"boat":3,"mend":3}[key]
			visit=""
			g.log_entry("前往东坡 · "+PLACE[s.r_trip]+"，付%d文。"%fee)
			g.travel({"walk":3,"cart":1,"escort":2,"boat":2,"mend":3}[key])
		"check","pay":
			if key=="pay" and s.coin<8:open_page(g);return
			var wait=key=="check" and s.r_trip!=1 and s.g_signs!=3 and s.g_notice<2 and s.origin not in [2,3] and not s.r_help and not s.r_lost
			s.rice=3
			s.r_check=1 if key=="check" else 2
			if key=="pay":s.coin-=8
			g.log_entry("东坡路口 · "+("脚夫翻过关牌，背面竟是去年的戏榜。众人拆了私卡。" if key=="check" else "交了八文，路票背面画着一根缆桩。"))
			if wait:g.travel()
			else:g.save()
		"fight":
			g.route_kind="rice_gate"
			g.road_return="world"
			g.enemies_out=["劫路刀客"]
			g.road_line="拦路人拔出刀，木牌底下露出半行旧戏文。暂退后仍可从东坡路口回来。"
			g.go("road")
			return
		"whole","split","bridge":
			if key=="bridge" and s.r_trip not in [2,4]:open_page(g);return
			var elapsed=0 if key=="split" else 1
			s.r_end={"whole":1,"split":2,"bridge":3}[key]
			s.rice=4
			s.r_late=int(s.tick+elapsed>s.r_due)
			s.r_pay=(18 if s.r_late else 30)-(6 if key=="split" else 0)
			g.repute([0,0,2,1][s.r_end],0,1 if key=="bridge" else 0,0)
			g.log_entry("东坡 · "+RESULT[s.r_end]+"，"+("迟到" if s.r_late else "准时")+"。回茶肆领%d文。"%s.r_pay)
			g.travel(elapsed)
			g.go("world")
			g.message("东坡收条 · "+RESULT[s.r_end]+"。回茶肆找老冯。")
			return
		"collect":
			s.rice=5
			s.r_day=g.day(s.tick)+1
			s.coin+=s.r_pay
			g.sound_mark("reward")
			g.log_entry("东坡收条 · 已拿到%d文。明日来听回信。"%s.r_pay)
			g.save()
		"wait":g.travel(6-s.tick%6)
		"finish":
			if g.day(s.tick)<s.r_day:open_page(g);return
			s.rice=6
			g.log_entry("东坡回信 · "+line+("茶肆粗茶叶降为两文。" if discount(s) else "买路钱还在收。"))
			g.save()
	open_page(g)
func result(g,won,items):
	var s=g.s
	visit=""
	g.enemies_out=[]
	if won:
		s.items=items.duplicate()
		s.rice=3
		s.r_check=3
		g.discipline.gain(s,10,1)
		g.log_entry("东坡 · 拆掉私卡，路钱退还脚夫。")
	else:
		s.r_lost=1
		g.log_entry("东坡 · 退到路口，米仍在。认出旧戏榜，可请人作证。")
	g.travel()
	open_page(g)

func rope_ready(s):
	return s.rice==6 and (s.r_check==2 or s.g_notice>=3 or s.r_rope>0)
func rope_task(g,b):
	var n=g.s.r_rope
	if n==0:return b.row("rope","水上钉","可接","渡口 · 小六","东坡路票与漂走的缆桩有何关系？")
	if n==1:return b.row("rope","水上钉","进行中","渡口 · 小六","跟小六起缆，看看桩下拴着什么。")
	if n==2:return b.row("rope","水上钉","待定夺","渡口 · 小六","带着钱匣去城门见守兵，或交给小六召集脚夫。")
	return b.row("rope","水上钉","已完成","渡口 · 小六","守兵封了私卡。" if n==3 else "脚夫按票领回了路钱。")
func post(g):
	var s=g.s
	actions=[]
	var npc=g.rules.guard(g.s) if visit=="guard" else "小六"
	match s.r_rope:
		0:
			add("陪小六去河滩","follow","走水路 · 耗一格")
			var why="你路票背面那三道刻痕，跟第三根缆桩上的一模一样。" if s.r_check==2 else "那根会走路的缆桩又漂回来了！这回底下挂着东坡的路票。"
			note(g,"小六",why+"我拉过底下的绳，沉得很。")
		1:
			add("借着退潮，把绳拉上来","pull","认绳结 · 不耗时" if s.g_notice>=3 else "慢慢起缆 · 耗一格")
			note(g,"小六","看清了！那截木头底下是空的。水一涨，连绳带桩就往下漂。")
		2:
			if visit=="guard":
				add("看着守兵点清钱，拿走封存凭据","seal","名望加二 · 撤卡")
				note(g,npc,"收钱的木印在这儿，收钱的人跑不了。匣子先封上，退钱得等结案。")
			else:
				add("请脚夫来对票，把钱退回去","share","善德加二 · 凭票退钱")
				add("带匣子回镇，先找城门守兵","carry","交由官府查印")
				note(g,"小六","一匣子买路钱！每八文一串，串上都夹着半张路票。底下还压着一枚关防木印。")
		3,4:
			add("收好凭据，回去","leave")
			note(g,npc,("听说关口换了块新牌，上面写着『此路不收一文』。" if npc=="小六" else "告示已经发下去。关口再有人伸手，拿这张凭据来找我。") if s.r_rope==3 else ("那位婆婆把钱数了三回，临走把系钱的绳也要走了。"+("你那八文，也退回来了。" if s.r_check==2 else "")))
func post_pick(g,key):
	var s=g.s
	match key:
		"follow":
			s.r_rope=1
			g.log_entry("水上钉 · 与小六去河滩起缆。")
			g.travel()
		"pull":
			s.r_rope=2
			g.log_entry("水上钉 · 缆桩下有铜钱、路票和木印。找小六退钱，或送城门查办。")
			g.travel(0 if s.g_notice>=3 else 1)
		"carry":
			g.go("world")
			g.message("去城门，当面把钱匣交给守兵。")
			return
		"seal","share":
			if s.r_rope!=2:return
			s.r_rope=3 if key=="seal" else 4
			if key=="seal":
				g.repute(0,0,2,0)
				g.log_entry("水上钉 · 封匣查印，撤去私卡。名望加二。")
			else:
				g.repute(2,0,0,0)
				if s.r_check==2:s.coin+=8
				g.log_entry("水上钉 · 依票退款，善德加二。"+("领回八文。" if s.r_check==2 else ""))
			g.sound_mark("reward")
			g.save()
	post(g)
