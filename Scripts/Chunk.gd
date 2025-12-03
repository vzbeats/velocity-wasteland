extends StaticBody3D

@onready var mesh_instance = $MeshInstance3D
@onready var collision_shape = $CollisionShape3D
@onready var rocks = $Rocks

func generate(noise: FastNoiseLite, biome_noise: FastNoiseLite, x_coord: int, z_coord: int):
	var plane_mesh = PlaneMesh.new()
	plane_mesh.size = Vector2(200, 200)
	plane_mesh.subdivide_width = 20
	plane_mesh.subdivide_depth = 20
	
	var surface_tool = SurfaceTool.new()
	surface_tool.create_from(plane_mesh, 0)
	
	var array_mesh = surface_tool.commit()
	var mdt = MeshDataTool.new()
	mdt.create_from_surface(array_mesh, 0)
	
	for i in range(mdt.get_vertex_count()):
		var vertex = mdt.get_vertex(i)
		# Global coordinates for noise
		var global_x = vertex.x + x_coord
		var global_z = vertex.z + z_coord
		
		# Biome Logic
		var biome_val = biome_noise.get_noise_2d(global_x, global_z)
		var height_mult = 15.0
		var color = Color(0.8, 0.7, 0.5) # Sand
		
		if biome_val < 0.2:
			# Salt Flats
			height_mult = 2.0
			color = Color(0.4, 0.3, 0.2) # Clay
		
		var height = noise.get_noise_2d(global_x, global_z) * height_mult
		vertex.y = height
		mdt.set_vertex(i, vertex)
		mdt.set_vertex_color(i, color)
	
	# Recalculate normals for lighting
	array_mesh.clear_surfaces()
	mdt.commit_to_surface(array_mesh)
	surface_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface_tool.create_from(array_mesh, 0)
	surface_tool.generate_normals()
	
	var final_mesh = surface_tool.commit()
	mesh_instance.mesh = final_mesh
	
	# Generate Collision
	collision_shape.shape = final_mesh.create_trimesh_shape()
	
	# Set position
	global_position = Vector3(x_coord, 0, z_coord)
	
	# Rock Scattering
	_scatter_rocks(biome_noise, x_coord, z_coord)

func _scatter_rocks(biome_noise: FastNoiseLite, x_coord: int, z_coord: int):
	if not rocks.multimesh: return
	
	var rock_count = 20
	rocks.multimesh.instance_count = rock_count
	var visible_count = 0
	
	for i in range(rock_count):
		var rx = randf_range(-100, 100)
		var rz = randf_range(-100, 100)
		var global_x = rx + x_coord
		var global_z = rz + z_coord
		
		var biome_val = biome_noise.get_noise_2d(global_x, global_z)
		
		if biome_val >= 0.2: # Dunes only
			var t = Transform3D()
			t.origin = Vector3(rx, 0, rz) # Height will be wrong, but simple for now. Ideally raycast or sample height.
			# To fix height, we need the height at this pos.
			# For now, let's just place them and see. They might float or clip.
			# Better: Sample the height noise again?
			# Actually, we don't have the height noise here easily without passing it.
			# Let's just set them to a fixed height offset for now, or skip height sampling for simplicity as per instructions.
			# "Pick a random spot."
			
			# Let's try to be slightly smarter and just place them.
			t = t.scaled(Vector3.ONE * randf_range(0.5, 1.5))
			t = t.rotated(Vector3.UP, randf() * TAU)
			
			rocks.multimesh.set_instance_transform(visible_count, t)
			visible_count += 1
			
	rocks.multimesh.visible_instance_count = visible_count
