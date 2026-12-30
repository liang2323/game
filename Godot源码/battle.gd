extends Control

signal finished(win: bool, hp_left: int, mp_left: int, items: Array)
signal cue(kind: String)
signal prompt(kind:String)
signal skill_used(id: int)

# 阵位以脚底为基准。行动指令 -1 普攻，0..12 武学，20..23 药品，16..17 敌方招式。
class Fighter:
	var title: String
	var home: Vector2
	var resting_offset:=Vector2.ZERO
	var pos: Vector2
	var body: Node3D
	var gear := 0
	var hostile := false
	var chief := false
	var hp: int
	var cap: int
	var power: int
	var speed: float
	var gauge: float
	var ready_at:=INF
	var guard := false
	var turns := 0
	var school := -1
	var bag: Array = []
	var previous := ""
	var hurt := 0.0
	var fallen := 0.0
	var expose := 0
	var counter := 0
	var empower := 0

enum Phase { FILL, CHOOSE, MOVE, END }
const GOLD := Color("efc57e")
const SILK := Color("fff0ca")
const JADE := Color("79eed1")
const RED := Color("ff9074")
const INK := Color("081b1b")
const MED := ["金疮药","养气散","九花丸","疾风露"]
const HELP := ["恢复气血 60 点","恢复内力 40 点","气血、内力全部恢复","立即获得行动机会，下一招后保留六成行动"]
const HOT := [KEY_Q, KEY_W, KEY_E, KEY_R]
const RINGS := [Vector2(914,880),Vector2(994,880),Vector2(1074,880),Vector2(1154,880),Vector2(1234,880)]
const BUTTON := ["普攻","自动","倍速","暂停","认输"]
const KEYTIP := ["0","A","S","空格","Esc"]
const RATE := [1,2,4]
const NAMES := ["太祖长拳","碎浪掌","回风腿","抱元式","飞燕步","五气引","破阵掌","听潮诀","流光剑","凌虚指","清心诀","回雁式","踏浪行","金龙气劲"]
const COST := [0,14,18,0,10,25,20,15,12,8,6,8,6,24]
const COLORS := [Color("f3c580"),Color("80dbff"),Color("b1ffd9"),Color("ffda77"),Color("93eeff"),Color("6cf0bd"),Color("ff8859"),Color("80ffbb"),Color("7fffee"),Color("d6aeff"),Color("c4d7ff"),Color("ffc18c"),Color("b3f5e0"),Color("ffd278")]
var bg: Texture2D
const Cast=preload("res://cast.gd")
var player_style:=0
var faces: Texture2D
var opponent_face := 7
var player_face := 0
var font: Font
var ui: Font
var hud: Control
var rubble=preload("res://dragon_debris.gd").new()
var dragon_pose = preload("res://dragon_palms.gd").new()
var dragon = preload("res://dragon_qi.gd").new()
var field=preload("res://battle_depth.gd").new()
var stage_3d = preload("res://battle_stage.gd").new()
var team: Array[Fighter] = []
var hero: Fighter
var target: Fighter
var mover: Fighter
var victims: Array[Fighter] = []
var skills: Array
var slots: Array
var med_order: Array = [0,1,2,3]
var stock: Array
var mp: int
var mp_cap: int
var phase := Phase.FILL
var auto_play := false
var paused := false
var confirm := false
var won := false
var sent := false
var haste := false
var rate := 0
var clock := 0.0
var elapsed := 0.0
var duration := 1.0
var practice_count:=[0,0,0,0]
var craft:Array=[0,0,0,0]
var dragon_first:=0
var dragon_second:=0
var action_speed:=1.
func weapon_school(id:int)->int:
	if id==8:return 1
	return [0,1,1,2,3][clampi(blade,0,4)] if id==-1 else 0
func pace(f:Fighter)->float:
	# Below half health, both sides gradually lose up to 20% initiative.
	var health:=clampf(float(f.hp)/maxi(1,f.cap),0.,1.)
	var speed:=maxf(1.,f.speed)*(1.-.2*(1.-smoothstep(.0,.5,health)))
	if f==hero:speed*=action_speed*(.88+.12*float(mp)/maxi(1,mp_cap))
	return speed
func first_wave():
	var victim:Fighter=victims[0]
	var raw:=roundi(hero.power*.93*(1.+.04*_tier(13))*(.28 if victim.guard else 1.)*(.5 if victim.counter>0 else 1.)*(1.+.02*int(craft[0]/4.)))
	dragon_first=clampi(raw,0,maxi(0,victim.hp-1))
	victim.hp-=dragon_first
	victim.hurt=.32
	shake=.124
	_effect(victim,"震掌  −%d"%dragon_first,GOLD)
	cue.emit("martial/wave_hit")

var move_id := -1
var move_name := ""
const Moves = preload("res://combat_moves.gd")
var form := ""
var wind_sent := false
var contact_offset := Vector2.ZERO
var defended := false
var style_fx = preload("res://combat_fx.gd").new()
var last_auto := -99
var impact := false
var chain:=false
var punches:=0
var chain_total:=0
var kick_mark:=-1.
var kick_center:=Vector2.ZERO
var step_target:=0
const BEAT:=.22
const PASS_TIME:=1.55
const FIRST_KICK:=.62
const ARMED:=preload("res://martial_pose.gd").WEAPONS
var effects: Array[Dictionary] = []
var message := ""
var ttl := 0.0
var hover := -1
var records: Array[String] = []
var shake := 0.0
var serial := 0
var blade := 0
var breath_level:=0
var result_age := 0.0
var trail: Array[Vector2] = []
var finger_ranged := false
var branches: Array = []
var mastery: Array = []
var root := 0
var first_attack := true

