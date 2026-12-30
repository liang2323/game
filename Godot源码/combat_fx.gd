extends RefCounted
const Moves=preload("res://combat_moves.gd")
var lens:ColorRect
var pressure:ShaderMaterial
const SMOKE=Color("e1d6be")
const STEEL=Color("e6f4f2")
const DUST=Color("c49a69")
const QI=Color("c8e1d9")

func setup(b):
	if is_instance_valid(lens):return
	lens=ColorRect.new()
	lens.mouse_filter=Control.MOUSE_FILTER_IGNORE
	lens.z_index=5
	lens.hide()
	b.add_child(lens)
	var shader=Shader.new()
	shader.code="""
shader_type canvas_item;
uniform sampler2D scene : hint_screen_texture,filter_linear,repeat_disable;
uniform float u;
uniform float intensity;
void fragment(){
	vec2 v=UV*2.-1.;
	float d=length(v);
	float r=.06+.83*u;
	float k=(d-r)*10.;
	float f=k*exp(-k*k)*(1.-u)*(1.-smoothstep(.8,1.,d));
	vec2 off=v/max(d,.01)*f*intensity*SCREEN_PIXEL_SIZE;
	COLOR=textureLod(scene,SCREEN_UV-off,0.);
}
"""
	pressure=ShaderMaterial.new()
	pressure.shader=shader
	lens.material=pressure

func update(b,t):
	lens.hide()
	if b.phase!=b.Phase.MOVE or b.mover==null or b.move_id==13:return
	if b.chain:
		var age:float=b.elapsed-b.kick_mark
		if age>=0. and age<.189:
			lens.size=Vector2(153,129)
			lens.position=b.kick_center-lens.size*.5
			pressure.set_shader_parameter("intensity",5.)
			pressure.set_shader_parameter("u",age/.189)
			lens.show()
		return
	if t<.435 or t>.73:return
	var key:String=b.form
	if b.move_id in [-1,0]:return
	var power:float={"palm":4.,"wave":8.,"break":13.,"whirl":5.,"fly":4.,"heavy":6.,"tide":8.,"quake":12.,"finger":3.}.get(key,0.)
	if power<=0:return
	var center:Vector2=b.victims[0].pos+(b.contact_offset if b.contact_offset!=Vector2.ZERO else Vector2(0,-123))
	lens.size=Vector2(1,.81)*(142.+power*17.)
	lens.position=center-lens.size*.5
	pressure.set_shader_parameter("intensity",power)
	pressure.set_shader_parameter("u",(t-.435)/.295)
	lens.show()

# A short tapered ribbon, in screen space, fitted to actual contact samples.
func ribbon(h,pts:Array,width:float,c:Color,opacity:float):
	if pts.size()<2 or opacity<.005:return
	for i in range(1,pts.size()):
		var f:=float(i)/float(pts.size()-1)
		var a:=sqrt(f)*(1.-.44*pow(f,6))
		h.draw_line(pts[i-1],pts[i],Color(c,a*opacity),maxf(.35,a*width),true)

func flow(h,p:Vector2,key:String,t:float):
	var fade:=sin(PI*t)
	var calm:=key in ["breath","clear","medicine"]
	var low:=key=="step"
	var inward:=key in ["breath","brace"]
	var shade:=QI if calm else SMOKE
	var count:=2 if calm else 3
	for i in count:
		var pts=[]
		for j in 18:
			var k:=float(j)/17.
			var u:float=t-.19*(1.-k)
			var a:float=i*TAU/count+u*(3.4 if calm else 6.8)-1.7*(1.-k)
			var r:float=41.+(1.-u if inward else u)*(38. if not low else 76.)
			var y:float=89.+(u-.5)*(76. if calm else 41.)
			if low:y=9.
			if key=="guard":y=108.+23.*sin(a*.63)
			if key=="brace":y=71.+i*19.
			pts.append(p+Vector2(r*cos(a),.26*r*sin(a)-y))
		ribbon(h,pts,10.,shade,.14*fade)
		ribbon(h,pts,1.8,shade,.65*fade)
	for i in (10 if calm else 17):
		var u:=fposmod(t+i*.317,1.)
		var a:=i*2.4+t*1.3
		var pos:=p+Vector2(cos(a)*(41.+14.*sin(i)), -12.-u*(29. if low else 140.))
		h.draw_line(pos,pos+Vector2(1.,-4.),Color(shade,.72*sin(PI*u)*fade),1.65,true)

