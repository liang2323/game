extends Node3D
const TIGER=preload("res://art/tiger.png")
const WOLF=preload("res://art/wolf.png")
const STRIKES=preload("res://art/duel5.png")
const DIMS=preload("res://duel_cells.gd").DIMS[5]
const UNIT=7.96/960.
var cat:bool
var sprite=Sprite3D.new()
var tip=Vector2.ZERO
var alternate=false
var px:float

func build(is_tiger:bool):
	cat=is_tiger
	sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sprite.shaded=false
	sprite.region_enabled=true
	sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
	add_child(sprite)
	move_beast("idle",0.,0.)

func claw()->bool:
	return get_meta("beast_move","") in ["探爪牵制","贴地绊足"]

func reach()->float:
	if cat:return 141. if claw() else 136.
	return (101. if claw() else 109.)*(.93 if alternate else 1.)

func move_beast(act:String,u:float,clock:float):
	var t:float=get_meta("stroke_time",0.)
	var attacking=not str(get_meta("stroke","")).is_empty()
	var side=1. if global_basis.z.x>=0. else -1.
	var swipe=claw()
	var breath=sin(clock*(2.3 if cat else 3.7)+(1.8 if alternate else .0))
	var small=.93 if alternate else 1.
	sprite.flip_h=side<0.
	sprite.modulate=Color("b6ad9b") if alternate else Color.WHITE
	sprite.scale.y=1.+(.008 if attacking else .019)*breath
	if attacking and t>.075 and t<.82:
		var row=(0 if cat else 2)+(1 if swipe else 0)
		var mark=.54 if swipe and cat else (.448 if swipe else .555)
		var index=0 if t<(.356 if cat else .31) else (1 if t<mark else 2)
		if t>.692:index=0 if not swipe else 2
		var size=DIMS[3*row+index]
		sprite.texture=STRIKES
		sprite.region_rect=Rect2(index*448+2,row*336+2,size[0],size[1])
		px=(.822 if cat else .535)*small
		var shift=0.
		if index==1:shift=-16. if cat else -5.
		if index==2:shift=(-12. if cat else -5.) if not swipe else -3.
		sprite.offset=Vector2(side*shift,.5*size[1])
	else:
		sprite.texture=TIGER if cat else WOLF
		var idx=5 if act=="down" else (1 if act=="hit" or attacking or breath>.87 else 0)
		var l=[1,510,0,0,0,1022][idx]
		var r=[509,1020,0,0,0,1536][idx]
		sprite.region_rect=Rect2(l,512 if idx==5 else 0,r-l,512)
		sprite.offset=Vector2(-15*side,[[418,413,0,0,0,405],[421,411,0,0,0,368]][0 if cat else 1][idx]-256)
		px=(.56 if cat else .393)*small
	sprite.pixel_size=UNIT*px
	tip=Vector2(side*reach(),-contact_height())
func contact_height()->float:
	return (114. if claw() else 99.) if cat else (27. if claw() else 64.)

