extends RefCounted

const Geo = preload("res://scripts/core/geometry.gd")
const IRON := "3c423e"
const CHROME := "929584"
const COTTON := "b8b699"
const RUST := "7d4232"
const PANEL := "23483f"
const DARK := "1d2320"
const WOOD := "63432f"
var g: Geo
var root: Node3D
var moving: Node3D
var spare: Node3D
var film: Node3D
var image: Node3D
var digits: Label3D
var green: Node3D
var water := ShaderMaterial.new()

func _init(geo: Geo, parent: Node3D, live: Node3D):
	g = geo
	root = parent
	moving = live
	water.shader = preload("res://assets/shaders/water.gdshader")

func plaque(parent: Node, pos: Vector3, words: String, width: float, size: float, color := PANEL):
	g.box(parent,pos,Vector3(width,0.54,0.119),color)
	g.box(parent,pos+Vector3(0,-0.218,0.065),Vector3(width-0.08,0.019,0.015),COTTON)
	g.lettering(parent,pos+Vector3(0,0.014,0.072),words,size)

func double_door(parent: Node):
	for s in [-1,1]:
		var d := g.group(parent,Vector3(0.74*s,0,0))
		g.box(d,Vector3(0,1.39,0),Vector3(1.47,2.78,0.2),"38605a","wood")
		g.box(d,Vector3(0,1.91,0),Vector3(0.79,0.96,0.264),IRON)
		g.box(d,Vector3(0,1.91,0),Vector3(0.66,0.81,0.285),"132021")
		g.box(d,Vector3(0,1.12,0),Vector3(1.23,0.12,0.36),CHROME)
		g.box(d,Vector3(0,0.31,0),Vector3(1.3,0.41,0.23),CHROME)

func window(pos: Vector3, angle: float):
	var w := g.group(root,pos,angle)
	g.box(w,Vector3.ZERO,Vector3(2.78,2.32,0.13),IRON)
	g.box(w,Vector3(0,0,0.08),Vector3(2.59,2.15,0.04),"556d71","glow")
	for x in [-0.85,0,0.85]:
		g.box(w,Vector3(x,0,0.15),Vector3(0.069,2.2,0.12),IRON)
	for i in 13:
		g.box(w,Vector3(0,1-i*0.099,0.21),Vector3(2.65,0.055,0.08),CHROME).rotation.z = 0.011*i
	g.box(w,Vector3(0,-1.16,0.16),Vector3(2.93,0.111,0.48),CHROME)

func poster(pos: Vector3, words: String, number: String):
	var p := g.group(root,pos)
	g.box(p,Vector3.ZERO,Vector3(1.25,1.54,0.03),COTTON,"stripe")
	g.lettering(p,Vector3(0,0.52,0.023),words,0.148,"382824")
	g.lettering(p,Vector3(0,0.14,0.025),number,0.49,"762413")
	for i in 5:
		g.box(p,Vector3(0,-0.23-i*0.093,0.023),Vector3(0.97-i*0.052,0.041,0.013),DARK)

func cross(pos: Vector3):
	g.box(root,pos,Vector3(1.38,0.36,0.17),RUST)
	g.box(root,pos,Vector3(0.36,1.38,0.19),RUST)

func clock(pos: Vector3):
	var c := g.group(root,pos)
	g.cylinder(c,Vector3.ZERO,0.48,0.48,0.14,IRON,16).rotation.x = PI/2
	g.cylinder(c,Vector3(0,0,0.08),0.41,0.41,0.026,COTTON,16).rotation.x = PI/2
	for i in 12:
		var a := i*PI/6
		g.box(c,Vector3(sin(a)*0.34,cos(a)*0.34,0.109),Vector3(0.026,0.071,0.014),DARK).rotation.z = -a
	g.line(c,Vector3(0,0,0.12),Vector3(0.21,0.09,0.12),0.041,DARK)
	g.line(c,Vector3(0,0,0.12),Vector3(0.312,-0.066,0.12),0.034,DARK)

