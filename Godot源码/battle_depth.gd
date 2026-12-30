extends RefCounted
# The ground is an oblique stage. Only the projected foot point drives perspective.
const DEPTH=preload("res://art/field_light.gdshader")
var pan:=Vector2.ZERO
var last_clock:=0.
func setup(stage):
	var tone:=ShaderMaterial.new()
	tone.shader=DEPTH
	stage.backdrop.material=tone
	pan=Vector2.ZERO
	last_clock=0.

func scale_at(y:float)->float:
	return clampf(1.+(y-624.)*.00087,.84,1.066)

func update(b):
	var dt=maxf(0.,b.clock-last_clock)
	last_clock=b.clock
	var focus=Vector2.ZERO
	if b.mover and b.phase==b.Phase.MOVE and b.victims.size()>0:
		# Slow movement of distant scenery; foot positions stay in stage space.
		focus=(b.victims[0].home-b.mover.home)*Vector2(-.021,-.016)
		focus=focus.limit_length(12.)*sin(PI*b.elapsed/b.duration)
	pan=pan.lerp(focus,1.-exp(-6.*dt))

func shadow(b,f):
	var at:Vector2=f.pos
	var k:float=scale_at(at.y)
	var lift:float=maxf(0.,f.body.position.y)
	var alive:float=clampf(1.-f.fallen,0.,1.)
	var strength:float=alive*(1.-.58*clampf(lift,0.,1.))
	if strength<=.01:return
	var wide=f.body.has_meta("cat")
	var half=144. if wide else 104.
	var top=clampf(218.*k+lift*100.,120.,320.)
	var yaxis=Vector2(.44,-.235)
	# Project the silhouette from the same render as the visible actor.
	# Cap each side at the nearest neighbour to avoid duplicating a second shadow.
	var left=half
	var right=half
	for other in b.team:
		if other==f or other.hp<=0:continue
		var delta:Vector2=other.pos-at
		if absf(delta.y)>204.:continue
		if delta.x<0:left=minf(left,-.5*delta.x)
		else:right=minf(right,.5*delta.x)
	var rect=Rect2(-left,-top,left+right,top+5.)
	var region=Rect2(at+rect.position,rect.size)
	var tex=b.stage_3d.backdrop.texture
	for i in 3:
		var axis=yaxis+Vector2(.018,-.009)*(i-1)
		b.draw_set_transform_matrix(Transform2D(Vector2(1,0),axis,at))
		b.draw_texture_rect_region(tex,rect,region,Color(.115,.076,.046,.085*strength))
	b.draw_set_transform(at,0.,Vector2(k,k*.226))
	for n in 7:
		b.draw_circle(Vector2(-5.,1.),(79. if wide else 61.)-n*6.,Color(.047,.036,.026,.046*strength))
	if lift<.06:
		for side in [-1.,1.]:
			b.draw_circle(Vector2(side*(44. if wide else 27.),1.),22.,Color(.065,.04,.027,.15*alive))
	b.draw_set_transform(Vector2.ZERO)

func dust(b,f):
	if f!=b.mover or b.phase!=b.Phase.MOVE or f.body.has_meta("cat") or not b._close_up():return
	var t:float=b.elapsed/b.duration
	var heavy=b.form in ["chop","smash"]
	var landing=.514 if heavy else .396
	if f.body.has_meta("identity") and f.body.airborne_cut(b.form):landing=.576
	var age=t-(.937 if t>=.937 else (landing if t>=landing else (.164 if heavy else .095)))
	if age<0. or age>.063:return
	var d:float=signf(b.victims[0].home.x-f.home.x)*(-1. if t>.9 else 1.)
	for i in 7:
		var u=clampf(age/.063+i*.036,0.,1.)
		var pt:Vector2=f.pos-Vector2(d*(20.+u*(39.+4.*i)),(6.+i*1.6)*sin(PI*u))
		b.draw_circle(pt,1.2+u*3.8,Color(.86,.74,.54,.23*sin(PI*u)))


# Cross behind the front rank on the way in and out. No displacement at contact.
func detour(b,f,reach:Vector2,progress:float)->Vector2:
	if progress<=0. or progress>=1. or b.victims.is_empty():return Vector2.ZERO
	var target=b.victims[0]
	var width:float=reach.x-f.home.x
	if absf(width)<275.:return Vector2.ZERO
	for other in b.team:
		if other==f or other==target or other.hp<=0:continue
		var ratio:float=(other.home.x-f.home.x)/width
		if ratio<.12 or ratio>.90:continue
		var crossing_y:float=lerpf(f.home.y,reach.y,ratio)
		if minf(reach.y,f.home.y)>other.home.y-85. or absf(crossing_y-other.home.y)>143.:continue
		var arc:=clampf(crossing_y-other.home.y+196.,0.,168.)
		var w:=smoothstep(0.,ratio,progress)*(1.-smoothstep(ratio,1.,progress))
		return Vector2(0.,-arc*w)
	return Vector2.ZERO

func crossing(b,f)->bool:
	if b.phase!=b.Phase.MOVE or f!=b.mover:return false
	for other in b.team:
		if f==other or other.hp<=0 or other in b.victims:continue
		var v:Vector2=other.pos-f.pos
		if absf(v.x)<141. and v.y> -32. and v.y<238.:return true
	return false
