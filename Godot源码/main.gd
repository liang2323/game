extends Control
const Cast=preload("res://cast.gd")
const T=preload("res://tales.gd")
const SE=preload("res://story_extra.gd")
const CC=preload("res://content_catalog.gd")
const REL=preload("res://relations.gd")
const CH=preload("res://chuan.gd")
const GOLD=Color("e5be75")
const LIGHT=Color("ffeac2")
const MUTED=Color("645440")
const INK=Color("28231f")
const TEAL=Color("164945")
const RED=Color("982f24")
const PAPER=Color("f3e6c8")
const DARK=Color("172e2d")
const EDGE=Color("64462e")
const W=1280
const H=960
var brush:Font
var font:Font
var ui:Font
var images={}
var grain:Texture2D
var hits=[]
var mouse=Vector2(-100,-100)
var screen="title"
var tm=0.0
var age=0.0
var tip=""
var tiptime=0.0
var edit=LineEdit.new()
var player=AudioStreamPlayer.new()
var sound=true
var music_enabled=true
var music_fade:Tween
var path=""
var prior_bag = []
var old_outfit=[]
var mirror
var mannequin
var birth_spear=false
var spear_demo="thrust"
var dress_ally=false
var yaw=-.34
var demo_time=-1.
var demo_index=0
var closeup=false
var spear_source=""
func style_index():
	if spear_source!="":return 9
	return 2 if dress_ally else int(s.look)
func wear_index():
	if spear_source!="":return 0
	return int(s.ally_blade) if dress_ally else blade()
func wardrobe(source=""):
	if source=="" and before=="battle":return
	spear_source=source
	dress_ally=false
	go("wardrobe")
	mirror=preload("res://battle_stage.gd").new()
	mirror.era=era
	mirror.setup(self)
	mirror.viewport.size=Vector2i(760,928)
	mirror.backdrop.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	mirror.backdrop.size=Vector2(475,580)
	mirror.backdrop.position=Vector2(149,180)
	redress()
func redress():
	demo_time=-1.
	demo_index=0
	yaw=-.78 if style_index()==9 else -.34
	closeup=false
	if is_instance_valid(mannequin):
		mannequin.hide()
		mannequin.queue_free()
		mirror.actors.clear()
	mannequin=mirror.spawn(style_index())
	pose_display(0.)
func pose_display(dt):
	var cam=mirror.camera
	var spear=style_index()==9
	var armed=wear_index()>0 or spear
	var duration=2.08 if armed else 1.46
	if demo_time>=0:
		demo_time+=dt
		if demo_time>=duration:demo_time=-1.
	var progress=maxf(0.,demo_time/duration)
	var zoom=smoothstep(0.,.22,minf(progress,1.-progress))
	var center=.928
	var shift=0.
	cam.size=.555 if closeup else 2.195
	if closeup:
		center=1.58 if spear else [1.595,1.51,1.577,1.584,1.59,1.574][style_index()]
	elif spear:
		var point=sin(yaw)*1.66+.53*cos(yaw)
		if demo_time>=0:point=sin(yaw)*2.42
		var left=minf(-.71,point-.12)
		var right=maxf(.71,point+.12)
		shift=(left+right)*.5
		cam.size=maxf(2.37,(right-left)*1.26)
	if not closeup and not spear and demo_time>=0:
		cam.size=lerpf(cam.size,3.62 if armed else 2.6,zoom)
		center+=.165*zoom
		shift=sin(yaw)*(.58 if armed else .22)*zoom
	cam.position=Vector3(shift,center+(.135 if closeup else .4),6.)
	cam.look_at(Vector3(shift,center,0))
	var org=cam.unproject_position(Vector3.ZERO)
	var dest=cam.unproject_position(Vector3(sin(yaw),0,cos(yaw)))
	var a="idle"
	var t=fmod(tm/2.5,1.)
	var form=""
	if demo_time>=0:
		if spear:form="pierce" if spear_demo=="thrust" else "sweep"
		elif armed:form=preview_moves()[maxi(0,demo_index-1)]
		else:form="boxing"
		if progress>=.22 and progress<.77:
			a=spear_demo if spear else ("thrust" if armed else "punch")
			t=clampf((progress-.265)/.43,0.,1.)
	mannequin.set_meta("duel",demo_time>=0)
	mannequin.set_meta("stroke",form)
	mannequin.set_meta("stroke_time",progress)
	mirror.pose(mannequin,org,dest,a,t,0.,1.,tm,wear_index())
func select_actor(i):
	dress_ally=i==1
	redress()
func change_outfit(i):
	s.look=i
	redress()
func change_gear(i):
	demo_index=0
	borrow(i)
	demo_time=-1.
func preview_moves():
	return {3:["chop","cut","draw"],4:["jab","swing","smash"]}.get(wear_index(),["jian","slice","rise"])
func test_pose():
	if demo_time>=0:return
	closeup=false
	yaw=-1.01
	demo_index=demo_index%3+1
	demo_time=0.
func try_spear(clip):
	spear_demo=clip
	closeup=false
	yaw=-.88 if clip=="thrust" else -1.26
	demo_time=0.
func inspect_face():
	closeup=not closeup
	demo_time=-1.
	yaw=(.24 if closeup else -.78) if style_index()==9 else -.18
func return_to_skills():
	go("skills" if spear_source=="" else spear_source)
func start_spear():
	new_life()
	change_skin(9)
func equip_spear():
	if spear_source!="world":return
	var old=s.look
	s.look=9
	if save():
		go("world")
		message("已换上赤巾客 · 红缨长枪")
	else:
		s.look=old
		profile.saves[era]=s.duplicate(true)
func wardrobe_draw():
	bg("scenes",2,.53)
	scroll("赤 巾 客" if spear_source!="" else "衣 冠 录",Rect2(86,53,1108,852))
	box(Rect2(143,174,487,592),INK)
	pic("scenes",Rect2(149,180,475,580),2)
	box(Rect2(149,180,475,580),Color(.025,.084,.081,.72))
	border(Rect2(153,184,467,572),GOLD)
	if not closeup:
		draw_set_transform(Vector2(386,714),0,Vector2(1,.19))
		for j in 10:draw_circle(Vector2.ZERO,127-j*8,Color(.024,.017,.012,.085))
		draw_set_transform(Vector2.ZERO)
	if spear_source!="":
		face(0,834,183,104,9)
		label("赤巾客",664,333,40,RED,444,brush)
		label("主角外观　·　持枪士兵",664,383,22,TEAL,444)
	else:
		button("主角",675,183,200,56,select_actor.bind(0),0 if dress_ally else 1)
		button("同行",898,183,200,56,select_actor.bind(1),1 if dress_ally else 0)
		label("人物外观",668,296,29,INK,436)
		if not dress_ally:
			for n in 4:
				var title_=["少侠","女侠","青年","贼寇"][n]
				var look=[0,1,2,3][n]
				button(title_,660+n*92,332,86,56,change_outfit.bind(look),1 if look==style_index() else 2,true,21)
		else:
			label(T.ERAS[era].friend+"　·　蓝衣青年",674,361,26,TEAL,425)
	if style_index()==9:
		label("随身装备",668,447,29,INK,436)
		label("红 缨 长 枪",663,522,36,RED,446,brush)
		label("普攻直刺，太祖长拳改用横扫。",658,587,22,MUTED,452)
		label("保留原武学威力与背包装备。",658,625,22,MUTED,452)
		button("试招 · 直刺",684,680,192,62,try_spear.bind("thrust"),0,true,23)
		button("试招 · 横扫",894,680,192,62,try_spear.bind("sweep"),0,true,23)
	else:
		label("随身装备",668,447,29,INK,436)
		for j in 5:
			button(BLADES[j],649+j*99,482,95,57,change_gear.bind(j),1 if j==wear_index() else 2,owned(j),19)
		label("未购置的兵器不能装备。",658,587,22,MUTED,452)
		label("同一件兵器只能一人佩带。",658,625,22,MUTED,452)
		var next_move=preload("res://combat_moves.gd").TITLES[preview_moves()[(demo_index-1 if demo_time>=0 else demo_index)%3]] if wear_index() else "空手"
		button(("演示  ·  " if demo_time>=0 else "试招  ·  ")+next_move,712,680,336,62,test_pose,0,demo_time<0,23)
	button("左转",146,790,140,54,func():yaw-=PI/4,2)
	button("右转",310,790,140,54,func():yaw+=PI/4,2)
	button("全身" if closeup else "面容",474,790,151,54,inspect_face,0)
	if spear_source=="title":
		button("回到卷首",684,788,192,58,return_to_skills,2,true,23)
		button("以此身开局",894,788,192,58,start_spear,1,true,23)
		label("已有存档？进镇后点「赤巾客·换装」",649,870,20,MUTED,474)
	elif spear_source=="world":
		button("返回镇上",684,788,192,58,return_to_skills,2,true,23)
		button("换上并保存",894,788,192,58,equip_spear,1,true,23)
		label("只更换主角外观，保留当前进度",655,870,20,MUTED,460)
	else:
		button("返回配招",714,788,332,58,return_to_skills,1)
		label("回到武学卷后点「确定配招」保存",663,870,19,MUTED,437)

const BLADES = ["空手","青霜剑","照霞剑","雁翎刀","齐眉棍"]
# 北宋行旅。物品归属与装备分开，累计功绩不因兑换而倒扣。
const PRICES=[0,55,105,42,26]
const RANKS=["未入门","记名弟子","外门弟子","内门弟子","亲传弟子"]
const ART_RANK=[1,2,2,1,2,3,3,3,2,2,1,2,2,4]
const ART_COST=[0,5,5,0,6,12,12,12,7,7,3,7,8,30]
var exchange_page=0
var outing=""
var route_kind=""
var enemies_out=[]
var road_line=""
var road_return="woods"
func blade():
	var id=int(s.get("equipped",0))
	return id if id>0 and id<BLADES.size() and BLADES[id] in s.get("bag",[]) else 0
func owned(id):
	return id==0 or (id in range(1,BLADES.size()) and BLADES[id] in s.get("bag",[]))
func borrow(i):
	if before=="battle" and screen!="forge":return
	if not owned(i):message("先到铁匠铺买下这件兵器。");return
	if dress_ally and screen=="wardrobe":
		if i>0 and i==blade():message("这件兵器正在你手上。");return
		s.ally_blade=i
	else:
		if i>0 and i==s.ally_blade:message("这件兵器正由同伴使用。");return
		s.equipped=i
func buy_weapon(i):
	if screen!="forge" or i<1 or i>=PRICES.size() or owned(i):return
	if s.coin<smith_price(i):message("钱不足。可去溪畔采药，或替乡亲办事。");return
	s.coin-=smith_price(i)
	s.bag.append(BLADES[i])
	log_entry("买下"+BLADES[i]+"，花了 %d 文。"%smith_price(i))
	save()
	message("兵器已入袋。点「装备」佩带。")
func equip_here(i):
	if screen!="forge":return
	borrow(i)
	save()
func forge_view():
	bg("village",-1,.43)
	scroll("铁 匠 铺",Rect2(85,54,1110,852))
	label("钱囊 %d 文　　手持 %s"%[s.coin,BLADES[blade()]],165,204,28,TEAL,721,font,HORIZONTAL_ALIGNMENT_LEFT)
	button("卸下兵器",876,176,220,53,equip_here.bind(0),2,blade()>0,22)
	var lines=["","直刺、平削、斜挑。流光剑可迟滞对手。","轻快锋利，流光剑额外伤害两成。","双手劈斩、横砍、反手撩刀。普攻更重。","横扫、点棍、跳劈。适合压制敌人。"]
	for i in range(1,5):
		var y=260+(i-1)*122
		box(Rect2(162,y,955,107),Color("e5d5b1"))
		border(Rect2(162,y,955,107),EDGE)
		label(BLADES[i],182,y+34,30,RED,188,brush,HORIZONTAL_ALIGNMENT_LEFT)
		label(lines[i],185,y+78,21,INK,641,font,HORIZONTAL_ALIGNMENT_LEFT)
		label("已入袋" if owned(i) else "%d 文"%smith_price(i),659,y+36,23,TEAL,158)
		if not owned(i):button("买下",848,y+23,237,61,buy_weapon.bind(i),1,true,23)
		else:button("已装备" if blade()==i else "同行持有" if s.ally_blade==i else "装备",848,y+23,237,61,equip_here.bind(i),0,blade()!=i and s.ally_blade!=i,24)
	label(county.weapon_line(s,blade())+" · 街坊可精修" if blade() else "战斗按 0 出普通招式，剑法须先学会并装备剑。",162,805,21,MUTED,645,font,HORIZONTAL_ALIGNMENT_LEFT)
	button("回镇",855,776,240,59,go.bind("world"),2)
func level():
	return RANKS.find(discipline.rank(s))
func credit(n):
	if n>0:sound_mark("reward")
	s.contrib=int(s.get("contrib",0))+n
var rules=preload("res://rules.gd").new()
var county=preload("res://county.gd").new()
var ways=preload("res://wayfarer.gd").new()
var lantern=preload("res://lamp.gd").new()
var bowl_story=preload("res://bowl.gd").new()
var delivery=preload("res://rice_run.gd").new()
var gorge=preload("res://ravine.gd").new()
func career_init():
	ways.init(s)
	lantern.init(s)
	gorge.init(s)
	delivery.init(s)
	bowl_story.init(s)
	for key in ["contrib","spent","errands","storm","stride","breath","patrols","wild_wins","guard_duels","equipped"]:
		s[key]=int(s.get(key,0))
	s["assignment"]=str(s.get("assignment",""))
	for k in ["virtue","evil","fame","heat","granted","patrol","field_exp"]:
		s[k]=int(s.get(k,0))
	rules.init(s)
	s["craft"]=s.get("craft",[0,0,0,0]).map(func(v):return int(v))
	if s.assignment=="patrol" or (s.assignment=="done" and s.get("patrol_job",false)):
		s.patrol=2 if s.assignment=="done" else 1
		s.assignment=""
	s.erase("patrol_job")
	if not s.has("school_rules"):
		# Earlier saves used rental blades and learnt skills automatically.
		for w in BLADES.slice(1):s.bag.erase(w)
		s.equipped=0
		s.ally_blade=0
		s.school_rules=1
		if not s.master.is_empty():
			s.known=s.known.filter(func(k):return k in range(0,13) and ART_RANK[k]<=level())
			for k in [0,3]:learn(k)
	if s.master.is_empty():s.known.clear()
	for i in s.slots.size():
		if not s.slots[i] in s.known:s.slots[i]=-1
	if not owned(s.ally_blade):s.ally_blade=0
	s.equipped=blade()
	if s.look==9:s.look=s.skin
func new_teaching(id):
	if s.master.is_empty() or id in s.known:return false
	var delta=int(ART_RANK[id])-level()
	if delta>1 or (id==13 and (delta>0 or s.storm<5 or s.breath<1)):return false
	return int(s.contrib)>=tuition(id)
func tuition(id):
	return ART_COST[id]*(2 if ART_RANK[id]>level() else 1)
func train_art(id):
	if screen!="exchange" or not new_teaching(id):return
	var cost_now=tuition(id)
	s.spent+=cost_now;s.contrib-=cost_now
	sound_mark("reward")
	learn(id)
	log_entry("师父传授"+T.SKILLS[id].name+"，用了 %d 点贡献。"%cost_now)
	travel()
	message("学会"+T.SKILLS[id].name+("，已配招。" if id in s.slots else "，到武学卷换上此招。"))
func develop(k):
	if screen!="exchange" or s.master.is_empty() or s.contrib<6 or s[k]>=8:return
	s.spent+=6;s.contrib-=6;s[k]+=1
	sound_mark("reward")
	log_entry(("吐纳调息" if k=="breath" else "踏桩练步")+"精进一层。")
	travel()
func exchange_flip():
	exchange_page=1-exchange_page
func exchange():
	bg("scenes",2,.43)
	scroll("传 功 阁",Rect2(55,46,1170,861))
	label("%s　·　可用贡献 %d　·　累计功绩 %d"%[discipline.rank(s),s.contrib,s.contrib+s.spent],133,174,26,TEAL,785,font,HORIZONTAL_ALIGNMENT_LEFT)
	button("返 回",967,144,184,52,go.bind("school"),2,true,22)
	label("高一阶可花双倍贡献请教。金龙气劲需平乱、亲传身份及一层吐纳。",134,224,21,RED,1006,font,HORIZONTAL_ALIGNMENT_LEFT)
	for i in 7:
		var id=exchange_page*7+i
		var y=254+i*64
		var learned=id in s.known
		if i%2==0:box(Rect2(128,y,1022,60),Color("e4d4b3"))
		label(T.SKILLS[id].name,149,y+29,25,INK,166,brush,HORIZONTAL_ALIGNMENT_LEFT)
		label(T.SKILLS[id].kind,316,y+29,20,MUTED,110)
		label(RANKS[ART_RANK[id]],465,y+29,22,TEAL,162)
		var mark="已传授" if learned else "先修吐纳" if id==13 and s.breath<1 else "限亲传" if id==13 and level()<4 else "身份不足" if ART_RANK[id]>level()+1 else "%d 贡献"%tuition(id)
		label(mark,644,y+29,21,RED,193)
		button("请师父传授",866,y+6,255,48,train_art.bind(id),0,new_teaching(id),21)
	button("吐纳 %d / 8　·　6 贡献"%s.breath,129,724,327,55,develop.bind("breath"),0,s.contrib>=6 and s.breath<8,21)
	button("轻功 %d / 8　·　6 贡献"%s.stride,472,724,327,55,develop.bind("stride"),0,s.contrib>=6 and s.stride<8,21)
	button("翻页　%d / 2"%(exchange_page+1),822,724,301,55,exchange_flip,2,true,23)
	label("每层吐纳增加 12 内力并改善回气。每层轻功增加 3 点速度，行动条更快蓄满。",120,823,21,MUTED,1040)
const ORDERS=[
	["断桥护送","顾长风抱着个空药匣回来，袖口全是血。山匪只拿了印着听雨楼的那几箱药，寻常商旅却放过去了。师父让你去青竹林接回落单的药童。","青竹林","伏路刀客",16],
	["旧印新泥","药童交出半枚通行印。老冯认得那道缺口，替楼里管印的卢师叔昨夜在茶肆洗过手，指缝里全是朱砂。去松风岭，截下运假印的两人。","松风岭","押印人",22],
	["雨夜叩门","夜半三更，戒钟连响。卢师叔开了侧门，带人夺走名册。二师兄被指通匪，长老命你在石峡口拿下他。可他腰间挂的，分明是药童丢的求救哨。","石峡口","二师兄",25],
	["楼中逆火","名册里夹着一张卖身契。卢师叔拿门下孤儿抵了私债，现在正要烧掉凭据。顾长风堵住后门，你从听雨楼正堂拦下叛众。","听雨楼","卢掌印",42],
	["归雁还巢","一封迟到的家书证明，二师兄一直在暗查假印。师父把残册推到你面前。你可以当众宣读，也可以封存牵连家眷的几页。","听雨楼","",18]
]
const TRAILS=["青竹林","松风岭","石峡口"]
const JOB_LABEL=["护住挑夫","追捕劫镖客","驱赶伤人猛兽"]
func duty():
	return s.storm if s.assignment=="order" else -1
func board():
	bg("scenes",2,.32)
	scroll("听 雨 堂",Rect2(68,53,1144,848))
	var total=s.contrib+s.spent
	label("%s　·　功绩 %d　·　余贡献 %d　·　师命与巡山 %d 次"%[discipline.rank(s),total,s.contrib,s.errands],146,184,24,TEAL,850,font,HORIZONTAL_ALIGNMENT_LEFT)
	button("回师门",969,153,167,53,go.bind("school"),2,true,22)
	var i=mini(4,s.storm)
	var row=ORDERS[i]
	label("内乱已平" if s.storm==5 else row[0],147,271,37,RED,935,brush,HORIZONTAL_ALIGNMENT_LEFT)
	var desc=row[1]
	if s.storm==5:desc=("堂上当众念过残册，替二师兄洗清了嫌疑。" if s.get("verdict_scroll",0)==1 else "你封存了牵连家人的几页，留下卢掌印的罪证。")+" 山路仍有人劫道，师门继续收各地的求援帖。"
	elif i==3 and s.get("spared",false):desc+=" 二师兄替你挡下了一名护卫。"
	elif i==2 and s.get("intercepted",false):desc="二师兄咳出一口血，把从卢掌印手里夺回的名册塞给你。他说，你若早肯听他解释，今晚本可少流些血。"
	para(desc,149,342,951,25,INK,4)
	var label1="领命　·　"+row[2]+"　+"+str(row[4])+" 贡献"
	if duty()>=0:label1="前往"+row[2] if i<3 else "守住正堂"
	if s.assignment=="done":label1="向师父复命，领取谢礼"
	
	if s.storm==4 and s.assignment=="":
		button("当众宣读残册",150,503,467,63,seal_scroll.bind(1),1)
		button("封存家眷姓名",643,503,467,63,seal_scroll.bind(2),0)
	elif s.storm<4 or s.assignment!="":button(label1,150,503,960,63,order_action,1,true,24)
	var j=s.patrols%3
	var notice=["巡山帖 · "+JOB_LABEL[j]+"　+"+str(10+j*3)+" 贡献","前往"+TRAILS[j]+" · "+JOB_LABEL[j],"巡山复命 · 领取谢礼"][s.patrol]
	button(notice,150,594,551,62,accept_patrol,1 if s.patrol==2 else 0,true,22)
	button("传功与兑换",724,594,386,62,go.bind("exchange"),2,true,23)
	label("功绩 12 加考校或办差入外门，38 加办差入内门，85 加平乱为亲传。",151,712,22,TEAL,965,font,HORIZONTAL_ALIGNMENT_LEFT)
	county.order_hint(self)
# Separate recurring patrols from the sect investigation. Old saves used one slot.
var current_trail=-1
func road_rank():
	return mini(24,floori(sqrt(float(s.get("field_exp",0))/6.0)))
func school_weapon():
	return [0,1,1,2,3][blade()]
func repute(virtue,evil,fame,heat):
	if evil>=4:rules.offend(self)
	s.virtue+=virtue
	s.evil+=evil
	s.fame+=fame
	s.heat=clampi(s.heat+heat,0,12)
	var new_merit=int(s.virtue/5.)
	if new_merit>s.granted:
		profile.bank+=new_merit-s.granted
		s.granted=new_merit
func aid():
	if screen!="fame" or s.coin<25 or s.get("aid_day",-1)==day(s.tick):return
	s.coin-=25;s.aid_day=day(s.tick)
	repute(1,0,1,-2)
	log_entry("给渡口粥棚添米，善德 +1，官府追查减轻。")
	travel();message("粮行送来两袋米。掌柜在粥棚前替你记了名。")
func fame_page():
	bg("village",-1,.42)
	scroll("江 湖 足 迹",Rect2(67,50,1146,855))
	button("回镇",951,138,184,55,go.bind("world"),2,true,22)
	var r=road_rank()
	var at=(r+1)*(r+1)*6
	label(s.hero+"　·　"+discipline.rank(s),141,174,32,TEAL,727,brush,HORIZONTAL_ALIGNMENT_LEFT)
	label("实战 %d 　历练 %d 阶　气血 +%d　攻势 +%d　身法速度 +%d"%[s.field_exp,r,r*4,r,int(r/3.)],136,238,23,INK,1008,font,HORIZONTAL_ALIGNMENT_LEFT)
	seg(Vector2(139,273),Vector2(1135,273),EDGE)
	for i in 4:
		var x=137+i*254
		var n=s.craft[i]
		label(["拳脚","剑法","刀法","棍法"][i]+"　%d"%n,x,318,26,TEAL,215,brush)
		label("招式威力 +%d%%"%mini(24,int(n/4.)*2),x,367,20,MUTED,218)
	label(("再得 %d 实战可进阶。"%(at-s.field_exp) if r<24 else "实战已臻化境。")+"胜局每出四招，对应兵器或拳脚的威力增加 2%。",140,422,21,INK,1000,font,HORIZONTAL_ALIGNMENT_LEFT)
	seg(Vector2(139,461),Vector2(1135,461),EDGE)
	label("善德 %d　　 恶行 %d　　 名望 %d　　 通缉 %d　　 功德 %d"%[s.virtue,s.evil,s.fame,s.heat,profile.bank],146,516,26,RED,987)
	var line="官道上贴出了你的画像。闯关时，巡检会派精兵把守。" if s.heat>=3 else ("你替商旅出过头，铁匠铺愿少收一成钱。" if s.virtue>=3 and s.heat==0 else "善德满三且未被通缉，铁匠铺减价一成。通缉满三，车船受查。")
	para(line+" 每积五点善德，功德添一。救济乡里可减通缉，旧恶仍会留名。",143,581,987,23,INK,3)
	label("钱囊 %d 文　·　%s　·　巡山 %d 次"%[s.coin,clock_label(),s.patrols],143,701,22,MUTED,990,font,HORIZONTAL_ALIGNMENT_LEFT)
	button("粥棚添米 · 25 文" if s.get("aid_day",-1)!=day(s.tick) else "今日已施粥",139,752,304,66,aid,0,s.coin>=25 and s.get("aid_day",-1)!=day(s.tick),22)
	button("渡外山林",463,752,304,66,go.bind("woods"),0,true,22)
	button("听雨楼",787,752,328,66,at_place.bind("hall"),1,true,22)
func help_trader(pick):
	if screen!="road" or not s.get("rescued",false):return
	s.rescued=false
	if pick!=0:sound_mark("reward")
	match pick:
		0:
			repute(3,0,2,0)
			road_line="你掀开车板，扶出车底的老人。他追出几步，把你的名字问了去。善德 +3，名望 +2。"
		1:
			s.coin+=18;repute(1,0,1,0)
			road_line="你收下十八文酬金，帮老人把散落的包袱一一捆好。善德 +1，名望 +1。"
		2:
			s.coin+=48;repute(0,4,2,3)
			road_line="你将货款揣进怀里。树后钻出个脚夫，沿着官道直奔巡检司。钱文 +48，恶行 +4，通缉 +3。"
	log_entry(road_line);save()
func smith_price(i):
	return maxi(1,roundi(PRICES[i]*.9)) if s.virtue>=3 and s.heat==0 else PRICES[i]
func accept_patrol():
	if screen!="orders" or s.master.is_empty():return
	if s.patrol==1:go("woods");return
	if s.patrol==2:
		var reward=10+(s.patrols%3)*3
		s.patrols+=1;s.patrol=0;s.errands+=1
		credit(reward);s.coin+=16;repute(1,0,1,0)
		log_entry("巡山复命，贡献 +%d，钱文 +16，善德 +1。"%reward)
		message("巡山复命，贡献 +%d，钱文 +16。"%reward)
		save();return
	s.patrol=1
	log_entry("领巡山帖，到"+TRAILS[s.patrols%3]+JOB_LABEL[s.patrols%3]+"。")
	save()
func seal_scroll(which):
	if screen!="orders" or s.storm!=4 or s.assignment!="" or s.master.is_empty():return
	s.verdict_scroll=which;s.storm=5
	credit(18)
	log_entry("内乱已平，师父将残册交你处置。")
	if s.proof_use:
		repute(1,0,2,-1)
		log_entry("顾长风凭接药时留下的证物替药童洗冤，善德 +1，名望 +2。")
	save()
	var public_read=which==1
	converse([[s.skin,s.hero,"二师兄的名字，我要当着满堂弟子的面念。还有这些孩子，一个也没逃，是被人卖了。" if public_read else "这几页写着孩子们的新住处。罪证留下，住处请师父封存。"],[5,"陈墨池","长风，去把戒堂那面罚牌摘了。换一面新牌，写上尚未归家的孩子。寻回一个，咱们便划去一个。" if public_read else "我替你掌一把钥匙，另一把交给药童。日后孩子要认亲，得先问过他自己。"],[5,"顾长风","堂外又有人递了求援帖。我去牵马，你看看哪处最急。"]],"orders",2)
func order_brief():
	var report=[
		["药车翻在断桥边。我找遍了河滩，只捡着小满这只鞋。","小满怕水，不会往河里跳。他若藏进青竹林，你就敲两下药匣，他认得这声音。","药匣给我。你先把袖子卷起来，让师父看看伤。"],
		["小满说，那些人把半枚印往车上一按，押车的就让了路。","听雨楼的印，缺口朝里。若是朝外，那是有人照着印泥翻刻了一枚。","松风岭只有一条车道，我去看看那枚印的缺口。"],
		["戒堂说二师兄私开侧门。可我守着后院，分明听见了小满的哨声。","长老要你去石峡口擒他回来。若他动手，留他一命，我有话要当面问他。","那声哨子是怎么吹的？等我见到他，先听一听。"],
		["正堂冒烟了！卢师叔把门从里头闩上了，里头还有人！","长风去堵后门。把人带出来，契纸烧了，还能找活人作证。","水缸在廊下。我浸湿外袍，从正门进去。"]
	][s.storm]
	converse([[5,"顾长风",report[0]],[5,"陈墨池",report[1]],[s.skin,s.hero,report[2]]],"orders",2)