func desk(pos: Vector3):
	var d := g.group(root,pos)
	g.box(d,Vector3(0,0.53,0),Vector3(4.06,1.06,1.03),WOOD,"wood",true)
	g.box(d,Vector3(0,1.12,0),Vector3(4.25,0.13,1.21),CHROME)
	for i in 3:
		g.box(d,Vector3(i*1.29-1.29,0.53,0.528),Vector3(1.19,0.81,0.044),"87593d","wood")
	g.box(d,Vector3(-1.22,1.57,0),Vector3(0.79,0.72,0.67),"7b7a66")
	g.box(d,Vector3(-1.22,1.57,0.35),Vector3(0.67,0.56,0.08),DARK)
	for i in 5:
		g.box(d,Vector3(1.15,1.23+i*0.093,0.08),Vector3(0.42,0.082,0.56),RUST if i%2 else COTTON).rotation.y = i*0.075
	for i in [-1,1]:
		g.box(d,Vector3(0.196*i,1.221,0.17),Vector3(0.391,0.06,0.55),COTTON).rotation.z = 0.074*i
		for j in 8:
			g.box(d,Vector3(0.196*i,1.26,-0.025+j*0.05),Vector3(0.24,0.01,0.012),IRON)
	g.halo(d,Vector3(0,1.35,0.19),0.74,Color(1,0.82,0.48,0.36))

func chair(pos: Vector3, yaw: float):
	var c := g.group(root,pos,yaw)
	g.wall(c,Vector3(0,0.56,0),Vector3(0.83,1.09,0.83))
	g.box(c,Vector3(0,0.54,0),Vector3(0.85,0.153,0.77),"38605a")
	g.box(c,Vector3(0,0.93,-0.36),Vector3(0.85,0.63,0.12),"395a4d").rotation.x = -0.16
	for s in [-1,1]:
		for j in [-1,1]:
			g.box(c,Vector3(0.34*s,0.27,j*0.3),Vector3(0.057,0.54,0.059),IRON)

func wheelchair(pos: Vector3, yaw: float):
	chair(pos,yaw)
	var c := g.group(root,pos,yaw)
	for s in [-1,1]:
		var w := g.group(c,Vector3(0.515*s,0.465,-0.111))
		var tire := TorusMesh.new()
		tire.inner_radius = 0.383
		tire.outer_radius = 0.46
		tire.rings = 16
		tire.ring_segments = 6
		g.mesh(w,tire,Vector3.ZERO,g.material(DARK)).rotation.z = PI/2
		for i in 7:
			g.box(w,Vector3.ZERO,Vector3(0.029,0.021,0.826),CHROME).rotation.x = i*PI/7
		g.box(c,Vector3(0.49*s,0.86,-0.08),Vector3(0.125,0.08,0.83),DARK)
		g.line(c,Vector3(0.448*s,0.52,0),Vector3(0.448*s,1.36,-0.55),0.054,CHROME)
		g.box(c,Vector3(0.448*s,1.36,-0.69),Vector3(0.061,0.082,0.39),IRON)
		g.box(c,Vector3(0.25*s,0.15,0.62),Vector3(0.34,0.058,0.41),CHROME)

func cart(pos: Vector3):
	var c := g.group(root,pos,0.12)
	g.wall(c,Vector3(0,0.53,0),Vector3(0.8,1.11,1.06))
	for y in [0.27,0.6,1.01]:
		g.box(c,Vector3(0,y,0),Vector3(0.83,0.067,1.04),CHROME)
	for s in [-1,1]:
		for j in [-1,1]:
			g.box(c,Vector3(0.37*s,0.66,0.46*j),Vector3(0.055,0.94,0.057),IRON)
			g.cylinder(c,Vector3(0.37*s,0.124,0.46*j),0.123,0.123,0.069,DARK).rotation.z = PI/2
	g.box(c,Vector3(0,1.148,-0.18),Vector3(0.45,0.19,0.36),COTTON)

func bed(pos: Vector3, angle: float):
	var b := g.group(root,pos,angle)
	g.wall(b,Vector3(0,0.64,0),Vector3(1.38,1.28,2.59))
	g.box(b,Vector3(0,0.65,0),Vector3(1.44,0.13,2.61),IRON)
	g.box(b,Vector3(0,0.824,0),Vector3(1.36,0.24,2.55),COTTON)
	g.box(b,Vector3(0,0.97,0.41),Vector3(1.39,0.13,1.66),"62796d")
	g.box(b,Vector3(0,1.056,-0.862),Vector3(1.03,0.22,0.58),"ded4b0").rotation.x = 0.097
	for s in [-1,1]:
		for j in [-1,1]:
			g.box(b,Vector3(0.672*s,0.79,j*1.27),Vector3(0.054,1.21,0.055),CHROME)
			g.cylinder(b,Vector3(0.67*s,0.149,j*1.27),0.15,0.15,0.09,DARK).rotation.z = PI/2
		for y in [1.11,1.39]:
			g.box(b,Vector3(0,y,s*1.27),Vector3(1.4,0.05,0.049),CHROME)
		for x in [-0.43,-0.21,0,0.21,0.43]:
			g.box(b,Vector3(x,1.24,s*1.27),Vector3(0.038,0.33,0.038),CHROME)
	g.box(b,Vector3(0.94,1.15,-0.96),Vector3(0.04,2.3,0.04),CHROME)
	g.box(b,Vector3(0.94,2.31,-0.96),Vector3(0.52,0.035,0.04),CHROME)
	g.box(b,Vector3(0.79,2.05,-0.96),Vector3(0.201,0.42,0.119),RUST)
	g.line(b,Vector3(0.79,1.91,-0.96),Vector3(0.55,1.05,-0.31),0.019,COTTON)

