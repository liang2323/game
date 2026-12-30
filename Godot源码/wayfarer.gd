extends RefCounted
const INN=preload("res://art/travellers.png")
const PORT=preload("res://art/bg_hq.png")
const HOURS=["卯","辰","午","未","申","酉"]
const CITIES=["sizhou","bianjing","linghu"]
const TOWN=["泗州城","汴京","菱湖镇"]
const NAMES=["徒步","搭车","乘船"]
const HOME=["茶饭客舍","码头短工","车马行"]
var page=0
var dest=""
var back=""
var note=""
var cargo=[]
var filled=[]
var carried=-1
var wrong=0
var goods=[]
var packing=false

func init(s):
	for k in ["food_clock","missed","wound","port_day","errand_day","travel_count","mileage"]:
		s[k]=int(s.get(k,0))
	s.food_at=int(s.get("food_at",s.tick))
	s.ration=int(s.get("ration",2))
	s.last_region=str(s.get("last_region",""))
	s.at_stop=str(s.get("at_stop",""))
	s.auto_food=bool(s.get("auto_food",true))
	s.departure=str(s.get("departure",""))

# 只计算真正流逝的时辰。加载早期存档时从当前时刻开始。
func settle(s):
	if not s.has("food_at"):return
	var dt=int(s.tick)-int(s.food_at)
	if dt<=0:return
	s.food_at=int(s.tick)
	var total=int(s.food_clock)+dt
	s.food_clock=total%3
	var meals=int(total/3)
	if meals==0:return
	var eaten=mini(meals,int(s.ration)) if s.auto_food else 0
	s.ration-=eaten
	s.missed=mini(3,(0 if eaten>0 else int(s.missed))+meals-eaten)

func tired(s):
	return s.missed>=2 or s.get("outdoor",0)>0
func status(s):
	return ("待歇" if s.get("outdoor",0) and s.missed<2 else ["饱腹","微饿","饥饿","虚弱"][s.missed])+(" · 轻伤" if s.wound else "")
func hud(g):
	var s=g.s
	var kind=1 if s.wound or s.missed>=2 else 0
	g.button("行脚　"+status(s)+"　·　干粮 "+str(s.ration),463,39,414,61,open.bind(g),kind,true,23)

func open(g,tab=0):
	if g.s.at_stop!="" and tab!=2:return
	back=g.screen
	page=tab
	dest=""
	note=""
	packing=false
	g.tiptime=0.
	g.go("ways")
func plan(g,key):
	if not g.SONG_SPOTS.has(key):return
	if g.s.at_stop==key:
		g.spot_show(key)
		g.message("你已在"+g.SONG_SPOTS[key].name+"。")
		return
	open(g,2)
	dest=key
func close(g):
	if g.screen!="ways":return
	if packing:
		packing=false
		note="已放回货物，未用时。"
		g.hits.clear()
		return
	if dest!="":
		dest=""
		if back!="map":
			g.hits.clear()
			return
	g.go(back)
func select(g,n):
	if g.s.at_stop!="":return
	if g.screen!="ways" or packing:return
	g.hits.clear()
	dest=""
	note=""
	page=n

func room(g,act,ok=false):
	if g.s.at_stop!="":return
	if g.screen!="ways" or page!=0:return
	var s=g.s
	var fee={"noodles":4,"food":3,"bed":8,"dressing":6}.get(act,0)
	if s.coin<fee:return
	if act=="eat" and s.ration<1:return
	if act=="poultice" and (s.items[0]<1 or not s.wound):return
	if act=="dressing" and not s.wound:return
	if act in ["eat","noodles"] and s.missed==0 and s.food_clock==0 and not s.outdoor:return
	if not ok and act=="bed" and g.rules.ask(g,"通铺歇至次日",6-s.tick%6,room.bind(g,act,true),false,"住宿八文，包饭疗伤。",true):return
	s.coin-=fee
	g.hits.clear()
	match act:
		"noodles","eat":
			if act=="eat":
				s.ration-=1
				g.rules.heal_meal(s)
			else:g.rules.reset_meal(s)
			note="久饿初饱，还需歇一格。可去短工帮忙收碗。" if s.outdoor else "吃饱了。下次饭点在三个时段后。"
		"food":
			s.ration+=1
			note="包好一份干粮，路上再吃。"
		"bed":
			var time=6-int(s.tick)%6
			s.tick+=time
			s.food_at=s.tick
			g.rules.reset_meal(s)
			s.wound=0
			g.c1_tick()
			note="一宿安稳，次日卯时。宿钱含晚饭、早饭和照料。"
			g.log_entry("客舍歇至次日，轻伤已愈。")
		"poultice","dressing":
			if act=="poultice":s.items[0]-=1
			s.wound=0
			note="重新裹好伤处，出手不受影响。"
		"auto":
			s.auto_food=not s.auto_food
			note="每过三格自动吃一份。" if s.auto_food else "已留好干粮，记得自己吃。"
	g.save()
	g.sound_mark("reward" if act=="food" else "reply")

