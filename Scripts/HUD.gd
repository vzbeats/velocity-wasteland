extends CanvasLayer

@onready var speed_label = $SpeedLabel
@onready var compass_label = $CompassLabel
@onready var mission_label = $MissionLabel
@onready var arrow = $ArrowPoly

var vehicle: VehicleBody3D

func _ready():
	# Find the vehicle in the main scene
	vehicle = get_tree().root.find_child("Interceptor", true, false)

func _process(delta):
	if vehicle:
		# Speed: Linear velocity length * 3.6 for KPH
		var kph = vehicle.linear_velocity.length() * 3.6
		speed_label.text = "SPEED: %d KPH" % int(kph)
		
		# Compass: 0=N, 90=W, 180=S, -90=E
		var y_rot = wrapf(vehicle.rotation_degrees.y, -180, 180)
		var direction = "N"
		
		if abs(y_rot) < 45:
			direction = "N"
		elif y_rot >= 45 and y_rot < 135:
			direction = "W"
		elif y_rot <= -45 and y_rot > -135:
			direction = "E"
		else:
			direction = "S"
			
		compass_label.text = direction

func update_mission_text(text: String):
	if mission_label:
		mission_label.text = text

func update_navigation(target_pos: Vector3):
	if not vehicle or not arrow: return
	
	# Calculate direction to target
	var to_target = target_pos - vehicle.global_position
	var distance = to_target.length()
	
	# Update distance text in mission label (append to existing text or separate?)
	# The request said: Update the distance text: 'TARGET: 450m'.
	# But MissionManager also calls update_mission_text.
	# Let's append distance to mission label or just handle it here if MissionManager doesn't overwrite constantly.
	# MissionManager calls update_mission_text every frame in _process.
	# So I should probably just let MissionManager handle the text, OR I can modify MissionManager to pass distance.
	# Or I can just append it here if I change how MissionManager calls it.
	# Actually, MissionManager calls `hud.update_mission_text("DELIVER! Time: %.1f" % mission_timer)`
	# I will append the distance here.
	
	mission_label.text += "\nTARGET: %d m" % int(distance)
	
	# Rotate arrow
	# We need the angle relative to the car's forward vector.
	# Car forward is -Z (Godot standard).
	
	var car_forward = - vehicle.global_transform.basis.z
	var to_target_flat = Vector3(to_target.x, 0, to_target.z).normalized()
	
	# Angle between car forward and target direction
	var angle = car_forward.signed_angle_to(to_target_flat, Vector3.UP)
	
	# Rotate arrow (TextureRect rotation is in degrees, clockwise positive)
	# signed_angle_to returns radians, positive for left (CCW) around UP?
	# Let's test. If target is left of forward, angle is positive.
	# TextureRect rotation: positive is clockwise.
	# So we might need to negate or adjust.
	# Actually, `signed_angle_to` with UP axis:
	# If B is to the left of A, returns positive angle.
	# If we want arrow to point left, we need negative rotation (CCW).
	# So `arrow.rotation = -angle` might be correct?
	# Wait, TextureRect rotation is in degrees.
	
	arrow.rotation = - angle # Radians are fine? No, TextureRect.rotation is float (radians in Godot 4? No, degrees in Inspector, radians in code? Let's check docs or assume radians for code property `rotation`, degrees for `rotation_degrees`).
	# Control nodes use `rotation` in radians.
	
	# However, if target is to the LEFT, angle is POSITIVE.
	# We want arrow to point LEFT (Counter-Clockwise).
	# In Godot 2D, positive rotation is Clockwise.
	# So to point Left (CCW), we need NEGATIVE rotation.
	# So `arrow.rotation = -angle` seems correct.
	# But wait, `signed_angle_to` returns angle from A to B.
	# If A is Forward, B is Left. Angle is Positive (CCW around UP).
	# We want 2D rotation to be Negative (CCW).
	# So `arrow.rotation = -angle` should work.
	# BUT, the arrow texture points UP by default.
	# If rotation is 0, it points UP.
	# If we want it to point LEFT (-90 deg), we set rotation to -PI/2.
	# If angle is PI/2 (Left), then -angle is -PI/2. Correct.
	
	arrow.rotation = - angle