func order_action():
	if screen!="orders" or s.master.is_empty():return
	if s.assignment=="done":
		var reward=ORDERS[s.storm][4]
		if s.storm==2 and s.get("spared",false):repute(2,0,2,0)
		s.storm+=1
		credit(reward)
		s.assignment=""
		s.errands+=1
		s.coin+=16
		log_entry("复命，贡献 +%d，钱文 +16。"%reward)
		save()
		message("师父验过差事，贡献 +%d，钱文 +16。"%reward)
	elif s.storm>=4:return
	elif s.assignment=="":
		s.assignment="order"
		log_entry("领命 · "+ORDERS[s.storm][0]+"，去"+ORDERS[s.storm][2]+"。")
		order_brief()
	elif s.storm==3:begin_order(3)
	else:go("woods")
func woods():
	bg("scenes",0,.38)
	frame(Rect2(41,28,1197,86),false)
	label("渡 外 山 路",77,71,35,GOLD,286,brush)
	label(clock_label()+"　·　钱囊 %d 文"%s.coin,402,71,24,LIGHT,482)
	button("回镇",1015,45,190,52,go.bind("world"),2,true,22)
	if s.gorge<4:
		button(gorge.path_name(s),848,137,362,62,gorge.mountain.bind(self),1,true,23)
		label("山中异闻　·　石峡口封了路，夜里却有车声。",72,169,23,LIGHT,720,font,HORIZONTAL_ALIGNMENT_LEFT)
	for i in 3:
		var x=63+i*392
		frame(Rect2(x,224,364,578))
		label(TRAILS[i],x+20,283,35,TEAL,324,brush)
		seg(Vector2(x+36,330),Vector2(x+328,330),EDGE)
		para(["竹林深处藏着劫道的刀客。有时只有一人，有时两人埋伏。","松针里留着车辙和脚印。拦路劫镖的山匪常结伴而行。","峡口立着断裂的木栅，树上留着爪痕。有时是独行的山君，有时群狼结伴出没。"][i],x+37,371,290,22,INK,5)
		button("入山探路",x+24,540,316,57,explore.bind(i,"wild"),0,true,23)
		if duty()==i:button("师命 · "+ORDERS[i][0],x+24,614,316,57,explore.bind(i,"order"),1,true,21)
		if s.patrol==1 and s.patrols%3==i:button("巡山 · "+JOB_LABEL[i],x+24,688,316,57,explore.bind(i,"patrol"),1,true,21)
	label("自由探路、巡山与师门差事各走各的。探路耗一时辰，急事留意时限。",109,853,22,LIGHT,1056)
func explore(i,what="wild"):
	if screen!="woods":return
	current_trail=i
	if what=="order":
		if duty()==i:begin_order(i)
		return
	var job=what=="patrol" and s.patrol==1 and s.patrols%3==i
	if what=="patrol" and not job:return
	route_kind="patrol" if job else "wild"
	road_return="woods"
	travel()
	var wolf=["猛虎"] if randi()%2==0 else ["山狼","山狼"]
	var names=[["劫路刀客","山贼"],["绑匪头目","执棍匪徒","短刀客"],wolf][i]
	enemies_out=names.slice(0,mini(names.size(),randi_range(1+i,2+i)))
	road_line=["挑夫的扁担折在路边。一人把刀横在路中，伸手要买路钱。","一辆镖车斜在山道上，车底传来求救声。几个蒙面人从松树后绕了出来。","枯叶丛中传来低吼，药篓滚落石阶。采药人缩在一棵老松上，迟迟不敢下来。"][i]
	if not job and randf()<.18:
		enemies_out=[]
		var found=randi_range(5,13)
		s.coin+=found
		road_line="风过林梢，山径上没见人影。你采得一小束药草，路边的药商用 %d 文收了去。"%found
		log_entry(road_line);save()
	go("road")
func begin_order(i):
	if i==2:s.spared=false
	route_kind="order"
	road_return="orders" if i==3 else "woods"
	enemies_out=[["伏路刀客"],["押印人","持棍喽啰"],["二师兄"],["卢掌印","叛门刀客"]][i].duplicate()
	if i==3 and (s.get("spared",false) or s.proof_use):enemies_out.pop_back()
	if i==1 and s.proof_use:enemies_out.pop_back()
	road_line=["一个蒙面人丢下药箱，伸手去拽孩子。你拔足追到断桥边。","两人正把假印塞进酒坛。坛底落下一封用听雨楼火漆封好的信。","二师兄拔剑拦路，却把求救哨递了过来。『师弟，拿我回去容易。先听听这哨声，桥下还有三个孩子。』","卢掌印打翻油灯，一脚踏上名册。『我替楼里养了他们十年，换几两银子怎么了？』"][i]
	if i in [1,3] and s.proof_use:road_line+=" "+county.proof_line(s)
	go("road")
func spare_peer():
	if screen!="road" or duty()!=2 or route_kind!="order":return
	s.spared=true
	enemies_out=["追来的叛徒"]
	road_line="你接过哨子，朝桥下吹了两声。三个孩子应声而出，叛徒一路追来。二师兄带孩子先走，你留下断后。"
	go("road")
func roadside():
	if s.get("rescued",false):
		bg("scenes",0,.21)
		scroll("松 岭 旧 商",Rect2(92,337,1096,487))
		para("蒙面人散去，车板下有人拍木头。你扶出一位老人。他把一只钱袋递过来，嗓子还在发颤。",172,524,944,26,INK,3)
		for k in 3:button(["分文不取","收下谢礼","夺走货款"][k],165+k*323,676,300,62,help_trader.bind(k),1 if k==0 else 0,true,23)
		return
	bg("scenes",2 if road_return=="orders" else 0,.26)
	frame(Rect2(85,362,1110,499))
	label("山路见闻" if enemies_out.is_empty() else "眼前　·　"+"、".join(enemies_out),142,437,32,RED,982,brush,HORIZONTAL_ALIGNMENT_LEFT)
	para(road_line,143,517,984,26,INK,4)
	if not enemies_out.is_empty() and route_kind!="peer":label(ways.preview(s,power()),138,680,21,TEAL,973)
	if not enemies_out.is_empty():button("交 手",142,731,263,63,road_combat,1)
	if duty()==2 and route_kind=="order" and enemies_out==["二师兄"]:button("出示证物，联手救人" if s.proof_use else "信他，先救人",426,731,388,63,spare_peer,0)
	elif not enemies_out.is_empty():button("调整武学",426,731,388,63,book.bind("road"),0)
	button("回去" if enemies_out.is_empty() else "暂退",839,731,286,63,leave_road,2)
func leave_road():
	if s.get("rescued",false):return
	if route_kind=="county_raid":county.back(self);return
	if route_kind=="order" and duty()==2:s.spared=false
	go(road_return)
func road_combat():
	if screen!="road" or enemies_out.is_empty() or s.get("rescued",false):return
	outing=route_kind
	sparring=false
	combat()
func road_result(win,items):
	var event_id=outing
	outing=""
	if not win and event_id!="peer":s.wound=1
	if event_id=="county_raid":
		county.result(self,win,items)
		return
	if event_id=="lamp_raid":
		lantern.result(self,win,items)
		return
	if event_id=="rice_gate":
		delivery.result(self,win,items)
		return
	if event_id in ["gorge_cat","gorge_cart"]:
		gorge.result(self,event_id,win,items)
		return
	if win:
		if enemies_out.has("猛虎"):s.g_seen=1
		s.items=items.duplicate()
		var is_duel=event_id=="peer"
		if is_duel:
			if s.get("peer_day",-1)!=day(s.tick):
				s.peer_day=day(s.tick);credit(4)
				discipline.gain(s,8,1)
				road_line="顾长风收剑拱手。『好身手，今日这几招够我想一夜了。』贡献 +4，修为点 +1。"
			else:road_line="师兄收了剑，邀你明日再来。今日切磋已经记过功。"
		else:
			if event_id=="wild" and current_trail==1:s.rescued=true
			var money=7+5*enemies_out.size()
			s.coin+=money;s.wild_wins+=1
			discipline.gain(s,6*enemies_out.size(),1)
			road_line="险情已解。得钱 %d 文，实战经验 +%d，修为点 +1。"%[money,6*enemies_out.size()]
			if event_id in ["order","patrol"]:
				if event_id=="order" and s.storm==2:s.intercepted=not s.get("spared",false)
				if event_id=="order":s.assignment="done"
				else:s.patrol=2
				road_line+=" 回听雨楼当面复命。"
				road_return="orders"
	else:
		road_line="师兄收住剑势，招呼你再练一场。" if event_id=="peer" else "受了轻伤，先退到安全处。可在行脚治伤，差事仍可再试。"
		if event_id=="order" and s.storm==2:s.spared=false
	log_entry(road_line)
	enemies_out=[]
	travel()
	go("road")
func peer_duel():
	if screen!="meet" or local_person!="guchangfeng" or site!="hall" or s.master.is_empty():return
	enemies_out=["顾长风"]
	route_kind="peer"
	road_return="school"
	road_line="顾长风用剑鞘在石坪上划了个圈。『你我同门，点到即止。别叫师父听见咱俩又把石灯打碎了。』"
	go("road")
func settle_grain(which):
	if s.stage!=2:return
	s.grain=which+1
	s.stage=3
	s.result=T.ERAS[1].a if which==0 else T.ERAS[1].b
	s.epilogue=T.ERAS[1].end1 if which==0 else T.ERAS[1].end2
	log_entry(s.result+"。粮案告结，仍可游历。")
	s.coin+=45
	save()
	var bell=int(s.get("harbor",{}).get("bell",0))
	var clue="昨夜那船过渡，仓门的纸都响了，船头的铃却没响。" if which==0 else "签契时，船户都说昨夜过渡的那条船，没挂响铃。"
	var reply="我去泗州，问问魏捕头。"
	if bell==1:reply="魏捕头也在查。我去淮水找孙九娘。"
	if bell==2:reply="那只断舌的铜铃就在我身上，该去泗州交证了。"
	if bell==3:
		clue="断掉的铃舌，魏捕头已经收进证物袋了。"
		reply="还差船户的状纸。我去大内门外走一趟。"
		if s.harbor.get("petition",0):
			clue="杜简捎话来了。船户的名字，一个也没漏。"
			reply="好。那张干渡票，留给后来人看。"
	converse([[2,"周小舟",s.epilogue],[2,"周小舟",clue],[s.skin,s.hero,reply]],"world",1)
func martial_init():
	discipline.ensure(s)
	s["era"]=era
	if not s.has("mastery"):
		s["mastery"] = []
	while s.mastery.size() < T.SKILLS.size():
		s.mastery.append(0)
	for i in s.mastery.size():
		s.mastery[i] = int(s.mastery[i])
	for k in ["verdict","bond","legacy"]:
		s[k] = int(s.get(k,0))
	s["lesson_day"]=int(s.get("lesson_day",-1))
	s.look=int(s.get("look",s.skin))
	if not s.look in [0,1,2,3,9]:s.look=int(s.skin)
	s.ally_blade=clampi(int(s.get("ally_blade",0)),0,4)
	if not s.has("bag"):s.bag=[]
	career_init()

var test=false
var profile={"bank":9,"lives":0,"saves":[{},{},{}],"records":[{},{},{}],"sound":true}
var s={}
var era=1
var origin=0
var root=0
var skin=0
var pname="顾行舟"
var qi=0
var answers=[-1,-1,-1]
var active=-1
var next=""
var talkdata=[]
var fight=null
var boss=false
var here=""
var harvested=0
var attempts=0
var locked=0.0
var best=0
var flash=""
var material_scene=0
var quit_to="title"
var before="world"
var quiet=false
var discipline = preload("res://discipline.gd").new()
var sparring := false
func mac_build():
	return OS.has_feature("macos") or OS.has_feature("jianghu_mac")

func load_font(n):
	if mac_build():
		var bundled="res://fonts/LXGWWenKai-Regular.ttf"
		if ResourceLoader.exists(bundled):
			return load(bundled)
		var system=SystemFont.new()
		system.font_names=["Kaiti SC","Songti SC","PingFang SC","Heiti SC"]
		return system
	var f=FontFile.new()
	var fp=OS.get_environment("WINDIR").path_join("Fonts").path_join(n)
	if FileAccess.file_exists(fp) and f.load_dynamic_font(fp)==OK:
		return f
	var alt=SystemFont.new()
	alt.font_names=["KaiTi","Microsoft YaHei","SimSun"]
	return alt
func _ready():
	Engine.max_fps=60
	test=OS.get_cmdline_user_args().has("--verify")
	brush=load_font("STXINGKA.TTF")
	font=load_font("simkai.ttf")
	ui=load_font("msyh.ttc")
	for n in ["faces","region","cover","scenes","map","village","gate","map2","map3","map4","gate_close","map_song","spot_danei","spot_bianjing","spot_hongqiao","spot_sizhou","spot_huaishui","spot_shuizhai","spot_taihu","spot_linghu","spot_guta"]:
		images[n]=load("res://art/"+n+".png")
	var noise=FastNoiseLite.new()
	noise.frequency=0.31
	noise.fractal_octaves=3
	noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	var im=noise.get_seamless_image(320,320)
	grain=ImageTexture.create_from_image(im)
	var base=OS.get_executable_path().get_base_dir()
	if mac_build() or OS.has_feature("mobile"):base=ProjectSettings.globalize_path("user://")
	if OS.has_feature("editor"):base=ProjectSettings.globalize_path("res://../WIn版本").simplify_path()
	if test:base=OS.get_environment("GDROOT").path_join("制作与测试")
	base=base.path_join("存档")
	DirAccess.make_dir_recursive_absolute(base)
	path=base.path_join("三世录.json")
	if not test and FileAccess.file_exists(path):
		var obj=JSON.parse_string(FileAccess.get_file_as_string(path))
		if obj is Dictionary and obj.has("bank") and obj.has("records") and obj.has("saves"):
			profile=obj
			profile.bank=int(profile.bank)
			profile.lives=int(profile.lives)
	sound=profile.get("sound",true)
	music_enabled=profile.get("music",sound)
	add_child(player)
	add_child(edit)
	edit.visible=false
	edit.max_length=6
	edit.size=Vector2(248,54)
	edit.alignment=HORIZONTAL_ALIGNMENT_CENTER
	edit.add_theme_font_override("font",font)
	edit.add_theme_font_size_override("font_size",33)
	for n in ["normal","focus","read_only"]:
		var b=StyleBoxFlat.new()
		b.bg_color=Color("f9edcf")
		b.set_border_width_all(2)
		b.border_color=RED if n=="focus" else EDGE
		edit.add_theme_stylebox_override(n,b)
	edit.add_theme_color_override("font_color",INK)
	edit.add_theme_color_override("caret_color",RED)
	edit.text_changed.connect(func(a):pname=a)
	edit.text_submitted.connect(func(_a):edit.release_focus())
	set_score("title")
	if test:call_deferred("verify")
	else:get_tree().auto_accept_quit=false
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():exit_game()
var leaving=false
func quiet_audio():
	for node in find_children("*","AudioStreamPlayer",true,false):
		node.stop()
		node.stream=null
func exit_game():
	if leaving:return
	leaving=true
	quiet_audio()
	await get_tree().create_timer(.2).timeout
	get_tree().quit()
func save_profile():
	profile.sound=sound
	profile.music=music_enabled
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f:message("存档写入失败，请检查目录权限");return false
	f.store_string(JSON.stringify(profile,"\t"))
	f.close()
	if DirAccess.rename_absolute(path+".tmp",path)!=OK:message("保存未完成，请检查目录权限");return false
	return true
func save():
	ways.settle(s)
	profile.saves[era]=s.duplicate(true)
	return save_profile()
# 渡口古琴。进战斗时淡出并暂停，离开后接着上次的位置播放。
func set_score(place:String):
	if test or leaving:return
	if music_fade and music_fade.is_valid():music_fade.kill()
	var silent=place=="battle" or not music_enabled
	if silent and (not player.playing or player.stream_paused):return
	if not silent:
		if player.stream==null:
			var song:AudioStreamOggVorbis=preload("res://audio/ferry_qin.ogg")
			song.loop=true
			player.stream=song
			player.volume_db=-60.
			player.play()
		player.stream_paused=false
	var gain=-60. if silent else (-2. if place=="title" else -9.)
	music_fade=create_tween()
	music_fade.tween_property(player,"volume_db",gain,.24 if silent else .65)
	if silent:music_fade.tween_callback(func():player.stream_paused=true)

var scroll_book=preload("res://task_roll.gd").new()
var prompt_serial=0
var last_touch=-1000
var tap_no=0
var short_voice:AudioStreamPlayer
var long_voice:AudioStreamPlayer
var combat_voice:AudioStreamPlayer
signal prompt_played(kind:String)

func sound_mark(kind:String):
	if leaving or not sound or test:return
	var now=Time.get_ticks_msec()
	var small=kind in ["tap","page","target"]
	if small and now-last_touch<72:return
	var long_note=kind=="reward"
	var fanfare=kind in ["engage","victory","defeat"]
	if fanfare and is_instance_valid(long_voice):long_voice.stop()
	if long_note and is_instance_valid(combat_voice) and combat_voice.playing:return
	if kind=="reward" and is_instance_valid(long_voice) and long_voice.playing:return
	if kind=="tap":
		tap_no+=1
		if tap_no%2==0:kind="tap2"
	var clip=kind
	if kind=="engage" and is_instance_valid(fight) and fight.target and fight.target.body.has_meta("cat"):
		clip="engage_wild"
	var path_audio="res://audio/scroll/"+clip+".wav"
	if not ResourceLoader.exists(path_audio):return
	var voice=combat_voice if fanfare else (long_voice if long_note else short_voice)
	if not is_instance_valid(voice):
		voice=AudioStreamPlayer.new()
		add_child(voice)
		if fanfare:combat_voice=voice
		elif long_note:long_voice=voice
		else:short_voice=voice
	voice.stop()
	voice.stream=load(path_audio)
	voice.volume_db=.0 if kind=="engage" else (4.5 if fanfare else 0.)
	voice.play()
	last_touch=now
	prompt_serial+=1
	prompt_played.emit(kind)


func cue(n:String):
	if leaving or not sound or test or not is_instance_valid(fight):return
	if n=="martial/ready":return
	if not n.begins_with("martial/") and not n.begins_with("wild/") and n not in ["beast","wolf_rush","stone_crack","dragon_hit","dragon_wind","dragon_gather"]:return
	var speed=fight.RATE[fight.rate]
	if n in ["dragon_gather","dragon_wind"] and speed>1:n+="_x"+str(speed)
	var p="res://audio/"+n+".wav"
	if not ResourceLoader.exists(p):return
	var a=AudioStreamPlayer.new()
	a.stream=load(p)
	a.volume_db=-5.
	if n in ["martial/block","martial/parry"]:a.volume_db=-9.
	elif n.begins_with("martial/heel") or n=="martial/whirl":a.volume_db=-7.
	elif n=="stone_crack" or n.begins_with("dragon_"):a.volume_db=-2.
	elif n.begins_with("wild/"):
		a.volume_db=-6. if n.contains("tiger") else -3.
		if speed>1:a.volume_db-=2.
	elif n=="beast":a.volume_db=-7.
	# 倍速出招的音尾容易重叠，压低叠在一起的连击，保留自然音高。
	if speed>1 and n.begins_with("martial/"):
		a.volume_db-=2. if speed==2 else 4.
	fight.add_child(a)
	a.finished.connect(a.queue_free)
	a.play()

func message(m):
	tip=m
	tiptime=2.35
var scene_stage
var speakers=[]
func close_scene():
	if scene_stage:
		scene_stage.backdrop.hide()
		scene_stage.backdrop.queue_free()
		scene_stage.viewport.queue_free()
		scene_stage=null
	speakers.clear()
func show_scene():
	# 2026-12-17 23:50：按用户要求回到静态插画对白，停用“双角色精修”的 3D 剧情人偶。
	# 旧实现留在下面备查；这里先关闭整个舞台，对白只保留 2D 场景图 + 头像框。
	close_scene()
	return
	close_scene()
	if screen!="talk" or talkdata.is_empty():return
	var who=int(talkdata[0][0])
	var role=Cast.role(who,int(s.get("look",s.skin)))
	if role<0:return
	scene_stage=preload("res://battle_stage.gd").new()
	scene_stage.era=era
	scene_stage.setup(self)
	scene_stage.viewport.size=Vector2i(1440,616)
	scene_stage.backdrop.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	scene_stage.backdrop.size=Vector2(1280,548)
	scene_stage.backdrop.position=Vector2(0,104)
	var cam=scene_stage.camera
	cam.size=2.28
	cam.position=Vector3(0,1.68,6.)
	cam.look_at(Vector3(0,.955,0))
	var facing=who in [4,5,7,8]
	# Keep the antagonist in the same place throughout the exchange.
	var rival=-1
	if next=="prep":rival=4 if boss else 3
	elif next=="second":rival=3
	elif next=="arrive":rival=6
	elif next=="world":rival=7
	if rival>=0:
		if s.friend:
			add_speaker(2,-1.94,1.02,int(s.ally_blade),false)
		add_speaker(int(s.look),-.69 if s.friend else -.97,.86,blade(),not facing)
		add_speaker(rival,1.22 if s.friend else .97,-.86,2 if rival==3 else 0,facing)
	elif who in [0,1]:add_speaker(role,0.,-.31,blade(),true)
	else:add_speaker(role,0.,.31,0,true)
	scene_pose()
func add_speaker(role,x,angle,gear,active_actor):
	var puppet=scene_stage.spawn(role)
	speakers.append([puppet,x,angle,gear,active_actor])
func scene_pose():
	var cam=scene_stage.camera
	for a in speakers:
		var origin=Vector3(a[1],0,0)
		var aim=origin+Vector3(sin(a[2]),0,cos(a[2]))
		var t=tm+(.98 if a[1]<-1.5 else 0.)
		var seconds=age
		var envelope=smoothstep(.0,.14,seconds)*(1.-smoothstep(1.1+talkdata[0][2].length()*.087,1.4+talkdata[0][2].length()*.087,seconds))
		var syllable=.5-.5*cos(24.*seconds+.72*sin(seconds*9.))
		a[0].set_meta("voice",envelope*syllable if a[4] else .0)
		scene_stage.pose(a[0],cam.unproject_position(origin),cam.unproject_position(aim),"idle",fmod(t/2.5,1.),0.,1.,t,a[3])
func scene_shadows():
	for a in speakers:
		var foot=scene_stage.camera.unproject_position(Vector3(a[1],0,0))*Vector2(1280./1440.,548./616.)+Vector2(0,104)
		draw_set_transform(foot,0,Vector2(1,.17))
		for j in 9:draw_circle(Vector2.ZERO,93-j*7,Color(.032,.02,.015,.105))
		if a[4]:draw_arc(Vector2.ZERO,89,0,TAU,64,GOLD,3.)
		draw_set_transform(Vector2.ZERO,0,Vector2.ONE)


var source_map=false
var life_source="title"
var viewing_history=false
var codex_tab=0
var codex_page=0
var codex_sel=0
var legacy_choice=0
const CODEX_TABS=["武学","经脉","根骨","江湖","行囊"]
const CODEX_KINDS=[["skill"],["meridian"],["origin","spirit_root"],["era","side_quest"],["item.consumable","item.weapon","item.relic","narrative_prop"]]
func restart_quiz():
	qi=0
	answers=[-1,-1,-1]
	go("quiz")
func leave_area():
	go("map" if source_map else "world")
func close_school():
	if discipline.school_view:discipline.reading(false)
	else:leave_area()
func leave_ending():
	go("history" if viewing_history else "title")
var clue_page=0
func go(k):
	if k=="world" and s.get("at_stop","")!="" and not viewing_history:
		spot_show(s.at_stop)
		return
	scroll_book.reset()
	if k=="title" and screen!="title":set_score("title")
	if k=="world":set_score("world")
	reply_action=Callable()
	reply_text=""
	if k=="world":
		local_person=""
		if era==1 and not s.is_empty():
			c1_tick()
			promote_case()
	if k in ["story","spot"]:
		c1_tick()
		promote_case()
	if k=="map":source_map=true
	if k in ["world","title","load","history"]:source_map=false
	if screen=="wardrobe" and mirror:
		spear_source=""
		mirror.backdrop.hide()
		mirror.backdrop.queue_free()
		mirror.viewport.queue_free()
		mirror=null
		mannequin=null
	if k in ["talk","wardrobe"]:tiptime=0.
	if scene_stage:close_scene()
	if k == "school" and screen != "school":
		discipline.enter_school()
	screen=k
	age=0
	hits.clear()
	edit.visible=k=="birth"
	if edit.visible:
		edit.position=Vector2(326,189)
		edit.text=pname
	queue_redraw()
func _process(dt):
	scroll_book.tick(dt)
	tm+=dt
	age+=dt
	tiptime-=dt
	locked-=dt
	if scene_stage:scene_pose()
	if screen in ["chat","sd","talk","lantern","bowl","delivery","gorge","arrival"]:tw+=dt
	if screen=="wardrobe" and mirror:pose_display(dt)
	if screen!="battle":queue_redraw()
func _input(ev):
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode==KEY_F11:
			var w=get_window()
			w.mode=Window.MODE_WINDOWED if w.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
			return
		if screen=="battle":
			if ev.keycode==KEY_I and is_instance_valid(fight) and fight.phase!=3 and not fight.confirm:
				fight.set_process(false)
				fight.set_process_input(false)
				fight.hide()
				discipline.previous = "battle"
				go("people")
				return
			if ev.keycode==KEY_K and is_instance_valid(fight) and fight.phase!=3 and not fight.confirm:
				fight.set_process(false)
				fight.set_process_input(false)
				fight.hide()
				book("battle")
			return
		if edit.has_focus():
			if ev.keycode==KEY_ESCAPE:edit.release_focus()
			return
		if screen in ["world","map"] and (ev.keycode==KEY_J or scroll_book.opened):
			if ev.keycode in [KEY_J,KEY_ESCAPE]:scroll_book.toggle(self)
			get_viewport().set_input_as_handled()
			return
		if ev.keycode==KEY_ESCAPE:
			match screen:
				"title":go("quit")
				"arrival":quit_to_title()
				"quiz":back_quiz()
				"birth":go("quiz")
				"era":go("birth")
				"overwrite":go("birth")
				"forge","woods","fame":go("world")
				"orders","exchange":go("school")
				"road":leave_road()
				"confirm_time":rules.answer(self,0)
				"county":county.back(self)
				"ways":ways.close(self)
				"lantern":lantern.leave(self)
				"bowl":bowl_story.leave(self)
				"delivery":delivery.leave(self)
				"gorge":gorge.leave(self)
				"world":go("home")
				"legacy":go("birth")
				"field":go("world")
				"people":close_person()
				"school":close_school()
				"harvest","prep","lost":leave_area()
				"gate_in":
					if s.gate_pending:message("请先决定如何处置守兵。也可收手退回。")
					else:go("world")
				"gate_prep","gate_lost":go("world")
				"chat","meet":leave_person()
				"job":go("meet")
				"quests":go("journal")
				"sd":sd_close()
				"story","aftermath":go("world")
				"notes":go("journal")
				"shop":shop_close()
				"spot":go("map")
				"side","side2","home","journal","map","inn","group","seer":go("world")
				"wardrobe":return_to_skills()
				"skills":cancel_book()
				"talk":
					if next in ["prep","gate_prep"]:leave_talk()
					else:next_line()
				"end":leave_ending()
				"codex":go("world")
				"load","quit","history","help":go("title")
		elif ev.keycode in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
			match screen:
				"talk","chat","sd","gorge":next_line()
				"harvest":gather()
				"title":continue_journey()
				"prep":combat()
		elif screen=="world" and ev.keycode==KEY_I:go("people")
		elif screen in ["world","prep"] and ev.keycode==KEY_K:book(screen)
		elif screen=="world" and ev.keycode==KEY_C:codex_enter()
		elif screen=="skills" and ev.keycode==KEY_K:cancel_book()
		elif screen=="people" and ev.keycode==KEY_I:close_person()
		elif screen=="school" and ev.keycode>=KEY_1 and ev.keycode<=KEY_8:
			discipline.select_option(self,ev.keycode-KEY_1)
		elif screen=="field" and ev.keycode>=KEY_1 and ev.keycode<=KEY_3:
			field_choose(ev.keycode-KEY_1)
		elif screen=="legacy" and ev.keycode>=KEY_1 and ev.keycode<=KEY_3:
			legacy_pick(ev.keycode-KEY_1+1)
		elif screen=="world" and ev.keycode==KEY_M:open_atlas()
		elif screen=="map" and ev.keycode==KEY_M:go("world")
		elif screen=="quiz" and ev.keycode>=KEY_1 and ev.keycode<=KEY_3:answer(ev.keycode-KEY_1)
