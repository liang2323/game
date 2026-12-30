extends Node2D
# Ground is painted before actor shadows. Airborne pieces are drawn in front of actors.
var hits=[]
var now=0.
var puff=GradientTexture2D.new()
var texture:Texture2D
var rect:Rect2
var gravity=1230.

func _ready():
	z_index=7
	puff.width=96
	puff.height=96
	puff.fill=GradientTexture2D.FILL_RADIAL
	puff.fill_from=Vector2(.5,.5)
	puff.fill_to=Vector2(1.,.5)
	puff.gradient=Gradient.new()
	puff.gradient.offsets=PackedFloat32Array([0.,.18,.55,1.])
	puff.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.84),Color(1,1,1,.27),Color.TRANSPARENT])

func tick(time:float):
	now=time
	if hits.size() and now-hits[-1].time<1.67:queue_redraw()

func strike(feet:Vector2,source:Vector2,bg:Texture2D,clock:float):
	texture=bg
	var toward=signf(source.x-feet.x)
	var center=feet+Vector2(29.*toward,1)
	var tint=Color("898783")
	if bg:
		var sz=bg.get_size()
		sz*=maxf(1280./sz.x,960./sz.y)
		rect=Rect2((Vector2(1280,960)-sz)*.5,sz)
		var img=bg.get_image()
		if img.is_compressed():img.decompress()
		var accum=Color(0,0,0,0)
		for i in 29:
			var uv=(center+Vector2(57.*sin(i*2.4),14.*cos(i*3.6))-rect.position)/rect.size
			accum+=img.get_pixel(clampi(int(uv.x*img.get_width()),0,img.get_width()-1),clampi(int(uv.y*img.get_height()),0,img.get_height()-1))
		tint=accum/29.
	for i in range(hits.size()-1,-1,-1):
		if hits[i].p.distance_to(center)<27.:hits.remove_at(i)
	var rng=RandomNumberGenerator.new()
	rng.seed=int(feet.x*73+feet.y*149)
	var edge=[]
	var rays=[]
	for i in 17:
		var a=TAU*i/17.
		var off=Vector2(cos(a)*56.,sin(a)*16.)*rng.randf_range(.78,1.18)
		edge.append(off)
		var line=PackedVector2Array([center+off*.86])
		for j in rng.randi_range(2,5):
			line.append(line[-1]+Vector2(cos(a)*9.+rng.randf_range(-6,6),sin(a)*3.7+rng.randf_range(-3,3)))
		rays.append(line)
	var chips=[]
	for i in 68:
		var from_body=i<18
		var angle=rng.randf_range(0.,TAU)
		var dir=Vector2(cos(angle),.24*sin(angle))
		var v=dir*rng.randf_range(66.,300.)
		var offset=dir*rng.randf_range(5.,40.)
		var base=center+offset
		var z0=0.
		var speed=rng.randf_range(170.,493.)
		var size=rng.randf_range(1.65,7.25)
		if from_body:
			base=feet+Vector2(rng.randf_range(-20.,21.),rng.randf_range(-8.,6.))
			z0=rng.randf_range(73.,129.)
			speed=rng.randf_range(18.,187.)
			size*=.57
			v.x-=toward*64.
		elif i<27:
			size*=1.41
			speed*=.65
		var landing=(speed+sqrt(speed*speed+2.*gravity*z0))/gravity
		var jump=(gravity*landing-speed)*rng.randf_range(.19,.34)
		var shade=tint*rng.randf_range(.58,1.00)
		shade.a=1.
		chips.append({"base":base,"v":v,"up":speed,"z":z0,"s":size,"land":landing,"bounce":jump,"c":shade,"delay":rng.randf_range(0.,.035)+(0. if from_body else .046),"spin":rng.randf_range(-12.,12.),"a":angle})
	hits.append({"p":center,"edge":edge,"cracks":rays,"chips":chips,"time":clock,"tint":tint})
	queue_redraw()

func chip_state(c:Dictionary,t:float)->Vector3:
	var dt=minf(t,c.land)
	var h=c.z+c.up*dt-.5*gravity*dt*dt
	var remain=t-c.land
	var up=c.bounce
	var friction=.47
	for k in 2:
		if remain<=0.:break
		var period=2.*up/gravity
		var u=minf(period,remain)
		dt+=u*friction
		h=up*u-.5*gravity*u*u
		up*=.31
		remain-=period
		friction*=.44
	var pt=c.base+c.v*dt
	return Vector3(pt.x,pt.y,maxf(0.,h))

