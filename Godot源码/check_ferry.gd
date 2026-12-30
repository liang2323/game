extends RefCounted

var g
var bad=false
func check(ok,msg):
	if not ok and not bad:
		bad=true
		push_error("FERRY_FAIL "+msg+" "+g.screen+" "+g.sd_node+" "+str(g.c1v()))
		g.get_tree().quit(1)
func tap(x,y):
	var ev=InputEventMouseButton.new()
	ev.button_index=MOUSE_BUTTON_LEFT
	ev.position=Vector2(x,y)
	ev.pressed=true
	g._gui_input(ev)
func talk(picks=[]):
	var idx=0
	for step in 30:
		if g.screen!="sd" or bad:break
		var nd=g.CH.NODES[g.sd_node]
		if nd.has("choices"):
			if idx>=picks.size():break
			g.sd_go()
			g.sd_pick(picks[idx])
			idx+=1
		else:g.sd_go()
	check(idx==picks.size(),"unused choice "+str(picks))
func arrive(id):
	if g.SONG_SPOTS.has(id):
		g.ways.plan(g,id)
		if g.screen=="ways":g.ways.depart(g,0)
		check(g.screen=="spot" and g.s.at_stop==id,"arrival "+id)
	else:
		if not g.s.at_stop.is_empty():
			g.county.return_home(g)
			g.rules.answer(g,1)
		g.at_place(id)
func visit(id,who,key):
	arrive(id)
	g.meet_local(who)
	check(g.screen=="meet" and g.local_person==who,"missing "+who+" at "+id)
	if bad:return
	g.local_act(key)
func do_step(action,picks=[]):
	var path={"cell":["jail","aniu"],"x_wen":["dock","xiaoliu"],"g_wen":["gate","guard"],"chen":["hall","chenmochi"],"xz":["sizhou","xinglao"],"hs":["huaishui","zhouxiaozhou"],"jj":["bianjing","qian"],"hq":["hongqiao","yuguan"]}
	if path.has(action):
		visit(path[action][0],path[action][1],action)
	else:
		arrive("bank" if action in ["tan","finale"] else "shuizhai")
		if action!="dusk" or g.s.tick%6<4:g.site_act(action)
	talk(picks)
func duel(key):
	check(g.screen=="battle" and g.story_fight_key==key,"enter "+key)
	if bad:return
	var f=g.fight
	f.set_process(false)
	f.set_auto(true)
	for step in 3600:
		f._process(.042)
		if f.phase==3:break
	check(f.phase==3 and f.won,"duel "+key)
	if bad:return
	print("DUEL_OK ",key," hp=",f.hero.hp)
	f._continue()
	await g.get_tree().process_frame
func film():
	var out=OS.get_environment("GDROOT").path_join("帧")
	var i=0
	for section in [[69,0],[54,0],[63,0],[53,0],[78,0],[58,1],[59,0],[85,0]]:
		for tick in section[0]:
			await g.get_tree().process_frame
			await RenderingServer.frame_post_draw
			g.get_viewport().get_texture().get_image().save_jpg(out.path_join("%04d.jpg"%i),.95)
			i+=1
		if section[1]==1:tap(557,687)
		else:tap(1140,875)
	check(g.screen=="story" and g.site=="dock" and g.c1v()==1,"film input")
	if not bad:
		print("FILM_OK ",i)
		g.get_tree().quit()