func work(g,act):
	if g.s.at_stop!="":return
	if g.screen!="ways" or page!=1 or packing:return
	var s=g.s
	var day=g.day(s.tick)
	g.hits.clear()
	if act=="cargo":
		if s.port_day==day:return
		goods=["药箱","粮袋","木料"]
		goods.shuffle()
		cargo=[0,1,2]
		cargo.shuffle()
		if cargo==[0,1,2]:cargo=[2,0,1]
		carried=-1
		filled=[]
		wrong=0
		packing=true
		note="点一件货，再点要送的地方。三件归位才结工钱。"
		return
	if act=="letter":
		if s.errand_day==day:return
		s.errand_day=day
		s.coin+=5
		s.wound=0
		note="替药铺捎信，得五文。药铺管饭，也管治伤。"
	elif act=="bowl":
		note="帮店家收碗，换得一顿热饭。没花钱。"
	else:return
	s.tick+=1
	s.food_at=s.tick
	g.rules.heal_meal(s)
	if s.outdoor:note+=" 久饿，收碗再歇一格恢复。"
	g.c1_tick()
	g.log_entry(note)
	g.save()
	g.sound_mark("reward")
func sort_goods(g,idx,store):
	if not packing or g.screen!="ways" or idx<0 or idx>=3:return
	g.hits.clear()
	if not store:
		if idx in filled:return
		carried=idx
		note="拿着"+goods[idx]+"。送到哪儿？"
		return
	if carried<0:
		note="先从上面挑一件货。"
		return
	if cargo[idx] in filled:return
	if cargo[idx]!=carried:
		wrong+=1
		note="掌柜摇头。"+goods[carried]+"不归这家，看看门口缺的东西。"
		return
	filled.append(carried)
	carried=-1
	g.sound_mark("reply")
	note="送对了。还有%d件。"%(3-filled.size())
	if filled.size()<3:return
	var s=g.s
	packing=false
	var reward=15 if not wrong else 12
	s.port_day=g.day(s.tick)
	s.coin+=reward
	s.ration+=1
	note="得%d文，工饭已吃，余粮%d份。"%[reward,s.ration-1] if s.auto_food and s.food_clock==2 else "得%d文，另带一份干粮。"%reward
	g.log_entry(note)
	g.travel()
	g.sound_mark("reward")

func routes(g):
	var s=g.s
	var zone=g.SONG_SPOTS[dest].region
	var local=s.last_region==zone
	var d=1 if zone=="淮南泗水" else (2 if zone=="汴京畿辅" else 3)
	if local:d=0
	var heads=1+int(s.friend)
	var walk=1 if local else d+2
	if tired(s):walk+=1
	if s.wound:walk+=1
	var shipfare=(4 if local else 12+4*(d-1))*(1 if zone=="淮南泗水" else heads)
	if g.county.rep(s,"boat")>=2:shipfare=maxi(1,shipfare-2)
	var check=1 if s.heat>=3 and not local else 0
	var rows=[["徒步",0,walk],["雇车",(4 if local else 18+6*(d-1))*heads,(1 if d<3 else 2)+check]]
	if zone!="汴京畿辅" or dest=="hongqiao":
		rows.append(["搭渡船",shipfare,(1 if local else d+1)+check])
	return rows
