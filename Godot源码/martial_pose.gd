extends "res://dragon_palms.gd"
# Per-actor pose pass. All targets share the actor's space (+Z forward).
const WEAPONS=["slice","rise","jian","chop","cut","draw","jab","smash","swing","pierce","sweep","lift"]
const UNARMED=["palm","wave","break","fist","boxing","heavy"]
var saved_positions={}
var pawn:Node3D
var reach_error:=0.
var grip_count:=0
var foot_point:=Vector3.ZERO

func reset_pose():
	restore()
	if is_instance_valid(sk):
		for idx in saved_positions:sk.set_bone_pose_position(idx,saved_positions[idx])
	saved_positions.clear()
	reach_error=0.
	grip_count=0

func bone(name:String)->int:
	return sk.find_bone(name)

func at(name:String)->Vector3:
	return joint(bone(name))

func move_origin(idx:int,p:Vector3):
	saved_positions[idx]=sk.get_bone_pose_position(idx)
	var parent:=sk.get_bone_parent(idx)
	var tr:=local
	if parent>=0:tr=tr*sk.get_bone_global_pose(parent)
	sk.set_bone_pose_position(idx,tr.affine_inverse()*p)

func roll_bone(name:String,rot:Basis):
	var idx:=bone(name)
	if idx>=0:turn(idx,rot)

func span(a:float,b:float,c:float,d:float,t:float)->float:
	return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func bodies(node:Node3D,key:String,t:float,combo:float):
	pawn=node
	sk=node.get_meta("skeleton")
	local=node.global_transform.affine_inverse()*sk.global_transform
	weight=1.
	if bone("Spine2")<0:return
	if combo>-.226:
		flying(combo)
	elif key in UNARMED and not node.has_meta("spear"):
		boxing(key,t)
	elif key in WEAPONS:
		drive(key,t)
	if combo<=-.226 and node.has_meta("ground_travel") and not node.has_meta("spear"):
		stride(node.get_meta("ground_travel"),t,key)

# Work in actor space, preserving the hand and weapon constraints above.
func stride(progress:float,t:float,key:String):
	if progress<=.001 or progress>=.999 or bone("RightFoot")<0 or bone("LeftFoot")<0:return
	# During a bound both feet leave the ground together, then unfold for landing.
	if key in HEAVY and t<.6:return
	var back:=t>.6
	var amount:=span(.664,.744,.843,.935,t) if back else span(.103,.185,.292,.39,t)
	if amount<=0.:return
	var axes:=local.basis.orthonormalized()
	weight=1.
	for i in 2:
		var side:String=["Left","Right"][i]
		var foot:=bone(side+"Foot")
		var ahead:bool=(i==0)!=back
		var target:=joint(foot)
		var folded:=at(side+"UpLeg")+Vector3(.096 if i==0 else -.096,-.53 if ahead else -.65,.345 if ahead else -.33)
		var before:=sk.get_bone_global_pose(foot).basis.orthonormalized()
		leg(side,target.lerp(folded,amount),Vector3(.28 if i==0 else -.28,.3,1))
		var after:=sk.get_bone_global_pose(foot).basis.orthonormalized()
		turn(foot,Basis(Vector3.RIGHT,(.21 if ahead else .49)*amount)*axes*before*after.transposed()*axes.transposed())

# Transfer the weight through hips and spine, with the planted ankle endpoints retained.
func drive(key:String,t:float):
	if key in HEAVY:
		overhead(key,t)
		return
	var load:=span(.23,.365,.367,.48,t)
	var finish:=span(.48,.596,.62,.758,t)
	var hit:=span(.355,.48,.49,.67,t)
	var level:=key in ["cut","swing","slice","sweep"]
	var chop:=key in ["chop","smash"]
	var high:=key in ["rise","draw","lift"]
	var yaw:=(-.98*load+.68*finish) if level else (-.35*load+.28*finish)
	if key=="sweep":yaw*=.55
	if key=="swing":
		yaw=-1.11*load-.72*hit+.21*finish
	elif key=="jab":yaw-=.79*hit+.32*load
	if key in ["chop","draw","cut"]:yaw-=.38*hit
	if high:yaw=.36*load-.36*finish
	var tilt:=(-.28*load+.32*finish) if chop else (.16*load-.19*finish if high else .055*hit)
	if key in ["sweep","lift","pierce"]:tilt*=.45
	pivot(yaw,tilt,(-.08*load+.025*hit) if not chop else (.035*load-.065*finish))

