extends RefCounted
var frame=0
var events=[]
var samples={}
var record=false
var full=false
var clearance=100.
var floor_gap=100.
var errors=[]
var frames=""
var grip_max:=0.
var grip_frames:=0
var least_edge:=1.
var edge_frames:=0
var legs=[]
func cue(n):
	events.append([frame,n])
	if n not in samples:
		var file="res://audio/"+n+".wav"
		if not ResourceLoader.exists(file) or load(file).get_length()<=.01:errors.append(n)
		samples[n]=true

func watch(f):
	f.set_process(false)
	f.cue.connect(cue)

func play(g,f,who,id,show=true):
	var before=events.size()
	var dest
	for actor in f.team:
		actor.hp=actor.cap
		actor.hurt=0
		actor.guard=false
		actor.counter=0
	f.mp=f.mp_cap
	f.target=f._first(true)
	dest=f.target if who==f.hero else f.hero
	if id==-1 and who!=f.hero:
		var plan=f._intent_short(who)
		f._ai(who)
		if not f.move_name in plan:errors.append(plan+" != "+f.move_name)
	else:f._begin(who,id,dest)
	var key=f.form
	legs=[]
	var n=0
	var snap=false
	var start=frame
	var previous_edge=Vector3.ZERO
	var hold=record and show and (full or (who.gear in [3,4] and id==-1))
	while f.phase==2 and n<350:
		f._process(1./60.)
		n+=1
		var pose=who.body.get_meta("technique")
		if f.chain and f.punches>legs.size():
			legs.append(pose.foot_point.x)
		if f.form in f.ARMED and f.elapsed/f.duration>.35 and f.elapsed/f.duration<.64:
			grip_frames+=1
			grip_max=maxf(grip_max,pose.reach_error)
			if pose.grip_count!=(2 if f.Moves.family(who)>=3 else 1):errors.append("no grasp "+key)
		if who.gear in [3,4] and id==-1:
			var phase=f.elapsed/f.duration
			if f.form in ["chop","smash"] and phase>.345 and phase<.416 and who.body.position.y<.32:errors.append("takeoff")
			if ((phase>.57 and phase<.66) or phase>.945) and absf(who.body.position.y)>.001:errors.append("landing")
			if phase>.735 and phase<.851 and who.body.position.y<.29:errors.append("return leap")
			if who.gear==3:
				var blade=who.body.get_meta("weapon").global_transform
				var point=blade*Vector3(-.024,.857,0.)
				if phase>=.44 and phase<=.52:
					least_edge=minf(least_edge,previous_edge.direction_to(point).dot(blade.basis.x.normalized()))
					edge_frames+=1
				previous_edge=point
			if who.gear==4:
				var tr=who.body.get_meta("weapon").transform
				var a=tr*Vector3(0,-.66,0)
				var b=tr*Vector3(0,1.22,0)
				for zone in pose.zones():
					var pair=Geometry3D.get_closest_points_between_segments(a,b,zone[0],zone[1])
					if pair[0].distance_to(pair[1])<zone[2]+.031:errors.append("rod "+f.form+" "+str(phase))
		if f.form in f.ARMED and (who.body.has_meta("spear") or who.gear in [1,2]):
			var a:Vector3
			var b:Vector3
			if who.body.has_meta("spear"):
				b=pose.at("SpearPoint")
				var handle=pose.at("Spear")
				a=handle+b.direction_to(handle)*.148
			else:
				var w=who.body.get_meta("weapon")
				a=w.transform*Vector3(0,-.192,0)
				b=w.transform*Vector3(0,w.get_meta("tip"),0)
			floor_gap=minf(floor_gap,minf(a.y,b.y))
			for zone in pose.zones():
				var ends=Geometry3D.get_closest_points_between_segments(a,b,zone[0],zone[1])
				clearance=minf(clearance,ends[0].distance_to(ends[1])-zone[2]-.033)
		var snapnow=not snap and f.elapsed>=f.duration*.48
		if (hold and frame%2==0) or (not record and snapnow and show):
			await RenderingServer.frame_post_draw
			var img=g.get_viewport().get_texture().get_image()
			img.save_jpg(frames.path_join(("%04d"%(frame/2) if record else key)+".jpg"),.95)
		if snapnow:
			snap=true
			print("ACTION ",start," ",key," ",f.move_name," ",who.body.get_meta("clip")," ",f.trail.back() if f.trail else "-", " -> ",dest.pos)
		if hold:frame+=1
	if not f.impact or n>=350:errors.append("impact "+key)
	if f.chain:
		print("KICKS ",legs," damage ",f.chain_total)
		if legs.size()!=4*f.victims.size() or events.size()-before!=5*f.victims.size():errors.append("kick count")
		for i in legs.size():
			if (i%2==0 and legs[i]>=0.) or (i%2==1 and legs[i]<=0.):errors.append("kick side")
	elif events.size()-before!=(5 if id==13 else (1 if f.victims[0]==who else 2)):errors.append("audio "+key)
	if not hold:events.resize(before)
	return key

