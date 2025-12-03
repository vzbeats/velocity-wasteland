extends Node

var zone_scene = preload("res://Scenes/Zone.tscn")
var vehicle: Node3D
var hud: Node

# Dictionary to map mission_id -> Delivery Zone Node
var active_missions = {}
var credits = 0

func _ready():
	vehicle = get_tree().root.find_child("Interceptor", true, false)
	hud = get_tree().root.find_child("HUD", true, false)
	
	# Start first mission after a short delay
	await get_tree().create_timer(1.0).timeout
	start_new_mission()

func _process(delta):
	# Optional: Update HUD distance if we have an active target
	# For now, we update navigation via signals, but we could update distance text here.
	pass

func start_new_mission():
	var mission_id = randi() % 1000
	print("Starting Mission ID: ", mission_id)
	
	# Step 1: Spawn Pickup Zone
	var pickup = zone_scene.instantiate()
	add_child(pickup)
	pickup.setup_pickup(mission_id)
	pickup.set_active(true)
	
	# Position Pickup (Random near player)
	if vehicle:
		var angle = randf() * TAU
		var dir = Vector3(sin(angle), 0, cos(angle))
		var spawn_pos = vehicle.global_position + (dir * 100.0) # 100m away
		spawn_pos.y = 0
		pickup.global_position = spawn_pos
		
		# Update HUD for Pickup
		if hud:
			hud.update_navigation(pickup.global_position)
			hud.update_mission_text("GO TO PICKUP %d" % mission_id)
	
	# Step 2: Spawn Delivery Zone (Inactive)
	var delivery = zone_scene.instantiate()
	add_child(delivery)
	delivery.setup_delivery(mission_id)
	delivery.set_active(false) # Invisible/Inactive
	
	# Position Delivery (150.0m away - Debug Range)
	if vehicle:
		var angle = randf() * TAU
		var dir = Vector3(sin(angle), 0, cos(angle))
		var spawn_pos = vehicle.global_position + (dir * 150.0)
		spawn_pos.y = 0
		delivery.global_position = spawn_pos
		
		# Debug Line
		_draw_debug_line(pickup.global_position, delivery.global_position)
	
	# Step 3: Link in Dictionary
	active_missions[mission_id] = delivery
	
	# Connect signals
	pickup.package_picked_up.connect(_on_pickup_success)
	delivery.package_delivered.connect(_on_delivery_success)

func _draw_debug_line(start: Vector3, end: Vector3):
	# Remove old line if exists
	var old_line = get_node_or_null("DebugLine")
	if old_line: old_line.queue_free()
	
	var mesh = ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	mesh.surface_set_color(Color(1, 0, 0))
	mesh.surface_add_vertex(start)
	mesh.surface_add_vertex(end)
	mesh.surface_end()
	
	var mi = MeshInstance3D.new()
	mi.name = "DebugLine"
	mi.mesh = mesh
	
	# Create a StandardMaterial3D for visibility (unshaded, red)
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1, 0, 0)
	mi.material_override = mat
	
	add_child(mi)

func _on_pickup_success(mission_id):
	print("Pickup Success for Mission: ", mission_id)
	
	if active_missions.has(mission_id):
		var delivery_zone = active_missions[mission_id]
		if is_instance_valid(delivery_zone):
			delivery_zone.set_active(true)
			
			if hud:
				hud.update_mission_text("DELIVERY REVEALED! GO!")
				hud.update_navigation(delivery_zone.global_position)
		else:
			print("Error: Delivery Zone invalid for mission ", mission_id)
	else:
		print("Error: No active mission found for ID ", mission_id)

func _on_delivery_success(amount):
	credits += amount
	print("Mission Success! Credits: ", credits)
	
	if hud:
		hud.update_mission_text("SUCCESS! +%d CR" % amount)
	
	# Wait and start new mission
	await get_tree().create_timer(3.0).timeout
	start_new_mission()