func start(cfg: Dictionary) -> void:
	for f in team:
		if is_instance_valid(f.body):
			f.body.queue_free()
	team.clear()
	craft=cfg.get("craft",[0,0,0,0]);practice_count=[0,0,0,0];action_speed=1.
	effects.clear()
	records.clear()
	victims.clear()
	mover = null
	target = null
	phase = Phase.FILL
	sent = false
	paused = false
	confirm = false
	haste = false
	clock = 0.0
	_clear_order()
	turn_started=false
	action_speed=1.
	ttl = 0.0
	shake = 0.0
	serial = 0
	size = Vector2(1280,960)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if not hud:
		hud = Control.new()
		hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.size = size
		hud.z_index = 10
		add_child(hud)
		hud.draw.connect(_paint)
		add_child(dragon)
		add_child(rubble)
	rubble.hits.clear()
	bg = cfg.get("bg")
	faces = cfg.get("faces")
	opponent_face = int(cfg.get("partner_face", 7))
	player_face = int(cfg.get("skin", 0))
	player_style=int(cfg.get("look",player_face))
	font = cfg.get("font")
	ui = cfg.get("ui")
	if not ui:
		ui = ThemeDB.fallback_font
	if not font:
		font = ui
	stage_3d.era=int(cfg.get("era",1))
	stage_3d.setup(self)
	field.setup(stage_3d)
	style_fx.setup(self)
	blade = cfg.get("blade",0)
	breath_level=int(cfg.get("breath",0))
	skills = cfg.get("skills",[])
	branches = cfg.get("branches",[]).duplicate()
	mastery = cfg.get("mastery",[]).duplicate()
	root = int(cfg.get("root",0))
	first_attack = true
	slots = cfg.get("slots",[]).duplicate()
	med_order = cfg.get("meds",[0,1,2,3]).duplicate()
	stock = cfg.get("items",[]).duplicate()
	while slots.size() < 8:
		slots.append(-1)
	while stock.size() < 4:
		stock.append(0)
	mp = maxi(0,cfg.get("mp",90))
	mp_cap = maxi(mp,cfg.get("max_mp",cfg.get("mp_max",90)))
	var hp := maxi(0,cfg.get("hp",200))
	var ally: String = cfg.get("ally","")
	hero = _spawn(cfg.get("hero","少侠"), cfg.get("look",cfg.get("skin",0)),cfg.get("hero_pos",Vector2(897,624)),hp,cfg.get("atk",28),cfg.get("spd",35),0.68)
	hero.gear = blade
	hero.cap = maxi(hp,cfg.get("max_hp",cfg.get("hp_max",200)))
	if cfg.get("road_boost",0.)>0.:
		hero.gauge=minf(1.,hero.gauge+float(cfg.road_boost))
		_effect(hero,"识路 · 抢先",JADE)
	if _has_branch(2,1): hero.gauge = minf(1.0,hero.gauge+0.2)
	if not ally.is_empty():
		var friend := _spawn(ally,2,cfg.get("ally_pos",Vector2(1090,468)),150,21,30,0.25)
		friend.gear=cfg.get("ally_blade",0)
		if int(cfg.get("bond",0))>0:
			friend.gauge=minf(1.0,friend.gauge+0.2)
			friend.power+=4
	var foes: Array = cfg.get("foes",[])
	for i in range(foes.size()):
		var boss: bool = i == 0 and cfg.get("boss",false)
		var p := Vector2(351,604) if foes.size() == 1 else (Vector2(490,520) if i == 0 else Vector2(244,642))
		if foes.size()==2 and cfg.has("road"):p=Vector2(545,527) if i==0 else Vector2(295,625)
		if foes.size()==3:p=[Vector2(480,579),Vector2(232,419),Vector2(252,652)][i]
		if i==0 and cfg.has("foe_pos"):p=cfg["foe_pos"]
		elif i==1 and cfg.has("foe_pos2"):p=cfg["foe_pos2"]
		var life := 97 if ally else 81
		var power := 15
		if boss:
			life = 368 if ally else 267
			power = 36
			if not ally and foes.size() > 1:
				life = 233
				power = 32
		var foe_style := int(cfg.get("foe_style",0))
		var style := foe_style if foe_style>0 else (4 if boss else (5 if cfg.get("sparring",false) else 3))
		if cfg.has("road"):
			if foes[i] in ["绑匪头目","卢掌印","押印人"]:style=4
			elif foes[i] in ["二师兄","短刀客"]:style=5
			elif foes[i] in ["劫路刀客","山贼","伏路刀客","追来的叛徒","叛门刀客"]:style=13
		if foes[i] in ["猛虎","山狼"]:style=11 if foes[i]=="猛虎" else 12
		var foe := _spawn(foes[i],style,p,life,power,32 if boss else 24,maxf(.02,.44-i*.21))
		if foe_style>0:
			if cfg.has("foe_blade"):foe.gear=int(cfg.foe_blade)
			if cfg.has("foe_hp"):
				foe.hp=int(cfg["foe_hp"]);foe.cap=int(cfg["foe_hp"])
			if cfg.has("foe_power"):foe.power=int(cfg["foe_power"])
		elif not boss and not cfg.get("sparring",false):
			foe.gear=cfg.get("foe_blade",{"江六":3,"巡山客":4,"灰衣客":4,"随从":3}.get(foe.title,2))
		if cfg.has("road"):
			foe.chief=false
			if style==12 and i>0:
				foe.body.alternate=true
				foe.turns=1
			foe.gear=1 if foes[i] in ["顾长风","二师兄","卢掌印"] else (4 if str(foes[i]).contains("棍") else 3)
			if style in [11,12]:
				foe.gear=0
				foe.cap=126 if style==11 else 143
				foe.hp=foe.cap
				foe.power=18;foe.speed=30
		if foe.body.has_meta("identity"):
			var drawn=foe.body
			foe.gear=drawn.GEAR[drawn.atlas][drawn.row]
			if foe.gear==9:drawn.set_meta("spear",true)
	target = _first(true)
	records.append("凝神待发")
	if not target or hero.hp == 0:
		_end(hero.hp > 0)
	_update_view()
	set_process(true)
	set_process_input(true)
	if target and hero.hp>0:prompt.emit("engage")

func _spawn(title: String, style: int, pos: Vector2, hp: int, power: int, speed: float, gauge: float) -> Fighter:
	var f := Fighter.new()
	f.title = title
	f.home = pos
	f.pos = pos
	f.hostile = style in [3,4,5,9,11,12,13] and not team.is_empty()
	f.chief = style == 4
	f.cap = hp
	f.hp = hp
	f.power = power
	f.speed = maxf(1,speed)
	f.gauge = gauge
	f.body = stage_3d.spawn(style,title if f.hostile else "")
	f.body.set_meta("duel",true)
	team.append(f)
	return f

func _first(hostile: bool, after: Fighter = null) -> Fighter:
	var start_at := team.find(after)+1
	for n in team.size():
		var f := team[(start_at+n)%team.size()]
		if f.hostile == hostile and f.hp > 0:
			return f
	return null

func _has_branch(i: int, b: int) -> bool:
	return i >= 0 and i < branches.size() and int(branches[i]) == b

func _tier(id: int) -> int:
	var n := int(mastery[id]) if id >= 0 and id < mastery.size() else 0
	return 2 if n >= 8 else (1 if n >= 3 else 0)

func _feiyan_keep() -> float:
	var keep := .6 + .08 * _tier(4)
	if _has_branch(3,1): keep += .2
	return minf(keep, .97)

func _skill(id: int) -> Dictionary:
	return skills[id] if id < skills.size() else {}

func _cost(id: int) -> int:
	return _skill(id).get("cost",COST[id] if id >= 0 and id < COST.size() else 0)

func _name_of(id: int) -> String:
	if id == -1:
		return "普通攻击"
	if id >= 20:
		return MED[id-20]
	if id == 17:
		return "裂地惊雷"
	if id == 16:
		return "沉锋"
	return _skill(id).get("name",NAMES[id] if id >= 0 and id < NAMES.size() else "攻击")

func set_auto(on: bool) -> void:
	auto_play = on
	if on:_clear_order()

func _process(delta: float) -> void:
	if not hero or sent:
		return
	hover = _button(get_local_mouse_position())
	mouse_default_cursor_shape = CURSOR_POINTING_HAND if hover >= 0 else CURSOR_ARROW
	for player in get_children():
		if player is AudioStreamPlayer and player.stream_paused!=(paused or confirm):
			player.stream_paused=paused or confirm
	if not paused and not confirm:
		var dt: float = minf(delta,0.1)*RATE[rate]
		clock += dt
		if phase == Phase.END: result_age += dt
		ttl -= delta
		for fx in effects:
			fx.age += dt
		while effects.size() and effects.front().age > 1.1:
			effects.pop_front()
		for f in team:
			f.hurt = maxf(0,f.hurt-dt)
			if f.hp <= 0:
				f.fallen = minf(1,f.fallen+dt*1.15)
		shake = maxf(0,shake-dt)
		_tick(dt)
	_update_view()

# All living fighters except the current attacker charge on the same clock.
# A manual player reserves a full bar, never the entire timeline.
var pending:=-99
var ordered_at:=INF
var pending_target:Fighter
var turn_started:=false

func _charge(dt:float):
	for f in team:
		if f.hp<=0 or f==mover:continue
		if f.gauge<1.:
			f.ready_at=INF
			var speed:=pace(f)/62.
			var wait:float=(1.-f.gauge)/speed
			f.gauge=minf(1.,f.gauge+speed*dt)
			if f.gauge>=1.:f.ready_at=clock-dt+minf(dt,wait)
		if f.gauge<1.:continue
		if f.ready_at==INF:f.ready_at=clock-dt
		f.guard=false
		if f==hero and not turn_started:
			turn_started=true
			_hero_turn_start()
			if not auto_play:prompt.emit("turn")

