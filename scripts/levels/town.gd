extends RefCounted

const Geo = preload("res://scripts/core/geometry.gd")
const WATER = preload("res://assets/shaders/water.gdshader")
const IRON := "292c2b"
const TIMBER := "473a30"
const PALE := "b4aa91"

var g: Geo
var root: Node3D
var points := {}
var gate: Node3D
var figure: Node3D
var bulb: OmniLight3D
var water := ShaderMaterial.new()
var rng := RandomNumberGenerator.new()

func build(parent: Node3D, geo: Geo):
	root = parent
	g = geo
	water.shader = WATER
	rng.seed = 4103
	roads()
	for side in [-1,1]:
		for i in 5:
			var z := [17,7,-2,-18,-26][i] as int
			var h := g.group(root,Vector3(side*11.6,0,z),-side*PI/2)
			house(h,7.7 if i>1 else 8.6,(i+int(side>0))%4)
		for z in [-2.0,-16.0]:
			house(g.group(root,Vector3(side*19,0,z),PI if z>-9 else 0.0),8.3,2 if side==1 else 1)
		for z in [21,11,2,-23,-32]:
			tree(Vector3(side*rng.randf_range(6.3,7.3),0,z))
		for i in 11:
			tree(Vector3(side*rng.randf_range(10,21),0,rng.randf_range(-49,-31)))
		fence(g.group(root,Vector3(side*8,0,-29)),11)
		fence(g.group(root,Vector3(25.5*side,0,-9),-side*PI/2),12)
		for z in [-3.9,-14.1]:
			g.wall(root,Vector3(16.4*side,2,z),Vector3(21,4,0.25))
		for z in [8,-21]:
			g.wall(root,Vector3(7.8*side,2,z),Vector3(0.3,4,23 if z>0 else 14))
		g.wall(root,Vector3(8*side,2,-36),Vector3(0.3,4,15))
		for i in 5:
			pole(Vector3(side*5.65,0,19-i*13),-side,i<4,i%2==int(side<0))
	g.wall(root,Vector3(0,2,21),Vector3(26,4,0.5))
	fence(g.group(root,Vector3(0,0,21),PI),19)
	clinic()
	signboard()
	telephone()
	car(Vector3(-4,0,-1),0.17,false)
	car(Vector3(4.2,0,-20),PI-0.25,false)
	car(Vector3(-18,0,-9),-PI*0.5,true)
	wayfinding()
	for i in 8:
		tree(Vector3(rng.randf_range(-8,8),0,-48))
	for x in [30,-30]:
		for z in [-5,-10,-14]:
			g.cylinder(root,Vector3(x,4,z),4,4,8,"68584a",14)
			g.cylinder(root,Vector3(x,8.5,z),4.3,0.9,1,"303232",14)
			g.cylinder(root,Vector3(x,12,z),0.8,0.55,11,"4d4038",10)
	g.batch_static(root,gate)
	apparition()
	points = {
		"sign": Vector3(3.74,1.48,9.5), "phone": Vector3(-5.38,1.21,6.7),
		"directions": Vector3(5.4,1.8,-4.7), "ambulance": Vector3(-20.4,1.25,-9),
		"pier": Vector3(24.6,1.3,-9), "gate": Vector3(0,1.22,-28.8),
		"clinic": Vector3(0,1.45,-38.4)
	}

