extends RefCounted

var opened=false
var extent=0.
var tab=0
var page=0
const ROWS=3
const SEAL=Color("923e2c")
const GREEN=Color("16453f")
const BRASS=Color("c59b58")
const PAPER=Color("f3e7c8")
const SMOKE=Color("675842")

func toggle(g):
	opened=not opened
	g.hits.clear()
	g.tiptime=0
	if opened:
		tab=0
		page=0
		var pin=pin_key(g)
		for row in entries(g):
			if row.id==pin and row.group!=2:
				tab=row.group
				break
		var visible=visible_rows(g)
		for i in visible.size():
			if visible[i].id==pin:
				page=int(i/ROWS)
				break
	g.sound_mark("unroll" if opened else "page")

func tick(dt):
	extent=move_toward(extent,1. if opened else 0.,dt*4.6)

func reset():
	extent=0.
	opened=false

func section(g,n):
	tab=n
	page=0
	g.hits.clear()
	g.sound_mark("page")

func flip(g,n):
	page+=n
	g.hits.clear()
	g.sound_mark("page")

# 历史进度把地点当作案号，兼容换地点和递状。旧档两种灯任务同名时优先保留已接师门差事。
func pin_key(g):
	var key=str(g.s.get("task_pin",""))
	if key in ["sizhou","huaishui","bell"]:
		var h=g.s.get("harbor",{})
		if h.get("petition",0):return ""
		return "danei" if int(h.get("bell",0))==3 else "bell"
	if key=="lamp" and not g.s.get("task_pin_version",0):
		if g.s.get("lamp_job",0) in [0,4] and g.c1v() in range(4,10) and not g.has_clue("lamp"):
			return "proof_lamp"
	return key

func pin_row(g,id):
	g.s.task_pin="" if pin_key(g)==id else id
	g.s.task_pin_version=2
	g.save()
	toggle(g)

func goal(g):
	var c=g.c1v()
	if c<10:
		var hint=g.c1_hint()
		if c==0:hint="云汀渡 · 渡口，找周小舟听他说沉船那夜的事。"
		if c==5 and int(g.s.tick)%6<4 and not g.lflag("won_sizhai"):hint="山河图 → 淮南泗水 → 水寨，等到申时再登栈桥。"
		var detail=g.CH.GOALS[c][1]
		if c==1:
			var n=int(g.has_clue("gou"))+int(g.has_clue("aniu"))+int(g.has_clue("xunhe"))
			detail="口供 %d / 3　"%n+("阿牛已押往泗州，仍可前去探视。" if g.s.get("aniu_jailed",0) else "距押送还有 %d 个时辰，留两个时辰递状。"%g.case_remaining())
		if c in [8,9]:
			var found=0
			for code in g.SIDE_PROOFS:
				if g.has_clue(code):found+=1
			detail="旁证 %d / 3　"%found+("三份旁证已齐，可到芦苇滩交账。" if found==3 else "交账后无法补查。要替脚夫追到底，先看支线委托。")
		return ["沉船引 · "+g.CH.GOALS[c][0],hint,detail]
	if g.s.stage>=3:
		var h=g.s.get("harbor",{})
		var lead=g.c1_hint()
		if h.get("petition",0):lead="船户的状纸已入册。可继续巡山、拜师或走访故人。"
		return ["两案已结",lead,"沉船案和粮案已结。渡口余事可自行决定是否追查。"]
	if g.s.stage==0:return ["粮舟旧案 · 干票","云汀渡 · 点镇中「追查干票」，查另一批赈粮。","郁记走的是水路，江六手里的渡票却一点也没湿。"]
	if g.s.stage==2:return ["粮舟旧案 · 定夺","云汀渡 · 点镇中「定夺余粮去向」。","运粮车队已经截下。"]
	return ["粮舟旧案 · 余粮","云汀渡 · 点镇中「追缴余粮」，截住运粮车队。","出发前可在茶肆补给，或去听雨楼整备武学。"]

func row(id,title,state,where,step,group=0):
	return {"id":id,"title":title,"state":state,"where":where,"step":step,"group":(2 if state=="已完成" else group)}

