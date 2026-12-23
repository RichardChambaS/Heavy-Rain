extends SceneTree

var game
var actor: CharacterBody3D
var failures := 0
var checks := 0
var elapsed := 0

func _initialize():
	call_deferred("run")

func check(condition: bool,label: String):
	checks += 1
	if not condition:
		failures += 1
		push_error(label+" @ "+str(actor.position))

func key(code: Key):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._input(event)

func walk(x: float,z: float):
	# Real CharacterBody3D motion, including acceleration and collision.
	var destination := Vector2(x,z)
	for frame in 570:
		await physics_frame
		elapsed += 1
		var delta := destination-Vector2(actor.position.x,actor.position.z)
		if delta.length()<0.32: return
		actor.drive(1.0/60.0,delta.normalized(),Vector2.ZERO,delta.length()>1.0)
	check(false,"Destination unreachable "+str(destination))

func inspect(id: String):
	check(game.nearest()==id,"Missing "+id)
	key(KEY_E)
	check(game.ui.mode=="read","Reading "+id)
	key(KEY_E)
	check(game.ui.mode=="play","Exit "+id)

func pad(button: JoyButton):
	var e := InputEventJoypadButton.new()
	e.button_index = button
	e.pressed = true
	game._input(e)

func indoor(x: float,z: float):
	await walk(x,game.hospital.position.z+z)

func clinic_route():
	check(game.nearest()=="clinic","Clinic entrance")
	pad(JOY_BUTTON_A)
	await physics_frame
	check(game.inside and game.ui.mode=="play" and not game.finished,"Enter clinic")
	check(not game.storm.rain.visible and not game.storm.sun.visible and game.sound.inside,"Indoor environment")
	check(game.hospital.visible and not game.town.root.visible,"Switched scenes")
	pad(JOY_BUTTON_X)
	check(game.ui.mode=="read" and "Farmacia" in game.ui.content,"Hospital notes")
	pad(JOY_BUTTON_B)
	await indoor(-4.32,-4.53)
	inspect("register")
	await indoor(-0.3,-3)
	await indoor(8.52,-2.87)
	await indoor(8.56,-7.54)
	inspect("poster")
	await indoor(8.46,-2.57)
	await indoor(0,-2.6)
	await indoor(0,-13)
	await indoor(8.1,-13)
	await indoor(8.1,-10.18)
	check(game.nearest()!="poster","Blocked poster through wall")
	await indoor(8.1,-13)
	await indoor(0,-13)
	await indoor(0,-21)
	await indoor(7.99,-21)
	inspect("power")
	check(not game.story.powered,"No fuse")
	await indoor(0,-21)
	await indoor(0,-23.7)
	inspect("lock")
	for i in 42:
		await physics_frame
		actor.drive(1.0/60.0,Vector2.UP,Vector2.ZERO,true)
	check(game.hospital.to_local(actor.position).z> -25,"Door collision")
	await indoor(0,-13)
	await indoor(6.97,-13.04)
	inspect("film")
	check(game.story.film and not game.hospital.props.film.visible,"Retrieve plate")
	await indoor(-7.42,-13)
	inspect("fuse")
	check(game.story.spare and not game.hospital.props.spare.visible,"Retrieve fuse")
	await indoor(0,-13)
	await indoor(0,-21)
	await indoor(7.99,-21)
	inspect("power")
	check(game.story.powered and game.hospital.lights[0].visible,"Restore power")
	await indoor(-6.2,-21)
	await indoor(-6.2,-22.96)
	inspect("plate")
	check(game.story.mounted,"Mount film")
	pad(JOY_BUTTON_Y)
	await physics_frame
	actor.drive(1.0/60.0,Vector2.ZERO,Vector2.ZERO,false)
	inspect("plate")
	check(not game.story.revealed,"Dark plate")
	pad(JOY_BUTTON_Y)
	for i in 23:
		await physics_frame
		actor.drive(1.0/60.0,Vector2.ZERO,Vector2.ZERO,false)
	actor.torch.rotation.y = PI
	inspect("plate")
	check(not game.story.revealed,"Flashlight pointing away")
	actor.animate(0,false)
	await process_frame
	inspect("plate")
	check(game.story.revealed and game.hospital.props.digits.visible,"Read hour")
	await indoor(-6.2,-21)
	await indoor(0,-21)
	await indoor(0,-23.7)
	pad(JOY_BUTTON_A)
	check(game.ui.mode=="keypad","Keypad")
	pad(JOY_BUTTON_A)
	check(game.ui.denied and not game.story.unlocked,"Reject bad code")
	pad(JOY_BUTTON_B)
	check(game.ui.mode=="play","Cancel keypad")
	pad(JOY_BUTTON_A)
	for i in [JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_DOWN]:
		pad(i)
	check(game.ui.combination()=="0217","Controller combination")
	pad(JOY_BUTTON_A)
	check(game.story.unlocked and game.ui.mode=="play","Unlock archive")
	await indoor(0,-29.38)
	await indoor(-5.14,-29.38)
	await indoor(-5.18,-30.04)
	await indoor(-2.24,-29.38)
	await indoor(-2.14,-31.94)
	await indoor(-4.6,-32.07)
	inspect("ledger")
	await indoor(0,-32.07)
	await indoor(0,-33.22)
	inspect("receiver")
	check(game.finished and game.storm.rising and game.hospital.leak.direction.y>0,"End of chapter")
	await indoor(0,-16)
	await indoor(0,-1.37)
	check(game.nearest()=="street","Exit prompt")
	pad(JOY_BUTTON_A)
	check(not game.inside and game.storm.rain.visible and game.storm.sun.visible and game.storm.fog_end<27,"Return to fog")
	actor.yaw = 0
	await walk(0,-37.61)
	key(KEY_E)
	check(game.inside and game.story.done and game.story.unlocked and game.story.powered,"Re-entry")
	await indoor(0,-1.43)
	key(KEY_E)
	actor.yaw = 0

