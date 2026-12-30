extends SceneTree
# Drive Godot's event dispatch in a separate instance. Never alter a player's saves.
var game
var filming=false
var fault=false
func _initialize():
	call_deferred("begin")
func delay(frames):
	for i in (frames if filming else mini(frames,4)):
		await process_frame
func click(x,y):
	var mv=InputEventMouseMotion.new()
	mv.position=Vector2(x,y)
	mv.global_position=mv.position
	root.push_input(mv,true)
	await delay(5)
	for down in [true,false]:
		var a=InputEventMouseButton.new()
		a.position=Vector2(x,y)
		a.global_position=a.position
		a.button_index=MOUSE_BUTTON_LEFT
		a.pressed=down
		root.push_input(a,true)
	await delay(4)
func press(k):
	for down in [true,false]:
		var a=InputEventKey.new()
		a.keycode=k;a.pressed=down
		root.push_input(a,true)
	await delay(4)
func check(scene):
	if game.screen!=scene:
		push_error("Expected %s but reached %s in frame %d"%[scene,game.screen,Engine.get_process_frames()])
		fault=true
		quit(1)
		return false
	print("PASS ",scene," audio ",game.player.playing," ",game.player.get_playback_position())
	return true
func option(text: String):
	var choices=game.discipline.school_options(game)
	for i in choices.size():
		if choices[i][0].begins_with(text) and choices[i][2]:
			await click(561+(i%2)*318,607+int(i/2.0)*58)
			return
	fail("Missing school action "+text)

func begin():
	filming=OS.get_cmdline_user_args().has("--movie")
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	var folder=OS.get_environment("GDROOT").path_join("制作与测试").path_join("存档")
	DirAccess.make_dir_recursive_absolute(folder)
	game.path=folder.path_join("师门走查.json")
	game.profile={"bank":9,"lives":0,"saves":[{},{},{}],"records":[{},{},{}],"sound":true}
	game.sound=true
	game.player.stream_paused=false
	await delay(58)
	print("background in title ",game.player.is_playing()," samples ",game.player.stream.loop_end," music ",game.player.stream.get_length())
	await click(103,514)
	if not check("quiz"):return
	await delay(31)
	await click(637,428)
	await delay(30)
	await click(657,521)
	await delay(27)
	await click(658,432)
	if not check("birth"):return
	await delay(18)
	await click(776,341)
	await delay(14)
	await click(693,526)
	await delay(20)
	await click(974,838)
	if not check("era"):return
	await delay(20)
	await click(634,470)
	await delay(22)
	await click(997,838)
	if not check("talk"):return
	for i in 3:
		await delay(48 if i<2 else 28)
		await press(KEY_SPACE)
	if not check("world"):return
	await delay(20)
	await click(483,278)
	if not check("school"):return
	await delay(48)
	await option("拜入门下")
	if game.s.master.is_empty():
		fail("apprenticeship");return
	await option("入书房研习")
	if not game.discipline.school_view:
		fail("reading menu");return
	await capture("研习")
	await delay(44)
	await option("研习 15 日")
	if int(game.s.school_days)!=15 or game.day(game.s.tick)!=16:
		fail("reading days");return
	if int(game.s.practice)!=11:
		fail("reading practice points");return
	await delay(45)
	await press(KEY_ESCAPE)
	await press(KEY_I)
	if not check("people"):return
	await capture("属性")
	await delay(47)
	await click(625,183)
	await capture("小传")
	await delay(42)
	await click(900,183)
	await delay(51)
	var hp:int=game.power()[0]
	await click(813,678)
	if game.power()[0]!=hp+14 or int(game.s.channels[0])!=1 or int(game.s.practice)!=10:
		fail("channel did not change the actual character");return
	await capture("冲穴")
	await delay(55)
	await press(KEY_ESCAPE)
	await click(483,278)
	await option("到石坪切磋")
	if not check("battle"):return
	if game.fight.hero.cap!=hp+14:
		fail("battle used a stale attribute");return
	var puppet:Node3D=game.fight.hero.body
	var animator:AnimationPlayer=puppet.get_meta("animator")
	if not puppet.find_children("*","Skeleton3D",true,false).size() or not animator.has_animation("punch"):
		fail("battle lacked a skinned figure with animation");return
	for i in 120:
		if game.fight.phase==1:break
		await process_frame
	if game.fight.phase!=1:
		fail("combat turn unavailable");return
	await capture("切磋_待机")
	await delay(23)
	var old_hp:int=game.fight.target.hp
	await press(KEY_0)
	for i in range(80):
		if game.fight.target.hp<old_hp:break
		await process_frame
	if game.fight.target.hp>=old_hp:
		fail("keyboard attack did not deal damage");return
	await capture("切磋_命中")
	await delay(37)
	await press(KEY_I)
	if not check("people"):return
	if not is_instance_valid(game.fight) or game.fight.visible:
		fail("attribute sheet did not pause battle");return
	await delay(33)
	await press(KEY_ESCAPE)
	if not check("battle"):return
	await press(KEY_A)
	for i in range(600):
		if game.fight.phase==3:break
		await process_frame
	if game.fight.phase!=3 or not game.fight.won:
		fail("duel did not finish");return
	for tick in 120:
		if game.fight.result_age>=.65:break
		await process_frame
	await press(KEY_ENTER)
	if not check("school"):return
	var saved=JSON.parse_string(FileAccess.get_file_as_string(game.path))
	var state=saved.saves[1]
	if int(state.channels[0])!=1 or state.master!=game.s.master or int(state.field_exp)!=12 or int(state.practice)!=11 or int(state.stage)!=0:
		fail("duel rewards, channel or main quest save");return
	await delay(52)
	print("SCHOOL_3D_INPUT_OK")
	game.hits.clear()
	game.quiet_audio()
	game.queue_free()
	# The audio mixer advances on wall time even in fixed-step rendering.
	var until=Time.get_ticks_msec()+350
	while Time.get_ticks_msec()<until:await process_frame
	quit(0)

func fail(step: String) -> void:
	push_error(step)
	quit(1)

func capture(title: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var folder: String = OS.get_environment("GDROOT").path_join("制作与测试")
	root.get_texture().get_image().save_png(folder.path_join("师门_"+title+".png"))