func run(g):
	var root=OS.get_environment("GDROOT")
	frames=root.path_join("帧")
	record=OS.get_cmdline_user_args().has("--record")
	full=OS.get_cmdline_user_args().has("--showcase")
	var old=JSON.parse_string(FileAccess.get_file_as_string(root.path_join("old.json")))
	g.profile.bank=9
	g.profile.saves[1]=old.saves[1]
	g.resume(1,false)
	g.martial_init()
	g.s.friend=false
	g.gate_talk()
	while g.screen=="talk":g.talk_next()
	g.gate_combat()
	var f=g.fight
	watch(f)
	var guard=f.target
	if full:
		guard.school=9
		guard.bag=["pierce","sweep","lift"]
	var seen=[]
	for i in 3:
		var k=await play(g,f,guard,-1)
		seen.append(k)
	seen.sort()
	if seen!=["lift","pierce","sweep"]:errors.append(seen)
	for speed in [1,2]:
		f.rate=speed
		for i in 3:await play(g,f,guard,-1,false)
	f.rate=0
	var previous=guard.previous
	for i in 30:
		var plan=f.Moves.plan(guard)
		var used=f.Moves.take(guard,-1)
		if used!=plan or used==previous:errors.append("bad plan")
		previous=used
	f.hero.gear=0
	f.blade=0
	var old_phase=f.phase
	f.phase=1
	for weapon in [0,3,4]:
		f.hero.gear=weapon
		f._begin(f.hero,8,f.target)
		if f.phase!=1:errors.append("sword without sword")
	f.hero.gear=0
	f.phase=old_phase
	for id in [0,1,2,9,4,5,6,3,7,10,11,12,13]:
		await play(g,f,f.hero,id,full or id in [0,1,2,6])
	f.hero.gear=1
	f.blade=1
	if full:
		f.hero.school=1
		f.hero.bag=["jian","slice","rise"]
	for i in 3:await play(g,f,f.hero,8)
	# Let the renderer flush the equipment update before deleting this fight.
	await RenderingServer.frame_post_draw
	f.free()
	g.go("prep")
	g.boss=false
	g.sparring=false
	g.combat()
	f=g.fight
	watch(f)
	var original=f.target.body
	f.stage_3d.actors.erase(original)
	original.queue_free()
	f.target.body=f.stage_3d.spawn(3)
	f.target.body.set_meta("duel",true)
	f._update_view()
	f.target.gear=3
	for gear in [3,4,0,2]:
		f.target.gear=gear
		seen=[]
		if full and gear==0:
			f.target.school=gear
			f.target.bag=["fist","palm","kick"]
		if gear in [3,4]:
			f.target.school=gear
			f.target.bag=["chop","cut","draw"] if gear==3 else ["smash","swing","jab"]
		for i in 3:seen.append(await play(g,f,f.target,-1,gear!=2))
		for k in seen:
			if seen.count(k)!=1:errors.append("repeat "+k)
	for id in [16,17]:await play(g,f,f.target,id,false)
	for speed in [1,2]:
		f.rate=speed
		for gear in [1,2,3,4]:
			f.target.gear=gear
			for i in 3:await play(g,f,f.target,-1,false)
		f.target.gear=2
		for i in 3:await play(g,f,f.hero,-1,false)
	for speed in [2,4]:
		for stem in ["gather","wind"]:
			var asset="res://audio/dragon_"+stem+"_x"+str(speed)+".wav"
			if not ResourceLoader.exists(asset) or load(asset).get_length()<=.01:errors.append(asset)
	f.rate=0
	var second=f._spawn("巡山客",3,Vector2(256,657),145,15,24,.1)
	second.gear=4
	for speed in [0,1,2]:
		f.rate=speed
		await play(g,f,f.hero,2,speed==0)
		if f.target==null or f.victims.size()!=2 or f.chain_total!=f.victims[0].cap-f.victims[0].hp+second.cap-second.hp:errors.append("group damage")
		if f.hero.pos.distance_to(f.hero.home)>1.:errors.append("return")
	var original_test=g.test
	var original_sound=g.sound
	g.test=false
	g.sound=true
	g.cue("martial/pierce")
	g.test=original_test
	g.sound=original_sound
	var player=f.get_child(-1)
	if not (player is AudioStreamPlayer and player.playing):errors.append("live audio")
	else:
		f.paused=true
		f._process(.016)
		if not player.stream_paused:errors.append("pause")
		f.paused=false
		f._process(.016)
		if player.stream_paused:errors.append("resume")
		player.stop()
		player.queue_free()
	for key in ["parry","block","medicine"]:
		var path="res://audio/martial/"+key+".wav"
		if not ResourceLoader.exists(path) or load(path).get_length()<=.01:errors.append(key)
	if record:
		var file=FileAccess.open(root.path_join("events.json"),FileAccess.WRITE)
		file.store_string(JSON.stringify([frame,events]))
		file.close()
	print("CLEARANCE ",clearance," floor ",floor_gap)
	if clearance<0. or floor_gap<=0.:errors.append("weapon clearance")
	print("BLADE ",edge_frames," min alignment ",least_edge)
	if edge_frames<20 or least_edge<.75:errors.append("edge alignment")
	print("GRIP ",grip_frames," max error ",grip_max)
	if grip_max>.025:errors.append("contact")
	print("ARSENAL ",samples.size()," clips frames ",frame," errors ",errors)
	await g.get_tree().create_timer(.23).timeout
	g.get_tree().quit(0 if errors.is_empty() else 1)
