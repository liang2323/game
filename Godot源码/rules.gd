extends RefCounted
var title=""
var hints=[]
var accept=Callable()
var return_to=""
var reading=false

func init(s):
	for k in ["raw_herbs","outdoor","gate_pending","guard_dead","ferry_help","crew_resent","proof_use","casework"]:
		s[k]=int(s.get(k,0))
	if s.get("gate_result","")=="kill":s.guard_dead=1
	if not s.has("admission"):
		s.admission=int(s.contrib+s.spent>=12 and not s.get("master","").is_empty())
	if not s.has("aff"):s.aff={}
	if not s.has("street_days"):s.street_days={}
	if not s.has("rep"):s.rep={}
	if not s.has("harbor"):s.harbor={}
	if not s.get("friend",0):s.ally_blade=0
	if s.guard_duels>0 and s.get("gate_result","")=="" and not s.get("gate_breached",0) and not s.get("gate_fixed",0):s.gate_pending=1
	s.gate_fixed=1

func due(g,cost):
	var s=g.s
	var lines=[]
	if g.c1v() in [1,2,3] and not s.get("aniu_jailed",0) and g.case_remaining()<=cost:
		lines.append("阿牛将被押往泗州，探监要改道。")
	if s.rice in [1,2,3] and s.tick<=s.r_due and s.tick+cost>s.r_due:
		lines.append("东坡送米会逾期，脚钱少十二文。")
	if s.lamp_job in [1,2] and s.tick<=s.lamp_due and s.tick+cost>s.lamp_due:
		lines.append("错过接药的船，只能去渡口取余药。")
	return lines

func ask(g,what,cost,cb,always=false,extra="",fed=false):
	hints=due(g,cost)
	if not always and hints.is_empty():return false
	title=what
	return_to=g.screen
	reading=return_to=="school" and g.discipline.school_view
	var t=g.s.tick+cost
	hints.push_front("耗%d格，至第%d日%s时。"%[cost,g.day(t),g.ways.HOURS[t%6]])
	if extra!="":hints.append(extra)
	if not fed and int((g.s.food_clock+cost)/3)>(g.s.ration if g.s.auto_food else 0):hints.append("途中缺粮，记得提前备饭。")
	accept=cb
	g.go("confirm_time")
	return true
func answer(g,mode):
	if g.screen!="confirm_time":return
	var cb=accept
	accept=Callable()
	g.go(return_to)
	if reading:g.discipline.reading(true)
	if mode==1:cb.call()
	elif mode==2:
		g.discipline.reading(false)
		g.discipline.gain(g.s,1,0)
		g.log_entry("书房短练，实战经验加一。")
		g.travel()
		g.discipline.school_feedback="温习了一遍步法。实战经验 +1。"
func draw(g):
	if return_to=="school":g.bg("scenes",2,.30)
	else:g.draw_texture_rect(g.ways.INN,Rect2(0,0,1280,960),false)
	g.frame(Rect2(168,154,944,647))
	g.label(title,230,234,41,g.TEAL,820,g.brush)
	g.seg(Vector2(229,286),Vector2(1050,286),g.EDGE)
	for i in hints.size():
		g.label(hints[i],230,337+50*i,26,g.RED if hints[i].contains("将") or hints[i].contains("错过") or hints[i].contains("逾期") else g.INK,813,g.font,HORIZONTAL_ALIGNMENT_LEFT)
	g.button("先不去",229,683,238,62,answer.bind(g,0),2)
	if reading:g.button("只练一格",519,683,238,62,answer.bind(g,2),0,due(g,1).is_empty(),23)
	g.button("照此办理",806,683,238,62,answer.bind(g,1),1)

func new_watch(s):
	return s.get("guard_dead",0)>0 or s.heat>=3 or s.get("gate_result","")=="ko"
func guard(s):
	if s.guard_dead:return "接防校尉"
	return "巡检弓手" if new_watch(s) else "守城士兵"