func roads():
	g.box(root,Vector3(0,-0.16,-10),Vector3(72,0.32,84),"404849","asphalt",true)
	for side in [-1,1]:
		for interval in [[-4,23],[-42,-14]]:
			var z: float = (interval[0]+interval[1])*0.5
			var length: float = interval[1]-interval[0]
			# Paint the curb onto the road so even diagonal movement stays smooth.
			g.box(root,Vector3(side*6,0.007,z),Vector3(3.25,0.014,length),"767976","cement")
			g.box(root,Vector3(side*4.39,0.024,z),Vector3(0.23,0.048,length),"a5a293","cement")
			g.box(root,Vector3(side*4.02,0.004,z),Vector3(0.082,0.008,length),"a09e8b","stripe")
			g.box(root,Vector3(side*0.105,0.004,z),Vector3(0.095,0.008,length),"c89d52","stripe")
		for z in [-4.5,-13.5]:
			g.box(root,Vector3(side*15,0.006,z),Vector3(21,0.012,1.5),"7e817b","cement")
		for x in range(6,26,4):
			g.box(root,Vector3(side*x,0.005,-9),Vector3(2,0.01,0.125),"c5b483","stripe")
	for z in [-4,-14]:
		for i in 13:
			g.box(root,Vector3((i-6)*0.62,0.009,z),Vector3(0.31,0.01,1.38),"b1b1a0","stripe")
	for i in 63:
		var x := rng.randf_range(-3.94,3.94)
		var z := rng.randf_range(-38,20)
		if i%3==0:
			x = rng.randf_range(-24,24)
			z = rng.randf_range(-12,-6)
		var puddle := CylinderMesh.new()
		puddle.radial_segments = rng.randi_range(6,10)
		puddle.height = 0.001
		var obj := g.mesh(root,puddle,Vector3(x,0.016+rng.randf()*0.003,z),water)
		obj.scale = Vector3(rng.randf_range(0.42,2.3),1,rng.randf_range(0.45,3.8))
		obj.rotation.y = rng.randf_range(-0.4,0.4)
		obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func house(h: Node3D, width: float, variant: int):
	var paint: String = ["84887b","6f5247","616b68","807769"][variant]
	var height := 4.0 if variant==2 else 6.6
	g.box(h,Vector3(0,height*0.5,0),Vector3(width,height,7.4),paint,"brick" if variant%2 else "wood",true)
	g.box(h,Vector3(0,0.35,3.71),Vector3(width,0.7,0.1),"484845","cement")
	g.box(h,Vector3(0,height,0),Vector3(width+0.5,0.21,8),"302d2c")
	for side in [-1,1]:
		g.box(h,Vector3(0,height+0.87,side*2),Vector3(width+0.65,0.19,4.48),"363937","roof").rotation.x = 0.41*side
	g.box(h,Vector3(2.7,height+1,1),Vector3(0.72,3.42,0.81),"694734","brick")
	g.box(h,Vector3(0,1.41,3.79),Vector3(1.48,2.82,0.15),TIMBER,"wood")
	g.box(h,Vector3(0,1.8,3.885),Vector3(0.94,0.93,0.06),"182024")
	g.box(h,Vector3(0,3.14,4.16),Vector3(2.3,0.15,1.2),"423f36").rotation.x = 0.17
	for x in [-2.51,0,2.51]:
		if x!=0: window(h,x,1.84,3.78,variant==1 or x<0)
		if height>5: window(h,x,4.84,3.78,false)
	for x in [-3.6,3.6]:
		g.box(h,Vector3(x,height*0.5,3.8),Vector3(0.105,height,0.14),IRON)

func window(h: Node3D, x: float,y: float,z: float,boards: bool):
	var w := g.group(h,Vector3(x,y,z))
	g.box(w,Vector3.ZERO,Vector3(1.63,1.95,0.12),"353632")
	g.box(w,Vector3(0,0,0.075),Vector3(1.32,1.68,0.052),"10191b")
	g.box(w,Vector3(0,0,0.137),Vector3(1.44,0.069,0.075),PALE)
	g.box(w,Vector3(0,0,0.14),Vector3(0.06,1.75,0.07),PALE)
	g.box(w,Vector3(0,-1,0.04),Vector3(1.84,0.135,0.29),"888576")
	if boards:
		for k in [-1,1]:
			g.box(w,Vector3(0,k*0.32,0.207),Vector3(1.96,0.25,0.067),"705744","wood").rotation.z = rng.randf_range(-0.43,0.43)

