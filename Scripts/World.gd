extends Node3D

func _ready():
	generate_terrain()

func generate_terrain():
	var noise = FastNoiseLite.new()
	noise.seed = randi()
	noise.frequency = 0.02
	noise.noise_type = FastNoiseLite.TYPE_PERLIN

	var size = 200
	var subdiv = 100
	var step = float(size) / subdiv

	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for z in range(subdiv + 1):
		for x in range(subdiv + 1):
			var x_pos = (x * step) - (size / 2.0)
			var z_pos = (z * step) - (size / 2.0)
			var y_pos = noise.get_noise_2d(x_pos, z_pos) * 5.0
			
			st.set_uv(Vector2(x, z) / subdiv)
			st.add_vertex(Vector3(x_pos, y_pos, z_pos))

	for z in range(subdiv):
		for x in range(subdiv):
			var i = z * (subdiv + 1) + x
			st.add_index(i)
			st.add_index(i + 1)
			st.add_index(i + subdiv + 1)
			
			st.add_index(i + subdiv + 1)
			st.add_index(i + 1)
			st.add_index(i + subdiv + 2)

	st.generate_normals()
	var mesh = st.commit()

	var mesh_instance = MeshInstance3D.new()
	mesh_instance.mesh = mesh
	# Add a simple material
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.6, 0.5, 0.3) # Sandy
	mesh_instance.material_override = material
	add_child(mesh_instance)

	var static_body = StaticBody3D.new()
	var collision_shape = CollisionShape3D.new()
	var shape = ConcavePolygonShape3D.new()
	shape.set_faces(mesh.get_faces())
	collision_shape.shape = shape
	static_body.add_child(collision_shape)
	add_child(static_body)