func hip_turn(angle:float):
	var idx:=bone("Hips")
	if not original.has(idx):original[idx]=sk.get_bone_pose_rotation(idx)
	var axes:=local.basis.orthonormalized()
	var offset:=axes.transposed()*Basis(Vector3.UP,angle)*axes
	sk.set_bone_pose_rotation(idx,(offset.get_rotation_quaternion()*sk.get_bone_pose_rotation(idx)).normalized())

func pivot(yaw:float,tilt:float,drop:float):
	if absf(yaw)+absf(tilt)+absf(drop)<.0001:return
	var ankles=[at("RightFoot"),at("LeftFoot")]
	var hip:=bone("Hips")
	move_origin(hip,joint(hip)+Vector3.UP*drop)
	hip_turn(yaw*.42)
	roll_bone("Spine",Basis(Vector3.UP,yaw*.24)*Basis(Vector3.RIGHT,tilt*.46))
	roll_bone("Spine2",Basis(Vector3.UP,yaw*.34)*Basis(Vector3.RIGHT,tilt*.54))
	roll_bone("Neck",Basis(Vector3.UP,-yaw*.72)*Basis(Vector3.RIGHT,-tilt*.7))
	for i in 2:
		var side:String=["Right","Left"][i]
		var foot:=bone(side+"Foot")
		var prev:=sk.get_bone_global_pose(foot).basis.orthonormalized()
		leg(side,ankles[i],Vector3(-.46 if i==0 else .42,0,1))
		var curr:=sk.get_bone_global_pose(foot).basis.orthonormalized()
		var axes:=local.basis.orthonormalized()
		turn(foot,Basis(Vector3.UP,-yaw*.42)*axes*prev*curr.transposed()*axes.transposed())

func hinge(a:Vector3,b:Vector3,c:Vector3,goal:Vector3,pole:Vector3)->Array:
	var l:=a.distance_to(b)
	var r:=b.distance_to(c)
	var dir:=a.direction_to(goal)
	var dist:=clampf(a.distance_to(goal),absf(l-r)+.005,(l+r)*.996)
	var along:float=(l*l-r*r+dist*dist)/(2.*dist)
	var offset:=sqrt(maxf(.0,l*l-along*along))
	return [a+dir*along+pole.slide(dir).normalized()*offset,a+dir*dist]

func leg(side:String,goal:Vector3,pole:Vector3):
	var upper:=bone(side+"UpLeg")
	var lower:=bone(side+"Leg")
	var foot:=bone(side+"Foot")
	var points:=hinge(joint(upper),joint(lower),joint(foot),goal,pole)
	align(upper,lower,points[0])
	align(lower,foot,points[1])