func run(game):
	g=game
	var file=g.path
	var original=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("GDROOT").path_join("old.json")))
	g.profile.bank=9
	await g.snap("01_卷首")
	tap(108,503)
	check(g.screen=="quiz","entry")
	g.answer(0);g.answer(0);g.answer(0)
	g.choose_era();g.pick_era(1);g.check_enter()
	check(g.screen=="arrival" and g.path==file,"ordinary opening")
	if bad:return
	g.tw=99.
	await g.snap("02_茶肆")
	tap(613,788)
	check(g.screen=="sd" and g.sd_node=="a1_intro_0" and g.site=="dock","auto intro")
	if bad:return
	if OS.get_cmdline_user_args().has("--film"):
		await film()
		return
	await g.snap("03_渡口初遇")
	g.sd_go()
	await g.snap("04_周小舟")
	tap(1140,875)
	check(g.sd_pick_mode,"pick screen")
	await g.snap("05_主角抉择")
	tap(557,687)
	check(g.reply_action.is_valid() and g.c1v()==0,"reply before action")
	await g.snap("06_主角回答")
	tap(1140,871)
	check(g.c1v()==1 and g.sd_node=="a1_intro_5","response advances")
	g.sd_go()
	check(g.screen=="story" and g.site=="dock","return dock")
	if bad:return
	await g.snap("07_渡口")
	g.go("world")
	await g.snap("08_云汀渡")
	var early=g.s.duplicate(true)
	g.travel(18)
	g.at_place("jail")
	check("aniu" not in g.residents(),"no duplicate at local jail")
	g.story_do("cell")
	check(g.screen=="story","no remote interview")
	g.spot_show("sizhou")
	await g.snap("09_泗州探视")
	g.meet_local("aniu");g.local_act("cell")
	check(g.sd_node=="cell_far","late")
	talk([0])
	check(g.lflag("drunk_persuaded"),"late recovery")
	g.s=early.duplicate(true)
	g.s.coin=0
	g.save()
	g.go("world")
	await g.snap("10_寻访")
	tap(182,350)
	check(g.site=="tea" and g.screen=="story","enter tea")
	g.chat_open("chenmochi")
	g.story_do("x_wen")
	check(g.screen=="story","remote blocked")
	await g.snap("11_老冯茶肆")
	tap(640,351)
	check(g.screen=="meet","meet feng")
	await g.snap("12_问事")
	for hit in g.hits:
		if hit[1].get_method()=="local_act" and hit[1].get_bound_arguments()==["f_wen"]:
			var pos=hit[0].get_center()
			tap(pos.x,pos.y)
			break
	check(g.sd_node=="f_wen_0","click old feng")
	if bad:return
	talk([0,0])
	do_step("cell",[0])
	do_step("x_wen",[0])
	check(g.has_clue("aniu") and g.side_ready(0),"visit")
	visit("hall","shenqinghe","side")
	talk([0,0])
	check(g.has_clue("tally") and g.lflag("hidden_names"),"tally")
	do_step("g_wen",[1,0])
	check(g.c1v()==2 and g.s.coin==0,"free investigation")
	if bad:return
	do_step("tan",[0])
	await duel("canhai")
	if bad:return
	g.sd_close()
	g.quit_to_title()
	g.profile=JSON.parse_string(FileAccess.get_file_as_string(file))
	g.resume(1,false)
	check(g.c1v()==2 and g.screen=="world","load")
	do_step("tan",[0])
	check(g.c1v()==3 and g.bag0("liangdai")==1,"resume after win")
	do_step("chen",[1,0])
	check(g.c1v()==4 and not g.s.get("aniu_jailed",0),"on time")
	do_step("xz",[1,0,0])
	do_step("hs",[0])
	var water=g.s.duplicate(true)
	visit("huaishui","liusanniang","side")
	talk([1,0])
	do_step("dusk")
	do_step("sz",[0])
	await duel("sizhai")
	if bad:return
	talk([0,0,0])
	check(g.c1v()==6,"armed route")
	g.s=water
	g.go("story")
	visit("huaishui","liusanniang","side")
	talk([0,0])
	do_step("dusk")
	g.site_act("sz")
	g.sd_go()
	await g.snap("05_水寨抉择")
	talk([2,0,0,0])
	check(g.c1v()==6 and not g.lflag("won_sizhai"),"boat route")
	if bad:return
	do_step("jj",[1,0,0])
	visit("bianjing","qian","side")
	talk([0,1])
	check(g.has_clue("wage") and g.lflag("escort"),"wage")
	await g.snap("06_虹桥")
	var hq=g.s.duplicate(true)
	do_step("hq",[1,2,1])
	g.sd_go()
	await g.snap("06b_脚店盘问")
	talk([1,0,0])
	check(g.c1v()==8 and g.lflag("confession") and not g.lflag("won_hongqiao"),"cross")
	g.s=hq
	g.go("story")
	do_step("hq",[1,0])
	await duel("hongqiao")
	if bad:return
	talk([0,0])
	check(g.c1v()==8,"case ready")
	var close=g.s.duplicate(true)
	await g.snap("07_潮落")
	g.read_clues("gou")
	await g.snap("08_线索簿")
	check(g.clue_page>0,"older clue")
	for i in 4:
		g.s=close.duplicate(true)
		arrive("bank")
		g.site_act("finale")
		g.sd_go()
		g.sd_go()
		if i==3:await g.snap("09_交账")
		talk([i] if i<3 else [3,1,0])
		var end=["report","deal","rob","lights"][i]
		check(g.c1v()==10 and g.s.c1end==end and int(g.s.coin)==[40,100,160,0][i],"ending "+end)
		if bad:return
		var cash=g.s.coin
		g.sd_pick(0)
		g.story_do("finale")
		check(g.screen=="aftermath" and g.s.coin==cash,"no duplicates")
		if i==3:await g.snap("10_十七盏灯")
		for person in 4:
			visit(["jail" if end=="rob" else "dock","hall","hall","bianjing"][person],["aniu","shenqinghe","liusanniang","qian"][person],"home")
			check(g.screen=="sd","visit")
			talk()
		print("ENDING_OK ",end)
	g.quit_to_title()
	g.resume(1,false)
	check(g.c1v()==10 and g.s.c1end=="lights","epilogue reload")
	g.profile=original
	g.resume(1,false)
	check(g.era==1 and g.s.hero==original.saves[1].hero,"real slot")
	if g.screen=="world" and g.c1v()==0:
		visit("dock","zhouxiaozhou","intro")
		talk([1])
		do_step("g_wen",[3,0])
		check(g.has_clue("xunhe"),"old slot copy")
	if bad:return
	print("FERRY_OK")
	g.get_tree().quit()