func burst(h,p:Vector2,key:String,dir:Vector2,u:float,blocked:bool):
	var edge:=key in Moves.BLADED
	var thin:=key in ["finger","jab","pierce","jian"]
	var big:=key in ["break","quake","wave","smash","heavy"]
	var size:=.55 if thin else (1.4 if big else 1.)
	var alpha:=(1.-u)*smoothstep(0.,.075,u)
	var color:=Color("ffcb7c") if edge else SMOKE
	var spread:=1.-pow(1.-u,2.5)
	for i in (14 if edge or big else 8):
		var vel:=dir.rotated(sin(i*17.5)*1.33+(PI if i%4==0 else 0.))
		var end:Vector2=p+vel*spread*(32.+48.*absf(sin(3.71*i)))*size+Vector2.DOWN*u*u*(49. if edge else 22.)
		var tail:Vector2=vel*(18. if edge else 7.)*alpha*size
		h.draw_line(end-tail,end,Color(color,.84*alpha),1.7*alpha+.3,true)
		if edge:h.draw_line(end-tail*.5,end,Color(STEEL,alpha),1.,true)
	if not edge or blocked:
		for i in 7:
			var v:=dir.rotated(i*2.4)
			var point:Vector2=p+v*(8.+22.*spread)*size
			for j in 3:h.draw_circle(point,(4.+j*5.+spread*9.)*size,Color(DUST,.058*alpha))
	if big or key in ["kick","fly","whirl","swing"]:
		for i in 12:
			var x:=sin(i*7.)*spread*104.
			var y:=12.*cos(i*3.2)-absf(sin(u*PI))*absf(sin(i*15.1))*35.
			var point:=p+Vector2(x,119.+y)
			h.draw_circle(point,6.+11.*spread,Color(DUST,.14*alpha))
			h.draw_line(point,point+Vector2(3.,1.),Color(Color("694e36"),alpha),3.,true)

func paint(b,t:float):
	var h=b.hud
	var key:String=b.form
	var p:Vector2=b.mover.pos
	if key in ["chop","smash"] and t>=.535 and t<.714:
		var age:=smoothstep(.535,.714,t)
		for i in 14:
			var loc:=p+Vector2((26.+age*52.)*cos(i*2.4),sin(i*2.4)*13.-sin(PI*age)*10.)
			h.draw_circle(loc,(5.+age*8.)*(.8+.18*sin(i)),Color(DUST,.16*(1.-age)))
			h.draw_line(loc,loc+Vector2(3.,-1.),Color(SMOKE,.57*(1.-age)),1.6,true)
	if b.chain:
		var age:float=b.elapsed-b.kick_mark
		if age>=.0 and age<.203:
			var dir:Vector2=(b.kick_center+Vector2(0,120)-b.mover.home).normalized()
			burst(h,b.kick_center,"whirl" if b.punches%4==0 else "fist",dir,age/.203,false)
		if age<.131 or b.punches==0:
			ribbon(h,b.trail,11.,SMOKE,.21)
			ribbon(h,b.trail,2.,STEEL,.67)
		return
	if b.victims[0]==b.mover:
		flow(h,p,key,t)
		return
	var edge:=key in Moves.BLADED
	var arc:=key in Moves.ARC
	var color:=STEEL if edge else SMOKE
	var air:=key in ["break","wave","palm","tide"]
	if t>.28 and t<.65 and b.trail.size()>1 and (b.move_id not in [-1,0] or edge):
		var a:=smoothstep(.28,.4,t)*(1.-smoothstep(.49,.65,t))
		var width:=4. if b.move_id==-1 else (15. if arc or air else 7.)
		ribbon(h,b.trail,width*1.5,color,.11*a)
		ribbon(h,b.trail,width*.49,color,.28*a)
		ribbon(h,b.trail,2.2 if edge else 1.45,color,.94*a)
		if arc:
			var pts=[]
			for x in b.trail:pts.append(x.lerp(p-Vector2(0,105),.16))
			ribbon(h,pts,4.,color,.2*a)
	if key in ["whirl","tide","quake"] and t<.51:
		flow(h,p,"step" if key=="whirl" else "brace",t/.51)
	for v in b.victims:
		var end:Vector2=v.pos+(b.contact_offset if b.contact_offset!=Vector2.ZERO else Vector2(0,-123))
		var dir:Vector2=(v.home-b.mover.home).normalized()
		if (b.finger_ranged or key in ["whirl","tide","quake"]) and t>.27 and t<.56:
			var start:Vector2=b.trail.back() if b.trail else p-Vector2(0,103)
			if key=="quake":start=p-Vector2(0,14)
			var k:=clampf((t-.29)/.19,0.,1.)
			var front:=start.lerp(end,k)
			var fade:=sin(PI*clampf((t-.27)/.29,0.,1.))
			if key=="finger":
				ribbon(h,[start.lerp(end,maxf(0.,k-.41)),front],6.,STEEL,.22*fade)
				ribbon(h,[start.lerp(end,maxf(0.,k-.32)),front],1.8,STEEL,fade)
			else:
				for j in 3:
					var pts=[]
					for i in 18:
						var phi:=float(i)/17.*2.2-1.1
						pts.append(front+dir.rotated(phi)*(27.+k*36.-j*8.)-dir*56.)
					ribbon(h,pts,7.-2.*j,SMOKE,.38*fade)
		if t>=.48 and t<.80:
			burst(h,end,key,dir,(t-.48)/.32,b.defended)


