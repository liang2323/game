extends Node2D
## 蓝星群侠录 · 人物。局部原点在两脚之间，+X 朝前。外部控制时间和镜像。
var style_id: int = 0:
	set(value):
		style_id = clampi(value, 0, 5)
		queue_redraw()

var _act := "idle"
var _t := 0.0
var _time := 0.0

func pose(action: String, t: float, clock: float) -> void:
	_act = action
	_t = clampf(t, 0.0, 1.0)
	_time = clock
	queue_redraw()

# 面料、暗面、受光、镶边、系带、绣线、裤、发色、发光、肤色
const DYES = [
	[0xece1ce,0xa39994,0xfff8e6,0x263751,0xbc3530,0xe1b878,0x4b5870,0x201e29,0x575264,0xf6c398],
	[0x409886,0x235458,0x8ac7a5,0xf7e9c2,0x176055,0xffdc86,0xe2dcc3,0x24202c,0x594855,0xffceb0],
	[0x496ba2,0x27365d,0x86a3ce,0xd8d1ba,0x2e5085,0xe7b369,0x827873,0x201e25,0x504a4c,0xe9ae82],
	[0x9d5037,0x572c2a,0xce8056,0x35282a,0x583933,0xc29262,0x665254,0x231c20,0x514044,0xce8f67],
	[0x302738,0x17141e,0x55465b,0x992632,0xc43831,0xf3bd63,0x5d2031,0x191622,0x504052,0xe4a47a],
	[0x445956,0x233438,0x849181,0xeee1c1,0x263539,0xdfbf80,0x908d7a,0xc6c4b9,0xfff9ea,0xe7b789],
]
const INK := Color("1d1923")
const BOOT := Color("272535")
const SOLE := Color("c5af90")
var cloth: Color
var shade: Color
var light: Color
var trim: Color
var tie: Color
var gold: Color
var pants: Color
var hair: Color
var sheen: Color
var skin: Color
var wind: float
var ripple: float
var broad: float
var hem: float

func _at(o: Vector2, a := 0.0, x := 1.0, y := 1.0) -> void:
	draw_set_transform(o, a, Vector2(x,y))

func _pts(data: Array) -> PackedVector2Array:
	var v := PackedVector2Array()
	v.resize(data.size() >> 1)
	for i in v.size():
		v[i] = Vector2(data[i*2],data[i*2+1])
	return v

func _p(c: Color, data: Array, edge := 0.0) -> void:
	var v := _pts(data)
	draw_colored_polygon(v,c)
	if edge > 0.0:
		v.append(v[0])
		draw_polyline(v,INK,edge,true)

func _l(c: Color, data: Array, width := 1.0) -> void:
	draw_polyline(_pts(data),c,width,true)

func _dot(x: float, y: float, r: float, c: Color) -> void:
	draw_circle(Vector2(x,y),r,c,true,-1.0,true)

func _beat(start: float, peak: float, release: float, finish: float) -> float:
	return smoothstep(start,peak,_t) * (1.0-smoothstep(release,finish,_t))

# 两段骨链，末端锁定。伸直时保留少量弯曲，避免关节跳向另一侧。
func _joint(a: Vector2, b: Vector2, length: float, side: float) -> Vector2:
	var d := b-a
	return a.lerp(b,0.5) + d.normalized().orthogonal() * (-side * sqrt(maxf(1.0,length*length-d.length_squared()*0.25)))

func _stride(f: float) -> Vector2:
	var u := fposmod(f,1.0)
	if u < 0.5:
		return Vector2(45.0-180.0*u,-8)
	var v := (u-0.5)*2.0
	return Vector2(45.0-90.0*cos(v*PI)-21.0*sin(v*PI),-8.0-34.0*sin(v*PI))