func run():
	game = load("res://scenes/levels/greywater.tscn").instantiate()
	game.testing = true
	root.add_child(game)
	actor = game.player
	await physics_frame
	check(game.ui.mode=="title","Title")
	key(KEY_DOWN)
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(game.ui.mode=="settings","Settings")
	key(KEY_E)
	check(game.screen.stretch_shrink==3,"Viewport")
	key(KEY_DOWN)
	key(KEY_E)
	check(game.storm.rain_scale==0.5,"Rain")
	key(KEY_ESCAPE)
	key(KEY_ENTER)
	check(game.ui.mode=="read","Letter")
	key(KEY_E)
	key(KEY_F)
	check(not actor.torch_on,"Torch off")
	key(KEY_F)
	check(actor.torch_on,"Torch on")
	key(KEY_TAB)
	check(game.ui.mode=="read","Reopen letter")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	check(game.ui.mode=="pause","Pause")
	key(KEY_ESCAPE)
	await walk(3.5,10.5)
	inspect("sign")
	await walk(0,10)
	await walk(-4.25,7.65)
	inspect("phone")
	await walk(0,6)
	await walk(0,-4)
	await walk(4.35,-4.45)
	inspect("directions")
	await walk(3,-9)
	await walk(23.7,-9)
	inspect("pier")
	await walk(0,-9)
	await walk(0,-28)
	inspect("gate")
	check(not game.opened,"Locked gate")
	for frame in 42:
		await physics_frame
		actor.drive(1.0/60.0,Vector2.UP,Vector2.ZERO,true)
	check(actor.position.z>-29,"Gate collision")
	await walk(0,-9)
	await walk(-13,-9)
	await walk(-14,-11.45)
	await walk(-21.9,-11.45)
	await walk(-21.9,-9)
	inspect("ambulance")
	check(game.has_key,"Pickup")
	await walk(-22,-6.6)
	await walk(-14,-6.6)
	await walk(0,-9)
	check(game.town.figure.visible,"Apparition")
	await walk(0,-28)
	inspect("gate")
	check(game.opened,"Open gate")
	check(game.vanished and not game.town.figure.visible,"Apparition disappeared")
	await walk(0,-37.5)
	await clinic_route()
	check(game.finished and game.storm.rising and game.storm.rain.direction.y>0,"End of demo")
	key(KEY_ESCAPE)
	key(KEY_UP)
	key(KEY_ENTER)
	check(game.ui.mode=="title","Return to title")
	key(KEY_ENTER)
	check(not game.opened and not game.has_key and not game.finished and game.town.gate.position.y==0,"Replay")
	check(actor.position.distance_to(actor.START)<0.01,"Spawn reset")
	check(not game.storm.rising,"Restore rain")
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_A
	button.pressed = true
	game._input(button)
	check(game.ui.mode=="play","Controller A")
	button.button_index = JOY_BUTTON_Y
	game._input(button)
	check(not actor.torch_on,"Controller Y")
	game.storm.follow(actor.camera,0.1)
	check(game.storm.fog_end>33,"Street fog")
	actor.position = Vector3(23,0,-9)
	actor.update_camera(0)
	game.storm.follow(actor.camera,0.1)
	check(game.storm.fog_end<26,"Waterfront fog")
	check(actor.camera.far<31,"Fog culling")
	actor.position = Vector3(0,0,20)
	actor.update_camera(0)
	check(actor.camera.global_position.z<21.0,"Camera collision")
	actor.position = actor.START
	actor.tank = true
	var before: float = actor.yaw
	actor.drive(1.0/60.0,Vector2.LEFT,Vector2.ZERO,false)
	check(actor.yaw>before and actor.velocity.x==0,"Tank turn")
	for clip in game.sound.clips.values():
		check(clip.data.size()>2500 and clip.data.count(0)<clip.data.size(),"Generated WAV")
	game.title()
	pad(JOY_BUTTON_DPAD_DOWN)
	pad(JOY_BUTTON_A)
	check(game.inside and game.opened and not game.story.powered and game.hospital.door.position.y==0,"Chapter start")
	check(game.hospital.props.film.visible and game.hospital.props.spare.visible and not game.hospital.leak.direction.y>0,"Reset props")
	game.ui.keypad(false,false)
	for k in [KEY_0,KEY_2,KEY_1,KEY_7]: key(k)
	check(game.ui.combination()=="0217","Keyboard digits")
	var centre: Vector2 = game.ui.size*0.5
	check(not game.ui.keypad_click(centre+Vector2(-165,-44)) and game.ui.combination()=="1217","Mouse change digit")
	check(game.ui.keypad_click(centre+Vector2(0,100)),"Mouse confirmation")
	print("ROUTE: %d checks, %d failures, %d movement frames" % [checks,failures,elapsed])
	quit(1 if failures else 0)