func _dispatch():
	var next:Fighter
	var earliest:=INF
	for f in team:
		if f.hp<=0 or f.gauge<1.:continue
		var at:=f.ready_at
		if f==hero:
			if pending!=-99:at=maxf(at,ordered_at)
			elif not auto_play:continue
		if at<earliest:
			next=f
			earliest=at
	phase=Phase.CHOOSE if hero.gauge>=1. else Phase.FILL
	if next==null:return
	if next==hero and pending!=-99:
		var id:=pending
		var aim:=pending_target
		_clear_order()
		if not aim or aim.hp<=0:aim=target
		if id>=20 and not _can_drink(id):
			_tip("用药条件已变，请重新选择")
			return
		if id>=0 and id<20 and (not slots.has(id) or mp<_cost(id)):
			_tip("配招或内力已变，请重新选择")
			return
		if aim:_begin(hero,id,aim)
	else:_ai(next)

func _clear_order():
	pending=-99
	ordered_at=INF
	pending_target=null

func _can_drink(id:int)->bool:
	return stock[id-20]>0 and not ((id==20 and hero.hp>=hero.cap) or (id==21 and mp>=mp_cap) or (id==22 and hero.hp>=hero.cap and mp>=mp_cap) or (id==23 and haste))

func _tick(dt: float) -> void:
	if phase==Phase.END:return
	_charge(dt)
	if phase!=Phase.MOVE:
		_dispatch()
		return
	if phase==Phase.MOVE:
		var before_move=elapsed
		elapsed = minf(duration,elapsed+dt)
		if chain:
			_chain_tick(before_move)
		var wind_at:float=duration*.48-minf(duration*.24,.177*RATE[rate])
		if mover.body.has_meta("cat"):
			wind_at=duration*(.12 if move_name in ["伏地扑击","掠身扑咬"] else .225)
		if not wind_sent and elapsed>=wind_at:
			wind_sent=true
			cue.emit(wild_sound(false) if mover.body.has_meta("cat") else "martial/"+form)
		if move_id==13 and before_move<duration*.48 and elapsed>=duration*.48:first_wave()
		if move_id==13 and before_move<duration*.52 and elapsed>=duration*.52:
			cue.emit("dragon_wind")
		if not chain and not impact and elapsed >= duration*(.80 if move_id==13 else .48):
			_resolve()
		if elapsed >= duration:
			if hero.hp <= 0 or not _first(true):
				_end(hero.hp > 0)
			else:
				phase = Phase.FILL
			mover = null

func _hero_turn_start() -> void:
	if breath_level>0:mp=mini(mp_cap,mp+ceili(breath_level*.5))
	if _has_branch(0,0):
		_restore(maxi(1,roundi(hero.cap*0.03)),0)
	if _has_branch(1,1):
		_restore(0,4)

func _ai(f: Fighter) -> void:
	if f.hostile:
		var aim := hero
		if not f.chief and team.size() > 1 and not team[1].hostile and team[1].hp > 0 and f.turns%2 == 0:
			aim = team[1]
		_begin(f,17 if f.chief and f.turns%3 == 2 else (16 if f.chief else -1),aim)
	elif f != hero:
		_begin(f,1 if f.turns%3 == 2 else -1,target)
	else:
		var many := _first(true,target) != target
		var choices := [6,1,4] if not many else [5,2,6,1,4]
		if not many: choices.push_front(13)
		if hero.hp < hero.cap*0.36:
			choices.push_front(7)
		if blade in [1,2]: choices.push_front(8)
		choices.append_array([5,2,9,0,10,11,12])
		if last_auto in choices and last_auto!=7:
			choices.erase(last_auto)
			choices.append(last_auto)
		for id in choices:
			if slots.has(id) and mp >= _cost(id) and (id!=8 or blade in [1,2]):
				_begin(hero,id,target)
				return
		_begin(hero,-1,target)

func _begin(f: Fighter, id: int, aim: Fighter) -> void:
	if id == 8 and f.gear not in [1,2]:
		_tip("流光剑须装备剑。回镇购买并佩带。")
		return
	f.ready_at=INF
	if f==hero:
		_clear_order()
		turn_started=false
	trail.clear()
	mover = f
	move_id = id
	form = Moves.take(f,id)
	contact_offset=Vector2.ZERO
	if f==hero:last_auto=id
	move_name = Moves.TITLES[form] if id==-1 else _name_of(id)
	if f.body.has_meta("cat"):
		move_name=beast_move(f)
		f.body.set_meta("beast_move",move_name)
		form="fist"
	if id==8:move_name+=" · "+str(Moves.TITLES[form])
	victims.clear()
	if id in [3,7,10,11,12,20,21,22,23]:
		victims.append(f)
	elif id in [2,5,17]:
		for v in team:
			if v.hostile != f.hostile and v.hp > 0:
				victims.append(v)
	else:
		victims.append(aim)
	finger_ranged = false
	if id == 9 and not victims.is_empty():
		# 凌虚指：离得远就在原地用剑指放“指风”，贴脸才过去点穴。
		finger_ranged = stage_3d.ground(f.home).distance_to(stage_3d.ground(victims[0].home)) > 1.65
	f.gauge = 0.0
	if f == hero:
		dragon_first=0;dragon_second=0
		action_speed={-1:1.08,2:.88,4:1.17,5:.92,6:.85,8:1.12,9:1.18,12:1.2,13:.72}.get(id,1.)
		if id in [-1,0,1,2,4,5,6,8,9,13]:practice_count[weapon_school(id)]+=1
		if id >= 20:
			stock[id-20] -= 1
		elif id >= 0:
			mp -= _cost(id)
		if haste or id == 4:
			f.gauge = _feiyan_keep() if id == 4 else .6
			haste = false
		if id == 23:
			haste = true
			f.gauge = 1.0
		if id >= 0 and id < skills.size():
			skill_used.emit(id)
	f.turns += 1
	serial += 1
	impact = false
	duration = 0.88 if id == -1 else (0.76 if victims[0] == f else 1.12)
	if _close_up():
		var dist:=stage_3d.ground(f.home).distance_to(stage_3d.ground(victims[0].home))
		duration=clampf(.86+.077*dist,1.18,1.66)+(.085 if id==8 else .0)
	if form in ARMED:duration+=.55 if form in ["smash","chop"] else .37
	if form in ["fist","boxing","wave","palm","break"]:duration+=.24
	if f.body.has_meta("cat"):
		duration=1.62 if move_name=="伏地扑击" else (1.43 if move_name=="回身扑咬" else 1.14)
	chain=id==2 and not f.body.has_meta("spear")
	punches=0
	chain_total=0
	step_target=0
	kick_mark=-1.
	if chain:
		move_name="回风腿 · 无影脚"
		duration=PASS_TIME*victims.size()+.455
	if id == 9 and finger_ranged:
		duration = 1.05
	if id == 13:
		duration = 4.4
	elapsed = 0.0
	phase = Phase.MOVE
	ttl = 0
	wind_sent = chain or id==13 or victims[0]==f
	defended = victims[0]!=f and (victims[0].guard or victims[0].counter>0)
	if id == 13:
		cue.emit("dragon_gather")
	elif wind_sent and not chain:
		cue.emit("martial/"+form)

func _chain_tick(before:float):
	step_target=mini(floori(elapsed/PASS_TIME),victims.size()-1)
	for i in victims.size():
		var start:=i*PASS_TIME+FIRST_KICK
		if before<start-.184 and elapsed>=start-.184:cue.emit("martial/whirl")
		for j in 4:
			var beat:=start+j*BEAT
			if before>=beat or elapsed<beat:continue
			punches+=1
			trail.clear()
			kick_mark=beat
			var victim:=victims[i]
			var blocked:=victim.guard or victim.counter>0
			kick_center=victim.home-Vector2(0,[110.,134.,117.,139.][j])
			if j==3:
				defended=blocked
				_resolve()
			else:
				victim.hurt=.32
				shake=.048
				cue.emit("martial/block" if blocked else "martial/heel"+str(j))

