extends Node3D
# Each name maps to its own row, with guard, preparation, extension, recoil.
const CAST={
	"顾长风":[0,0,176],"二师兄":[0,1,164],"卢掌印":[0,2,174],"陈墨池":[0,3,178],
	"山贼":[1,0,153],"伏路刀客":[1,1,164],"追来的叛徒":[1,2,161],"叛门刀客":[1,3,177],
	"绑匪头目":[2,0,178],"执棍匪徒":[2,1,171],"短刀客":[2,2,155],"押印人":[2,3,174],
	"水寇头目":[3,0,173],"持棍喽啰":[3,1,161],"漕帮打手":[3,2,166],"水寨打手":[3,3,172],
	"郁管事":[4,0,174],"江六":[4,1,165],"巡山客":[4,2,170],"沈崇岳":[4,3,180],
	"接防校尉":[6,0,189],"巡检弓手":[6,1,175],"灰衣客":[6,2,169],"随从":[6,3,160]
}
const DIMS=preload("res://duel_cells.gd").DIMS
const UNIT=7.96/960.
const STEPS=preload("res://step_cells.gd").DIMS
const AIR=preload("res://air_cells.gd").DIMS
const AIR_INDEX={0:[0,0,0],6:[0,0,2],2:[1,2,0],1:[1,2,2],3:[2,3,0],4:[2,3,2]}
const GEAR={0:[1,3,1,1],1:[3,3,3,3],2:[3,4,3,3],3:[3,4,3,4],4:[1,3,4,0],6:[9,9,4,3]}
# Opening technique, approach and retreat. Shared art, individual timing.
const STYLE={
 "顾长风":["jian",.36,.51],"二师兄":["chop",1.17,.53],"卢掌印":["slice",1.07,.68],"陈墨池":["rise",.53,.96],
 "山贼":["cut",.31,.45],"伏路刀客":["draw",.48,.88],"追来的叛徒":["cut",.74,.82],"叛门刀客":["chop",1.39,.78],
 "绑匪头目":["chop",1.34,.72],"执棍匪徒":["swing",.91,.74],"短刀客":["draw",.37,1.01],"押印人":["cut",.48,.77],
 "水寇头目":["chop",1.12,.48],"持棍喽啰":["jab",.27,.55],"漕帮打手":["cut",.32,.71],"水寨打手":["smash",1.44,.59],
 "郁管事":["slice",.85,.76],"江六":["chop",1.27,.94],"巡山客":["swing",.34,.64],"沈崇岳":["palm",.61,.49],
 "接防校尉":["pierce",.23,.57],"巡检弓手":["lift",.57,.82],"灰衣客":["smash",1.16,.85],"随从":["draw",.39,.61]}
var signature:Array
var air_sheet:Texture2D
var dye:=ShaderMaterial.new()
var base_sheet:Texture2D
var step_sheet:Texture2D
var sprite=Sprite3D.new()
var tip=Vector2.ZERO
var atlas:int
var row:int
var height:float
var scale_px:float
var distance:float
var beat:float
var cel:=-1
func build(identity:String):
	var info=CAST[identity]
	signature=STYLE[identity]
	atlas=info[0];row=info[1];height=info[2]
	beat=fposmod(float(identity.hash()),11.)*.5
	scale_px=height/float(DIMS[atlas][row*4][1])
	distance=float(DIMS[atlas][row*4+2][0])*scale_px*.575
	base_sheet=load("res://art/duel%d.png"%atlas)
	step_sheet=load("res://art/step%d.png"%atlas)
	air_sheet=load("res://art/air%d.png"%AIR_INDEX[atlas][1])
	dye.shader=preload("res://art/duel_dye.gdshader")
	sprite.material_override=dye
	sprite.texture=base_sheet
	sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sprite.shaded=false
	sprite.region_enabled=true
	sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
	sprite.pixel_size=UNIT*scale_px
	add_child(sprite)
	sample("idle",0.,0.)

func airborne_cut(key:String)->bool:
	return key=="swing" and signature[0]=="swing" and signature[1]>.75 or (key=="slice" and signature[0]=="slice")