func rock(canvas:CanvasItem,p:Vector2,c:Dictionary,t:float,h:float):
	var size=c.s
	var a=c.a+c.spin*minf(t,c.land+2.62*c.bounce/gravity)
	var r=Vector2.from_angle(a)*size
	var b=Vector2(-r.y,r.x)*(.53+.24*sin(c.a*54.))
	var top=PackedVector2Array()
	for v in [-r*.66-b*.64,r*.38-b,r*.96+b*.14,r*.13+b,-r+b*.54]:
		top.append(p+Vector2(v.x,v.y*lerpf(.48,1.,smoothstep(.0,15.,h))))
	var side=Vector2(0,size*.29)
	canvas.draw_colored_polygon(PackedVector2Array([top[0]+side,top[1]+side,top[2]+side,top[3]+side,top[4]+side]),c.c.darkened(.45))
	var peak=(top[0]+top[2]+top[3])/3.
	for j in 5:
		var face=PackedVector2Array([top[j],top[(j+1)%5],peak])
		var shade=c.c.darkened(.11+.11*sin(j*2.7+c.a))
		if j==0:shade=c.c.lightened(.09)
		if texture and size>3.:
			var uv=PackedVector2Array()
			for pt in face:uv.append((c.base+(pt-p)*.58-rect.position)/rect.size)
			var colorscale=shade.lerp(Color.WHITE,.46)
			canvas.draw_colored_polygon(face,colorscale,uv,texture)
		else:canvas.draw_colored_polygon(face,shade)
	canvas.draw_line(top[0],top[1],c.c.lightened(.14),.77,true)

func ground(canvas:CanvasItem):
	for hit in hits:
		var age=now-hit.time
		if age<.046:continue
		var p=hit.p
		var tint=hit.tint
		var edges=hit.edge
		var dark=tint.darkened(.53)
		for i in edges.size():
			var a=p+edges[i]
			var b=p+edges[(i+1)%edges.size()]
			var low=p+edges[i]*.74+Vector2(0,3.5)
			var next=p+edges[(i+1)%edges.size()]*.74+Vector2(0,3.5)
			canvas.draw_colored_polygon([p,a,b],tint.darkened(.44+.08*sin(i*41.)))
			var poly=PackedVector2Array([low,next,b,a])
			var shade=.29+.22*sin(19.*i)
			if texture:
				var uvs=PackedVector2Array()
				for v in poly:uvs.append((v+Vector2(i*2,4)-rect.position)/rect.size)
				canvas.draw_colored_polygon(poly,Color.WHITE.darkened(shade),uvs,texture)
			else:canvas.draw_colored_polygon(poly,tint.darkened(shade))
			canvas.draw_line(a,b,tint.lightened(.20) if a.y>p.y+2. else tint.darkened(.49),1.7,true)
			canvas.draw_line(a,low,dark,1.,true)
			if i%2==0:
				var line=hit.cracks[i]
				canvas.draw_polyline(line,Color(dark,.87),1.13,true)
				canvas.draw_line(line[0]+Vector2.DOWN,line[1]+Vector2.DOWN,Color(tint.lightened(.27),.75),1.,true)
		for i in 35:
			var off=Vector2(cos(i*2.4)*37.,sin(i*2.4)*9.)*absf(sin(i*13.5))
			var pt=p+off+Vector2.DOWN*3.
			canvas.draw_line(pt,pt+Vector2(4.+sin(i)*3.,cos(i*16.)*2.),tint.darkened(.32+.16*sin(i*8.)),2.6,true)
		for c in hit.chips:
			var t=age-c.delay
			if t<0.:continue
			var state=chip_state(c,t)
			var pt=Vector2(state.x,state.y)
			var shadow=Color(dark,.58/(1.+state.z*.024))
			canvas.draw_line(pt-Vector2.RIGHT*c.s*.89,pt+Vector2.RIGHT*c.s*.89,shadow,c.s*.53,true)
			if state.z<.4:rock(canvas,pt,c,t,state.z)

func _draw():
	for hit in hits:
		var age=now-hit.time
		if age>1.65:continue
		var time=maxf(0.,age-.046)
		var dust=hit.tint.lightened(.29)
		if time>0.:
			for i in 43:
				var w=clampf(time/(.69+.48*absf(sin(91.*i))),0.,1.)
				var u=1.-pow(1.-w,3)
				var p=hit.p+Vector2(167.*sin(i*2.4)*u,19.*cos(i*2.4)*u-(.17+absf(sin(7.*i)))*53.*w)
				var r=Vector2(23.+54.*w,14.+51.*w)*(.9+.3*sin(46.*i))
				draw_texture_rect(puff,Rect2(p-r,2.*r),false,Color(dust,.48*pow(1.-w,1.7)))
			var blast=clampf(time/.32,0.,1.)
			for i in 24:
				var angle=PI*(i+.5)/24.
				var dir=Vector2(cos(angle),-sin(angle)*(.54+.46*absf(cos(i*73.))))
				var pt=hit.p+dir*(1.-pow(1.-blast,3))*(86.+49.*sin(i*43.))
				draw_line(pt,pt-dir*(33.*(1.-blast)),Color(dust,.54*pow(1.-blast,2)),3.,true)
		for c in hit.chips:
			var t=age-c.delay
			if t<0.:continue
			var state=chip_state(c,t)
			if state.z>=.4:rock(self,Vector2(state.x,state.y-state.z),c,t,state.z)

