extends RefCounted
const Kit=preload("res://saber_kit.gd")
## 3D figures share a camera and a world. The 2D battle owns rules and input.
const MODEL = preload("res://art/wuxia_fighter.glb")
const ORCHID=preload("res://art/orchid.glb")
const REGENT=preload("res://art/regent.glb")
const MENTOR=preload("res://art/mentor.glb")
const AZURE_MODEL = preload("res://art/hero_azure.glb")
const YOUTH=preload("res://art/journey.glb")
const LANCER=preload("res://art/Chijin_Spear.glb")
const OUTLAW=preload("res://art/bandit.glb")
const AZURE_SCALE := 0.975
const PALETTES = [
	Color("2c697b"), Color("208978"), Color("8a7841"),
	Color("794035"), Color("483c62"), Color("59615d")
]
static var library: Dictionary = {}
var viewport: SubViewport
var backdrop: TextureRect
var camera: Camera3D
var era:=1
var actors: Array[Node3D] = []

func setup(parent: Control) -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(1280, 960)
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	parent.add_child(viewport)
	backdrop = TextureRect.new()
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.texture = viewport.get_texture()
	backdrop.size = Vector2(1280, 960)
	backdrop.z_index = 3
	parent.add_child(backdrop)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("dce7ed")
	env.environment.ambient_light_energy = .64
	viewport.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -42, 0)
	sun.light_color = Color("ffebcb")
	sun.light_energy = 1.05
	viewport.add_child(sun)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-30, 152, 0)
	rim.light_color = Color("c0e1fa")
	rim.light_energy = .62
	viewport.add_child(rim)
	# Soft front fill so eyes / brows / mouth stay readable in the 1280x960 battle view.
	var facefill := DirectionalLight3D.new()
	facefill.rotation_degrees = Vector3(-26, 8, 0)
	facefill.light_color = Color("fff2df")
	facefill.light_energy = .32
	facefill.light_specular = .15
	viewport.add_child(facefill)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 7.96  # 约五分之一屏高，保留前后排的交手距离。
	viewport.add_child(camera)
	camera.position = Vector3(0, 8.7, 12.4)
	camera.look_at(Vector3.ZERO)

