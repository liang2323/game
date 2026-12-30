extends RefCounted
var g
var bad=false
var sounds=[]
func check(ok,why):
	if not ok:
		push_error("WILD_FAIL "+str(why))
		bad=true

func run(game):
	g=game
	g.profile.bank=9
	g.new_life(1)
	g.answer(0);g.answer(0);g.answer(0)
	g.choose_era();g.pick_era(1);g.check_enter()
	g.test_arrival()
	while g.screen=="talk":g.talk_next()
	g.go("world")
	g.s.friend=false
	if OS.get_cmdline_user_args().has("--beast-reel"):
		await reel()
		return
	for r in 3:await active_time(r)
	var groups=[["猛虎"],["山狼","山狼"],["顾长风","二师兄","陈墨池"],["绑匪头目","执棍匪徒","短刀客"],["江六","水寨打手","郁管事"],["卢掌印","叛门刀客"],["水寇头目","持棍喽啰","漕帮打手"],["伏路刀客","追来的叛徒","山贼"],["接防校尉","巡检弓手"],["沈崇岳","押印人","巡山客"],["灰衣客","随从"]]
	var unique={}
	for names in groups:
		g.go("woods")
		g.explore(2)
		g.enemies_out=names
		g.road_combat()
		var f=g.fight
		f.set_process(false)
		f.cue.connect(func(id):sounds.append(id))
		f.hero.cap=1500;f.hero.hp=1500
		await g.snap("对阵"+names[0])
		for fighter in f.team:
			if not fighter.hostile:continue
			var wild=fighter.body.has_meta("cat")
			if not wild:
				check(fighter.body.has_meta("identity"),fighter.title)
				var row=fighter.body.atlas*4+fighter.body.row
				check(not unique.has(row),fighter.title+" duplicated")
				unique[row]=fighter.title
			for i in (4 if wild else 1):
				sounds.clear()
				f.hero.guard=i==3
				f.hero.hurt=0.
				f._begin(fighter,-1,f.hero)
				var hp=f.hero.hp
				var key=f.move_name
				var snap=false
				var n=0
				var seen={}
				while f.phase==2 and n<240:
					n+=1
					f._process(.016)
					if not wild:
						var frame=fighter.body.cel
						if not seen.has(frame) and frame==8 and fighter==f.team[1]:await g.snap("举兵"+fighter.title)
						if frame==9 and f.elapsed/f.duration>.78 and not seen.has(19):
							seen[19]=true
							check(fighter.body.position.y>.2,"return altitude "+fighter.title)
							if fighter.title=="绑匪头目":await g.snap("跃回"+fighter.title)
						if frame in [4,5]:check(false,"walk "+fighter.title)
						seen[frame]=true
					if f.impact and not snap:
						snap=true
						check(hp>f.hero.hp,"damage "+key)
						if wild:
							check(sounds.size()==2 and sounds[0]==f.wild_sound(false) and sounds[1]==("martial/block" if i==3 else f.wild_sound(true)),key)
							for sound in sounds:
								check(ResourceLoader.exists("res://audio/"+sound+".wav"),sound)
							if fighter==f.team[1]:
								for k in 2:f._process(.016)
								await g.snap("命中"+key+str(i))
							print("BEAST ",key," ",sounds," dmg ",hp-f.hero.hp)
						elif fighter==f.team[1]:await g.snap("出招"+fighter.title)
				if not wild:
					check(seen.has(8) if f.form in ["chop","smash"] else true,"overhead "+fighter.title)
					check(f.form==fighter.body.signature[0],"weapon "+fighter.title)
					for frame in [2,6,9,19]:
						check(seen.has(frame),fighter.title+" missing "+str(frame))
					check(fighter.body.step_sheet!=null,fighter.title+" steps")
				check(snap and n<240,key)
				check(fighter.pos.distance_to(fighter.home)<10.,"return "+key)
				f.hero.guard=false
		if DisplayServer.get_name()=="headless":
			await g.get_tree().process_frame
		else:
			await RenderingServer.frame_post_draw
		f.free()
		g.fight=null
		g.outing=""
		await g.get_tree().process_frame
	print("WILD_OK " if not bad else "WILD_FAIL ",unique.size()," distinct fighters")
	g.get_tree().quit(1 if bad else 0)


func active_time(r):
	g.go("woods")
	g.explore(2)
	g.enemies_out=["猛虎"]
	g.road_combat()
	var f=g.fight
	f.set_process(false)
	var h=f.hero
	var tiger=f.team[1]
	h.hp=3000;h.cap=3000
	h.speed=35.
	h.gauge=1.
	tiger.hp=3000;tiger.cap=3000
	tiger.gauge=.20
	f.rate=r
	f.set_auto(false)
	var prompts=[]
	f.prompt.connect(func(x):prompts.append(x))
	f._process(.016)
	check(f.phase==1,"manual ready")
	f._press(15)
	var held=tiger.gauge
	for i in 16:f._process(.025)
	check(tiger.gauge==held,"paused")
	f._press(15)
	for i in 1700:
		f._process(1./60.)
		if tiger.turns>=3 and f.phase!=2:break
	check(tiger.turns==3 and h.turns==0 and h.hp<3000,"idle gets attacked")
	check(prompts.count("turn")==1,"no duplicate turn effect")
	check(h.gauge==1.,"full bar retained")
	var old_hp=h.hp
	h.hp=300
	var low=f.pace(h)
	h.hp=old_hp
	check(f.pace(h)>low and low>0.,"injury")
	tiger.gauge=.95
	f.stock=[2,2,2,2]
	f.med_order=[0,1,2,3]
	h.hp=2600
	f._press(8)
	check(f.mover==h and f.move_id==20,"use medicine")
	for i in 150:
		f._process(.016)
		if f.mover==tiger:break
	check(f.mover==tiger and tiger.turns==4 and h.hp==2660 and f.stock[0]==1,"enemy catches medicine")
	h.gauge=1.
	f._process(.016)
	f._press(12)
	check(f.pending==-1 and h.turns==1,"buffer during attack")
	for i in 300:
		f._process(.016)
		if f.mover==h:break
	check(f.mover==h and h.turns==2 and f.move_id==-1,"one reply after attack")
	print("LIVE ",[1,2,4][r],"x idle damage ",3000-old_hp," medicine, pause, injury, buffered reply")
	f.free()
	g.fight=null
	g.outing=""
	await g.get_tree().process_frame

func reel():
	var tree=g.get_tree()
	for names in [["猛虎"],["绑匪头目","执棍匪徒","短刀客"],["顾长风"],["山狼","山狼"]]:
		g.go("woods")
		g.explore(2)
		g.enemies_out=names
		g.road_combat()
		var f=g.fight
		f.set_process(false)
		f.set_auto(true)
		f.rate=0
		g.sound=true
		g.test=false
		var count=0
		var limit=5 if names.size()==3 else 4
		for i in 590:
			f._process(1./30.)
			if count<f.serial:
				count=f.serial
				print("REEL ",names[0]," ",count," ",f.mover.title," ",f.move_name)
			await tree.process_frame
			if f.phase==3 or (f.phase==0 and count>=limit):break
		for k in 12:await tree.process_frame
		g.test=true
		await RenderingServer.frame_post_draw
		f.free()
		g.fight=null
		g.outing=""
	g.quiet_audio()
	print("REEL_OK")
	tree.quit()
