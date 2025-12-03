@tool
extends VehicleBody3D

# Modular Stats
@export_range(1, 5) var engine_level: int = 1
@export_enum("stock", "racing", "offroad") var tire_type: String = "stock"

# DevT Configuration
@export var vehicle_config: Resource: set = apply_config

# Physics Constants
var base_torque = 4000.0
const TORQUE_PER_LEVEL = 1500.0
var steering_limit = 0.4 # About 23 degrees

# Debug
@onready var debug_readout = $DebugReadout

func apply_config(value):
	vehicle_config = value
	_update_car_from_tool()

func _update_car_from_tool():
	if not vehicle_config: return
	
	# Physics
	mass = vehicle_config.mass
	base_torque = vehicle_config.engine_torque
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0, vehicle_config.center_of_mass_y, 0)
	
	# Wheels
	# Fixed: Left is +X in Godot? No, Right is +X. Left is -X.
	# vehicle_config.front_wheel_pos.x is positive (1.0).
	# So Left Wheel should be -x. Right Wheel should be +x.
	var wheels = {
		"WheelFrontLeft": Vector3(-vehicle_config.front_wheel_pos.x, vehicle_config.front_wheel_pos.y, vehicle_config.front_wheel_pos.z),
		"WheelFrontRight": Vector3(vehicle_config.front_wheel_pos.x, vehicle_config.front_wheel_pos.y, vehicle_config.front_wheel_pos.z),
		"WheelRearLeft": Vector3(-vehicle_config.rear_wheel_pos.x, vehicle_config.rear_wheel_pos.y, vehicle_config.rear_wheel_pos.z),
		"WheelRearRight": Vector3(vehicle_config.rear_wheel_pos.x, vehicle_config.rear_wheel_pos.y, vehicle_config.rear_wheel_pos.z)
	}
	
	for child in get_children():
		if child is VehicleWheel3D:
			# Suspension Stiffness
			if "Front" in child.name:
				child.suspension_stiffness = vehicle_config.front_suspension_stiffness
			elif "Rear" in child.name:
				child.suspension_stiffness = vehicle_config.rear_suspension_stiffness
			
			# Damping
			child.suspension_travel = 0.2 # Ensure travel is set
			child.damping_compression = vehicle_config.damping_compression
			child.damping_relaxation = vehicle_config.damping_relaxation
			
			# Friction
			var friction = vehicle_config.tire_friction
			if "Rear" in child.name:
				friction *= vehicle_config.drift_factor
			child.wheel_friction_slip = friction
				
			if wheels.has(child.name):
				child.position = wheels[child.name]
				
	# Visuals
	var existing_chassis = get_node_or_null("DevT_Chassis")
	if existing_chassis:
		existing_chassis.queue_free()
		
	if vehicle_config.chassis_mesh:
		var chassis = vehicle_config.chassis_mesh.instantiate()
		chassis.name = "DevT_Chassis"
		add_child(chassis)
		chassis.rotation_degrees.y = vehicle_config.mesh_rotation_y
		chassis.scale = Vector3.ONE * vehicle_config.mesh_scale

func _ready():
	if not Engine.is_editor_hint():
		if GameManager.selected_vehicle:
			apply_config(GameManager.selected_vehicle)
		elif vehicle_config:
			_update_car_from_tool()

func _physics_process(delta):
	if Engine.is_editor_hint(): return

	# Arcade Input Logic
	# Throttle: W (Forward) / S (Reverse)
	var throttle = Input.get_axis("move_back", "move_forward")
	engine_force = throttle * vehicle_config.engine_torque * vehicle_config.acceleration_power
	
	# Steering: A (Left) / D (Right)
	# Godot Positive Steering = Left Turn.
	var steer_input = Input.get_axis("move_right", "move_left")
	var target_steer = steer_input * deg_to_rad(vehicle_config.max_steering_angle)
	steering = move_toward(steering, target_steer, delta * 5.0)
	
	# Debug & Stability
	if debug_readout:
		var speed_kph = linear_velocity.length() * 3.6
		debug_readout.text = 'Force: %d | Speed: %d' % [int(engine_force), int(speed_kph)]
		
	# Downforce
	if vehicle_config:
		apply_central_force(Vector3.DOWN * linear_velocity.length() * vehicle_config.downforce)

# Removed _apply_tire_physics as it's now handled by the tool config