func tree(at: Vector3):
	var t := g.group(root,at,rng.randf()*PI)
	var height := rng.randf_range(6,10)
	g.cylinder(t,Vector3(0,height*0.5,0),0.23,0.043,height,"302d26",6)
	for i in 7:
		var a := Vector3(0,height*(0.31+i*0.09),0)
		var b := a+Vector3(1.68,1.73,0).rotated(Vector3.UP,2.4*i)
		g.line(t,a,b,0.092,"2e2b25")
		g.line(t,b,b+Vector3(0.58,1.56,0.45),0.05,"2d2a26")
		g.line(t,a.lerp(b,0.69),b+Vector3(-0.89,1.26,-0.38),0.045,"2d2a26")
	g.wall(t,Vector3(0,1,0),Vector3(0.46,2,0.46))

func pole(at: Vector3, side: int, wires: bool, lit: bool):
	var p := g.group(root,at)
	g.cylinder(p,Vector3(0,4.15,0),0.158,0.11,8.3,TIMBER)
	g.wall(p,Vector3(0,2,0),Vector3(0.33,4,0.33))
	for y in [7.1,7.86]:
		g.box(p,Vector3(0,y,0),Vector3(2.68,0.126,0.16),TIMBER)
	for x in [-1.12,-0.69,0.69,1.12]:
		var height := 8.0 if absf(x)>1 else 7.27
		g.cylinder(p,Vector3(x,height,0),0.089,0.066,0.29,IRON)
		if not wires: continue
		var a := Vector3(x,height,0)
		for j in range(1,7):
			var f := j/6.0
			var b := Vector3(x,height-4.0*f*(1.0-f)*(1.02+x*0.22),-13*f)
			g.line(p,a,b,0.037,"191c1c")
			a = b
	if not lit: return
	g.line(p,Vector3(0,4.56,0),Vector3(side*1.73,5.37,0),0.095,IRON)
	g.line(p,Vector3(0,5.37,0),Vector3(side*2.22,5.37,0),0.1,IRON)
	var pos := Vector3(side*2.22,5.24,0)
	g.cylinder(p,pos,0.41,0.19,0.25,IRON)
	g.box(p,pos-Vector3(0,0.15,0),Vector3(0.46,0.086,0.39),"ffe1a1","glow")
	g.halo(p,pos-Vector3(0,0.18,0),2.53,Color(1,0.68,0.29,0.47))
	g.beam(p,pos-Vector3(0,2.58,0),5.1,2.6,Color(1,0.7,0.32,0.105))
	light(p,pos-Vector3(0,0.61,0),7.45,3.7)