func depart(g,n,ok=false):
	if g.s.at_stop==dest:return
	if g.screen!="ways" or page!=2 or not g.SONG_SPOTS.has(dest):return
	var rows=routes(g)
	if n<0 or n>=rows.size():return
	var row=rows[n]
	var s=g.s
	if s.coin<row[1]:return
	if not ok and g.rules.ask(g,row[0]+"去"+g.SONG_SPOTS[dest].name,row[2],depart.bind(g,n,true)):return
	s.coin-=row[1]
	s.last_region=g.SONG_SPOTS[dest].region
	s.at_stop=dest
	s.departure=NAMES[n]
	s.mileage+=row[2]
	s.travel_count+=1
	g.log_entry("%s去%s，花%d文，行%d格。"%[row[0],g.SONG_SPOTS[dest].name,row[1],row[2]])
	g.travel(row[2])
	g.spot_show(dest)
	g.message("%s到达%s · %s　%s"%[row[0],g.SONG_SPOTS[dest].name,g.clock_label(),status(s)])
	dest=""

func attack(s,n):
	return maxi(1,int(n*.9)) if s.get("wound",0) else n
func preview(s,p):
	var branch=s.get("branches",[])
	var gauge=68+(20 if branch.size()>2 and int(branch[2])==1 else 0)-(10 if tired(s) else 0)
	return "攻势 %d%s　速 %d　起手 %d%%"%[attack(s,p[2]),"↓" if s.wound else "",p[3],gauge]
func start_battle(g,cfg):
	var practice=cfg.sparring or g.outing=="peer"
	if not practice:cfg.atk=attack(g.s,cfg.atk)
	g.fight.start(cfg)
	if practice:return
	var s=g.s
	if s.has("missed") and tired(s):
		g.fight.hero.gauge=maxf(0.,g.fight.hero.gauge-.1)

func remaining(job,delta):
	if delta<0:return job+"已过时"
	if delta==0:return job+"正当时"
	return job+"余%d格"%delta

func clock_hint(g):
	var s=g.s
	var text=[]
	if g.c1v() in [1,2,3] and not s.get("aniu_jailed",0):text.append("押送余%d格"%g.case_remaining())
	if s.rice in [1,2,3]:text.append(remaining("送米",s.r_due-s.tick))
	if s.get("lamp_job",0) in [1,2]:text.append(remaining("接药",s.lamp_due-s.tick))
	return "　".join(text)