const Drawn=preload("res://duel_actor.gd")
func spawn(style: int,identity:String="") -> Node3D:
	if Drawn.CAST.has(identity):
		var actor=Drawn.new()
		actor.set_meta("baked",true)
		actor.set_meta("identity",identity)
		actor.set_meta("style",style)
		if style==9:actor.set_meta("spear",true)
		viewport.add_child(actor)
		actor.build(identity)
		actors.append(actor)
		return actor
	if style==13:
		var actor=preload("res://road_actor.gd").new()
		actor.set_meta("baked",true)
		actor.set_meta("style",3)
		viewport.add_child(actor)
		actors.append(actor)
		return actor
	var pawn:Node3D
	if style in [11,12]:
		pawn=preload("res://hill_cat.gd").new()
		pawn.set_meta("cat",true)
		pawn.set_meta("style",style)
		viewport.add_child(pawn)
		pawn.call("build",style==11)
		actors.append(pawn)
		return pawn
	pawn=Node3D.new()
	var scene: PackedScene = {0:AZURE_MODEL,1:ORCHID,2:YOUTH,3:OUTLAW,9:LANCER,4:REGENT,5:MENTOR,6:MENTOR,7:ORCHID,8:MENTOR}.get(style,MODEL)
	var model: Node3D = scene.instantiate()
	pawn.set_meta("style",style)
	if style==9:pawn.set_meta("spear",true)
	if style in [1,2,3,4,5,6,7,8]:
		pawn.set_meta("articulated",true)
		model.scale=Vector3.ONE*[1.,.928,.966,.994,.99,.973,.945,.91,.983][style]
	if style == 0:
		pawn.set_meta("azure", true)
		model.scale = Vector3.ONE * AZURE_SCALE
	pawn.add_child(model)
	viewport.add_child(pawn)
	var palette: Color = PALETTES[clampi(style, 0, PALETTES.size()-1)]
	for entry in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := entry as MeshInstance3D
		if style==3 and mesh.name=="back_harness":
			mesh.hide()
			continue
		if mesh.get_blend_shape_count()==4:pawn.set_meta("morph",mesh)
		for i in mesh.get_surface_override_material_count():
			var source := mesh.get_active_material(i) as StandardMaterial3D
			var material_key=[source,style,era]
			if style in [0,1,2,3,4,5,6,7,8] and source:
				if source.resource_name in ["Liner","Iris","Ink","Light","Sclera"] and style!=0:
					if not pawn.has_meta("eyes"):
						var eyes:=ShaderMaterial.new()
						eyes.shader=preload("res://art/living_eye.gdshader")
						eyes.set_shader_parameter("stern",style in [3,4])
						pawn.set_meta("eyes",eyes)
					mesh.set_surface_override_material(i,pawn.get_meta("eyes"))
					continue

				if library.has(material_key):
					mesh.set_surface_override_material(i,library[material_key])
					continue
				if source.resource_name=="Hand":
					var hands:=ShaderMaterial.new()
					hands.shader=preload("res://art/hand_color.gdshader")
					library[material_key]=hands
					mesh.set_surface_override_material(i,hands)
			if style in [1,2,3,4,5,6,7,8] and source and source.albedo_texture:
				var cloth:=ShaderMaterial.new()
				cloth.shader=preload("res://art/dyed_weave.gdshader")
				cloth.set_shader_parameter("base_tex",source.albedo_texture)
				cloth.set_shader_parameter("bump",source.normal_texture)
				cloth.set_shader_parameter("orm",source.roughness_texture if source.roughness_texture else source.metallic_texture)
				cloth.set_shader_parameter("role",style)
				cloth.set_shader_parameter("period",era)
				library[material_key]=cloth
				mesh.set_surface_override_material(i,cloth)
			if style==0 and source and source.albedo_texture:
				var silk := ShaderMaterial.new()
				silk.shader=preload("res://art/jade_silk.gdshader")
				silk.set_shader_parameter("fabric",source.albedo_texture)
				silk.set_shader_parameter("weave",source.normal_texture)
				library[material_key]=silk
				mesh.set_surface_override_material(i,silk)
			if source and source.resource_name in ["Ridge","Raven","Piping","Brocade","Cord","Filigree","Damask","Bracer"]:
				var fabric:=source.duplicate() as StandardMaterial3D
				fabric.roughness=.77
				fabric.metallic=.04
				if source.resource_name=="Filigree":
					fabric.metallic=.51
					fabric.roughness=.47
				if source.resource_name in ["Ridge","Raven"]:
					fabric.roughness=.86
					if style==6:fabric.albedo_color=Color("44332c") if source.resource_name=="Ridge" else Color("2e2423")
					if style==8:fabric.albedo_color=Color("dfded7") if source.resource_name=="Ridge" else Color("aea699")
				if source.resource_name in ["Cord","Brocade","Bracer"] and style in [6,7,8]:
					fabric.albedo_color={6:Color("654929"),7:Color("396458"),8:Color("314355")}[style]
				mesh.set_surface_override_material(i,fabric)
			if source and source.resource_name.begins_with("DyedSilk"):
				var tuned := source.duplicate() as StandardMaterial3D
				tuned.albedo_color = palette
				mesh.set_surface_override_material(i, tuned)
	pawn.set_meta("animator", model.find_child("AnimationPlayer", true, false))
	var sk = model.find_children("*","Skeleton3D",true,false)[0]
	pawn.set_meta("skeleton", sk)
	pawn.set_meta("technique",preload("res://martial_pose.gd").new())
	actors.append(pawn)
	return pawn

func ground(point: Vector2) -> Vector3:
	var origin := camera.project_ray_origin(point)
	var vector := camera.project_ray_normal(point)
	return origin - vector * (origin.y / vector.y)