func kick_place(i:int)->Vector2:
	var source:Vector3=stage_3d.ground(mover.home)
	var dest:Vector3=stage_3d.ground(victims[i].home)
	return stage_3d.camera.unproject_position(dest.move_toward(source,1.012))

func _close_up() -> bool:
	if move_id == 9:
		return not finger_ranged
	return move_id in [-1,0,1,4,6,8,16]

func _effect(f: Fighter, label: String, tint: Color, offset := 0.0) -> void:
	var at := f.home+Vector2(0,-102+offset)
	if f!=mover and mover==hero and _close_up() and move_id!=4:
		var delta := (hero.pos-f.home).normalized()
		at=f.home+Vector2(0,-124)+delta*19
	effects.append({"p":at,"label":label,"tint":tint,"age":0.0,"seed":serial,"qi":move_id==13})

func _restore(hp: int, qi: int) -> void:
	if hp > 0 and _has_branch(4,0):
		hp = roundi(hp*1.25)
	var life := mini(hero.cap-hero.hp,hp)
	var energy := mini(mp_cap-mp,qi)
	hero.hp += life
	mp += energy
	if life:
		_effect(hero,"+"+str(life),JADE)
	if energy:
		_effect(hero,"内力 +"+str(energy),Color("88cfff"),38 if life else 0)

func _resolve() -> void:
	impact = true
	var id := move_id
	var total := 0
	if victims[0] == mover:
		match id:
			3:
				hero.guard = true
				_restore(0,25 + _tier(3)*3 + (3 if _has_branch(5,1) else 0))
				if _has_branch(4,1): _restore(10,0)
				_effect(hero,"抱元 · 护体",GOLD,40)
			7:
				var heal := 65 + _tier(7)*10
				if root == 2: heal = roundi(heal*1.25)
				_restore(heal,0)
			10:
				_restore(0,12 + _tier(10)*2 + (3 if _has_branch(5,1) else 0))
				hero.empower = maxi(hero.empower,30 + _tier(10)*5)
				_effect(hero,"清心 · 蓄势",Color("c4d7ff"),40)
			11:
				hero.counter = 1
				_effect(hero,"回雁 · 待发",Color("ffc18c"),40)
			12:
				hero.gauge = minf(1.0,hero.gauge + .55 + .05*_tier(12))
				hero.empower = maxi(hero.empower,15 + _tier(12)*5)
				_effect(hero,"踏浪 · 抢势",Color("b3f5e0"),40)
			20: _restore(60,0)
			21: _restore(0,40)
			22: _restore(hero.cap,mp_cap)
			23: _effect(hero,"疾风",JADE)
	else:
		var factor: float = {0:1.05,1:1.68,2:1.32,4:1.12,5:1.18,6:2.22,8:1.89,9:1.46,13:2.60,17:1.42}.get(id,1.0)
		var ally_sword := mover != hero and not mover.hostile and mover.gear > 0 and id == -1
		if ally_sword: factor = 1.32
		if mover==hero and id==-1:
			factor=[1.,1.18,1.23,1.30,1.13][clampi(blade,0,4)]
			if blade==4:victims[0].gauge=maxf(0.,victims[0].gauge-.10)
		var bk := 0
		if mover == hero and id == 8: bk = blade
		elif ally_sword: bk = mover.gear
		var emp := mover.empower
		var first_bonus := mover == hero and first_attack and _has_branch(6,1)
		for v in victims:
			if chain and v!=victims[step_target]:continue
			var dmg_f := mover.power*factor
			if mover.body.has_meta("cat"):
				dmg_f*=1.25 if move_name=="回身扑咬" else (.78 if move_name in ["探爪牵制","贴地绊足"] else 1.)
			if mover==hero:
				dmg_f*=1.+.02*mini(12,int(craft[weapon_school(id)]/4.))
				if id==13:dmg_f*=.69
			if v.guard: dmg_f *= .28
			if v.counter > 0: dmg_f *= (.5 - .05*_tier(11))
			if v == hero and _has_branch(0,1): dmg_f *= .88
			if mover == hero and _has_branch(7,0): dmg_f *= 1.08
			if mover == hero and id == 6 and _has_branch(2,0): dmg_f *= 1.25
			if bk == 2: dmg_f *= 1.20
			if mover == hero and id == 5 and root == 1: dmg_f *= 1.15
			if first_bonus: dmg_f *= 1.20
			if v.expose > 0: dmg_f *= 1.18
			if emp > 0: dmg_f *= 1.0 + emp/100.0
			if mover == hero and id in [0,1,2,4,5,6,8,9,13]: dmg_f *= 1.0 + .04*_tier(id)
			var dmg := maxi(1,roundi(dmg_f))
			dmg = mini(dmg,v.hp)
			v.hp -= dmg
			total += dmg
			v.hurt = 0.32
			var suffix := ""
			if mover.body.has_meta("cat") and move_name in ["探爪牵制","贴地绊足"] and not v.guard:
				v.gauge=maxf(0.,v.gauge-.12)
				suffix+=" 绊足"
			if v.guard: suffix += " 抵御"
			if v.counter > 0:
				v.counter = 0
				var back := mini(v.cap-v.hp,12 + 3*_tier(11))
				v.hp += back
				suffix += " 回雁"
				_effect(v,"回气 +"+str(back),JADE,42)
			if v.expose > 0:
				v.expose = 0
				suffix += " 破绽"
			if id == 1:
				v.gauge = maxf(0,v.gauge-(.30 + .06*_tier(1)))
				suffix += " 迟滞"
			if bk == 1:
				v.gauge = maxf(0,v.gauge-.22)
				suffix += " 霜迟"
			elif bk == 2:
				suffix += " 照霞"
			if mover == hero and id == 9 and _tier(9) >= 1:
				v.expose = 1
			_effect(v,"−"+str(dmg)+suffix,RED if not v.hostile else GOLD)
		if chain:
			chain_total+=total
			if step_target<victims.size()-1:
				impact=false
				shake=.075
				cue.emit("martial/block" if defended else "martial/heel3")
				return
			total=chain_total
		if mover == hero:
			if id not in [3,7,10,11,12,20,21,22,23]:
				first_attack = false
			if emp > 0: mover.empower = 0
			if id == 0:
				_restore(0,10 + _tier(0)*2 + (3 if _has_branch(5,1) else 0))
			elif id == 5:
				var pct: float = .50 + .05*_tier(5) + (.15 if _has_branch(5,0) else 0.0)
				if root == 1: pct += .05
				_restore(roundi(total*pct),0)
		if mover.hostile and victims.has(hero) and hero.hp > 0 and _has_branch(7,1):
			hero.gauge = minf(1.0,hero.gauge+.10)
		if target and target.hp <= 0:
			target = _first(true)
		shake = 0.17 if id in [6,13,17] else 0.075
		if id==13:
			dragon_second=total
			total+=dragon_first
			rubble.strike(victims[0].home,hero.home,bg,clock)
			cue.emit("stone_crack")
			cue.emit("dragon_hit")
		elif mover.body.has_meta("cat"):
			shake=.045 if defended else (.131 if mover.title=="猛虎" else .066)
			cue.emit("martial/block" if defended else wild_sound(true))
		elif defended:
			cue.emit("martial/parry" if form in Moves.BLADED and Moves.family(victims[0])!=0 else "martial/block")
		else:
			cue.emit("martial/heel3" if chain else "martial/"+form+"_hit")
	records.push_front(mover.title+" · "+move_name+("   "+str(total) if total else ""))
	if records.size() > 3:
		records.pop_back()

