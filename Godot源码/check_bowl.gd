extends RefCounted
var g
var h
var bad=false
func check(ok,msg):
	if bad or ok:return
	bad=true
	push_error("BOWL_FAIL "+msg+" "+g.screen+" "+str(g.s.bowl))
	g.get_tree().quit(1)
func meet():
	g.at_place("tea");g.meet_local("laofeng")
func run(game):
	g=game;h=g.bowl_story
	g.profile.bank=9
	g.new_life(1)
	g.answer(0);g.answer(0);g.answer(0)
	g.choose_era();g.pick_era(1);g.check_enter()
	g.test_arrival()
	meet();g.local_act("bowl")
	check(g.screen=="meet","not early")
	g.local_act("rice")
	for k in ["take","walk","check","split"]:g.delivery.choose(g,k)
	meet();g.local_act("rice")
	for k in ["collect","wait","finish"]:g.delivery.choose(g,k)
	meet()
	await g.snap("00_饭后")
	g.local_act("bowl")
	await g.snap("01_多了一只")
	h.pick(g,"start")
	await g.snap("02_寻访")
	g.test_click(628,350)
	await g.snap("03_灶台")
	g.test_click(245,400)
	check(g.s.bowl==2 and g.s.b_marks==3,"click")
	if bad:return
	g.quit_to_title();g.resume(1,false)
	await g.snap("04_东坡")
	g.test_click(457,451)
	h.pick(g,"watch")
	h.pick(g,"bond")
	check(g.s.bowl==3 and g.s.tick%6==5,"two only")
	h.pick(g,"more")
	await g.snap("05_桥脚")
	g.test_click(980,480)
	h.pick(g,"watch")
	await g.snap("06_丁九")
	check(g.s.b_marks==7 and g.s.bowl==3,"marks")
	var start=g.s.duplicate(true)
	for act in ["replace","account","bond"]:
		g.s=start.duplicate(true)
		h.enter(g)
		h.pick(g,act)
		check(g.s.bowl==4 and g.s.b_end==["replace","account","bond"].find(act)+1,"outcome")
		if act!="replace":
			h.pick(g,"read")
			check(g.s.coin==start.coin,"early")
			h.pick(g,"sleep")
		h.pick(g,"read")
		h.pick(g,"read")
		check(g.s.coin==start.coin+12 and h.task(g,g.scroll_book).group==2,"once")
		if bad:return
	await g.snap("07_轮值")
	h.pick(g,"work")
	g.quit_to_title();g.resume(1,false)
	h.enter(g);h.pick(g,"work")
	check(g.s.coin==start.coin+24 and g.s.tick%6==1,"daily")
	g.travel(5)
	var old=g.s.virtue
	h.pick(g,"donate")
	check(g.s.virtue==old+1 and g.s.coin==start.coin+24,"donate")
	g.travel(6)
	h.enter(g);h.pick(g,"donate")
	check(g.s.virtue==old+1,"once donation")
	if bad:return
	print("BOWL_OK three clues, endings, meal to new job, no repeated gains, save")
	g.get_tree().quit()
