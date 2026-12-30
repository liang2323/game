extends RefCounted

func fail(g,why):
	push_error("MIX_FAIL "+why)
	g.get_tree().quit(1)

func run(g):
	var root=OS.get_environment("GDROOT")
	if root.is_empty() or not g.test or not g.path.begins_with(root):return fail(g,"isolated save")
	var tree=g.get_tree()
	g.test=false
	var heard=[]
	g.prompt_played.connect(func(n):heard.append(n))
	g.set_score("title")
	await g.snap("卷首声音")
	g.test_click(96,900)
	await tree.create_timer(.41).timeout
	if g.music_enabled or (g.player.playing and not g.player.stream_paused):return fail(g,"music toggle")
	g.test_click(244,900)
	var saved=JSON.parse_string(FileAccess.get_file_as_string(g.path))
	if saved.music or saved.sound:return fail(g,"save switches")
	g.test_click(96,900)
	g.test_click(244,900)
	await tree.create_timer(.85).timeout
	if not g.sound or not g.player.playing or g.player.stream_paused:return fail(g,"restore")
	g.profile.bank=9
	g.new_life(1)
	g.answer(0);g.answer(0);g.answer(0)
	g.choose_era();g.pick_era(1);g.check_enter()
	g.test_arrival()
	while g.screen=="talk":g.talk_next()
	g.go("world")
	g.go("forge")
	g.buy_weapon(3);g.equip_here(3)
	g.gate_talk()
	while g.screen=="talk":g.talk_next()
	var intro=AudioEffectRecord.new()
	var slot=AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,intro)
	intro.set_recording_active(true)
	g.gate_combat()
	if heard.count("engage")!=1 or not g.combat_voice.playing:return fail(g,"entrance")
	var f=g.fight
	f.set_process(false)
	var signals=[]
	f.cue.connect(func(id):signals.append(id))
	await tree.create_timer(.45).timeout
	if not g.player.stream_paused:return fail(g,"battle music")
	await tree.create_timer(3.05).timeout
	intro.set_recording_active(false)
	if intro.get_recording().save_to_wav(root.path_join("入阵.wav"))!=OK:return fail(g,"entrance capture")
	AudioServer.remove_bus_effect(0,slot)
	print("ENGAGE_OK")
	var position=g.player.get_playback_position()
	var rec=AudioEffectRecord.new()
	rec.format=AudioStreamWAV.FORMAT_16_BITS
	var index=AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,rec)
	rec.set_recording_active(true)
	heard.clear()
	g.sound=false
	g.sound_mark("page")
	if not heard.is_empty():return fail(g,"mute")
	g.sound=true
	for k in ["tap","tap","page","reply","unroll","reward"]:
		g.sound_mark(k)
		await tree.create_timer(.95 if k in ["reward","unroll"] else .47).timeout
	if heard.size()!=6:return fail(g,"touch cues")
	for i in 800:
		if f.phase==1:break
		f._process(.016)
	if f.phase!=1 or not signals.is_empty() or heard.count("turn")!=1:return fail(g,"turn cue")
	await tree.create_timer(.52).timeout
	var ally=f._spawn("枪兵",9,Vector2(154,561),78,12,24,.1)
	f._press(17)
	if heard.count("target")!=1 or f.target!=ally:return fail(g,"target change")
	f.target=f.team[1]
	ally.hp=0
	await tree.create_timer(.48).timeout
	f._end(true)
	g.sound_mark("reward")
	if not g.combat_voice.playing or heard.back()!="victory":return fail(g,"reward interrupted victory")
	await tree.create_timer(4.1).timeout
	f._end(false)
	await tree.create_timer(4.5).timeout
	if heard.count("victory")!=1 or heard.count("defeat")!=1:return fail(g,"result cues")
	print("PROMPTS ",heard)
	rec.set_recording_active(false)
	if rec.get_recording().save_to_wav(root.path_join("提示新声.wav"))!=OK:return fail(g,"prompt capture")
	rec.set_recording_active(true)
	for who in [f.hero,f.target,f.hero,f.target,f.hero]:
		for actor in f.team:actor.hp=actor.cap
		var dest=f.hero if who!=f.hero else f.target
		f._begin(who,-1,dest)
		while f.phase==2:
			await tree.process_frame
			f._process(minf(.05,g.get_process_delta_time()))
		await tree.create_timer(.2).timeout
	await tree.create_timer(.32).timeout
	rec.set_recording_active(false)
	var audio=rec.get_recording()
	AudioServer.remove_bus_effect(0,index)
	if audio==null or audio.save_to_wav(root.path_join("城门交手.wav"))!=OK:return fail(g,"audio capture")
	if signals.size()!=10:return fail(g,"action cues")
	print("MIX_CLIPS ",signals)
	f._end(true);f._continue()
	await tree.create_timer(.82).timeout
	print("RESUME screen ",g.screen," paused ",g.player.stream_paused," playing ",g.player.playing," old ",position," new ",g.player.get_playback_position())
	if g.player.stream_paused or not g.player.playing or g.player.get_playback_position()<=position:return fail(g,"resume")
	print("MIX_OK title controls saved, UI prompts and both results, battle muted score, resume from ",position," to ",g.player.get_playback_position())
	g.test=true
	g.quiet_audio()
	tree.quit()
