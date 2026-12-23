extends Node3D

const Geo = preload("res://scripts/core/geometry.gd")
const Props = preload("res://scripts/levels/clinic_props.gd")
const STEEL := "494d45"
const IVORY := "cbc3a5"
const RED := "8c3728"
const MINT := "558279"
const GUIDE := "e2d6b4"
const POINTS := {
	"street": Vector3(0,1.3,-0.4), "register": Vector3(-4.4,1.3,-5.77),
	"poster": Vector3(8.1,1.6,-8.65), "fuse": Vector3(-8.7,1.26,-13),
	"film": Vector3(7.1,1.4,-14.85), "power": Vector3(9.24,1.45,-21),
	"plate": Vector3(-6.2,1.6,-24.52), "lock": Vector3(1.32,1.38,-24.56),
	"ledger": Vector3(-5.3,1.18,-32.5), "receiver": Vector3(0,1.45,-35.0)
}
const LABELS := {
	"street":"Salir a Greywater", "register":"Leer el libro de guardia",
	"poster":"Examinar el aviso", "fuse":"Revisar la caja de repuestos",
	"film":"Examinar la cama 06", "power":"Examinar el tablero eléctrico",
	"plate":"Examinar el visor de placas", "lock":"Acceder al archivo",
	"ledger":"Leer el registro de bajas", "receiver":"Descolgar el teléfono"
}
var g: Geo
var props: Props
var moving: Node3D
var door: Node3D
var panel: Node3D
var emergency: OmniLight3D
var lights: Array[OmniLight3D] = []
var glow_bars: Array[Node3D] = []
var echo: Node3D
var figure_seen := false
var leak: CPUParticles3D
var rng := RandomNumberGenerator.new()

func build(geo: Geo):
	g = geo
	rng.seed = 1906
	moving = g.group(self,Vector3.ZERO)
	props = Props.new(geo,self,moving)
	architecture()
	entrance()
	corridor()
	rooms()
	archive()
	g.batch_static(self,moving)
	reset()

func reset():
	figure_seen = false
	echo.hide()
	door.position.y = 0
	panel.show()
	props.spare.show()
	props.film.show()
	props.image.hide()
	props.digits.hide()
	props.green.hide()
	set_power(false)
	reverse_drips(false)

func set_power(value: bool):
	for lamp in lights: lamp.visible = value
	for bar in glow_bars: bar.visible = value
	props.green.visible = value
	emergency.visible = not value

func reverse_drips(rising: bool):
	leak.direction = Vector3.UP if rising else Vector3.DOWN
	leak.gravity = leak.direction*2.0
	leak.position.y = 0.04 if rising else 3.47
	leak.restart()

func nearest(player: Node3D, unlocked: bool) -> String:
	var from := player.global_position+Vector3.UP*1.41
	var best := 2.18
	var match_id := ""
	for id in POINTS:
		if id=="lock" and unlocked: continue
		var target := to_global(POINTS[id])
		var d := from.distance_to(target)
		if d>=best: continue
		var ray := PhysicsRayQueryParameters3D.create(from,target,1)
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		if hit and hit.position.distance_to(target)>0.26: continue
		best = d
		match_id = id
	return match_id

