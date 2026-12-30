extends Node2D
var glass=ColorRect.new()
var lens=ShaderMaterial.new()
var halo=GradientTexture2D.new()
var t=0.
var origin:Vector2
var chest:Vector2
var target:Vector2
var hands:PackedVector2Array
var history:Array=[]
const GOLD=Color("ffbf50")
const LIGHT=Color("ffefbc")

func _ready():
	z_index=6
	glass.z_index=-1
	glass.size=Vector2(1280,960)
	glass.mouse_filter=Control.MOUSE_FILTER_IGNORE
	lens.shader=preload("res://dragon_qi.gdshader")
	glass.material=lens
	add_child(glass)
	halo.width=128
	halo.height=128
	halo.fill=GradientTexture2D.FILL_RADIAL
	halo.fill_from=Vector2(.5,.5)
	halo.fill_to=Vector2(1.,.5)
	halo.gradient=Gradient.new()
	halo.gradient.offsets=PackedFloat32Array([0.,.14,.38,.7,1.])
	halo.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.86),Color(1,1,1,.36),Color(1,1,1,.072),Color.TRANSPARENT])
	hide()

func advance(time:float,palms:Array,enemy:Vector2,torso:Vector2):
	if time<t or not visible:history.clear()
	visible=true
	t=time
	hands=PackedVector2Array(palms)
	chest=torso
	target=enemy
	if t<=.646 or history.is_empty():origin=(hands[0]+hands[1])*.5
	if history.is_empty() or history[-1][0]<t:history.append([t,hands])
	while history.size()>1 and history[0][0]<t-.092:history.pop_front()
	lens.set_shader_parameter("t",t)
	lens.set_shader_parameter("origin",origin)
	lens.set_shader_parameter("target",target)
	lens.set_shader_parameter("chest",chest)
	lens.set_shader_parameter("palms",hands)
	queue_redraw()

func glow(p:Vector2,r:float,c:Color,a:float):
	draw_texture_rect(halo,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2.),false,Color(c,a))

func spark(p:Vector2,v:Vector2,a:float,i:int):
	if a<.022:return
	var c=LIGHT if i%4==0 else GOLD
	draw_line(p,p+v,Color(c,a),1.0+.45*sin(i*4.),true)
	if i%4==0:glow(p,5.,GOLD,.47*a)

func gather():
	var strength=smoothstep(.038,.217,t)*(1.-smoothstep(.584,.714,t))
	var inward=smoothstep(.408,.584,t)
	var center=hands[0].lerp(hands[1],.5)
	# Each trail uses the actual history of the two palm bones and freezes when paused.
	if history.size()>2:
		for side in 2:
			for k in 6:
				var pts=PackedVector2Array()
				var colors=PackedColorArray()
				for sample in history:
					var age=(t-sample[0])/.093
					var dir=Vector2.from_angle(k*2.4+sample[0]*48.+age)
					pts.append(sample[1][side]+dir*(3.+age*12.))
					colors.append(Color(LIGHT if k==0 else GOLD,strength*(1.-age)*(.65 if k==0 else .34)))
				draw_polyline_colors(pts,colors,1.35,true)
	# Broken vortices pass around the waist and spiral in between the palms.
	for layer in 4:
		var points=PackedVector2Array()
		var colors=PackedColorArray()
		for i in 54:
			var u=i/53.
			var a=t*(17.+layer)+layer*1.61+u*3.17
			var r=95.+13.*sin(a*2.+t*14.)+layer*5.
			var q=Vector2(r*cos(a),r*.41*sin(a)+26.*cos(a)+layer*20.-21.)
			var orbit=chest+q
			var p=orbit.lerp(center+Vector2.from_angle(a*1.7)*(19.+layer*2.),inward)
			var face=smoothstep(-.45,.53,sin(a))
			var fade=strength*sin(u*PI)*lerpf(.08+.23*face,.20,inward)
			points.append(p)
			colors.append(Color(GOLD if layer%2 else LIGHT,fade))
		draw_polyline_colors(points,colors,1.17,true)
	for i in 146:
		var k=fposmod(i*.61803+t*1.14,1.)
		var a=t*(14.+sin(i)*3.)+i*2.4
		var r=73.+45.*k+16.*cos(i*17.)
		var orbit=chest+Vector2(r*cos(a),.48*r*sin(a)+21.*cos(a)+107.*(.65-k))
		var p=orbit.lerp(center+Vector2.from_angle(2.*a)*(16.+42.*k),inward)
		var amount=strength*(.24+.7*pow(absf(sin(t*25.+i)),4))*sin(k*PI)
		spark(p,Vector2(-sin(a),cos(a)*.6-.3)*(1.+3.*k),amount,i)
	if inward>.0:
		glow(center,43.,GOLD,.115*strength*inward)

