extends RefCounted

const Hospital = preload("res://scripts/levels/hospital.gd")
const CODE := "0217"
var spare := false
var film := false
var powered := false
var mounted := false
var revealed := false
var unlocked := false
var rang := false
var done := false
var elapsed := 0.0
var drip_time := 1.0
var echo_time := -1.0

func objective() -> String:
	if done: return "Elena me espera en la estación 04. Puedo volver a la calle."
	if unlocked: return "La puerta se ha abierto. Oigo un teléfono en el archivo."
	if not powered:
		if spare: return "Llevar el fusible a Mantenimiento, frente a Rayos X."
		return "Buscar un fusible en Farmacia, a la izquierda del pasillo."
	if not film: return "Recoger la placa de la cama 06, frente a Farmacia."
	if not mounted: return "Colocar la placa en el visor de Rayos X."
	if not revealed: return "Apuntar la linterna a la placa y examinarla."
	return "Probar la hora de la placa en la puerta del archivo."

func notebook(ui, pad: bool):
	var objects := PackedStringArray()
	if spare: objects.append("Fusible instalado" if powered else "Fusible")
	if film: objects.append("Placa en el visor" if mounted else "Placa 06")
	if revealed: objects.append("Hora  02:17")
	var notes := "  ·  ".join(objects)
	ui.read("SANTA BRUMA    /    APUNTES DE DANIEL",objective()+"\n"+notes+"\n\nClínica Santa Bruma, calle del Depósito, 17\n«No dejes que vuelva a llover.»","X   /   CERRAR" if pad else "TAB   /   CERRAR")

func inspect(id: String, game):
	var h: Hospital = game.hospital
	var heading: String = Hospital.LABELS[id].to_upper()
	var note := ""
	match id:
		"street":
			game.go_inside(false)
			return
		"register":
			heading = "LIBRO DE GUARDIA    /    ÚLTIMO TURNO"
			note = "La puerta del archivo usa la hora de la última placa.\nCuatro cifras. El original está en la cama 06.\n\nEl fusible de repuesto está en Farmacia.\nInstalar en Mantenimiento antes de usar Rayos X."
		"poster":
			heading = "AVISO AL PERSONAL    /    EVACUACIÓN"
			note = "Hay una cama de más en cada recuento.\nNo respondan si oyen el teléfono del archivo.\n\nSe retiró el cable hace seis meses."
		"fuse":
			if spare: note = "La caja está vacía."
			else:
				spare = true
				h.props.spare.hide()
				game.sound.play("click")
				heading = "FUSIBLE DE PORCELANA    /    15 A"
				note = "Lo guardo en el bolsillo. En la tapa hay una flecha.\n\n«Tablero auxiliar en Mantenimiento.\nAl fondo del pasillo, a la derecha.»"
		"film":
			if film: note = "El hueco del colchón vuelve a hundirse."
			else:
				film = true
				h.props.film.hide()
				heading = "PLACA DE TÓRAX    /    CAMA 06"
				note = "El sobre lleva mi nombre. Detrás, la letra de Elena.\n\n«Llévala al visor de Rayos X. Ilumina el borde\ncon tu linterna y busca la hora de la exposición.»"
				game.player.flicker = 0.66
				game.sound.play("pipe")
		"power":
			if powered: note = "La corriente vuelve a alimentar el visor y el archivo."
			elif not spare: note = "Falta el fusible central de 15 A.\nLa etiqueta indica que hay repuestos en Farmacia."
			else:
				powered = true
				h.set_power(true)
				heading = "RED AUXILIAR    /    SERVICIO RESTABLECIDO"
				note = "El fusible encaja. El pasillo vuelve a iluminarse.\n\n"+("Ya puedo llevar la placa a Rayos X." if film else "Me falta la placa de la cama 06.")
				game.sound.play("relay")
				game.player.flicker = 0.8
		"plate":
			if not powered: note = "El visor no tiene corriente. El tablero\nestá en Mantenimiento, al otro lado del pasillo."
			elif not film: note = "Falta la radiografía. Queda un sobre vacío.\n\n«Devolver a la cama 06 después del examen.»"
			elif not mounted:
				mounted = true
				h.props.image.show()
				heading = "VISOR    /    DANIEL VOSS"
				note = "Coloco la placa. Entre las costillas hay una firma.\n\nMe apartaré un paso para iluminar el borde\ncon la linterna y examinarlo de nuevo."
			elif not revealed and not h.lit_plate(game.player.torch):
				note = "El borde solo reacciona al haz de la linterna.\n\nEnciéndela, mira hacia el visor desde un paso\nde distancia y vuelve a examinar la placa."
			else:
				revealed = true
				heading = "EXPOSICIÓN    /    02:17"
				note = "A las 02:17, el agua ya me llegaba a los pulmones.\nA las 02:16 yo todavía conducía hacia Greywater.\n\nLa hora abre el archivo. Anoto las cuatro cifras."
		"lock":
			if not powered: note = "El teclado está apagado.\nDebo restablecer la corriente en Mantenimiento."
			else:
				game.ui.keypad(revealed,game.pad)
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				return
		"ledger":
			heading = "REGISTRO DE BAJAS    /    3 207"
			note = "Fila 3 206. Elena Voss, operadora de bombeo.\nFila 3 207. Daniel Voss, familiar de la anterior.\n\nLa tinta de la última línea aún me mancha los dedos."
		"receiver":
			heading = "LÍNEA 04    /    FIN DEL CAPÍTULO"
			note = "«Daniel, te saqué del agua hace tres años.\nEl que llegó hoy se parece tanto a ti…\nSi eres tú, ven a la estación. Trae la pulsera.»\n\nEl agua empieza a subir hacia el techo."
			if not done:
				done = true
				game.finished = true
				game.storm.reverse_rain(true)
				h.reverse_drips(true)
				game.player.flicker = 1.31
				game.sound.play("pipe")
	game.ui.read(heading,note,"A   /   SEGUIR EXPLORANDO" if game.pad else "E   /   SEGUIR EXPLORANDO")

func submit(game):
	if game.ui.combination()!=CODE:
		game.ui.denied = true
		game.ui.queue_redraw()
		game.sound.play("gate")
		return
	unlocked = true
	game.hospital.door.position.y = -4
	game.hospital.panel.hide()
	game.sound.play("relay")
	game.resume()

func tick(game, dt: float):
	var h: Hospital = game.hospital
	var pos := h.to_local(game.player.global_position)
	elapsed += dt
	h.props.digits.visible = mounted and h.lit_plate(game.player.torch)
	if not powered:
		h.emergency.light_energy = 2.31+0.69*sin(elapsed*2.5)
	if powered and not h.figure_seen and absf(pos.x)<2 and pos.z< -17 and game.player.camera.global_basis.z.z< -0.42:
		h.figure_seen = true
		h.echo.show()
		echo_time = 2.25
		game.sound.play("pipe")
	if echo_time>0:
		echo_time -= dt
		if echo_time<=0 or pos.z> -16:
			h.echo.hide()
			echo_time = -1
			game.player.flicker = 0.41
	drip_time -= dt
	if drip_time<=0:
		drip_time = randf_range(1.47,4.9)
		game.sound.at("drip",h.to_global(Vector3(-1,0.18,-19) if pos.z< -10 else Vector3(1.28,0.12,-4.7)))
	if unlocked and not rang and pos.z< -26:
		rang = true
		game.sound.at("bell",h.to_global(Hospital.POINTS.receiver))