func pose(pawn: Node3D, point: Vector2, toward: Vector2, action: String, fraction: float, lift: float, size: float, clock: float, blade: int) -> void:
	var at := ground(point)
	var other := ground(toward)
	pawn.position = at + Vector3(0, lift, 0)
	pawn.scale = Vector3.ONE * size
	if other.distance_squared_to(at) > .001:
		var yaw:=atan2(other.x-at.x, other.z-at.z)
		var delta:=maxf(0.,clock-float(pawn.get_meta("turn_time",clock)))
		pawn.rotation.y=lerp_angle(pawn.rotation.y,yaw,1.-exp(-18.*delta)) if pawn.has_meta("turn_time") and pawn.get_meta("duel",false) else yaw
		pawn.set_meta("turn_time",clock)
	if pawn.has_meta("baked"):
		pawn.call("sample",action,fraction,clock)
		return
	if pawn.has_meta("cat"):
		pawn.call("move_beast",action,fraction,clock)
		return
	var anim: AnimationPlayer = pawn.get_meta("animator", null)
	if not anim:
		return
	var sk: Skeleton3D = pawn.get_meta("skeleton")
	var rig=pawn.get_meta("technique")
	rig.reset_pose()
	var stroke_key:String=pawn.get_meta("stroke","")
	var phase:float=pawn.get_meta("stroke_time",0.)
	var combo:float=pawn.get_meta("kick_time",-1.)
	var draw_sword := action=="thrust" and stroke_key.is_empty()

	# 周小舟（style 2）的 ready 手臂前伸太僵，改用自然 idle；少侠仍用 ready。
	if action == "idle" and pawn.get_meta("style",-1) == 0 and pawn.get_meta("duel",false):
		action = "ready"
	if not anim.has_animation(action):
		action = {"retreat":"run","thrust":"punch","finger":"palm"}.get(action,"idle")
	if pawn.get_meta("clip", "") != action:
		var last: Array[Transform3D] = []
		if pawn.has_meta("clip"):
			for i in sk.get_bone_count():
				last.append(sk.get_bone_pose(i))
		pawn.set_meta("last",last)
		pawn.set_meta("switch",clock if last.size()>0 else clock-.11)
		pawn.set_meta("clip", action)
		anim.play(action)
		anim.advance(0)
		anim.pause()
	anim.seek(anim.get_animation(action).length * clampf(fraction, 0, .9999), true)
	var a := smoothstep(0,.105,clock-float(pawn.get_meta("switch")))
	var last: Array = pawn.get_meta("last")
	if a<1.0 and last.size():
		for i in sk.get_bone_count():
			var previous: Transform3D = last[i]
			sk.set_bone_pose(i,previous.interpolate_with(sk.get_bone_pose(i),a))
	rig.bodies(pawn,stroke_key,phase,combo)
	if pawn.has_meta("spear"):
		var chest:Transform3D=rig.local*sk.get_bone_global_pose(sk.find_bone("Spine2"))
		var rel:Basis=chest.basis.orthonormalized()*sk.get_bone_global_rest(sk.find_bone("Spine2")).basis.orthonormalized().inverse()
		rig.mount(9,chest.origin+rel*Vector3(-.24,.166,-.179),rel*Vector3(.54,-.84,0).normalized(),stroke_key,phase)
		return
	secondary(pawn,action,fraction,clock)
	if pawn.has_meta("eyes"):
		var eyes:ShaderMaterial=pawn.get_meta("eyes")
		var time:=clock+float(pawn.get_meta("style"))*.416
		var beat:=fmod(time,4.91)
		var blink:=smoothstep(.0,.065,beat)*(1.-smoothstep(.083,.18,beat))
		if action=="down":blink=maxf(blink,smoothstep(.25,.71,fraction))
		eyes.set_shader_parameter("eyelid",blink)
		eyes.set_shader_parameter("gaze",.038*tanh(sin(2.16*time)*8.) if action in ["idle","ready"] else .0)
	if pawn.get_meta("articulated",false) and action in ["idle","run","retreat"]:
		var head:=sk.find_bone("Head")
		var parent:=sk.get_bone_parent(head)
		var rot:=sk.get_bone_global_pose(parent).basis.get_rotation_quaternion()
		var tilt:=Quaternion(Vector3.RIGHT,(-.22 if action=="idle" else -.09)*a)
		var q:=sk.get_bone_pose_rotation(head)
		sk.set_bone_pose_rotation(head,(rot.inverse()*tilt*rot*q).normalized())
	if pawn.get_meta("mounted",0)!=blade:
		for key in ["weapon","sheath"]:
			if pawn.has_meta(key):
				var old:Node3D=pawn.get_meta(key)
				old.hide()
				old.queue_free()
				pawn.remove_meta(key)
		pawn.set_meta("drawn",false)
		pawn.set_meta("mounted",blade)
	if blade:
		_equip(pawn,sk,blade,draw_sword,fraction)

