extends Control

const PAPER := Color("e7e3cf")
const RUST := Color("e1a968")
const DIM := Color("a2b1ab")
var serif := SystemFont.new()
var mono := SystemFont.new()
var shade := GradientTexture2D.new()
var mode := "title"
var header := ""
var content := ""
var footer := ""
var prompt := ""
var options: Array = []
var cursor := 0
var hint_time := 0.0
var hint := ""
var code := [0,0,0,0]
var denied := false
var code_note := ""
var code_controls := ""

func keypad(known: bool, pad: bool):
	mode = "keypad"
	cursor = 0
	code = [0,0,0,0]
	denied = false
	code_note = "Hora anotada    02:17" if known else "Introduzca la hora de la última exposición"
	code_controls = "Cruceta   Cambiar cifra       A   Abrir       B   Salir" if pad else "Flechas o números   Cambiar cifra       E   Abrir       Esc   Salir"
	queue_redraw()

func combination() -> String:
	return "%d%d%d%d" % code

func dial(k: Key):
	denied = false
	if k in [KEY_LEFT,KEY_A]: cursor = posmod(cursor-1,4)
	if k in [KEY_RIGHT,KEY_D]: cursor = (cursor+1)%4
	if k in [KEY_UP,KEY_W]: code[cursor] = (code[cursor]+1)%10
	if k in [KEY_DOWN,KEY_S]: code[cursor] = posmod(code[cursor]-1,10)
	if k>=KEY_0 and k<=KEY_9:
		code[cursor] = k-KEY_0
		cursor = (cursor+1)%4
	queue_redraw()

func draw_keypad(bounds: Rect2):
	draw_rect(bounds,Color(0.005,0.012,0.011,0.78))
	draw_rect(Rect2(341,139,598,411),Color("131c1a"))
	draw_rect(Rect2(345,143,590,403),Color("55605a"),false,2)
	line_text(640,199,"SANTA BRUMA   /   ARCHIVO",22,RUST,mono,true)
	line_text(640,249,code_note,18,PAPER,mono,true)
	for i in 4:
		var x := 475+i*110
		var col := RUST if i==cursor else DIM
		draw_rect(Rect2(x-44,295,88,110),Color("09100e"))
		draw_rect(Rect2(x-44,295,88,110),col,false,2 if i==cursor else 1)
		line_text(x,371,str(code[i]),59,col,mono,true)
		if i==cursor:
			for sign_y in [-1,1]:
				var y: int = 350+sign_y*70
				draw_colored_polygon(PackedVector2Array([Vector2(x-8,y),Vector2(x,y+sign_y*7),Vector2(x+8,y)]),col)
	line_text(640,474,"CÓDIGO INCORRECTO" if denied else "CONFIRMAR",19,Color("f7886c") if denied else RUST,mono,true)
	line_text(640,603,code_controls,18,PAPER,mono,true)

func keypad_click(at: Vector2) -> bool:
	at -= (size-Vector2(1280,720))*0.5
	if Rect2(516,439,248,57).has_point(at): return true
	for i in 4:
		if absf(at.x-(475+i*110))<52 and absf(at.y-350)<85:
			cursor = i
			dial(KEY_UP if at.y<350 else KEY_DOWN)
	return false
var grade := ShaderMaterial.new()

func _ready():
	serif.font_names = PackedStringArray(["Georgia","Liberation Serif","DejaVu Serif"])
	mono.font_names = PackedStringArray(["Consolas","Liberation Mono","DejaVu Sans Mono"])
	shade.gradient = Gradient.new()
	shade.gradient.colors = PackedColorArray([Color(0.013,0.026,0.026,0.96),Color(0.01,0.03,0.03,0.74),Color(0,0,0,0)])
	shade.gradient.offsets = PackedFloat32Array([0,0.38,1])
	var effect := ColorRect.new()
	grade.shader = preload("res://assets/shaders/grain.gdshader")
	effect.material = grade
	effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(effect)
	effect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	effect.show_behind_parent = true

func show_menu(name_id: String, choices: Array):
	mode = name_id
	options = choices
	cursor = 0
	queue_redraw()

func read(title: String, body: String, action := "E   /   CERRAR"):
	mode = "read"
	header = title
	content = body
	footer = action
	queue_redraw()

func line_text(x: float,y: float,words: String,px: int,col: Color,font: Font,center := false):
	if center: x -= font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*0.5
	draw_string(font,Vector2(x+2,y+2),words,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color(0,0,0,0.7))
	draw_string(font,Vector2(x,y),words,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)

func hover(at: Vector2) -> int:
	at -= (size-Vector2(1280,720))*0.5
	var top := 419 if mode=="title" else 238
	if at.x<94 or at.x>620: return -1
	for i in options.size():
		if absf(at.y-(top+i*49-8))<23: return i
	return -1

func _draw():
	draw_set_transform((size-Vector2(1280,720))*0.5)
	var bounds := Rect2((Vector2(1280,720)-size)*0.5,size)
	if mode=="keypad":
		draw_keypad(bounds)
		return
	if mode=="play":
		if prompt!="":
			var w := mono.get_string_size(prompt,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+58
			draw_rect(Rect2(640-w/2,601,w,49),Color(0.025,0.052,0.05,0.9))
			line_text(640,632,prompt,19,PAPER,mono,true)
		elif hint_time>0:
			line_text(640,665,hint if hint!="" else "WASD  Caminar     MAYÚS  Correr     F  Linterna     TAB  Carta     ESC  Pausa",17,PAPER,mono,true)
		return
	if mode=="read":
		draw_rect(bounds,Color(0.012,0.029,0.028,0.78))
		line_text(640,166,header,19,RUST,mono,true)
		draw_line(Vector2(586,198),Vector2(694,198),Color("9f865e"),1)
		var lines := content.split("\n")
		for i in lines.size():
			line_text(640,365+(i-(lines.size()-1)/2.0)*45,lines[i],31,PAPER,serif,true)
		line_text(640,574,footer,17,DIM,mono,true)
		return
	draw_texture_rect(shade,Rect2(bounds.position,Vector2(825-bounds.position.x,size.y)),false)
	var top := 238
	if mode=="title":
		line_text(113,132,"T  H  E",24,RUST,serif)
		draw_line(Vector2(224,124),Vector2(461,124),Color("aa895e"),1)
		line_text(106,232,"HOLLOW",100,PAPER,serif)
		line_text(106,321,"R A I N",97,PAPER,serif)
		top = 419
	else:
		draw_rect(bounds,Color(0,0.02,0.02,0.46))
		line_text(108,155,"Pausa" if mode=="pause" else "Configuración",55,PAPER,serif)
	for i in options.size():
		var y := top+i*49
		if i==cursor:
			draw_colored_polygon(PackedVector2Array([Vector2(115,y-9),Vector2(123,y-15),Vector2(131,y-9),Vector2(123,y-3)]),RUST)
		line_text(153,y,options[i],22,RUST if i==cursor else PAPER,mono)
	line_text(113,662,"GREYWATER    /    DEMO   0.2",15,DIM,mono)
