extends RefCounted

# 站点名片、人物当面对白、可以办理的当地事务。
const PEOPLE={
	"office":["议事堂","听雨楼","师父将印匣交给你。乱局已平，往后楼里靠哪一行吃饭，你也有一票。"],
	"home":["街坊 · 程婶","邻里与家宅","隔壁有间老屋，前后两进。若在这儿扎根，替你留着。"],
	"sizhou":["捕头 · 魏铎","揭榜追匪、核销案底","渡船绳上都挂了小铜铃。昨夜那条船过去，连一声响也没有。你肯走一趟？"],
	"huaishui":["船婆 · 孙九娘","寻沉铃、替船挂缆","绳没断，有人把铃舌摘了。下篙要挑背水那侧。"],
	"shuizhai":["芦荡哨 · 阿砚","探哨、夜袭水寇","船桅上挂白布的才是客船。记牢了，别伤了船户。"],
	"bianjing":["药商 · 程掌柜","收购山药、护送药车","我收新鲜药草。还有一车药要去泗州，得有人随车。"],
	"hongqiao":["桥市牙人 · 许八","鱼市交易、打听行情","太湖的腌鱼到这儿能换一笔好价钱。今早先看看收货牌。"],
	"danei":["录事 · 杜简","核对名册、呈递证词","别往宫门里闯。要递状，我替你校一遍状纸，少一个押字都要退回来。"],
	"linghu":["鱼行东家 · 桑晚","鱼市帮工、灶边叙话","装鱼先铺芦叶，留一道缝。等这一篓称完，我有件事想托你。"],
	"taihu":["渔翁 · 何伯","看风下网、救助渔船","湖上风急。旗往哪边倒，船就往另一边去找避风湾。"],
	"guta":["守塔人 · 闻空","寻药、辨灯、参悟步法","北窗有一截旧灯骨。有人把楼里的号刮了，刀痕却还在。"]
}
const PROOFS=["","对照两张收条，辨认伪印","取出刀鞘，让药童认人","请船户来作证","循灯穗找补灯人"]
const RESULTS=["","药童指认了两张收条上的同一道缺口。","刀鞘上的号，正是卢掌印领走的那把。","船户撑来小舟，悄悄接走了药童。","补灯人记得，借走灯罩的正是押印人。"]
var key=""
var tab=0
var note=""
var mode=""
var offer=[]
func hint(dest):return PEOPLE[dest][1]
func local_button(g):
	g.button("街坊",566,690,139,51,enter.bind(g,"home"),0,true,22)
func street_button(g):
	if not g.SONG_SPOTS.has(g.site):return
	var id=g.site
	g.button(PEOPLE[id][0],577,40,222,56,enter.bind(g,id),1,true,20)
func enter(g,id):
	if id=="home":
		if g.screen!="world" or g.s.at_stop!="":return
		g.site="tea"
	elif id=="office":
		if g.screen!="orders" or g.s.storm!=5 or g.s.master.is_empty():return
		g.site="hall"
	elif g.screen!="spot" or g.site!=id or g.s.at_stop!=id:return
	key=id
	note=""
	mode=""
	tab=0
	g.go("county")
func back(g):
	if g.screen not in ["county","road"]:return
	if key=="office":g.go("orders")
	elif g.s.at_stop!="":g.spot_show(g.s.at_stop)
	else:g.go("world")
func return_home(g):
	var s=g.s
	if s.at_stop=="":g.go("world");return
	var cost={"淮南泗水":1,"汴京畿辅":2,"江南太湖":3}.get(s.last_region,2)
	g.rules.ask(g,"返程 · 云汀渡",cost,home.bind(g,cost),true,"凭来时的路票同行，返程不另收钱。")
func home(g,cost):
	var s=g.s
	if s.at_stop=="":return
	s.at_stop=""
	s.last_region=""
	s.mileage+=cost
	g.log_entry("随返程车船回到云汀渡，用%d格。"%cost)
	g.travel(cost)
	g.go("world")
