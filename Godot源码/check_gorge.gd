extends RefCounted
var g
var h
var bad=false

func check(test,why):
	if bad or test:return
	bad=true
	push_error("GORGE_FAIL "+why+" "+g.screen+" "+str(g.s.get("gorge",-1)))
	g.get_tree().quit(1)
func read():
	for i in 20:
		if g.screen!="gorge" or h.current>=h.lines.size():return
		g.tw=1000.
		g.next_line()
func pick(key):
	if bad:return
	read()
	check(g.screen=="gorge" and h.options.any(func(a):return a[1]==key),key)
	if not bad:h.choose(g,key)
func tea():
	g.at_place("tea")
	g.meet_local("laofeng")
	g.local_act("tiger")
func reset(data):
	g.s=data.duplicate(true)
	g.go("world")
func climb():
	g.go("woods")
	h.mountain(g)
func duel(label,lose=false):
	if bad:return
	g.road_combat()
	var f=g.fight
	f.set_process(false)
	check(g.screen=="battle",label+" start")
	if lose:
		f._end(false)
	else:
		f.set_auto(true)
		var shot=false
		var moves=[]
		for i in 3400:
			f._process(.025)
			if f.phase==2 and f.mover!=f.hero and not moves.has(f.move_name):
				moves.append(f.move_name)
			if not shot and f.phase==2 and f.mover!=f.hero and f.elapsed/f.duration>.34:
				await g.snap(label)
				shot=true
			if f.phase==3:break
		check(f.phase==3 and f.won,label+" outcome")
		print("DUEL ",label," ",moves)
		if label=="06_虎扑":check(moves.size()>=2,"animal variety")
	f._continue()
	await g.get_tree().process_frame

func run(game):
	g=game
	h=g.gorge
	g.profile.bank=9
	g.new_life(1)
	g.answer(0);g.answer(0);g.answer(0)
	g.choose_era();g.pick_era(1);g.check_enter()
	g.test_arrival()
	var start=g.s.duplicate(true)
	g.at_place("tea")
	g.meet_local("laofeng")
	await g.snap("00_老冯")
	for hit in g.hits:
		if hit[1].get_method()=="local_act" and hit[1].get_bound_arguments()==["tiger"]:
			var pos=hit[0].get_center()
			g.test_click(pos.x,pos.y)
			break
	check(g.screen=="gorge","click tiger")
	if bad:return
	g.tw=999.
	await g.snap("01_空碗")
	pick("accept")
	g.go("woods")
	await g.snap("02_入峡")
	g.test_click(1032,161)
	pick("enter")
	check(g.s.gorge==2 and g.s.tick==start.tick+1,"time")
	if bad:return
	g.tw=999.
	await g.snap("03_护崽")
	pick("tracks");pick("look");pick("knot");pick("look")
	read()
	await g.snap("04_活结")
	pick("free")
	g.next_line();g.next_line();g.tw=1000.
	await g.snap("04_田七")
	g.quit_to_title()
	await g.snap("04_继续游戏")
	g.test_click(226,520)
	check(g.screen=="world","direct resume")
	check(g.s.gorge==3 and g.s.g_signs==3 and g.s.g_path==1,"save")
	g.go("world");g.scroll_book.toggle(g)
	for i in 18:await g.get_tree().process_frame
	await g.snap("05_卷轴")
	climb();read()
	await g.snap("05_粮车")
	pick("expose")
	tea();pick("speak")
	var virtue=g.s.virtue
	check(g.s.g_end==2 and g.s.items[0]==start.items[0]+2 and virtue==start.virtue+4,"confession")
	if bad:return
	tea();read()
	check(g.s.gorge==5,"no early reward")
	g.travel(6)
	tea()
	g.tw=999.
	await g.snap("08_热面")
	check(g.s.gorge==6 and h.task(g,g.scroll_book).group==2,"followup")
	tea();check(g.s.virtue==virtue,"once")
	g.go("woods");g.explore(2)
	g.enemies_out=["猛虎"]
	g.road_combat()
	var fight=g.fight
	fight.set_process(false)
	check(fight.hero.gauge>.87,"head start")
	fight._end(false);fight._continue()
	await g.get_tree().process_frame
	reset(start)
	g.s.patrol=1
	g.s.assignment="order"
	climb();pick("enter");pick("strike")
	await duel("暂退",true)
	check(g.s.gorge==2 and g.s.patrol==1 and g.s.assignment=="order","retry")
	climb();pick("strike")
	await duel("06_虎扑")
	if bad:return
	pick("cart");g.tw=1000.;await g.snap("07_关前");pick("bandits");await duel("07_截车")
	if bad:return
	tea();pick("open")
	check(g.s.coin==start.coin+36 and g.s.g_end==1 and g.s.assignment=="order" and g.s.patrol==1,"open ledger")
	reset(start)
	climb();pick("enter");pick("knot");pick("look");pick("free");pick("cart")
	pick("hush")
	g.quit_to_title();g.resume(1,false)
	check(g.s.coin==start.coin+80 and g.s.heat==2 and g.s.gorge==4,"bribe")
	tea();pick("paid");g.travel(6);tea()
	check(g.s.gorge==6 and g.s.g_end==3 and g.s.heat==3,"witness")
	tea();check(g.s.heat==3,"no duplicate heat")
	g.at_place("dock");g.meet_local("xiaoliu");g.local_act("witness")
	pick("notice")
	g.at_place("gate");g.meet_local("guard");g.local_act("witness")
	g.tw=100.
	await g.snap("09_过路钱")
	pick("refund")
	check(g.s.g_notice and g.s.heat==1 and g.s.g_amends==1 and g.s.coin==start.coin and g.s.evil==4,"refund")
	tea();g.at_place("gate");g.meet_local("guard");g.local_act("witness")
	read()
	check(h.options.size()==1,"no repeat")
	g.at_place("dock");g.meet_local("xiaoliu");g.local_act("witness")
	pick("afloat")
	g.quit_to_title();g.resume(1,false)
	check(g.s.g_notice==3,"moving post")
	if bad:return
	print("GORGE_OK 3 endings, delayed return, fight + peaceful, save, escape, pursuit, no double rewards")
	g.get_tree().quit()
