extends RefCounted
var g
var w
var bad=false
var initial
func check(ok,msg):
	if ok or bad:return
	bad=true
	push_error("LIFE_FAIL "+msg+" "+g.screen+" tick="+str(g.s.tick))
	g.get_tree().quit(1)
func visit(id):
	g.at_place("dock" if id=="xiaoliu" else "hall")
	g.meet_local(id)
	g.local_act("lantern")
	check(g.screen=="lantern",id)
func take():
	g.s=initial.duplicate(true)
	g.go("world")
	visit("guchangfeng")
	g.lantern.act(g,"take")
	check(g.s.lamp_job==1,"take")
func report(n):
	check(g.s.lamp_job==3 and g.s.lamp_end==n,"finish "+str(n))
	visit("guchangfeng")
	g.lantern.act(g,"report")
	var expected=initial.contrib+[0,12,9,7,4][n]
	g.resume(1,false)
	check(g.s.lamp_job==4 and g.s.contrib==expected and g.s.patrol==1 and g.s.assignment=="order","pay")
	visit("guchangfeng")
	g.lantern.act(g,"report")
	check(g.s.contrib==expected,"no double pay")
func fight(lose):
	g.lantern.act(g,"fight")
	g.road_combat()
	check(g.screen=="battle","battle")
	if bad:return
	var f=g.fight
	f.set_process(false)
	if lose:f._end(false)
	else:
		f.set_auto(true)
		for i in 3600:
			f._process(.025)
			if f.phase==3:break
		check(f.phase==3 and f.won,"win")
	f._continue()
	await g.get_tree().process_frame
func run(game):
	g=game
	w=g.ways
	g.profile.bank=9
	g.new_life(1)
	g.answer(0);g.answer(0);g.answer(0)
	g.choose_era();g.pick_era(1);g.check_enter()
	g.test_arrival()
	g.go("world")
	initial=g.s.duplicate(true)
	await g.snap("00_镇上")
	g.test_click(600,69)
	check(g.screen=="ways" and g.s.ration==2,"hud")
	if bad:return
	await g.snap("01_食宿")
	w.room(g,"auto")
	g.travel(3)
	check(g.s.ration==2 and g.s.missed==1,"reserve")
	w.room(g,"auto")
	w.room(g,"eat")
	g.travel(9)
	check(g.s.ration==0 and g.s.missed==2,"hungry")
	g.resume(1,false)
	check(g.s.ration==0 and g.s.missed==2,"resume")
	g.s.coin=0
	g.s.wound=1
	w.plan(g,"sizhou")
	check(w.routes(g)[0][2]==5,"penalty")
	w.depart(g,1)
	check(g.screen=="ways" and g.s.coin==0,"broke")
	w.select(g,1)
	w.work(g,"letter")
	w.work(g,"letter")
	check(g.s.coin==5 and g.s.wound==0 and g.s.missed==0,"free recovery")
	w.work(g,"cargo")
	await g.snap("02_码头分货")
	g.test_click(260,640)
	check(w.carried==0,"pick")
	w.sort_goods(g,(w.cargo.find(0)+1)%3,true)
	for i in 3:
		w.sort_goods(g,i,false)
		w.sort_goods(g,w.cargo.find(i),true)
	w.work(g,"cargo")
	check(not w.packing and g.s.coin==17 and g.s.ration==1,"cargo")
	w.select(g,0)
	g.s.wound=1
	w.room(g,"bed")
	check(g.s.coin==9 and g.s.wound==0 and g.s.tick%6==0 and g.s.ration==1,"dawn")
	g.travel(2)
	w.select(g,1)
	w.work(g,"bowl")
	check(g.s.ration==1 and g.s.missed==0,"free meal")
	w.work(g,"cargo")
	for i in 3:
		w.sort_goods(g,i,false)
		w.sort_goods(g,w.cargo.find(i),true)
	check(g.s.coin==24 and g.s.ration==2,"perfect")
	if bad:return
	g.s=initial.duplicate(true)
	g.go("world")
	g.at_place("tea")
	g.site_act("inn")
	check(g.screen=="ways","tea")
	w.close(g)
	check(g.screen=="story","return")
	g.go("world")
	g.open_atlas()
	g.atlas_enter(2)
	await g.snap("03_选路")
	g.test_click(1022,116)
	check(g.screen=="ways" and w.dest=="sizhou","map route")
	if bad:return
	await g.snap("04_车船")
	var fee=18*(1+int(g.s.friend))
	g.test_click(247,701)
	check(g.screen=="spot" and g.s.at_stop=="sizhou" and g.s.coin==initial.coin-fee,"fare")
	g.resume(1,false)
	check(g.screen=="spot" and g.site=="sizhou","stop resume")
	w.plan(g,"huaishui")
	check(w.routes(g)[0][2]==1,"local")
	w.depart(g,2)
	check(g.s.at_stop=="huaishui" and g.s.travel_count==2,"boat")
	g.county.return_home(g)
	check(g.screen=="confirm_time","return cost")
	g.rules.answer(g,1)
	check(g.s.at_stop=="" and g.screen=="world","return")
	for city in g.SONG_SPOTS:
		w.plan(g,city)
		check(w.routes(g).size()>=2,"routes")
		w.depart(g,0)
		check(g.screen=="spot","walk")
		g.county.return_home(g)
		g.rules.answer(g,1)
	g.s=initial.duplicate(true)
	g.go("school")
	g.discipline.apprentice(g)
	g.s.patrol=1
	g.s.assignment="order"
	initial=g.s.duplicate(true)
	take()
	visit("shenqinghe")
	g.lantern.act(g,"proof")
	g.resume(1,false)
	check(g.s.lamp_job==2,"slip")
	g.travel(2)
	visit("xiaoliu")
	g.tw=99.
	await g.snap("05_渡口接药")
	g.test_click(461,685)
	check(g.s.lamp_end==1,"receipt")
	if bad:return
	report(1)
	take()
	visit("xiaoliu")
	g.lantern.act(g,"half")
	report(3)
	take()
	g.travel(4)
	visit("xiaoliu")
	g.lantern.act(g,"miss")
	report(4)
	take()
	visit("xiaoliu")
	await fight(true)
	check(g.s.lamp_fail==1 and g.s.wound==1 and g.s.lamp_job==1,"retry")
	visit("xiaoliu")
	await fight(false)
	report(2)
	if bad:return
	print("LIFE_OK food bed work 9 stops saves 4 outcomes retry patrol")
	g.get_tree().quit()
