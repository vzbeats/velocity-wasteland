extends Camera3D

@export var target_path: NodePath
var target: Node3D

enum Mode {CHASE, FAR, BUMPER}
var current_mode = Mode.CHASE

var offsets = {
	Mode.CHASE: {"dist": 6.0, "height": 2.0, "fov": 75.0},
	Mode.FAR: {"dist": 10.0, "height": 4.0, "fov": 80.0},
	Mode.BUMPER: {"dist": 0.0, "height": 0.8, "fov": 90.0}
}

var current_dist = 6.0
var current_height = 2.0
var base_fov = 75.0

func _ready():
	if target_path:
		target = get_node(target_path)

func _physics_process(delta):
	if !target: return
	
	# Input: Change Camera
	if Input.is_action_just_pressed("change_camera"):
		_cycle_mode()
	
	# Update Target Values based on Mode
	var mode_data = offsets[current_mode]
	current_dist = lerp(current_dist, mode_data.dist, delta * 5.0)
	current_height = lerp(current_height, mode_data.height, delta * 5.0)
	base_fov = lerp(base_fov, mode_data.fov, delta * 5.0)
	
	# Follow Logic
	var target_pos = target.global_transform.origin
	var target_forward = - target.global_transform.basis.z
	
	# Bumper mode attaches directly, others trail behind
	var desired_pos = target_pos
	if current_mode == Mode.BUMPER:
		# Attached to hood/bumper, slightly forward
		desired_pos = target_pos + (target_forward * 1.5) + Vector3(0, current_height, 0)
		global_transform.origin = global_transform.origin.lerp(desired_pos, delta * 20.0) # Snap faster
	else:
		# Chase/Far
		desired_pos = target_pos - (target_forward * current_dist) + Vector3(0, current_height, 0)
		global_transform.origin = global_transform.origin.lerp(desired_pos, delta * 5.0)
	
	# Look at Logic
	var look_target = target_pos + (target_forward * 20.0)
	look_at(look_target, Vector3.UP)
	
	# Dynamic FOV (Juice)
	var speed = target.linear_velocity.length()
	# Max speed approx 50-60 m/s for this car config
	var speed_factor = clamp(speed / 60.0, 0.0, 1.0)
	fov = lerp(fov, base_fov + (speed_factor * 20.0), delta * 5.0)

func _cycle_mode():
	match current_mode:
		Mode.CHASE: current_mode = Mode.FAR
		Mode.FAR: current_mode = Mode.BUMPER
		Mode.BUMPER: current_mode = Mode.CHASE