func _gui_input(ev):
	if screen=="battle":return
	if ev is InputEventMouse:
		mouse=ev.position
		var h=false
		for i in range(hits.size()-1,-1,-1):
			if hits[i][0].has_point(mouse):
				h=true
				if ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT and ev.pressed:
					var cb=hits[i][1]
					var action=str(cb.get_method())
					var serial=prompt_serial
					cb.call()
					if serial==prompt_serial and action not in ["ignore_click","toggle_music","toggle_effects","next_line","show_reply"]:
						sound_mark("tap")
					accept_event()
				break
		mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if h else Control.CURSOR_ARROW
func hot(r,fn):
	hits.append([r,fn])
	return r.has_point(mouse)
func box(r,col):
	draw_rect(r,col)
func border(r,col,width=1):
	draw_rect(r,col,false,width)
func seg(a,b,col,width=1):
	draw_line(a,b,col,width,true)
func label(t,x,y,sz,col=INK,w=0,f=null,align=HORIZONTAL_ALIGNMENT_CENTER):
	if f==null:f=font
	var txt=str(t)
	while w>0 and sz>13 and f.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w-2:sz-=1
	var pos=Vector2(x,round(y+(f.get_ascent(sz)-f.get_descent(sz))*0.5))
	draw_string(f,pos,txt,align if w>0 else HORIZONTAL_ALIGNMENT_LEFT,w if w>0 else -1,sz,col)