func order_hint(g):
	var s=g.s
	if s.storm==5:
		g.button("重整听雨楼　·　"+rank_name(s)+"　·　议事与任职",151,742,920,56,enter.bind(g,"office"),0,true,23)
	elif s.lamp_job==4 and not s.proof_use:
		g.button("接药旧证 · "+PROOFS[s.lamp_end],151,742,920,56,submit.bind(g),0,true,23)
	else:
		var line="接药时留下的物证可以帮助查案。巡山与堂内师命可同时承接。"
		if s.proof_use:line="已核实　"+proof_line(s)
		g.label(line,151,766,22,g.MUTED,965,g.font,HORIZONTAL_ALIGNMENT_LEFT)
func proof_line(s):return RESULTS[int(s.proof_use)]
func submit(g):
	var s=g.s
	if g.screen!="orders" or s.lamp_job!=4 or s.proof_use or s.storm>=5:return
	s.proof_use=s.lamp_end
	g.log_entry(proof_line(s))
	g.save()
	g.message("顾长风收下证词。押印人与守堂叛徒会少一名帮手。")
func switch(g,n):
	if g.screen!="county":return
	tab=n
	mode=""
	note=""
	g.hits.clear()
func daily(g,id):
	return int(g.s.street_days.get(id,0))!=g.day(g.s.tick)
func rep(s,id):return int(s.rep.get(id,0))
func mark(s,id,n=1):s.rep[id]=rep(s,id)+n
func add(id,name,cost=0,fee=0,enabled=true,limit=false):
	offer.append([id,name,cost,fee,enabled,limit])
func options(g):
	offer=[]
	var s=g.s
	var h=s.harbor
	var fish=int(h.get("fish",0))
	var hour=s.tick%6
	var wind=g.day(s.tick)%2
	if key=="office":
		office_options(g)
		return
	if tab==1:
		add("meal","吃碗热面 · 解虚弱",0,4,s.missed>0 or s.food_clock>0 or s.outdoor)
		add("supply","包一份干粮",0,3)
		add("sleep","住店到次日卯时 · 含饭治伤",6-hour,8)
		add("help","为店家清桌换饭",1)
		add("bandage","到医馆包扎",0,6,s.wound>0)
		add("wait","歇脚，过一格",1)
		return
	if tab==2:
		house_options(g)
		return
	match key:
		"home":
			add("merit","替乡邻抄状 · 消通缉一点",1,0,s.heat>0,true)
			add("notice","看各处告示")
			add("forge","精修兵器 · 攻势加二",2,32 if rep(s,"guild")>=2 else 38,g.blade()!=0 and int(h.get("temper"+str(g.blade()),0))<3)
			add("tea","帮程婶送茶 · 五文",1,0,true,true)
			if g.blade() and wear(s,g.blade())>0:add("repair","重磨手中兵器",1,4)
			if h.get("family_book",0) and not h.get("family_used",0):add("inherit","读前世家书 · 领修为")
		"sizhou":
			if not h.get("bell",0):add("bell","接下无声渡船案")
			elif h.bell==2:add("hand","交还铜铃 · 赏三十六文")
			elif h.bell==1:add("trace","问沉铃下落")
			else:add("closed","翻阅结案卷宗")
			add("hunt","揭榜 · 缉拿劫道刀客",1,0,s.heat<3,true)
			add("clear","具结销案 · 通缉减三",1,9 if rep(s,"official")>=2 else 18,s.heat>0,true)
			if h.get("escort",0):add("arrive","药车交货 · 领四十八文")
		"huaishui":
			if h.get("bell",0)==1:
				add("lift","背水下篙，钩船索",1)
				add("wrong","迎水打捞",1)
			add("moor","替船婆挂缆 · 十二文",1,0,true,true)
			add("reed","换芦苇笛 · 赠给桑晚",0,6,not h.get("reed",0) and not h.get("flute",0))
		"shuizhai":
			add("scout","藏身苇荡，看哨船换班",1,0,true,true)
			add("raid","申酉夜袭水寇 · 赏二十文",1,0,hour>=4 or h.get("scout",0),true)
			if hour<4:add("dusk","等到申时",4-hour)
		"linghu":
			add("dock","鱼市帮工 · 十文与一篓鱼",1,0,fish<4,true)
			add("fish","买一篓腌鱼 · 最多四篓",0,6,fish<4)
			add("walk","陪桑晚去看修船的父亲",1,0,true,true)
			if h.get("reed",0):add("flute","将芦苇笛递给桑晚",0,0,not h.get("flute",0))
			add("market","把鱼卖给当地馆子",0,0,fish>0)
			add("boat","找何伯打听太湖渔讯")
		"taihu":
			add("east","去东湾下网",1,0,daily(g,"catch") and fish<=2)
			add("west","去西湾下网",1,0,daily(g,"catch") and fish<=2)
			add("rescue","扔缆救人 · 船户人情",1,0,true,true)
		"hongqiao":
			add("market","出售全部腌鱼 · 每篓%d文"%(14+wind*4),0,0,fish>0)
			add("barge","替行会盘货 · 十一文",1,0,true,true)
			add("notice","问今日行市")
		"bianjing":
			add("drug","卖出药草 · 每株八文",0,0,s.raw_herbs>0)
			add("escort","随药车护送到泗州 · 交货领钱",2,0,not h.get("escort",0) and s.heat<3,true)
			add("case","协助药铺配药 · 金疮药一包",1,0,true,true)
		"danei":
			add("copy","替录事校对状纸 · 八文",1,0,true,true)
			add("petition","替船户呈状 · 官府声望",1,0,int(h.get("bell",0))==3 and not h.get("petition",0))
		"guta":
			add("rare","攀崖 · 需轻功或船绳",2,0,s.stride>0 or h.get("cord",0),true)
			add("step","循塔钟练步 · 修为一点",1,0,true,true)
			add("read","核对残灯 · 调查旧印",1,0,s.lamp_job==4 and not s.proof_use and s.storm<5)
