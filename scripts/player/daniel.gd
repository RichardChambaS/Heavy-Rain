extends CharacterBody3D

const Geo = preload("res://scripts/core/geometry.gd")
const START := Vector3(-0.85,0.04,15.0)
@onready var camera: Camera3D = $Pivot/Camera
@onready var pivot: Node3D = $Pivot
@onready var body: Node3D = $Body
@onready var torch: SpotLight3D = $Torch
var legs: Array[Node3D] = []
var arms: Array[Node3D] = []
var yaw := 0.0
var mouse_aim := 0.0
var pitch := -0.165
var phase := 0.0
var stride := 0.0
var tank := false
var indoors := false
var torch_on := true
var flicker := 0.0
var last_step := 0
signal footstep(running: bool)

func build(g: Geo):
	# Local front is -Z. The coat hangs over the hips.
	g.cylinder(body,Vector3(0,1.08,0),0.25,0.29,0.54,"563e32").scale.z = 0.66
	g.cylinder(body,Vector3(0,0.85,0),0.28,0.23,0.2,"493328").scale.z = 0.69
	g.cylinder(body,Vector3(0,1.36,0),0.295,0.18,0.14,"674839").scale.z = 0.67
	g.cylinder(body,Vector3(0,1.44,0),0.21,0.195,0.135,"352c26").scale.z = 0.86
	g.cylinder(body,Vector3(0,1.58,-0.03),0.108,0.152,0.24,"bb8c6a")
	g.cylinder(body,Vector3(0,1.69,0.0),0.164,0.142,0.15,"261f1c")
	g.cylinder(body,Vector3(0,1.775,0.0),0.145,0.092,0.045,"302722")
	g.box(body,Vector3(0,1.605,0.072),Vector3(0.22,0.135,0.145),"241e1c")
	g.box(body,Vector3(0,1.58,-0.167),Vector3(0.044,0.052,0.042),"b28166")
	# Shoulder bag and brass clasp
	g.line(body,Vector3(-0.235,1.4,0.135),Vector3(0.19,0.98,0.2),0.064,"201e1c")
	g.box(body,Vector3(0.114,0.936,0.192),Vector3(0.341,0.267,0.122),"2c2922")
	g.box(body,Vector3(0.114,0.992,0.258),Vector3(0.352,0.14,0.033),"574933")
	g.box(body,Vector3(0.114,0.933,0.28),Vector3(0.04,0.064,0.017),"bda170")
	for s in [-1.0,1.0]:
		var leg := g.group(body,Vector3(s*0.12,0.812,0))
		legs.append(leg)
		g.cylinder(leg,Vector3(0,-0.186,0),0.095,0.13,0.395,"30383e")
		var knee := g.group(leg,Vector3(0,-0.38,0))
		g.cylinder(knee,Vector3(0,-0.16,0),0.082,0.105,0.34,"283036")
		g.box(knee,Vector3(0,-0.36,-0.046),Vector3(0.168,0.137,0.285),"221f1e")
		var arm := g.group(body,Vector3(0.303*s,1.33,0))
		arms.append(arm)
		g.cylinder(arm,Vector3(0,-0.126,0),0.084,0.112,0.353,"634535")
		var elbow := g.group(arm,Vector3(0,-0.285,0))
		elbow.rotation.x = 0.25 if s<0 else 1.38
		g.cylinder(elbow,Vector3(0,-0.13,0),0.071,0.088,0.27,"4e392e")
		g.box(elbow,Vector3(0,-0.31,0),Vector3(0.105,0.14,0.107),"98745a")
		if s>0:
			g.cylinder(elbow,Vector3(0,-0.36,0),0.055,0.031,0.24,"222424")
	g.beam(torch,Vector3(0,0,-3.8),7.6,2.36,Color(0.96,0.91,0.71,0.065)).rotation.x = PI/2
	reset()

func reset():
	mouse_aim = 0
	position = START
	body.rotation = Vector3.ZERO
	velocity = Vector3.ZERO
	yaw = 0
	pitch = -0.165
	torch_on = true
	flicker = 0
	stride = 0
	phase = 0
	animate(0,false)
	update_camera(0)

func turn(rel: Vector2):
	mouse_aim = 0.35
	yaw -= rel.x*0.0028
	pitch = clampf(pitch-rel.y*0.0023,-0.78,0.46)

func drive(dt: float, move: Vector2, look: Vector2, running: bool):
	yaw -= look.x*2.4*dt
	pitch = clampf(pitch-look.y*1.8*dt,-0.78,0.46)
	if tank:
		yaw -= move.x*2.25*dt
		move.x = 0
	var dir := Vector3(move.x,0,move.y).rotated(Vector3.UP,yaw)
	if tank:
		body.rotation.y = yaw
	elif dir.length_squared()>0.01:
		body.rotation.y = lerp_angle(body.rotation.y,atan2(-dir.x,-dir.z),minf(1.0,dt*14))
	elif absf(look.x)>0.01 or mouse_aim>0:
		body.rotation.y = lerp_angle(body.rotation.y,yaw,minf(1.0,dt*14))
	mouse_aim = maxf(mouse_aim-dt,0)
	var speed := 5.0 if running else 2.42
	velocity.x = move_toward(velocity.x,dir.x*speed,dt*19)
	velocity.z = move_toward(velocity.z,dir.z*speed,dt*19)
	velocity.y = -0.6 if is_on_floor() else velocity.y-19*dt
	move_and_slide()
	if position.y < -3: reset()
	animate(dt,running)
	update_camera(dt)

func animate(dt: float, running: bool):
	var v := Vector2(velocity.x,velocity.z).length()
	stride = move_toward(stride,minf(v/3.0,1.0),dt*6)
	phase += dt*(12.0 if running else 8.2)*minf(1,v)
	var step := int((phase+PI/2)/PI)
	if step != last_step and stride>0.28 and is_on_floor():
		footstep.emit(running)
	last_step = step
	body.position.y = absf(sin(phase))*stride*0.044
	for i in 2:
		var t := phase + i*PI
		legs[i].rotation.x = sin(t)*stride*0.62
		legs[i].get_child(1).rotation.x = -maxf(0,cos(t))*stride*0.64
		arms[i].rotation.x = -sin(t)*stride*0.48 if i==0 else 0.23-pitch
	flicker = maxf(0,flicker-dt)
	torch.visible = torch_on and (flicker<=0 or sin(flicker*39)>-0.2)
	torch.position = Vector3(0.31,1.16,-0.54).rotated(Vector3.UP,body.rotation.y)
	torch.rotation = Vector3(pitch-0.048,body.rotation.y,0)

func update_camera(_dt: float):
	pivot.rotation = Vector3(pitch,yaw,0)
	var desired := pivot.to_global(Vector3(0.44,0.16,2.93) if indoors else Vector3(0.55,0.22,3.6))
	var from := pivot.global_position
	var query := PhysicsRayQueryParameters3D.create(from,desired,1)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var target: Vector3 = hit.position if hit else desired
	camera.global_position = target.move_toward(from,0.16)
	body.visible = from.distance_to(target)>0.82
