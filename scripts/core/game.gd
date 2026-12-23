extends Node

const Hospital = preload("res://scripts/levels/hospital.gd")
const Story = preload("res://scripts/levels/clinic_story.gd")
@onready var hospital: Hospital = $Screen/World/Hospital
var story := Story.new()
var inside := false
const Town = preload("res://scripts/levels/town.gd")
const Storm = preload("res://scripts/weather/storm.gd")
const Sound = preload("res://scripts/weather/soundscape.gd")
const Player = preload("res://scripts/player/daniel.gd")
const Hud = preload("res://scripts/ui/hud.gd")
const Geo = preload("res://scripts/core/geometry.gd")
const LABELS := {"sign":"Examinar el letrero","phone":"Descolgar","directions":"Leer las señales","pier":"Examinar el precinto","ambulance":"Registrar la ambulancia","gate":"Examinar la verja","clinic":"Entrar a Santa Bruma"}
@onready var player: Player = $Screen/World/Daniel
@onready var ui: Hud = $HUD
@onready var screen: SubViewportContainer = $Screen
var town := Town.new()
var storm := Storm.new()
var sound := Sound.new()
var has_key := false
var opened := false
var finished := false
var rang := false
var vanished := false
var active := ""
var previous := "title"
var read_return := "play"
var pad := false
var next_boom := -1.0
var testing := false

func close_game():
	sound.stop_all()
	await get_tree().create_timer(0.12).timeout
	get_tree().quit()

func _notification(what: int):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready(): close_game()

func _ready():
	get_tree().auto_accept_quit = false
	var geo := Geo.new()
	town.build($Screen/World/Town,geo)
	hospital.build(geo)
	player.build(geo)
	$Screen/World.add_child(storm)
	add_child(sound)
	sound.setup($Screen/World,town.points.phone)
	player.footstep.connect(sound.step)
	title()

func environment(indoor: bool):
	inside = indoor
	player.indoors = indoor
	hospital.visible = indoor
	$Screen/World/Town.visible = not indoor
	storm.set_interior(indoor)
	sound.interior(indoor)
	next_boom = -1

func go_inside(value: bool):
	environment(value)
	player.position = hospital.to_global(Vector3(-1.05,0.035,-3.4)) if value else Vector3(0,0.035,-35.37)
	player.velocity = Vector3.ZERO
	player.yaw = 0 if value else PI
	player.body.rotation.y = player.yaw
	player.pitch = -0.095
	player.flicker = 0
	player.mouse_aim = 0
	player.animate(0,false)
	player.update_camera(0)
	storm.follow(player.camera,0)
	sound.play("gate")
	ui.hint_time = 6
	ui.prompt = ""
	ui.hint = ("SANTA BRUMA     /     Recepción       ·       "+("X" if pad else "TAB")+"   Apuntes") if value else "GREYWATER    /    Patio de la clínica"
	resume()

func chapter():
	begin()
	opened = true
	has_key = true
	vanished = true
	rang = true
	town.gate.position.y = -4
	go_inside(true)