func arm(side:String,goal:Vector3,hand:Basis,blend:float,closed:float,raised:=0.,grip:=false,hint:=Vector3.ZERO):
	if blend<.001:return
	var sign_s:=1. if side=="Right" else -1.
	var upper:=bone(side+"Arm")
	var lower:=bone(side+"ForeArm")
	var wrist:=bone(side+"Hand")
	var mid:=bone(side+"HandMiddle1")
	if mid<0:return
	var shoulder:=joint(upper)
	var pole:=Vector3(-sign_s*1.05,lerpf(-1.24,.62,raised),-.46)
	if hint.length_squared()>.001:pole=hint
	var points:=hinge(shoulder,joint(lower),joint(wrist),goal,pole)
	weight=blend
	orient_limb(upper,lower,points[0]-shoulder,-pole)
	var fore_axis:=joint(lower).direction_to(points[1])
	orient_limb(lower,wrist,fore_axis,Quaternion(hand.y,fore_axis)*hand.x)
	var across:=at(side+"HandIndex1")-at(side+"HandPinky1")
	var before:=frame(joint(mid)-joint(wrist),across)
	turn(wrist,hand*before.transposed())
	if grip and blend>.995:
		reach_error=maxf(reach_error,joint(wrist).distance_to(goal))
		grip_count+=1
	for finger in ["Index","Middle","Ring","Pinky"]:
		var base:String=side+"Hand"+finger
		for j in 2:
			var idx:=bone(base+str(j+1))
			var nxt:=bone(base+str(j+2))
			if idx<0 or nxt<0:continue
			var curl:=lerpf(.09+.12*j,(1.54 if grip else 1.76)+j*1.38,closed)
			var vec:=hand.y*cos(curl)+hand.z*sign_s*sin(curl)
			align(idx,nxt,joint(idx)+vec)
	var thumb:=bone(side+"HandThumb1")
	if thumb>=0 and closed>.01:
		var across_palm:=joint(mid)+hand.z*sign_s*(.066 if grip else .049)
		weight=closed*blend
		for j in 2:
			var index:=bone(side+"HandThumb"+str(j+1))
			var nxt:=bone(side+"HandThumb"+str(j+2))
			if index>=0 and nxt>=0:
				align(index,nxt,across_palm+hand.x*(.016-.021*j))
	weight=1.

func boxing(key:String,t:float):
	var palm:=key in ["wave","break","palm"]
	var two:=key=="break"
	var load:=span(.085,.317,.326,.476,t)
	var drive_w:=span(.324,.478,.516,.73,t)
	var w:=span(.03,.242,.705,.945,t)
	pivot(-.71*load+(.12 if two else .36)*drive_w,-.03*load+.085*drive_w,-.105*load-.038*drive_w)
	var chest_pos:=at("Spine2")
	for side in ["Right","Left"]:
		var s:=1. if side=="Right" else -1.
		var active:=s>0 or two
		var front:=drive_w if active else load
		var waist:=chest_pos+Vector3(-.227*s,-.227,-.052)
		var guard:=chest_pos+Vector3(.065,-.032,.287)
		var target:=at(side+"Arm")+Vector3(.10*s if not two else .05*s,-.042 if palm else -.012,.475)
		var goal:=waist.lerp(target if active else guard,front)
		var ready:=frame(Vector3.BACK,Vector3.LEFT*s)
		var press:=frame(Vector3(.075*s,1.,.13),Vector3.RIGHT*s)
		var knuckles:=frame(Vector3.BACK,Vector3.RIGHT*s)
		var hand:=ready.slerp((press if palm or not active else knuckles),front)
		arm(side,goal,hand,w,1.-front if palm or not active else 1.)

func flying(sec:float):
	# Two pairs of scissor kicks. Recoil one knee while extending the other.
	var blend:=span(-.22,-.064,.72,.92,sec)
	if blend<.001:return
	var flight:=clampf((sec+.115)/.895,0.,1.)
	var lift:=.26*4.*flight*(1.-flight)
	var alt:=cos(PI*sec/.22)
	var h:=bone("Hips")
	move_origin(h,joint(h)+Vector3(.052*alt,lift-.043,0.)*blend)
	hip_turn(.295*alt*blend)
	roll_bone("Spine",Basis(Vector3.RIGHT,-.37*blend)*Basis(Vector3.UP,-.51*alt*blend))
	roll_bone("Neck",Basis(Vector3.RIGHT,.21*blend))
	for i in 2:
		var s:=1. if i==0 else -1.
		var side:String=["Right","Left"][i]
		var extension:float=pow(maxf(0.,(.5+.5*s*alt)),1.45)
		var height:=.98+.106*sin(sec*8.)+.10*sec
		var knee:=at(side+"UpLeg")
		var tucked:=knee+Vector3(-.08*s,-.52,.038)
		var end:=Vector3(-s*.067,height,.798)
		var target:=tucked.lerp(end,extension)
		leg(side,at(side+"Foot").lerp(target,blend),Vector3(-.26*s,1.,.84))
		var toe:=bone(side+"ToeBase")
		var foot:=bone(side+"Foot")
		if toe>=0:
			weight=blend
			align(foot,toe,joint(foot)+Vector3(-.12*s,-.5+extension*.87,1.))
			weight=1.
			if alt*s>=0:foot_point=joint(toe)
		var guard:=at("Spine2")+Vector3(-.215*s,-.135+.1*extension,.21+.11*(1.-extension))
		arm(side,guard,frame(Vector3.UP,Vector3.RIGHT*s),blend,.17)

