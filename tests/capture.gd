extends SceneTree

# Run with a real Compatibility renderer. Images stay outside the source tree.
var game
func _initialize():
	call_deferred("capture")

func shot(id: String):
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png("user://"+id+".png")
	print(id," ",error," ",ProjectSettings.globalize_path("user://")," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

func capture():
	game = load("res://scenes/levels/greywater.tscn").instantiate()
	game.testing = true
	root.add_child(game)
	await shot("title")
	game.begin()
	await shot("letter")
	game.resume()
	await shot("road")
	game.player.position = Vector3(0,0,-5)
	game.player.yaw = PI/2
	game.player.body.rotation.y = PI/2
	game.player.animate(0,false)
	game.player.update_camera(0)
	await shot("cross")
	game.has_key = true
	game.player.position = Vector3(0,0,-10)
	game.player.yaw = 0
	game.player.body.rotation.y = 0
	game.player.animate(0,false)
	game.player.update_camera(0)
	game.ui.hint_time = 0
	await shot("echo")
	game.player.position = Vector3(0,0,-23)
	game.player.yaw = 0
	game.player.body.rotation.y = 0
	game.player.animate(0,false)
	game.player.update_camera(0)
	await shot("clinic")
	game.pause()
	game.ui.cursor = 2
	game.select()
	await shot("settings")
	game.chapter()
	await shot("reception")
	view(-2.26,-3.56,0.45)
	await shot("desk")
	view(0,-11,0)
	await shot("hall")
	view(6.19,-11.14,-0.085)
	await shot("ward")
	view(-3.2,-13,PI/2)
	await shot("pharmacy")
	view(4.1,-21,-PI/2)
	await shot("plant")
	game.story.powered = true
	game.hospital.set_power(true)
	game.hospital.props.image.show()
	game.story.mounted = true
	view(-6.2,-22.52,0)
	await shot("xray")
	view(0,-23,0)
	game.interact()
	await shot("keypad")
	game.resume()
	game.hospital.door.position.y = -4
	view(-0.82,-30.4,0)
	await shot("archive")
	view(0,-20.53,PI)
	await shot("presence")
	game.close_game()

func view(x: float,z: float,angle: float):
	game.player.position = game.hospital.to_global(Vector3(x,0,z))
	game.player.yaw = angle
	game.player.body.rotation.y = angle
	game.player.animate(0,false)
	game.player.update_camera(0)
	game.ui.hint_time = 0
