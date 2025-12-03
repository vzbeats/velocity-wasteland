extends Node

var chunk_scene = preload("res://Scenes/Chunk.tscn")
var noise = FastNoiseLite.new()
var biome_noise = FastNoiseLite.new()
var vehicle: Node3D
var active_chunks = {} # Map "x,z" -> Chunk Node
var chunk_size = 200
var render_distance = 1 # 1 chunk radius (3x3 grid)

func _ready():
	vehicle = get_tree().root.find_child("Interceptor", true, false)
	
	noise.seed = randi()
	noise.frequency = 0.002
	noise.fractal_octaves = 3
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	
	biome_noise.seed = randi()
	biome_noise.frequency = 0.001
	biome_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	biome_noise.fractal_type = FastNoiseLite.FRACTAL_FBM

func _process(delta):
	if not vehicle: return
	
	var p_pos = vehicle.global_position
	var current_x = int(round(p_pos.x / chunk_size))
	var current_z = int(round(p_pos.z / chunk_size))
	
	# Spawn chunks in grid
	for x in range(current_x - render_distance, current_x + render_distance + 1):
		for z in range(current_z - render_distance, current_z + render_distance + 1):
			var key = "%d,%d" % [x, z]
			if not active_chunks.has(key):
				spawn_chunk(x, z)
				
	# Remove far chunks
	var keys_to_remove = []
	for key in active_chunks:
		var parts = key.split(",")
		var cx = int(parts[0])
		var cz = int(parts[1])
		
		if abs(cx - current_x) > render_distance or abs(cz - current_z) > render_distance:
			keys_to_remove.append(key)
			
	for key in keys_to_remove:
		active_chunks[key].queue_free()
		active_chunks.erase(key)

func spawn_chunk(x_grid, z_grid):
	var chunk = chunk_scene.instantiate()
	add_child(chunk)
	chunk.generate(noise, biome_noise, x_grid * chunk_size, z_grid * chunk_size)
	active_chunks["%d,%d" % [x_grid, z_grid]] = chunk