func party_ok(g):
	var s=g.s
	return s.friend or (s.heat<3 and not s.crew_resent and (g.aff0("zhouxiaozhou")>=29 or s.ferry_help or s.lamp_end==3 or s.rice>=4))
func crew(g):
	var s=g.s
	if s.friend:return "我自备口粮。车钱算两人，淮上我能帮你掌舵，只收一人船钱。"
	if s.heat>=3:return "官差盯着我家。先去巡检司销了缉令，再来渡口吧。"
	if s.crew_resent:return "你动了无辜的人。我先回家了。帮渡口干两回活，咱们再谈。"
	if not party_ok(g):return "先帮我补回渔网，或细谈沉船那夜的事。好感达到二十九也能同行。"
	return "我认得淮上的船家。咱俩同船，只收一人船钱。我自己带饭。"
func offend(g):
	var s=g.s
	if not s.get("friend",0):return
	s.friend=0
	s.ally_blade=0
	s.crew_resent=2
	s.aff["zhouxiaozhou"]=maxi(-20,g.aff0("zhouxiaozhou")-12)
	g.log_entry("周小舟见你伤人，独自回了渡口。")
	g.message("周小舟不肯再同行。可去渡口帮工弥补。")
func help_crew(g):
	var s=g.s
	if g.screen!="meet" or g.local_person!="zhouxiaozhou" or g.site not in ["dock","huaishui"]:return
	if int(s.get("net_day",0))==g.day(s.tick):return
	s.net_day=g.day(s.tick)
	s.crew_resent=maxi(0,s.crew_resent-1)
	s.ferry_help=1
	g.travel()
	g.chat_apply({"aff":{"zhouxiaozhou":4},"log":"替周家补网。他说，淮上的船钱算他的。"})
	g.leave_person()
	g.message("还要再来帮一天。" if s.crew_resent else "渔网补好了。周小舟好感 +4。")

func study(g,days):
	if g.screen!="school" or g.s.master.is_empty():return
	ask(g,"书房研习 · %d 日"%days,6*days,g.discipline.study_days.bind(g,days),true,"门中管饭，不动干粮。修为与贡献各加%d。"%int(days*3/5),true)
func heal_meal(s):
	var thin=s.missed>=3
	s.food_clock=0
	s.missed=0
	s.outdoor=int(thin)
func reset_meal(s):
	s.food_clock=0
	s.missed=0
	s.outdoor=0

func finish_gate(g,key):
	var s=g.s
	if g.screen!="gate_in" or not s.gate_pending or key not in ["ko","kill","leave"]:return
	s.gate_pending=0
	s.gate_result=key
	s.gate_breached=int(key!="leave")
	if key=="leave":
		g.log_entry("城门收手，替守兵拾起长枪，退回镇上。")
		g.save()
		g.go("world")
		return
	if key=="kill":
		s.guard_dead=1
		g.repute(0,6,3,4)
		g.log_entry("击杀守兵，巡检司调来新兵接防。通缉加四。")
	else:
		g.repute(0,0,0,1)
		g.log_entry("击晕守兵闯关，城门换岗。通缉加一。")
	g.save()
	g.go("gate_in")
func witness(g):
	if g.screen!="story" or g.site!="gate" or not new_watch(g.s) or g.c1v()!=1 or g.has_clue("xunhe"):return
	g.sd_open("watch_note")
func pick_herbs(g,key):
	var s=g.s
	if g.screen!="harvest" or s.raw_herbs<=0:return
	var count=s.raw_herbs
	if key=="gift" and (count<2 or s.mercy):return
	var line=""
	if key=="sell":
		s.coin+=count*4
		line="药商收下药草，得%d文。"%(count*4)
	elif key=="gift":
		s.mercy=1
		g.repute(1,0,1,0)
		line="为乡亲送药，善德 +1。"
	elif key=="make":
		s.items[0]+=1
		line="捣成一包金疮药。"
	else:return
	s.raw_herbs=0
	g.log_entry(line)
	g.save()
	g.sound_mark("reward")
	g.flash=line
	g.hits.clear()