func _draw() -> void:
	var s := style_id
	var dye: Array = DYES[s]
	cloth = Color.hex(dye[0]*256+255)
	shade = Color.hex(dye[1]*256+255)
	light = Color.hex(dye[2]*256+255)
	trim = Color.hex(dye[3]*256+255)
	tie = Color.hex(dye[4]*256+255)
	gold = Color.hex(dye[5]*256+255)
	pants = Color.hex(dye[6]*256+255)
	hair = Color.hex(dye[7]*256+255)
	sheen = Color.hex(dye[8]*256+255)
	skin = Color.hex(dye[9]*256+255)
	broad = [1.0,0.86,1.06,0.96,1.19,1.0][s]
	hem = [1.0,1.17,0.72,0.78,1.19,1.08][s]
	var breath := sin(_time*3.2+s*0.8)
	ripple = sin(_time*4.8+s)
	var hip := Vector2(0,-80+breath*1.6)
	var back := Vector2(-44,-8)
	var front := Vector2(43,-8)
	var lean := 0.10+breath*0.018
	var tilt := 0.04
	var far_arm := Vector2(54,-6+breath*2)
	var arm := Vector2(20,18+breath)
	# 各门派的起手式
	match s:
		1:
			far_arm += Vector2(1,-7)
			arm += Vector2(10,7)
		2:
			far_arm += Vector2(-5,3)
		3:
			lean += 0.12
			hip.y += 4
			far_arm += Vector2(4,4)
		4:
			lean -= 0.10
			arm += Vector2(5,14)
			far_arm += Vector2(5,1)
		5:
			arm += Vector2(9,11)
	var far_angle := -1.32
	var angle := -0.34 if s in [1,4,5] else -1.07
	var far_open := s != 2 and s != 3
	var opened := far_open
	var foot_rot := 0.0
	var fall := 0.0
	var rear_bend := -0.67
	var coil := _beat(0.0,0.19,0.23,0.44)
	var force := _beat(0.22,0.46,0.57,1.0)
	wind = 0.0
	match _act:
		"run":
			var phase := _time*1.82
			var swing := cos(phase*TAU)
			back = _stride(phase+0.5)
			front = _stride(phase)
			rear_bend = 1.0
			hip = Vector2(0,-74-6*cos(phase*TAU*2))
			lean = 0.40
			tilt = 0.16
			arm = Vector2(8+swing*40,22-22*swing)
			far_arm = Vector2(8-swing*40,22+22*swing)
			opened = false
			far_open = false
			angle = -0.5-swing*0.6
			far_angle = -0.5+swing*0.6
			wind = 1.0
		"punch","palm":
			var palm := _act == "palm"
			hip += Vector2(-13,9)*coil + Vector2(19,7)*force
			lean += -0.24*coil + 0.33*force
			tilt += 0.10*force
			arm = arm.lerp(Vector2(9,33),coil).lerp(Vector2(65,1 if palm else -3),force)
			far_arm = far_arm.lerp(Vector2(56,4),coil).lerp(Vector2(2,39) if not palm else Vector2(45,19),force)
			angle = lerpf(-0.65,-1.32 if palm else -0.14,force)
			opened = palm
			wind = force
		"kick":
			var lift := _beat(0.06,0.28,0.68,1.0)
			force = _beat(0.28,0.48,0.57,0.80)
			hip += Vector2(-22,-5)*lift + Vector2(0,10)*coil
			front = front.lerp(hip+Vector2(35,19),lift).lerp(hip+Vector2(86,-30),force)
			foot_rot = -0.96*force
			lean -= 0.52*lift
			tilt -= 0.18*force
			arm = arm.lerp(Vector2(-43,33),lift)
			far_arm = far_arm.lerp(Vector2(44,-14),lift)
			angle = 2.75
			wind = lift
		"cast":
			coil = _beat(0,0.29,0.42,0.62)
			force = _beat(0.42,0.62,0.74,1)
			hip += Vector2(-9,11)*coil+Vector2(13,4)*force
			lean += -0.25*coil+0.20*force
			arm = arm.lerp(Vector2(32,31),coil).lerp(Vector2(61,6),force)
			far_arm = far_arm.lerp(Vector2(26,-38),coil).lerp(Vector2(56,-30),force)
			angle = -0.25-force
			far_angle = -0.85-1.1*coil
			opened = true
			far_open = true
			wind = coil*0.5+force
		"guard":
			hip += Vector2(-8,11)
			lean = 0.22
			arm = Vector2(40,-10+breath)
			far_arm = Vector2(33,10+breath)
			angle = -1.5
			tilt = 0.22
		"hit":
			var recoil := _beat(0,0.14,0.22,1)
			hip += Vector2(-16,9)*recoil
			lean -= 0.56*recoil
			tilt -= 0.49*recoil
			arm = arm.lerp(Vector2(-37,38),recoil)
			far_arm = far_arm.lerp(Vector2(44,34),recoil)
			angle += 3.3*recoil
			far_angle += 1.8*recoil
			wind = -0.38*recoil
		"down":
			fall = smoothstep(0,0.83,_t)
			hip = hip.lerp(Vector2(-7,-20),fall)
			back = back.lerp(Vector2(57,-8),fall)
			front = front.lerp(Vector2(80,-8),fall)
			lean = lerpf(lean,-1.60,fall)
			tilt = -1.49*fall
			arm = arm.lerp(Vector2(-15,-4),fall)
			far_arm = far_arm.lerp(Vector2(55,-6),fall)
			angle = lerpf(angle,-3.1,fall)
			rear_bend = lerpf(rear_bend,-0.48,fall)
	var shoulder := hip+Vector2(0,-48).rotated(lean)
	var head := hip+Vector2(2,-69).rotated(lean) - Vector2(0,4*maxf(0.0,lean-0.1)/0.4)
	var near := shoulder+Vector2(0,6*maxf(0.0,lean-0.1)/0.4)+Vector2(-12*broad,2).rotated(lean)
	var far := shoulder+Vector2(11*broad,0).rotated(lean)
	var a := hip+Vector2(-8,0).rotated(lean)
	var b := hip+Vector2(8,0).rotated(lean)
	var k1 := _joint(a,back,44,rear_bend)
	var k2 := _joint(b,front,44,1.0-1.65*fall)
	k1.y = minf(k1.y,-14.0)
	k2.y = minf(k2.y,-14.0)
	if _act == "kick":
		k2 = _joint(b,front,44,1.0-2.0*_beat(0.06,0.25,0.74,1.0))
	_tails(head,tilt,fall)
	_sleeve(far,far_arm,far_angle,far_open,true,fall)
	_leg(a,k1,back,0,true)
	_panel(hip,0.88+0.32*wind-2.75*fall,77*hem*(1.0-0.2*fall),0)
	_leg(b,k2,front,foot_rot,false)
	_panel(hip,(k2-b).angle()-PI*0.5-0.09*fall,61*hem*(1.0-0.18*fall),1)
	_panel(hip,0.27+wind*0.38+0.045*ripple-2.16*fall,68*hem*(1.0-0.21*fall),2)
	_coat(hip,lean)
	_face(head,tilt)
	_sleeve(near,arm,angle,opened,false,fall)
	_at(Vector2.ZERO)


