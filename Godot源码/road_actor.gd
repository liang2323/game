extends Node3D
const SHEETS=[preload("res://art/raider_1.png"),preload("res://art/raider_2.png")]
const FRAMES=preload("res://road_frames.gd").CELLS
var sprite:=Sprite3D.new()
var tip:=Vector2.ZERO

func _ready():
	sprite.pixel_size=7.96/960.
	sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
	sprite.shaded=false
	sprite.region_enabled=true
	add_child(sprite)
	sample("idle",0.,0.)

func sample(act:String,u:float,clock:float):
	var slot=["chop","cut","draw"].find(get_meta("stroke",""))
	var index=floori(fposmod(clock,1.)*12.)
	if slot>=0:index=29+33*slot+roundi(clampf(float(get_meta("stroke_time",0.)),0.,1.)*32.)
	elif act=="hit":index=12+roundi(clampf(u,0.,1.)*6.)
	elif act=="down":index=19+roundi(clampf(u,0.,1.)*9.)
	var c=FRAMES[index]
	sprite.texture=SHEETS[0 if index<64 else 1]
	sprite.region_rect=Rect2(c[6],c[7],c[2],c[3])
	sprite.offset=Vector2(c[0]+c[2]*.5,-c[1]-c[3]*.5)
	tip=Vector2(c[4],c[5])