# Position the rigid weapon first. Both hand frames are calculated from this same line.
func grip_frame(axis:Vector3,side:float,over:float)->Basis:
	var normal:Vector3=Quaternion(Vector3.BACK,axis)*Vector3.RIGHT
	var roll:=Basis(axis,over*side)*normal
	return frame(roll.cross(axis),axis)

func wrist_offset(hand:Basis,s:float)->Vector3:
	return hand.y*.138+hand.z*(s*.047)

func within(shoulder:String,target:Vector3)->Vector3:
	var base:=at(shoulder+"Arm")
	var fore:=at(shoulder+"ForeArm")
	var len_arm:=base.distance_to(fore)+fore.distance_to(at(shoulder+"Hand"))
	return base+(target-base).limit_length(len_arm*.993)

# Resolve both ends, including the counterweight behind the rear hand.
func clear_weapon(pt:Vector3,axis:Vector3,tail:float,tip:float,body:Array)->Vector3:
	for z in body:
		var pair:=Geometry3D.get_closest_points_between_segments(pt-axis*tail,pt+axis*tip,z[0],z[1])
		var diff:=pair[0]-pair[1]
		var padding:float=z[2]+.059
		if diff.length_squared()<padding*padding:
			pt+=diff.normalized()*(padding-diff.length())
	pt.y=maxf(pt.y,.082+maxf(axis.y*tail,-axis.y*tip))
	return pt