func _leg(a: Vector2, k: Vector2, f: Vector2, rot: float, rear: bool) -> void:
	var col := pants.darkened(0.25 if rear else 0.0)
	var dark := col.darkened(0.43)
	_at(a,(k-a).angle(),a.distance_to(k)/44,1)
	_p(col,[-5,-9,12,-14,32,-13,47,-10,53,-3,50,9,39,13,16,15,-5,10],1.5)
	_p(dark,[0,2,29,8,44,3,35,11,14,14,1,10])
	_p(col.lightened(0.21),[16,-10,39,-10,47,-6,34,-6,39,-4])
	_at(k,(f-k).angle(),k.distance_to(f)/44,1)
	_p(col,[-4,-9,11,-11,18,-8,22,-9,27,-5,27,6,18,11,9,9,6,11,-5,8],1.35)
	_p(dark,[0,6,13,1,8,6,23,3,18,9,9,8])
	_p(BOOT,[18,-9,39,-6,46,-7,48,6,29,7,19,9],1.4)
	for i in 4:
		var x := 20+i*5
		_l(col.lightened(0.09),[x,-6,x+4,6],1.55)
	_l(dark,[21,7,30,-6,35,4],1.5)
	_at(f,rot)
	_p(BOOT,[-7,-6,5,-7,10,-3,19,0,21,4,18,7,-6,7,-8,4],1.6)
	_p(Color("504859"),[1,-4,10,-2,17,1,9,2,-1,0])
	_l(SOLE,[-7,5,9,6,19,5,20,3],1.8)
	_l(shade,[-5,-4,3,-2,6,1],1.4)