func draw(g):
	g.place_bg()
	var s=g.s
	options(g)
	g.frame(Rect2(35,32,884,72),false)
	var place="云汀渡" if key=="home" else ("听雨楼" if key=="office" else g.SONG_SPOTS[key].name)
	g.label(place+"　·　"+g.clock_label()+"　　"+str(s.coin)+" 文　·　"+g.ways.status(s),63,69,24,g.LIGHT,830,g.font,HORIZONTAL_ALIGNMENT_LEFT)
	g.button("告辞",1053,37,182,57,back.bind(g),2,true,23)
	g.frame(Rect2(52,410,1176,505))
	var names=[PEOPLE[key][0],"客舍食宿","家书与人情"] if key!="office" else [rank_name(s),"门下日用","山门往来"]
	for i in 3:
		g.button(names[i],85+280*i,436,260,57,switch.bind(g,i),1 if tab==i else 0,true,22)
	g.label("干粮 %d　鱼 %d　草药 %d"%[s.ration,s.harbor.get("fish",0),s.raw_herbs],931,466,19,g.TEAL,254)
	g.seg(Vector2(93,508),Vector2(1186,508),g.EDGE)
	var line=PEOPLE[key][2]
	var bell=int(s.harbor.get("bell",0))
	if key=="sizhou" and bell>0:
		line=["","孙九娘守着淮水。去问她哪边的水不推船。","带回来了？让我看看铜铃里头的断茬。","渡口换了新铃扣。你听，船还没露头就听见响了。"][bell]
	if key=="huaishui" and bell==1:line="迎水一侧篙都站不住。找水缓的那边，往船索底下钩。"
	if key=="danei" and s.harbor.get("petition",0):line="状纸已入册，回执托周小舟带回渡口了。"
	if key=="taihu":line+=" 旗正往"+("东" if g.day(s.tick)%2 else "西")+"倒。"
	if tab==0 and key in ["sizhou","bianjing"] and s.heat>=3:line="缉令还在，不能揭榜或押车。去泗州具结，或回云汀渡街坊帮人抄状。"
	if tab==1:line="赶路人进门，先喝口热的。吃住看自己的钱袋，没钱也能帮忙换饭。"
	if tab==2:line=family_text(s)
	if key=="office":line=office_text(s)
	g.para(note if note!="" else line,99,550,1084,24,g.INK,2)
	for i in offer.size():
		var a=offer[i]
		var ok=a[4] and s.coin>=a[3] and (not a[5] or daily(g,a[0]))
		var suffix=(" · %d格"%a[2] if a[2] else "")+(" · %d文"%a[3] if a[3] else "")
		if a[5] and not daily(g,a[0]):suffix=" · 今日已办"
		g.button(a[1]+suffix,92+557*(i%2),614+int(i/2)*72,534,59,act.bind(g,a[0]),0,ok,21)
	var foot=g.ways.clock_hint(g)
	if foot=="":foot="水帮 %d　　官府 %d　　行会 %d　　通缉 %d"%[rep(s,"boat"),rep(s,"official"),rep(s,"guild"),s.heat]
	g.label(foot,88,867,21,g.MUTED,1095)