func _end(win: bool) -> void:
	prompt.emit("victory" if win else "defeat")
	won = win
	result_age = 0.0
	phase = Phase.END
	_clear_order()
	mover=null
	trail.clear()
	confirm = false
	paused = false

func _continue() -> void:
	if sent:
		return
	sent = true
	set_process(false)
	set_process_input(false)
	finished.emit(won,hero.hp,mp,stock.duplicate())


func _button(p: Vector2) -> int:
	if confirm:
		if Rect2(448,497,174,52).has_point(p): return 19
		if Rect2(658,497,174,52).has_point(p): return 20
		return -1
	if phase == Phase.END or paused:
		return 15
	for i in 8:
		if _slot(i).has_point(p): return i
	for i in 4:
		if _med(i).has_point(p): return 8+i
	for i in 5:
		if p.distance_to(RINGS[i]) <= 35: return 12+i
	var pick:=-1
	var best:=INF
	for i in team.size():
		var f := team[i]
		if not f.hostile or f.hp<=0:continue
		var local:Vector2=(p-f.pos)/field.scale_at(f.pos.y)
		var radius:=120. if f.body.has_meta("cat") else 86.
		if absf(local.x)>radius or local.y< -229. or local.y>45.:continue
		var score:float=(local+Vector2(0,92)).length_squared()
		if score<best:
			best=score
			pick=30+i
	return pick

func _slot(i: int) -> Rect2:
	return Rect2(24+103*i,842,97,100)

func _med(i: int) -> Rect2:
	return Rect2(24+147*i,777,141,57)

func _input(event: InputEvent) -> void:
	if not hero or sent or not is_visible_in_tree(): return
	var k := -1
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			k = _button(get_local_mouse_position())
		elif event.button_index == MOUSE_BUTTON_RIGHT and confirm:
			k = 19
	elif event is InputEventKey and event.pressed and not event.echo:
		var key: int = event.keycode
		if key >= KEY_1 and key <= KEY_8: k = key-KEY_1
		if key in HOT: k = HOT.find(key)+8
		match key:
			KEY_0,KEY_KP_0: k = 12
			KEY_A: k = 13
			KEY_S: k = 14
			KEY_SPACE,KEY_P: k = 15
			KEY_ESCAPE: k = 19 if confirm else (15 if paused else 16)
			KEY_TAB,KEY_LEFT,KEY_RIGHT: k = 17
			KEY_ENTER,KEY_KP_ENTER: k = 20 if confirm else 18
	else:
		return
	if k >= 0:
		get_viewport().set_input_as_handled()
		_press(k)

func _press(k: int) -> void:
	if sent: return
	if phase == Phase.END:
		if result_age >= .65 and k in [15,18]: _continue()
		return
	if confirm:
		if k == 19: confirm = false
		if k == 20:
			if mover and phase==Phase.MOVE:
				mover.home=mover.pos
			_end(false)
		return
	if k == 15:
		prompt.emit("tap")
		paused = not paused
		return
	if paused: return
	if k >= 30:
		if target!=team[k-30]:prompt.emit("target")
		target = team[k-30]
	elif k == 17:
		var previous=target
		target = _first(true,target)
		if target!=previous:prompt.emit("target")
	elif k == 13:
		prompt.emit("tap")
		set_auto(not auto_play)
	elif k == 14:
		prompt.emit("tap")
		rate = (rate+1)%RATE.size()
	elif k == 16:
		confirm = true
	elif k <= 12:
		if mover==hero or hero.hp<=0 or hero.gauge<1.:
			_tip("行动条尚未蓄满")
			return
		var id: int = slots[k] if k < 8 else (-1 if k == 12 else 20+med_order[k-8])
		if k < 8 and (id < 0 or id >= skills.size()):
			_tip("此栏尚未装备武学")
			return
		if id >= 20:
			if stock[id-20] <= 0:
				_tip("药品已用尽")
				return
			if not _can_drink(id):
				_tip("此刻无需服用")
				return
		elif id >= 0 and mp < _cost(id):
			_tip("内力不足，可用普攻或已学的回气招式")
			return
		if id==8 and hero.gear not in [1,2]:
			_tip("流光剑须装备剑。回镇购买并佩带。")
			return
		pending=id
		pending_target=target
		ordered_at=clock
		ttl=0.
		if phase!=Phase.MOVE:_dispatch()

func _tip(s: String) -> void:
	message = s
	ttl = 1.5