func mount(num:int,back_point:Vector3,back_axis:Vector3,key:String,t:float):
	if num in [3,4]:
		pole_or_saber(num,back_point,back_axis,key,t)
		return
	var spear:=num==9
	var on:=key in WEAPONS
	var young:bool=pawn.get_meta("style")==2
	var sc:=Vector3(.72,.84,.77) if young else Vector3.ONE
	var item:Node3D=null if spear else pawn.get_meta("weapon")
	var center:=at("Spine2")
	var axis:=back_axis
	var right_pt:=back_point
	var early:=minf(t,1.-t) if on else 0.
	var free:=smoothstep(.14,.30,early)
	var wind:=span(.265,.362,.378,.48,t) if on else .0
	var hit:=span(.366,.48,.489,.622,t) if on else .0
	var past:=span(.48,.598,.605,.716,t) if on else .0
	var sweep:=key in ["slice","sweep"]
	var rise:=key in ["rise","lift"]
	var angle:=(-1.34*wind+1.25*past) if sweep else (-.069*wind+.48*past if rise else -.22*wind+.08*hit)
	var pitch:=.52-.46*wind-.51*hit-.42*past
	if rise:pitch=.52-(.89 if spear else 1.18)*wind-.46*hit+.59*past
	if sweep:pitch=.52-.46*wind-.48*hit-.41*past
	var active:=Basis(Vector3.UP,angle)*Basis(Vector3.RIGHT,-pitch)*Vector3.BACK
	var grip_w:=smoothstep(.006,.113,early)
	var hilt:=.148 if spear else .192*sc.y
	var length_:=1.962 if spear else float(item.get_meta("tip"))*sc.y
	var separation:=.0
	var hand_r:=Basis.IDENTITY
	var hand_l:=Basis.IDENTITY
	if spear:
		# The gate guard keeps a two-handed ready stance between attacks.
		var guard_w:=float(pawn.get_meta("guard_close",0.))
		var ready:=Vector3(.51,.58,.64).normalized().slerp(Vector3(.65,.75,-.116).normalized(),guard_w)
		var start:=Vector3(-.26,-.31,.333).lerp(Vector3(-.264,-.337,.311),guard_w)
		var pull:=Vector3(-.38,-.226,.25)
		if sweep:pull=Vector3(.026,-.254,.486)
		if rise:pull=Vector3(-.31,-.208,.371)
		if not rise and not sweep:pull=Vector3(-.388,-.192,.208)
		var finish:=Vector3(-.18,-.19,.39) if sweep else Vector3(-.168,.024,.35)
		var stance:=Vector3(-.275,-.227,.337).lerp(pull,wind).lerp(Vector3(-.19,-.18,.348),hit).lerp(finish,past)
		right_pt=center+start.lerp(stance,free)
		axis=ready.slerp(active,free).normalized()
		separation=.394-.139*hit-.115*wind-.044*past
		grip_w=1.
	elif on:
		var pull:=Vector3(-.346,-.105,.324) if sweep else Vector3(-.40,-.148,.249)
		if rise:pull=Vector3(-.335,-.191,.297)
		var follow:=Vector3(.288,-.139,.352) if sweep else Vector3(.108,.188,.353)
		if not rise and not sweep:follow=Vector3(-.265,-.136,.351)
		var stance:=center+Vector3(-.325,-.135,.328).lerp(pull,wind).lerp(Vector3(0.,-.03,.50),hit).lerp(follow,past)
		var out:=smoothstep(.204,.314,early)
		var back_clear:=smoothstep(.159,.231,early)
		var sh:Node3D=pawn.get_meta("sheath")
		var high:=back_point-back_axis*.234*smoothstep(.108,.179,early)-sh.basis.z*.039*smoothstep(.10,.143,early)
		var side:=center+Vector3(-.512,.308,-.083)
		right_pt=high.lerp(side,back_clear).lerp(stance,out)
		axis=back_axis.slerp(Vector3(-.84,-.43,-.33).normalized(),back_clear).slerp(active,out).normalized()
	if on or spear:
		hand_r=grip_frame(axis,1.,.18*free)
		hand_l=grip_frame(axis,-1.,-.25)
		var off_r:=wrist_offset(hand_r,1.)
		var off_l:=wrist_offset(hand_l,-1.)
		if spear:
			off_r=hand_r.y*.094+hand_r.z*.027
			off_l=hand_l.y*.094-hand_l.z*.027
		var split:=axis*separation
		var body:=zones()
		var adjust:=1. if spear else smoothstep(.149,.196,early)
		var start:=right_pt
		for j in 9:
			if spear:right_pt=within("Left",right_pt+split-off_l)+off_l-split
			right_pt=within("Right",right_pt-off_r)+off_r
			right_pt=clear_weapon(right_pt,axis,hilt,length_,body)
		right_pt=start.lerp(right_pt,adjust)
		arm("Right",right_pt-off_r,hand_r,grip_w,grip_w,.0 if spear else 1.-free,true)
		if spear:
			arm("Left",right_pt+split-off_l,hand_l,1.,1.,0.,true)
		else:
			var counter:=center+Vector3(.247+.072*wind,-.154+.19*wind,.07+.18*wind)
			arm("Left",counter,frame(Vector3(.09,.83,.42),Vector3.LEFT),grip_w,.16)
	if spear:
		var idx:=bone("Spear")
		var base_pose:=local*sk.get_bone_global_pose(idx)
		var orientation:=Basis(Quaternion(base_pose.basis.y.normalized(),axis))*base_pose.basis
		original[idx]=sk.get_bone_pose_rotation(idx)
		saved_positions[idx]=sk.get_bone_pose_position(idx)
		sk.set_bone_global_pose(idx,local.affine_inverse()*Transform3D(orientation,right_pt))
	else:
		var sheath:Node3D=pawn.get_meta("sheath")
		var opening:=span(.084,.144,.232,.291,early)
		sheath.get_node("SideFlap").position.z=-.08*opening
		for latch in ["Latch0","Latch1"]:
			sheath.get_node(latch).scale.z=1.+2.1*opening
		var resting:=sheath.basis.x.slide(axis).normalized()
		var edge_dir:=Vector3.RIGHT if sweep else Vector3.DOWN
		var edge:=edge_dir.slide(axis).normalized()
		var across:=Basis(axis,resting.signed_angle_to(edge,axis)*free)*resting
		item.transform=Transform3D(Basis(across,axis,across.cross(axis)).scaled_local(sc),right_pt)
	pawn.set_meta("drawn",on and free>.5)