func act(g,id,confirmed=false):
	if g.screen!="county":return
	if key=="office":
		if g.s.storm!=5 or g.site!="hall":return
	elif (g.s.at_stop if g.s.at_stop!="" else "home")!=key:return
	options(g)
	var s=g.s
	var h=s.harbor
	var index=offer.find_custom(func(a):return a[0]==id)
	if index<0:return
	var a=offer[index]
	if not a[4] or s.coin<a[3] or (a[5] and not daily(g,id)):return
	var cost=a[2]
	if not confirmed and cost>0 and g.rules.ask(g,a[1],cost,act.bind(g,id,true),false,"",id in ["sleep","help","family"]):return
	g.hits.clear()
	if id in ["hunt","raid","escort"]:
		mode=id
		g.road_return="county"
		g.route_kind="county_raid"
		g.enemies_out=["劫路刀客"] if id=="hunt" else ["水寇头目","持棍喽啰"]
		g.road_line={"hunt":"缉榜上的刀客正要上车。拿下他，赏二十二文。","raid":"哨船散开了，趁机救出船户。","escort":"车辙被人用枯枝遮了。拦下劫匪，就可随车抵达泗州。"}[id]
		g.go("road")
		return
	if a[5]:s.street_days[id]=g.day(s.tick)
	s.coin-=a[3]
	var wind=g.day(s.tick)%2
	match id:
		"meal":
			g.rules.reset_meal(s)
			note="一碗热汤下肚，身上暖起来了。"
		"supply":
			s.ration+=1
			note="包好一份干粮。"
		"sleep","help":
			s.food_at=s.tick+cost
			if id=="sleep":
				g.rules.reset_meal(s)
				s.wound=0
				note="天亮了。伤处已经包好，早饭也吃过了。"
			else:
				g.rules.heal_meal(s)
				note="帮忙收碗，换来一顿热饭。"+(" 还需再歇一格。" if s.outdoor else "")
		"bandage":
			s.wound=0
			note="重新上药，伤口不再渗血。"
		"wait","dusk":
			s.outdoor=0
			note="歇过一阵，街上传来更鼓。"
		"merit","clear":
			g.repute(0,0,0,-3 if id=="clear" else -1)
			note="官府批了文书。尚余通缉 %d，旧案仍在册。"%s.heat
		"notice":note="虹桥收腌鱼每篓%d文，汴京收鲜药每株八文。泗州有船铃失窃案。"%(14+wind*4)
		"repair":
			h["wear"+str(g.blade())]=0
			note="铁匠重整了刃口和握柄，兵器恢复如初。"
		"inherit":
			h.family_used=1
			g.discipline.gain(s,0,int(h.family_book))
			note="读完上代留下的家书，修为 +%d。"%int(h.family_book)
		"forge":
			var n="temper"+str(g.blade())
			h[n]=int(h.get(n,0))+1
			h["wear"+str(g.blade())]=0
			note=g.BLADES[g.blade()]+"已精修至第%d层，装备后攻势共加%d。"%[h[n],h[n]*2]
		"tea","copy","moor","barge":
			var n={"tea":5,"copy":8,"moor":12,"barge":11}[id]
			s.coin+=n
			mark(s,{"tea":"guild","copy":"official","moor":"boat","barge":"guild"}[id])
			note="活计办妥，领到%d文，得了一份人情。"%n
		"bell","trace":
			h.bell=1
			note="到淮水找孙九娘。背着水流下篙，别叫铜铃顺水冲走。"
		"lift":
			h.bell=2
			note="从船索里勾出一只断舌铜铃。回泗州找魏捕头交证物。"
		"wrong":note="船索直往下沉。孙九娘摇头，叫你换一侧。"
		"hand":
			h.bell=3
			s.coin+=36
			mark(s,"official",2)
			g.repute(1,0,1,-1)
			note="魏铎取出断舌，缺口正合。赏三十六文。可往大内门外递状，替船户讨公道。"
		"closed":note="渡口改了铃扣，魏捕头把你的名字写在了卷末。"
		"arrive":
			h.escort=0
			s.coin+=48
			mark(s,"guild",2)
			note="车把式按了手印。领脚钱四十八文。"
		"reed":
			h.reed=1
			note="孙九娘挑了一支芦笛。带给菱湖镇的桑晚吧。"
		"scout":
			h.scout=1
			note="白旗客船已撤走。记下暗哨，现在可以提前截船。"
		"dock":
			s.coin+=10
			h.fish=mini(4,int(h.get("fish",0))+1)
			mark(s,"guild")
			note="得十文。另得腌鱼一篓。随身至多带四篓。"
		"fish":
			h.fish=int(h.get("fish",0))+1
			note="买了一篓，虹桥的行价要高些。"
		"walk","flute":
			if id=="flute":h.reed=0;h.flute=1
			mark(s,"sang",2 if id=="flute" else 1)
			note="桑晚把笛子收进袖里。「你还记得。」" if id=="flute" else "桑晚挽起袖口，指着一条新船。「等爹养好手，我要自己撑它。」"
			note+=" 交情 %d。"%rep(s,"sang")
		"market":
			var cash=int(h.fish)*((14+wind*4) if key=="hongqiao" else 5)
			h.fish=0
			s.coin+=cash
			note="腌鱼卖完，入账%d文。"%cash
		"boat":note="去太湖找何伯。船头小旗往哪边倒，就到对面湾里找鱼。"
		"west","east":
			s.street_days.catch=g.day(s.tick)
			var count=2 if (id=="west")==bool(wind) else 0
			h.fish=mini(4,int(h.get("fish",0))+count)
			note="逆风选对了水湾，收鱼两篓。随身至多带四篓。" if count else "浪把鱼群冲散了。明天换个地方试试。"
		"rescue":
			mark(s,"boat")
			mark(s,"sang")
			h.cord=1
			g.repute(1,0,1,0)
			note="救回鱼行的伙计。何伯送来船绳，桑晚也记下了这份情。"
		"drug":
			s.coin+=8*s.raw_herbs
			note="药铺付了%d文。"%(8*s.raw_herbs)
			s.raw_herbs=0
		"case":
			s.items[0]+=1
			note="药包入囊。掌柜送你一包金疮药。"
		"petition":
			h.petition=1
			mark(s,"official",3)
			g.repute(2,0,2,-2)
			note="杜简盖了朱印。『这回，卷上有船户的名字了。』官府声望加三，通缉减二。"
		"rare":
			s.raw_herbs+=3
			note="捆好三株山药。可回溪畔制药，或在汴京卖出。"
		"step":
			g.discipline.gain(s,2,1)
			note="钟声刚歇，脚下站稳了。修为 +1。"
		"read":
			s.proof_use=s.lamp_end
			note=proof_line(s)
		_:
			if key=="office":office_action(g,id)
			else:family_action(g,id,cost)
	if cost:g.travel(cost)
	if cost or id not in ["trace","closed","notice","boat"]:g.log_entry(note)
	g.save()
	g.sound_mark("reply")

