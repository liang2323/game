extends RefCounted
var g
func fail(msg):
	push_error("BOOK_FAIL "+msg)
	g.get_tree().quit(1)

func settle():
	for i in 18:await g.get_tree().process_frame

func run(game):
	g=game
	g.profile.bank=9
	g.new_life(1)
	g.answer(0);g.answer(0);g.answer(0)
	g.choose_era();g.pick_era(1);g.check_enter()
	g.test_arrival()
	var book=g.scroll_book
	var heard=[]
	if OS.get_environment("GDROOT").is_empty() or not g.path.begins_with(OS.get_environment("GDROOT")):return fail("save path")
	g.test=false
	g.music_enabled=false
	g.prompt_played.connect(func(key):heard.append(key))
	await g.snap("镇上")
	g.test_click(59,189)
	await settle()
	if not heard.has("unroll") or not book.opened or book.visible_rows(g).size()<5:return fail("open")
	await g.snap("初入江湖")
	g.test_click(620,787)
	if book.page!=1:return fail("next page")
	await g.snap("次页")
	g.test_click(952,518)
	await settle()
	if g.screen!="world" or book.opened:return fail("backdrop")
	g.at_place("dock");g.meet_local("xiaoliu");g.local_act("job")
	await g.snap("接委托")
	g.test_click(522,827)
	if not heard.has("reply"):return fail("accept audio")
	g.go("world");book.toggle(g)
	await settle()
	await g.snap("捎口信")
	g.test_click(607,502)
	await settle()
	if book.tracked(g).get("id","")!="q_paotui":return fail("pin")
	g.quit_to_title();g.resume(1,false)
	if book.tracked(g).get("where","")!="老冯茶肆 · 老冯":return fail("persistence")
	await g.snap("追踪")
	g.at_place("tea");g.meet_local("laofeng");g.local_act("deliver")
	g.sd_go();g.sd_go()
	g.go("world")
	if book.tracked(g).state!="可交差":return fail("progress")
	book.toggle(g);await settle();await g.snap("可交差")
	g.at_place("dock");g.meet_local("xiaoliu");g.local_act("job")
	await g.snap("交差")
	g.test_click(522,827)
	if not heard.has("reward"):return fail("prize")
	g.go("world");book.toggle(g);await settle()
	g.test_click(569,410)
	await g.snap("已完成")
	if book.tab!=2 or not book.tracked(g).is_empty() or book.visible_rows(g).size()!=1:return fail("finished")
	g.open_atlas()
	await g.snap("地图任务")
	var event=InputEventKey.new()
	event.pressed=true
	event.keycode=KEY_J
	g._input(event)
	await settle()
	if not book.opened:return fail("atlas shortcut")
	event.keycode=KEY_ESCAPE
	g._input(event)
	if book.opened or g.screen!="map":return fail("atlas dismiss")
	g.go("school");g.discipline.apprentice(g)
	g.go("orders");g.order_action()
	while g.screen=="talk":g.talk_next()
	g.accept_patrol();g.go("world");book.toggle(g);await settle()
	g.test_click(335,410)
	await g.snap("师门")
	if book.tab!=1 or book.visible_rows(g).size()!=3 or not book.visible_rows(g).any(func(r):return r.id=="lamp"):return fail("orders")
	for i in range(1,11):
		g.s.c1=i
		if book.goal(g)[1].is_empty():return fail("empty main")
		if i==5:await g.snap("水寨")
	g.s.stage=3
	if book.goal(g)[0]!="两案已结":return fail("end")
	for n in 4:
		g.s.harbor.bell=n
		if not ["魏铎","孙九娘","铜铃","杜简"][n] in book.goal(g)[1]:return fail("bell lead")
	g.s.harbor.petition=1
	if not book.entries(g).any(func(r):return r.id=="petition" and r.group==2):return fail("petition history")
	await g.snap("两案")
	g.quiet_audio()
	print("BOOK_OK 11 stages, click open, page, pin, resume, hand-in, history, duty and patrol")
	g.get_tree().quit()