func _update_view() -> void:
	dragon_pose.restore()
	rubble.tick(clock)
	field.update(self)
	var t := elapsed/duration
	var jolt := Vector2(sin(shake*142),cos(shake*111))*shake*35
	for f in team:
		var act := "guard" if f.guard else "idle"
		var kick_time:=-1.
		f.body.set_meta("ground_travel",0.)
		var u := fmod(clock/(2.5 if (f.body.get_meta("azure",false) or f.body.get_meta("articulated",false)) and not f.guard else 1.0),1.0)
		if f.body.has_meta("spear"):u=fmod(clock/3.,1.)
		f.pos = f.home+f.resting_offset+jolt
		if f.hp <= 0:
			act = "down"
			u = f.fallen
		elif f.hurt > 0:
			act = "hit"
			u = 1.0-f.hurt/0.32
			if chain and phase==Phase.MOVE and punches%4!=0:
				u=clampf((.32-f.hurt)/.21,0.,1.)
			f.pos.x += sin(u*PI)*23*(-1 if f.hostile else 1)
		elif f == mover and phase == Phase.MOVE:
			act = "cast"
			u = t
			if chain:
				var local_time:=elapsed-step_target*PASS_TIME
				var begin:Vector2=f.home if step_target==0 else kick_place(step_target-1)
				var spot:=kick_place(step_target)
				var travel:=smoothstep(.0,.444,local_time)
				var back:=smoothstep(duration-.46,duration,elapsed)
				f.pos=begin.lerp(spot,travel).lerp(f.home,back)+jolt
				kick_time=local_time-FIRST_KICK
				if local_time<.396 or back>.02:
					act="run" if back<=.02 else "retreat"
					u=fposmod(elapsed*2.6,1.)
					kick_time=-1.
				else:
					act="idle"
					u=.31
			elif _close_up():
				# 按兵器长度确定落点，地面位移与腾空高度分别采样。
				var start: Vector3 = stage_3d.ground(f.home)
				var end: Vector3 = stage_3d.ground(victims[0].home)
				var gap := .99 if (f.body.get_meta("azure",false) or f.body.get_meta("articulated",false)) else .76
				var sword := move_id==8 or (f.gear!=0 and move_id==-1)
				var spear := f.body.has_meta("spear")
				var sweeping := form=="sweep"
				if form in ["wave","break","palm"]:gap = .91
				if form in ["kick","fly"]:gap=.79
				if form=="fist" and f.hostile:gap=.75
				if sword:gap = 1.63 if f.body.get_meta("style",-1)==2 else 1.825
				if sword and f.gear==4:gap=2.25
				if sword and f.gear==3:gap=1.72
				if form in ["fist","boxing","heavy"]:gap=.86
				if form in ["wave","palm","break"]:gap=.825
				if move_id==9:gap=1.02
				if spear:gap=2.28
				if f.body.has_meta("cat"):gap=f.body.reach()*7.96/960.*field.scale_at(victims[0].home.y)
				if f.body.has_meta("identity"):gap=f.body.distance*7.96/960.*field.scale_at(victims[0].home.y)*(1.04 if f.chief else 1.)
				if victims[0].body.has_meta("cat"):gap+=.66
				var reach:Vector2=stage_3d.camera.unproject_position(end.move_toward(start,gap))
				if f.body.has_meta("cat") or f.body.has_meta("identity"):
					var facing=1. if victims[0].home.x>=f.home.x else -1.
					reach=victims[0].home-Vector2(facing*(gap*960./7.96-9.),0)
				var travel:=smoothstep(0.,.30,minf(t,1.-t))
				if f.body.has_meta("cat"):
					travel=smoothstep(.14,.47,t)-smoothstep(.615,.961,t)
					if move_name in ["探爪牵制","贴地绊足"]:travel=smoothstep(.08,.42,t)-smoothstep(.52,.94,t)
					if move_name=="回身扑咬":travel-=.085*sin(PI*clampf(t/.22,0.,1.))
					if f.title=="山狼":travel=smoothstep(.17,.46,t)-smoothstep(.57,.90,t)
					if not f.body.claw():travel-=.053*sin(PI*clampf((t-.50)/.146,0.,1.))
				if not f.body.has_meta("cat"):
					travel=preload("res://martial_pose.gd").advance(form,t)
					if f.body.has_meta("identity") and f.body.airborne_cut(form):
						travel=smoothstep(.135,.476,t)-smoothstep(.66,.937,t)
				f.body.set_meta("ground_travel",travel)
				f.pos+=(reach-f.home)*travel
				f.pos+=field.detour(self,f,reach,travel)
				# 前冲和回跃期间面朝对手，48% 处结算命中。
				if t<.22 or t>=.77:
					act="idle"
					u=fmod(clock/(3. if spear else 2.5),1.)
					if f.gear in [3,4] and form in ARMED:
						# Match the approach stance used to fit the arm tracks.
						var ready_w:=smoothstep(.0,.085,minf(t,1.-t))
						u=lerpf(u,.0 if t<.22 else 1.,ready_w)
				elif spear:
					act="sweep" if sweeping else "thrust"
					u=clampf((t-.22)/.55,0.,1.)
				else:
					act=Moves.POSE.get(form,"punch")
					if sword:act="thrust"
					u=clampf((t-.265)/.43,0.,1.)
			elif f==hero and player_style==9 and move_id in [2,5,9]:
				act="sweep" if move_id!=9 else "thrust"
			elif move_id == 9:
				# 远程凌虚指：原地出剑指，不靠近，不打 trail。
				act = "finger"
				u = clampf(t, 0., 1.)
			elif move_id == 13:
				act = "palm"
				u = .194*smoothstep(0.,.135,t)+.093*smoothstep(.14,.57,t)+.203*smoothstep(.57,.651,t)+.51*smoothstep(.791,.994,t)
			elif move_id == 10: act = "restore"
			elif move_id == 11: act = "guard"
			elif move_id == 12: act = "cast"
			elif move_id == 2: act = "whirl"
			elif move_id == 5: act = "tide"
			elif move_id == 7: act = "restore"
			elif move_id == 3: act = "guard"
		var aim := hero.home if f.hostile else (target.home if target else Vector2(380,442))
		if mover and mover!=f and f in victims and phase==Phase.MOVE:
			aim=mover.pos
		if f == mover and phase == Phase.MOVE and not victims.is_empty() and victims[0] != f:
			aim = victims[step_target if chain else 0].home
		if f.body:
			if f.body.has_meta("spear"):
				var guard_close:=.0
				if f!=mover and phase==Phase.MOVE and f in victims and (chain or _close_up()):
					guard_close=smoothstep(.045,.28,minf(t,1.-t))
				f.body.set_meta("guard_close",guard_close)
			f.body.set_meta("kick_time",kick_time)
			f.body.set_meta("stroke_time",t)
			f.body.set_meta("stroke",form if f==mover and phase==Phase.MOVE else "")
			var lift:=preload("res://martial_pose.gd").elevation(form,t) if f==mover and phase==Phase.MOVE and _close_up() else .0
			if f==mover and phase==Phase.MOVE and _close_up() and f.body.has_meta("identity"):
				lift=f.body.lifted(form,t)
			lift=minf(lift,maxf(0.,(f.pos.y-303.)/99.))
			var tumble=0.
			if f.body.has_meta("cat") and f==mover and phase==Phase.MOVE:
				var swipe:bool=f.body.claw()
				var jump:=.0 if swipe else (.56 if move_name=="回身扑咬" else (.38 if f.title=="猛虎" else .21))
				lift=jump*sin(PI*clampf((t-.18)/.395,0.,1.))
				if move_name=="贴地绊足":lift=.14*sin(PI*clampf((t-.2)/.25,0.,1.))
			if phase==Phase.MOVE and mover.body.has_meta("cat") and f in victims and impact and not defended:
				var push:=1. if f.home.x>mover.home.x else -1.
				var age:float=elapsed-duration*.48
				if mover.body.claw():
					var recoil=sin(PI*clampf(age/.34,0.,1.))
					f.pos.x+=push*recoil*(16. if mover.title=="猛虎" else 4.)
				else:
					f.pos.x-=push*18.*sin(PI*clampf(age/.235,0.,1.))
			if phase==Phase.MOVE and move_id==13 and f in victims:
				var flight=clampf((t-.80)/.14,0.,1.)
				var dir=hero.home.direction_to(f.home)
				var away=dir*minf(96.,maxf(0.,f.home.x-113.))
				var shift=dir*27.*sin(PI*clampf((t-.48)/.109,0.,1.))
				if f.hp<=0:f.resting_offset=away
				var recover=1. if f.hp<=0 else 1.-smoothstep(.92,1.,t)
				f.pos=f.home+jolt+shift+away*smoothstep(.80,.92,t)*recover
				lift=1.05*4.*flight*(1.-flight)
				tumble=sin(PI*flight)*.50
				if t>=.8 and t<=.94 and not f.body.has_meta("cat"):act="hit";u=.54
			f.body.rotation.x=0.
			f.body.rotation.z=0.
			stage_3d.pose(f.body,f.pos,aim,act,u,lift,(1.04 if f.chief else 1.0)*field.scale_at(f.pos.y-jolt.y), clock, f.gear)
			if tumble>0. and not f.body.has_meta("cat") and not f.body.has_meta("baked"):
				f.body.rotate_object_local(Vector3.RIGHT,-tumble)
			var samples:=(_close_up() or move_id in [2,5,9,17]) and t>.30 and t<.60
			if chain:samples=kick_time>=-.07 and kick_time<.75
			if f==mover and phase==Phase.MOVE and samples and not paused and not confirm:
				var tip: Vector2=stage_3d.striking_point(f.body,act)
				if not trail or trail.back().distance_to(tip)>1:
					trail.append(tip)
					if trail.size()>(4 if chain else 10):trail.pop_front()
				if chain and kick_mark>=0. and elapsed-kick_mark<.034:
					var victim_pos:=victims[step_target].pos
					kick_center=victim_pos+(tip-victim_pos).limit_length(170.)
	if phase==Phase.MOVE and _close_up() and not trail.is_empty() and (not impact or contact_offset==Vector2.ZERO):
		var offset:Vector2=trail.back()-victims[0].pos
		contact_offset=Vector2(clampf(offset.x,-24.,24.),clampf(offset.y,-146.,-80.))
	if mover and mover.body.has_meta("cat"):style_fx.lens.hide()
	else:style_fx.update(self,t)
	if phase == Phase.MOVE and mover == hero and move_id == 13:
		var palm_time:=t
		if t<.64:
			palm_time=t+.214*smoothstep(.33,.43,t)*(1.-smoothstep(.489,.56,t))
		dragon_pose.pose(hero.body,stage_3d.camera,palm_time)
		dragon.advance(t,dragon_pose.palms,victims[0].home-Vector2(0,112),dragon_pose.chest)
	else:
		dragon.hide()
	queue_redraw()
	hud.queue_redraw()