func result(g,win,items):
	var s=g.s
	g.enemies_out=[]
	if win:
		s.items=items.duplicate()
		s.street_days[mode]=g.day(s.tick)
		g.discipline.gain(s,10,1)
		g.repute(1,0,1,-1)
		if mode=="escort":
			s.at_stop="sizhou"
			s.last_region=g.SONG_SPOTS.sizhou.region
			s.harbor.escort=1
			key="sizhou"
			s.travel_count+=1
			s.mileage+=2
			note="药车已进泗州城。向魏捕头交货，领四十八文。"
		else:
			var cash=22 if mode=="hunt" else 20
			mark(s,"official" if mode=="hunt" else "boat")
			s.coin+=cash
			note="匪徒已擒。得赏%d文，通缉减一。"%cash
	else:note="负伤退回，委托仍在。可在当地客舍治伤。"
	g.log_entry(note)
	if not win and s.friend and g.aff0("zhouxiaozhou")>=40 and daily(g,"rescue_hero"):
		s.street_days.rescue_hero=g.day(s.tick)
		s.wound=0
		note="周小舟把你扶上船，已包扎伤口。今日不能再帮一次。"
		g.log_entry(note)
	g.travel(2 if win and mode=="escort" else 1)
	g.spot_show(s.at_stop)
	g.message(note)
	mode=""

