extends RefCounted

# Positive local X is the sharpened side on every section. Local Y runs up the tang.
static func section(t:float,jacket:bool,side:float,num:=3)->Array[Vector3]:
	if num in [1,2]:
		var reach:=.855 if num==1 else .815
		var ay:=.18+t*(reach+(.018 if jacket else 0.))
		var size:=.037 if num==1 else .044
		if jacket:
			var r:=size+.012
			return [Vector3(-r,ay,0),Vector3(-r,ay,.02*side),Vector3(-r*.57,ay,.029*side),Vector3(r*.57,ay,.029*side),Vector3(r,ay,.02*side),Vector3(r,ay,0)]
		var width:=size*(1.-.29*t)*maxf(.001,1.-smoothstep(.837,1.,t))
		var ridge:=width*.33
		return [Vector3(-width,ay,0),Vector3(-width*.68,ay,ridge*.52),Vector3(-width*.1,ay,ridge),Vector3(width*.1,ay,ridge),Vector3(width*.68,ay,ridge*.52),Vector3(width,ay,0),Vector3(width*.68,ay,-ridge*.52),Vector3(width*.1,ay,-ridge),Vector3(-width*.1,ay,-ridge),Vector3(-width*.68,ay,-ridge*.52)]
	var y:=.184+t*(.862 if jacket else .836)
	var curve:float=-.112*t*t*t
	var half:=.037+.012*t
	var back:=curve-half
	var edge:float
	if jacket:
		return [Vector3(back-.012,y,0.),Vector3(back-.012,y,side*.026),Vector3(curve-.035,y,side*.033),Vector3(curve+.035,y,side*.033),Vector3(curve+half+.012,y,side*.019),Vector3(curve+half+.012,y,0.)]
	var w:=lerpf(half*2.,.001,smoothstep(.79,1.,t))
	edge=back+w
	var z:=.012*(1.-.95*smoothstep(.90,1.,t))
	return [Vector3(back,y,-z),Vector3(back,y,z),Vector3(back+w*.16,y,z*1.04),Vector3(back+w*.63,y,z*.79),Vector3(edge,y,0),Vector3(back+w*.63,y,-z*.79),Vector3(back+w*.16,y,-z*1.04)]

static func face(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color):
	var normal:=(c-a).cross(b-a).normalized()
	st.set_color(col)
	st.set_normal(normal)
	for v in [a,c,b,a,d,c]:st.add_vertex(v)

static func make(parent:Node3D,jacket:bool,num:=3):
	if jacket:
		var lid:=Node3D.new()
		lid.name="SideFlap"
		parent.add_child(lid)
		shell(lid,true,-1.,num)
	shell(parent,jacket,1.,num)

static func shell(parent:Node3D,jacket:bool,side:float,num:int):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steel:=[Color("414c50"),Color("485359"),Color("8a9b9c"),Color("f4f5e7"),Color("f4f5e7"),Color("8a9b9c"),Color("485359")]
	if num in [1,2]:
		var spine:=Color("59aba7" if num==1 else "d29a48")
		var edge:=Color("fffcef")
		var steel_a:=Color("79909c")
		var steel_b:=Color("bbced3")
		steel=[edge,steel_a,spine,steel_b,edge,edge,steel_a,spine,steel_b,edge]
	var prev:=section(0.,jacket,side,num)
	for i in 48:
		var cur:=section((i+1.)/48.,jacket,side,num)
		for j in range(cur.size()-1 if jacket else cur.size()):
			var k:=(j+1)%cur.size()
			var tint:Color=Color("14393e" if num==1 else "763627") if jacket else steel[j]
			if jacket and i in [0,1,6,7,8,34,35,36,46,47]:tint=Color("c6954b")
			if jacket and side<0.:
				face(st,prev[k],cur[k],cur[j],prev[j],tint)
			else:
				face(st,prev[j],cur[j],cur[k],prev[k],tint)
		prev=cur
	if jacket:
		for j in range(1,prev.size()-1):
			face(st,prev[0],prev[j],prev[j+1],prev[0],Color("ad7940"))
	var mesh:=MeshInstance3D.new()
	mesh.name="Lacquer" if jacket else "Edge"
	mesh.mesh=st.commit()
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.metallic=.32 if jacket else .46
	mat.roughness=.48 if jacket else .27
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mesh.material_override=mat
	parent.add_child(mesh)

# The closed strap rides with the upper torso. The two attachment loops ride with the sheath.
static func cord(parent:Node3D,a:Vector3,b:Vector3,r:float,color:Color):
	var link:=MeshInstance3D.new()
	var shape:=CylinderMesh.new()
	shape.height=a.distance_to(b)+r*.63
	shape.radial_segments=8
	shape.top_radius=r
	shape.bottom_radius=r
	link.mesh=shape
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.roughness=.85
	link.material_override=mat
	link.transform=Transform3D(Basis(Quaternion(Vector3.UP,a.direction_to(b))),(a+b)*.5)
	parent.add_child(link)

static func harness(sheath:Node3D,base:Vector3,axes:Basis,num:int):
	var amber:=Color("c99c5a")
	var leather:=Color("754427")
	var points:=[Vector3(-.16,.035,-.20),Vector3(-.143,.118,-.13),Vector3(-.134,.122,-.02),
		Vector3(-.131,.088,.089),Vector3(-.108,.01,.176),Vector3(-.04,-.098,.192),
		Vector3(.055,-.212,.182),Vector3(.164,-.324,.135),Vector3(.202,-.35,.032),
		Vector3(.186,-.355,-.087),Vector3(.13,-.357,-.175)]
	var knots:Array[Vector3]=[]
	for p in points:knots.append(axes.transposed()*(p-base))
	if num in [1,2] and base.y<.17:
		for i in knots.size():knots[i]/=Vector3(.72,.84,.77)
	knots[0]=Vector3(0,.308,-.018)
	knots[-1]=Vector3(-.036 if num==3 else 0.,.814,-.021)
	for i in knots.size()-1:
		cord(sheath,knots[i],knots[i+1],.021,leather)
		var off:=axes.transposed()*Vector3(.017,.009,.002)
		cord(sheath,knots[i]+off,knots[i+1]+off,.0065,amber)
	for p in [knots[0],knots[-1]]:
		for offset in [-.021,.021]:
			var a:=Vector3(p.x,p.y+offset,0.)
			for j in 12:
				var w:=.070 if num==3 else (.044 if num==4 else .060)
				var u:=TAU*j/12.
				var v:=TAU*(j+1)/12.
				var anchor:Node3D=sheath.get_node("SideFlap") if num!=4 and j>=6 else sheath
				cord(anchor,a+Vector3(w*cos(u),0.,.040*sin(u)),a+Vector3(w*cos(v),0.,.040*sin(v)),.007,amber)

	if num!=4:
		for p in [knots[0],knots[-1]]:
			var socket:=Vector3(p.x-.074,p.y,.007)
			cord(sheath,socket,socket+Vector3(0.,0.,-.04),.012,amber)
			var slider:=Node3D.new()
			slider.name="Latch"+str(0 if p.y<.5 else 1)
			sheath.add_child(slider)
			cord(slider,socket,socket+Vector3(0.,0.,-.034),.007,amber)