func title():
	environment(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ui.show_menu("title",["Nueva partida","Empezar en Santa Bruma","Configuración","Salir"])
	town.figure.hide()
	storm.reverse_rain(false)
	player.body.hide()
	player.torch.hide()
	player.camera.global_position = Vector3(0.4,1.38,15.1)
	player.camera.look_at(Vector3(1.65,1.78,6))

func begin():
	story = Story.new()
	hospital.reset()
	ui.hint = "Palanca izq.  Caminar     LB  Correr     Y  Linterna     X  Carta     Start  Pausa" if pad else ""
	ui.prompt = ""
	has_key = false
	opened = false
	finished = false
	rang = false
	vanished = false
	storm.reverse_rain(false)
	next_boom = -1
	storm.next_thunder = 24.0
	town.gate.position.y = 0
	player.reset()
	ui.hint_time = 9.0
	show_letter()

func show_letter():
	read_return = "play"
	if inside:
		story.notebook(ui,pad)
		return
	ui.read("CARTA DE ELENA    /    HACE TRES AÑOS QUE DESAPARECIÓ","Clínica Santa Bruma\nCalle del Depósito, 17 · Greywater\n\n«No dejes que vuelva a llover.»","A   /   GUARDAR LA CARTA" if pad else "E   /   GUARDAR LA CARTA")

func resume():
	if not testing: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	ui.mode = "play"
	ui.queue_redraw()

func pause():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ui.show_menu("pause",["Continuar","Controles","Configuración","Volver al inicio"])

func settings():
	ui.show_menu("settings",[
		"Resolución interna    × 1/%d" % screen.stretch_shrink,
		"Lluvia                 "+("Intensa" if storm.rain_scale==1 else ("Suave" if storm.rain_scale>0 else "Sin lluvia")),
		"Niebla                 "+("Densa" if storm.fog_bias==0 else "Muy densa"),
		"Movimiento             "+("Tanque" if player.tank else "Libre"),
		"Sonido                 "+("Sí" if sound.enabled else "No"),
		"Volver"])

func select():
	var i := ui.cursor
	sound.play("click")
	match ui.mode:
		"title":
			match i:
				0: begin()
				1: chapter()
				2:
					previous = "title"
					settings()
				3: close_game()
		"pause":
			match i:
				0: resume()
				1:
					read_return = "pause"
					ui.read("CONTROLES","WASD o palanca izquierda    ·    Caminar\nRatón, flechas o palanca derecha    ·    Mirar\nMayús o LB    ·    Correr        F o Y    ·    Linterna\nE o A    ·    Examinar        Tab o X    ·    Carta y apuntes\nEsc o Start    ·    Pausa","ESC   /   VOLVER")
				2:
					previous = "pause"
					settings()
				3: title()
		"settings":
			match i:
				0: screen.stretch_shrink = screen.stretch_shrink%3+1
				1: storm.rain_scale = 1.0 if storm.rain_scale==0 else maxf(0,storm.rain_scale-0.5)
				2: storm.fog_bias = -7.0 if storm.fog_bias==0 else 0.0
				3: player.tank = not player.tank
				4: sound.enabled = not sound.enabled
				5:
					back()
					return
			settings()
			ui.cursor = i

func back():
	match ui.mode:
		"play": pause()
		"pause","keypad": resume()
		"read":
			if read_return=="pause": pause()
			else: resume()
		"settings":
			if previous=="title": title()
			else: pause()

func _input(e: InputEvent):
	if not is_node_ready(): return
	if e is InputEventMouseMotion:
		if ui.mode=="play":
			player.turn(e.relative)
		elif ui.mode not in ["read","keypad"]:
			var hover := ui.hover(e.position)
			if hover>=0:
				ui.cursor = hover
				ui.queue_redraw()
		return
	if not e.is_pressed() or e.is_echo(): return
	var k := KEY_NONE
	if e is InputEventJoypadButton:
		pad = true
		k = {JOY_BUTTON_A:KEY_E,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_Y:KEY_F,JOY_BUTTON_X:KEY_TAB,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN}.get(e.button_index,KEY_NONE)
	elif e is InputEventKey:
		pad = false
		k = e.keycode
	elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if ui.mode=="play": return
		if ui.mode=="keypad":
			if ui.keypad_click(e.position): story.submit(self)
			return
		if ui.mode!="read":
			var hover := ui.hover(e.position)
			if hover<0: return
			ui.cursor = hover
		k = KEY_E
	else: return
	if k==KEY_ESCAPE:
		back()
	elif ui.mode=="keypad":
		if k in [KEY_E,KEY_ENTER,KEY_SPACE]: story.submit(self)
		else: ui.dial(k)
	elif ui.mode=="play":
		match k:
			KEY_F:
				player.torch_on = not player.torch_on
				sound.play("click")
			KEY_TAB: show_letter()
			KEY_E: interact()
	elif ui.mode=="read":
		if k in [KEY_ENTER,KEY_E,KEY_SPACE,KEY_TAB]: back()
	elif k in [KEY_ENTER,KEY_E,KEY_SPACE]:
		select()
	elif k in [KEY_W,KEY_S,KEY_DOWN,KEY_UP]:
		ui.cursor = posmod(ui.cursor+(-1 if k in [KEY_W,KEY_UP] else 1),ui.options.size())
		ui.queue_redraw()

func nearest() -> String:
	if inside: return hospital.nearest(player,story.unlocked)
	var best := 2.65
	var id := ""
	for key in town.points:
		if key=="gate" and opened: continue
		var p: Vector3 = town.points[key]
		var dist := p.distance_to(player.position+Vector3.UP*1.22)
		if dist<best:
			id = key
			best = dist
	return id

func interact():
	active = nearest()
	if active=="": return
	read_return = "play"
	if inside:
		story.inspect(active,self)
		return
	var note := ""
	var heading: String = LABELS[active].to_upper()
	match active:
		"sign":
			note = "Bajo la pintura se adivina otra línea.\n\nHabitantes   3 206\nEvacuados   3 207"
		"phone":
			sound.bell.stop()
			rang = true
			player.flicker = 1.2
			heading = "UNA VOZ AL OTRO LADO"
			note = "«Daniel, si vas a la clínica, busca primero\nla ambulancia al oeste del cruce.\nDejé la llave en la parte de atrás.»\n\nLa voz es la mía."
		"directions": note = "Al norte, la clínica Santa Bruma.\nAl oeste, el aparcamiento de ambulancias.\nAl este, la estación de bombeo."
		"pier":
			heading = "ORDEN DE CLAUSURA    /    ESTACIÓN 04"
			note = "Las bombas seguirán en marcha hasta que\ndeje de llover dentro de la clínica.\n\nFirma de la responsable    ·    E. Voss"
		"ambulance":
			if has_key: note = "Solo queda la camilla. Sigue caliente."
			else:
				has_key = true
				heading = "LLAVE DE LA VERJA"
				note = "La llave está atada a una pulsera de hospital.\nDaniel Voss. Alta por defunción.\n\nLa clínica queda al norte del cruce."
				sound.play("gate")
		"gate":
			if has_key:
				opened = true
				town.gate.position.y = -4
				sound.play("gate")
				note = "La llave gira sola.\nAlguien llama desde el otro lado de la puerta."
			else: note = "Un candado cierra la verja de Santa Bruma.\nLa chapa lleva grabada una ambulancia.\n\nHay una al oeste del cruce."
		"clinic":
			go_inside(true)
			return
	ui.read(heading,note,"A   /   SEGUIR EXPLORANDO" if pad else "E   /   SEGUIR EXPLORANDO")

func stick(x: JoyAxis,y: JoyAxis) -> Vector2:
	var v := Vector2(Input.get_joy_axis(0,x),Input.get_joy_axis(0,y))
	return v.limit_length() if v.length()>0.2 else Vector2.ZERO

func _physics_process(dt: float):
	if ui.mode!="play" or testing: return
	var move := Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	var look := Vector2(int(Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_LEFT)),int(Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_UP)))
	move += stick(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)
	look += stick(JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)
	player.drive(dt,move.limit_length(),look.limit_length(),Input.is_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0,JOY_BUTTON_LEFT_SHOULDER))