func pharmacy():
	for x in [-8.26,-5.32]:
		var s := g.group(root,Vector3(x,0,-16.34))
		g.box(s,Vector3(0,1.46,0),Vector3(2.82,2.92,0.59),IRON,"paint",true)
		for i in 5:
			g.box(s,Vector3(0,0.49+i*0.47,0.37),Vector3(2.82,0.079,0.4),CHROME)
			for j in 10:
				if (i*3+j)%5==0: continue
				var h := 0.207+0.049*((4*i+j)%4)
				var pos := Vector3(-1.22+j*0.259,0.545+i*0.47+h/2,0.393)
				g.box(s,pos,Vector3(0.175,h,0.155),RUST if j%3==0 else COTTON)
				g.box(s,pos+Vector3(0,0,0.081),Vector3(0.162,0.063,0.017),PANEL)
	var table := g.group(root,Vector3(-9.14,0,-13),PI/2)
	g.box(table,Vector3(0,0.47,0),Vector3(2.72,0.94,0.93),PANEL,"paint",true)
	g.box(table,Vector3(0,1.02,0),Vector3(2.84,0.129,1.06),CHROME)
	plaque(table,Vector3(0,1.99,-0.57),"REPUESTOS",2.08,0.279,RUST)
	g.box(table,Vector3(0,1.15,0),Vector3(0.91,0.13,0.52),WOOD)
	spare = g.group(moving,Vector3(-8.97,1.31,-13.0))
	g.cylinder(spare,Vector3.ZERO,0.103,0.103,0.58,"c6b264").rotation.x = PI/2
	for s in [-1,1]:
		g.cylinder(spare,Vector3(0,0,s*0.26),0.116,0.116,0.13,CHROME).rotation.x = PI/2
	g.halo(spare,Vector3.UP*0.1,0.85,Color(1,0.69,0.25,0.7))
	cart(Vector3(-4.03,0,-10.21))

func ward():
	bed(Vector3(4.38,0,-15.35),0)
	bed(Vector3(7.17,0,-15.35),0)
	for i in 2:
		plaque(root,Vector3(4.38+2.79*i,2.31,-16.75),"0"+str(5+i),1.02,0.37)
	g.line(root,Vector3(5.72,3.17,-12.06),Vector3(5.72,3.17,-16.58),0.06,IRON)
	for i in 21:
		g.box(root,Vector3(5.72+sin(i*2.5)*0.068,1.87,-16.53+i*0.154),Vector3(0.084,2.51,0.19),"63867c" if i%2 else "849f8c")
	g.wall(root,Vector3(5.72,1.51,-15),Vector3(0.16,3.01,3.18))
	film = g.group(moving,Vector3(7.1,1.053,-14.85))
	g.box(film,Vector3.ZERO,Vector3(0.76,0.024,0.58),COTTON).rotation.y = -0.15
	g.box(film,Vector3(0,0.021,0),Vector3(0.55,0.021,0.48),DARK)
	g.halo(film,Vector3.UP*0.14,0.83,Color(1,0.87,0.65,0.57))
	chair(Vector3(9.15,0,-14.37),-1.33)

func radiology():
	var p := Vector3(-6.2,1.63,-24.72)
	g.box(root,p,Vector3(2.94,1.86,0.201),IRON)
	g.box(root,p+Vector3(0,0,0.11),Vector3(2.76,1.65,0.057),"394341")
	plaque(root,p+Vector3(0,1.31,0),"PLACAS   /   06",2.49,0.23)
	image = g.group(moving,p+Vector3(0,0,0.154))
	g.box(image,Vector3.ZERO,Vector3(2.71,1.58,0.031),"568383","glow")
	for i in [-1,0,1]:
		var a := g.group(image,Vector3(0.87*i,0,0.026))
		g.box(a,Vector3.ZERO,Vector3(0.78,1.38,0.026),"172730")
		g.box(a,Vector3(0,0.13,0.02),Vector3(0.066,0.87,0.037),"788b81","glow")
		for j in 6:
			for s in [-1,1]:
				g.box(a,Vector3(s*0.158,0.441-j*0.12,0.038),Vector3(0.29,0.028,0.041),"8aab9e","glow").rotation.z = -s*0.23
	digits = g.lettering(image,Vector3(0.74,-0.492,0.114),"02:17",0.282,"f8d798")
	chair(Vector3(-9.14,0,-22),PI/2)
	cart(Vector3(-3.49,0,-23.71))
	bed(Vector3(-6.95,0,-18.53),-PI/2)