func _draw() -> void:
	if not hero: return
	if bg:
		var b := bg.get_size()
		b *= maxf(1280/b.x,960/b.y)
		b *= 1.035
		draw_texture_rect(bg,Rect2((size-b)*0.5+field.pan,b),false)
	else:
		draw_rect(Rect2(Vector2.ZERO,size),Color("445953"))
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.01,0.05,0.04,0.09))
	rubble.ground(self)
	for f in team:
		field.shadow(self,f)
		field.dust(self,f)
		draw_set_transform(f.pos,0,Vector2(1,0.27))
		if f.fallen > 0.25:
			for n in 5:
				draw_circle(Vector2(-20,0),88-n*8,Color(0.06,0.045,0.03,.048*f.fallen))
		if f.hp > 0 and (f == target or (f == hero and phase == Phase.CHOOSE)):
			var c := GOLD if f.hostile else JADE
			draw_arc(Vector2.ZERO,57,0,TAU,72,Color(c,0.68),3,true)
			for n in 4:
				var a := clock+n*PI/2
				draw_arc(Vector2.ZERO,61,a,a+0.86,20,c,3,true)
		draw_set_transform(Vector2.ZERO)
		if not f.body:
			draw_circle(f.pos-Vector2(0,86),42,INK)

func _text(s: String, x: float, y: float, sz := 20, c := SILK, brush := false, limit := 0.0) -> void:
	var face := font if brush else ui
	var w := face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	if limit > 0 and w > limit:
		sz = maxi(11,int(sz*limit/w))
		w = face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var p := Vector2(roundf(x-w*0.5),roundf(y+(face.get_ascent(sz)-face.get_descent(sz))*0.5))
	hud.draw_string_outline(face,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,4,Color("101513db"))
	hud.draw_string(face,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)

func _panel(r: Rect2, lit := false, wood := false) -> void:
	var c := Color("412b21") if wood else Color("102e2aee")
	if lit: c = Color("24564b")
	hud.draw_rect(r.grow(2),Color("100e0ac6"))
	hud.draw_rect(r,c)
	if wood:
		for j in 9:
			var p := r.position+Vector2(1,4+j*(r.size.y-8)/9)
			hud.draw_line(p,p+Vector2(r.size.x-2,2*sin(j*31)),Color("ce925321"),1.5,true)
	hud.draw_rect(r,GOLD if lit else Color("b88a50"),false,1.5)
	hud.draw_rect(r.grow(-4),Color(GOLD,0.3),false,1)
	for p in [r.position+Vector2(4,4),r.end-Vector2(4,4)]:
		hud.draw_circle(p,2.5,GOLD)

func _bar(r: Rect2, ratio: float, c: Color, vert := false) -> void:
	hud.draw_rect(r.grow(2),INK)
	hud.draw_rect(r.grow(1),Color("d3ac70"),false)
	hud.draw_rect(r,Color("261e1a"))
	if vert:
		r.position.y += r.size.y*(1-ratio)
		r.size.y *= ratio
	else:
		r.size.x *= ratio
	hud.draw_rect(r,c)
	if vert: r.size.x *= 0.35
	else: r.size.y *= 0.38
	hud.draw_rect(r,Color(1,1,0.9,0.26))

func _paint() -> void:
	if not hero: return
	for f in team:
		if f.hp <= 0: continue
		var p := f.pos
		if phase == Phase.MOVE and f == mover and victims and victims[0]!=f:
			p.x += (-1 if f.hostile else 1)*36*(1-smoothstep(94,158,f.pos.distance_to(victims[0].home)))
		var selected := f == target
		if not field.crossing(self,f):
			_bar(Rect2(p.x-61,p.y+18,122,7),float(f.hp)/f.cap,Color("cb4436"))
			_text(f.title+"  "+str(f.hp),p.x,p.y+42,18,GOLD if selected else SILK,false,206)
		if f.guard:
			hud.draw_arc(f.pos-Vector2(0,86),101,1.94,4.34,44,Color(GOLD,0.8),4,true)
		var st := _status_chip(f)
		if st != "":
			_text(st,p.x,p.y+63,15,GOLD if f.hostile else JADE,true,230)
		var in_swing:=phase==Phase.MOVE and f==mover and form in ARMED
		if (selected or hover == 30+team.find(f)) and not in_swing:
			var q := p-Vector2(0,(224 if f.chief else 203)*field.scale_at(f.pos.y)+sin(clock*5)*5)
			hud.draw_colored_polygon([q+Vector2(-14,-12),q,q+Vector2(14,-12),q+Vector2(0,10)],GOLD)
			if f.chief and f.turns%3 == 2: _text("蓄势 · 下招群攻",q.x,q.y-31,19,RED)
	_draw_fx()
	draw_timeline()
	_panel(Rect2(921,20,333,104))
	draw_portrait(player_face,Rect2(935,29,76,76))
	_text(hero.title,1118,45,25,GOLD,true,196)
	for i in 2:
		var y := 76+25*i
		var v := hero.hp if i == 0 else mp
		var cap := hero.cap if i == 0 else mp_cap
		_bar(Rect2(1027,y-8,209,9),float(v)/maxi(1,cap),Color("c44334") if i == 0 else Color("368acf"))
		_text("%d / %d"%[v,cap],1128,y,15)
	if phase == Phase.MOVE and mover:
		_text(move_name,310 if form in ["smash","chop"] else 640,162,34,RED if mover.hostile else GOLD,true)
	_draw_commands()
	if confirm or paused or (phase == Phase.END and result_age >= .65):
		hud.draw_rect(Rect2(0,0,1280,960),Color("061816a8"))
		_panel(Rect2(379,358,522,223))
		var title := "暂歇片刻" if paused else ("此战告捷" if won else "此战落败")
		_text("确定认输？" if confirm else title,640,425,49,GOLD,true)
		if confirm:
			for i in 2:
				_panel(Rect2(448+i*210,497,174,52),hover == 19+i,true)
				_text("返回  Esc" if i == 0 else "认输  回车",535+210*i,523,21)
		else:
			_text("点击或按空格继续" if paused else "点击或按回车继续",640,519,22)


func draw_portrait(index: int, rect: Rect2) -> void:
	hud.draw_rect(rect.grow(2),Color("b98f51"))
	if index==player_face and player_style==9:
		hud.draw_texture_rect(preload("res://art/chijin_face.png"),rect,false)
		return
	if index==10:
		hud.draw_texture_rect(preload("res://art/guard_face.png"),rect,false)
		return
	# 2026-12-18：恢复原 faces.png 九宫格头像（不再用 portraits.png 的 3D 头模图）。
	if faces:
		var tile := faces.get_size()/3.0
		var origin := Vector2(index%3,floori(index/3.0))*tile
		hud.draw_texture_rect_region(faces,rect,Rect2(origin,tile))

func draw_timeline() -> void:
	# Keep the overhead arc clear of the previous hit entry until impact.
	var airborne:=phase==Phase.MOVE and form in ["smash","chop"] and not impact
	var box := Rect2(25,23,868,74 if airborne else 106)
	_panel(box)
	_text("行 动",78,49,23,GOLD,true)
	_text(str(serial)+" 招",78,78,15,JADE)
	var lane := Rect2(142,43,719,17)
	_bar(lane,1.0,Color("28463d"))
	for i in range(1,8):
		var x := lane.position.x+i*lane.size.x/8
		hud.draw_line(Vector2(x,42),Vector2(x,62),Color("cfac74a0"),1,true)
	for i in team.size():
		var f := team[i]
		if f.hp <= 0: continue
		var x := lane.position.x+22+f.gauge*(lane.size.x-42)
		var lane_y := 32.0+28.0*(i%2)
		var r := Rect2(x-13,lane_y,26,26)
		if f.body.has_meta("cat"):
			_panel(r)
			_text("虎" if f.title=="猛虎" else "狼",r.get_center().x,r.get_center().y,20,GOLD,true)
		elif f.body.has_meta("identity"):
			_panel(r)
			f.body.badge(hud,r)
		else:draw_portrait(player_face if f==hero else ((10 if f.body.get_meta("style")==9 else (7 if f.body.get_meta("style")==3 else opponent_face)) if f.hostile else 2),r)
		hud.draw_rect(r.grow(2),RED if f.hostile else JADE,false,1.5)
	if not airborne and not records.is_empty():
		_text(records[0],494,108,20,GOLD,true,650)