# Side release ties let the long weapons clear the right shoulder without telescoping.
const HEAVY=["smash","chop"]
static func advance(key:String,t:float)->float:
	var heavy:=key in HEAVY
	var out:=smoothstep(.164,.496,t) if heavy else smoothstep(.095,.396,t)
	return out-smoothstep(.66,.937,t)

static func elevation(key:String,t:float)->float:
	var back:=t>.6
	var heavy:=key in HEAVY
	var u:=clampf((t-.66)/.277,0.,1.) if back else clampf((t-(.164 if heavy else .095))/(.35 if heavy else .301),0.,1.)
	var high:=.78 if back else (1.29 if heavy else (.66 if key in WEAPONS else .35))
	return high*4.*u*(1.-u)

func overhead(key:String,t:float):
	var crouch:=span(.038,.116,.141,.21,t)
	var jump:=span(.16,.254,.404,.519,t)
	var land:=span(.493,.558,.582,.72,t)
	var drive_w:=span(.39,.488,.538,.685,t)
	var turn_y:=(-.44 if key=="chop" else -.80)*drive_w-.34*jump
	pivot(turn_y,-.24*jump+.207*drive_w+.12*land,-.166*crouch-.102*land)
	if jump>.0:
		for side in ["Right","Left"]:
			var s:=1. if side=="Right" else -1.
			var foot:=bone(side+"Foot")
			var target:=at(side+"UpLeg")+Vector3(-.083*s,-.53 if s>0 else -.562,-.353 if s>0 else .35)
			leg(side,joint(foot).lerp(target,jump),Vector3(-.297*s,.61,1.))
			var toe:=bone(side+"ToeBase")
			if toe>=0:
				weight=jump
				align(foot,toe,joint(foot)+Vector3(-.19*s,-1.,.49 if s>0 else .93))
				weight=1.

# Segment capsules in actor space. Use the full rod including the portion behind the rear fist.
func zones()->Array:
	var waist:=at("Hips")
	var neck:=at("Neck")
	var out:=[
		[waist,at("Spine2"),.182],
		[at("Spine2"),neck,.16],
		[neck+Vector3.UP*.052,at("Head")+Vector3.UP*.072,.137]]
	for side in ["Right","Left"]:
		out.append([at(side+"UpLeg"),at(side+"Leg"),.109])
		out.append([at(side+"Leg"),at(side+"Foot"),.073])
	return out

