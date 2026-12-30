extends RefCounted
var g
var bad=false
func check(v,msg):
	if not v and not bad:
		bad=true
		push_error("SONG_FAIL "+msg+" "+g.screen)
		g.get_tree().quit(1)
func talk():
	for i in 20:
		if g.screen!="talk":return
		g.talk_next()
func duel(name,snap=true):
	check(g.screen=="battle" and g.fight!=null,name+" enter")
	if bad:return
	var f=g.fight
	f.set_process(false)
	if name=="07_空手闯关":
		for t in 600:
			if f.phase==1:break
			f._process(.033)
		var key=InputEventKey.new()
		key.keycode=KEY_0;key.pressed=true
		f._input(key)
		check(f.phase==2 and f.move_id==-1 and f.hero.gear==0,"manual basic")
	f.set_auto(true)
	var cut=false
	for i in 4600:
		f._process(.033)
		if snap and not cut and f.phase==2 and f.elapsed/f.duration>=.46:
			await g.snap(name)
			cut=true
		if f.phase==3:break
	check(f.phase==3 and f.won,name+" won")
	if bad:return
	print("DUEL ",name," opponents ",f.team.size()-1," hp ",f.hero.hp)
	f._continue()
	await g.get_tree().process_frame
func run(game):
	g=game
	var root=OS.get_environment("GDROOT")
	g.profile.bank=9
	await g.snap("01_卷首")
	g.test_click(110,510)
	g.answer(0);g.answer(1);g.answer(0)
	await g.snap("02_出身")
	g.test_click(940,836)
	check(g.screen=="arrival" and g.era==1,"song")
	g.FirstDay.choose(g,0)
	talk()
	check(g.screen=="sd","arrival")
	g.sd_close()
	g.go("world")
	await g.snap("03_云汀渡")
	g.codex_enter()
	for i in 5:
		g.codex_set_tab(i)
		check(g._codex_entries(i).size()>0,"codex")
		if i==3:
			check(g._codex_entries(i).size()==2,"song only")
			await g.snap("总录")
	g.go("world")
	g.study();g.learn(13);g.borrow(2)
	check(g.s.has("patrol") and g.s.has("virtue"),"no concurrent career")
	if bad:return
	check(g.s.known.is_empty() and g.blade()==0,"new life")
	g.book("world");await g.snap("04_空手");g.done_book()
	g.go("school");await g.snap("05_未入门")
	g.go("world")
	g.test_click(646,360)
	if g.site!="gate":g.at_place("gate")
	g.meet_local("guard");g.local_act("pass")
	talk()
	check(g.screen=="gate_prep","gate")
	await g.snap("06_闯关")
	g.test_click(928,743)
	await duel("07_空手闯关")
	if bad:return
	check(g.screen=="gate_in","guard resolved")
	g.gate_decide("ko")
	g.go("world")
	await g.snap("08_兵铺入口")
	g.test_click(136,535)
	check(g.screen=="forge","smith")
	if bad:return
	g.buy_weapon(3)
	check(g.blade()==0 and g.s.coin==18,"purchase only")
	g.equip_here(3)
	check(g.blade()==3,"equip")
	await g.snap("09_铁匠铺")
	g.go("world")
	g.quit_to_title()
	g.profile=JSON.parse_string(FileAccess.get_file_as_string(g.path))
	g.resume(1,false)
	check(g.blade()==3 and g.s.known.is_empty(),"reload gear")
	g.at_place("gate");g.meet_local("guard");g.local_act("pass");talk();g.gate_combat()
	await duel("10_刀法闯关")
	if bad:return
	g.gate_decide("ko")
	g.go("woods")
	await g.snap("11_山路")
	for mob in ["猛虎","山狼","绑匪","劫路刀客"]:
		g.go("woods")
		g.explore(2)
		g.enemies_out=[mob] if mob!="绑匪" else ["绑匪头目","执棍匪徒","短刀客"]
		g.road_combat()
		if mob=="劫路刀客":check(g.fight.target.body.has_meta("baked"),"baked actor")
		await g.snap("12_"+mob)
		await duel("13_"+mob)
		if bad:return
		check(g.screen=="road" and g.s.stage==0,"repeat")
	check(g.s.field_exp>=30 and g.road_rank()>0,"exp grants strength")
	g.go("woods")
	g.explore(1)
	g.enemies_out=["绑匪头目"]
	g.road_combat()
	await duel("救商队",false)
	if bad:return
	check(g.s.get("rescued",false),"aftermath")
	await g.snap("救人抉择")
	var saved=g.s.duplicate(true)
	var price=g.smith_price(1)
	g.help_trader(2)
	check(g.s.heat>=3 and g.s.evil>=4 and g.s.coin==saved.coin+48,"rob")
	g.s=saved
	var good_before=g.s.virtue
	g.help_trader(0)
	check(g.s.virtue>good_before and not g.s.rescued and g.s.heat==2 and g.smith_price(1)==price,"deed does not erase warrants")
	g.go("world")
	g.county.enter(g,"home")
	g.county.act(g,"merit")
	g.county.act(g,"merit")
	check(g.s.heat==1,"one statement per day")
	g.travel(6)
	g.county.act(g,"merit")
	check(g.s.heat==0 and g.smith_price(1)<price,"good deed")
	g.go("world");g.go("fame")
	await g.snap("侠名")
	g.go("forge");g.buy_weapon(1);g.equip_here(1)
	check(g.blade()==1,"equip sword")
	g.at_place("hall");g.site_act("school")
	g.discipline.apprentice(g)
	check(g.s.known.has(0) and g.s.known.has(3) and not g.s.known.has(13),"apprentice")
	await g.snap("14_拜师")
	g.at_place("hall");g.meet_local("guchangfeng")
	g.local_act("peer");g.road_combat()
	await duel("15_师兄切磋")
	if bad:return
	g.go("exchange")
	g.train_art(13)
	check(not g.s.known.has(13),"early ult")
	for i in 4:
		g.go("orders")
		g.order_action()
		check(g.s.assignment=="order" and g.screen=="talk","accept")
		if i==2:
			g.quit_to_title();g.resume(1,false)
			check(g.next=="orders" and g.screen=="talk","brief resume")
			g.tw=1000
			await g.snap("交令")
		talk()
		g.order_action()
		if i==0:
			g.go("orders");g.accept_patrol()
			g.quit_to_title();g.resume(1,false)
			check(g.s.assignment=="order" and g.s.patrol==1,"two jobs")
			g.go("woods");await g.snap("同路三选")
			g.explore(0,"patrol");g.road_combat()
			await duel("巡山并行",false)
			if bad:return
			g.leave_road();g.accept_patrol()
			check(g.s.assignment=="order" and g.s.patrols==1 and g.s.patrol==0,"independent reward")
			g.go("woods")
		if i<3:g.explore(i,"order")
		if i==2:
			var branch_state=g.s.duplicate(true)
			g.road_combat()
			await duel("拿下二师兄",false)
			if bad:return
			g.leave_road();g.order_action()
			g.order_action();talk();g.order_action()
			check(g.enemies_out.size()==2,"unassisted")
			g.s=branch_state
			g.go("woods");g.explore(i,"order")
			await g.snap("16_二师兄")
			g.spare_peer()
		if i==3:
			check(g.enemies_out.size()==1,"ally")
			await g.snap("17_守楼")
		g.road_combat()
		await duel("平乱"+str(i),false)
		if bad:return
		g.leave_road()
		g.order_action()
		check(g.s.storm==i+1,"turn in")
		await g.snap("听雨堂"+str(i))
		if i==0:
			g.go("exchange")
			check(g.level()==2 and g.tuition(5)==24 and g.s.contrib==30 and g.new_teaching(5),"tier cost")
			g.discipline.daily(g)
			check(g.new_teaching(5),"one rank ahead")
			g.train_art(5)
			check(g.s.known.has(5) and g.level()==2,"retain rank")
	g.seal_scroll(1);talk()
	check(g.level()==4,"rank")
	g.go("exchange");g.exchange_flip()
	await g.snap("18_传功阁")
	var spd=g.power()[3]
	g.train_art(8);g.develop("stride");g.develop("breath");g.train_art(13)
	check(g.power()[3]>spd and g.s.known.has(13) and g.level()==4,"training")
	g.quit_to_title();g.resume(1,false)
	check(g.s.storm==5 and g.level()==4 and g.s.known.has(13),"persist")
	g.go("orders");g.accept_patrol();g.accept_patrol();g.explore(1,"patrol");g.road_combat()
	await duel("19_巡山")
	if bad:return
	g.leave_road();g.accept_patrol()
	check(g.s.patrols==2,"patrol")
	g.s.c1=10;g.s.c1end="lights"
	g.go("world");g.event();talk();g.combat()
	await duel("20_粮案",false)
	if bad:return
	talk();g.event()
	if g.screen=="field":g.field_choose(0)
	talk();g.combat();await duel("21_追缴",false)
	if bad:return
	talk()
	check(g.screen=="choice","grain")
	g.settle_grain(0);talk()
	check(g.screen=="world" and g.s.stage==3 and g.profile.lives==0,"no finish")
	await g.snap("22_继续游历")
	g.quit_to_title();g.resume(1,false)
	check(g.s.stage==3 and g.screen=="world" and g.profile.lives==0,"persistent life")
	g.go("woods")
	g.explore(0)
	check(g.screen=="road","free after case")
	g.go("title")
	g.profile=JSON.parse_string(FileAccess.get_file_as_string(root.path_join("old.json")))
	if not g.profile.saves[1].is_empty():
		g.resume(1,false)
		if g.s.master.is_empty():check(g.s.known.is_empty() and g.blade()==0,"legacy")
		await g.snap("23_旧档")
	if not bad:print("SONG_OK")
	g.get_tree().quit()