func entries(g):
	var s=g.s
	var list=[]
	var complete=[]
	var spare=[]
	for job in g.REL.QUESTS:
		var st=g.quest_st(job.id)
		var who=g.REL.name_of(job.giver)
		var home={"laofeng":"老冯茶肆","xiaoliu":"渡口","shenqinghe":"听雨楼","chenmochi":"听雨楼"}[job.giver]+" · "+who
		var name=job.name
		if st==2:
			complete.append(row(job.id,name,"已完成",home,"已交差　"+job.reward))
		elif st==0:
			spare.append(row(job.id,name,"可接",home,"见到"+who+"，选「问委托 · "+name+"」。"))
		elif g.quest_ready(job):
			list.push_front(row(job.id,name,"可交差",home,"事情办妥了。回去找"+who+"交差，领取谢礼。"))
		else:
			match job.id:
				"q_paotui":list.append(row(job.id,name,"进行中","老冯茶肆 · 老冯","见老冯，选「替小六捎个口信」。"))
				"q_tangshui":
					var jailed=g.c1v() in range(1,10) or s.get("c1end","")=="rob"
					if jailed and g.c1v()==1:
						list.append(row(job.id,name,"进行中","泗州城 · 阿牛" if s.get("aniu_jailed",0) else "巡检司 · 阿牛","探视阿牛，隔着栅栏问话。"))
					elif not g.lflag("aniu_hint"):
						list.append(row(job.id,name,"进行中","渡口 · 小六","与小六闲谈，打听阿牛的心事。"))
					else:
						var loc=("泗州城" if s.get("aniu_jailed",0) else "巡检司") if jailed else "渡口"
						list.append(row(job.id,name,"进行中",loc+" · 阿牛","和阿牛聊聊，提起冯掌柜的酸梅汤。"))
				"q_yao":list.append(row(job.id,name,"进行中","老冯茶肆 · 买酒备药","买一包金疮药，带回听雨楼交给沈青禾。"))
				"q_shijian":list.append(row(job.id,name,"进行中","听雨楼 · 入堂习武","先拜入门下，再去石坪切磋。" if s.master.is_empty() else "到石坪切磋，取胜后回禀陈墨池。"))
	if not s.token:spare.append(row("letter","灯下求援","可接","云汀渡 · 西南","点「灯下求援」，听缆工阿禾说说家里的事。"))
	else:complete.append(row("letter","灯下求援","已完成","云汀渡 · 阿禾","求援信送过了江，对岸又点亮了灯。"))
	if s.get("side2",0):complete.append(row("post","旧馆门柱","已完成","问川馆旧址 · 阿桐","你已在旧馆门前作出了选择。"))
	elif s.stage==1:spare.push_front(row("post","旧馆门柱","限时","云汀渡 · 西侧","追缴余粮前，点「旧馆门柱」见阿桐。"))
	if g.c1v()>=1:
		for j in 3:
			var code=g.SIDE_PROOFS[j]
			var proof_id="proof_lamp" if code=="lamp" else code
			var title=["验看伤布","辨认灯号","领钱的票子"][j]
			var place=["听雨楼 · 沈青禾","淮水 · 柳三娘" if g.c1v() in range(4,10) else "听雨楼 · 柳三娘","汴京 · 钱掌柜"][j]
			if g.has_clue(code):complete.append(row(proof_id,title,"已完成",place,"已将旁证记入沉船案。"))
			elif g.side_ready(j):list.append(row(proof_id,title,"旁证",place,["问阿牛的伤布。","到岸边辨认灯号。","追问那张领钱票。"][j]+"交账前可查。"))
			elif j==1 and g.c1v() in range(4,10) and not g.has_clue("siyan"):
				list.append(row(proof_id,title,"旁证","淮南泗水 · 淮水","先问周小舟白漆船的货，再找柳三娘认灯。"))
	var ravine=g.gorge.task(g,self)
	if ravine.group==2:complete.append(ravine)
	elif s.gorge==0:spare.push_front(ravine)
	elif list.is_empty() or list.front().state!="可交差":list.push_front(ravine)
	else:list.append(ravine)
	if g.delivery.rope_ready(s):
		var rope=g.delivery.rope_task(g,self)
		if rope.group==2:complete.append(rope)
		else:list.push_front(rope)
	var rice=g.delivery.task(g,self)
	if s.rice==6:complete.append(rice)
	elif s.rice==0:spare.append(rice)
	else:list.push_front(rice)
	if s.rice==6:
		var bowl=g.bowl_story.task(g,self)
		if s.bowl==5:complete.append(bowl)
		elif not s.bowl:list.append(bowl)
		else:list.push_front(bowl)
	list.append_array(spare)
	if s.master.is_empty():
		list.append(row("join","拜入听雨楼","可接","听雨楼 · 入堂习武","拜师后可同时接取正堂差事和巡山帖。",1))
	else:
		for i in mini(s.storm,5):complete.append(row("order"+str(i),g.ORDERS[i][0],"已完成","听雨堂","此事已了，记功 "+str(g.ORDERS[i][4])+"。"))
		if s.storm<5:
			var i=int(s.storm)
			var dest="听雨楼 · 听雨堂"
			var state="可接"
			var step="从「入堂习武」进听雨堂，向师父领命。"
			if s.assignment=="done":
				state="可交差"
				step="回听雨堂向师父复命，领贡献和钱文。"
			elif i==4:
				state="待定夺"
				step="回听雨堂决定如何处置残册。"
			elif s.assignment=="order":
				state="进行中"
				if i<3:dest="渡外山林 · "+g.TRAILS[i]
				step=["在青竹林接回落单的药童。","截下运送假印的人。","找到二师兄，查清真相。","回听雨堂，守住正堂。"][i]
			list.append(row("order"+str(i),g.ORDERS[i][0],state,dest,step,1))
		var j=int(s.patrols)%3
		list.append(row("patrol","巡山 · "+g.JOB_LABEL[j],["可接","进行中","可交差"][s.patrol],"渡外山林 · "+g.TRAILS[j] if s.patrol==1 else "听雨楼 · 听雨堂",["向师父领巡山帖，可与正堂差事同行。","沿山路前行，选「巡山」完成差事。","回听雨堂交巡山帖，领取贡献。"][s.patrol],1))
		var lamp=g.lantern.task(g,self)
		if s.lamp_job==4:complete.append(lamp)
		elif s.lamp_job:list.push_front(lamp)
		else:list.append(lamp)
		if s.patrols>0:complete.append(row("patrol_log","巡山帖","已完成","听雨堂","已回堂复命 %d 次。"%s.patrols))
	if g.c1v()==10:complete.push_front(row("ship","沉船引","已完成","芦苇滩",g.CH.ending_of(s).get("name","已交账")))
	if s.stage>=3:complete.push_front(row("grain","粮舟旧案","已完成","云汀渡","余粮已有了去处。"))
	if s.has("harbor"):
		var h=s.harbor
		if s.stage>=3 and not h.get("bell",0):list.push_front(row("bell","无声渡船","可接","泗州城 · 魏铎","去问捕头，哪条船夜里过渡却没响铃。"))
		if h.get("petition",0):complete.append(row("petition","船户申状","已完成","大内门外","杜简已将状纸入册。"))
		if h.get("bell",0)==1:list.push_front(row("bell","无声渡船","寻铜铃","淮水 · 孙九娘","到背水处下篙，把铜铃交还泗州捕头。"))
		elif h.get("bell",0)==2:list.push_front(row("bell","无声渡船","交证物","泗州城 · 魏铎","将断舌铜铃交给捕头。"))
		elif h.get("bell",0)==3:
			if not h.get("petition",0):list.push_front(row("danei","船户申状","递状","大内 · 杜简","替船户在宫墙外呈递诉状。"))
			complete.append(row("bell","无声渡船","已完成","泗州城","铜铃已还。"))
		if h.get("escort",0):list.push_front(row("escort","送药入城","可交差","泗州城 · 魏铎","请捕头给药车验印。"))
	list.append_array(complete)
	return list