# 开衩处单片独立转动，收腰、下摆放量。
func _panel(o: Vector2, rot: float, length: float, part: int) -> void:
	var col := cloth if part != 0 else shade
	var border := trim if part != 0 else shade.darkened(0.34)
	# 倒地和低身时收拢衣摆，宽度也参与计算，防止衣角穿地。
	var scale_y := length/70.0
	var extent := absf(sin(rot))*29.0*broad + maxf(0.0,cos(rot))*length
	var fold := minf(1.0,(-o.y-1.0)/maxf(1.0,extent))
	_at(o,rot,broad*fold,scale_y*fold)
	_p(col,[-12,-9,12,-8,17,12,19,33,26,56,20,62,12,62,5,69,-4,66,-14,70,-19,64,-29,63,-23,48,-19,22],1.5)
	_p(shade.darkened(0.12),[-10,-3,-4,5,-15,47,-23,58,-14,57,-5,28,-14,68,-18,62,-28,62,-22,46])
	_p(shade,[1,3,13,22,18,49,23,55,12,60,7,53,12,54])
	_p(light.lerp(col,0.37),[0,7,7,29,8,47,3,61,-5,59,-2,46,-8,54])
	_l(border,[-26,60,-17,60,-13,66,-3,62,4,65,11,59,19,59,24,55],3)
	if part == 2:
		_p(border,[5,-4,12,-4,10,24,7,44,1,70,-6,68,2,39,6,20])
		_l(gold,[7,0,6,27,-1,66],1)
		_l(shade,[-13,42,-10,49,-8,33])
	if part != 0:
		_l(gold if style_id == 4 else light,[10,53,14,49,13,45,16,47,17,52,20,53],1.15)
		_dot(13,53,1.45,gold)
		if style_id == 1 or style_id == 5:
			for i in 5:
				_dot(12+cos(i*1.257)*3,47+sin(i*1.257)*3,1.9,trim)
			_dot(12,47,1.5,gold)

func _coat(o: Vector2, rot: float) -> void:
	_at(o,rot,broad,1)
	_p(cloth,[-15,1,-13,-15,-23,-39,-21,-47,-12,-53,5,-57,18,-51,24,-36,18,-12,18,0],1.6)
	_p(shade,[-14,-49,-6,-31,-8,-24,12,-31,-9,-18,14,-22,0,-11,-13,-10,-21,-38])
	_p(light,[15,-46,21,-39,20,-32,7,-23,16,-33])
	_p(skin.darkened(0.13),[-6,-66,9,-64,11,-48,6,-38,-5,-50],1.2)
	_p(trim,[-11,-55,-6,-59,8,-40,16,-52,20,-47,8,-27,-7,-10,-13,-12,3,-35],1.25)
	_l(light,[-6,-56,7,-38,15,-49],1.9)
	_l(gold,[-10,-11,6,-34,18,-48],1.3)
	_p(trim.darkened(0.32),[-16,-15,2,-12,18,-16,19,-3,6,1,-17,-3],1.6)
	_l(tie,[-16,-8,0,-7,18,-12],3.5)
	_l(gold,[-16,-4,4,-1,18,-5],1.0)
	var dx := -10.0-20*wind+3*ripple
	_p(tie,[5,-6,10,-4,5,14,dx+5,37,dx-4,42,dx-1,34,1,13],1.2)
	_l(gold,[6,1,3,15,dx+2,35],0.9)
	_l(tie.darkened(0.2),[7,-5,11,12,8,24,dx*0.2+6,32],3.0)
	_dot(7,-6,5,INK)
	_dot(7,-6,4,gold)
	_dot(7,-6,2.6,tie)
	_dot(6,-7,1.1,light)
	if style_id == 4:
		_p(INK,[-24,-46,-28,-58,-13,-55,-5,-45,1,-26,-10,-39],1)
		_l(gold,[-23,-47,-27,-57,-13,-54,-6,-45,-1,-31,-16,-48,-14,-51,-10,-49],1.3)

