extends CanvasLayer

@onready var slider_friction = $Panel/VBoxContainer/HBox_Friction/Slider
@onready var label_friction = $Panel/VBoxContainer/HBox_Friction/Value
@onready var slider_stiffness = $Panel/VBoxContainer/HBox_Stiffness/Slider
@onready var label_stiffness = $Panel/VBoxContainer/HBox_Stiffness/Value
@onready var slider_damping = $Panel/VBoxContainer/HBox_Damping/Slider
@onready var label_damping = $Panel/VBoxContainer/HBox_Damping/Value
@onready var slider_downforce = $Panel/VBoxContainer/HBox_Downforce/Slider
@onready var label_downforce = $Panel/VBoxContainer/HBox_Downforce/Value
@onready var slider_steering = $Panel/VBoxContainer/HBox_Steering/Slider
@onready var label_steering = $Panel/VBoxContainer/HBox_Steering/Value
@onready var slider_accel = $Panel/VBoxContainer/HBox_Accel/Slider
@onready var label_accel = $Panel/VBoxContainer/HBox_Accel/Value
@onready var slider_top_speed = $Panel/VBoxContainer/HBox_TopSpeed/Slider
@onready var label_top_speed = $Panel/VBoxContainer/HBox_TopSpeed/Value

var car: VehicleBody3D

func _ready():
	# Find player car (assuming it's named "Interceptor" or in group "Player")
	# For now, let's look for Interceptor directly as per previous scripts
	car = get_tree().root.find_child("Interceptor", true, false)
	
	if car and car.vehicle_config:
		# Initialize sliders with current values
		slider_friction.value = car.vehicle_config.tire_friction
		slider_stiffness.value = car.vehicle_config.front_suspension_stiffness # Use front as base
		slider_damping.value = car.vehicle_config.damping_compression
		slider_downforce.value = car.vehicle_config.downforce
		slider_steering.value = car.vehicle_config.max_steering_angle
		slider_accel.value = car.vehicle_config.acceleration_power
		slider_top_speed.value = car.vehicle_config.top_speed_kph
		_update_labels()

func _process(delta):
	if not car:
		car = get_tree().root.find_child("Interceptor", true, false)
		if car and car.vehicle_config:
			_ready() # Re-init if car found late

func _update_labels():
	label_friction.text = "%.1f" % slider_friction.value
	label_stiffness.text = "%.1f" % slider_stiffness.value
	label_damping.text = "%.2f" % slider_damping.value
	label_downforce.text = "%.1f" % slider_downforce.value
	label_steering.text = "%.0f" % slider_steering.value
	label_accel.text = "%.0f" % slider_accel.value
	label_top_speed.text = "%.0f" % slider_top_speed.value

func _on_friction_changed(value):
	if car and car.vehicle_config:
		car.vehicle_config.tire_friction = value
		car._update_car_from_tool()
	_update_labels()

func _on_stiffness_changed(value):
	if car and car.vehicle_config:
		car.vehicle_config.front_suspension_stiffness = value
		car.vehicle_config.rear_suspension_stiffness = value # Set both for simplicity in tuner
		car._update_car_from_tool()
	_update_labels()

func _on_damping_changed(value):
	if car and car.vehicle_config:
		car.vehicle_config.damping_compression = value
		car.vehicle_config.damping_relaxation = value + 0.1 # Keep relaxation slightly higher
		car._update_car_from_tool()
	_update_labels()

func _on_downforce_changed(value):
	if car and car.vehicle_config:
		car.vehicle_config.downforce = value
	_update_labels()

func _on_steering_changed(value):
	if car and car.vehicle_config:
		car.vehicle_config.max_steering_angle = value
	_update_labels()

func _on_accel_changed(value):
	if car and car.vehicle_config:
		car.vehicle_config.acceleration_power = value
	_update_labels()

func _on_top_speed_changed(value):
	if car and car.vehicle_config:
		car.vehicle_config.top_speed_kph = value
	_update_labels()