func maintenance():
	var panel := g.group(root,Vector3(9.59,1.49,-21),-PI/2)
	g.box(panel,Vector3.ZERO,Vector3(1.81,1.71,0.42),IRON)
	plaque(panel,Vector3(0,1.24,0),"RED AUXILIAR",2.73,0.272,RUST)
	for j in 5:
		g.box(panel,Vector3((j-2)*0.304,0,0.225),Vector3(0.236,1.08,0.06),DARK)
		if j!=2: g.box(panel,Vector3((j-2)*0.304,0,0.29),Vector3(0.174,0.66,0.14),COTTON)
	g.box(panel,Vector3(0,0.652,0.268),Vector3(0.84,0.111,0.071),"ea633d","glow")
	green = g.group(moving,Vector3(9.22,1.49,-21))
	g.box(green,Vector3.ZERO,Vector3(0.14,0.66,0.174),COTTON)
	g.box(green,Vector3(0,0.652,0),Vector3(0.14,0.13,0.88),"6feb9e","glow")
	for i in 6:
		var x := 3.49+i*1.04
		g.cylinder(root,Vector3(x,1.8,-24.27),0.23,0.23,3.6,RUST)
		for y in [0.42,2.63]:
			g.cylinder(root,Vector3(x,y,-24.27),0.29,0.29,0.128,IRON)
	g.wall(root,Vector3(6.06,1.8,-24.27),Vector3(5.89,3.6,0.54))
	wet(Vector3(5.68,0,-22),3.52,2.15)

func files(pos: Vector3):
	var f := g.group(root,pos)
	g.box(f,Vector3(0,1.49,0),Vector3(2.51,2.98,1.03),IRON,"paint",true)
	for i in 3:
		for j in 5:
			var p := Vector3((i-1)*0.81,0.35+j*0.577,0.54)
			g.box(f,p,Vector3(0.76,0.53,0.079),"735943" if (i+j)%3 else "696549")
			g.box(f,p+Vector3(0,0.094,0.054),Vector3(0.32,0.111,0.02),COTTON)
			g.box(f,p+Vector3(0,-0.103,0.08),Vector3(0.37,0.047,0.103),DARK)

func telephone(pos: Vector3):
	var p := g.group(root,pos)
	g.box(p,Vector3(0,0.18,0),Vector3(0.57,0.27,0.44),RUST)
	g.box(p,Vector3(0,0.394,0),Vector3(0.72,0.097,0.142),"863322")
	for s in [-1,1]:
		g.box(p,Vector3(0.31*s,0.341,0),Vector3(0.17,0.21,0.202),RUST)
	g.cylinder(p,Vector3(0,0.217,0.23),0.12,0.12,0.06,COTTON,10).rotation.x = PI/2
	g.line(p,Vector3(0.37,0.35,0),Vector3(1.22,-0.97,0.58),0.031,DARK)
	g.halo(p,Vector3.UP*0.59,0.84,Color(1,0.4,0.2,0.42))

func wet(pos: Vector3, width: float, length: float):
	var plane := CylinderMesh.new()
	plane.height = 0.004
	plane.radial_segments = 11
	var puddle := g.mesh(root,plane,pos+Vector3.UP*0.01,water)
	puddle.scale = Vector3(width,1,length)
	puddle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func drip(pos: Vector3, count: int, radius: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var drop := BoxMesh.new()
	drop.size = Vector3(0.013,0.115,0.013)
	drop.material = g.material("8aaaa6","glow")
	p.mesh = drop
	p.amount = count
	p.lifetime = 0.92
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(radius,0.026,radius)
	p.direction = Vector3.DOWN
	p.spread = 1.4
	p.initial_velocity_min = 3.7
	p.initial_velocity_max = 4.5
	p.gravity = Vector3.DOWN*2
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(p)
	p.position = pos
	return p