func _sleeve(o: Vector2, reach: Vector2, rot: float, palm: bool, far: bool, fall: float) -> void:
	var w := o+reach
	var elbow := _joint(o,w,33,1)
	if reach.x < 5.0:
		elbow = elbow.lerp(o+Vector2(-29,17),smoothstep(0,30,5-reach.x))
	elbow = elbow.lerp((o+w)*0.5+Vector2(0,-7),fall)
	var col := cloth.darkened(0.20 if far else 0.0)
	var hi := light.darkened(0.2 if far else 0.0)
	var low := shade.darkened(0.16 if far else 0.0)
	var width := broad*(1.0-0.38*fall)
	_at(o,(elbow-o).angle(),elbow.distance_to(o)/33,width)
	_p(col,[-10,-5,-4,-11,9,-12,19,-10,30,-11,39,-6,42,9,35,16,22,14,8,11,-5,9,-10,4],1.45)
	_p(low,[-5,7,9,4,4,0,19,5,16,0,35,8,33,14,11,10])
	_p(hi,[-8,-5,-1,-10,7,-11,20,-7,5,-7,10,-3,0,-6])
	_l(trim,[8,-11,14,-1,10,10],2.6)
	_l(gold,[5,-10,11,0,7,10],1.0)
	_at(elbow,(w-elbow).angle(),elbow.distance_to(w)/33,width)
	if style_id in [2,3]:
		_p(col,[-6,-10,5,-13,13,-10,19,-12,19,11,6,14,-6,11,-9,4],1.4)
		_p(low,[-6,9,5,2,2,7,15,1,14,9,4,12])
		_p(trim,[10,-12,17,-11,21,-6,20,9,11,12,13,2],1.2)
		_p(BOOT,[16,-7,34,-5,34,5,17,8],1.2)
		for i in 3:
			_l(shade.lightened(0.32),[17+i*5,-6,20+i*5,5],1.45)
	else:
		var d := (27.0+5*ripple+wind*6)*(1.27 if style_id in [1,4,5] else 1.0)
		_p(col,[-8,-6,-1,-11,15,-8,27,-10,30,5,24,14,12,d-1,-2,d+6,-10,d+4,-7,d-5,-11,9],1.4)
		_p(low,[-7,1,10,4,1,7,20,4,5,14,-6,d+1,-5,d-7,-10,9])
		_p(hi,[-5,-7,2,-10,22,-6,12,-3,17,-1,4,-3])
		_p(trim,[21,-9,28,-10,30,5,21,18,11,d,-3,d+6,-10,d+4,4,d-3,17,14,23,4],1.0)
		_l(gold,[23,-8,25,4,19,15,6,d-2,-5,d+4],1.1)
		_p(shade.darkened(0.4),[29,-8,33,-5,30,6,22,16,11,d,24,5],1)
		_p(skin,[26,-5,34,-4,34,4,25,5],1)
	_at(w,rot)
	var flesh := skin.darkened(0.10 if far else 0.0)
	if palm:
		_p(flesh,[-1,-4,6,-5,13,-5,19,-4,19,-2,21,-1,20,1,17,2,15,4,9,5,13,8,12,10,5,7,0,4],1.25)
		_l(flesh.darkened(0.45),[19,-2,11,-2,8,-1],0.85)
		_l(flesh.darkened(0.39),[17,1,11,1,7,4],0.9)
		_l(flesh.lightened(0.42),[3,-3,15,-4],1)
	else:
		_p(flesh,[-2,-4,4,-7,11,-7,15,-4,14,4,10,7,2,6,-2,4],1.3)
		_l(flesh.darkened(0.45),[3,3,7,0,12,2,14,0],1.1)
		_l(flesh.lightened(0.48),[2,-4,9,-6,13,-4],1.4)


func _tails(o: Vector2, rot: float, fall: float) -> void:
	_at(o,rot*0.35+fall*0.66)
	if style_id not in [2,3]:
		# 倒地时仍需保留发束厚度。h 趋近零会使内侧发尖穿过外轮廓，无法三角剖分。
		var h := maxf(16.0, (54.0 + 9.0 * ripple - 35.0 * wind) * (1.0 - fall))
		_p(hair,[-4,-14,-15,-12,-23,1,-37,h*0.36,-59,h*0.69,-67,h,-54,h*0.8,-62,h+3,-40,h*0.8,-46,h+2,-20,h*0.63,-7,19,0,3],1.4)
		_l(sheen,[-9,-9,-23,8,-45,h*0.65,-53,h*0.72],1.3)
		_l(hair,[-18,2,-33,h*0.35,-58,h*0.55,-73,h*0.97],1.45)
	for i in 2:
		var y := -5+11*i+5*sin(_time*5+i)-13*wind
		var z := y+6*sin(_time*5+i-2)
		var c := tie if i == 0 else tie.darkened(0.27)
		_p(c,[-7,-18,-25,-13,-39,y-5,-55,z-3,-69,z+6,-59,z+4,-63,z+8,-53,z+2,-38,y,-24,-9,-9,-14],1)
		_l(c.lightened(0.32),[-16,-14,-27,-11,-39,y-4,-54,z-2,-63,z+2],0.9)