func jet():
	var progress=clampf((t-.628)/.172,0.,1.)
	var strength=smoothstep(.627,.675,t)*(1.-smoothstep(.788,.86,t))
	var dir=origin.direction_to(target)
	var perp=Vector2(-dir.y,dir.x)
	var length_jet=origin.distance_to(target)
	for i in 116:
		var k=fposmod(i*.618+sin(i*82.3)+t*(1.72+sin(i)),1.)
		var u=k*progress
		var track=sin(PI*u)*(19.+26.*sin(8.2*u-19.*t))*minf(1.,length_jet/340.)
		var offset=sin(i*95.38)*(12.+32.*k)+sin(43.*t+i)*6.
		var p=origin.lerp(target,u)+perp*(track+offset)
		spark(p,-dir.rotated(.25*sin(i*14.))*(1.+4.*absf(sin(i*31.))),strength*k*.74,i)

func burst():
	var w=clampf((t-.8)/.2,0.,1.)
	var fade=1.-w
	var u=1.-pow(fade,3)
	var dir=origin.direction_to(target)
	for i in 76:
		var impulse=dir.rotated(sin(3.87*i)*1.35)
		var p=target+impulse*u*(86.+71.*sin(i*71.))+Vector2(0,78.*w*w)
		spark(p,-impulse*(1.+12.*fade*fade),fade*fade,i)
	for i in 17:
		var p=target+Vector2(sin(i*71.)*177.*u,104.-w*(49.+29.*sin(i*3.)))
		glow(p,28.+72.*w,Color("beaa8d"),.29*fade)

const INK=preload("res://art/ink.png")
const NOSE=[Vector2(26,318),Vector2(23,337),Vector2(18,298),Vector2(18,254),Vector2(18,244),Vector2(18,247)]

func brush(index:int,head:Vector2,angle:float,span:float,alpha:float):
	if alpha<=.001:return
	var cell=Vector2(index%3,0 if index<3 else 1)*512.
	draw_set_transform(head,angle,Vector2.ONE*span)
	draw_texture_rect_region(INK,Rect2(-NOSE[index],Vector2(512,512)),Rect2(cell,Vector2(512,512)),Color(1.,.97,.9,alpha))
	draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)

func long_wind():
	var angle=(origin-target).angle()
	# The first winding reaches the wrists as the upper hand turns outward.
	if t<.43:
		var a=smoothstep(.12,.415,t)
		var head=chest+Vector2(127.*cos(PI*a),-114.*sin(PI*a)-12.)
		brush(0,head,-.44+.77*a,.43+.23*a,.58*sin(PI*a))
	if t>.394 and t<.54:
		var u=clampf((t-.409)/.071,0.,1.)
		var head=origin.lerp(target,u)+Vector2(0,-32.*sin(PI*u))
		brush(3,head,angle+.19*cos(PI*u),.32+.33*u,.86*smoothstep(.394,.433,t)*(1.-smoothstep(.474,.528,t)))
	if t>.48 and t<.573:
		var w=(t-.48)/.093
		glow(target,104.+94.*w,LIGHT,.55*(1.-w)*(1.-w))
		draw_arc(target,19.+106.*sqrt(w),.8,5.6,54,Color(1.,.82,.5,.39*(1.-w)),2.,true)
	if t>.49 and t<.68:
		var u=clampf((t-.49)/.19,0.,1.)
		var pivot=chest.lerp(origin,u)
		for i in 2:
			var side=1. if i==0 else -1.
			var head=pivot+Vector2(-110.*sin(PI*u),side*98.*sin(PI*u))
			brush(1+i,head,angle+side*(.93-u),.52+.12*u,.62*sin(PI*u))
	if t>.625 and t<.926:
		var u=clampf((t-.628)/.172,0.,1.)
		var head=origin.lerp(target,u)+Vector2(0,-sin(PI*u)*(19.+26.*sin(8.2*u-19.*t)))
		var strength=smoothstep(.625,.692,t)*(1.-smoothstep(.798,.913,t))
		brush(4,head,angle+.06*cos(PI*u),.4+.62*u,.99*strength)
		if t>.782:
			brush(5,head+Vector2(-65.,-52.)*smoothstep(.8,.92,t),angle+.12,.94,.66*smoothstep(.782,.82,t)*(1.-smoothstep(.82,.923,t)))

func _draw():
	long_wind()
	if t<.72:gather()
	if t>.628 and t<.86:jet()
	if t>.8:burst()