func lit_plate(torch: SpotLight3D) -> bool:
	if not torch.visible: return false
	var target := to_global(POINTS.plate+Vector3(0.42,-0.39,0))
	var v := target-torch.global_position
	if v.length()>4.0 or v.normalized().dot(-torch.global_basis.z)<cos(deg_to_rad(torch.spot_angle)): return false
	var ray := PhysicsRayQueryParameters3D.create(torch.global_position,target,1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func wall(x: float,z: float,length: float,side := false):
	var w := g.group(self,Vector3(x,0,z),PI/2 if side else 0.0)
	g.box(w,Vector3(0,1.8,0),Vector3(length,3.6,0.2),"aca88b","paint",true)
	g.box(w,Vector3(0,0.72,0),Vector3(length,1.44,0.225),MINT,"paint")
	for y in [0.1,1.45]:
		g.box(w,Vector3(0,y,0),Vector3(length,0.12,0.27),"293c38")
	g.box(w,Vector3(0,0.92,0),Vector3(length,0.105,0.373),"73513b","wood")
	# Vertical damp streaks and crumbling paint on both sides.
	for i in int(length*1.45):
		var h := rng.randf_range(0.16,1.39)
		var top := 3.55 if i%3==0 else 1.4
		g.box(w,Vector3(rng.randf_range(-0.48,0.48)*length,top-h/2,0),Vector3(rng.randf_range(0.02,0.17),h,0.205 if top>2 else 0.23),"797559" if top>2 else "436860","stripe")

func architecture():
	g.box(self,Vector3(0,-0.11,-19),Vector3(20.2,0.22,38.2),"97a18c","tiles",true)
	g.box(self,Vector3(0,3.71,-19),Vector3(20.2,0.22,38.2),"716f5e","cement",true)
	wall(0,0,20)
	wall(0,-38,20)
	for side in [-1,1]:
		wall(side*10,-19,38,true)
		for z in [-9,-17,-25]:
			wall(6.2*side,z,7.6)
		for z in [-10.35,-15.65,-18.35,-23.65]:
			wall(2.4*side,z,2.7,true)
		for z in [-13,-21]:
			var frame := g.group(self,Vector3(side*2.4,0,z),-side*PI/2)
			g.box(frame,Vector3(0,3.18,0),Vector3(2.6,0.84,0.26),"988f74","paint",true)
			g.box(frame,Vector3(0,2.76,0),Vector3(2.72,0.12,0.36),STEEL)
			for i in [-1,1]:
				g.box(frame,Vector3(1.27*i,1.36,0),Vector3(0.1,2.72,0.36),STEEL)
			var first: bool = z==-13
			var word := ("FARMACIA" if first else "RAYOS X") if side<0 else ("SALA 06" if first else "MANTENIMIENTO")
			props.plaque(frame,Vector3(0,3.04,0.16),word,2.52,0.237)
			props.plaque(self,Vector3(side*1.84,2.48,z+1.47),("01" if first else "02") if side<0 else ("06" if first else "07"),0.84,0.33,RED)
		for i in 2:
			var x: float = side*(1.84+i*0.26)
			g.line(self,Vector3(x,3.32,0),Vector3(x,3.32,-38),0.098 if i==0 else 0.17,"593c2d" if i==0 else STEEL)
		for z in range(-1,-38,-3):
			g.box(self,Vector3(side*1.96,3.19,z),Vector3(0.69,0.075,0.12),STEEL)
		for z in [-9,-17,-25]:
			g.box(self,Vector3(side*2.25,1.73,z),Vector3(0.32,3.46,0.51),"34514a","paint",true)
	for z in [-9,-17,-25]:
		g.box(self,Vector3(0,3.31,z),Vector3(4.8,0.58,0.49),STEEL,"paint",true)

func light(pos: Vector3, tint: String, radius: float, energy: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	add_child(l)
	l.position = pos
	l.light_color = Color(tint)
	l.omni_range = radius
	l.omni_attenuation = 1.16
	l.light_energy = energy
	return l

func fluorescent(x: float,z: float,switched := false, warm := false):
	var frame := Vector3(x,3.39,z)
	g.box(self,frame,Vector3(1.98,0.19,0.5),STEEL)
	var lamp := light(frame-Vector3.UP*0.43,"ffd092" if warm else "a6e7d9",5.25,2.1)
	var bars := g.group(moving,frame)
	for i in [-1,1]:
		g.box(bars,Vector3(0,-0.119,i*0.116),Vector3(1.71,0.06,0.075),"ffda9b" if warm else "cdf7e3","glow")
	g.halo(bars,Vector3(0,-0.25,0),1.8,Color(0.83,1,0.93,0.17))
	if switched:
		lights.append(lamp)
		glow_bars.append(bars)

func entrance():
	# The front doors face back into the ward.
	var entry := g.group(self,Vector3(0,0,-0.21),PI)
	props.double_door(entry)
	props.plaque(entry,Vector3(0,2.97,0.18),"SALIDA",1.76,0.3)
	for x in [-7,-3.85,3.85,7]:
		props.window(Vector3(x,1.92,-0.26),PI)
	for x in [-9.75,9.75]:
		props.window(Vector3(x,1.97,-4.7),PI/2 if x<0 else -PI/2)
	props.desk(Vector3(-4.4,0,-6.54))
	props.plaque(self,Vector3(-4.4,2.5,-6.44),"RECEPCIÓN",3.39,0.37)
	for x in [-5.84,-2.96]:
		g.line(self,Vector3(x,2.69,-6.44),Vector3(x,3.6,-6.44),0.035,STEEL)
	props.cross(Vector3(-5.93,2.31,-8.7))
	props.clock(Vector3(-3.09,2.25,-8.64))
	for z in [-7.6,-4.45]:
		for i in 4: props.chair(Vector3(4+i*1.13,0,z),0)
	props.poster(Vector3(8.1,1.88,-8.75),"EVACUACIÓN","04")
	props.wheelchair(Vector3(2.42,0,-6.67),-0.78)
	props.wet(Vector3(1.17,0,-4.75),2.36,3.21)
	fluorescent(-4.4,-5.85,false,true)
	fluorescent(0,-4)
	fluorescent(5.8,-6,true)
	light(Vector3(8.53,2.17,-4.43),"78aac7",5.7,1.48)
	props.plaque(self,Vector3(0,2.91,-8.7),"← FARMACIA     |     SALA 06 →",4.34,0.238)
	props.plaque(g.group(self,Vector3(0,0,-9.35),PI),Vector3(0,2.89,0),"↓  SALIDA",2.17,0.25)

func corridor():
	props.plaque(self,Vector3(0,2.92,-16.71),"← RAYOS X    |    MANTENIMIENTO →",4.51,0.218)
	props.plaque(self,Vector3(0,2.9,-24.7),"ARCHIVO   ·   PERSONAL",4.17,0.273,RED)
	fluorescent(0,-11.6,true)
	fluorescent(0,-16.12)
	fluorescent(0,-21,true)
	for z in [-11,-18,-24]:
		g.box(self,Vector3(-2.18,2.09,z),Vector3(0.16,0.29,0.19),"ed713c","glow")
		g.halo(self,Vector3(-2,2.1,z),1.3,Color(1,0.29,0.11,0.5))
	light(Vector3(-1.73,2.12,-10.84),"ff7332",3.1,1.2)
	emergency = light(Vector3(0,2.24,-23.64),"ff4827",5.1,2.86)
	props.cart(Vector3(1.63,0,-16.6))
	props.wet(Vector3(-0.83,0,-19),2.67,4.01)
	for side in [-1,1]: wall(side*1.92,-25,0.96)
	door = g.group(moving,Vector3(0,0,-25))
	props.double_door(door)
	g.wall(door,Vector3(0,1.4,0),Vector3(2.98,2.8,0.33))
	panel = g.group(moving,Vector3(1.61,1.43,-24.7))
	g.box(panel,Vector3.ZERO,Vector3(0.44,0.66,0.21),STEEL)
	g.box(panel,Vector3(0,0.21,0.123),Vector3(0.29,0.072,0.03),"ea9a45","glow")
	for i in 9:
		g.box(panel,Vector3((i%3-1)*0.1,0.071-int(i/3)*0.12,0.12),Vector3(0.071,0.073,0.042),IVORY)
	echo = g.group(moving,Vector3(0.48,0,-13.4))
	g.cylinder(echo,Vector3(0,0.94,0),0.31,0.22,1.84,"171f1d")
	g.cylinder(echo,Vector3(-0.08,1.97,0),0.12,0.148,0.32,"282a24").rotation.z = 0.4
	for s in [-1,1]:
		g.line(echo,Vector3(s*0.21,1.76,0),Vector3(s*0.34,0.51,0),0.094,"191c1a")

func rooms():
	props.pharmacy()
	props.ward()
	props.radiology()
	props.maintenance()
	for s in [-1,1]:
		for z in [-13,-21]:
			fluorescent(5.81*s,z,true)
			light(Vector3(8.2*s,2.12,z),"82abbb" if s<0 else "ffc387",4.3,1.11)
		props.window(Vector3(9.69*s,2.05,-10.92),-s*PI/2)
	light(Vector3(5.72,2.02,-15.82),"8ebeb2",3.7,0.75)

func archive():
	for s in [-1,1]:
		for i in 3:
			for x in [4.4,7.63]:
				if x==4.4 and i==2 and s<0: continue
				props.files(Vector3(x*s,0,-27.21-4*i))
		fluorescent(s*5.9,-31.3,false,true)
	props.desk(Vector3(-5.3,0,-33.16))
	props.plaque(self,Vector3(0,2.82,-37.71),"DEPÓSITO   04",3.61,0.32,RED)
	props.bed(Vector3(0,0,-35.26),0.0)
	props.telephone(Vector3(0,1,-35.0))
	props.wet(Vector3(0,0,-32.31),7.6,10.58)
	light(Vector3(0,2.71,-35.04),"b8fadb",5.19,2.53)
	light(Vector3(0,2.27,-28.41),"f45334",4.67,1.92)
	leak = props.drip(Vector3(0,3.47,-35.0),115,1.81)
	props.drip(Vector3(-0.98,3.46,-18.91),14,0.13)
	props.drip(Vector3(1.44,3.46,-4.68),8,0.06)