func family_text(s):
	var h=s.harbor
	var line="桑晚交情 %d　·　"%rep(s,"sang")
	if h.get("child",0):return line+"小满住在云汀渡。"+("今日教过功课了。" if h.get("lesson",0)==1+int(s.tick/6) else "回家可以教孩子认字。")
	if h.get("married",0):return line+"桑晚与你成家，仍在湖边经营鱼行。回云汀渡照料家宅。"
	if h.get("pledge",0):return line+"已定亲。置办好云汀渡的家宅，再来菱湖镇商议婚事。"
	return line+("云汀渡已有家宅。" if h.get("house",0) else "可回云汀渡街坊置宅。")+" 交情四点、通缉清零后可在菱湖镇求亲。"
func house_options(g):
	var s=g.s
	var h=s.harbor
	if key=="home":
		if not h.get("house",0):add("house","购置云汀渡小院",0,128)
		else:
			add("family","回家食宿，养伤至卯时",6-s.tick%6)
			add("garden","照料菜圃 · 干粮两份",1,0,true,true)
			if h.get("married",0):
				if not h.get("child",0):add("adopt","次日起收养小满",1,0,g.day(s.tick)>int(h.married))
				else:add("lesson","教小满认字 · 家学",1,0,true,true)
	if key=="linghu":
		if not h.get("pledge",0):add("pledge","请桑晚议亲 · 交情四点",1,0,rep(s,"sang")>=4 and s.heat==0)
		elif not h.get("married",0):add("marry","与桑晚成亲 · 需有屋",1,24,h.get("house",0) and s.heat==0)
		else:add("share","与桑晚照应鱼行 · 十二文",1,0,true,true)
	add("ledger","查阅往来与家书")
func family_action(g,id,cost):
	var s=g.s
	var h=s.harbor
	match id:
		"house":
			h.house=1
			note="程婶交来一串铜钥匙。回家食宿不再收钱。"
		"family":
			s.food_at=s.tick+cost
			g.rules.reset_meal(s)
			s.wound=0
			note="家中歇至卯时，吃过早饭，伤也养好了。"
		"garden":
			s.ration+=2
			note="烙了两张菜饼。"+("正赶上饭点，先吃一份。" if s.food_clock==2 and s.auto_food else "")
		"pledge":
			h.pledge=1
			note="桑晚点了头。「先说定，成了亲，我也要跑自己的船。」"
		"marry":
			h.married=g.day(s.tick)
			note="两人在鱼行摆了一桌家宴。桑晚把家里的另一把钥匙系在腰间。"
		"adopt":
			h.child=1
			note="小满愿跟你们回家。桑晚在窗边添了张小书桌。"
		"lesson":
			h.lesson=g.day(s.tick)
			mark(s,"family")
			note="小满学写自己的名字。家学 %d。"%rep(s,"family")
		"share":
			s.coin+=12
			mark(s,"sang")
			note="你记账，她掌舵。今日分到十二文。"
		"ledger":note="周小舟好感 %d　·　水帮 %d　·　行会 %d　·　官府 %d　·　家学 %d。"%[g.aff0("zhouxiaozhou"),rep(s,"boat"),rep(s,"guild"),rep(s,"official"),rep(s,"family")]