# Coordinate space is the same as the combatants' projected feet.
func paint_wild(b,t:float):
	var f=b.mover
	var victim=b.victims[0]
	var h=b.hud
	var tiger:bool=f.body.cat
	var claw:bool=f.body.claw()
	var d:=1. if victim.home.x>=f.home.x else -1.
	var p:Vector2=victim.pos-Vector2(d*14.,f.body.contact_height())
	var age:float=b.elapsed-.48*b.duration
	var ink=Color("deb477") if tiger else Color("adc7cb")
	if t>.13 and t<.49:
		var launch=smoothstep(.13,.49,t)
		for i in 8:
			var dust:Vector2=f.home+Vector2(-d*(12+i*9)*launch,4.-(10+i%4*6)*sin(PI*launch))
			h.draw_circle(dust,(2+i%4)*1.6,Color(DUST,.48*sin(PI*launch)))
	if not b.impact or age<0. or age>.32:return
	var z=age/.32
	var fade=1.-smoothstep(.20,1.,z)
	if b.defended:
		h.draw_arc(p,19.+z*25.,-1.3 if d<0 else 1.84,1.3 if d<0 else 4.44,21,Color(STEEL,fade),3.,true)
		return
	# A short fan of three paw traces or two opposing jaw crescents.
	if claw:
		for i in 3:
			var pts=[]
			for j in 11:
				var u=(j*.1)*smoothstep(-.12,.43,z)
				var at=Vector2(70.*(u-.55)+i*8.,(u-.5)*82.-i*6.-13.*sin(u*PI))
				if not tiger:at=Vector2(at.x*.87,-at.y*.54)
				pts.append(p+Vector2(d*at.x,at.y))
			ribbon(h,pts,7. if tiger else 4.,ink,fade*.54)
			ribbon(h,pts,2.3,STEEL,fade)
	else:
		for signum in [-1.,1.]:
			var arc=[]
			for j in 13:
				var a=j*PI/12.
				arc.append(p+Vector2(d*(-22.+44.*j/12.),signum*((7.+13.*(1.-smoothstep(.0,.44,z)))*sin(a)+3.))*(1.3 if tiger else .89))
			ribbon(h,arc,5.,ink,fade*.8)
			ribbon(h,arc,1.9,STEEL,fade)
	for i in (13 if tiger else 8):
		var vel=Vector2(cos(2.4*i),sin(2.4*i))
		var at=p+vel*(7.+z*(36.+i%5*9.))+Vector2(12.*d*z,33.*z*z)
		h.draw_line(at,at+vel*(3.+i%5),Color(ink,fade),2.,true)