func light(parent: Node3D, at: Vector3, reach: float, energy: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = at
	l.light_energy = energy
	l.light_color = Color("ffbe6c")
	l.omni_range = reach
	l.omni_attenuation = 1.24
	parent.add_child(l)
	return l

func fence(f: Node3D, width: float):
	g.wall(f,Vector3(0,1.25,0),Vector3(width,2.5,0.17))
	for y in [0.25,1.85]:
		g.box(f,Vector3(0,y,0),Vector3(width,0.095,0.13),IRON)
	var n := int(width*4)
	for i in range(n+1):
		g.box(f,Vector3(i*width/n-width/2,1.12,0),Vector3(0.065,2.24,0.065),IRON)

func clinic():
	var c := g.group(root,Vector3(0,0,-43))
	g.box(c,Vector3(0,5,0),Vector3(23,10,8),"77766b","brick",true)
	for y in [2,5.5,8.36]:
		for x in [-9,-6,-3,3,6,9]: window(c,x,y,4.1,y==2)
	g.box(c,Vector3(0,1.54,4.14),Vector3(3.66,3.1,0.27),IRON)
	for x in [-0.84,0.84]:
		g.box(c,Vector3(x,1.57,4.29),Vector3(1.56,2.97,0.075),"584339","wood")
		g.box(c,Vector3(x,2.08,4.36),Vector3(1.16,1.03,0.067),"111d20")
	g.box(c,Vector3(0,3.48,5),Vector3(6.92,0.31,2.8),"474d4a")
	g.box(c,Vector3(0,4.04,5.96),Vector3(6.87,1,0.24),"284441")
	g.lettering(c,Vector3(0,4.04,6.1),"CLÍNICA SANTA BRUMA",0.48)
	g.box(c,Vector3(0,7.12,4.19),Vector3(2.17,0.62,0.14),"9b382a","glow")
	g.box(c,Vector3(0,7.12,4.19),Vector3(0.62,2.17,0.15),"9b382a","glow")
	light(c,Vector3(0,2.85,5),5,1.6)
	gate = g.group(root,Vector3(0,0,-29))
	fence(gate,5)
	for x in [-2.5,2.5]:
		g.box(root,Vector3(x,1.68,-29),Vector3(0.72,3.36,0.72),"655149","brick",true)
		g.box(root,Vector3(x,3.42,-29),Vector3(0.92,0.21,0.92),"85827a")
		g.box(root,Vector3(x,3.73,-29),Vector3(0.31,0.46,0.31),"ffcf7c","glow")
		g.halo(root,Vector3(x,3.73,-28.84),1.81,Color(1,0.7,0.31,0.51))
	g.box(gate,Vector3(0,1.37,0.11),Vector3(2.52,0.66,0.15),"503931")
	g.lettering(gate,Vector3(0,1.37,0.2),"ACCESO RESTRINGIDO",0.193)

func signboard():
	var s := g.group(root,Vector3(4.38,0,9.0),-0.39)
	for x in [-1.57,1.57]:
		g.box(s,Vector3(x,1.36,0),Vector3(0.2,2.72,0.2),TIMBER,"wood",true)
	g.box(s,Vector3(0,1.86,0.09),Vector3(4.34,1.74,0.22),"776c52","wood",true)
	g.box(s,Vector3(0,1.86,0.216),Vector3(4.21,1.62,0.06),"244340","wood")
	for y in [1.12,2.6]:
		g.box(s,Vector3(0,y,0.255),Vector3(4.09,0.039,0.03),PALE)
	g.lettering(s,Vector3(0,2.32,0.265),"B I E N V E N I D O   A",0.146)
	g.lettering(s,Vector3(0,1.91,0.27),"GREYWATER",0.554,"e3d9b0")
	g.lettering(s,Vector3(0,1.43,0.27),"—    FUNDADA EN 1896    —",0.154)
	s.rotation.z = -0.048

func telephone():
	var t := g.group(root,Vector3(-5.49,0,6.4),0.71)
	g.wall(t,Vector3(0,1.25,0),Vector3(1.19,2.5,1.26))
	g.box(t,Vector3(0,1.21,-0.54),Vector3(1.2,2.42,0.11),"5d4433")
	for x in [-0.55,0.55]:
		g.box(t,Vector3(x,1.12,0),Vector3(0.075,2.24,1.1),"273634")
		for z in [-0.55,0.55]:
			g.box(t,Vector3(x,1.26,z),Vector3(0.09,2.52,0.09),"654433")
	g.box(t,Vector3(0,2.55,0),Vector3(1.43,0.21,1.45),IRON)
	g.box(t,Vector3(0,2.31,0),Vector3(1.31,0.3,1.27),"ffc66a","glow")
	g.lettering(t,Vector3(0,2.29,0.647),"TELÉFONO",0.185,"352819")
	g.box(t,Vector3(0,1.37,-0.25),Vector3(0.61,0.79,0.32),"46483c")
	g.box(t,Vector3(-0.14,1.44,-0.063),Vector3(0.12,0.54,0.11),IRON)
	bulb = light(t,Vector3(0,2,0.35),3.8,1.8)
	g.halo(t,Vector3(0,2.23,0.72),1.84,Color(1,0.72,0.25,0.49))

func car(at: Vector3, angle: float, medical: bool):
	var c := g.group(root,at,angle)
	var paint := "a5a395" if medical else "59392f"
	g.box(c,Vector3(0,0.66,0),Vector3(1.99,0.71,4.63),paint,"paint",true)
	g.box(c,Vector3(0,1.23,-0.07),Vector3(1.8,0.57,2.43),"172628")
	g.box(c,Vector3(0,1.56,-0.07),Vector3(1.89,0.138,2.51),paint)
	for s in [-1,1]:
		for z in [-1.52,1.53]:
			g.cylinder(c,Vector3(0.977*s,0.389,z),0.393,0.393,0.18,"191b1a",12).rotation.z = PI/2
			g.cylinder(c,Vector3(1.078*s,0.389,z),0.2,0.2,0.026,"605e52").rotation.z = PI/2
		for z in [-1.23,0,1.11]:
			g.box(c,Vector3(0.914*s,1.28,z),Vector3(0.07,0.56,0.1),paint)
		g.box(c,Vector3(0.7*s,0.77,2.32),Vector3(0.4,0.205,0.07),"902e1e")
		g.box(c,Vector3(0.7*s,0.77,-2.32),Vector3(0.4,0.205,0.07),"dbca92")
		g.box(c,Vector3(0,0.43,2.37*s),Vector3(2.07,0.14,0.11),"797972")
	if medical:
		g.box(c,Vector3(0,1.57,0.84),Vector3(2.04,1.65,2.97),paint)
		g.box(c,Vector3(0,1.17,0.84),Vector3(2.067,0.27,3),"863f32")
		g.box(c,Vector3(0,1.87,2.348),Vector3(0.72,0.22,0.07),"9b3725")
		g.box(c,Vector3(0,1.87,2.348),Vector3(0.22,0.72,0.08),"9b3725")
		g.box(c,Vector3(0,2.49,-0.3),Vector3(1.64,0.18,0.36),"984032")
		light(c,Vector3(0,1.94,3.04),3,1.47)
		g.lettering(c,Vector3(-1.041,1.77,0.87),"SANTA BRUMA",0.28,"64291f").rotation.y = -PI/2

func wayfinding():
	var s := g.group(root,Vector3(5.37,0,-4.91),-0.56)
	g.cylinder(s,Vector3(0,1.57,0),0.073,0.073,3.14,IRON)
	g.wall(s,Vector3(0,1.57,0),Vector3(0.24,3.14,0.24))
	for i in 3:
		var y := 2.8-i*0.61
		g.box(s,Vector3(0,y,0),Vector3(3.45,0.54,0.17),"233f3c")
		g.lettering(s,Vector3(0,y,0.099),["↑   SANTA BRUMA","←   AMBULANCIAS","BOMBEO   →"][i],0.287)
	g.box(root,Vector3(25.31,1.42,-9),Vector3(0.15,1.28,2.48),"573c2d")
	g.lettering(root,Vector3(25.218,1.42,-9),"ESTACIÓN 04\nCLAUSURADA",0.27).rotation.y = -PI/2

func apparition():
	# An echo seen on the return journey. It has no collision or AI.
	figure = g.group(root,Vector3(0.9,0,-23.2),0.26)
	var cloth := "161c1d"
	g.cylinder(figure,Vector3(0,1.08,0),0.39,0.23,1.58,cloth,7)
	g.cylinder(figure,Vector3(-0.05,2.02,0),0.108,0.16,0.39,"1e2422",7).rotation.z = 0.36
	for side in [-1,1]:
		g.line(figure,Vector3(side*0.235,1.78,0),Vector3(side*0.43,0.52,0.13),0.113,cloth)
		g.line(figure,Vector3(side*0.125,0.42,0),Vector3(side*0.13,0,0),0.14,cloth)
	figure.hide()