func _draw_commands() -> void:
	var ready_now := hero.hp>0 and mover!=hero and hero.gauge>=1. and phase!=Phase.END
	_panel(Rect2(24,719,817,49),ready_now)
	var line := "点击敌人或按 Tab 切换目标　·　按数字键施展武学"
	if target:
		line = "锁定 "+target.title+"  "+str(target.hp)+"/"+str(target.cap)+"　·　"+_intent_short(target)+"　Tab 换目标　K 配招　I 属性"
	if hover >= 0 and hover < 8:
		var id: int = slots[hover]
		if id >= 0 and id < skills.size():
			line = _name_of(id)+"　"+str(_skill(id).get("desc","消耗内力 "+str(_cost(id))))
	elif hover >= 8 and hover <= 11:
		line = MED[med_order[hover-8]]+"　"+HELP[med_order[hover-8]]
	if ready_now and hover<0 and target:
		line="锁定 "+target.title+"　·　"+_intent_short(target)+"　·　敌人仍在行气，空格暂停"
	if pending!=-99:
		var order_name=MED[pending-20] if pending>=20 else ("普攻" if pending==-1 else _name_of(pending))
		line="已选 "+order_name+"　·　"+("待行动条恢复" if hero.gauge<1. else "待当前招式结束")+"　·　可重新选择"
	if ttl > 0: line = message
	_text("已备招" if pending!=-99 else "可出招" if ready_now else ("自动中" if auto_play else "行气中"),103,744,24,JADE if ready_now else GOLD,true)
	hud.draw_line(Vector2(181,728),Vector2(181,758),GOLD)
	_text(line,506,743,19,RED if ttl > 0 else SILK,false,623)
	for i in 4:
		var r := _med(i)
		_panel(r,hover == i+8,true)
		var p := r.position
		var tint: Color = [RED,Color("87cdff"),GOLD,JADE][i]
		hud.draw_circle(p+Vector2(24,28),15,INK)
		hud.draw_arc(p+Vector2(24,28),15,0,TAU,28,tint,1.5,true)
		_text("QWER"[i],p.x+24,p.y+28,17,tint)
		_text(MED[med_order[i]],p.x+72,p.y+28,19,SILK,true)
		_text("×"+str(stock[med_order[i]]),p.x+116,p.y+28,16,GOLD)
		if stock[med_order[i]] <= 0: hud.draw_rect(r,Color("070e0d80"))
	_panel(Rect2(612,777,229,57),haste)
	_text("疾风 · 下一招留势" if haste else "行动  "+str(int(hero.gauge*100))+"%",726,797,17,JADE)
	_bar(Rect2(628,814,196,7),hero.gauge,Color("2f9cd1"))
	for i in 8:
		var r := _slot(i)
		var p := r.position
		var id: int = slots[i]
		_panel(r,hover == i)
		_text(str(i+1),p.x+15,p.y+17,17,GOLD)
		if id < 0 or id >= skills.size():
			_text("空",p.x+49,p.y+51,25,Color("937e5c"),true)
			continue
		var tint: Color = COLORS[id]
		var c := p+Vector2(49,39)
		hud.draw_circle(c,25,Color("0a1e20"))
		hud.draw_arc(c,24,id*0.7,id*0.7+5.8,36,Color(tint,0.7),2,true)
		hud.draw_arc(c,21,2,5,28,Color(tint,0.45),1,true)
		if id!=8 or blade in [1,2]:_text(_skill(id).get("short",NAMES[id].right(1)),c.x,c.y,31,tint,true)
		_text(str(_cost(id)),p.x+80,p.y+16,15,JADE if mp >= _cost(id) else RED)
		_text(_name_of(id),p.x+48,p.y+80,19,SILK,true,86)
		if mp < _cost(id) or (id==8 and blade not in [1,2]): hud.draw_rect(r,Color("07151188"))
		if id==8 and blade not in [1,2]:_text("缺剑",c.x,c.y,21,RED,true)
	_panel(Rect2(871,817,392,118))
	_text("交手指令",1067,836,20,GOLD,true)
	for i in 5:
		var c: Vector2 = RINGS[i]
		var r := 34
		var lit := hover == 12+i or (i == 1 and auto_play) or (i == 0 and ready_now)
		hud.draw_circle(c+Vector2(1,4),r+3,Color("0c110ed6"))
		hud.draw_circle(c,r,Color("845437"))
		hud.draw_circle(c,r-5,Color("237065") if lit else Color("102e2c"))
		for rr in [r,r-6,r-9]:
			hud.draw_arc(c,rr,0,TAU,68,GOLD if lit else Color("cea364"),1.3,true)
		var label: String = BUTTON[i]
		if i == 2: label = str(RATE[rate])+" 倍"
		if i == 1 and auto_play: label = "手动"
		_text(label,c.x,c.y-9,21,SILK,true)
		_text(KEYTIP[i],c.x,c.y+13,14,GOLD)

func wild_sound(hit:bool)->String:
	var pair:Array={
		"伏地扑击":["tiger_leap","tiger_crush"],
		"回身扑咬":["tiger_rend","tiger_crush"],
		"探爪牵制":["tiger_swipe","tiger_hit"],
		"掠身扑咬":["wolf_lunge","wolf_snap"],
		"贴地绊足":["wolf_claw","wolf_rake"]
	}[move_name]
	return "wild/"+pair[1 if hit else 0]

func beast_move(f: Fighter) -> String:
	return ["伏地扑击","探爪牵制","回身扑咬"][f.turns%3] if f.title=="猛虎" else ["掠身扑咬","贴地绊足"][f.turns%2]

func _intent_short(f: Fighter) -> String:
	if f.body.has_meta("cat"):return "意图：下招"+beast_move(f)
	if f.hostile:
		if f.chief:
			return "意图：下招群攻" if f.turns%3 == 2 else "意图：下招重击"
		return "意图：下招"+str(Moves.TITLES[Moves.plan(f)])
	if f != hero:
		return "意图：下招碎浪掌" if f.turns%3 == 2 else "意图：下招"+str(Moves.TITLES[Moves.plan(f)])
	return ""

func _status_chip(f: Fighter) -> String:
	var out: Array = []
	var penalty:=roundi(20.*(1.-smoothstep(0.,.5,float(f.hp)/maxi(1,f.cap))))
	if penalty>0 and f.hp>0:out.append("伤重 · 行气慢"+str(penalty)+"%")
	if f.guard: out.append("护体")
	if f.counter > 0: out.append("回雁·减半一次")
	if f.expose > 0: out.append("破绽")
	if f.empower > 0: out.append("蓄势 +"+str(f.empower)+"%")
	if f == hero and haste: out.append("疾风")
	return " · ".join(out)

func _draw_fx() -> void:
	if mover and phase == Phase.MOVE:
		var t := elapsed/duration
		if mover.body.has_meta("cat"):style_fx.paint_wild(self,t)
		elif move_id!=13:style_fx.paint(self,t)
	for fx in effects:
		var t: float = fx.age/1.1
		var p: Vector2 = fx.p
		var tint: Color = fx.tint
		var fade := 1.0-smoothstep(0.53,1,t)
		if fade > 0:
			var at := p-Vector2(0,89+66*(1-pow(1-t,3)))
			_text(fx.label,at.x,at.y,int(30+13*exp(-12*t)),Color(tint,fade),true)