# Offline fitted actor-space curves. Always sample by the battle clock, including on pause.
const GRIPS=preload("res://art/martial_grips.res")
func pole_or_saber(num:int,back_point:Vector3,back_axis:Vector3,key:String,t:float):
	var item:Node3D=pawn.get_meta("weapon")
	var staff:=num==4
	var parked:Vector3=-back_axis if staff else back_axis
	var origin:=back_point-parked*.55 if staff else back_point
	var sheath:Node3D=pawn.get_meta("sheath")
	var edge:=sheath.basis.x.normalized()
	var axis:=parked
	var u:=minf(t,1.-t)
	var move:=GRIPS.has_animation(key)
	# A back-mounted blade needs a side exit. The two cord loops split at the seam.
	if not staff:
		var opening:=span(.087,.142,.185,.242,u) if move else 0.
		sheath.get_node("SideFlap").position.z=-.076*opening
		for latch in ["Latch0","Latch1"]:
			sheath.get_node(latch).scale.z=1.+2.06*opening
	if move:
		var clip:Animation=GRIPS.get_animation(key)
		var pull:=smoothstep(.075,.111,u) if staff else smoothstep(.107,.161,u)
		origin=origin.lerp(clip.position_track_interpolate(0,t),pull)
		axis=axis.slerp(clip.position_track_interpolate(1,t).normalized(),pull)
		var clear:=Vector3.ZERO
		if staff and u>.09 and u<.35:
			var points:=zones()
			for pass_id in 4:
				for zone in points:
					var pair:=Geometry3D.get_closest_points_between_segments(origin-.66*axis,origin+1.22*axis,zone[0],zone[1])
					var diff:Vector3=pair[0]-pair[1]
					var needed:=float(zone[2])+.038-diff.length()
					if needed>0.:
						var adjust:=diff.normalized()*needed
						origin+=adjust
						clear+=adjust
		var actual:=clip.position_track_interpolate(2,t).slide(axis).normalized()
		edge=Basis(axis,edge.slide(axis).normalized().signed_angle_to(actual,axis)*pull)*edge.slide(axis).normalized()
		if not staff and u<.201:
			# Retain the blade plane until the point clears the spring-loaded side.
			var flat:=axis.slide(sheath.basis.z).normalized()
			var free:=smoothstep(.17,.205,u)
			var target:=origin
			var local_origin:=sheath.transform.affine_inverse()*origin
			local_origin.z=-.036*smoothstep(.108,.145,u)
			origin=(sheath.transform*local_origin).lerp(target,free)
			axis=flat.slerp(axis,free)
			var rail:=axis.cross(sheath.basis.z).normalized()
			edge=Basis(axis,rail.signed_angle_to(edge.slide(axis).normalized(),axis)*free)*rail
		for i in 2:
			var side:String=["Right","Left"][i]
			var s:=1. if i==0 else -1.
			var arm_start:=at(side+"Arm")
			var arm_time:=clampf(t,.045,.955) if not staff and i==0 else t
			var elbow:=clip.position_track_interpolate(3+i*2,arm_time)
			var goal:=clip.position_track_interpolate(4+i*2,arm_time)+clear
			if not staff and i==0 and u<.29:
				# Follow the hilt through the opening, before blending into the two-hand grip.
				var along:=clampf((goal-origin).dot(axis),.012,.104)
				var radial:=(goal-origin).slide(axis).normalized()
				var grip:=origin+axis*along+radial*.132
				var attached:=span(.055,.104,.235,.29,u)
				goal=goal.lerp(grip,attached)
			var close:=smoothstep(.059,.112,u) if i==0 else smoothstep(.245,.332,u)
			var hold:=smoothstep(.001,.068,u) if not staff and i==0 else smoothstep(.001,.041,u)
			var pole:Vector3=(elbow-arm_start).slide(arm_start.direction_to(goal)).normalized()
			var dir:=goal.direction_to(origin+axis*axis.dot(goal-origin))
			var grasp:=frame(dir,axis)*Basis(Vector3.RIGHT,-s*.345)
			var open:=frame(Vector3(-s*.08,.68,.65),Vector3.RIGHT*s)
			var hand:=open.slerp(grasp,close) if i==1 else grasp
			var chain_ids:=[bone(side+"Arm"),bone(side+"ForeArm"),bone(side+"Hand")]
			var initial:=[sk.get_bone_pose_rotation(chain_ids[0]),sk.get_bone_pose_rotation(chain_ids[1]),sk.get_bone_pose_rotation(chain_ids[2])]
			arm(side,goal,hand,1.,close,0.,close>.995,pole)
			if hold<1.:
				for j in 3:
					var id:int=chain_ids[j]
					sk.set_bone_pose_rotation(id,initial[j].slerp(sk.get_bone_pose_rotation(id),hold))
	item.transform=Transform3D(Basis(edge,axis,edge.cross(axis)),origin)
	pawn.set_meta("drawn",move and u>.253)