# Timed by the same action clock as the base clip. Restore values on reuse and freeze on pause.
func secondary(pawn:Node3D,act:String,u:float,t:float)->void:
	if not pawn.has_meta("morph"):return
	var surface:MeshInstance3D=pawn.get_meta("morph")
	var amp:=0.0
	match act:
		"run","retreat":amp=sin(u*TAU)*.69
		"punch","breaker","palm","finger","thrust","heavy","kick","whirl":
			amp=sin((u-.06)*TAU)*sin(PI*u)*.84
		"hit":amp=-sin(PI*u)*.63
		"ready","idle":amp=.067*sin(t*2.51)
	var last:float=pawn.get_meta("motion_time",t)
	var dt:=clampf(t-last,0.,.08)
	pawn.set_meta("motion_time",t)
	# Two damped followers. Short substeps keep them stable at accelerated game speed.
	var state:Vector4=pawn.get_meta("drag",Vector4.ZERO)
	var n:=maxi(1,ceili(dt*120.0))
	for k in n:
		var h:=dt/n
		state.y+=(269.*(amp-state.x)-22.*state.y)*h
		state.x+=state.y*h
		state.w+=(156.*(amp-state.z)-13.*state.w)*h
		state.z+=state.w*h
	pawn.set_meta("drag",state)
	var voice:float=pawn.get_meta("voice",0.)
	var expression:=.38*voice
	if act=="hit":expression=-sin(u*PI)
	elif act in ["heavy","punch","breaker","thrust","palm"]:expression=-.73*sin(u*PI)
	surface.set_blend_shape_value(0,voice)
	surface.set_blend_shape_value(1,expression)
	surface.set_blend_shape_value(2,clampf(state.x,-1.,1.))
	surface.set_blend_shape_value(3,clampf(state.z,-1.,1.))


func _joint(sk: Skeleton3D, first: String, second: String) -> Vector3:
	var id := sk.find_bone(first)
	if id<0:id=sk.find_bone(second)
	return sk.global_transform * sk.get_bone_global_pose(id).origin

func _hand(pawn: Node3D) -> Vector3:
	var sk: Skeleton3D = pawn.get_meta("skeleton")
	var pt := _joint(sk,"RightHand","Hand.R")
	if sk.find_bone("RightHandMiddle1")>=0:
		return pt.lerp(_joint(sk,"RightHandMiddle1","Hand.R"),.75)
	return pt

func contact(pawn: Node3D) -> Vector2:
	if pawn.has_meta("baked"):return camera.unproject_position(pawn.global_position)+pawn.get("tip")*pawn.scale.x
	if pawn.has_meta("cat"):return camera.unproject_position(pawn.global_position)+pawn.get("tip")*pawn.scale.x
	if pawn.has_meta("spear"):
		return camera.unproject_position(_joint(pawn.get_meta("skeleton"),"SpearPoint","RightHand"))
	if pawn.get_meta("drawn",false):
		var item: Node3D = pawn.get_meta("weapon")
		return camera.unproject_position(item.to_global(Vector3(-.156 if pawn.get_meta("mounted")==3 else 0.,float(item.get_meta("tip")),0)))
	return camera.unproject_position(_hand(pawn))

# All equipment is a child of the actor. Local Y points toward the tip.
func _piece(parent: Node3D, shape: PrimitiveMesh, center: Vector3, color: Color, shine := false) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = .29
	mat.metallic = .31
	if shine:
		mat.emission_enabled=true
		mat.emission=color
		mat.emission_energy_multiplier=.68
	node.mesh=shape
	node.material_override=mat
	node.position=center
	parent.add_child(node)
	return node

func _rod(parent: Node3D, y: float, h: float, bottom: float, top: float, color: Color, shine := false) -> MeshInstance3D:
	var part := CylinderMesh.new()
	part.radial_segments=8
	part.height=h
	part.bottom_radius=bottom
	part.top_radius=top
	return _piece(parent,part,Vector3(0,y,0),color,shine)

func _ornament(parent: Node3D, num: int) -> Node3D:
	var sword := Node3D.new()
	parent.add_child(sword)
	if num==4:
		_rod(sword,.28,1.88,.031,.026,Color("805132"))
		for h in [-.62,-.53,-.21,.17,1.09,1.18]:
			_rod(sword,h,.038,.033,.033,Color("c19453"))
		_rod(sword,-.02,.32,.032,.032,Color("392824"))
		sword.set_meta("tip",1.22)
		return sword
	if num==3:
		_rod(sword,-.015,.37,.032,.029,Color("3f2620"))
		_rod(sword,-.19,.05,.032,.052,Color("cb9651"))
		_rod(sword,.16,.053,.099,.082,Color("c18c4b"))
		for i in 10:_rod(sword,-.166+.032*i,.008,.033,.033,Color("8b5937"))
		_rod(sword,.185,.039,.048,.045,Color("b99357")).scale.z=.62
		Kit.make(sword,false)
		sword.set_meta("tip",1.02)
		return sword
	var hue := Color("77efee") if num==1 else Color("ff9956")
	var gold := Color("edba62")
	var l := .73 if num==1 else .69
	
	_rod(sword,0,.31,.026,.025,Color("241c27"))
	for i in 6:_rod(sword,-.125+i*.046,.009,.028,.028,gold)
	_rod(sword,-.16,.064,.024,.045,hue,true)
	for sign_ in [-1,1]:
		var wing := BoxMesh.new()
		wing.size=Vector3(.148,.032,.048)
		var node := _piece(sword,wing,Vector3(.063*sign_,.145,0),gold)
		node.rotation.z=sign_*(.31 if num==1 else -.37)
	_rod(sword,.15,.064,.065,.043,gold)
	Kit.make(sword,false,num)
	sword.set_meta("tip",.305+l)
	return sword