func draw(g):
	var s=g.s
	g.draw_texture_rect(PORT if packing else INN,Rect2(0,0,1280,960),false)
	g.frame(Rect2(32,27,634,73),false)
	g.label("行脚　·　"+g.clock_label()+"　　"+status(s)+"　/　%d 文"%s.coin,50,64,24,g.LIGHT,596)
	g.button("先放下" if packing else ("改道" if dest!="" and back!="map" else "返回"),1070,34,175,55,close.bind(g),2,true,23)
	g.frame(Rect2(50,447,1180,467))
	if not packing:
		for i in 3:
			if s.at_stop=="":g.button(HOME[i],86+i*211,474,194,56,select.bind(g,i),1 if page==i else 0,true,24)
			elif i==0:g.label("从"+g.SONG_SPOTS[s.at_stop].name+"出发",98,504,29,g.TEAL,584,g.brush,HORIZONTAL_ALIGNMENT_LEFT)
		g.label("干粮 %d 份　·　%d 格后饭点"%[s.ration,3-s.food_clock],741,501,23,g.TEAL,440,g.font,HORIZONTAL_ALIGNMENT_RIGHT)
	else:
		g.label("码头分货　·　%d / 3"%filled.size(),107,500,32,g.TEAL,537,g.brush,HORIZONTAL_ALIGNMENT_LEFT)
		g.label("交齐十二文　·　全对另赏三文",626,502,22,g.RED,542,g.font,HORIZONTAL_ALIGNMENT_RIGHT)
	g.seg(Vector2(92,548),Vector2(1186,548),g.EDGE)
	var info=""
	var hint=""
	if page==0:
		info="两顿未吃，实战起手慢一成，步行多一格。轻伤降低一成攻击，步行再多一格。"
		hint="住店含食宿疗伤，消耗 %d 格。"%[6-s.tick%6]
		var choices=[
			["热汤面 · 四文","noodles",s.coin>=4 and (s.missed>0 or s.food_clock>0 or s.outdoor)],
			["买干粮 · 三文","food",s.coin>=3],
			["吃一份干粮","eat",s.ration>0 and (s.missed>0 or s.food_clock>0 or s.outdoor)],
			["通铺住到卯时 · 八文","bed",s.coin>=8],
			["药铺治伤 · 六文","dressing",s.wound>0 and s.coin>=6],
			["用金疮药 · 余%d包"%s.items[0],"poultice",s.wound>0 and s.items[0]>0]]
		for i in choices.size():
			var c=choices[i]
			g.button(c[0],95+(i%3)*370,622+int(i/3)*74,350,60,room.bind(g,c[1]),0,c[2],24)
		g.button("饭点自动吃干粮　"+("开" if s.auto_food else "关"),95,785,350,53,room.bind(g,"auto"),2,true,21)
		g.label("热汤面能解虚弱。久饿吃干粮后可去收碗，歇一格恢复。",463,810,20,g.MUTED,709)
	elif packing:
		info="挑一件货，认准收货人。送错可以重试。"
		for i in 3:
			var taken=i in filled
			g.button(("已送 · " if taken else "手持 · " if carried==i else "")+goods[i],95+i*370,613,350,69,sort_goods.bind(g,i,false),1 if i==carried else 0,not taken,25)
			var tag={"药箱":"医馆 · 急等伤药","粮袋":"粥棚 · 锅里缺米","木料":"船坞 · 修补船板"}[goods[cargo[i]]]
			g.button(tag,95+i*370,708,350,66,sort_goods.bind(g,i,true),2,cargo[i] not in filled,23)
		hint="完成耗一格，另送一份干粮。"
	elif page==1:
		info="再穷也能靠双手吃饭。捎信管饭治伤，分货看眼力，收碗随时能做。"
		var day=g.day(s.tick)
		var list=[["替药铺捎信","letter","五文、包饭、包扎",s.errand_day!=day],["码头分货","cargo","十二至十五文、干粮",s.port_day!=day],["帮店家收碗","bowl","吃饱一顿",true]]
		for i in 3:
			var opt=list[i]
			var x=95+i*370
			g.button(opt[0] if opt[3] else "今日已结工",x,636,350,70,work.bind(g,opt[1]),0,opt[3],26)
			g.label(opt[2],x,745,22,g.MUTED,350)
		hint="每次一格。捎信、分货每日各一次。"
	elif dest=="":
		info="选定去处再看脚程。山河图上也能直接选沿途站点。"
		for i in 3:
			g.button(TOWN[i],95+i*370,646,350,70,plan_from_desk.bind(g,i),0,true,28)
			g.label(g.SONG_SPOTS[CITIES[i]].region,95+i*370,754,22,g.MUTED,350)
		hint="回云汀渡免路费，返程耗一至三格。"
	else:
		var rows=routes(g)
		info="去"+g.SONG_SPOTS[dest].name+"　·　"+g.county.hint(dest)+"　·　"+("两人合价" if s.friend else "独行")
		for i in rows.size():
			var r=rows[i]
			var y=611+i*64
			var eta=s.tick+r[2]
			var eats=int((s.food_clock+r[2])/3)
			var shortage=eats-(s.ration if s.auto_food else 0)
			var warn=(eats>0 and shortage>0)
			var at="第%d日%s时到"%[g.day(eta),HOURS[eta%6]]
			g.button(r[0]+"　"+("免费" if r[1]==0 else str(r[1])+"文"),98,y,338,54,depart.bind(g,i),0,s.coin>=r[1],23)
			var msg="途中缺粮" if warn else ("耗干粮%d份"%eats if eats>0 else "未到饭点")
			if s.coin<r[1]:msg="还差%d文"%(r[1]-s.coin)
			g.label("%d格　·　%s　·　%s"%[r[2],at,msg],480,y+27,23,g.RED if warn or s.coin<r[1] else g.TEAL,662,g.font,HORIZONTAL_ALIGNMENT_LEFT)
		hint="通缉在身，跨区车船盘查多一格。" if s.heat>=3 else ("周小舟自备粮，淮上同船付一人钱。" if s.friend else "徒步免费，返镇免路费。")
	g.label(note if note!="" else info,91,578,22,g.RED if note!="" else g.INK,1098)
	g.label(hint+"　"+clock_hint(g),93,869,20,g.MUTED,1094)
func plan_from_desk(g,i):
	if g.screen!="ways" or page!=2 or packing:return
	g.hits.clear()
	dest=CITIES[i]
	note=""
