extends RefCounted

# Shared meshes and materials. All dimensions are in metres.
const SURFACE = preload("res://assets/shaders/surface.gdshader")
const BEAM = preload("res://assets/shaders/beam.gdshader")
var materials := {}
var textures := {}
var cube := BoxMesh.new()
var glow_texture: Texture2D
var rng := RandomNumberGenerator.new()

func _init():
	rng.seed = 734
	for pattern in ["paint", "asphalt", "brick", "wood", "roof", "cement", "stripe", "tiles"]:
		var im := Image.create(64,64,false,Image.FORMAT_RGB8)
		var stains := FastNoiseLite.new()
		stains.seed = rng.randi_range(1,500)
		stains.frequency = 0.09
		for x in 64:
			for y in 64:
				var f := 0.84 + rng.randf_range(-0.095,0.095) + stains.get_noise_2d(x,y)*0.21
				match pattern:
					"brick":
						if y % 6 == 0 or (x+8*(int(y/6)%2))%16 == 0:
							f *= 0.55
						else:
							f *= 0.95 + sin(floor(y/6.0)*47.0+floor((x+8*(int(y/6)%2))/16.0))*0.12
					"wood", "roof":
						if y%8 == 0: f *= 0.42
						if y%8 == 1: f += 0.09
						f += sin(y*7.0)*0.045
					"asphalt": f += rng.randf_range(-0.12,0.12)
					"stripe":
						if rng.randf() < 0.21 or f < 0.76: f *= 0.25
					"tiles":
						if (int(x/16)+int(y/16))%2: f *= 0.57
						if x%16==0 or y%16==0: f *= 0.38
					"cement":
						if x == 0 or y == 0: f *= 0.43
				im.set_pixel(x,y,Color(f,f,f))
		im.generate_mipmaps()
		textures[pattern] = ImageTexture.create_from_image(im)
	var glow := Image.create(64,64,false,Image.FORMAT_RGBA8)
	for x in 64:
		for y in 64:
			var a := maxf(0,1.0-Vector2(x-31.5,y-31.5).length()/32.0)
			glow.set_pixel(x,y,Color(1,1,1,a*a*a))
	glow_texture = ImageTexture.create_from_image(glow)

func material(hex: String, pattern := "paint") -> Material:
	var key := hex+pattern
	if not materials.has(key):
		if pattern == "glow":
			var m := StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = Color(hex)
			materials[key] = m
		else:
			var m := ShaderMaterial.new()
			m.shader = SURFACE
			m.set_shader_parameter("tint", Color(hex))
			m.set_shader_parameter("tex", textures[pattern])
			m.set_shader_parameter("tile",0.46 if pattern=="tiles" else 0.65 if pattern in ["wood","brick","roof","cement"] else 0.32)
			m.set_shader_parameter("gloss",0.73 if pattern=="tiles" else 0.55 if pattern == "asphalt" else 0.12)
			materials[key] = m
	return materials[key]

func group(parent: Node, at: Vector3, yaw := 0.0) -> Node3D:
	var g := Node3D.new()
	parent.add_child(g)
	g.position = at
	g.rotation.y = yaw
	return g

func mesh(parent: Node, shape: Mesh, at: Vector3, mat: Material) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	obj.mesh = shape
	obj.material_override = mat
	parent.add_child(obj)
	obj.position = at
	return obj

func wall(parent: Node, at: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	parent.add_child(body)
	body.position = at
	return body

func box(parent: Node, at: Vector3, size: Vector3, hex: String, pattern := "paint", solid := false) -> MeshInstance3D:
	if solid: wall(parent,at,size)
	var b := mesh(parent,cube,at,material(hex,pattern))
	b.scale = size
	return b

func cylinder(parent: Node, at: Vector3, bottom: float, top: float, height: float, hex: String, sides := 8) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.radial_segments = sides
	c.rings = 0
	c.height = height
	c.bottom_radius = bottom
	c.top_radius = top
	return mesh(parent,c,at,material(hex))

func line(parent: Node, a: Vector3, b: Vector3, width: float, hex: String) -> MeshInstance3D:
	var d := b-a
	var obj := box(parent,(a+b)*0.5,Vector3(width,width,d.length()),hex)
	obj.quaternion = Quaternion(Vector3.BACK,d.normalized())
	return obj

func lettering(parent: Node, at: Vector3, words: String, size: float, hex := "e9dfb7") -> Label3D:
	var l := Label3D.new()
	l.text = words
	l.font_size = 48
	l.pixel_size = size/48.0
	l.outline_size = 0
	l.modulate = Color(hex)
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	l.double_sided = false
	parent.add_child(l)
	l.position = at
	return l

func halo(parent: Node, at: Vector3, radius: float, tint: Color) -> Sprite3D:
	var s := Sprite3D.new()
	s.texture = glow_texture
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.modulate = tint
	s.pixel_size = radius/32.0
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(s)
	s.position = at
	return s

func beam(parent: Node, at: Vector3, length: float, radius: float, tint: Color) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.radial_segments = 18
	c.height = length
	c.bottom_radius = radius
	c.top_radius = 0.04
	c.cap_bottom = false
	c.cap_top = false
	var mat := ShaderMaterial.new()
	mat.shader = BEAM
	mat.set_shader_parameter("color",tint)
	var cone := mesh(parent,c,at,mat)
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return cone

# Batch static geometry by cell and material. Keep the moving gate separate.
func batch_static(root: Node3D, movable: Node3D):
	var cells := {}
	for obj: MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
		if obj.mesh!=cube or movable.is_ancestor_of(obj): continue
		var key := [floori(obj.global_position.x/12),obj.material_override,floori(obj.global_position.z/12)]
		if not cells.has(key): cells[key] = []
		cells[key].append(obj)
	for list: Array in cells.values():
		if list.size()<3: continue
		var batch := MultiMeshInstance3D.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = cube
		mm.instance_count = list.size()
		batch.multimesh = mm
		batch.material_override = list[0].material_override
		root.add_child(batch)
		for i in list.size():
			mm.set_instance_transform(i,root.global_transform.affine_inverse()*list[i].global_transform)
			list[i].free()
