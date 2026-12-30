extends RefCounted
func fail(g,msg):
	push_error("DRAGON_FAIL "+msg)
	g.get_tree().quit(1)

func run(g):
	var root=OS.get_environment("GDROOT")
	var frames=root.path_join("帧")
	var closeup=OS.get_cmdline_user_args().has("--hands")
	var full=OS.get_cmdline_user_args().has("--record")
	g.profile.bank=9
	g.profile.saves[1]={}
	g.new_life(1)
	g.answer(0);g.answer(0);g.answer(0)
	g.choose_era();g.pick_era(1);g.check_enter()
	g.test_arrival()
	while g.screen=="talk":g.talk_next()
	if not g.s.known.is_empty():return fail(g,"new life")
	g.go("school")
	g.discipline.apprentice(g)
	g.go("exchange")
	g.s.contrib=110
	g.s.errands=4
	g.train_art(13)
	if 13 in g.s.known:return fail(g,"early access")
	g.s.storm=5
	g.train_art(13)
	if 13 in g.s.known:return fail(g,"breath required")
	g.s.breath=1
	g.train_art(13)
	if g.s.contrib!=80:return fail(g,"contribution")
	g.quit_to_title()
	g.resume(1,false)
	var slot=g.s.slots.find(13)
	if g.s.known.count(13)!=1 or g.s.slots.count(13)!=1 or slot<0:return fail(g,"resume")
	print("OLD_OK ",g.s.hero," ",g.s.slots)
	g.book("world")
	g.active=13
	await g.snap("北宋武学卷")
	g.done_book()
	g.gate_talk()
	while g.screen=="talk":g.talk_next()
	g.gate_combat()
	var f=g.fight
	f.set_process(false)
	for i in 1000:
		if f.phase==1:break
		f._process(1./60.)
	if f.phase!=1 or not f.target:return fail(g,"turn")
	var foe=f.target
	var hp=foe.hp
	var mp=f.mp
	var skill=g.s.mastery[13]
	var signals=[]
	f.cue.connect(func(which):signals.append(which))
	await g.get_tree().process_frame
	await g.get_tree().process_frame
	var emitted=0
	for i in 350:
		if i==48:
			f._press(slot)
			if f.move_id!=13 or mp-f.mp!=24:return fail(g,"cast")
		f._process(1./60.)
		while emitted<signals.size():
			print("AUDIOFRAME ",i," ",signals[emitted])
			emitted+=1
		if absf(foe.body.rotation.x)>.53:return fail(g,"excessive rotation")
		if i in [75,88,100,111,124,135,147,159,177,195,205,219,239]: print("HAND ",i," ",f.dragon_pose.palms," CHEST ",f.dragon_pose.chest)
		if i in [75,88,111,135,147,177,195,219] and not closeup:
			var right=f.dragon_pose.palms[0]
			var left=f.dragon_pose.palms[1]
			if i<=135 and right.y>left.y-24.:return fail(g,"upper right")
			
			if i==219:
				if maxf(left.x,right.x)>f.dragon_pose.chest.x-45. or absf(left.x-right.x)>12.:return fail(g,"push")
				if f.dragon.origin.distance_to((left+right)*.5)>6.:return fail(g,"launch")
		if i>=72 and i<=135:
			var rig=f.dragon_pose
			if rig.palms[0].y>=rig.palms[1].y-20.:return fail(g,"hand crossing")
			for side in ["Right","Left"]:
				var dir=1. if side=="Right" else -1.
				var sk=rig.sk
				var wrist=rig.joint(sk.find_bone(side+"Hand"))
				var fingers=wrist.direction_to(rig.joint(sk.find_bone(side+"HandMiddle1")))
				var across=rig.joint(sk.find_bone(side+"HandIndex1"))-rig.joint(sk.find_bone(side+"HandPinky1"))
				var normal=across.cross(fingers).normalized()*dir
				if normal.y*dir>-.83 or fingers.x*dir<.93:return fail(g,"wrong palm axis "+str(i))
		if i==259 and f.rubble.hits.size()!=1:return fail(g,"impact")
		if i==276 or i==348:
			var flying=0
			var hit=f.rubble.hits[0]
			for c in hit.chips:
				if f.rubble.chip_state(c,f.clock-hit.time-c.delay).z>1.:flying+=1
			print("DEBRIS ",i," airborne=",flying," total=",hit.chips.size())
			if (i==276 and flying<20) or (i==348 and flying>0):return fail(g,"debris")
		if i==170 and hp!=foe.hp:return fail(g,"early")
		if i in [185,257] and (hp-foe.hp!=f.dragon_first or f.dragon_first<=0):return fail(g,"first hit")
		if i==261 and (hp-foe.hp!=f.dragon_first+f.dragon_second or f.dragon_second<=0):return fail(g,"miss")
		if closeup and i in [64,75,88,100,111,124,135,147,159,177,195,205,212,219]:
			var cam=f.stage_3d.camera
			var tr=cam.global_transform
			var size=cam.size
			var focus=f.hero.body.to_global(Vector3(0.,1.10,.30))
			if i>=205:focus+=Vector3(-.21,-.085,0.)
			cam.size=1.1
			cam.position=focus+Vector3(-3.65,1.25,3.)
			cam.look_at(focus)
			f.dragon.hide()
			await RenderingServer.frame_post_draw
			f.stage_3d.viewport.get_texture().get_image().save_png(root.path_join("hands%03d.png"%i))
			cam.global_transform=tr
			cam.size=size
		elif not closeup and (full or i in [75,88,100,111,124,135,147,159,177,195,205,219,228,237,244,250,255,260,264,271,276,283,291,300,308,324]):
			await RenderingServer.frame_post_draw
			g.get_viewport().get_texture().get_image().save_jpg(frames.path_join("%04d.jpg"%i),.98)
	if g.s.mastery[13]<=skill or signals.count("dragon_gather")!=1 or signals.count("martial/wave_hit")!=1 or signals.count("stone_crack")!=1 or signals.count("dragon_hit")!=1 or signals.count("dragon_wind")!=1 or f.dragon.visible:return fail(g,"finish")
	for id in ["dragon_hit","dragon_wind","dragon_gather","stone_crack"]:
		if not ResourceLoader.exists("res://audio/"+id+".wav"):return fail(g,id)
	print("DRAGON_OK HP ",hp," -> ",foe.hp," MP ",mp," -> ",f.mp," mastery ",skill," -> ",g.s.mastery[13]," ",signals)
	g.get_tree().quit()