func update_figure():
	if not has_key or vanished: return
	if player.position.z < -14.0:
		town.figure.hide()
		vanished = true
		player.flicker = 0.55
	elif player.position.x > -5.0:
		town.figure.show()

func _process(dt: float):
	if ui.mode=="pause" or ui.mode=="settings":
		sound.mix(0.22*storm.rain_scale)
		return
	storm.follow(player.camera,dt)
	sound.mix(storm.rain_scale*(0.8+0.16*sin(storm.elapsed*0.42)))
	town.bulb.light_energy = 1.75+0.23*sin(9*storm.elapsed) if sin(storm.elapsed*3.2)<0.985 else 0.17
	if ui.mode!="play": return
	if inside:
		story.tick(self,dt)
		update_prompt(dt)
		return
	update_figure()
	if not rang and player.position.z<11:
		sound.play("bell")
		rang = true
	storm.next_thunder -= dt
	if storm.next_thunder<0 and storm.rain_scale>0:
		storm.flash = 1
		storm.next_thunder = randf_range(29,51)
		next_boom = 1.64
	if next_boom>=0:
		next_boom -= dt
		if next_boom<0: sound.play("thunder")
	update_prompt(dt)

func update_prompt(dt: float):
	active = nearest()
	var labels := Hospital.LABELS if inside else LABELS
	ui.prompt = "" if active=="" else ("[ A ]  " if pad else "[ E ]  ")+labels[active]
	ui.hint_time -= dt
	ui.queue_redraw()
