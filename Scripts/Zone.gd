extends Area3D

signal player_entered
signal package_picked_up(zone_id)
signal package_delivered(amount)

var package_scene = preload("res://Scenes/Package.tscn")

var zone_id: int = 0
var required_delivery_id: int = -1
var is_pickup: bool = false

func _ready():
	body_entered.connect(_on_body_entered)

func set_active(is_active: bool):
	visible = is_active
	set_deferred("monitoring", is_active)
	set_deferred("monitorable", is_active)

func setup_pickup(id: int):
	zone_id = id
	is_pickup = true
	# Visuals: Yellow for Pickup
	$CSGCylinder3D.material.albedo_color = Color(1, 1, 0, 0.3)
	$CSGCylinder3D.material.emission = Color(1, 1, 0, 1)

func setup_delivery(req_id: int):
	required_delivery_id = req_id
	is_pickup = false
	# Visuals: Green for Delivery
	$CSGCylinder3D.material.albedo_color = Color(0, 1, 0, 0.3)
	$CSGCylinder3D.material.emission = Color(0, 1, 0, 1)

func _on_body_entered(body):
	if body.name != "Interceptor":
		return
		
	if is_pickup:
		_handle_pickup(body)
	else:
		_handle_delivery(body)

func _handle_pickup(vehicle):
	print("Pickup Zone Entered. ID: ", zone_id)
	
	# Spawn Package
	var package = package_scene.instantiate()
	package.setup(zone_id)
	
	# Attach to vehicle
	var mount = vehicle.get_node_or_null("CargoMount")
	if mount:
		# Remove existing package if any
		if mount.get_child_count() > 0:
			mount.get_child(0).queue_free()
			
		mount.add_child(package)
		package.position = Vector3.ZERO
		package.rotation = Vector3.ZERO
		print("Package attached with ID: ", zone_id)
		
		package_picked_up.emit(zone_id)
		queue_free()

func _handle_delivery(vehicle):
	print("Delivery Zone Entered. Required ID: ", required_delivery_id)
	
	var mount = vehicle.get_node_or_null("CargoMount")
	if not mount:
		return
		
	# Check packages
	for child in mount.get_children():
		if child.get("delivery_id") != null:
			if child.delivery_id == required_delivery_id:
				print("Correct Package Delivered!")
				child.queue_free()
				package_delivered.emit(500)
				queue_free()
				return
			else:
				print("Wrong Package! Has: ", child.delivery_id, " Needed: ", required_delivery_id)