func lifted(key:String,t:float)->float:
	var high:float=signature[1]
	var start:=.095
	var end:=.405
	if key in ["chop","smash","heavy"]:
		start=.164;end=.514
		high=maxf(1.08,high)
	elif airborne_cut(key):
		start=.135;end=.576
	elif key in ["jab","jian","pierce"]:high=minf(.35,high)
	elif key in ["swing","cut","slice"]:high=minf(.44,high)
	else:high=minf(.72,high)
	if t>.6:
		start=.66;end=.937;high=signature[2]
	var u:=clampf((t-start)/(end-start),0.,1.)
	return high*4.*u*(1.-u)

func sample(act:String,u:float,clock:float):
	var stroke:String=get_meta("stroke","")
	var t:float=get_meta("stroke_time",0.)
	var side:=1. if global_basis.z.x>=0. else -1.
	var pos=0
	var weight=0.
	var foot=0.
	var retreat=0.
	var sway=sin(clock*2.8+beat)
	var crest=stroke in ["smash","chop","heavy","quake"]
	var thrust=stroke in ["jian","jab","pierce"]
	var upwards=stroke in ["rise","draw","lift"]
	if act=="hit" or act=="down":
		pos=3 if act=="down" or u<.78 else 0
		retreat=smoothstep(0.,1.,u) if act=="down" else .0
	elif stroke!="":
		var heavy=stroke in ["chop","smash","heavy"]
		var arc=airborne_cut(stroke)
		var depart=.164 if heavy else .095
		var attack=.451 if heavy else (.36 if upwards else .4)
		if t<.035:pos=0
		elif t<depart:pos=6
		elif t<attack:
			if heavy:pos=1 if t<.222 or t>.415 else 8
			elif arc:pos=8 if stroke=="slice" else 6
			elif upwards:pos=7
			else:pos=6 if thrust or t>.31 else 9
		elif t<(.516 if heavy else .553):pos=2
		elif t<.617:pos=1 if upwards else (7 if not thrust else 6)
		elif t<.667:pos=6
		elif t<.922:pos=9
		elif t<.967:pos=6
		weight=smoothstep(attack-.046,.48,t)-smoothstep(.55,.646,t)
		foot=-6.*(smoothstep(.035,depart-.018,t)-smoothstep(depart-.018,depart,t))
	if cel!=pos:
		cel=pos
		var col=pos%4
		var info=AIR_INDEX[atlas]
		var size
		if pos>=8:
			col=info[2]+pos-8
			size=AIR[info[0]][row*4+col]
			sprite.texture=air_sheet
		else:
			size=(STEPS if pos>=4 else DIMS)[atlas][row*4+col]
			sprite.texture=step_sheet if pos>=4 else base_sheet
		sprite.region_rect=Rect2(col*448+2,row*(384 if pos>=8 else 336)+2,size[0],size[1])
		dye.set_shader_parameter("atlas_tex",sprite.texture)
		var factor=scale_px
		if pos>=4:factor=height*[.918,.90,.942,.842,1.025,.868][pos-4]/size[1]
		sprite.pixel_size=UNIT*factor
	sprite.flip_h=side<0.
	var dim=sprite.region_rect.size
	var pivot:float=[.5,.50,.425,.54,.52,.54,.50,.47,.51,.51][pos]
	var shift=side*(dim.x*(.5-pivot)+sway*1.7)
	var h=dim.y
	sprite.offset=Vector2(shift,h*.5)
	sprite.position.y=0.
	# Smooth transfer between stance keys, with feet anchored to the floor.
	sprite.scale.y=1.+sway*.009-.023*weight+foot/height
	sprite.modulate.a=1.-.96*retreat
	sprite.modulate.g=.8 if act=="hit" and u<.28 else 1.
	sprite.modulate.b=sprite.modulate.g
	var level=.63
	if crest:level=lerpf(1.04,.20,smoothstep(.407,.555,t))
	elif upwards:level=lerpf(.28,.91,smoothstep(.39,.57,t))
	elif not thrust:level=.54
	var extension=.59+.41*weight
	if airborne_cut(stroke):level=.34 if stroke=="swing" else .39
	if crest:extension=lerpf(.12,1.,smoothstep(.39,.48,t))-.23*smoothstep(.494,.58,t)
	tip=Vector2(side*distance*extension,-height*level)


func badge(canvas:Control,box:Rect2):
	var v=DIMS[atlas][row*4]
	var edge=minf(v[0],v[1]*.435)
	var focus=clampf(v[0]*.575-edge*.5,0.,v[0]-edge)
	canvas.draw_texture_rect_region(base_sheet,box,Rect2(2.+focus,2.+row*336,edge,edge))
