extends RefCounted
# 只存玩家的决定。读档后由卷轴指路，回原地续办。
const GATE=preload("res://art/shixia_pass.png")
const TIAN_FACE=preload("res://art/tianqi.png")
const ART=preload("res://art/ravine.png")
const FINALS=["","摊在日头底下","一碗热面","封口钱"]
var place=""
var lines=[]
var options=[]
var current=0

func init(s):
	for key in ["gorge","g_signs","g_path","g_raid","g_end","g_day","g_seen","g_amends","g_notice"]:
		s[key]=int(s.get(key,0))

func tea_name(s):
	match s.gorge:
		0:return "山里的传闻 · 空碗"
		1,2,3:return "再问石峡的事"
		4:return "借虎过关 · 还碗"
		5:return "那张空凳"
		_:return "后来，田七呢？"

func path_name(s):
	return ["石峡口 · 树上的碗","借虎过关 · 进峡","借虎过关 · 查山径","借虎过关 · 拦粮车"][s.gorge]

func task(g,book):
	var s=g.s
	var id="ravine"
	var title="借虎过关"
	var home="老冯茶肆 · 老冯"
	var road="渡外山林 · 石峡口"
	match s.gorge:
		0:return book.row(id,title,"可接",home,"向老冯打听空碗，或去渡外山林看树上的碗。")
		1:return book.row(id,title,"进行中",road,"到渡外山林，选「借虎过关 · 进峡」。")
		2:return book.row(id,title,"进行中",road,"查山径，留意虎崽脚边的绳子与路上车辙。")
		3:return book.row(id,title,"进行中",road,"拦下粮车。留心车夫说的每一句话。")
		4:return book.row(id,title,"可交差",home,"把那只豁口碗带回去，告诉老冯昨夜的事。")
		5:
			if g.day(s.tick)<s.g_day:return book.row(id,"空凳留谁","待回访",home,"第 %d 日起再去茶肆。可在行记的任务页歇息。"%s.g_day)
			return book.row(id,"空凳留谁","可回访",home,"回老冯茶肆，看看那张空凳。")
		_:return book.row(id,title,"已完成",home,FINALS[s.g_end]+"　·　"+["","脚夫替你探路。","田七教你听风辨兽。","已退回路钱，旧过仍记。" if s.g_amends else "山口又挂起了虎旗。"][s.g_end])

func scene(g,dialog,acts):
	lines=dialog
	options=acts
	current=0
	g.go("gorge")
	g.tw=0.
	g.tiptime=0.

func advance(g):
	if current>=lines.size():return
	if g.tw*g.TWSPD<str(lines[current][1]).length():g.tw=99.;return
	current+=1
	g.tw=0.
	g.hits.clear()

func leave(g):
	if place!="woods":g.at_place(place)
	else:g.go("woods")