func visible_rows(g):
	var out=[]
	for r in entries(g):
		if r.group==tab:out.append(r)
	return out

func tracked(g):
	var key=pin_key(g)
	if key!="":
		for r in entries(g):
			if r.group!=2 and r.id==key:return r
	return {}

func spindle(g,x,top,bottom):
	g.box(Rect2(x-6,top-10,12,bottom-top+20),Color("472b1b"))
	g.box(Rect2(x-3,top-10,3,bottom-top+20),BRASS)
	for y in [top-7,bottom-4]:
		g.box(Rect2(x-9,y,18,11),GREEN)
		g.border(Rect2(x-9,y,18,11),BRASS)

func draw(g):
	if extent<=0. and not opened:
		var rect=Rect2(29,146,69,102)
		var over=g.hot(rect.grow(6),toggle.bind(g))
		g.box(rect.grow(3),GREEN)
		g.paper(rect,Color("fff3cf") if over else PAPER)
		for y in [144,244]:
			g.box(Rect2(22,y,83,8),Color("513221"))
			g.box(Rect2(26,y+1,75,2),BRASS)
		g.border(rect.grow(-5),BRASS)
		g.label("任",29,175,30,SEAL,69,g.brush)
		g.label("务",29,209,30,SEAL,69,g.brush)
		g.seg(Vector2(88,248),Vector2(88,263),SEAL,3.)
		g.draw_circle(Vector2(88,262),5.,BRASS)
		for i in 5:g.seg(Vector2(88,265),Vector2(82+i*3,279),SEAL,2.)
		return
	g.hits.clear()
	var u=1.-pow(1.-extent,3.)
	var edge=49.+u*653.
	g.box(Rect2(0,0,1280,960),Color(.04,.10,.09,.28*u))
	var rect=Rect2(37,91,edge-37,763)
	g.box(Rect2(42,99,edge-35,764),Color(0,0,0,.18))
	g.paper(rect,PAPER)
	for y in [91,837]:
		g.box(Rect2(37,y,edge-37,17),GREEN)
		g.box(Rect2(37,y+7,edge-37,2),BRASS)
	spindle(g,38,91,854)
	spindle(g,edge,91,854)
	if not opened or extent<.99:return
	g.hot(Rect2(0,0,1280,960),toggle.bind(g))
	g.hot(rect,ignore_click)
	g.label("江 湖 事",78,153,43,GREEN,213,g.brush,HORIZONTAL_ALIGNMENT_LEFT)
	g.label(g.clock_label(),266,155,19,SMOKE,264)
	g.button("收 卷",554,132,106,44,toggle.bind(g),2,true,20)
	g.seg(Vector2(73,190),Vector2(664,190),BRASS,1.5)
	var story=goal(g)
	g.box(Rect2(74,211,74,39),SEAL)
	g.label("主线",74,231,21,g.LIGHT,74)
	var active=tracked(g)
	g.label(story[0],163,231,28,GREEN,370 if active.is_empty() else 267,g.font,HORIZONTAL_ALIGNMENT_LEFT)
	if not active.is_empty():g.button("取消追踪",435,210,117,42,pin_row.bind(g,active.id),2,true,18)
	g.button("行记",561,210,99,42,g.go.bind("journal"),0,true,20)
	g.label(story[1],75,279,23,SEAL,588,g.font,HORIZONTAL_ALIGNMENT_LEFT)
	g.para(story[2],76,319,580,20,SMOKE,2)
	for i in 3:
		g.button(["支线委托","师门差事","已完成"][i],74+i*201,386,185,46,section.bind(g,i),0 if tab==i else 2,true,22)
	var rows=visible_rows(g)
	var pages=maxi(1,ceili(rows.size()/float(ROWS)))
	page=clampi(page,0,pages-1)
	if rows.is_empty():g.label("卷上尚无记录" if tab==2 else "眼下没有未了的差事",77,582,24,SMOKE,582)
	for i in mini(ROWS,rows.size()-page*ROWS):
		var r=rows[page*ROWS+i]
		var y=445+i*100
		var chosen=pin_key(g)==r.id and r.group!=2
		var area=Rect2(73,y,591,95)
		var over=false
		if r.group!=2:over=g.hot(area,pin_row.bind(g,r.id))
		if over or chosen:g.box(area,Color(.66,.44,.16,.13))
		var color=SEAL if r.state in ["限时","可交差","待定夺"] else GREEN
		g.border(Rect2(78,y+11,86,32),color)
		g.label(r.state,78,y+27,19,color,86)
		g.label(r.title,178,y+27,23,g.INK,216,g.font,HORIZONTAL_ALIGNMENT_LEFT)
		g.label(r.where,400,y+27,20,color,257,g.font,HORIZONTAL_ALIGNMENT_RIGHT)
		g.label(r.step,81,y+67,20,SMOKE,509 if tab!=2 else 576,g.font,HORIZONTAL_ALIGNMENT_LEFT)
		if tab!=2:g.label("取消" if chosen else "追踪",596,y+67,19,SEAL,60)
		g.seg(Vector2(77,y+95),Vector2(661,y+95),Color("ceb78e"))
	g.label("点一条差事，地图下方会提示去向。" if tab!=2 else "已办妥的事会留在卷中。",77,785,18,SMOKE,322,g.font,HORIZONTAL_ALIGNMENT_LEFT)
	g.button("上页",417,765,78,42,flip.bind(g,-1),2,page>0,18)
	g.label("%d / %d"%[page+1,pages],496,786,19,GREEN,82)
	g.button("下页",580,765,78,42,flip.bind(g,1),2,page+1<pages,18)

func ignore_click():
	pass

func focus(g,normal):
	var active=tracked(g)
	if active.is_empty():return normal
	var where=active.where
	if active.id=="bell":return "huaishui" if g.s.harbor.get("bell",0)==1 else "sizhou"
	for key in ["渡口","听雨楼","听雨堂","老冯茶肆","巡检司","渡外山林","泗州城","汴京","淮南泗水","淮水"]:
		if where.begins_with(key):return {"渡口":"dock","听雨楼":"hall","听雨堂":"hall","老冯茶肆":"tea","巡检司":"jail","渡外山林":"woods","泗州城":"sizhou","汴京":"bianjing","淮南泗水":"huaishui","淮水":"huaishui"}[key]
	return active.id
