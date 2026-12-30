extends RefCounted
var g
var h
var init_data
var bad=false
func check(ok,label):
	if ok or bad:return
	bad=true
	push_error("RICE_FAIL "+label+" "+g.screen+" "+str(g.s.rice))
	g.get_tree().quit(1)
func pick(key):
	if bad:return
	check(g.screen=="delivery" and h.actions.any(func(a):return a[1]==key and a[3]),key)
	if not bad:h.choose(g,key)
func visit(where="tea",id="laofeng"):
	g.at_place(where)
	g.meet_local(id)
	g.local_act("rice")
func reset():
	g.s=init_data.duplicate(true)
	g.go("world")
	visit()
	pick("take")
func shot(name):
	g.tw=99.
	await g.snap(name)
func duel(lose):
	pick("fight")
	if bad:return
	g.road_combat()
	check(g.screen=="battle","battle")
	var f=g.fight
	f.set_process(false)
	if lose:f._end(false)
	else:
		f.set_auto(true)
		for i in 3200:
			f._process(.025)
			if f.phase==3:break
		check(f.phase==3 and f.won,"win")
	f._continue()
	await g.get_tree().process_frame
func run(game):
	g=game
	h=g.delivery
	g.profile.bank=9
	g.new_life(1)
	g.answer(0);g.answer(0);g.answer(0)
	g.choose_era();g.pick_era(1);g.check_enter()
	g.test_arrival()
	g.s.patrol=1
	g.s.assignment="order"
	init_data=g.s.duplicate(true)
	g.at_place("tea")
	g.meet_local("laofeng")
	await shot("00_老冯")
	for hit in g.hits:
		if hit[1].get_method()=="local_act" and hit[1].get_bound_arguments()==["rice"]:
			var pt=hit[0].get_center()
			g.test_click(pt.x,pt.y)
			break
	check(g.screen=="delivery","入口")
	if bad:return
	await shot("01_送米")
	g.test_click(520,729)
	check(g.s.rice==1,"接单")
	await shot("02_走法")
	h.leave(g)
	visit("hall","shenqinghe")
	await shot("03_出诊")
	pick("doctor")
	check(g.s.r_help==1 and g.s.tick==1,"doctor")
	visit()
	pick("cart")
	check(g.s.coin==42 and g.s.rice==2 and g.s.tick==2,"cart")
	await shot("04_路卡")
	g.quit_to_title();g.resume(1,false)
	await shot("05_续程")
	g.test_click(457,452)
	pick("check")
	check(g.s.rice==3 and g.s.tick==2,"verify")
	if bad:return
	await shot("06_断桥")
	pick("bridge")
	check(g.s.rice==4 and g.s.r_end==3 and g.s.r_pay==30 and g.s.tick==3,"bridge")
	visit();await shot("07_收条")
	pick("collect")
	h.choose(g,"collect")
	check(g.s.coin==72,"no double")
	pick("wait")
	check(g.s.tick==6 and g.s.rice==5,"tomorrow")
	await shot("08_回信")
	pick("finish")
	check(h.task(g,g.scroll_book).group==2 and h.discount(g.s),"end")
	g.quit_to_title();g.resume(1,false)
	check(g.s.rice==6 and g.s.patrol==1 and g.s.assignment=="order","not disrupted")
	g.at_place("tea");g.open_shop("chasi")
	await shot("09_茶价")
	g.shop_buy(1)
	check(g.s.coin==70 and g.bag0("tea")==1,"price")
	reset()
	g.s.coin=0
	h.open_page(g)
	h.choose(g,"cart")
	check(g.s.rice==1 and g.s.coin==0,"no cash")
	h.leave(g)
	visit("dock","xiaoliu")
	await shot("10_水路")
	pick("mend")
	check(g.s.r_trip==3 and g.s.tick==3,"boat")
	await duel(true)
	check(g.s.r_lost==1 and g.s.rice==2 and g.s.tick==4,"lost")
	g.quit_to_title();g.resume(1,false)
	h.lane(g)
	await duel(false)
	check(g.s.r_check==3 and g.s.rice==3,"retry")
	pick("whole")
	check(g.s.r_late==1 and g.s.r_pay==18,"late")
	if bad:return
	visit();pick("collect")
	check(g.s.coin==18,"late pay")
	reset();pick("walk");pick("pay")
	g.quit_to_title();g.resume(1,false)
	h.lane(g)
	pick("split")
	visit();pick("collect");pick("wait");pick("finish")
	check(g.s.coin==76 and g.s.r_end==2 and not h.discount(g.s),"split")
	check(h.rope_ready(g.s),"story link")
	g.at_place("dock");g.meet_local("xiaoliu");g.local_act("waterpost")
	pick("follow")
	await shot("11_浮桩")
	pick("pull")
	await shot("12_钱匣")
	var box=g.s.duplicate(true)
	pick("share")
	g.quit_to_title();g.resume(1,false)
	g.at_place("dock");g.meet_local("xiaoliu");g.local_act("waterpost")
	h.choose(g,"share")
	check(g.s.coin==84 and g.s.r_rope==4 and h.rope_task(g,g.scroll_book).group==2,"refund once")
	g.s=box
	g.at_place("dock");g.meet_local("xiaoliu");g.local_act("waterpost")
	pick("carry")
	g.at_place("gate");g.meet_local("guard");g.local_act("waterpost")
	await shot("13_交印")
	pick("seal")
	check(g.s.r_rope==3 and g.s.coin==76 and h.discount(g.s),"seal")
	if bad:return
	reset();pick("escort");pick("check")
	check(g.s.tick==3,"check costs")
	pick("bridge")
	reset();h.leave(g);visit("dock","zhouxiaozhou");pick("boat")
	check(g.s.coin==48 and g.s.tick==2,"boat fare")
	reset();g.s.origin=1;h.open_page(g);pick("doctor")
	check(g.s.r_help==2 and g.s.tick==1,"medic")
	if bad:return
	print("RICE_OK waterpost x2 / all routes / late / price / 3 endings / fight / retry / persistence")
	g.get_tree().quit()