func _face(o: Vector2, rot: float) -> void:
	_at(o,rot)
	var s := style_id
	var low := skin.darkened(0.29)
	_p(skin,[-11,-6,-3,-14,9,-13,13,-8,13,-1,16,4,13,5,12,11,10,15,6,15,-3,10,-10,3],1.45)
	_p(low,[-8,-5,3,-11,11,-10,5,-8,-1,3,4,11,9,14,5,14,-7,7])
	_p(skin.lightened(0.3),[4,-6,10,-8,12,-4,9,-4,5,-2])
	_p(hair,[-11,9,-16,3,-17,-6,-14,-13,-7,-17,3,-18,11,-15,16,-10,16,-5,12,-10,6,-11,2,-5,-4,0,-6,7,-7,3],1.4)
	_p(sheen,[-15,-7,-11,-13,-5,-15,1,-15,-8,-11,-5,-12,-13,-6])
	_l(sheen,[-11,-3,-4,-6,3,-14,8,-14],1.1)
	_l(hair,[6,-12,3,-6,0,-1,-1,6],1.5)
	_dot(-7,1,3.7,INK)
	_dot(-7,1,3,skin)
	_l(low,[-8,1,-7,0,-6,2],1.2)
	_l(hair if s == 5 else INK,[3,-3,6,-3,11,-1],1.75)
	if _act == "hit" and _t < 0.4 or fmod(_time+s+0.23,4.2)<0.10:
		_l(INK,[5,2,10,1],1.25)
	else:
		_p(Color.WHITE,[4,0,11,1,9,3,6,2])
		_dot(9,1.6,1.45,INK)
		_l(INK,[4,0,10,0.8],1.25)
		_dot(9.5,1,0.42,Color.WHITE)
	_l(low,[12,2,14,4,12,4],0.9)
	_l(Color("913c39"),[7,8,11.8,8.4],1.1)
	_dot(-9,-18,8.4,INK)
	_dot(-9,-18,7.3,hair)
	_l(sheen,[-15,-17,-12,-22,-9,-23,-6,-22],1.4)
	_l(tie,[-16,-13,-11,-16,-4,-18],3.3)
	_l(gold,[-13,-13,-6,-16],1)
	if s in [2,3]:
		_p(tie,[-16,-8,0,-10,13,-9,14,-4,2,-5,-14,-1],1)
		_l(tie.lightened(0.36),[-14,-6,2,-9,13,-8],1.1)
	if s == 3:
		_p(BOOT,[-8,2,2,5,13,3,15,5,11,16,6,19,-7,12],1.35)
		_l(shade.lightened(0.26),[-4,5,4,8,12,7],1.2)
	if s == 1:
		for i in 6:
			_dot(-13+cos(i*1.047)*3,-13+sin(i*1.047)*3,2.2,light)
		_dot(-13,-13,2,gold)
		_l(gold,[-7,4,-7,11],1)
		_dot(-7,11,1.8,cloth)
	if s == 4:
		_p(trim,[-15,-16,-17,-26,-11,-22,-7,-30,-3,-23,1,-25,-3,-17],1.35)
		_l(gold,[-14,-18,-8,-26,-5,-19,-14,-17],1.6)
	if s in [4,5]:
		var beard := 39 if s == 5 else 24
		_p(hair,[-4,6,5,10,12,10,13,16,10,beard,6,beard-7,4,beard+2,-1,17],1)
		_l(sheen,[1,12,5,19,5,beard-3],1.2)
		_l(hair,[1,12,8,7,13,8],2.3)