func _equip(pawn: Node3D, sk: Skeleton3D, num: int, drawn: bool, f: float) -> void:
	if not pawn.has_meta("weapon"):
		pawn.set_meta("weapon",_ornament(pawn,num))
		var sheath:=Node3D.new()
		pawn.add_child(sheath)
		
		if num==4:
			_rod(sheath,.468,.608,.021,.021,Color("40291c"))
			for dist in [.246,.71]:
				_rod(sheath,dist,.065,.043,.043,Color("63371f"))
				_rod(sheath,dist+.023,.014,.045,.045,Color("dcad66"))
		if num!=4:Kit.make(sheath,true,num)
		pawn.set_meta("sheath",sheath)
	var item: Node3D=pawn.get_meta("weapon")
	pawn.set_meta("drawn",drawn)
	var id := sk.find_bone("Spine2")
	if id<0:id=sk.find_bone("Chest")
	var chest := pawn.global_transform.affine_inverse()*sk.global_transform*sk.get_bone_global_pose(id)
	var rel := chest.basis.orthonormalized()*sk.get_bone_global_rest(id).basis.orthonormalized().inverse()
	var sheath: Node3D = pawn.get_meta("sheath")
	sheath.visible=true
	var origin:=Vector3(-.258,.177,-.245) if num>=3 else Vector3(-.258,.18,-.236)
	sheath.position = chest.origin+rel*origin
	var back := (rel*Vector3(.54,-.84,0)).normalized()
	if pawn.get_meta("style",-1)==2:
		# Fit the young companion's shorter back, independent of hand/equipment state.
		origin=Vector3(-.24,.157,-.238)
		sheath.position = chest.origin+rel*origin
		back = (rel*Vector3(.56,-.84,.012)).normalized()
	var across := back.cross(rel*Vector3.BACK).normalized()
	sheath.basis = Basis(across,back,across.cross(back))
	if not sheath.has_meta("straps"):
		Kit.harness(sheath,origin,rel.transposed()*sheath.basis,num)
		sheath.set_meta("straps",true)
	var young := int(pawn.get_meta("style",-1))==2
	if young:sheath.scale=Vector3(.72,.84,.77)
	var rig=pawn.get_meta("technique")
	if pawn.get_meta("duel",false):
		rig.mount(num,sheath.position,back,pawn.get_meta("stroke",""),pawn.get_meta("stroke_time",0.))
	elif drawn:
		var axis:=Vector3(.02,.66*(1.-sin(PI*f)),1.).normalized()
		var side:=axis.cross(Vector3.UP).normalized()
		item.transform=Transform3D(Basis(side,axis,side.cross(axis)),pawn.to_local(_hand(pawn)))
	else:
		item.transform=sheath.transform

func striking_point(pawn:Node3D,act:String)->Vector2:
	if pawn.has_meta("cat"):return camera.unproject_position(pawn.global_position)+pawn.get("tip")*pawn.scale.x
	if pawn.has_meta("baked"):return contact(pawn)
	if pawn.get_meta("kick_time",-1.)>-.226:
		return camera.unproject_position(pawn.to_global(pawn.get_meta("technique").foot_point))
	if act in ["kick","whirl"] and not pawn.has_meta("spear"):
		var sk:Skeleton3D=pawn.get_meta("skeleton")
		if sk.find_bone("RightFoot")>=0 and sk.find_bone("LeftFoot")>=0:
			var a:=_joint(sk,"RightToeBase","RightFoot")
			var b:=_joint(sk,"LeftToeBase","LeftFoot")
			return camera.unproject_position(a if a.y>b.y else b)
	return contact(pawn)