func para(t,x,y,w,sz=24,col=INK,maxlines=5):
	var ln=""
	var dy=0
	for c in t:
		if (font.get_string_size(ln+c,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w and not c in "。，？！、」；") or c=="\n":
			label(ln,x,y+dy*(sz+12),sz,col)
			dy+=1
			ln=""
			if dy>=maxlines:return
		if c!="\n":ln+=c
	if ln!="":label(ln,x,y+dy*(sz+12),sz,col)
func pic(n,r,idx=-1,cols=2,rows=2,col=Color.WHITE):
	var tx=images[n]
	if idx==-1:draw_texture_rect(tx,r,false,col)
	else:
		var z=tx.get_size()/Vector2(cols,rows)
		draw_texture_rect_region(tx,r,Rect2(Vector2(idx%cols,int(idx/cols))*z+Vector2.ONE,z-Vector2(2,2)),col)
func face(n,x,y,a,look=-1,period=-1):
	var r=Rect2(x,y,a,a)
	box(r.grow(5),INK);border(r.grow(3),GOLD,2)
	if look==9 or (look<0 and n in [0,1] and s.get("look",-1)==9):
		draw_texture_rect(preload("res://art/chijin_face.png"),r,false)
		return
	if n==10:
		draw_texture_rect(preload("res://art/guard_face.png"),r,false)
		return
	pic("faces",r,n,3,3)
func paper(r,c=PAPER):
	box(r,c)
	draw_texture_rect(grain,r,true,Color(.54,.33,.1,.098))
func frame(r,light=true):
	box(Rect2(r.position+Vector2(4,7),r.size).grow(6),Color(0,0,0,0.34))
	box(r.grow(4),Color("36291e"))
	border(r.grow(2),GOLD,2)
	if light:paper(r)
	else:box(r,Color("142e2df7"))
	border(r.grow(-6),EDGE if light else GOLD,1.5)
	border(r.grow(-10),Color("ab8554") if light else Color("88704c"))
	for a in [0,1]:
		for b in [0,1]:
			var p=r.position+Vector2(r.size.x*a,r.size.y*b)
			var v=Vector2(1-2*a,1-2*b)
			var k=EDGE if light else GOLD
			draw_polyline(PackedVector2Array([p+v*Vector2(6,37),p+v*Vector2(6,16),p+v*Vector2(23,16),p+v*Vector2(23,23),p+v*Vector2(16,23),p+v*Vector2(16,6),p+v*Vector2(37,6)]),k,2,true)
func button(txt,x,y,w,h,fn,kind=0,enabled=true,sz=26):
	var r=Rect2(x,y,w,h)
	var over=enabled and hot(r,fn)
	var bg=[TEAL,RED,Color("604932"),Color("ede0bf")][kind]
	if not enabled:bg=Color("736d5e")
	box(Rect2(x+2,y+4,w,h),Color(0,0,0,0.25))
	box(r,bg.lightened(0.128) if over else bg)
	border(r,INK,2)
	border(r.grow(-4),Color("ffdf90") if over else (EDGE if kind==3 else GOLD))
	label(txt,x+6,y+h/2,sz,INK if kind==3 and enabled else (Color.WHITE if over else LIGHT),w-12)
func heading(t,y=100):
	label(t,210,y,53,INK,860,brush)
	for j in [0,1]:
		var x=296+j*508
		seg(Vector2(x,y),Vector2(x+180,y),EDGE,2)
		draw_circle(Vector2(x+180*(1-j),y),5,RED)
func bg(name="map",quad=-1,tint=0.48):
	pic(name,Rect2(0,0,W,H),quad)
	if tint>0:box(Rect2(0,0,W,H),Color(.03,.068,.06,tint))
func scroll(title,r=Rect2(131,75,1018,810)):
	frame(r)
	for y in [r.position.y-4,r.end.y+4]:
		for x in [r.position.x-30,r.end.x]:
			box(Rect2(x,y-14,30,28),INK);box(Rect2(x+6,y-14,6,28),GOLD)
		box(Rect2(r.position.x-6,y-13,r.size.x+12,26),EDGE)
		for i in range(10):box(Rect2(r.position.x-5,y-10+i*2,r.size.x+10,2),Color("d7b57d").darkened(abs(i-3)*0.08))
	heading(title,r.position.y+63)
func _draw():
	hits.clear()
	match screen:
		"title":title()
		"arrival":FirstDay.view(self)
		"load","history":shelves()
		"help":help()
		"quit":title();confirm("暂别江湖？","途中进度已自动保存。",exit_game,"title")
		"quiz":quiz()
		"birth":birth()
		"era":birth()
		"overwrite":confirm("重开北宋之旅？","确认后会替换本世人物和进度。已授家学可留信，在街坊领取。",enter,"birth")
		"forge":forge_view()
		"woods":woods()
		"orders":board()
		"exchange":exchange()
		"road":roadside()
		"confirm_time":rules.draw(self)
		"county":county.draw(self)
		"ways":ways.draw(self)
		"lantern":lantern.draw(self)
		"bowl":bowl_story.draw(self)
		"delivery":delivery.draw(self)
		"gorge":gorge.draw(self)
		"fame":fame_page()
		"world":world()
		"home":world();confirm("收卷回到标题？","行程已记下。下次点「继续游戏」就能回到这里。",quit_to_title,"world")
		"talk":dialogue()
		"wardrobe":wardrobe_draw()
		"skills":skills()
		"people":discipline.show_person(self)
		"school":discipline.school_page(self)
		"inn","seer","journal","group":location()
		"side":side_event()
		"side2":side2_event()
		"map":atlas()
		"spot":spot()
		"meet":meet_view()
		"job":job_view()
		"chat":tree_dialog(false)
		"quests":quest_board()
		"story":story_hub()
		"notes","aftermath":case_notes()
		"sd":tree_dialog(true)
		"shop":shop_view()
		"codex":codex()
		"legacy":legacy()
		"field":field()
		"harvest":harvest()
		"prep":prepare()
		"lost":lost()
		"gate_prep":gate_prep()
		"gate_in":gate_in()
		"gate_lost":gate_lost()
		"choice":decision()
		"end":ending()
	if screen in ["world","map"]:scroll_book.draw(self)
	if tiptime>0 and screen!="battle":
		var w=clamp(tip.length()*25+70,280,1120)
		var ypos=134 if screen in ["chat","sd","job","meet","talk"] else 865
		box(Rect2((1280-w)/2,ypos,w,57),Color("142824f5"))
		border(Rect2((1280-w)/2,ypos,w,57),GOLD)
		label(tip,(1280-w)/2+9,ypos+29,24,LIGHT,w-18)
func confirm(t,desc,fn,back):
	hits.clear()
	box(Rect2(0,0,W,H),Color(0,0,0,0.58))
	frame(Rect2(268,315,744,330))
	label(t,315,394,44,INK,650,brush)
	label(desc,302,465,22,MUTED,676)
	button("返 回",384,528,216,61,go.bind(back),2)
	button("确 定",680,528,216,61,fn,1)


func title():
	pic("cover",Rect2(0,0,W,H))
	draw_texture_rect(grain,Rect2(0,0,1280,960),true,Color(.50,.38,.17,.019))
	for i in range(5):
		var fs=[164,135,148,144,126][i]
		var off=[0,20,0,19,15][i]
		var x=[33,180,300,429,560][i]
		label("江湖几度秋"[i],x+2,153+off,fs,Color("28180c"),0,brush)
		label("江湖几度秋"[i],x,151+off,fs,Color("191c19"),0,brush)
	var seal=Rect2(704,126,42,85)
	box(seal,RED);border(seal.grow(-4),Color("ffe4be"))
	label("听",704,150,31,LIGHT,42,brush);label("雨",704,188,28,LIGHT,42,brush)
	seg(Vector2(57,260),Vector2(190,260),EDGE)
	seg(Vector2(537,260),Vector2(656,260),EDGE)
	label("北 宋    ·    云 汀 渡",215,260,23,EDGE,294)
	for i in range(19):
		var u=fmod(i*133.1+tm*(19+i%4*6),1120.0)
		var x=fposmod(1369-i*311-u*.31+sin(tm*.7+i)*50,1370)-25
		if x<755 and u<330:continue
		var a=Vector2(x,u-45)
		var d=Vector2.from_angle(i+tm*(0.4+i%3*.3))*(6+i%7)
		var k=d.orthogonal()*.4
		draw_colored_polygon([a+d,a+k,a-d*.9,a-k],Color(.69,.21,.056,.75))
	var has_save=not profile.saves[1].is_empty()
	var names=["初入江湖","继续游戏","轮回旧事","游历须知"]
	for i in 4:
		var x=66+117*i
		var y=391+int(sin(tm*.55+i)*3)
		var over=(i!=1 or has_save) and hot(Rect2(x,y,88,321),[new_life,continue_journey,go.bind("history"),go.bind("help")][i])
		if over:y-=12
		var r=Rect2(x,y,88,321)
		var dark=over or (i==(1 if has_save else 0) and mouse.y<350)
		box(Rect2(x+4,y+7,89,323),Color(0,0,0,.19))
		box(r.grow(3),INK)
		if dark:box(r,TEAL)
		else:paper(r,Color("eae1c7"))
		var ink=GOLD if dark else TEAL
		border(r,ink,2);border(r.grow(-5),ink,1.5)
		for j in 2:
			var yy=y+17+j*287
			seg(Vector2(x+8,yy),Vector2(x+80,yy),ink,1.5)
			draw_circle(Vector2(x+44,yy),6,RED if not dark else GOLD)
		for j in 4:label(names[i][j],x+1,y+65+j*64,50,LIGHT if dark else (MUTED if i==1 and not has_save else INK),86,brush)
	var subtitle="初来云汀渡，请选「初入江湖」"
	if has_save:
		var current_save=profile.saves[1]
		subtitle="%s　·　第%d日　·　继续游戏"%[str(current_save.hero),day(int(current_save.tick))]
	label(subtitle,51,779,23,EDGE,452)
	button("配乐 开" if music_enabled else "配乐 关",45,878,130,49,toggle_music,0,true,22)
	button("音效 开" if sound else "音效 关",191,878,130,49,toggle_effects,0,true,22)
	button("离　去",337,878,121,49,go.bind("quit"),2,true,22)
	border(Rect2(5,5,1270,950),EDGE,4)
	border(Rect2(10,10,1260,940),Color("bb9a60"),2)
func continue_journey():
	if profile.saves[1].is_empty():
		new_life()
	else:
		resume(1,false)
func toggle_music():
	music_enabled=not music_enabled
	set_score(screen)
	save_profile()
func toggle_effects():
	sound=not sound
	if not sound:
		for v in [short_voice,long_voice,combat_voice]:
			if is_instance_valid(v):v.stop()
	else:sound_mark("tap")
	save_profile()
func shelves():
	bg()
	var history=screen=="history"
	scroll("轮回旧事" if history else "继续游戏")
	label("功德  %d    ·    历世  %d    ·    北宋 · 云汀渡"%[profile.bank,profile.lives],190,208,24,MUTED,900)
	for i in [1]:
		var y=314
		var a=T.ERAS[i]
		var m=profile.records[i] if history else profile.saves[i]
		box(Rect2(197,y,886,134),Color("d0bf9b"))
		border(Rect2(197,y,886,134),EDGE,1)
		label(a.name,219,y+48,42,TEAL,135,brush)
		label(a.year,219,y+95,21,EDGE,135)
		if m.is_empty():
			label("尚无此世见闻" if history else "未入此世",372,y+67,28,MUTED)
			button("新开一世",866,y+37,187,60,new_life.bind(i),0)
		else:
			face(int(m.skin),379,y+24,84,int(m.get("look",m.skin)),i)
			label(m.hero+"　·　"+a.title,488,y+43,29,INK)
			label(m.result if history else ("第 %d 日　%s"%[day(int(m.tick)),stage_name(int(m.stage))]),488,y+91,21,MUTED)
			button("重温" if history else "继续游历",866,y+37,187,60,resume.bind(i,history),1)
	button("回到卷首",503,772,274,63,go.bind("title"),2)
	label("北宋元祐八年，淮水之畔。",202,543,32,RED,873,brush)
	para("渡口疑案、山路遭遇与师门风波都在同一世里展开。有案在身也能练武、切磋、巡山。侠名与恶行，皆由你自己写下。",228,621,813,24,INK,4)
func resume(i,hist):
	if i!=1:return
	viewing_history=hist
	source_map=false
	sparring=false
	discipline.previous="world"
	era=i
	s=(profile.records[i] if hist else profile.saves[i]).duplicate(true)
	s["era"]=i
	for k in ["skin","stage","tick","origin","root","coin","xp","mercy","friend","lesson","token","reveal","daygift","last_rest","focus"]:
		s[k]=int(s[k])
	for k in ["stats","known","slots","items","meds"]:
		s[k]=s[k].map(func(v):return int(v))
	# Compatibility: old saves chose a root at creation; keep it and treat it as revealed.
	if int(s.get("reveal",0))==0 and int(s.get("root",0))>0:
		s["reveal"]=1
	# 赤巾客不再作为主角外观：旧档若选过它，回到少侠外观。
	if int(s.get("look",0))==9:s["look"]=0
	if not hist:martial_init()
	else:
		discipline.ensure(s)
		if not s.has("mastery"):
			s["mastery"] = []
		while s.mastery.size() < T.SKILLS.size():
			s.mastery.append(0)
		s["lesson_day"]=int(s.get("lesson_day",-1))
	boss=int(s.stage)>0
	if hist:go("end")
	elif s.gate_pending:go("gate_in")
	elif s.get("conversation",{}) is Dictionary and not s.get("conversation",{}).is_empty():
		var checkpoint=s.conversation
		var lines=checkpoint.get("lines",[])
		if lines is Array and lines.size() and checkpoint.get("then","") in ["prep","arrive","world","second","choice","orders","gate_prep"]:
			source_map=bool(checkpoint.get("map",false))
			for l in lines:l[0]=int(l[0])
			converse(lines.duplicate(true),checkpoint.then,int(checkpoint.loc))
		else:
			s.erase("conversation")
			go("world")
	elif s.get("rescued",false):
		road_return="woods";route_kind="wild";enemies_out=[];go("road")
	elif s.stage==2:go("choice")
	elif SONG_SPOTS.has(str(s.get("at_stop",""))):spot_show(s.at_stop)
	elif s.stage==-1:opening()
	else:go("world")
func help():
	bg("village")
	scroll("游历须知")
	var rows=[
	["入世","答完三问，定下姓名、出身，空手进入北宋云汀渡。购置兵器请去铁匠铺，学武先到听雨楼拜师。"],
	["游历","先点地名，再找本人。点一下读完本句，再点继续。在镇上或山河图按 J 展开任务，点一行追踪。"],
	["武学","武学卡可配招；常使用会积累熟练度（3 次熟练、8 次精通），招式更有效。霜剑偏迟滞，霞剑偏伤害。"],
	["经脉","拜师后开八脉三关；第三关可在两个脉理分支中择一。日课、研习、切磋与实战得修为点。"],
	["师门","拜师后可请益武学、入书房研习、到石坪切磋、行礼、行今日日课与门中考校。"],
	["交手","先配招；行动条满后按 1 至 8 出招，0 普攻，Q W E R 用药。对手目标旁会示下招意图，状态会标在脚下。"],
	["侠名","渡口查案、门派差事与巡山可以同时进行。江湖足迹记录造诣和善恶。每积五点善德，功德添一。"]]
	for i in rows.size():
		var y=198+i*86
		label(rows[i][0],191,y+16,30,RED,109,brush)
		para(rows[i][1],326,y,730,21,INK,2)
	button("回到卷首",503,800,274,57,go.bind("title"),2)
func new_life(which=1):
	birth_spear=false
	life_source=screen if screen in ["history","load"] else "title"
	viewing_history=false
	discipline.previous="world"
	sparring=false
	boss=false
	source_map=false
	answers=[-1,-1,-1];qi=0;origin=0;root=0;skin=0;pname="顾行舟";era=1
	legacy_choice=0
	go("quiz")
func quiz():
	bg("scenes",[1,2,3][qi],.28)
	box(Rect2(0,0,1280,80),Color("102827e8"))
	label("卷首　/　江湖三问",56,39,31,LIGHT)
	label("第  "+"一二三"[qi]+"  问",975,40,26,GOLD,232)
	scroll("问 心",Rect2(132,153,1016,633))
	label(T.QUIZ[qi][0],174,320,32,INK,932)
	for j in 3:
		var t=T.QUIZ[qi][1][j]
		var z="" if qi==1 else "　　"+T.STATS[T.QUIZ[qi][2][j]]+" +2"
		button("「"+"甲乙丙"[j]+"」   "+t+z,244,392+j*94,792,71,answer.bind(j),0 if answers[qi]!=j else 1,true,27)
	label("每个选择都将随你入世",210,720,23,MUTED,860)
	button("上一步",54,847,173,62,back_quiz,2)
func answer(j):
	answers[qi]=j
	if qi<2:qi+=1;go("quiz")
	else:go("birth")
func back_quiz():
	if qi>0:qi-=1;go("quiz")
	else:go(life_source)
func cost():
	return T.ORIGINS[origin][2]+T.ROOTS[root][2]
func stats():
	var a=[8,8,8,8]
	for i in [0,2]:a[T.QUIZ[i][2][answers[i]]]+=2
	a[[0,1,2][answers[1]]]+=1
	a[[1,3,0,2][origin]]+=[2,3,3,3][origin]
	return a
func birth():
	bg()
	scroll("身 世",Rect2(97,43,1086,871))
	label("功德余 %d"%[profile.bank-cost()],944,110,25,RED,192)
	face(skin,161,155,125,9 if birth_spear else skin)
	label("姓名",331,157,23,EDGE)
	button("随 机",590,190,126,51,random_name,2)
	for k in 2:
		var look=[0,1][k]
		button(["少 侠","女 侠"][k],740+k*124,190,115,51,change_skin.bind(look),0 if look==skin else 3,true,23)
	label("出 身",154,334,34,RED,112,brush)
	for i in 4:
		var x=282+i*210
		var a=T.ORIGINS[i]
		button(a[0],x,307,191,58,pick.bind(0,i),0 if i==origin else 3,true,25)
		label("%d 功德"%a[2],x,389,21,MUTED,191)
	label(T.ORIGINS[origin][1]+"　·　起步于"+FirstDay.START[origin][0]+"「"+FirstDay.START[origin][2]+"」",282,432,24,TEAL,824)
	seg(Vector2(166,466),Vector2(1115,466),Color("af9568"))
	label("灵 根",154,521,34,RED,112,brush)
	label("未　显",282,492,30,MUTED,259,brush)
	label("尚在尘世，灵根未明。历过第一场江湖试炼后，回镇上「问灵」，方可知己之根骨。",282,552,25,TEAL,824)
	label("初始资质",150,671,29,EDGE,167,brush)
	for i in 4:label(T.STATS[i]+"  "+str(stats()[i]),315+i*195,672,30,INK,186)
	label("初入江湖　·　空手无招　　兵器到铁匠铺置办，武学须在听雨楼拜师。",160,743,23,MUTED,960)
	button("重答三问",175,811,226,61,restart_quiz,2)
	button("入 北 宋",833,811,273,61,start_song,1)
func random_name():
	var m=["江望川","柳行舟","顾长风","白景澜","宁见山","萧秋野"]
	if skin==1:m=["江晚晴","林照雪","顾兰汀","沈怀月","叶知秋","苏明溪"]
	m.erase(pname);pname=m.pick_random();edit.text=pname
func change_skin(i):
	birth_spear=i==9
	if birth_spear:i=0
	if skin!=i:skin=i;random_name()
func pick(k,i):
	var d=T.ORIGINS[i][2]+T.ROOTS[root][2] if k==0 else T.ORIGINS[origin][2]+T.ROOTS[i][2]
	if d>profile.bank:message("功德不足，尚缺 %d 点"%(d-profile.bank));return
	if k==0:origin=i
	else:root=i
func choose_era():
	pname=edit.text.strip_edges()
	if pname=="":random_name()
	era=1
func pick_era(_i):
	era=1
func start_song():
	choose_era()
	check_enter()
func check_enter():
	if cost()>profile.bank:return
	if profile.lives>0 and not test and legacy_choice==0:
		go("legacy")
	elif not profile.saves[era].is_empty():go("overwrite")
	else:enter()

func quit_to_title():
	save()
	go("title")


func day(t):
	return 1+int(t/6)
func stage_name(j):
	return ["初到云汀","渡口寻踪","追查余粮","粮仓抉择","江湖游历"][clampi(j+1,0,4)]
func learn(id):
	if id==13 and (s.get("storm",0)<5 or level()<4 or s.breath<1):return
	if s.get("master","")=="" or id in s.known:return
	s.known.append(id)
	sound_mark("reward")
	var j=s.slots.find(-1)
	if j!=-1:s.slots[j]=id
func enter():
	era=1
	var price=cost()
	if price>profile.bank:return
	var old=profile.saves[era]
	var heritage=mini(3,int(old.get("rep",{}).get("family",0)))
	if not old.is_empty() and (heritage or int(old.get("stage",-1))>=3):
		profile.lives+=1
		if int(old.get("stage",-1))>=3:profile.records[era]=old.duplicate(true)
	profile.bank-=price
	s={"meds":[0,1,2,3],"hero":pname,"skin":skin,"stage":-1,"tick":0,"origin":origin,"root":root,"coin":60+(80 if origin==3 else 0),"xp":0,"mercy":0,"friend":0,"lesson":0,"token":0,"reveal":0,"daygift":0,"last_rest":0,"focus":0,"stats":stats(),"slots":[-1,-1,-1,-1,-1,-1,-1,-1],"items":[4 if origin==0 else 3,2,1,1],"known":[],"journal":[],"result":"","gift":0,"fate":randi_range(1,10),"mastery":[],"verdict":0,"bond":0,"legacy":0,"vow":answers[2],"side2":0,"bond2":0,"school_event":0,"boat_roster":0}
	s["era"]=era
	if birth_spear:s.look=9
	martial_init()
	if heritage:s.harbor.family_book=heritage
	if legacy_choice>0 and profile.lives>0:
		s.legacy=legacy_choice
		match legacy_choice:
			1:
				discipline.gain(s,0,2)
				s.mastery[0]=int(s.mastery[0])+2
				log_entry("前世旧学未忘：修为点 +2，太祖长拳熟练 +2。")
			2:
				s.items[2]+=1
				s.coin+=25
				log_entry("前世旧物随身：九花丸 +1，钱文 +25。")
			3:
				s.stats[3]+=1
				log_entry("前世一缕灵息：悟性 +1。")
	log_entry("落脚"+T.ERAS[era].land+"，来时携有"+str(s.coin)+"文。")
	save()
	opening()
func log_entry(a):
	s.journal.push_front("第"+str(day(s.tick))+"日　"+a)
	if s.journal.size()>14:s.journal.resize(14)
const FirstDay=preload("res://first_day.gd")
func opening():
	tw=0.
	go("arrival")

func checkpoint_talk():
	s.conversation={"lines":talkdata.duplicate(true),"then":next,"loc":material_scene,"map":source_map}
	save()
func converse(lines,to,loc):
	tw=0.0
	talkdata=lines
	next=to
	material_scene=loc
	checkpoint_talk()
	go("talk")
	show_scene()
var reply_action=Callable()
var reply_text=""
func show_reply(line,cb):
	sound_mark("reply")
	reply_text=line
	reply_action=cb
	tw=0.0
	hits.clear()
func next_line():
	sound_mark("page")
	if screen=="gorge":
		gorge.advance(self)
		return
	if reply_action.is_valid():
		if tw*TWSPD<reply_text.length():
			tw=99.0
			return
		var fn=reply_action
		reply_action=Callable()
		reply_text=""
		hits.clear()
		fn.call()
		return
	match screen:
		"talk":
			if tw*TWSPD<str(talkdata[0][2]).length():tw=99.0
			else:talk_next()
		"chat":chat_next()
		"sd":sd_next()
const TALKING=preload("res://art/speaking.png")
const VOICES={"顾长风":0,"陈墨池":1,"周小舟":2,"老冯":3,"冯掌柜":3}
func moving_face(who:String,line:String,area:Rect2):
	var row:int=VOICES[who]
	var count=mini(int(tw*TWSPD),line.length())
	var tick=fposmod(tm+.64*row,3.23+.28*row)
	var pose=0
	if tick<.112:pose=2
	elif count<line.length() and count>0 and not line[count-1] in "，。！？、…：":
		pose=1 if fposmod(tw,.207)<.103 else 0
	box(area.grow(5),INK)
	border(area.grow(3),GOLD,2)
	var cell=TALKING.get_size()/Vector2(3,4)
	draw_texture_rect_region(TALKING,area,Rect2(Vector2(pose,row)*cell+Vector2(3,3),cell-Vector2(6,6)))

func speech_box(who,line,pt=null,face_id=-1,raw=false):
	var is_me=who==s.hero
	frame(Rect2(52,589,1176,324))
	var animated=not is_me and VOICES.has(who)
	if animated:moving_face(who,line,Rect2(93,643,202,202))
	elif face_id>=0:face(face_id,93,643,202,int(s.look) if is_me else -1)
	elif pt!=null:
		var r=Rect2(93,643,202,202)
		box(r.grow(5),INK)
		border(r.grow(3),GOLD,2)
		if raw:draw_texture_rect(pt,r,false)
		else:face_sq(pt,r)
	var x=337 if animated or face_id>=0 or pt!=null else 101
	label(who,x,641,35,TEAL if is_me else RED,808,brush,HORIZONTAL_ALIGNMENT_LEFT)
	seg(Vector2(x,672),Vector2(1174,672),Color("ba9a68"))
	var n=mini(line.length(),int(tw*TWSPD))
	var fs=26 if line.length()<=122 else 23
	para(line.substr(0,n),x,709,1170-x,fs,INK,4)
	if n==line.length():
		var y=866+sin(tm*5.4)*4
		label("继续",1022,866,21,TEAL,80)
		for i in 2:
			var p=Vector2(1138,y+i*9)
			seg(p+Vector2(-11,-6),p+Vector2(0,2),TEAL,3)
			seg(p+Vector2(0,2),p+Vector2(11,-6),TEAL,3)
	hot(Rect2(0,0,W,H),next_line)
func short_answer(cb):
	sound_mark("reply")
	cb.call()
func reply_menu(opts,case_line):
	var top=797-opts.size()*65
	frame(Rect2(68,top-106,1144,1002-top))
	face(s.skin,107,top-59,172,s.look)
	label(s.hero,326,top-55,35,TEAL,376,brush,HORIZONTAL_ALIGNMENT_LEFT)
	label("交账后，此案定局" if case_line and sd_node=="a4_final_1" else "如何回应？",713,top-53,22,MUTED,421,font,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in opts.size():
		var pick=opts[i]
		var req=pick.get("req",{})
		var ok=sd_req_ok(req) if case_line else req_ok(req)
		var text=str(pick.t)
		if not ok:
			if case_line and sd_node=="a4_final_1" and i==3:text="邀十七户联名　·　尚缺旁证"
			else:text+="　（需 "+(sd_req_text(req) if case_line else req_text(req))+"）"
		var cb=sd_pick.bind(i) if case_line else chat_pick.bind(i)
		button(text,326,top+i*65,837,55,show_reply.bind(str(pick.t),cb) if case_line else short_answer.bind(cb),0 if ok else 3,ok,23)
func dialogue():
	if material_scene<0:bg("gate_close",-1,0.04)
	elif era==1 and next=="arrive":village_closeup("tea" if talkdata[0][0]==5 else "dock")
	else:bg("scenes",material_scene,0.04)
	var a=T.ERAS[era]
	frame(Rect2(34,34,460,72),false)
	label("听雨楼　·　正堂" if next=="orders" else (a.name+"　·　"+a.land+"　/　"+a.title),54,70,25,LIGHT,418)
	var d=talkdata[0]
	if next=="orders" and d[0]==5:speech_box(d[1],d[2],get_portrait("chenmochi" if d[1]=="陈墨池" else "guchangfeng"))
	elif era==1 and next=="arrive" and d[0]==5:speech_box("老冯",d[2],get_portrait("laofeng"))
	else:speech_box(d[1],d[2],null,int(d[0]))
	if next in ["prep","gate_prep"]:button("返回山河图" if source_map else "先回镇上",1028,37,196,56,leave_talk,2,true,22)
func tree_dialog(is_case):
	var nd=CH.NODES[sd_node] if is_case else REL.NODES[chat_node]
	var id=str(nd.get("s","narr" if is_case else chat_npc))
	var choices=case_choices(nd) if is_case else nd.get("choices",[])
	if is_case and (sd_node.begins_with("af_") or sd_node.begins_with("a1_chen_warn")):
		var b=CH.node_bg(sd_node)
		bg(b[0],b[1],.12)
	else:place_bg()
	frame(Rect2(34,34,763,72),false)
	var location_name=place_title()
	if is_case and sd_node=="a1_chen_warn":location_name="旧祠山道"
	elif is_case and sd_node.begins_with("af_"):location_name="云汀渡"
	var title=location_name+"　·　"+clock_label()
	if is_case:title+="　｜　"+str(CH.GOALS[c1v()][0])
	label(title,60,70,24,LIGHT,703,font,HORIZONTAL_ALIGNMENT_LEFT)
	if reply_action.is_valid():speech_box(s.hero,reply_text,null,s.skin)
	elif (sd_pick_mode if is_case else chat_pick_mode):reply_menu(choices,is_case)
	elif id=="hero":speech_box(s.hero,nd.t,null,s.skin)
	elif id=="narr":speech_box("旁白",nd.t)
	elif is_case:speech_box(CH.SPEAKERS[id].name,FirstDay.dock(self,nd.t) if sd_node=="a1_intro_0" else nd.t,get_portrait(id),-1,id=="guard")
	else:speech_box(REL.name_of(chat_npc),nd.t,portrait(chat_npc,str(nd.get("e",""))))
	if not is_case:button("先告辞",1042,37,180,56,leave_person,2,true,22)
	button("先告辞",1028,37,196,56,sd_close if is_case else leave_person,2,true,22)


func leave_talk():
	talkdata.clear()
	s.erase("conversation")
	save()
	leave_area()
func talk_next():
	if talkdata.is_empty():return
	talkdata.pop_front()
	tw=0.0
	age=0.
	if talkdata.size()>0:
		hits.clear()
		checkpoint_talk()
		if scene_stage and speakers.size()>=2:
			for actor in speakers:
				var right_side=actor[1]>0.
				actor[4]=actor[1]>-1.5
				actor[4]=actor[4] and right_side==(int(talkdata[0][0]) in [4,5,7,8])
		else:show_scene()
		queue_redraw()
		return
	s.erase("conversation")
	if next=="arrive":s.stage=0
	if next=="second":s.stage=1
	save()
	if next=="arrive" and era==1 and c1v()==0:
		at_place("dock")
		story_do("intro")
		return
	match next:
		"arrive","second":go("world")
		"prep":go("prep")
		"choice":go("choice")
		_:go(next)
func travel(n=1):
	s.tick+=n
	c1_tick()
	save()
func power():
	var e: Array = discipline.bonus(s)
	var rank_bonus=road_rank()
	var qi=50+s.stats[3]*5+[0,15,35][s.root]+e[1]+12*int(s.get("breath",0))
	var agility=19+s.stats[2]*2+e[3]+3*int(s.get("stride",0))+int(qi/45.0)+int(rank_bonus/3.)
	return [130+s.stats[1]*9+s.xp*5+e[0]+4*rank_bonus,qi,12+s.stats[0]*2+s.xp+e[2]+rank_bonus+county.weapon_bonus(s,blade()),agility]
func close_person():
	var back: String = discipline.previous
	discipline.previous = "world"
	if back == "battle" and is_instance_valid(fight):
		fight.show()
		fight.set_process(true)
		fight.set_process_input(true)
		go("battle")
	else:
		go("world")
func clock_label():
	return "第 %d 日  %s时"%[day(s.tick),["卯","辰","午","未","申","酉"][s.tick%6]]
func marker(x,y,n,cb,id=-1,golden=false):
	var p=Vector2(x,y)
	var w=max(134,n.length()*24+52)
	var r=Rect2(x-w/2,y,w,50)
	var over=hot(r.grow(8) if id<0 else Rect2(x-w/2,y-80,w,136),cb)
	if id>=0:face(id,x-37,y-78,74)
	box(r.grow(2),INK)
	box(r,RED if golden else TEAL.lightened(.1) if over else DARK)
	border(r.grow(-3),LIGHT if over or golden else GOLD,2)
	label(n,x-w/2+8,y+25,24,LIGHT,w-16)
	draw_colored_polygon([p+Vector2(-9,53),p+Vector2(9,53),p+Vector2(0,63+3*sin(tm*3))],GOLD)
	if golden:
		draw_circle(p+Vector2(w/2-2,-4),16,GOLD)
		label("!",x+w/2-18,y-4,26,RED,32,ui)
func world():
	var a=T.ERAS[era]
	if era==1:bg("village",-1,0)
	elif era==0:bg("scenes",0,.04)
	else:bg("region",0,0)
	if era==0:box(Rect2(0,0,1280,960),Color(.04,.22,.23,.17))
	if s.tick%6>=4:box(Rect2(0,0,1280,960),Color(.34,.16,.05,.17))
	for j in 14:
		var x=fposmod(j*527+tm*29,1310)
		var y=fposmod(13+j*39+sin(tm*.7+j)*40+tm*14,920)
		draw_circle(Vector2(x,y),2+j%3,Color(1,.96,.7,.7))
	frame(Rect2(22,24,420,93),false)
	label(a.land+"　·　"+a.name+"  "+a.year,50,54,25,LIGHT)
	label(clock_label()+"　　钱囊 "+str(s.coin)+" 文",50,88,22,GOLD)
	var p=power()
	ways.hud(self)
	frame(Rect2(903,23,350,130),false)
	face(s.skin,925,45,84)
	label(s.hero,1033,53,26,LIGHT)
	label("气血  %d　内力  %d"%[p[0],p[1]],1032,87,20,LIGHT,196,ui)
	box(Rect2(1033,108,192,8),Color("d55a42"));box(Rect2(1033,121,192,7),Color("47b2ca"))
	hot(Rect2(903,23,350,130),go.bind("people"))
	if s.friend:
		face(2,1164,175,65)
		hot(Rect2(1158,169,77,77),go.bind("group"))
	var focus=scroll_book.focus(self,case_place()) if era==1 else ""
	if era==1:
		if s.rice==6 and s.bowl>0:marker(457,452,"东坡粥棚",bowl_story.enter.bind(self),-1,focus=="bowl")
		if s.rice in [2,3]:marker(457,452,"东坡路口" if s.rice==2 else "东坡断桥",delivery.lane.bind(self),-1,focus=="rice")
		marker(966,499,"渡口",at_place.bind("dock"),-1,focus=="dock")
		marker(181,320,"老冯茶肆",at_place.bind("tea"),-1,focus=="tea")
		marker(445,238,"听雨楼",at_place.bind("hall"),-1,focus=="hall")
		marker(645,344,"城门",at_place.bind("gate"),-1,focus=="gate")
		marker(1099,670,"芦苇滩",at_place.bind("bank"),-1,focus=="bank")
		if c1v()>0 and not s.get("aniu_jailed",0) and (c1v()<10 or s.get("c1end","")=="rob"):
			marker(822,218,"巡检司",at_place.bind("jail"),-1,focus=="jail")
	else:
		marker(196,346,"药摊补给" if era==0 else "茶肆补给",go.bind("inn"),5)
		marker(483,259,a.place,go.bind("school"),3)
		marker(1056,495,"同行" if s.friend else a.friend,go.bind("group"),2)
	marker(223,680,"溪畔采药",start_herb)
	marker(615,533,"渡外山林",go.bind("woods"),-1,focus=="woods")
	marker(131,502,"铁匠铺",go.bind("forge"))
	if c1v()==10:
		if s.stage in [0,1,2]:marker(495,380,["追查干票","追缴余粮","定夺余粮去向"][int(s.stage)],event,-1,focus=="grain")
		
	marker(1037,410,"江湖足迹",go.bind("fame"))
	county.local_button(self)

	marker(874,714,"山河图",open_atlas,-1,era==1 and SONG_SPOTS.has(focus))
	if s.stage>=1 and not s.reveal:marker(819,356,"问灵",go.bind("seer"),6)
	if not s.token:marker(446,725,T.SIDE[era][0],go.bind("side"),-1,focus=="letter")
	if era==1 and int(s.stage)==1 and int(s.get("side2",0))==0:
		marker(336,552,SE.SIDE2[era].title,go.bind("side2"),-1,focus=="post")
	frame(Rect2(23,815,1234,123),false)
	var pinned=scroll_book.tracked(self)
	if not pinned.is_empty():
		label("追踪",46,839,22,GOLD,84)
		label(pinned.title+" · "+pinned.state,137,839,22,LIGHT,339,font,HORIZONTAL_ALIGNMENT_LEFT)
		label(pinned.where,57,873,20,GOLD,423,font,HORIZONTAL_ALIGNMENT_LEFT)
		if font.get_string_size(pinned.step,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x>420:
			para(pinned.step,57,898,398,17,LIGHT,2)
		else:
			label(pinned.step,57,909,18,LIGHT,423,font,HORIZONTAL_ALIGNMENT_LEFT)
	else:
		label("主线",46,849,25,GOLD,84)
		label(("往竹林追寻线索" if s.stage==0 else "前往"+a.dungeon+"，了结旧事") if era!=1 else c1_short(),137,849,24,LIGHT,339,font,HORIZONTAL_ALIGNMENT_LEFT)
		label("可先拜访"+a.place+"习武，或与"+a.friend+"结伴。" if era!=1 else c1_hint(),57,894,21,LIGHT,423,font,HORIZONTAL_ALIGNMENT_LEFT)
	for i in 6:
		button(["人物","武学","总录","行记","存盘","卷首"][i],507+i*121,847,112,59,[go.bind("people"),book.bind("world"),codex_enter,go.bind("journal"),manual_save,go.bind("home")][i],1 if i==1 else 0,true,21)
func manual_save():
	if save():message("已保存　·　"+T.ERAS[era].name+"　"+clock_label())
const SONG_MAPS=[
	{"tex":"map","name":"云汀渡一带"},
	{"tex":"map2","name":"汴京畿辅","tags":[[596,392,"汴京","bianjing"],[744,246,"大内","danei"],[868,458,"虹桥","hongqiao"]]},
	{"tex":"map3","name":"淮南泗水","tags":[[1022,116,"泗州城","sizhou"],[800,458,"淮水","huaishui"],[640,596,"水寨","shuizhai"]]},
	{"tex":"map4","name":"江南太湖","tags":[[712,396,"太湖","taihu"],[1070,156,"古塔","guta"],[348,614,"菱湖镇","linghu"]]},
]
const SONG_REGIONS=[[320,640,"云汀渡",0],[690,300,"汴京畿辅",1],[790,400,"淮南泗水",2],[880,720,"江南太湖",3]]
const SONG_SPOTS={
	"danei":{"tex":"spot_danei","region":"汴京畿辅","name":"大内","desc":"朱墙金瓦，殿宇重重。这里是大宋宫城所在，寻常百姓只能在宫墙外远远望上一眼。"},
	"bianjing":{"tex":"spot_bianjing","region":"汴京畿辅","name":"汴京","desc":"东京汴梁，八荒争凑，万国咸通。街市上百业兴旺，旗幡招展，人声鼎沸。"},
	"hongqiao":{"tex":"spot_hongqiao","region":"汴京畿辅","name":"虹桥","desc":"汴河上的木拱虹桥，如长虹卧波。桥上行人不绝，桥下漕船往来如梭。"},
	"sizhou":{"tex":"spot_sizhou","region":"淮南泗水","name":"泗州城","desc":"淮泗之滨的州城，城楼高耸，城门内外商旅不绝，护城河面平如明镜。"},
	"huaishui":{"tex":"spot_huaishui","region":"淮南泗水","name":"淮水","desc":"淮水汤汤，白帆点点。渡船往来于南北两岸，岸边芦花随风起伏。"},
	"shuizhai":{"tex":"spot_shuizhai","region":"淮南泗水","name":"水寨","desc":"依水而建的木寨，吊脚楼与栈桥相连，寨中渔船成排，是水上人家的落脚处。"},
	"taihu":{"tex":"spot_taihu","region":"江南太湖","name":"太湖","desc":"三万六千顷烟波浩渺，湖中岛屿星罗棋布，时有画舫与渔舟出没于水云之间。"},
	"linghu":{"tex":"spot_linghu","region":"江南太湖","name":"菱湖镇","desc":"白墙黛瓦依河而建，石拱桥横跨绿水。清晨的河埠头已响起浣衣与叫卖声。"},
	"guta":{"tex":"spot_guta","region":"江南太湖","name":"古塔","desc":"临湖小山上的七层古塔，塔影倒映湖心。登塔可望见远山如黛、帆影点点。"},
}
var atlas_page=-1
var spot_id=""
var gate_fight=false
var chat_npc=""
var chat_node=""
var quest_sel=0
var ptex={}
var sd_node=""
var jt=0
var shop_id=""
var story_fight_key=""
var tw=0.0
var chat_pick_mode=false
var sd_pick_mode=false
const TWSPD=42.0
func open_atlas():
	atlas_page=-1
	go("map")
func atlas_enter(i):
	if i==0 and s.at_stop!="":
		county.return_home(self)
		return
	atlas_page=i
	go("map")
func atlas_back():
	atlas_page=-1
	go("map")
func spot_show(id):
	if SONG_SPOTS.has(id) and s.get("at_stop","")!=id:
		s.at_stop=id
		s.last_region=SONG_SPOTS[id].region
	spot_id=id
	site=id
	atlas_page=-1
	if SONG_SPOTS.has(id):
		var rg=str(SONG_SPOTS[id].region)
		for k in SONG_MAPS.size():
			if str(SONG_MAPS[k].name)==rg:atlas_page=k
	go("spot")
func spot():
	story_hub()
func atlas():
	if s.get("at_stop","")!="" and atlas_page==0:atlas_page=-1
	var a=T.ERAS[era]
	if era==1:
		if atlas_page<0:
			bg("map_song",-1,0.05)
			frame(Rect2(26,25,358,76),false)
			label("山河图    ·    北宋",40,62,32,LIGHT,330,brush)
			frame(Rect2(396,25,500,60),false)
			label("总图  ·  点地名进入子地图",412,56,25,GOLD,468)
			var dest=SONG_SPOTS.get(scroll_book.focus(self,case_place()),{}).get("region","云汀渡一带")
			for r in SONG_REGIONS:marker(r[0],r[1],"返云汀渡" if r[3]==0 and s.at_stop!="" else r[2],atlas_enter.bind(r[3]),-1,SONG_MAPS[r[3]].name==dest)
			button("返程" if s.at_stop!="" else "回到镇上",1044,846,190,64,county.return_home.bind(self))
		else:
			var m:Dictionary=SONG_MAPS[atlas_page]
			bg(m.tex,-1,0.05)
			frame(Rect2(26,25,358,76),false)
			label("山河图    ·    北宋",40,62,32,LIGHT,330,brush)
			frame(Rect2(396,25,500,60),false)
			label("子地图  ·  "+m.name,412,56,25,GOLD,468)
			button("返回总图",700,846,142,64,atlas_back,2,true,23)
			if atlas_page==0:
				marker(315,316,a.land,go.bind("world"))
				marker(758,257,"溪畔",start_herb)
				marker(427,636,a.place,at_place.bind("hall"),-1,scroll_book.focus(self,case_place())=="hall")
				marker(922,539,"渡外山林",go.bind("woods"),-1,scroll_book.focus(self,case_place())=="woods")
				marker(672,170,"城门",at_place.bind("gate"),10)
			else:
				for t in m.tags:marker(t[0],t[1],t[2]+(" · 此处" if s.at_stop==t[3] else ""),ways.plan.bind(self,t[3]),-1,t[3]==scroll_book.focus(self,case_place()))
			button("返程" if s.at_stop!="" else "回到镇上",852,846,190,64,county.return_home.bind(self))
		return
	bg("map",-1,0.05)
	frame(Rect2(26,25,358,76),false)
	label("山河图    ·    "+a.name,40,62,32,LIGHT,330,brush)
	marker(315,316,a.land,go.bind("world"))
	marker(758,257,"溪畔",start_herb)
	marker(427,636,a.place,go.bind("school"))
	marker(922,539,"渡外山林",go.bind("woods"))
	button("回到镇上",947,846,257,64,go.bind("world"))

func gate_talk():
	if s.get("gate_pending",0):go("gate_in");return
	if screen=="battle":return
	site="gate"
	if s.heat>=3:
		converse([[10,"巡检","榜上那人就是你！长枪列阵，守住门道！"]],"gate_prep",-1)
		return
	if s.get("gate_breached",0) or s.guard_dead:
		converse([[10,"轮值校尉","又来闯关？上一班守卫交代了，见你须先验过所。"],[s.skin,s.hero,"那就请校尉亮枪。"]],"gate_prep",-1)
		return
	converse([[10,"守城士兵","站住！城门重地，闲人止步。要过关卡，先拿过所文书出来验看！"],[s.skin,s.hero,"过所……我走得急，身上没带。"],[10,"守城士兵","无过所者，一律不准通行！这是朝廷的规矩，退回去！"],[s.skin,s.hero,"我有要紧事，耽搁不得。军爷，行个方便。"],[10,"守城士兵","休要啰嗦！再敢上前半步，休怪我枪下无情！"]],"gate_prep",-1)
func gate_combat():
	if screen not in ["gate_prep","gate_lost"]:return
	var p=power()
	gate_fight=true
	var at=load("res://art/gate_close.png")
	var cfg={"era":era,"hero":s.hero,"blade":blade(),"look":s.look,"ally_blade":s.ally_blade,"sparring":false,"skin":s.skin,"hp":p[0],"mp":p[1],"max_hp":p[0],"max_mp":p[1],"atk":p[2],"spd":p[3],"ally":T.ERAS[era].friend if s.friend else "","foes":[rules.guard(s)],"boss":false,"faces":images["faces"],"partner_face":10,"meds":s.meds.duplicate(),"slots":s.slots.duplicate(),"items":s.items.duplicate(),"skills":T.SKILLS,"root":int(s.root),"branches":s.get("branches",[]).duplicate(),"mastery":s.get("mastery",[]).duplicate(),"bond":int(s.get("bond",0)),"font":font,"ui":ui,"bg":at,"foe_style":9,"foe_hp":(118 if s.friend else 96)+(s.heat*8 if s.heat>=3 else 0),"foe_power":16+(s.heat if s.heat>=3 else 0),"foe_pos":Vector2(348,624),"ally_pos":Vector2(1072,634)}
	go("battle");tiptime=0;mouse_default_cursor_shape=Control.CURSOR_ARROW
	fight=load("res://battle.gd").new()
	add_child(fight)
	fight.finished.connect(after)
	fight.cue.connect(cue)
	fight.prompt.connect(sound_mark)
	fight.skill_used.connect(_on_skill_used)
	cfg.breath=int(s.get("breath",0))
	cfg.craft=s.craft.duplicate()
	ways.start_battle(self,cfg)
	set_score("battle")
func gate_prep():
	bg("gate_close",-1,.40)
	scroll("城 门 对 峙",Rect2(147,119,986,729))
	var p=power()
	face(s.skin,255,300,152)
	face(10,874,300,152)
	label(s.hero,197,497,33,INK,270)
	label(rules.guard(s),817,497,33,INK,270)
	label("同行  "+(T.ERAS[era].friend if s.friend else "无"),201,547,22,MUTED,265)
	label("把守城门　持红缨长枪",825,547,22,MUTED,259)
	label("起 了 争 执",439,355,48,RED,342,brush)
	label("气血 %d   内力 %d"%[p[0],p[1]],434,434,23,TEAL,412)
	label(ways.preview(s,p),427,479,21,TEAL,426)
	label(rules.guard(s)+"横枪拦路。"+("轻伤减攻势，饥饿或力竭减起手。可先回镇休养。" if s.wound or ways.tired(s) else "若想强行入城，只能动手了。"),198,627,23,MUTED,884)
	button("先回镇上",219,715,219,65,go.bind("world"),2)
	button("调整武学",531,715,219,65,book.bind("gate_prep"))
	button("硬闯城门",842,715,219,65,gate_combat,1)
func gate_decide(kind):
	rules.finish_gate(self,kind)
func gate_replay():
	s["gate_breached"]=0
	s["gate_result"]=""
	save()
	gate_talk()
func gate_in():
	bg("gate_close",-1,.46)
	frame(Rect2(202,212,876,540))
	heading("闯 入 城 门",300)
	var res=str(s.get("gate_result",""))
	if res=="":
		para("守城士兵被你击倒在地，红缨长枪滚落一旁，城门前再无人阻拦。",270,400,740,26,INK,3)
		label("如何处置倒地的守城士兵？",270,486,30,RED,740,brush)
		button("击杀 · 通缉 +4",258,580,238,68,gate_decide.bind("kill"),1,true,23)
		button("击晕 · 通缉 +1",521,580,238,68,gate_decide.bind("ko"),0,true,23)
		button("收手退回",784,580,238,68,gate_decide.bind("leave"),2,true,23)
		label("收手不进城。伤人将换岗，击杀还会令周小舟离队。",270,700,22,MUTED,740)
	else:
		if res=="kill":
			para("你不再留情，一招收势，守城士兵倒地不起。你拾步上前，推开厚重的城门。",270,400,740,26,INK,3)
		else:
			para("你收住杀招，一记手刀切在他后颈。守城士兵眼前一黑，昏倒在城门洞里。",270,400,740,26,INK,3)
		label("城门已开，下一班守兵会记住你的面孔。",270,520,27,TEAL,740)
		button("再闯一关",286,640,190,68,gate_talk,2,true,23)
		button("返回云汀渡",496,640,300,68,go.bind("world"),1,true,27)
func gate_lost():
	bg("gate_close",-1,.4)
	frame(Rect2(222,252,836,439))
	heading("胜 败 未 定",336)
	label("守城士兵长枪一横，把你逼退数步。这一战没有消耗物品。",250,419,26,INK,780)
	label("受了轻伤，耽搁一格。可回镇疗伤，或带伤再战。",250,477,24,MUTED,780)
	button("先回镇上",326,550,250,66,go.bind("world"),2)
	button("再战城门",703,550,250,66,gate_combat,1)

func codex_enter():
	codex_tab=0
	codex_page=0
	codex_sel=0
	go("codex")

func _codex_entries(tab: int) -> Array:
	var out: Array = []
	for e in CC.catalog(s,profile):
		if e.kind in ["era","side_quest"] and e.id not in ["era_1","side_1"]:continue
		if e.kind=="item.relic" and e.name!=T.ERAS[1].relic:continue
		if e.kind=="narrative_prop" and e.id in ["narr_5","narr_6","narr_7"]:continue
		if e.kind in CODEX_KINDS[tab]:
			out.append(e)
	return out

func codex_set_tab(i: int):
	codex_tab=i
	codex_page=0
	codex_sel=0
	queue_redraw()

func codex_pick(i: int):
	codex_sel=i
	queue_redraw()

func codex_flip(d: int):
	var list: Array = _codex_entries(codex_tab)
	var pages: int = maxi(1,int(ceil(float(list.size())/8.0)))
	codex_page=clampi(codex_page+d,0,pages-1)
	codex_sel=codex_page*8
	queue_redraw()

func _codex_kind_name(e: Dictionary) -> String:
	match str(e.get("kind","")):
		"skill": return "武学 · "+str(e.get("style_kind",""))
		"meridian": return "经脉 · 八脉三关"
		"origin": return "出身"
		"spirit_root": return "灵根"
		"era": return "时代"
		"side_quest": return "支线"
		"item.consumable": return "行囊 · 药品"
		"item.weapon": return "行囊 · 兵器"
		"item.relic": return "行囊 · 遗物"
		"narrative_prop": return "旧闻 · 江湖字纸"
	return str(e.get("kind",""))

func _codex_body(e: Dictionary) -> String:
	var k := str(e.get("kind",""))
	var text := str(e.get("text",""))
	match k:
		"skill":
			var n := mini(8,int(e.get("mastery",0)))
			var tier := 2 if n>=8 else (1 if n>=3 else 0)
			return "消耗内力 %d · %s\n%s\n熟练度 %d / 8（%s）\n来源：师门请益 / 支线 / 问灵" % [int(e.get("cost",0)), str(e.get("style_kind","")), text, n, ["初识","熟练","精通"][tier]]
		"meridian":
			var mi := int(str(e.get("id","meridian_0")).trim_prefix("meridian_"))
			var br: Array = discipline.BRANCHES[mi]
			var bsel := discipline.branch_of(s,mi)
			var bstr := "尚未选择第三关分支"
			if bsel >= 0: bstr = "已择：" + str(br[bsel][0]) + "（" + str(br[bsel][1]) + "）"
			return "属性：%s · 每关 +%d　当前 %d / 3\n第三关分支：%s ／ %s\n%s ／ %s\n%s" % [str(e.get("attribute","")), int(e.get("per_level",0)), int(e.get("level",0)), br[0][0],br[1][0],br[0][1],br[1][1],bstr]
		"origin":
			return "%s\n耗 %d 功德" % [text, int(e.get("cost",0))]
		"spirit_root":
			return text + "\n" + str(e.get("note",""))
		"era":
			return "%s · %s · %s\n友人 %s　师承 %s\n宿敌 %s　魁首 %s　遗物 %s" % [text, str(e.get("land","")), str(e.get("year","")), str(e.get("friend","")), str(e.get("sage","")), str(e.get("enemy","")), str(e.get("chief","")), str(e.get("relic",""))]
		"side_quest":
			return "%s\n委托人：%s　·　完成：%s\n奖励：%s" % [text, str(e.get("client","")), ("已了结" if bool(e.get("done",false)) else "未了结"), str(e.get("reward",""))]
		"item.consumable":
			return "%s\n价 %d 文" % [text, int(e.get("price",0))]
		"item.weapon":
			return "%s\n%s" % [text, str(e.get("effect",""))]
		"item.relic":
			return "%s\n%s" % [str(e.get("era","")), str(e.get("note",""))]
		"narrative_prop":
			return "江湖上的一页字纸。\n" + str(e.get("note",""))
	return text

func _codex_unlock(e: Dictionary) -> String:
	if bool(e.get("unlocked",false)):
		return "已见"
	match str(e.get("kind","")):
		"skill": return "尚未习得 · 到师门请益或在传功阁兑换"
		"meridian": return "未开 · 需先在师门拜师，并积攒修为点"
		"origin": return "未选 · 须在入世时选择此出身"
		"spirit_root": return "未显 · 击退江六后回镇问灵"
		"era": return "未入此世"
		"side_quest": return "入世后在镇上遇到"
		"item.consumable": return "未得 · 药摊补给或采药可得"
		"item.weapon": return "未得 · 在铁匠铺购买"
		"item.relic": return "未得 · 当前时代首胜后取得"
		"narrative_prop": return "未读到 · 首胜后旧闻才会记下"
	return "未解锁"

func codex():
	bg("scenes",1,.62)
	scroll("江 湖 总 录",Rect2(124,64,1032,830))
	for i in CODEX_TABS.size():
		var list_i: Array = _codex_entries(i)
		var got_i := 0
		for e in list_i: got_i += int(e.unlocked)
		button(CODEX_TABS[i]+" %d/%d"%[got_i,list_i.size()],150+i*191,170,181,42,codex_set_tab.bind(i),1 if codex_tab==i else 2,true,21)
	var list: Array = _codex_entries(codex_tab)
	var pages: int = maxi(1,int(ceil(float(list.size())/8.0)))
	codex_page=clampi(codex_page,0,pages-1)
	if codex_sel < 0 or codex_sel >= list.size(): codex_sel=codex_page*8
	var got := 0
	for e in list: got += int(e.unlocked)
	label("已见  %d / %d　·　按 C 随时翻看" % [got,list.size()],160,226,20,MUTED,520,font,HORIZONTAL_ALIGNMENT_LEFT)
	for n in 8:
		var idx: int = codex_page*8+n
		if idx >= list.size(): break
		var e: Dictionary = list[idx]
		var col := n%4
		var row := int(n/4.0)
		var r := Rect2(159+col*239,247+row*112,227,102)
		var hv: bool = hot(r,codex_pick.bind(idx))
		paper(r,Color("e8d7b4") if bool(e.unlocked) else Color("d4c8ad"))
		if hv: box(r,Color("f4e4bc"))
		border(r,GOLD if idx==codex_sel else (EDGE if bool(e.unlocked) else Color("a79a7f")),3 if idx==codex_sel else 1.5)
		draw_circle(r.position+Vector2(22,24),7,RED if bool(e.unlocked) else EDGE)
		label(str(e.name),r.position.x+38,r.position.y+27,24,INK if bool(e.unlocked) else MUTED,180,font,HORIZONTAL_ALIGNMENT_LEFT)
		label(_codex_kind_name(e),r.position.x+12,r.position.y+62,17,TEAL if bool(e.unlocked) else MUTED,203,font,HORIZONTAL_ALIGNMENT_LEFT)
		label("已见" if bool(e.unlocked) else "未见",r.position.x+12,r.position.y+85,16,RED if bool(e.unlocked) else MUTED,203,font,HORIZONTAL_ALIGNMENT_LEFT)
	var d:=Rect2(159,478,958,292)
	paper(d,Color("e3d2ae"))
	border(d,EDGE,2)
	if codex_sel >= 0 and codex_sel < list.size():
		var se: Dictionary = list[codex_sel]
		label(str(se.name),190,525,36,TEAL,0,brush)
		label(_codex_kind_name(se),190,573,22,RED,0,font,HORIZONTAL_ALIGNMENT_LEFT)
		label("● 已见" if bool(se.unlocked) else "○ 未见",890,522,21,TEAL if bool(se.unlocked) else MUTED,180)
		para(_codex_body(se),190,613,880,23,INK,4)
		if not bool(se.unlocked):
			label(_codex_unlock(se),190,752,19,MUTED,760,font,HORIZONTAL_ALIGNMENT_LEFT)
	else:
		label("点一张卡，看它的来历。",410,610,28,MUTED,860)
	label("第 %d / %d 页" % [codex_page+1,pages],596,815,21,MUTED,170)
	button("上一页",399,790,130,46,codex_flip.bind(-1),2,codex_page>0,21)
	button("下一页",783,790,130,46,codex_flip.bind(1),2,codex_page<pages-1,21)
	button("回 镇",988,790,128,46,go.bind("world"),2,true,21)

func start_herb():
	harvested=s.raw_herbs;attempts=3 if harvested else 0;locked=0;flash="";go("harvest")

func field():
	var f: Dictionary = SE.FIELDS2[era]
	bg("scenes",3,.31)
	scroll(f.title,Rect2(151,92,978,778))
	label("决 战 前 · 先 定 一 件 事",197,218,24,RED,880)
	para(f.prompt,211,287,865,30,INK,3)
	for i in f.options.size():
		var o: Dictionary = f.options[i]
		button("%d　%s　·　%s" % [i+1,o.name,o.desc],212,420+i*108,865,80,field_choose.bind(i),1,true,24)
	button("暂不决定 · 回镇",455,771,370,56,go.bind("world"),2,true,23)

func field_choose(i: int):
	if int(s.get("verdict",0))>0 or int(s.stage)!=1: return
	var f: Dictionary = SE.FIELDS2[era]
	if i<0 or i>=f.options.size(): return
	var o: Dictionary = f.options[i]
	var e: Dictionary = o.get("effect",{})
	if e.has("stat"): s.stats[int(e.stat)]+=int(e.value)
	if e.has("practice"): discipline.gain(s,0,int(e.practice))
	if e.has("coin"): s.coin+=int(e.coin)
	if e.has("familiarity"): s.familiarity=mini(100,int(s.familiarity)+int(e.familiarity))
	s.verdict=i+1
	s.tick+=1
	log_entry(f.title+" · "+o.name+"。"+o.get("log",""))
	save()
	message("前事已定："+o.name)
	event()

func legacy():
	bg("scenes",1,.48)
	scroll("前 世 余 泽",Rect2(146,93,988,782))
	label("已历 %d 世　·　功德余 %d　·　择一样前世的余泽带入此世" % [profile.lives,profile.bank],195,220,24,MUTED,890)
	var names: Array = ["旧学","故物","灵息"]
	var descs: Array = ["太祖长拳熟练 +2\n修为点 +2","九花丸 ×1\n钱文 +25","悟性 +1\n多一分从容"]
	for i in 3:
		var x := 185+i*312
		var r := Rect2(x,279,286,334)
		paper(r,Color("e6d5b0"))
		border(r,EDGE,2)
		draw_circle(r.position+Vector2(38,44),18,RED)
		label(str(i+1),r.position.x+20,r.position.y+44,24,LIGHT,36)
		label(names[i],x+72,323,40,TEAL,190,brush)
		para(descs[i],x+26,410,235,25,INK,4)
		button("取 此 余 泽",x+22,531,242,58,legacy_pick.bind(i+1),1,true,24)
	button("不取余泽 · 直接入世",402,674,384,58,legacy_pick.bind(0),2,true,24)
	button("改 身 世",363,757,217,54,go.bind("birth"),2,true,22)
	button("回到卷首",690,757,217,54,go.bind("title"),2,true,22)
	label("前世余泽只在此世开局时取一次；不影响功德与难度。",200,839,21,MUTED,880)

func legacy_pick(i: int):
	legacy_choice=i
	if not profile.saves[era].is_empty():go("overwrite")
	else:enter()

func needle():
	return .5+.5*sin(age*2.6)
func gather():
	if screen!="harvest" or locked>0 or s.raw_herbs:return
	var ok=abs(needle()-.5)<.145
	if attempts>=3:start_herb();return
	attempts+=1
	if ok:harvested+=1
	flash="采入一株" if ok else "错过火候"
	locked=.32
	if attempts==3:
		s.raw_herbs=harvested
		flash="扑了个空，没采到药材。" if not harvested else ""
		log_entry("采得药草 %d 株。"%harvested if harvested else "错过火候，空手而回。")
		travel()
func harvest():
	bg("scenes",0,.12)
	frame(Rect2(151,475,978,400))
	label("溪畔采药",180,536,43,TEAL,920,brush)
	if attempts<3:
		label("指针进入青色区域时，按空格或点击采摘。",200,603,25,INK,880)
		box(Rect2(258,654,764,24),EDGE);box(Rect2(531,654,218,24),Color("47a584"))
		draw_circle(Vector2(258+764*needle(),666),16,RED)
		label("第 %d / 3 次　　已得 %d 株　　%s"%[attempts+1,harvested,flash],258,720,24,MUTED,764)
	elif s.raw_herbs:
		label("新鲜药草 %d 株　·　收篓可带走，回来再处置"%s.raw_herbs,186,600,25,TEAL,902)
		button("卖药 · %d 文"%(4*s.raw_herbs),207,652,264,66,rules.pick_herbs.bind(self,"sell"),0,true,22)
		button("制金疮药一包",505,652,264,66,rules.pick_herbs.bind(self,"make"),0,true,22)
		button("赠药 · 需两株",803,652,264,66,rules.pick_herbs.bind(self,"gift"),0,s.raw_herbs>=2 and not s.mercy,22)
	else:
		label(flash,200,645,30,TEAL,880)
	button("收篓回图" if source_map else "收 篓",314,766,238,66,leave_area,2)
	button("再试一次" if attempts==3 else "采 摘",716,766,238,66,gather,1,not s.raw_herbs)
func location():
	var a=T.ERAS[era]
	bg("region" if screen in ["group","inn"] else "scenes",{"inn":0,"school":2,"seer":3,"people":1,"journal":0,"group":1}[screen],.34)
	var title_name={"inn":("药摊补给" if era==0 else "茶肆补给"),"school":a.place,"seer":"问灵","people":"人物小传","journal":"江湖行记","group":"结伴同行"}[screen]
	scroll(title_name)
	if screen=="journal":
		journal_tabs()
	else:
		var ix={"inn":5,"school":3,"seer":6,"people":s.skin,"group":2}[screen]
		face(ix,209,230,226)
		label({"inn":a.speaker,"school":a.sage,"seer":"白眉客","people":s.hero,"group":a.friend}[screen],166,514,37,TEAL,307,brush)
		label("钱囊　%d 文"%s.coin,188,595,24,MUTED,272)
		label(clock_label(),188,647,24,MUTED,272)
		match screen:
			"people":
				label(T.ORIGINS[s.origin][0]+"   /   "+("灵根 "+T.ROOTS[s.root][0] if s.reveal else "灵根未显"),508,236,31,RED)
				var p=power()
				label("气血 %d　内力 %d　"%[p[0],p[1]]+ways.preview(s,p),505,315,20,TEAL,547)
				for i in 4:label(T.STATS[i]+"   "+str(s.stats[i]),509+(i%2)*263,390+int(i/2)*60,26,INK)
				label("修为 "+str(s.xp)+"　·　已学武功 "+str(s.known.size())+" 门",510,524,25,MUTED)
				label("携带　"+(a.relic if s.stage>0 else "旧布包"),510,581,25,MUTED)
				label("同行　"+(a.friend if s.friend else "孤身一人"),510,636,25,MUTED)
				button("武学配招",503,690,253,54,book.bind("people"))
			"inn":
				para("这里有几样常备药。出门前多备一份，危急时好周转。",501,240,526,25)
				for i in 4:
					var txt=["金疮药   气血 +60","养气散   内力 +40","九花丸   气血内力全满","疾风露   抢得先手"][i]
					var cost_i=[12,10,38,20][i]
					label(txt,501,359+90*i,22,INK)
					label("×"+str(s.items[i]),775,359+90*i,22,MUTED)
					button("购入 %d 文"%cost_i,861,331+90*i,175,57,buy.bind(i,cost_i),0,true,23)
			"group":
				para(a.allyline,501,240,530,27)
				para(rules.crew(self),501,398,520,23,TEAL,3)
				label("好感 %d　·　车钱按两人算"%aff0("zhouxiaozhou"),506,527,21,MUTED,515)
				button("暂别同伴" if s.friend else "邀他入队",512,574,362,66,join_party,1,rules.party_ok(self))
				if s.friend:
					button("查看同行装备",512,652,173,56,companion_gear,2,true,21)
					if not s.get("bond",0):button("闲话同行",694,652,180,56,bond_talk,2,true,21)
					elif int(s.get("bond2",0))==0 and int(s.stage)>=1:button("再话同行",694,652,180,56,bond2_talk,2,true,21)
					else:label("同行信物已得 · 开场行动条 +20%、力道 +4",512,721,20,TEAL,516)
			"seer":
				para("心静下来，听听身边流水。你听见的，可只有水声？",504,247,529,28)
				if s.reveal:
					para(["灵息不显。凭筋骨和心性，也能走出一条路；此后招式熟练积累更快。","五行之气相随：五气引伤害与回气更强，需另习招式。","水气澄澈如镜：内力更厚，听潮诀回复 +25%；仍须到师门求教。"][s.root],501,405,526,27,TEAL)
					label("下次交手前可在武学中配置招式。",501,575,22,MUTED)
				elif int(s.stage)<1:
					para("灵根尚未显形。江湖路远，先历过第一场试炼，再回来问灵。",501,405,526,27,TEAL)
				else:button("静心感应　·　一时辰",506,463,448,70,divine,1)
			"school":
				para(["石上有人刻下五个小圆，最后一笔，恰好与掌心暗合。","账页下面压着一张掌谱。墨痕分明已干，凑近却能听见浪声。","陈师父把木桩让给了你。练这一腿，先得沉下腰来。"][era],503,228,528,25)
				var teach=teaching()
				var can_lesson:bool = int(s.get("lesson_day",-1)) != day(int(s.tick))
				button("请教"+T.SKILLS[teach].name if can_lesson else "今日已得真传",506,376,414,60,study,0,can_lesson)
				label("静修一次，力道 +1，修为 +1",509,505,25,INK)
				label("花费一个时辰，最多三次。",508,557,21,MUTED)
				button("潜心静修　%d / 3"%s.focus,506,615,414,59,train,1,s.focus<3)
	button("回到当地" if s.at_stop!="" else "回 到 镇 上",509,783,262,61,go.bind("world"),2)
func teaching():
	for k in [10,1,2,4,8,9,11,12,5,6,7]:
		if k not in s.known and ART_RANK[k]<=level():return k
	return -1
func study():
	if screen!="school" or s.master.is_empty():return
	if int(s.lesson_day)==day(s.tick):return
	var k=teaching()
	if k<0:message("此阶招式已尽授。可去听雨堂办差晋阶。");return
	learn(k);s.lesson=1;s.lesson_day=day(s.tick);s.xp+=1
	discipline.gain(s,0,1)
	discipline.school_feedback="今日传你"+T.SKILLS[k].name+"。师父亲授不扣贡献，每日可请益一次。"
	log_entry("得授"+T.SKILLS[k].name+"，招式已入册。");travel()
func train():
	if s.focus>=3:return
	s.stats[0]+=1;s.focus+=1;s.xp+=1
	discipline.gain(s,0,1)
	log_entry("用功一时辰，力道 +1。");travel();message("力道 +1　修为 +1")
func divine():
	if s.reveal:return
	if int(s.stage)<1:
		message("灵根未显。先历过第一场江湖试炼，再回来问灵。")
		return
	s.reveal=1
	var outcome:int=CC.root_outcome(int(s.root),int(s.fate),era,int(s.origin))
	if outcome!=int(s.root):
		s.root=outcome
		log_entry("问灵只辨根骨，仍需拜师学艺。")
	s.stats[3]+=1;log_entry("问灵有感，悟性 +1。");travel()
func buy(id,c):
	if s.coin<c:message("钱囊不足。去溪畔采药可换取钱文。");return
	s.coin-=c;s.items[id]+=1;save();message("购入一份，余 %d 文"%s.coin)
func companion_gear():
	book("group")
	wardrobe()
	select_actor(1)
func join_party():
	if not rules.party_ok(self):return
	if not s.friend and (screen!="group" or site not in ["dock","huaishui"]):return
	s.friend=1-s.friend
	if not s.friend:s.ally_blade=0
	log_entry(T.ERAS[era].friend+("与你结伴。" if s.friend else "暂时离队。"));travel()
	message("同伴已入队" if s.friend else "暂别同伴")

func bond_talk():
	if not s.friend or int(s.get("bond",0)): return
	var b: Array = T.BONDS[era]
	s.bond=1
	save()
	log_entry("与"+T.ERAS[era].friend+"闲话一场，收下同行信物。")
	converse([[2,T.ERAS[era].friend,b[0]],[s.skin,s.hero,b[1]],[s.skin,s.hero,"（你收下了这份同行信物：开场行动条 +20%，同行力道 +4。）"]],"world",1)

func bond2_talk():
	if not s.friend or not int(s.get("bond",0)) or int(s.get("bond2",0)) or int(s.stage)<1: return
	var d: Dictionary = SE.BONDS2[era]
	s.bond2=1
	s.stats[int(d.stat)]+=int(d.value)
	discipline.gain(s,0,int(d.practice))
	log_entry(d.log)
	save()
	var lines:Array=[]
	for ln in d.lines:
		if ln[0]=="ally": lines.append([2,T.ERAS[era].friend,ln[1]])
		else: lines.append([s.skin,s.hero,ln[1]])
	converse(lines,"world",1)


var rollback=[]
var last_meds=[]
var item_from=-1
func swap_med(j):
	if item_from<0:item_from=j;return
	var a=s.meds[j];s.meds[j]=s.meds[item_from];s.meds[item_from]=a;item_from=-1
func book(from):
	before=from
	active=-1
	rollback=s.slots.duplicate()
	prior_bag=s.bag.duplicate()
	old_outfit=[s.look,s.ally_blade,s.equipped]
	last_meds=s.meds.duplicate();item_from=-1
	go("skills")
func assign(j):
	if active<0:
		if s.slots[j]!=-1:active=s.slots[j]
		else:message("请先在上方选择已学武功")
		return
	if active >= T.SKILLS.size() or not active in s.known:
		message("尚未习得这门武功。可到师门请益或在传功阁兑换。")
		return
	var prev=s.slots.find(active)
	if prev>=0:s.slots[prev]=s.slots[j]
	s.slots[j]=active;active=-1
func clear_slot():
	if active<0:message("请先点选要卸下的武功");return
	var j=s.slots.find(active)
	if j>=0:s.slots[j]=-1
	active=-1
func cancel_book():
	s.slots=rollback.duplicate()
	s.bag=prior_bag.duplicate()
	s.look=old_outfit[0];s.ally_blade=old_outfit[1];s.equipped=old_outfit[2]
	s.meds=last_meds.duplicate()
	close_book()
func done_book():
	if save():close_book()
func close_book():
	if before=="battle" and is_instance_valid(fight):
		fight.slots=s.slots.duplicate()
		fight.med_order=s.meds.duplicate()
		fight.show()
		fight.set_process(true)
		fight.set_process_input(true)
	go(before)
func skills():
	bg("scenes",2,.36)
	scroll("武学卷",Rect2(86,53,1108,852))
	if before!="battle":button("人物换装",950,93,175,49,wardrobe,0,true,23)
	label("背包   "+BLADES[blade()],145,184,24,TEAL,203)
	if before=="battle":
		label("战斗中不能换兵器。回镇后在铁匠铺购置，按 K 装备。",368,184,22,MUTED,736)
	else:
		label("装备",357,184,21,MUTED,100)
		for i in 5:
			button(BLADES[i],465+i*139,162,132,43,borrow.bind(i),1 if i==blade() else 2,owned(i),21)
	for j in T.SKILLS.size():
		var col_j := j%3
		var row_j := int(j/3.0)
		var x:=148+col_j*338
		var y:=216+row_j*62
		var a=T.SKILLS[j]
		var known:bool = j in s.known
		var mt: int = mini(8,int(s.mastery[j])) if j < s.mastery.size() else 0
		button("",x,y,324,56,func():active=j,1 if active==j else (0 if known else 3),true,20)
		draw_circle(Vector2(x+30,y+28),17,Color("0a1e20") if known else Color("716954"))
		draw_arc(Vector2(x+30,y+28),17,0,TAU,28,Color("e5be75") if known else Color("a0947c"),1.6,true)
		label(a.short,x+15,y+28,22,Color("f0dca8") if known else Color("b0a68e"),30)
		label(a.name,x+54,y+18,23,LIGHT if known else MUTED,152,font,HORIZONTAL_ALIGNMENT_LEFT)
		label(a.get("kind","")+" · 内力 "+str(a.cost),x+54,y+43,16,GOLD if known else MUTED,158,font,HORIZONTAL_ALIGNMENT_LEFT)
		if known:
			var tier_name:String=["初识","熟练","精通"][2 if mt>=8 else (1 if mt>=3 else 0)]
			label("熟练 %d/8" % mt,x+207,y+18,17,Color("a9f0da"),106,font,HORIZONTAL_ALIGNMENT_LEFT)
			label(tier_name+" · "+("第%d格"%int(s.slots.find(j)+1) if j in s.slots else "未装配"),x+201,y+43,15,GOLD if j in s.slots else Color("d1c19c"),112,font,HORIZONTAL_ALIGNMENT_LEFT)
		else:
			label("未 习 得",x+207,y+18,18,MUTED,104,font,HORIZONTAL_ALIGNMENT_LEFT)
			label("北宋专属" if j==13 else "请教师门",x+207,y+43,15,MUTED,106,font,HORIZONTAL_ALIGNMENT_LEFT)
	label("点两件药品换位" if item_from<0 else "再点一件换位",164,539,20,RED)
	for j in 4:
		var m=s.meds[j]
		button("QWER"[j]+"  "+["金疮药","养气散","九花丸","疾风露"][m]+" ×"+str(s.items[m]),336+193*j,548,185,43,swap_med.bind(j),1 if item_from==j else 2,true,19)
	for j in 8:
		var x=164+j*122
		var k=s.slots[j]
		button(T.SKILLS[k].short if k>=0 else "·",x,604,101,82,assign.bind(j),1 if k==active and k>=0 else 0 if k>=0 else 3,true,34)
		label(str(j+1),x+9,617,17,GOLD if k>=0 else EDGE,18,ui)
	var dline := "先点一张武学卡看说明，再点下方数字格换招；战斗中按 K 可重新配招。"
	if active>=0 and active<T.SKILLS.size():
		var ad=T.SKILLS[active]
		var an:int=mini(8,int(s.mastery[active])) if active<s.mastery.size() else 0
		dline = ad.name+"　"+str(ad.desc)+"　·　熟练度 "+str(an)+"/8（"+["初识","熟练","精通"][2 if an>=8 else (1 if an>=3 else 0)]+"）"
	label(dline,165,707,20,INK if active>=0 else MUTED,950,font,HORIZONTAL_ALIGNMENT_LEFT)
	label("青霜剑：流光剑额外迟滞；照霞剑：流光剑伤害 +20%。",165,734,18,TEAL,950,font,HORIZONTAL_ALIGNMENT_LEFT)
	button("撤 销",196,765,211,59,cancel_book,2)
	button("卸下所选",535,765,211,59,clear_slot,3)
	button("确定配招",869,765,211,59,done_book,1)
	label("已学 %d / %d　·　熟练度靠实战出手积累；熟练/精通的招式会更有效。"%[s.known.size(),T.SKILLS.size()],165,839,18,MUTED,950,font,HORIZONTAL_ALIGNMENT_LEFT)
func event():
	if c1v()==10 and s.stage==2:
		go("choice")
		return
	if c1v()!=10 or s.stage not in [0,1]:return
	var a=T.ERAS[era]
	boss=s.stage>0
	if int(s.stage)==1 and int(s.get("verdict",0))==0:
		go("field")
		return
	if not boss:
		var first=[[s.skin,s.hero,a.hook],[7,a.enemy,a.threat]]
		if era==1 and c1v()==10:
			first.push_front([s.skin,s.hero,"郁记走的是水路。江六却拿一张干透的渡票去抵酒钱。另一批粮食，走的会不会是陆路？"])
		converse(first,"prep",0)
	else:
		var wait:=maxi(0,4-int(s.tick)%6)
		if wait>0:
			s.tick+=wait
			log_entry("入夜，抵达"+a.dungeon+"。")
			save()
		var lines:Array=[]
		if advantage():lines.append([s.skin,s.hero,a.secret])
		var vv:=int(s.get("verdict",0))
		if vv>0 and vv<=SE.FIELDS2[era].options.size():
			lines.append_array(SE.FIELDS2[era].options[vv-1].get("reply",[]).duplicate(true))
		lines.append_array(SE.ERAS_ADD[era].get("boss_lead",[]).duplicate(true))
		if era==1 and c1v()==10:
			var reply={"lights":"十七户的工钱一文没少。后山这批粮，你也该还了。","report":"郁记的水账判了。你那本陆路的账，今晚也该摊开了。","rob":"水路在我手里。你还想借后山的车队把粮搬空？","deal":"那晚我拿钱换了阿牛出来。这一回，你要拿什么换全镇人的口粮？"}
			lines.append([s.skin,s.hero,reply.get(s.get("c1end",""),"那条船还有一半的账没算。")])
		lines.append([8,a.chief,a.final])
		converse(lines,"prep",3)
func advantage():
	return (era==0 and s.root>0) or (era==1 and s.friend==1) or (era==2 and (s.origin==1 or s.lesson==1))
func prepare():
	var a=T.ERAS[era]
	bg("scenes",3 if boss else 0,.28)
	scroll("临 阵",Rect2(147,119,986,729))
	var p=power()
	face(s.skin,255,300,152)
	face(8 if boss else 7,874,300,152)
	label(s.hero,197,497,33,INK,270)
	label(a.chief if boss else a.enemy,817,497,33,INK,270)
	label("同行  "+(a.friend if s.friend else "无"),201,547,22,MUTED,265)
	label("对方有人助拳" if boss and not advantage() else "对方独自应战",825,547,22,MUTED,259)
	label("对 阵",469,355,48,RED,342,brush)
	label("气血 %d   内力 %d"%[p[0],p[1]],434,434,23,TEAL,412)
	label(ways.preview(s,p),427,479,21,TEAL,426)
	label("背包  "+BLADES[blade()]+"　·　可在武学卷更换已购兵器。行动条满后，按 1 至 8 出招。",201,638,23,MUTED,878)
	button("返回山河图" if source_map else "先回镇上",219,715,219,65,leave_area,2)
	button("调整武学",531,715,219,65,book.bind("prep"))
	button("入 阵",842,715,219,65,combat,1)
func spar():
	if screen != "school" or s.master.is_empty():
		return
	sparring = true
	combat()
func combat():
	if screen=="battle":return
	if outing=="" and not sparring and screen!="prep":return
	var p=power()
	var a=T.ERAS[era]
	var enemies=[a.enemy]
	if sparring:
		enemies = [a.sage]
	elif boss:
		enemies=[a.chief]
		if not advantage():enemies.append(a.foe)
	if outing!="":enemies=enemies_out.duplicate()
	var at=preload("res://art/courtyard.png")
	if outing in ["wild","patrol","order","gorge_cat","gorge_cart","rice_gate","lamp_raid","county_raid"] and road_return!="orders":
		at=preload("res://art/grove.png")
	var cfg={"era":era,"hero":s.hero,"blade":blade(),"look":s.look,"ally_blade":s.ally_blade,"sparring":sparring,"skin":s.skin,"hp":p[0],"mp":p[1],"max_hp":p[0],"max_mp":p[1],"atk":p[2],"spd":p[3],"ally":a.friend if s.friend and not sparring else "","foes":enemies,"boss":boss and not sparring and outing=="","faces":images["faces"],"partner_face":3 if sparring else (8 if boss else 7),"meds":s.meds.duplicate(),"slots":s.slots.duplicate(),"items":s.items.duplicate(),"skills":T.SKILLS,"root":int(s.root),"branches":s.get("branches",[]).duplicate(),"mastery":s.get("mastery",[]).duplicate(),"bond":int(s.get("bond",0)),"font":font,"ui":ui,"bg":at}
	if outing!="":
		cfg.ally="" if outing=="peer" else cfg.ally
		cfg.road=outing
		cfg.foe_style=5 if outing=="peer" else 3
		cfg.foe_hp={"wild":65,"patrol":74,"order":98,"peer":128,"gorge_cat":126,"gorge_cart":78,"rice_gate":88,"lamp_raid":82,"county_raid":96}[outing]
		if s.gorge==6 and outing in ["wild","patrol"]:
			if s.g_end==1:cfg.road_boost=.10
			elif s.g_end==2 and (enemies.has("猛虎") or enemies.has("山狼")):cfg.road_boost=.20
		cfg.foe_power=14 if outing=="wild" else 16
		if enemies.size()==1:cfg.foe_pos=Vector2(325,592)
		if enemies[0]=="卢掌印":cfg.foe_hp=150;cfg.foe_power=22
	if sparring:cfg.foe_style=5;cfg.foe_blade=1
	go("battle");tiptime=0;mouse_default_cursor_shape=Control.CURSOR_ARROW
	fight=load("res://battle.gd").new()
	add_child(fight)
	fight.finished.connect(after)
	fight.cue.connect(cue)
	fight.prompt.connect(sound_mark)
	fight.skill_used.connect(_on_skill_used)
	cfg.breath=int(s.get("breath",0))
	cfg.craft=s.craft.duplicate()
	ways.start_battle(self,cfg)
	set_score("battle")

func _on_skill_used(id: int) -> void:
	if id < 0 or id >= T.SKILLS.size():
		return
	if not s.has("mastery"):
		s["mastery"] = []
	while s.mastery.size() < T.SKILLS.size():
		s.mastery.append(0)
	var before := _skill_tier(id)
	s.mastery[id] = mini(8, int(s.mastery[id]) + (2 if int(s.root) == 0 and int(s.reveal) == 1 else 1))
	var after := _skill_tier(id)
	if after > before:
		log_entry(T.SKILLS[id].name + " 熟练度提升至「" + ["初识","熟练","精通"][after] + "」。")
	if is_instance_valid(fight):
		fight.mastery = s.mastery.duplicate()

func _skill_tier(id: int) -> int:
	if id < 0 or id >= T.SKILLS.size():
		return 0
	var n := int(s.mastery[id]) if id < s.get("mastery",[]).size() else 0
	return 2 if n >= 8 else (1 if n >= 3 else 0)
func after(win,hp_left,mp_left,items):
	# A fight can end in the frame that created its weapon materials.
	# Stop input immediately, keep the viewport alive until the renderer has flushed.
	var finished_fight=fight
	if not sparring and outing!="peer" and blade()!=0:
		s.harbor["wear"+str(blade())]=mini(12,county.wear(s,blade())+1)
	if win:
		for k in 4:s.craft[k]=mini(48,s.craft[k]+finished_fight.practice_count[k])
	fight=null
	finished_fight.hide()
	RenderingServer.frame_post_draw.connect(finished_fight.queue_free,CONNECT_ONE_SHOT)
	set_score("world")
	if outing!="":
		road_result(win,items)
		return
	if story_fight_key!="":
		var sk=story_fight_key
		story_fight_key=""
		if win:
			s.items=items.duplicate()
			s.xp+=1;s.tick=int(s.tick)+1;c1_tick()
			s["lf_won_"+str(sk)]=1
			log_entry(story_fight_log(sk))
			save()
			story_fight_won(sk)
		else:
			message("没打过……回镇上调整武学、备好药，再来。")
			leave_person()
		return
	if gate_fight:
		gate_fight=false
		if win:
			s.items=items.duplicate()
			if s.guard_duels==0:s.xp+=2
			s.guard_duels+=1
			s.tick+=1
			c1_tick()
			s["gate_result"]=""
			s.gate_pending=1
			log_entry("城门交手获胜，守门士兵倒地。")
			save()
			go("gate_in")
		else:
			s.wound=1
			travel()
			go("gate_lost")
		return
	if sparring:
		sparring = false
		go("school")
		if win:
			s.items = items.duplicate()
			var spar_today: int = day(int(s.tick))
			if int(s.get("spar_day",-1)) != spar_today:
				s.spar_day=spar_today
				s["spar_won"]=1
				s["lf_spar_won"]=1
				credit(5)
				discipline.gain(s,12,1)
				s.familiarity = mini(100,int(s.familiarity)+4)
				log_entry("师门切磋获胜，实战经验 +12，修为点 +1。")
				discipline.school_feedback = "这一场进退有度。经验 +12，修为点 +1，师门亲近 +4。"
			else:
				discipline.gain(s,3,0)
				log_entry("今日已受过师门指点，温习一场，实战经验 +3。")
				discipline.school_feedback = "今日的切磋奖赏已领过了。这场只算温习，实战经验 +3。"
		else:
			discipline.school_feedback = "先歇一歇，回头再来。此场未扣药品。"
		travel()
		return
	if not win:go("lost");return
	s.items=items.duplicate()
	var a=T.ERAS[era]
	s.xp+=2
	discipline.gain(s,20 if boss else 12,2 if boss else 1)
	s.coin+=55
	s.stage=2 if boss else 1
	log_entry("战胜%s，余气血 %d、内力 %d。"%[a.chief if boss else a.enemy,hp_left,mp_left])
	if not boss and not s.reveal:
		log_entry("掌心隐有气感。回镇上可往「问灵」处一探灵根。")
	s.tick+=1
	if boss:
		save()
		converse(SE.ERAS_ADD[era].get("boss_after",[]).duplicate(true),"choice",3)
	else:
		var lines:Array=[[7,a.enemy,"东西给你。你若真想问个明白，入夜便去"+a.dungeon+"。"]]
		lines.append_array(SE.ERAS_ADD[era].get("after_first",[]).duplicate(true))
		lines.append([s.skin,s.hero,a.hint])
		if s.friend:
			lines.append_array(SE.ERAS_ADD[era].get("ally_after",[]).duplicate(true))
		lines.append([s.skin,s.hero,SE.ERAS_ADD[era].get("after_line","")])
		message("实战经验 +12　修为 +1　钱文 +55　得「"+a.relic+"」")
		converse(lines,"second",0)
func lost():
	bg("scenes",3,.4)
	frame(Rect2(222,252,836,439))
	heading("胜败未定",336)
	label(SE.ERAS_ADD[era].get("lost_line","这一战没有消耗物品。"),250,419,27,INK,780)
	label("这一战没有消耗物品。先邀同伴、静修，或在下一次交手时及时用药。",250,477,24,MUTED,780)
	button("返回山河图" if source_map else "回镇准备",326,550,250,66,leave_area,2)
	button("重新挑战",703,550,250,66,go.bind("prep"),1)
func decision():
	var a=T.ERAS[era]
	bg("scenes",3,.35)
	scroll("去留之间",Rect2(168,129,944,705))
	para(a.choice,257,304,766,29,INK,4)
	button(a.a,253,475,774,76,settle_grain.bind(0),1)
	button(a.b,253,577,774,76,settle_grain.bind(1),0)
	label("这两条路都要有人担责。择定之后，仍可在镇上自由行走。",208,743,23,MUTED,864)
func finish(which):
	settle_grain(which)
func ending():
	var a=T.ERAS[era]
	bg("scenes",1,.28)
	frame(Rect2(132,145,1016,665))
	label(a.name+"  ·  "+a.title,182,221,48,TEAL,916,brush)
	label(s.hero+"　　"+s.result,187,316,30,RED,906)
	para(s.epilogue,233,407,817,27,INK,4)
	if era==1 and c1v()==10:label("云汀渡旧案　·　"+str(CH.ending_of(s).get("name","")),215,553,23,TEAL,850)
	label("此世功德 +%d　　功德结余 %d"%( [int(s.gift),profile.bank] ),180,594,30,TEAL,920)
	button("返回行录" if viewing_history else "回到卷首",268,677,274,65,leave_ending,2)
	button("再入一世",720,677,274,65,new_life,1)


func snap(file_name):
	tiptime=0
	tw=99.0
	if DisplayServer.get_name()=="headless":
		print("CHECK ",file_name," ",screen)
		return
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var picfile=path.get_base_dir().get_base_dir().path_join(file_name+".png")
	get_viewport().get_texture().get_image().save_png(picfile)
	print("CHECK ",file_name," ",screen)
func check_chijin():
	# The former player costume is now the North Song gate guard.
	profile.bank=9
	profile.saves[1]={}
	new_life(1)
	answer(1);answer(1);answer(1)
	choose_era();pick_era(1);check_enter()
	test_arrival()
	var progress=[s.hero,s.stage,s.xp,s.known.duplicate(),s.coin,s.slots.duplicate()]
	s.look=9
	if not save():push_error("legacy fixture");get_tree().quit(1);return
	profile=JSON.parse_string(FileAccess.get_file_as_string(path))
	resume(1,false)
	if s.look!=0 or progress!=[s.hero,s.stage,s.xp,s.known,s.coin,s.slots]:
		push_error("legacy guard conversion");get_tree().quit(1);return
	print("OLD_SAVE_OK")
	gate_combat()
	fight.set_process(false)
	var guard=fight.target
	if not guard.body.has_meta("spear") or fight.hero.body.has_meta("spear"):
		push_error("guard spear");get_tree().quit(1);return
	var seen=[]
	for i in 3:
		fight.hero.hp=fight.hero.cap
		fight._begin(guard,-1,fight.hero)
		var key=fight.form
		var expected="sweep" if key=="sweep" else "thrust"
		for tick in 240:
			fight._process(1./60.)
			if fight.impact:break
		var pose=guard.body.get_meta("technique")
		if not fight.impact or guard.body.get_meta("clip")!=expected or pose.grip_count!=2 or key in seen:
			push_error("guard "+key);get_tree().quit(1);return
		seen.append(key)
		await snap("守城兵_"+key)
		for tick in 180:
			if fight.phase!=fight.Phase.MOVE:break
			fight._process(1./60.)
	seen.sort()
	if seen!=["lift","pierce","sweep"]:push_error("guard actions");get_tree().quit(1);return
	print("CHIJIN_OK ",seen)
	get_tree().quit()

func test_click(x,y):
	var ev=InputEventMouseButton.new()
	ev.button_index=MOUSE_BUTTON_LEFT;ev.pressed=true;ev.position=Vector2(x,y)
	_gui_input(ev)

func check_slide():
	profile.bank=9
	profile.saves[1]={}
	await snap("01_卷首")
	test_click(110,510)
	if screen!="quiz":push_error("title start");get_tree().quit(1);return
	answer(1);answer(1);answer(1)
	change_skin(0)
	choose_era();pick_era(1);check_enter()
	test_arrival()
	at_place("dock");meet_local("zhouxiaozhou");local_act("net");meet_local("zhouxiaozhou");local_act("party");join_party();go("world")
	for save_change in [false,true]:
		await snap("04_镇上")
		var key=InputEventKey.new()
		key.keycode=KEY_K
		key.pressed=true
		_input(key)
		if screen!="skills":push_error("skills shortcut");get_tree().quit(1);return
		await snap("05_配招")
		test_click(1020,118)
		if screen!="wardrobe" or style_index()!=0:push_error("wardrobe");get_tree().quit(1);return
		await snap("06_换装")
		test_click(790,360)
		if style_index()!=1:push_error("try outfit");get_tree().quit(1);return
		await snap("07_试穿")
		if save_change:
			change_gear(1)
			for k in ["jian","slice","rise"]:
				test_click(827,705)
				pose_display(.974)
				var technique=mannequin.get_meta("technique")
				if mannequin.get_meta("stroke","")!=k or not mannequin.get_meta("drawn",false) or technique.grip_count!=1:
					push_error("mirror "+k);get_tree().quit(1);return
				await snap("试剑_"+k)
				pose_display(1.24)
				await RenderingServer.frame_post_draw
			change_gear(0)
			print("WARDROBE_ACTIONS_OK")

		test_click(871,811)
		if screen!="skills":push_error("back to skills");get_tree().quit(1);return
		await snap("08_返回配招")
		test_click(966 if save_change else 271,790)
		var expected=1 if save_change else 0
		if screen!="world" or s.look!=expected or JSON.parse_string(FileAccess.get_file_as_string(path)).saves[1].look!=expected:
			push_error("outfit save/cancel");get_tree().quit(1);return
	print("SHORTCUTS_OK")
	s.look=0
	event()
	if screen=="field":field_choose(0)
	while screen=="talk":talk_next()
	combat()
	fight.set_process(false)
	var player=fight.hero
	var ally=fight.team[1]
	var foe=fight.target
	if ally.hostile:push_error("missing ally");get_tree().quit(1);return
	for row in [[player,-1,0,"主角拳"],[ally,1,0,"同行掌"],[foe,-1,0,"敌人拳"],[foe,-1,1,"敌人剑"],[player,8,1,"主角剑"],[player,4,0,"腿法"]]:
		var fighter=row[0]
		fighter.gear=row[2]
		if row[1]==-1:
			fighter.school=row[2]
			fighter.bag=["fist" if row[2]==0 else "jian"]
		fight._begin(fighter,row[1],player if fighter.hostile else foe)
		var delta=[]
		var clip=""
		for tick in 101:
			fight.elapsed=tick*.01*fight.duration
			fight.clock+=.015
			fight._update_view()
			var pose=fighter.body.get_meta("clip")
			if pose in ["run","retreat","walk"] or abs(fighter.body.position.y)>.001:push_error("footwork "+str(pose));get_tree().quit(1);return
			delta.append(fighter.pos.distance_to(fighter.home))
			if tick==48:clip=pose
			if row[3] in ["主角拳","敌人拳"] and tick in [15,48,85]:await snap(row[3]+str(tick))
		if delta[48]<20 or delta[0]>.01 or delta[100]>.01 or abs(delta[15]-delta[85])>.01 or abs(delta[15]-.5*delta[48])>.01 or clip in ["idle","ready"]:push_error("slide "+row[3]+" "+clip);get_tree().quit(1);return
		print("SLIDE_OK ",row[3]," ",clip," ",delta[15]," ",delta[48]," ",delta[85]," ",delta[100])
	print("ALL_SLIDES_OK")
	get_tree().quit()

# ===================== 乡里 · 好感 · 对话 · 委托 =====================
func aff0(id):
	return int(s.get("aff",{}).get(id,int(REL.npc(id).init)))
func aff_tier(v):
	if v<0:return "仇视"
	if v<20:return "陌生"
	if v<40:return "相识"
	if v<60:return "熟络"
	if v<80:return "知交"
	return "生死之交"
func lflag(f):
	return int(s.get("lf_"+str(f),0))==1
func portrait(id,emo=""):
	var key=str(id)+("_"+str(emo) if str(emo)!="" else "")
	if not ptex.has(key):
		var p="res://art/p_"+key+".png"
		if not ResourceLoader.exists(p):p="res://art/p_"+str(id)+".png"
		ptex[key]=load(p)
	return ptex[key]
func face_crop(t,r):
	draw_texture_rect_region(t,r,Rect2(t.get_size().x*0.22,t.get_size().y*0.05,t.get_size().x*0.56,t.get_size().y*0.55))
func select_quest(i):
	quest_sel=clampi(i,0,REL.QUESTS.size()-1)
# 所在地决定谁能见到、能谈什么，以及在哪里交差。
const STREETS={
	"tea":["老冯茶肆","village",-1,"炉上的水刚滚。掌柜把几只茶盏倒扣在案头，抬头朝你点了点头。"],
	"dock":["渡口石阶","village",-1,"两条舢板挤在桥脚。岸边晒着新补的渔网，石阶上还留着昨夜的水印。"],
	"hall":["听雨楼","scenes",2,"风从檐下穿过去，竹帘轻响。院里有人练剑，廊下摆着一排晒药的竹匾。"],
	"gate":["云汀城门","gate_close",-1,"守兵立在门洞下，时不时回头望向巡检司。"],
	"jail":["巡检司","gate_close",-1,"铁锁碰在木栅上。值守的差役收下探视帖子，往里让开了半步。"],
	"bank":["芦苇滩","spot_huaishui",-1,"河风吹开芦花，浅滩上露出一道拖痕。"]
}
var site="dock"
var local_person=""
func at_place(id):
	if s.get("at_stop","")!="" and id!=s.at_stop:
		county.return_home(self)
		return
	if era!=1:return
	if SONG_SPOTS.has(id):
		spot_show(id)
		return
	if not STREETS.has(id):return
	site=id
	go("story")
func place_title():
	return str(STREETS[site][0]) if STREETS.has(site) else str(SONG_SPOTS[site].name)
func village_closeup(where):
	var tx=images.village
	var sz=tx.get_size()
	var pos=Vector2(0,.13) if where=="tea" else Vector2(.39,.21)
	draw_texture_rect_region(tx,Rect2(0,0,W,H),Rect2(pos*sz,.61*sz))
	box(Rect2(0,0,W,H),Color(.03,.068,.06,.10))
func place_bg():
	if site in ["tea","dock"]:village_closeup(site)
	elif STREETS.has(site):bg(STREETS[site][1],STREETS[site][2],.10)
	else:bg(SONG_SPOTS[site].tex,-1,.10)
func residents():
	var c=c1v()
	var here=[]
	var jailed=c in range(1,10) or s.get("c1end","")=="rob"
	var boat="huaishui" if c in range(4,8) or (c in [8,9] and not has_clue("siyan")) else "dock"
	var liu="huaishui" if c in range(4,10) else "hall"
	match site:
		"tea":here=["laofeng"]
		"dock":
			if boat=="dock":here.append("zhouxiaozhou")
			here.append("xiaoliu")
			if not jailed:here.append("aniu")
		"hall":here=["chenmochi","shenqinghe","guchangfeng"]
		"gate":here=["guard"]
		"sizhou":
			if c==4:here.append("xinglao")
		"bianjing":
			if c==6 or side_ready(2) or c==10:here.append("qian")
		"hongqiao":
			if c==7:here.append("yuguan")
		"huaishui":
			if boat=="huaishui":here.append("zhouxiaozhou")
	if liu==site:here.append("liusanniang")
	if jailed and site==("sizhou" if s.get("aniu_jailed",0) else "jail"):here.append("aniu")
	return here
func local_quest(id):
	for q in REL.QUESTS:
		if q.giver==id:return q
	return {}
func nearby_topics(id):
	var c=c1v()
	var out=[]
	match id:
		"zhouxiaozhou":
			if c==0:out.append(["听他说沉船那夜的事","intro"])
			if int(s.get("net_day",0))!=day(s.tick):out.append(["帮周家补网 · 一格","net"])
			if site=="huaishui" and not has_clue("siyan"):out.append(["问白漆船走私的货","hs"])
		"laofeng":
			if quest_st("q_paotui")==1 and not lflag("word_delivered"):out.append(["替小六捎个口信","deliver"])
			if c==1 and not has_clue("gou"):out.append(["打听那夜的狗叫声","f_wen"])
		"xiaoliu":
			if c==1 and not has_clue("aniu"):out.append(["问他见过哪条船","x_wen"])
		"aniu":
			if c in range(1,10):out.append(["隔着栅栏问话","cell"])
		"guard":
			if c==1 and not has_clue("xunhe") and not rules.new_watch(s):out.append(["打听巡河的小李","g_wen"])
			out.append(["闯城门　·　挑战枪兵","pass"])
		"chenmochi":
			if c==3:out.append(["请他查验残舱证物","chen"])
		"xinglao":
			if c==4:out.append(["问两道白漆的船","xz"])
		"qian":
			if c==6:out.append(["出示盐引，核对账尾","jj"])
		"yuguan":out.append(["问郁记的账","hq"])
	var n=SIDE_PEOPLE.find(id)
	if n>=0 and side_ready(n):out.append([["问阿牛的伤布","去岸边辨认灯号","追问那张领钱票"][n],"side"])
	if c==10 and (n>=0 or id=="aniu"):out.append(["问问近来过得怎样","home"])
	if id=="guchangfeng" and s.master!="":out.append(["向师兄讨教剑法","peer"])
	if REL.npc(id).id==id and not (id=="aniu" and c>0):out.append(["细谈","chat"])
	if id=="zhouxiaozhou" and site in ["dock","huaishui"]:out.append(["结伴同行" if not s.friend else "同行安排","party"])
	lantern.topics(self,id,out)
	delivery.topics(self,id,out)
	if id=="laofeng" and site=="tea" and s.rice==6 and s.bowl==0:out.push_front(["第七只碗 · 桥头来信","bowl"])
	if id=="laofeng" and site=="tea":out.append([gorge.tea_name(s),"tiger"])
	if s.gorge>=5 and id in ["xiaoliu","guard"]:out.append(["借虎过关 · "+("渡口传言" if id=="xiaoliu" else "问过路钱"),"witness"])
	var q=local_quest(id)
	if not q.is_empty() and quest_st(q.id)<2:
		out.append([("问委托" if quest_st(q.id)==0 else "交差" if quest_ready(q) else "再问委托")+"　·　"+q.name,"job"])
	return out
func site_services():
	var out=[]
	var c=c1v()
	match site:
		"gate":
			if rules.new_watch(s):
				if c==1 and not has_clue("xunhe"):out.append(["茶贩 · 问小李","watch"])
		"tea":out=[["茶食补给","inn"],["买酒备药","shop_chasi"]]
		"hall":out=[["入堂习武","school"]]
		"bank":
			if c==2:out.append(["搜查残船","tan"])
			if c in [8,9]:out.append(["滩头交账","finale"])
		"sizhou":
			if c>=4:out.append(["泗州当铺","shop_dangpu"])
		"shuizhai":
			if c==5:
				if lflag("won_sizhai") or int(s.tick)%6>=4:out.append(["登上栈桥","sz"])
				else:out.append(["等到申时","dusk"])
		"bianjing":
			if c>0 and not has_clue("shiju"):out.append(["茶楼听闻","shiju"])
		"danei":
			if c>0:out.append(["宫墙远望","dn"])
		"guta":
			if c>0:out.append(["塔下听闻","gt"])
	return out
func here_now():
	return screen in ["story","spot"] and era==1
func meet_local(id):
	if not here_now() or id not in residents() or nearby_topics(id).is_empty():return
	local_person=id
	go("meet")
func leave_person():
	if STREETS.has(site):go("story")
	else:go("spot")
func local_act(key):
	if screen!="meet" or local_person not in residents():return
	var ok=false
	for pair in nearby_topics(local_person):
		if pair[1]==key:ok=true
	if not ok:return
	match key:
		"side":side_visit(SIDE_PEOPLE.find(local_person))
		"home":visit_home((["aniu"]+SIDE_PEOPLE).find(local_person))
		"pass":gate_talk()
		"peer":peer_duel()
		"bowl":bowl_story.enter(self)
		"lantern":lantern.enter(self)
		"waterpost":delivery.start(self,true)
		"rice":delivery.start(self)
		"tiger":gorge.tea(self)
		"witness":gorge.witness(self)
		"net":rules.help_crew(self)
		"party":go("group")
		"chat":chat_open(local_person)
		"deliver":sd_open("f_wen_message")
		"job":
			quest_sel=REL.QUESTS.find(local_quest(local_person))
			go("job")
		_:story_do(key)
func site_act(key):
	if not here_now():return
	for pair in site_services():
		if pair[1]==key:
			if key=="watch":rules.witness(self)
			elif key=="inn":ways.open(self)
			elif key=="school":go(key)
			else:story_do(key)
			return
func draw_portrait(id,r):
	var pt=get_portrait(id)
	box(r.grow(5),INK)
	border(r.grow(3),GOLD,2)
	if id=="guard":draw_texture_rect(pt,r,false)
	else:face_sq(pt,r)
func meet_view():
	place_bg()
	var who=rules.guard(s) if local_person=="guard" else CH.SPEAKERS[local_person].name
	var actions=nearby_topics(local_person)
	var y=809-actions.size()*66
	frame(Rect2(86,y-108,1108,1006-y))
	draw_portrait(local_person,Rect2(132,y-64,184,184))
	label(who,362,y-58,35,RED,330,brush,HORIZONTAL_ALIGNMENT_LEFT)
	label("人已换防。有话去问门边茶贩。" if local_person=="guard" and rules.new_watch(s) else FirstDay.greeting(self,local_person),545,y-58,22,MUTED,579,font,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in actions.size():
		button(actions[i][0],362,y+i*66,770,56,local_act.bind(actions[i][1]),0 if i else 1,true,24)
	button("先告辞",1028,37,196,56,leave_person,2,true,22)
func site_hint():
	if c1v()==10:return "此案已结。行记中可查旧事，回镇还可继续游历。"
	if c1v()==5 and site=="shuizhai":return "申、酉时守卫换班。若有哑伯接应，登桥时可以打灯号。"
	return c1_hint()
func story_hub():
	place_bg()
	frame(Rect2(35,30,525,79),false)
	label("北宋　·　"+place_title(),59,69,31,LIGHT,478,brush,HORIZONTAL_ALIGNMENT_LEFT)
	if not STREETS.has(site):button("山河图",823,39,176,58,go.bind("map"),0,true,22)
	button("返程" if s.at_stop!="" else "回到镇上",1020,39,207,58,county.return_home.bind(self),2,true,22)
	var folks=residents()
	for i in folks.size():
		var id=folks[i]
		var x=640+(i-(folks.size()-1)*.5)*254
		var y=385+(-36 if i%2 else 16)
		var actions=nearby_topics(id)
		var important=not actions.is_empty() and actions[0][1] not in ["chat","pass"]
		var over=false
		if not actions.is_empty():over=hot(Rect2(x-99,y-131,198,226),meet_local.bind(id))
		if over:y-=8
		draw_portrait(id,Rect2(x-72,y-117,144,144))
		var r=Rect2(x-95,y+21,190,59)
		box(r.grow(3),INK)
		box(r,RED if important else TEAL.lightened(.12) if over else DARK)
		border(r.grow(-3),GOLD)
		label(rules.guard(s) if id=="guard" else CH.SPEAKERS[id].name,x-86,y+51,27,LIGHT,172,brush)
		if important:
			draw_circle(Vector2(x+80,y-111),18,GOLD)
			label("!",x+61,y-112,27,RED,38,ui)
	var acts=site_services()
	county.street_button(self)
	for i in acts.size():
		button(acts[i][0],498+(i-(acts.size()-1)*.5)*316,560,284,60,site_act.bind(acts[i][1]),1 if acts[i][1] in ["tan","finale","sz"] else 0,true,24)
	frame(Rect2(47,662,1186,248))
	var desc=STREETS[site][3] if STREETS.has(site) else SONG_SPOTS[site].desc
	para(desc,90,714,1096,25,INK,2)
	seg(Vector2(90,790),Vector2(1189,790),EDGE)
	label(site_hint(),90,845,23,TEAL,770,font,HORIZONTAL_ALIGNMENT_LEFT)
	label(clock_label(),880,845,22,RED,308)


func chat_open(id):
	if screen!="meet" or id!=local_person or id not in residents() or REL.npc(id).id!=id:return
	if era==1 and id=="aniu" and c1v()>0:
		if c1v()==10:visit_home(0)
		else:story_do("cell")
		return
	chat_npc=str(id)
	chat_enter(REL.first_node(chat_npc,s))
	go("chat")
func chat_enter(nid):
	hits.clear()
	chat_node=str(nid)
	chat_pick_mode=false
	tw=0.0
	if chat_node=="":return
	var nd:Dictionary=REL.NODES[chat_node]
	if nd.has("fx"):chat_apply(nd.fx)
func chat_next():
	if chat_pick_mode:return
	if screen!="chat" or chat_node=="":return
	var nd:Dictionary=REL.NODES[chat_node]
	if tw*TWSPD<float(str(nd.t).length()):
		tw=99.0
		return
	if nd.has("choices") and nd.choices.size()>0:
		chat_pick_mode=true
		return
	var nx=str(nd.get("next",""))
	if nx=="":leave_person();return
	chat_enter(nx)
func req_ok(req):
	if req==null or req.is_empty():return true
	if req.has("attr"):
		for k in req.attr:
			if int(s.stats[{"str":0,"root":1,"body":2,"wit":3}[str(k)]])<int(req.attr[k]):return false
	if req.has("coin") and int(s.coin)<int(req.coin):return false
	if req.has("aff"):
		for k in req.aff:
			if aff0(str(k))<int(req.aff[k]):return false
	if req.has("flag") and not lflag(req.flag):return false
	if req.has("notflag") and lflag(req.notflag):return false
	if req.has("item"):
		if int(s.items[int(req.item[0])])<int(req.item[1]):return false
	if req.has("sect") and str(s.get("master",""))=="":return false
	return true
func req_text(req):
	var out=[]
	if req==null:return ""
	if req.has("attr"):
		for k in req.attr:
			out.append(["力道","根骨","身法","悟性"][{"str":0,"root":1,"body":2,"wit":3}[str(k)]]+"≥"+str(int(req.attr[k])))
	if req.has("coin"):out.append("钱文≥"+str(int(req.coin)))
	if req.has("aff"):
		for k in req.aff:out.append(REL.name_of(str(k))+"好感≥"+str(int(req.aff[k])))
	if req.has("item"):out.append("持有"+["金疮药","养气散","九花丸","疾风露"][int(req.item[0])]+"×"+str(int(req.item[1])))
	if req.has("flag"):out.append("需先"+str(REL.FLAG_HINTS.get(str(req.flag),"达成前置条件")))
	if req.has("notflag"):out.append("已经历过")
	if req.has("sect"):out.append("需已拜师")
	return "、".join(out)
func chat_pick(i):
	if screen!="chat" or chat_node=="":return
	var nd:Dictionary=REL.NODES[chat_node]
	var cs:Array=nd.get("choices",[])
	if i<0 or i>=cs.size():return
	var c:Dictionary=cs[i]
	if not req_ok(c.get("req",{})):
		message("条件不足："+req_text(c.get("req",{})))
		return
	if c.has("fx"):chat_apply(c.fx)
	var nx=str(c.get("next",""))
	if nx=="":leave_person()
	else:chat_enter(nx)
func chat_apply(fx):
	var notes=[]
	if fx.has("aff"):
		for k in fx.aff:
			var id=str(k)
			var d=int(fx.aff[k])
			if not s.has("aff"):s["aff"]={}
			s.aff[id]=clampi(aff0(id)+d,-20,100)
			notes.append(REL.name_of(id)+(" 好感 +"+str(d) if d>=0 else " 好感 "+str(d))+"（"+aff_tier(aff0(id))+"）")
	if fx.has("stat"):
		for k in fx.stat:
			var ix=int({"str":0,"root":1,"body":2,"wit":3}[str(k)])
			s.stats[ix]=int(s.stats[ix])+int(fx.stat[k])
			notes.append(["力道","根骨","身法","悟性"][ix]+(" +"+str(int(fx.stat[k])) if int(fx.stat[k])>=0 else " "+str(int(fx.stat[k]))))
	if fx.has("coin"):
		s.coin=int(s.coin)+int(fx.coin)
		notes.append("钱囊 "+("+"+str(int(fx.coin)) if int(fx.coin)>=0 else str(int(fx.coin)))+" 文")
	if fx.has("item"):
		for k in fx.item:
			s.items[int(k)]=int(s.items[int(k)])+int(fx.item[k])
			notes.append("得到 "+["金疮药","养气散","九花丸","疾风露"][int(k)]+"×"+str(int(fx.item[k])))
	if fx.has("contrib"):
		s["contrib"]=int(s.get("contrib",0))+int(fx.contrib)
		notes.append("师门贡献 +"+str(int(fx.contrib)))
	if fx.has("flag"):
		s["lf_"+str(fx.flag)]=1
	if fx.has("log"):
		log_entry(str(fx.log))
	if notes.size()>0:message("　".join(notes))
	save()
	return "　".join(notes)
func face_sq(t,r):
	var w=t.get_size().x
	draw_texture_rect_region(t,r,Rect2(w*0.19,t.get_size().y*0.055,w*0.62,w*0.62))
func quest_st(id):
	return int(s.get("quests",{}).get(id,0))
func quest_ready(q):
	var c:Dictionary=q.get("cond",{})
	if c.has("flag"):return lflag(c.flag)
	if c.has("item"):return int(s.items[int(c.item)])>=1
	return false
func quest_accept(id):
	if not can_deliver(id):return
	if not s.has("quests"):s["quests"]={}
	if int(s.quests.get(id,0))!=0:return
	s.quests[id]=1
	sound_mark("reply")
	var q:Dictionary=REL.quest(id)
	log_entry("接下委托「"+q.name+"」："+q.goal)
	save();message("接下委托「"+q.name+"」")
func quest_turnin(id):
	if not can_deliver(id):return
	if int(s.get("quests",{}).get(id,0))!=1:return
	var q:Dictionary=REL.quest(id)
	if not quest_ready(q):message("尚未达成："+q.goal);return
	if q.has("need_item"):s.items[int(q.need_item)]=int(s.items[int(q.need_item)])-1
	var nt=chat_apply(q.fx)
	s.quests[id]=2
	sound_mark("reward")
	log_entry("交付委托「"+q.name+"」，领了谢礼。")
	save();message("委托完成："+q.name+("　"+nt if nt!="" else ""))
func can_deliver(id):
	return screen=="job" and local_person==REL.quest(id).giver and local_person in residents()
func job_view():
	place_bg()
	var q=REL.QUESTS[quest_sel]
	var state=quest_st(q.id)
	var ready=quest_ready(q)
	frame(Rect2(69,399,1142,505))
	draw_portrait(q.giver,Rect2(112,452,184,184))
	label(REL.name_of(q.giver),100,690,33,RED,210,brush)
	label(q.name,357,469,36,TEAL,734,brush,HORIZONTAL_ALIGNMENT_LEFT)
	para(q.desc,357,545,798,23,INK,3)
	para(q.goal,357,657,798,22,TEAL,3)
	label("谢礼　"+q.reward,357,752,21,RED,795,font,HORIZONTAL_ALIGNMENT_LEFT)
	if state==0:button("应下此事",358,800,364,57,quest_accept.bind(q.id),1,true,23)
	elif state==1:button("交差" if ready else "尚未办妥",358,800,364,57,quest_turnin.bind(q.id),1,ready,23)
	else:label("此事已了，谢礼已收。",358,830,23,TEAL,364)
	button("告辞",779,800,364,57,leave_person,2,true,23)


func quest_board():
	bg("scenes",2,.5)
	scroll("委 托 簿",Rect2(86,53,1108,852))
	label("到委托人所在之处，当面接下托付，事成后再去交差。",163,164,22,TEAL,900,font,HORIZONTAL_ALIGNMENT_LEFT)
	for i in REL.QUESTS.size():
		var q:Dictionary=REL.QUESTS[i]
		var y=196+i*100
		var r=Rect2(120,y,330,88)
		hot(r,select_quest.bind(i))
		box(r,Color("e9dab8") if i!=quest_sel else Color("f9eed4"))
		border(r,Color("982f24") if i==quest_sel else Color("8b7048"),2 if i==quest_sel else 1)
		var st=quest_st(str(q.id))
		label(q.name,138,y+30,25,INK,200,brush,HORIZONTAL_ALIGNMENT_LEFT)
		label("委托人 "+REL.name_of(str(q.giver)),138,y+61,19,MUTED,180,font,HORIZONTAL_ALIGNMENT_LEFT)
		label(["未接取","进行中","已完成"][st],282,y+61,19,RED if st==1 else TEAL,100)
		var t=portrait(str(q.giver))
		box(Rect2(384,y+10,62,62),INK)
		face_crop(t,Rect2(386,y+12,58,58))
	var q2:Dictionary=REL.QUESTS[quest_sel]
	var st2=quest_st(str(q2.id))
	label(q2.name,490,214,38,RED,400,brush,HORIZONTAL_ALIGNMENT_LEFT)
	para(q2.desc,490,262,650,23,INK,4)
	label("目 标",490,404,24,TEAL,90,brush,HORIZONTAL_ALIGNMENT_LEFT)
	var ready=quest_ready(q2)
	para(("✓ " if (ready or st2==2) else "· ")+str(q2.goal),490,440,650,24,INK,3)
	label("报 酬",490,516,24,TEAL,90,brush,HORIZONTAL_ALIGNMENT_LEFT)
	para(q2.reward,490,552,650,23,INK,3)
	label("去处　"+REL.npc(q2.giver).place+"　·　"+REL.name_of(q2.giver),490,673,24,RED,638,font,HORIZONTAL_ALIGNMENT_LEFT)
	button("回到行记",904,760,215,62,go.bind("journal"),2,true,23)
	button("回到镇上",1066,60,190,56,go.bind("world"),2,true,22)

func set_jt(i):
	jt=clampi(i,0,2)
func c1v():
	return int(s.get("c1",0))
func has_clue(id):
	return str(id) in s.get("clues",[])
func bag0(id):
	return int(s.get("c1bag",{}).get(str(id),0))
func c1_pending():
	return c1v()<=8
func c1_short():
	var c=c1v()
	if c==0:return "渡口沉船，疑云未散"
	if c==10:
		if s.stage<3:return "粮舟旧案"
		match case_place():
			"sizhou","huaishui":return "渡口余事 · 无声渡船"
			"danei":return "渡口余事 · 船户申状"
		return "云汀游历"
	return "沉船引 · "+str(CH.GOALS[c][0])
func case_place():
	match c1v():
		0:return "dock"
		1:
			if not has_clue("gou"):return "tea"
			if not has_clue("aniu"):
				if lflag("drunk_persuaded"):return "dock"
				return "sizhou" if s.get("aniu_jailed",0) else "jail"
			return "gate"
		2,8,9:return "bank"
		3:return "hall"
		4:return "sizhou"
		5:return "shuizhai"
		6:return "bianjing"
		7:return "hongqiao"
		10:
			if s.stage<3:return "grain"
			var h=s.get("harbor",{})
			if h.get("petition",0):return ""
			return ["sizhou","huaishui","sizhou","danei"][clampi(int(h.get("bell",0)),0,3)]
	return ""
func c1_hint():
	if c1v()==10:
		if s.stage in [0,1,2]:return ["点「追查干票」，查另一批赈粮","点「追缴余粮」，截住运粮车队","点「定夺余粮去向」，安排赈粮"][int(s.stage)]
		var h=s.get("harbor",{})
		if h.get("petition",0):return "船户状纸已入册，可自由行走江湖"
		return ["淮南泗水 · 泗州城找魏铎问渡船","淮南泗水 · 淮水找孙九娘，在背水处下篙","淮南泗水 · 泗州城给魏铎送回断舌铜铃","汴京畿辅 · 大内门外找杜简替船户递状"][clampi(int(h.get("bell",0)),0,3)]
	if c1v()==1:
		match case_place():
			"tea":return "到老冯茶肆，问那夜的狗叫声"
			"jail":return "去巡检司探视阿牛"
			"sizhou":return "山河图 · 淮南泗水 · 泗州城探视阿牛"
			"dock":return "在渡口找小六，问接粮的船"
			_:return "到城门找茶贩问小李" if rules.new_watch(s) else "去城门问守兵，提老冯说的狗"
	return ["渡口 · 找周小舟问沉船那夜的事","","往芦苇滩搜沉船残骸","听雨楼找陈墨池，递交验状","淮南泗水 · 泗州城找周行老","淮南泗水 · 申酉时登水寨栈桥","汴京畿辅 · 汴京找钱掌柜","汴京畿辅 · 虹桥找郁管事","回芦苇滩交账，先看行记查缺补漏","回芦苇滩交账","旧案已结，回镇继续游历"][clampi(c1v(),0,10)]
func case_notes():
	bg("village",-1,.32)
	var done=c1v()==10
	var e=CH.ending_of(s)
	scroll("渡 口 余 声" if done else "行 踪",Rect2(92,54,1096,850))
	label(e.get("name","") if done else c1_hint(),176,219,32,RED,935,brush,HORIZONTAL_ALIGNMENT_LEFT)
	para(e.get("t","") if done else CH.GOALS[c1v()][1],176,281,917,24,INK,4)
	if c1v() in [1,2,3]:
		label("阿牛已押往泗州。" if s.get("aniu_jailed",0) else "距押送还有 %d 个时辰。递状需两个时辰。"%case_remaining(),176,407,23,RED,905,font,HORIZONTAL_ALIGNMENT_LEFT)
	seg(Vector2(176,451),Vector2(1105,451),EDGE)
	var aniu="泗州牢房" if s.get("aniu_jailed",0) else "巡检司"
	var rows=["听雨楼　·　沈青禾收着阿牛换下的伤布。","淮水　·　周小舟查私盐，柳三娘正在追灯。","汴京　·　对完账，记得再问钱掌柜领钱的票子。"]
	if c1v()<4:rows[1]="渡口有周小舟，柳三娘在听雨楼。追到泗州时可去淮水寻他们。"
	elif has_clue("siyan"):rows[1]="淮水　·　去找柳三娘，问一问逆水的孤灯。"
	if done:
		rows=["阿牛　·　"+(aniu if s.get("c1end","")=="rob" else "云汀渡的石阶旁")+"。","沈青禾和柳三娘　·　听雨楼。","钱掌柜　·　汴京交引铺。"]
	for i in 3:
		var mark="已查" if has_clue(SIDE_PROOFS[i]) else "待访"
		label(("回访" if done else mark)+"　"+rows[i],174,510+i*75,23,TEAL,926,font,HORIZONTAL_ALIGNMENT_LEFT)
	button("查看线索",264,751,321,61,read_clues,0,true,24)
	button("回到镇上",684,751,321,61,go.bind("world"),1,true,24)


func case_remaining():
	var start=int(s.get("case_start",(int(s.get("c1_day",day(s.tick)))-1)*6))
	return maxi(0,start+18-int(s.tick))
func c1_tick():
	ways.settle(s)
	if era!=1 or c1v()<1 or c1v()>3 or s.get("aniu_jailed",0):return
	if case_remaining()==0:
		s["aniu_jailed"]=1
		log_entry("三日已过，阿牛被押往泗州。案子仍能查下去。")
func promote_case():
	if era==1 and c1v()==1 and has_clue("gou") and has_clue("aniu") and has_clue("xunhe"):
		s["c1"]=2
		save()
		message("三条口供齐了，去滩头查看残船。")
func wait_hour():
	s.tick=int(s.tick)+1
	c1_tick()
	save()
	message("过了一个时辰　·　"+clock_label())
func get_portrait(key):
	var k="sd_"+str(key)
	if not ptex.has(k):
		ptex[k]=load(CH.SPEAKERS[str(key)].tex)
	return ptex[k]
func sd_open(nid):
	sd_enter(nid)
	go("sd")
func case_choices(nd):
	var picks=nd.get("choices",[])
	if sd_node=="g_wen_0" and lflag("posted"):
		return picks+[{"t":"告示上有你的花押。你真见他失足了？","next":"g_wen_free"}]
	if sd_node=="sz_0" and has_clue("lamp") and not lflag("bell"):
		return picks+[{"t":"三短一长，随哑伯从后舱上船。","next":"sz_lamp"}]
	return picks
func sd_enter(nid):
	sd_node=str(nid)
	hits.clear()
	if sd_node=="a1_tan_0" and lflag("c1_willing"):sd_node="a1_tan_help"
	if sd_node=="a1_chen_3" and s.get("aniu_jailed",0):sd_node="a1_chen_late"
	sd_pick_mode=false
	tw=0.0
	if sd_node=="":return
	var nd:Dictionary=CH.NODES[sd_node]
	if nd.has("fx"):sd_apply(nd.fx)
func sd_next():
	if sd_pick_mode:return
	if screen!="sd" or sd_node=="":return
	var nd:Dictionary=CH.NODES[sd_node]
	if tw*TWSPD<float(str(FirstDay.dock(self,nd.t) if screen=="sd" and sd_node=="a1_intro_0" else nd.t).length()):
		tw=99.0
		return
	if nd.has("choices") and nd.choices.size()>0:
		sd_pick_mode=true
		return
	var nx=str(nd.get("next",""))
	if nx=="":
		after_sd()
		return
	sd_enter(nx)
func after_sd():
	if screen=="sd":case_leave()
func sd_close():
	if screen=="sd":case_leave()
func case_leave():
	c1_tick()
	promote_case()
	if sd_node=="a1_chen_warn":go("world")
	elif sd_node.begins_with("af_") and c1v()==10:go("aftermath")
	else:leave_person()
func sd_req_ok(req):
	if req==null or req.is_empty():return true
	if req.has("clue"):
		for k in ([req.clue] if req.clue is String else req.clue):
			if not has_clue(str(k)):return false
	if req.has("c1bag"):
		for k in req.c1bag:
			if bag0(k)<int(req.c1bag[k]):return false
	if req.has("coin") and int(s.coin)<int(req.coin):return false
	if req.has("flag") and not lflag(req.flag):return false
	return true
func sd_req_text(req):
	var out=[]
	if req==null:return ""
	if req.has("clue"):
		for k in ([req.clue] if req.clue is String else req.clue):
			out.append("线索「"+str(CH.CLUES.get(str(k),{}).get("name",str(k)))+"」")
	if req.has("c1bag"):
		for k in req.c1bag:
			out.append(str(CH.ITEMS.get(str(k),{}).get("name",str(k)))+" ×"+str(int(req.c1bag[k])))
	if req.has("coin"):out.append("钱文 ≥"+str(int(req.coin)))
	if req.has("flag"):out.append("需先"+str(REL.FLAG_HINTS.get(str(req.flag),"达成前置")))
	return "、".join(out)
func sd_apply(fx):
	if fx.has("end") and str(s.get("c1end",""))!="":return ""
	if int(fx.get("coin",0))>0 or int(fx.get("contrib",0))>0:sound_mark("reward")
	if int(fx.get("c1",-1))==1 and c1v()==0:
		s["case_start"]=int(s.tick)
		s["c1_day"]=day(int(s.tick))
	if c1v()==1 and fx.get("clue","") in ["gou","xunhe","aniu"] and not has_clue(fx.clue):
		s.tick+=1
		c1_tick()
	if c1v()==3 and int(fx.get("c1",0))==4:
		s.tick+=2
		c1_tick()
	var notes=[]
	if fx.has("clue"):
		if not s.has("clues"):s["clues"]=[]
		for k in ([fx.clue] if fx.clue is String else fx.clue):
			if not str(k) in s.clues:
				s.clues.append(str(k))
				notes.append("得线索「"+str(CH.CLUES[str(k)].name)+"」")
	if fx.has("c1bag"):
		if not s.has("c1bag"):s["c1bag"]={}
		for k in fx.c1bag:
			s.c1bag[str(k)]=bag0(k)+int(fx.c1bag[k])
			var nm=str(CH.ITEMS.get(str(k),{}).get("name",str(k)))
			notes.append(("得「" if int(fx.c1bag[k])>0 else "交出「")+nm+"」"+("×"+str(abs(int(fx.c1bag[k]))) if abs(int(fx.c1bag[k]))>1 else ""))
	if fx.has("aff"):
		if not s.has("aff"):s["aff"]={}
		for k in fx.aff:
			if int(fx.aff[k])==0:continue
			s.aff[str(k)]=clampi(aff0(str(k))+int(fx.aff[k]),-20,100)
			notes.append(REL.name_of(str(k))+(" 好感 +"+str(int(fx.aff[k])) if int(fx.aff[k])>0 else " 好感 "+str(int(fx.aff[k]))))
	if fx.has("coin"):
		s.coin=int(s.coin)+int(fx.coin)
		if int(fx.coin)!=0:notes.append("钱囊 "+(("+" if int(fx.coin)>=0 else "")+str(int(fx.coin))+" 文"))
	if fx.has("contrib"):
		s["contrib"]=int(s.get("contrib",0))+int(fx.contrib)
		notes.append("师门贡献 +"+str(int(fx.contrib)))
	if fx.has("flag"):
		for k in ([fx.flag] if fx.flag is String else fx.flag):
			s["lf_"+str(k)]=1
	if fx.has("c1"):
		s["c1"]=int(fx.c1)
	if fx.has("end"):
		s["c1end"]=str(fx.end)
		var en:Dictionary=CH.ENDINGS[str(fx.end)]
		if en.has("fx"):sd_apply(en.fx)
	if fx.has("log"):
		log_entry(str(fx.log))
	if notes.size()>0:message("　".join(notes))
	save()
	return "　".join(notes)
func sd_pick(i):
	if screen!="sd" or sd_node=="":return
	var nd:Dictionary=CH.NODES[sd_node]
	var cs:Array=case_choices(nd)
	if i<0 or i>=cs.size():return
	var c:Dictionary=cs[i]
	if not sd_req_ok(c.get("req",{})):
		message("条件不足："+sd_req_text(c.get("req",{})))
		return
	var fx:Dictionary=c.get("fx",{})
	var nx=str(c.get("next",""))
	if fx.has("go_old"):
		sd_apply(fx)
		event()
		return
	if fx.has("fight"):
		sd_apply(fx)
		story_fight(str(fx.fight))
		return
	if not fx.is_empty():sd_apply(fx)
	if nx=="":after_sd()
	else:sd_enter(nx)
func story_fight(key):
	if screen=="battle":return
	var p=power()
	story_fight_key=str(key)
	var at=load({"canhai":"res://art/bg_tan.png","sizhai":"res://art/bg_zhai.png","hongqiao":"res://art/bg_hq.png"}.get(str(key),"res://art/gate_close.png"))
	var fname={"canhai":"漕帮打手","sizhai":"水寨打手","hongqiao":"郁管事"}.get(str(key),"拦路人")
	var fhp={"canhai":104,"sizhai":116,"hongqiao":140}.get(str(key),104)
	var fpow={"canhai":15,"sizhai":16,"hongqiao":18}.get(str(key),15)
	if key=="canhai" and lflag("c1_willing"):fhp-=24
	if key=="hongqiao" and lflag("escort"):fpow-=4
	var cfg={"era":era,"hero":s.hero,"blade":blade(),"look":s.look,"ally_blade":s.ally_blade,"sparring":false,"skin":s.skin,"hp":p[0],"mp":p[1],"max_hp":p[0],"max_mp":p[1],"atk":p[2],"spd":p[3],"ally":T.ERAS[era].friend if s.friend else "","foes":[fname],"boss":false,"faces":images["faces"],"partner_face":10,"meds":s.meds.duplicate(),"slots":s.slots.duplicate(),"items":s.items.duplicate(),"skills":T.SKILLS,"root":int(s.root),"branches":s.get("branches",[]).duplicate(),"mastery":s.get("mastery",[]).duplicate(),"bond":int(s.get("bond",0)),"font":font,"ui":ui,"bg":at,"foe_style":3,"foe_blade":{"canhai":3,"sizhai":4,"hongqiao":1}[key],"foe_hp":fhp,"foe_power":fpow,"foe_pos":Vector2(348,624),"ally_pos":Vector2(1072,634)}
	go("battle");tiptime=0;mouse_default_cursor_shape=Control.CURSOR_ARROW
	fight=load("res://battle.gd").new()
	add_child(fight)
	fight.finished.connect(after)
	fight.cue.connect(cue)
	fight.prompt.connect(sound_mark)
	fight.skill_used.connect(_on_skill_used)
	cfg.breath=int(s.get("breath",0))
	cfg.craft=s.craft.duplicate()
	ways.start_battle(self,cfg)
	set_score("battle")
func story_fight_log(k):
	return {"canhai":"滩头击退看守沉船的蒙面人。","sizhai":"夜探水寨，放倒守门打手。","hongqiao":"虹桥东脚店，与郁管事动手并取胜。"}.get(str(k),"交手获胜。")
func story_fight_won(k):
	match str(k):
		"canhai":sd_open("a1_tan_win_0")
		"sizhai":sd_open("sw_0")
		"hongqiao":sd_open("yw_0")
		_:go("story")
func story_do(k):
	if k=="g_wen" and rules.new_watch(s):return
	var key=str(k)
	if not here_now() and screen!="meet":return
	var places={"intro":"dock","x_wen":"dock","f_wen":"tea","g_wen":"gate","chen":"hall","cell":"sizhou" if s.get("aniu_jailed",0) else "jail","tan":"bank","finale":"bank","hs":"huaishui","xz":"sizhou","sz":"shuizhai","dusk":"shuizhai","hq":"hongqiao","jj":"bianjing","shiju":"bianjing","dn":"danei","gt":"guta","shop_chasi":"tea","shop_dangpu":"sizhou"}
	if places.get(key,"")!=site:return
	var at={"intro":0,"f_wen":1,"g_wen":1,"x_wen":1,"tan":2,"chen":3,"xz":4,"sz":5,"dusk":5,"jj":6,"hq":7}
	if at.has(key) and c1v()!=at[key]:return
	if key=="finale" and c1v() not in [8,9]:return
	var done={"f_wen":"gou","g_wen":"xunhe","x_wen":"aniu","hs":"siyan"}
	if done.has(key) and has_clue(done[key]):return
	var won={"tan":"canhai","sz":"sizhai","hq":"hongqiao"}.get(key,"")
	if won!="" and lflag("won_"+won):
		story_fight_won(won)
		return
	if key=="cell":
		c1_tick()
		var late=s.get("aniu_jailed",0)
		if not lflag("drunk_persuaded") and c1v()==1:sd_open("cell_far" if late else "cell_near")
		elif late:sd_open("cell_far_wait")
		else:sd_open("cell_hold" if c1v()>=4 else "cell_again")
		return
	if key=="dusk":
		var n=4-int(s.tick)%6
		if n>0:travel(n)
		message("芦苇里传来换班的梆子声。")
		leave_person()
		return
	if key.begins_with("shop_"):
		open_shop(key.substr(5));return
	match key:
		"intro":sd_open("a1_intro_0")
		"f_wen":sd_open("f_wen_0")
		"x_wen":
			if lflag("drunk_persuaded"):sd_open("x_wen_1")
			else:sd_open("x_wen_0")
		"g_wen":sd_open("g_wen_1" if lflag("guard_paid") else "g_wen_0")
		"tan":sd_open("a1_tan_0")
		"chen":sd_open("a1_chen_0")
		"xz":sd_open("xy_2" if lflag("broker_paid") else "xy_0")
		"hs":sd_open("hs_0")
		"sz":
			if int(s.tick)%6<4:
				message("天还没黑——申、酉时再来。行记·任务页可歇一个时辰。")
			else:sd_open("sz_0")
		"jj":sd_open("jj_0")
		"hq":sd_open("hy_0")
		"finale":sd_open("a4_final_0")
		"shiju":
			if not has_clue("shiju"):sd_apply({"clue":"shiju","log":str(CH.SIDE_TEXT.shiju)})
			else:message("这条闲话已经听过了。")
		"dn":log_entry(str(CH.SIDE_TEXT.dn));save();message("已记入行记。")
		"gt":log_entry(str(CH.SIDE_TEXT.gt));save();message("已记入行记。")
const SIDE_PROOFS=["tally","lamp","wage"]
const SIDE_PEOPLE=["shenqinghe","liusanniang","qian"]
func side_ready(i):
	if c1v()>=10 or has_clue(SIDE_PROOFS[i]):return false
	match i:
		0:return c1v()>0 and lflag("drunk_persuaded")
		1:return c1v()>=4 and has_clue("siyan")
		_:return c1v()>=7
func side_visit(i):
	if local_person!=SIDE_PEOPLE[i] or local_person not in residents():return
	if side_ready(i):sd_open(["reed_0","lamp_0","slip_0"][i])
func visit_home(i):
	if c1v()!=10 or local_person!=(["aniu"]+SIDE_PEOPLE)[i] or local_person not in residents():return
	var ending=str(s.get("c1end",""))
	var id="home_a"
	match i:
		0:
			if ending=="rob":id="cell_far_rob" if s.get("aniu_jailed",0) else "home_jail"
			elif ending=="deal":id="home_deal"
			elif lflag("medicine"):id="home_med"
			elif s.get("aniu_jailed",0):id="home_late"
		1:
			if not has_clue("tally"):id="home_fog"
			elif ending=="lights":id="home_hide" if lflag("hidden_names") else "home_list"
			elif ending=="report":id="home_plain"
			else:id="home_lost"
		2:id=("home_bell" if lflag("bell") else "home_lamp") if has_clue("lamp") else "home_dark"
		3:id=("home_school" if lflag("escort") else "home_son") if has_clue("wage") and ending in ["report","lights"] else "home_shut"
	s["lf_visit_"+str(i)]=1
	save()
	sd_open(id)
func read_clues(proof=""):
	jt=2
	clue_page=0
	if proof!="" and has_clue(proof):clue_page=int((s.clues.size()-1-s.clues.find(proof))/3.0)
	go("journal")
func turn_clues(delta):
	clue_page+=delta
func journal_tabs():
	for i in 3:
		button(["行　记","任　务","线　索"][i],240+i*210,168,190,48,set_jt.bind(i),1 if jt==i else 2,true,22)
	var c=c1v()
	if jt==0:
		label(T.ERAS[era].title+"　·　"+stage_name(int(s.stage))+"　·　"+clock_label(),200,258,26,TEAL,880)
		for i in min(6,s.journal.size()):
			label(s.journal[i],225,318+i*62,23,INK,833,font,HORIZONTAL_ALIGNMENT_LEFT)
			seg(Vector2(224,348+i*62),Vector2(1055,348+i*62),Color("bba57a"))
	elif jt==1:
		label("主线 · "+("沉船引" if c<10 else ("粮舟旧案" if s.stage<3 else "云汀渡")),225,252,25,TEAL,800,font,HORIZONTAL_ALIGNMENT_LEFT)
		var g=scroll_book.goal(self)
		label(str(g[0]),225,300,32,RED,800,font,HORIZONTAL_ALIGNMENT_LEFT)
		para(str(g[1])+"　"+str(g[2]),225,350,830,24,INK,3)
		if c>=1 and c<=3:
			label(("✓" if has_clue("gou") else "○")+" 狗不叫　"+("✓" if has_clue("aniu") else "○")+" 阿牛口风　"+("✓" if has_clue("xunhe") else "○")+" 巡河小卒　"+("✓" if has_clue("canhai") else "○")+" 船骸验状",225,462,23,INK,830,font,HORIZONTAL_ALIGNMENT_LEFT)
		label("乡里委托",225,524,25,TEAL,800,font,HORIZONTAL_ALIGNMENT_LEFT)
		var dn:=0
		for q in REL.QUESTS:
			if quest_st(str(q.id))==2:dn+=1
		label("已交付 %d / %d 条。照着委托簿上的地点去找本人。"%[dn,REL.QUESTS.size()],225,568,22,INK,830,font,HORIZONTAL_ALIGNMENT_LEFT)
		button("翻看委托簿",225,624,230,56,go.bind("quests"),0,true,22)
		button("查看去向",475,624,246,56,go.bind("notes"),1,true,23)
		button("歇 一 个 时 辰",741,624,246,56,wait_hour,2,true,23)
		label("此刻 "+clock_label()+"　·　歇一个时辰会推进时间（每日六个时辰）。",225,726,21,MUTED,830,font,HORIZONTAL_ALIGNMENT_LEFT)
	elif jt==2:
		var cs:Array=s.get("clues",[])
		var pages=maxi(1,ceili(cs.size()/3.0))
		clue_page=clampi(clue_page,0,pages-1)
		label("线索簿　%d 条　·　%d / %d"%[cs.size(),clue_page+1,pages],225,252,24,TEAL,360,font,HORIZONTAL_ALIGNMENT_LEFT)
		button("上一页",604,232,120,43,turn_clues.bind(-1),0,clue_page>0,20)
		button("下一页",736,232,120,43,turn_clues.bind(1),0,clue_page+1<pages,20)
		button("查看去向",869,232,146,43,go.bind("notes"),1,true,21)
		if cs.is_empty():
			para("尚未寻得任何线索。去渡口石阶看看，周小舟正在找你。",225,330,830,24,MUTED,3)
		else:
			for i in min(3,cs.size()-clue_page*3):
				var cd:Dictionary=CH.CLUES.get(str(cs[cs.size()-1-clue_page*3-i]),{})
				label("◆ "+str(cd.get("name","")),225,312+i*132,26,RED,800,font,HORIZONTAL_ALIGNMENT_LEFT)
				para(str(cd.get("desc","")),225,358+i*132,830,22,INK,3)
		var bn=[]
		for k in s.get("c1bag",{}):
			if int(s.get("c1bag",{})[k])>0:bn.append(str(CH.ITEMS.get(str(k),{}).get("name",str(k)))+" ×"+str(int(s.c1bag[k])))
		label("随身证物　"+(("、".join(bn)) if bn.size()>0 else "无"),225,752,21,MUTED,830,font,HORIZONTAL_ALIGNMENT_LEFT)
func open_shop(id):
	shop_id=str(id)
	go("shop")
func shop_close():
	leave_person()
func shop_view():
	var sh:Dictionary=CH.SHOPS[shop_id]
	bg(str(sh.bg),int(sh.quad),float(sh.tint))
	scroll(str(sh.name),Rect2(96,53,1088,852))
	label("钱囊　"+str(int(s.coin))+" 文　　·　　"+("泗州当铺：收药价高，卖药也贵" if shop_id=="dangpu" else "买进的酒与药都会记进行囊"),180,168,23,TEAL,900,font,HORIZONTAL_ALIGNMENT_LEFT)
	var goods:Array=sh.good
	for i in goods.size():
		var it:Dictionary=goods[i]
		var y=200+i*74
		box(Rect2(180,y,900,66),Color("e9dab8"));border(Rect2(180,y,900,66),Color("8b7048"))
		label(str(it.name),206,y+40,25,INK,180,brush,HORIZONTAL_ALIGNMENT_LEFT)
		label("东坡路通，茶叶减一文。" if delivery.tea_price(self,it)<int(it.cost) else str(it.desc),392,y+41,21,MUTED,360,font,HORIZONTAL_ALIGNMENT_LEFT)
		if str(it.k)=="c1bag":label("持有 "+str(bag0(str(it.id))),770,y+41,21,TEAL,110,font,HORIZONTAL_ALIGNMENT_LEFT)
		else:label("持有 "+str(int(s.items[int(it.id)])),770,y+41,21,TEAL,110,font,HORIZONTAL_ALIGNMENT_LEFT)
		button("买 %d 文"%delivery.tea_price(self,it),906,y+8,160,50,shop_buy.bind(i),0,true,22)
	label("卖出（当铺收价高）" if shop_id=="dangpu" else "卖出（折半价）",180,672,24,TEAL,300,font,HORIZONTAL_ALIGNMENT_LEFT)
	for i in 4:
		var nm=["金疮药","养气散","九花丸","疾风露"][i]
		var pr=([8,7,24,13] if shop_id=="dangpu" else [6,5,19,10])[i]
		button(nm+" ×"+str(int(s.items[i]))+" → %d 文"%pr,180+i*228,716,218,56,shop_sell.bind(i),2,int(s.items[i])>0,21)
	button("回到"+place_title(),180,806,260,56,shop_close,2,true,23)
func shop_buy(i):
	var sh:Dictionary=CH.SHOPS[shop_id]
	var it:Dictionary=sh.good[i]
	if int(s.coin)<delivery.tea_price(self,it):message("钱囊不足。");return
	s.coin=int(s.coin)-delivery.tea_price(self,it)
	if str(it.k)=="c1bag":
		if not s.has("c1bag"):s["c1bag"]={}
		s.c1bag[str(it.id)]=bag0(it.id)+1
	else:
		s.items[int(it.id)]=int(s.items[int(it.id)])+1
	save()
	message("买入「"+str(it.name)+"」，余 "+str(int(s.coin))+" 文")
func shop_sell(i):
	if int(s.items[i])<1:message("没有可卖的。");return
	var pr=([8,7,24,13] if shop_id=="dangpu" else [6,5,19,10])[i]
	s.items[i]=int(s.items[i])-1
	s.coin=int(s.coin)+pr
	save()
	message("卖出「"+["金疮药","养气散","九花丸","疾风露"][i]+"」，得 "+str(pr)+" 文")
func test_arrival():
	if screen=="arrival":FirstDay.choose(self,0)
	while screen=="talk":talk_next()
	if screen=="sd" and sd_node=="a1_intro_0":
		sd_close()
		go("world")
func sd_go():
	tw=99.0
	sd_next()
func check_chuan():
	profile.bank=9
	profile.saves[1]={}
	new_life(1)
	answer(0);answer(0);answer(0)
	choose_era();pick_era(1);check_enter()
	test_arrival()
	if screen!="world":push_error("enter world");get_tree().quit(1);return
	if c1v()!=0:push_error("c1 start");get_tree().quit(1);return
	await snap("沉船_01_镇上入口")
	go("story")
	if screen!="story":push_error("story hub");get_tree().quit(1);return
	await snap("沉船_02_楔子面板")
	at_place("dock");story_do("intro")
	if screen!="sd" or sd_node!="a1_intro_0":push_error("intro open");get_tree().quit(1);return
	await snap("沉船_03_开场码头")
	for k in 8:
		if CH.NODES[sd_node].has("choices"):break
		sd_go()
	if sd_node!="a1_intro_4":push_error("intro node "+sd_node);get_tree().quit(1);return
	sd_pick(0)
	if c1v()!=1:push_error("c1 after intro");get_tree().quit(1);return
	sd_go()
	if screen!="story":push_error("back hub");get_tree().quit(1);return
	await snap("沉船_04_三把关面板")
	# 城门送酒：先无酒
	at_place("gate");story_do("g_wen")
	sd_pick(0)
	if sd_node!="g_wen_0":push_error("wine gate");get_tree().quit(1);return
	sd_close()
	open_shop("chasi")
	if screen!="shop":push_error("shop open");get_tree().quit(1);return
	await snap("沉船_05_老冯茶肆")
	var c0=int(s.coin)
	shop_buy(0)
	if bag0("wine")!=1 or int(s.coin)!=c0-5:push_error("buy wine");get_tree().quit(1);return
	await snap("沉船_06_茶肆买卖")
	shop_close()
	at_place("gate");story_do("g_wen")
	sd_pick(0)
	if bag0("wine")!=0:push_error("wine used");get_tree().quit(1);return
	if sd_node!="g_wen_1":push_error("g_wen_1 "+sd_node);get_tree().quit(1);return
	sd_go()
	if sd_node!="g_wen_2":push_error("g_wen_2");get_tree().quit(1);return
	await snap("沉船_07_守兵套话")
	sd_pick(0)
	if not has_clue("xunhe"):push_error("xunhe");get_tree().quit(1);return
	sd_go()
	# 老冯
	at_place("tea");story_do("f_wen")
	await snap("沉船_08_老冯问狗")
	sd_pick(0)
	if sd_node!="f_wen_1":push_error("f_wen_1");get_tree().quit(1);return
	sd_pick(0)
	if not has_clue("gou"):push_error("gou");get_tree().quit(1);return
	if screen!="story":push_error("back after f_wen");get_tree().quit(1);return
	# 小六：未劝通阿牛时问不出
	at_place("dock");story_do("x_wen")
	if sd_node!="x_wen_0":push_error("x_wen_0 "+sd_node);get_tree().quit(1);return
	sd_pick(0)
	if has_clue("aniu"):push_error("aniu should fail");get_tree().quit(1);return
	if screen!="story":push_error("back after x_wen_0");get_tree().quit(1);return
	s["lf_drunk_persuaded"]=1
	at_place("dock");story_do("x_wen")
	if sd_node!="x_wen_1":push_error("x_wen_1 "+sd_node);get_tree().quit(1);return
	await snap("沉船_09_小六口风")
	sd_pick(0)
	if not has_clue("aniu"):push_error("aniu");get_tree().quit(1);return
	sd_go()
	if c1v()!=2:push_error("promote to 2 got "+str(c1v()));get_tree().quit(1);return
	if screen!="story":push_error("hub after clues");get_tree().quit(1);return
	# 滩头：进战斗 → 直接模拟胜利
	at_place("bank");story_do("tan")
	sd_pick(0)
	if screen!="battle" or story_fight_key!="canhai":push_error("fight canhai "+screen);get_tree().quit(1);return
	fight.set_process(false)
	for tick in 60:
		if fight.phase==1:break
		fight._process(.04)
	await snap("沉船_10_滩头战斗")
	after(true,120,60,s.items.duplicate())
	if sd_node!="a1_tan_win_0":push_error("tan win node "+sd_node);get_tree().quit(1);return
	sd_go()
	await snap("沉船_11_残骸验状")
	sd_pick(0)
	if not has_clue("canhai") or bag0("liangdai")!=1 or c1v()!=3:push_error("canhai state");get_tree().quit(1);return
	sd_go()
	if screen!="story":push_error("hub after tan");get_tree().quit(1);return
	# 陈墨池
	at_place("hall");story_do("chen")
	await snap("沉船_12_陈墨池看证")
	sd_pick(0)
	sd_go()
	if sd_node!="a1_chen_2":push_error("a1_chen_2 "+sd_node);get_tree().quit(1);return
	sd_pick(0)
	if c1v()!=4:push_error("c1 4");get_tree().quit(1);return
	sd_go()
	# 泗州城
	spot_show("sizhou")
	if screen!="spot":push_error("spot sizhou");get_tree().quit(1);return
	await snap("沉船_13_泗州城")
	story_do("xz")
	if sd_node!="xy_0":push_error("xy_0 "+sd_node);get_tree().quit(1);return
	sd_pick(0)
	if sd_node!="xy_no":push_error("xy_no");get_tree().quit(1);return
	sd_go()
	story_do("xz")
	await snap("沉船_14_牙行周行老")
	sd_pick(1)
	if sd_node!="xy_1":push_error("xy_1 "+sd_node);get_tree().quit(1);return
	sd_pick(0)
	if sd_node!="xy_2":push_error("xy_2 "+sd_node);get_tree().quit(1);return
	sd_go()
	if sd_node!="xy_3":push_error("xy_3 "+sd_node);get_tree().quit(1);return
	sd_pick(0)
	if not has_clue("yahang") or c1v()!=5:push_error("yahang state");get_tree().quit(1);return
	sd_go()
	sd_go()
	# 当铺买卖
	open_shop("dangpu")
	await snap("沉船_15_泗州当铺")
	var cnt0=int(s.items[0])
	shop_buy(0)
	if int(s.items[0])!=cnt0+1:push_error("dangpu buy");get_tree().quit(1);return
	shop_sell(0)
	if int(s.items[0])!=cnt0:push_error("dangpu sell");get_tree().quit(1);return
	shop_close()
	# 淮水 私盐闲话
	spot_show("huaishui")
	await snap("沉船_16_淮水")
	story_do("hs")
	sd_pick(0)
	if not has_clue("siyan"):push_error("siyan");get_tree().quit(1);return
	sd_go()
	# 水寨：白天探不得，等到酉时再探
	spot_show("shuizhai")
	story_do("sz")
	if screen!="spot":push_error("day gate failed");get_tree().quit(1);return
	s.tick=int(s.tick)+(5-int(s.tick)%6)
	story_do("sz")
	sd_pick(0)
	if screen!="battle" or story_fight_key!="sizhai":push_error("fight sizhai "+screen);get_tree().quit(1);return
	fight.set_process(false)
	for tick in 60:
		if fight.phase==1:break
		fight._process(.04)
	await snap("沉船_17a_水寨战斗")
	after(true,120,60,s.items.duplicate())
	if sd_node!="sw_0":push_error("sw_0 "+sd_node);get_tree().quit(1);return
	await snap("沉船_17_水寨三麻子")
	sd_pick(0)
	if sd_node!="sw_1":push_error("sw_1 "+sd_node);get_tree().quit(1);return
	sd_pick(0)
	sd_pick(0)
	if not has_clue("sizhai") or bag0("yanyin")!=1 or c1v()!=6:push_error("sizhai state");get_tree().quit(1);return
	sd_go()
	# 汴京
	spot_show("bianjing")
	story_do("shiju")
	if not has_clue("shiju"):push_error("shiju");get_tree().quit(1);return
	story_do("jj")
	await snap("沉船_18_交引铺钱掌柜")
	sd_pick(1)
	if sd_node!="jj_2":push_error("jj_2 "+sd_node);get_tree().quit(1);return
	sd_pick(1)
	if sd_node!="jj_3b":push_error("jj_3b "+sd_node);get_tree().quit(1);return
	sd_pick(0)
	if not has_clue("jiaoyin") or c1v()!=7:push_error("jiaoyin state");get_tree().quit(1);return
	if screen!="spot":push_error("hub after jj");get_tree().quit(1);return
	# 虹桥
	spot_show("hongqiao")
	story_do("hq")
	if sd_node!="hy_0":push_error("hy_0 "+sd_node);get_tree().quit(1);return
	await snap("沉船_19_虹桥郁管事")
	sd_pick(1)
	if sd_node!="hy_2":push_error("hy_2 "+sd_node);get_tree().quit(1);return
	sd_pick(0)
	if screen!="battle" or story_fight_key!="hongqiao":push_error("fight hongqiao "+screen);get_tree().quit(1);return
	fight.set_process(false)
	for tick in 60:
		if fight.phase==1:break
		fight._process(.04)
	await snap("沉船_19a_虹桥战斗")
	after(true,120,60,s.items.duplicate())
	if sd_node!="yw_0":push_error("yw_0 "+sd_node);get_tree().quit(1);return
	sd_pick(0)
	if not has_clue("zhangce") or bag0("liangce")!=1 or c1v()!=8:push_error("zhangce state");get_tree().quit(1);return
	sd_pick(0)
	if screen!="spot":push_error("hub after yu");get_tree().quit(1);return
	# 先从虹桥实际返镇，再到芦苇滩交账，避免越过赶路确认。
	county.return_home(self)
	if screen=="confirm_time":rules.answer(self,1)
	if s.at_stop!="" or screen!="world":push_error("return from hongqiao "+screen);get_tree().quit(1);return
	at_place("bank");story_do("finale")
	for k in 8:
		if CH.NODES[sd_node].has("choices"):break
		if tw*TWSPD<float(str(CH.NODES[sd_node].t).length()):tw=99.0
		sd_next()
	if sd_node!="a4_final_1":push_error("final node "+sd_node);get_tree().quit(1);return
	if sd_pick_mode:push_error("pick mode too early");get_tree().quit(1);return
	tw=1.1
	await snap("沉船_20_逐字读出")
	tw=99.0
	sd_next()
	if not sd_pick_mode:push_error("pick mode missing");get_tree().quit(1);return
	tw=99.0
	await snap("沉船_20b_轮到你开口")
	if not sd_pick_mode:push_error("pick mode lost");get_tree().quit(1);return
	var coin0=int(s.coin)
	sd_pick(0)
	if c1v()!=10 or str(s.get("c1end",""))!="report":push_error("ending state");get_tree().quit(1);return
	if int(s.coin)!=coin0+40:push_error("ending reward "+str(int(s.coin)-coin0));get_tree().quit(1);return
	for k in 8:
		if screen=="aftermath":break
		sd_go()
	if screen!="aftermath":push_error("hub after ending "+screen);get_tree().quit(1);return
	await snap("沉船_21_尾声面板")
	# 行记三页签
	go("journal")
	jt=0
	await snap("沉船_22_行记")
	set_jt(1)
	await snap("沉船_23_任务页")
	set_jt(2)
	await snap("沉船_24_线索簿")
	# 时辰推进 + 三日之期
	var t0=int(s.tick)
	wait_hour()
	if int(s.tick)!=t0+1:push_error("wait hour");get_tree().quit(1);return
	s["c1"]=1
	s["c1_day"]=0
	s["aniu_jailed"]=0
	s.tick=60
	c1_tick()
	if int(s.get("aniu_jailed",0))!=1:push_error("jail deadline");get_tree().quit(1);return
	print("CHUAN_OK")
	get_tree().quit()
func check_gate():
	profile.bank=9
	profile.saves[1]={}
	new_life(1)
	answer(0);answer(0);answer(0)
	choose_era();pick_era(1);check_enter()
	test_arrival()
	if screen!="world":push_error("enter world");get_tree().quit(1);return
	await snap("城门_06_镇上")
	gate_talk()
	if screen!="talk":push_error("gate talk");get_tree().quit(1);return
	await snap("城门_01_对话")
	var guard_seen=false
	while screen=="talk":
		if str(talkdata[0][0])=="10":guard_seen=true
		talk_next()
	if not guard_seen or screen!="gate_prep":push_error("gate prep "+screen);get_tree().quit(1);return
	await snap("城门_02_对峙")
	gate_combat()
	if screen!="battle":push_error("gate battle");get_tree().quit(1);return
	fight.set_process(false)
	for tick in 70:
		if fight.phase==1:break
		fight._process(.04)
	if not fight.target:push_error("no target");get_tree().quit(1);return
	if not fight.target.body.has_meta("spear"):push_error("foe not spear");get_tree().quit(1);return
	if fight.target.home.y<600 or fight.hero.home.y<600:push_error("off ground");get_tree().quit(1);return
	await snap("城门_03_战斗")
	fight.set_auto(true)
	for loop in 600:
		fight._process(.042)
		if fight.phase==2 and fight.mover and fight.mover.hostile:break
	for loop in 60:
		if fight.elapsed/fight.duration>=0.46:break
		fight._process(.02)
	await snap("城门_03b_士兵出枪")
	for loop in 3000:
		fight._process(.042)
		if fight.phase==3:break
	if fight.phase!=3 or not fight.won:push_error("gate fight outcome");get_tree().quit(1);return
	fight._continue()
	await get_tree().process_frame
	if screen!="gate_in":push_error("gate in "+screen);get_tree().quit(1);return
	await snap("城门_04_处置")
	gate_decide("ko")
	await snap("城门_07_进城")
	if int(s.get("gate_breached",0))!=1:push_error("breach flag");get_tree().quit(1);return
	gate_talk()
	if screen!="talk":push_error("reenter "+screen);get_tree().quit(1);return
	await snap("城门_08_已闯过")
	gate_replay()
	if screen!="talk" or int(s.get("gate_breached",-1))!=0:push_error("gate replay");get_tree().quit(1);return
	while screen=="talk":talk_next()
	if screen!="gate_prep":push_error("replay prep "+screen);get_tree().quit(1);return
	go("world")
	open_atlas()
	if screen!="map" or atlas_page!=-1:push_error("atlas top");get_tree().quit(1);return
	await snap("城门_山河图0_总图")
	for r in SONG_REGIONS:
		atlas_enter(r[3])
		if atlas_page!=r[3]:push_error("sub map");get_tree().quit(1);return
		await snap("城门_山河图%d"%(r[3]+1))
	atlas_back()
	if atlas_page!=-1:push_error("atlas back");get_tree().quit(1);return
	atlas_enter(1)
	spot_show("danei")
	if screen!="spot":push_error("spot");get_tree().quit(1);return
	await snap("城门_场景_大内")
	go("map")
	atlas_page=-1
	gate_talk()
	while screen=="talk":talk_next()
	gate_combat()
	fight.set_process(false)
	fight.hero.hp=0
	fight._end(false)
	fight._continue()
	await get_tree().process_frame
	if screen!="gate_lost":push_error("gate lost "+screen);get_tree().quit(1);return
	await snap("城门_09_失败")
	gate_combat()
	if screen!="battle":push_error("retry");get_tree().quit(1);return
	fight.set_process(false)
	fight.hero.hp=0
	fight._end(false);fight._continue()
	go("world")
	go("title")
	await snap("城门_00_标题")
	go("birth")
	await snap("城门_10_身世")
	print("GATE_OK")
	get_tree().quit()
func check_story():
	profile.bank=9
	profile.saves[1]={}
	new_life(1)
	answer(0);answer(0);answer(0)
	choose_era();pick_era(1);check_enter()
	test_arrival()
	if screen!="world":push_error("enter world");get_tree().quit(1);return
	await snap("剧情_01_镇上")
	at_place("tea")
	await snap("剧情_02_茶肆")
	meet_local("laofeng")
	chat_open("laofeng")
	if screen!="chat" or chat_node!="f_meet":push_error("chat open "+chat_node);get_tree().quit(1);return
	if chat_pick_mode:push_error("chat pick too early");get_tree().quit(1);return
	chat_next()
	chat_next()
	if not chat_pick_mode:push_error("chat pick mode missing");get_tree().quit(1);return
	await snap("剧情_03b_轮到你开口")
	if not lflag("met_feng"):push_error("met flag");get_tree().quit(1);return
	await snap("剧情_03_老冯对话")
	# 先选“没钱喝茶”降好感，验证选项与好感
	chat_pick(3)
	if aff0("laofeng")!=13:push_error("aff down "+str(aff0("laofeng")));get_tree().quit(1);return
	if chat_node!="f_cold":push_error("cold node "+chat_node);get_tree().quit(1);return
	chat_next()
	chat_next()
	if screen!="story" or site!="tea":push_error("back to tea");get_tree().quit(1);return
	# 再接委托并走通“跑腿”委托
	go("quests")
	quest_sel=0
	await snap("剧情_04_委托簿")
	quest_accept("q_paotui")
	if quest_st("q_paotui")!=0:push_error("remote accept");get_tree().quit(1);return
	at_place("dock");meet_local("xiaoliu");local_act("job")
	quest_accept("q_paotui")
	if quest_st("q_paotui")!=1:push_error("accept");get_tree().quit(1);return
	quest_turnin("q_paotui")
	if quest_st("q_paotui")!=1:push_error("no delivery");get_tree().quit(1);return
	at_place("tea");meet_local("laofeng");local_act("deliver")
	sd_go();sd_go()
	quest_turnin("q_paotui")
	if quest_st("q_paotui")!=1 or not lflag("word_delivered"):push_error("remote delivery");get_tree().quit(1);return
	at_place("dock");meet_local("xiaoliu");local_act("job")
	quest_turnin("q_paotui")
	if quest_st("q_paotui")!=2 or aff0("xiaoliu")!=18:push_error("turnin "+str(aff0("xiaoliu")));get_tree().quit(1);return
	# 小六：问阿牛 -> 劝通（解锁酸梅汤委托）
	go("meet");chat_open("xiaoliu")
	chat_pick(1)
	if chat_node!="l_aniu":push_error("aniu node");get_tree().quit(1);return
	await snap("剧情_05_小六对话")
	var before=aff0("xiaoliu")
	chat_pick(0)
	if chat_node!="l_aniu2":push_error("aniu2 "+chat_node);get_tree().quit(1);return
	if not lflag("aniu_hint"):push_error("aniu hint");get_tree().quit(1);return
	if aff0("xiaoliu")!=before+4:push_error("xiaoliu aff");get_tree().quit(1);return
	if screen!="chat":push_error("chat keep");get_tree().quit(1);return
	at_place("dock");meet_local("aniu");chat_open("aniu")
	if chat_node!="n_meet":push_error("aniu meet "+chat_node);get_tree().quit(1);return
	await snap("剧情_05b_阿牛在渡口")
	chat_pick(0)
	if not lflag("drunk_persuaded"):push_error("drunk flag");get_tree().quit(1);return
	if chat_node!="n_convince":push_error("convince "+chat_node);get_tree().quit(1);return
	# 老冯 酸梅汤委托 交付
	at_place("tea");meet_local("laofeng");local_act("job")
	quest_accept("q_tangshui")
	quest_turnin("q_tangshui")
	if quest_st("q_tangshui")!=2:push_error("tangshui");get_tree().quit(1);return
	# 陈墨池：属性条件选项（初始力道不足时置灰）
	at_place("hall");meet_local("chenmochi");chat_open("chenmochi")
	if not lflag("met_chenmochi"):push_error("chen flag");get_tree().quit(1);return
	await snap("剧情_06_陈墨池对话")
	var nd:Dictionary=REL.NODES[chat_node]
	var cs:Array=nd.get("choices",[])
	if cs.size()!=3:push_error("chen choices");get_tree().quit(1);return
	if req_ok(cs[2].get("req",{})):push_error("str req should fail");get_tree().quit(1);return
	if req_text(cs[2].get("req",{}))!="力道≥12":push_error("req text "+req_text(cs[2].get("req",{})));get_tree().quit(1);return
	chat_pick(0)
	if chat_node!="c_hand":push_error("chen branch "+chat_node);get_tree().quit(1);return
	if aff0("chenmochi")!=9:push_error("chen aff "+str(aff0("chenmochi")));get_tree().quit(1);return
	# 沈青禾 止血散委托（身上有金疮药即可交付）
	at_place("hall");meet_local("shenqinghe");local_act("job")
	quest_accept("q_yao")
	var before_med=int(s.items[0])
	quest_turnin("q_yao")
	if quest_st("q_yao")!=2 or int(s.items[0])!=before_med-1:push_error("yao quest");get_tree().quit(1);return
	at_place("tea");meet_local("laofeng");chat_open("laofeng")
	await snap("剧情_07_老冯再会")
	at_place("hall")
	await snap("剧情_08_听雨楼")
	# 师门身份与贡献显示
	s.master="陈墨池";s["contrib"]=25;s["school_days"]=6
	if discipline.rank(s)!="记名弟子":push_error("unearned admission");get_tree().quit(1);return
	discipline.exam(self)
	if discipline.rank(s)!="外门弟子":push_error("rank "+discipline.rank(s));get_tree().quit(1);return
	s["contrib"]=120;s["errands"]=1;s["school_days"]=10;s.familiarity=45
	if discipline.rank(s)!="内门弟子":push_error("rank2 "+discipline.rank(s));get_tree().quit(1);return
	go("school")
	await snap("剧情_09_宗门身份")
	print("STORY_OK")
	get_tree().quit()
func verify():
	if OS.get_cmdline_user_args().has("--check-origins"):
		await preload("res://check_origins.gd").new().run(self)
		return
	if OS.get_cmdline_user_args().has("--check-reform"):
		await load("res://check_reform.gd").new().run(self)
		return
	if OS.get_cmdline_user_args().has("--check-life"):
		await load("res://check_life.gd").new().run(self)
		return
	if OS.get_cmdline_user_args().has("--check-bowl"):
		await load("res://check_bowl.gd").new().run(self)
		return
	if OS.get_cmdline_user_args().has("--check-rice"):
		await load("res://check_rice.gd").new().run(self)
		return
	if OS.get_cmdline_user_args().has("--check-gorge"):
		await load("res://check_gorge.gd").new().run(self)
		return
	if OS.get_cmdline_user_args().has("--check-roll"):
		await load("res://check_roll.gd").new().run(self)
		return
	if OS.get_cmdline_user_args().has("--check-wild"):
		await load("res://check_wild.gd").new().run(self)
		return
	if OS.get_cmdline_user_args().has("--check-mix"):
		await load("res://check_mix.gd").new().run(self)
		return
	if OS.get_cmdline_user_args().has("--check-song"):
		await load("res://check_song.gd").new().run(self)
		return
	if OS.get_cmdline_user_args().has("--check-ferry"):
		await load("res://check_ferry.gd").new().run(self)
		return
	if OS.get_cmdline_user_args().has("--check-arsenal"):
		await load("res://check_arsenal.gd").new().run(self)
		return
	if OS.get_cmdline_user_args().has("--check-dragon"):
		await load("res://check_dragon.gd").new().run(self)
		return
	if OS.get_cmdline_user_args().has("--check-slide"):
		await check_slide()
		return
	if OS.get_cmdline_user_args().has("--check-chijin"):
		await check_chijin()
		return
	if OS.get_cmdline_user_args().has("--check-gate"):
		await check_gate()
		return
	if OS.get_cmdline_user_args().has("--check-story"):
		await check_story()
		return
	if OS.get_cmdline_user_args().has("--check-chuan"):
		await check_chuan()
		return
	await load("res://check_song.gd").new().run(self)

func side_event():
	var q=T.SIDE[era]
	bg("scenes",1,.13)
	scroll(q[0],Rect2(127,78,1026,802))
	face(4,211,251,185)
	label(q[1],171,489,36,RED,271,brush)
	para(q[2],468,242,594,25,MUTED)
	para("「"+q[3]+"」",468,382,594,28,INK)
	label("钱囊 %d 文　 ·　%s　 ·　 行善得善德 +2"%[s.coin,clock_label()],172,582,25,TEAL,938)
	button(q[4]+"   ·   30 文",189,648,416,68,side_choose.bind(0),0,s.coin>=30)
	button(q[5]+"   ·   两个时辰",665,648,426,68,side_choose.bind(1),1)
	button("稍后再来",514,770,252,57,go.bind("world"),2)
func side_choose(j):
	if s.token or (j==0 and s.coin<30):return
	var q=T.SIDE[era]
	s.token=2
	sound_mark("reward")
	repute(2,0,1,0)
	if j==0:s.coin-=30
	var text=""
	s.stats[2]+=1
	text="奔走相助，身法 +1。"
	log_entry(q[0]+"　"+text)
	s.tick+=1 if j==0 else 2
	converse([[4,q[1],q[6]],[s.skin,s.hero,q[7]+text+" 善德 +2。"]],"world",1)

func side2_event():
	if not (era in SE.SIDE2) or int(s.get("side2",0))>0 or int(s.stage)!=1:
		return
	var q: Dictionary = SE.SIDE2[era]
	bg("scenes",1,.13)
	scroll(q.title,Rect2(127,78,1026,802))
	face(2,211,251,185)
	label(q.client,171,489,36,RED,271,brush)
	para(q.intro,468,242,594,25,MUTED)
	para("「"+q.quote+"」",468,382,594,28,INK)
	label("钱囊 %d 文　 ·　%s　 ·　%s"%[s.coin,clock_label(),q.place],172,582,25,TEAL,938)
	var o0: Dictionary = q.options[0]
	button(o0.name+"   ·   "+o0.cost,189,648,416,68,side2_choose.bind(0),0,s.coin>=30)
	var o1: Dictionary = q.options[1]
	button(o1.name+"   ·   "+o1.cost,665,648,426,68,side2_choose.bind(1),1)
	button("稍后再来",514,770,252,57,go.bind("world"),2)

func side2_choose(j: int):
	if int(s.stage)!=1 or int(s.get("side2",0))>0: return
	var q: Dictionary = SE.SIDE2[era]
	if j<0 or j>=q.options.size(): return
	var o: Dictionary = q.options[j]
	var e: Dictionary = o.get("effect",{})
	if int(e.get("coin",0))<0 and s.coin<-int(e.get("coin",0)): return
	if e.has("coin"): s.coin+=int(e.coin)
	s.tick+=int(e.get("tick",1))
	if o.has("stat"): s.stats[int(o.stat)]+=int(o.value)
	var text := ""
	s.stats[2]+=1
	text="走过这一趟，脚下稳了些。身法 +1。"
	s.side2=1
	sound_mark("reward")
	log_entry(q.title+" · "+o.name+"。"+o.log)
	save()
	converse([[4,q.client,o.result],[s.skin,s.hero,text]],"world",1)