func draw(g):
	if place!="woods":g.place_bg()
	else:g.draw_texture_rect(GATE if g.s.gorge>=3 else ART,Rect2(0,0,1280,960),false)
	g.frame(Rect2(32,28,456,74),false)
	g.label("借虎过关　·　"+{"tea":"老冯茶肆","woods":"石峡口","dock":"渡口","gate":"城门"}[place],48,65,30,g.GOLD,424,g.brush)
	g.button("稍后再来",1042,36,184,56,leave.bind(g),2,true,22)
	if place=="woods" and g.s.gorge in [2,3]:
		g.frame(Rect2(853,119,373,73),false)
		g.label(("✓ " if g.s.g_signs&1 else "○ ")+"辙印　  "+("✓ " if g.s.g_signs&2 else "○ ")+"活结",869,155,22,g.LIGHT,341)
	if current<lines.size():
		var who=lines[current][0]
		var words=lines[current][1]
		if who=="我":g.speech_box(g.s.hero,words,null,g.s.skin)
		elif who in ["老冯","小六","守城士兵"]:g.speech_box(g.rules.guard(g.s) if who=="守城士兵" else who,words,g.get_portrait({"老冯":"laofeng","小六":"xiaoliu","守城士兵":"guard"}[who]),-1,who=="守城士兵")
		elif who=="田七":
			var head=AtlasTexture.new()
			head.atlas=TIAN_FACE
			head.region=Rect2(97,34,570,570)
			g.speech_box(who,words,head,-1,true)
		else:g.speech_box(who,words)
		# 对话热区铺满画面，保留单独的离开按钮。
		g.hot(Rect2(1042,36,184,56),leave.bind(g))
		return
	var y=848-options.size()*69
	g.frame(Rect2(66,y-95,1148,1015-y))
	g.label("如何行事" if options.size()>1 else "下一步",115,y-48,32,g.TEAL,450,g.brush,HORIZONTAL_ALIGNMENT_LEFT)
	g.label(g.clock_label(),732,y-48,21,g.MUTED,427,g.font,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in options.size():
		var a=options[i]
		g.button(a[0],112,y+i*69,1056,56,choose.bind(g,a[1]),1 if a[1] in ["strike","bandits","hush"] else 0,true,22)

func tea(g):
	if g.screen!="meet" or g.site!="tea" or g.local_person!="laofeng":return
	place="tea"
	var s=g.s
	match s.gorge:
		0:
			var clue="你在石峡口跟虎交过手。它身边，可有只白瓷碗？" if s.g_seen else "那张凳子劳你空着。田七还没来吃面。"
			var lead=[["老冯",clue]]
			if not s.g_seen and g.c1v()==1 and g.has_clue("gou"):
				lead.push_front(["老冯","你问昨夜的动静。狗没叫，人倒是来过一个。来，你坐这边。"])
			scene(g,lead+[["我","田七？门口那张告示说，他昨夜在石峡口叫虎吃了。"],["老冯","那你说，今早隔着门板喊我的是谁？那人说，『冯叔，我是田七。三顿面钱，连碗，今晚一并还你。』"],["老冯","田七打小就结巴。三顿面钱，他说个『三』，够我把葱切完了。门外那位，一口气说到了底。"]],[["我去石峡口找他。这碗面，您先别下锅。","accept"],["等我腾出手再来。","leave"]])
		1,2,3:scene(g,[["老冯","碗沿上有道豁口。他总把缺口转到左手边，怕划了嘴。石峡口就在渡外山林。"]],[["回镇上。","leave"]])
		4:report(g)
		5:
			if g.day(s.tick)<s.g_day:
				scene(g,[["老冯","天还没过完，街坊的嘴倒把这事传了三遍。明儿再来，我给你留个座。"]],[["改日再来。","leave"]])
			else:epilogue(g)
		_:scene(g,[["老冯",["","田七在关前替担夫抄过路的账，手上的老茧换了地方。","田七在茶肆帮厨。你听，后头揉面那声儿，一下一下的。","过峡的脚夫又少了。那张空凳，我还是没舍得劈。"][s.g_end]]],[["告辞。","leave"]])

func mountain(g):
	if g.screen!="woods" or g.s.gorge>3:return
	place="woods"
	var s=g.s
	if s.gorge<2:
		var intro="一只白瓷碗倒扣在断枝上，缺口朝左。头顶落下几片碎树皮。"
		scene(g,[["石峡口",intro],["树上的人","别、别过来！它守了一宿了。它不动，我也不敢动。"],["我","树下两道新车辙。告示说虎吃了人，谁还敢往里赶车？"]],[["循着车辙进峡　·　耗一时辰","enter"],["记下地方，先回镇。","remember"]])
	elif s.gorge==2:investigate(g)
	else:intercept(g)

func investigate(g):
	var s=g.s
	var acts=[]
	if not s.g_signs&1:acts.append(["蹲下辨一辨泥里的车辙。","tracks"])
	if not s.g_signs&2:acts.append(["绕到石背后，看看虎崽脚边那条绳。","knot"])
	else:acts.append(["隔着石壁解开活结，给母虎留一条退路。","free"])
	acts.append(["正面逼退母虎，掩护树上的人下来。　〔交手〕","strike"])
	scene(g,[["石峡口","母虎低低咆哮。每往前走两步，它总要停下来，回头看一眼石缝。"]],acts)

func rescue(g,peace):
	var s=g.s
	s.g_path=1 if peace else 2
	s.gorge=3
	g.log_entry("借虎过关 · "+("解开活结，母虎衔走幼崽。" if peace else "挡住虎扑，将田七接下树。"))
	g.save()
	var how="绳圈一松，小虎踉跄两步。母虎衔住它的后颈，消失在竹影里。" if peace else "你挡开最后一扑，接住从树上摔下来的脚夫。他趁势割断绳圈，母虎衔起幼崽退进山里。"
	scene(g,[["石峡口",how],["田七","我、我收了他们十文钱。他们叫我把碗挂树上，装成被虎吃了。他们说，山一封，过两车货就放了小的。"],["我","钱拿到了，你怎么又回来了？"],["田七","我听见它叫了一夜。那小东西，叫得跟我家闺女饿了似的。"],["石峡口","远处车轮碾过碎石。田七把钱攥得太紧，掌心里印出几个小方孔。"]],[["去关前看看那车货。","cart"],["记下车辙，稍后再追。","leave"]])

func intercept(g):
	var acts=[["截住赶车的两名刀客，留下货和收钱的账。　〔交手〕","bandits"]]
	if g.s.g_signs==3:
		acts.append(["亮出证据，当众拆穿这笔买路钱。　〔辙印与活结〕","expose"])
	acts.append(["拿八十文封口钱，放车过去。　〔恶行〕","hush"])
	if g.s.g_signs!=3:acts.append(["先退回栅门边，找找他们留下的证据。","search"])
	scene(g,[["赶车人","过峡的每担二十文。没带钱的，拿米抵。"],["石峡口","赶车人低头对同伴说，『老冯那头我喊过了，他等到今晚才会找人。』田七一下子站了起来。"],["田七","你去过茶肆？你、你用我的名儿跟冯叔说了什么？"],["赶车人","三顿面钱，连碗，今晚一并还他。你欠的，我替你应了。"],["田七","你车上的米……是、是他们一把一把从担子里掏出来的？"],["赶车人","你那十文钱，又是哪儿来的？少侠，八十文，买你也忘了这回事。"]],acts)

func end_cart(g,route):
	var s=g.s
	s.g_raid=route
	s.gorge=4
	var said=""
	if route==1:said="刀客丢下账本逃进林子。赶车人想跑，车后伸出七八条扁担，把他横着架了回来。"
	if route==2:said="你掀起车尾的麻绳，露出一样的双股活结。再拿缺了铁钉的车轮往辙上一对，躲在林中的脚夫一个接一个走了出来。"
	if route==3:
		s.coin+=80
		g.repute(0,4,0,2)
		g.sound_mark("reward")
		said="你收下八十文，车轮从散落的米上碾过去。田七没看你，只把自己那十文钱一枚枚摆在路边。"
	g.log_entry("借虎过关 · "+["","夺回路账。","凭车辙和绳结揭穿骗局。","收了八十文封口钱，恶行 +4，通缉 +2。"][route]+"回茶肆还碗。")
	g.save()
	scene(g,[["石峡口",said],["田七","这、这个，你替我还给老冯。"] ,["石峡口","碗里多了一点东西。十文钱，压着一张写满脚夫名字的纸。" if route!=3 else "空碗放到你手上。那道豁口，正朝着你的嘴。"]],[["收好碗，回渡外山路。","leave"]])

func report(g):
	if g.s.g_raid==3:
		scene(g,[["老冯","碗回来了。人呢？"],["我","他说他不回来了。"],["老冯","……这句倒像他会说的。"]],[["放下空碗。","paid"]])
	else:
		scene(g,[["老冯","他在后门站了半个时辰，话没说完，十文钱倒数了六遍。我让他进来，你听他说。"],["田七","告、告诉大家吧。我收过钱。我就怕我说到一半，他们不肯听了。"]],[["把账本和十文钱交给脚夫们，当众把前因后果说清。","open"],["把碗递给田七。你自己说，我们等着。","speak"]])

func decide(g,ending):
	var s=g.s
	s.g_end=ending
	s.gorge=5
	s.g_day=g.day(s.tick)+1
	var msg=""
	var talk=[]
	if ending==1:
		s.coin+=36
		g.repute(2,0,4,0)
		msg="脚夫送来谢礼三十六文，善德 +2，名望 +4。"
		talk=[["老冯","大家拿筷子蘸了茶水，在账上对各家的数。这一回，没一个让田七代签。"],["田七","我自己那笔，也、也得记。"]]
	elif ending==2:
		s.items[0]+=2
		g.repute(4,0,1,0)
		msg="老冯赠金疮药两包，善德 +4，名望 +1。"
		talk=[["田七","我收过……十、十……"],["茶肆里","有人要替他接话。你把筷子放下，那人看了看你，也把筷子放下。"],["田七","十文。我替他们封的路。我愿给各家挑米抵债。"]]
	else:
		msg="封口钱已入袋。茶肆里没人再问你的来历。"
		talk=[["茶肆里","老冯把面捞出来，搁在后门的石阶上。你等了很久，没听见他喊堂倌。"]]
	if ending!=3:g.sound_mark("reward")
	g.log_entry("借虎过关 · "+FINALS[ending]+"。"+msg)
	g.save()
	talk.append(["空凳留谁",msg+" 明日以后，再来看看那张空凳。"])
	scene(g,talk,[["起身离开。","leave"]])

func epilogue(g):
	var s=g.s
	var extra=""
	var story=[]
	match s.g_end:
		1:
			story=[["老冯","你瞧那张凳子，昨儿还是田七坐，今儿换成个小娃儿，拿着块木板，教他爹写自个儿的名字。"],["老冯","脚夫们把沿途的暗记都画在这张纸上了，你认一认。"]]
			extra="认得脚夫路标。今后自由探路、巡山时，开局行动条增加一成。"
		2:
			story=[["田七","我在后厨揉了一宿的面，旧账清了。这回……轮、轮到我请。"],["茶肆里","碗转了半圈，豁口正朝着你。没等你端起来，他伸出一根沾着面粉的手指，把碗拨正了。"],["田七","竹林里的鸟要是从低处一齐飞，底下有东西在跑。你、你在山里留神。"]]
			extra="田七教你听林。今后遭遇虎狼时，开局行动条增加两成。"
		3:
			story=[["老冯","今早有人赊了块布，说要画虎。我问他做什么用，他说，东边的路也能收钱。"],["茶肆里","你刚坐下，旁边挑担的两人便端着碗挪开了。"]]
			extra="商旅把你的相貌报给巡检，通缉 +1。"
			g.repute(0,0,0,1)
	if s.g_path==1:story.append(["老冯","对了，有人看见两行足印，一大一小。过了北坡，就一道往山深处去了。"])
	s.gorge=6
	g.log_entry("空凳留谁 · "+extra)
	g.save()
	story.append(["江湖见闻",extra])
	scene(g,story,[["喝完这碗茶。","leave"]])

func fight(g,route):
	g.route_kind=route
	g.road_return="woods"
	g.enemies_out=["猛虎"] if route=="gorge_cat" else ["劫路刀客","山贼"]
	g.road_line="护住树上的田七，把母虎逼回石壁旁。留意它扑击前压低的肩背。" if route=="gorge_cat" else "两个刀客拔刀护住车后的账匣。田七转身去喊被拦在路上的脚夫。"
	g.go("road")

func result(g,id,won,items):
	place="woods"
	g.enemies_out=[]
	if not won:
		g.log_entry("石峡口暂退。回渡外山林可接着办。")
		g.travel()
		scene(g,[["石峡口","你从崖下退回松林，喘匀一口气。小径还在，回头仍能接着查。"]],[["重整行装，回到山路。","leave"]])
		return
	g.s.items=items.duplicate()
	g.discipline.gain(g.s,10 if id=="gorge_cat" else 14,1)
	g.travel()
	if id=="gorge_cat":rescue(g,false)
	else:end_cart(g,1)

func choose(g,key):
	if g.screen!="gorge" or current<lines.size():return
	if not options.any(func(a):return a[1]==key):return
	options=[]
	g.sound_mark("reply")
	var s=g.s
	match key:
		"notice":
			if not s.g_notice:
				s.g_notice=1
				g.log_entry("渡口传言 · 车夫把银钱塞在第三根缆桩下。可问问城门守兵。")
				g.save()
			leave(g)
		"afloat":
			if s.g_notice==2:
				s.g_notice=3
				g.log_entry("渡口异闻 · 第三根缆桩一夜挪了三丈。东坡送米回访后，再找小六。")
				g.save()
			leave(g)
		"refund":
			if place!="gate" or s.g_amends or s.coin<80 or s.g_end!=3 or s.gorge!=6:return
			s.g_amends=1
			s.coin-=80
			g.repute(0,0,0,-2)
			g.log_entry("城门还钱 · 退回八十文。通缉减二，恶行仍记。")
			g.save()
			scene(g,[["守城士兵","一人二十文，四个人，正好。签字你来，我替你按住纸。"]],[["告辞。","leave"]])
		"accept","remember":
			s.gorge=1
			g.log_entry("借虎过关 · 去渡外山林的石峡口，找失踪的田七。")
			g.save()
			leave(g)
		"leave":leave(g)
		"enter":
			s.gorge=2
			g.log_entry("借虎过关 · 虎守着石缝，脚夫困在树上。")
			g.travel()
			investigate(g)
		"tracks","knot","search":
			var found=3 if key=="search" else (1 if key=="tracks" else 2)
			s.g_signs=s.g_signs|found
			var words="车辙里每隔一圈就少一颗钉印。路上那辆车，左轮也恰好缺了一枚铁钉。" if found==1 else "绳头绕到石壁背面，打的是双股活结。隔着石头也能够着，不必从母虎身前走。"
			if found==3:words="车轮每转一圈，泥里就少一枚钉印。栅门上垂着半截绳，双股活结与车尾的绑法一样。"
			g.log_entry("石峡口 · "+words)
			g.save()
			scene(g,[["山径所见",words]],[["回到关前。","cart"]] if found==3 else [["再看一看。","look"]])
		"look":investigate(g)
		"strike":fight(g,"gorge_cat")
		"free":rescue(g,true)
		"cart":intercept(g)
		"bandits":fight(g,"gorge_cart")
		"expose":end_cart(g,2)
		"hush":end_cart(g,3)
		"open","speak","paid":decide(g,{"open":1,"speak":2,"paid":3}[key])

func witness(g):
	if g.screen!="meet" or g.s.gorge<5:return
	var s=g.s
	place=g.site
	if place=="dock" and g.local_person=="xiaoliu":
		var news=["","田七每替人写个名字，就收一粒米。我还笑他小气。他把米往地上一排……少了一粒，便知道还有一家没领。","田七跟人道歉，打了三回磕巴。我都替他急。奇了，茶馆里一个催的都没有。","客官，往后过峡要收钱吗？我娘在东坡，我问准了，省得她挑着担白走一遭。"][s.g_end]
		if s.g_amends:news="八十文都退了。我娘说那日确实见着你了。你要问她肯不肯原谅你，得自己去问。"
		if s.get("r_rope",0)>0:
			scene(g,[["小六",news],["小六",["","那截木头还拴在河滩，等你来拉。","那匣钱，还有人来问。","木印交了官，过桥再没人收钱了。","脚夫领了钱，这回一文都没少。"][s.r_rope]]],[["告辞。","leave"]])
			return
		if s.g_notice>=2:
			scene(g,[["小六",news],["小六","谁立的？我哪知道。我就记得，今早那根桩子往下游挪了三丈。"],["我","你就没瞧见它怎么动的？"],["小六","昨夜涨水，它跟着浮上来了。怪就怪在，别的桩子都没动。"]],[["把这桩怪事记在行记里。","afloat"]] if s.g_notice==2 else [["告辞。","leave"]])
			return
		scene(g,[["小六",news],["小六","还有个怪事。新来的车夫不认路，一到渡口，却知道把银钱往第三根缆桩底下塞。"]],[["记下第三根缆桩。","notice"]])
	elif place=="gate" and g.local_person=="guard":
		var text=["","上头叫我们抄一份脚夫的名册，田七不肯，说这些字各家才认得，谁也不许拿走。","原来田七还活着！我娘昨儿特地去吃他一碗面。嫌咸，又添了半碗汤。","石峡的路钱，有人说你也分了一份。若真想还，就当着这些挑担的面还。"][s.g_end]
		var acts=[["告辞。","leave"]]
		if s.g_amends:text="钱已当面退清了。至于你那天放车过去的事，簿子上一个字都没改。"
		elif s.g_end==3 and s.gorge==6 and s.coin>=80:acts.push_front(["当面退还八十文　·　通缉减二，恶行仍记。","refund"])
		elif s.g_end==3 and s.gorge==6:text+=" 凑够八十文再来。"
		if s.g_notice and not s.get("r_rope",0):
			text+=" 第三根缆桩？那根桩上月底就让水冲走了。你问问小六，谁又把它立了起来。"
			if s.g_notice==1:
				s.g_notice=2
				g.log_entry("渡口传言 · 守兵说第三根缆桩早被冲走了。回渡口问小六。")
				g.save()
		scene(g,[["守城士兵",text]],acts)
