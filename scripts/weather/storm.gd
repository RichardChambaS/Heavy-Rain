extends Node3D

var env := Environment.new()
var rain := CPUParticles3D.new()
var film := StandardMaterial3D.new()
var sun := DirectionalLight3D.new()
var elapsed := 0.0
var rain_scale := 1.0
var fog_bias := 0.0
var next_thunder := 24.0
var flash := 0.0
var fog_end := 35.0
var rising := false
var inside := false
const MIST := Color("829a99")

func _ready():
	var sky := WorldEnvironment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = MIST
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a7bec5")
	env.ambient_light_energy = 0.58
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 0.5
	env.fog_depth_end = fog_end
	env.fog_depth_curve = 0.94
	env.fog_density = 1.0
	env.fog_light_color = MIST
	env.fog_light_energy = 1.0
	sky.environment = env
	add_child(sky)
	add_child(sun)
	sun.rotation_degrees = Vector3(-47,-38,0)
	sun.light_color = Color("b4cad7")
	sun.light_energy = 0.44
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 27.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	var drop := BoxMesh.new()
	drop.size = Vector3(0.017,0.31,0.017)
	film.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	film.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	film.albedo_color = Color(0.75,0.84,0.87,0.25)
	drop.material = film
	rain.mesh = drop
	rain.amount = 1900
	rain.lifetime = 0.93
	rain.preprocess = 0.94
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(11,0.5,11)
	rain.direction = Vector3(-0.13,-1,0)
	rain.spread = 1.4
	rain.initial_velocity_min = 12
	rain.initial_velocity_max = 16
	rain.gravity = Vector3(0,-4,0)
	rain.particle_flag_align_y = true
	rain.local_coords = false
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain)

func reverse_rain(value: bool):
	if rising==value: return
	rising = value
	var sign_y := 1.0 if rising else -1.0
	rain.direction = Vector3(-0.13,sign_y,0)
	rain.gravity.y = sign_y*4.0
	rain.restart()

func set_interior(value: bool):
	inside = value
	sun.visible = not value
	rain.visible = not value and rain_scale>0
	rain.emitting = not value
	env.ambient_light_energy = 0.21 if value else 0.58
	env.ambient_light_color = Color("83a0a6") if value else Color("a7bec5")
	flash = 0
	if not value: rain.restart()

func follow(camera: Camera3D, dt: float):
	elapsed += dt
	if inside:
		fog_end = 25.5 + sin(elapsed*0.23)*0.9 + fog_bias*0.45
		env.fog_depth_end = fog_end
		camera.far = fog_end+5
		env.fog_light_color = Color("34494a")
		env.background_color = env.fog_light_color
		env.fog_light_energy = 0.94
		return
	var p := camera.global_position
	rain.global_position = p + Vector3(0.9,-p.y+0.1 if rising else 8.5,0) - camera.global_basis.z * 5.0
	# The east waterfront and the gates form thicker banks.
	var bank := maxf(smoothstep(5,21,p.x),smoothstep(17,34,-p.z))
	fog_end = lerpf(36,23,bank) + 1.4*sin(elapsed*0.19) + fog_bias
	env.fog_depth_end = fog_end
	camera.far = fog_end + 5.0
	env.fog_light_color = MIST.lerp(Color("788e98"),bank)
	env.background_color = env.fog_light_color
	rain.visible = rain_scale>0
	film.albedo_color.a = (0.295+sin(elapsed*0.42)*0.071)*rain_scale
	flash = maxf(0,flash-dt*3.2)
	sun.light_energy = 0.44 + flash*1.2
	env.fog_light_energy = 1.0 + flash*0.34
