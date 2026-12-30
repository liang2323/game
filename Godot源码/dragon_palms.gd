extends RefCounted

# The base clip keeps feet planted. Solve both arms in actor space after its leg and hip motion.
var sk: Skeleton3D
var local: Transform3D
var weight: float
var palms: Array[Vector2]=[]
var chest: Vector2
var original={}
func restore():
	if is_instance_valid(sk):
		for i in original:sk.set_bone_pose_rotation(i,original[i])
	original.clear()

func joint(i:int)->Vector3:
	return local*sk.get_bone_global_pose(i).origin

func turn(i:int,rotation:Basis):
	if weight<=0.:return
	if not original.has(i):original[i]=sk.get_bone_pose_rotation(i)
	var parent=sk.get_bone_parent(i)
	var space=sk.get_bone_global_pose(parent).basis.orthonormalized()
	var axes=local.basis.orthonormalized()
	var rot=Basis(Quaternion.IDENTITY.slerp(rotation.get_rotation_quaternion(),weight))
	var offset=space.transposed()*axes.transposed()*rot*axes*space
	sk.set_bone_pose_rotation(i,(offset.get_rotation_quaternion()*sk.get_bone_pose_rotation(i)).normalized())

func align(i:int,end:int,p:Vector3):
	var a=joint(i)
	turn(i,Basis(Quaternion(a.direction_to(joint(end)),a.direction_to(p))))

func frame(up:Vector3,across:Vector3)->Basis:
	var y=up.normalized()
	var z=across.cross(y).normalized()
	return Basis(y.cross(z),y,z)

func orient_limb(i:int,end:int,aim:Vector3,roll:Vector3):
	var rest=sk.get_bone_global_rest(i)
	var end_rest=sk.get_bone_global_rest(end)
	var axes=local.basis.orthonormalized()
	var bind=frame(axes*(end_rest.origin-rest.origin),Vector3.BACK)
	var posed=axes*sk.get_bone_global_pose(i).basis.orthonormalized()
	turn(i,frame(aim,roll)*bind.transposed()*axes*rest.basis.orthonormalized()*posed.transposed())

func pose(pawn:Node3D,cam:Camera3D,t:float):
	sk=pawn.get_meta("skeleton")
	local=pawn.global_transform.affine_inverse()*sk.global_transform
	palms.clear()
	weight=smoothstep(.0,.081,t)*(1.-smoothstep(.818,.977,t))
	var push=smoothstep(.575,.648,t)
	var gather=smoothstep(.486,.564,t)
	var wind=smoothstep(.085,.164,t)*(1.-gather)
	var revolve=clampf((t-.144)/.35,0.,1.)
	var a=TAU*(2.*revolve-.074*sin(revolve*TAU))
	var spine=sk.find_bone("Spine2")
	if spine<0 or sk.find_bone("LeftHandPinky1")<0:
		chest=cam.unproject_position(pawn.global_position+Vector3.UP*1.05)
		for side in ["Right","Left"]:
			var idx=sk.find_bone(side+"Hand")
			palms.append(cam.unproject_position(pawn.to_global(joint(idx))) if idx>=0 else chest+Vector2(-48,0))
		return
	var yaw=.13*wind*sin(a+.42)-.12*gather-.19*push
	turn(spine,Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,.085*sin(a-.48)*wind-.105*gather+.165*push))
	turn(sk.find_bone("Neck"),Basis(Vector3.UP,-yaw*.85))
	var center=joint(spine)
	chest=cam.unproject_position(pawn.to_global(center))
	for side in ["Right","Left"]:
		var sign_side=1. if side=="Right" else -1.
		var arm=sk.find_bone(side+"Arm")
		var fore=sk.find_bone(side+"ForeArm")
		var wrist=sk.find_bone(side+"Hand")
		var shoulder=joint(arm)
		var l1=shoulder.distance_to(joint(fore))
		var l2=joint(fore).distance_to(joint(wrist))
		var reach=l1+l2
		# Hold the sphere with opposing palms. Trace circles around a shared center,
		# keeping upper and lower wrists in their own half of the orbit.
		var gap=.29+.105*wind*cos(a)-.052*gather
		var spread=.345+.045*sin(a)*wind-.075*gather
		var height=-.14+sign_side*gap+wind*.064*sin(a)-.045*gather
		var forward=.786-.095*wind-.192*gather+.20*sin(a)*wind*sign_side
		var goal=center+reach*Vector3(-sign_side*spread,height,forward)
		var extension=shoulder+reach*Vector3(.15*sign_side,-.06+.175*sign_side,1.)
		goal=goal.lerp(extension,push)
		var axis=shoulder.direction_to(goal)
		var dist=clampf(shoulder.distance_to(goal),absf(l1-l2)+.01,reach*.987)
		var pole=Vector3(-sign_side*lerpf(1.68,.62,push),-.79,-.21)
		var x=(l1*l1-l2*l2+dist*dist)/(2.*dist)
		var bend=sqrt(maxf(.0,l1*l1-x*x))
		var elbow=shoulder+axis*x+pole.slide(axis).normalized()*bend
		orient_limb(arm,fore,elbow-shoulder,-pole)
		var middle=sk.find_bone(side+"HandMiddle1")
		# Index-to-little-finger cross wrist-to-knuckle is the right palm normal.
		var inward=Vector3.RIGHT*sign_side
		var tilt=wind*(.33*sin(a)+.10*sin(a*2.))
		var hold=Basis(Vector3.RIGHT,tilt)*frame(inward+Vector3(0.,-.005*sign_side,.095),Vector3.FORWARD*sign_side)
		var press=frame(Vector3(.12*sign_side,1.,.08),inward)
		var flip=smoothstep(.548,.63,t)
		var desired=hold.slerp(press,flip)
		# Roll the cuff with the palm via an explicit rest-frame mapping.
		var fore_axis=joint(fore).direction_to(shoulder+axis*dist)
		var roll=Quaternion(desired.y,fore_axis)*desired.x
		orient_limb(fore,wrist,fore_axis,roll)
		var across=joint(sk.find_bone(side+"HandIndex1"))-joint(sk.find_bone(side+"HandPinky1"))
		var before=frame(joint(middle)-joint(wrist),across)
		turn(wrist,desired*before.transposed())
		# Extend the phalanges without flattening the small natural curve of the fingers.
		var digits=["Index","Middle","Ring","Pinky"]
		for k in digits.size():
			var digit=sk.find_bone(side+"Hand"+digits[k]+"1")
			if digit<0:continue
			for j in 2:
				var v=desired.y+desired.x*(.055-.039*k)+desired.z*sign_side*(.14+.105*j+.024*k-.12*flip)
				align(digit+j,digit+j+1,joint(digit+j)+v)
		var pt=joint(wrist).lerp(joint(middle),.52)
		palms.append(cam.unproject_position(pawn.to_global(pt)))