func wear(s,i):return int(s.get("harbor",{}).get("wear"+str(i),0))
func weapon_bonus(s,i):
	if not i:return 0
	return int(s.get("harbor",{}).get("temper"+str(i),0))*2-int(wear(s,i)/6)
func weapon_line(s,i):
	var grade=["素制","精制","上品","名器"][int(s.harbor.get("temper"+str(i),0))]
	return grade+"　磨损 %d/12　攻势 %+d"%[wear(s,i),weapon_bonus(s,i)]
func rank_name(s):
	return ["亲传弟子","执事","长老","掌门"][int(s.harbor.get("office",0))]
func office_text(s):
	var n=int(s.harbor.get("office",0))
	if tab==1:return "门中招待远客，每天可领一次薪俸。巡山、护送与调查仍可照常进行。"
	if tab==2:return "与各家互派人手。水帮会照应舟船，官府可作保，行会肯让利。"
	return ["完成两次巡山，累计功绩八十五，方可领执事印。","调派人手两次，累计功绩一百二十，可由长老推举。","累计功绩一百五十，得两家支持，通缉清零，可接掌听雨楼。","师父已交印。选择门规，今后领俸与武学传习由你作主。"][n]
func office_options(g):
	var s=g.s
	var h=s.harbor
	var n=int(h.get("office",0))
	var score=s.contrib+s.spent
	if tab==0:
		if n==0:add("rise","领执事印 · 巡山 %d/2"%s.patrols,1,0,s.patrols>=2 and score>=85)
		if n==1:add("rise","推举长老 · 调派 %d/2"%int(h.get("orders",0)),1,0,h.get("orders",0)>=2 and score>=120)
		if n==2:
			var count=0
			for side in ["boat","official","guild"]:
				if rep(s,side)>=2:count+=1
			add("rise","接任掌门 · 支持 %d/2"%count,1,0,score>=150 and count>=2 and s.heat==0)
		if n==3:
			add("poor","设义庄 · 领俸换善德",1,0,h.get("law","")!="poor")
			add("teach","开讲武堂 · 领俸添修为",1,0,h.get("law","")!="teach")
		add("board","查门中簿册")
	elif tab==1:
		add("salary","领俸或依门规办事",1,0,n>=1,true)
		add("guide","指点后辈 · 贡献加五",1,0,true,true)
	else:
		for i in ["boat","official","guild"]:add(i,"派弟子"+{"boat":"护渡","official":"协查失踪案","guild":"押镖"}[i],2,0,n>=1 and daily(g,"send"))
func office_action(g,id):
	var s=g.s
	var h=s.harbor
	match id:
		"rise":
			h.office=int(h.get("office",0))+1
			note="满堂见证，受任"+rank_name(s)+"。"
		"salary":
			match h.get("law",""):
				"poor":
					g.repute(2,0,1,-1)
					note="今日薪俸已送往义庄。善德 +2，通缉减一。"
				"teach":
					g.discipline.gain(s,0,2)
					note="今日开堂授艺。修为 +2。"
				_:
					s.coin+=8*int(h.office)
					note="领到薪俸%d文。"%(8*int(h.office))
		"guide":
			g.credit(5)
			note="纠正了弟子的桩步。贡献 +5。"
		"board":note="巡山 %d 次，累计功绩 %d。水帮、官府、行会各满两点即支持你。"%[s.patrols,s.spent+s.contrib]
		"poor","teach":
			h.law=id
			note="新规已写入堂册。今日起依新规领俸。"
		_:
			s.street_days.send=g.day(s.tick)
			mark(s,id)
			h.orders=int(h.get("orders",0))+1
			g.credit(6)
			note="弟子归来交差。贡献 +6，往来声望 +1。"
