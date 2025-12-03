extends Resource
class_name DevT_VehicleData

@export_group("Visuals")
@export var chassis_mesh: PackedScene
@export var mesh_rotation_y: float = 0.0
@export var mesh_scale: float = 1.0

@export_group("Physics")
@export var mass: float = 1800.0
@export var engine_torque: float = 5000.0
@export var front_suspension_stiffness: float = 80.0
@export var rear_suspension_stiffness: float = 80.0
@export var center_of_mass_y: float = -0.5

@export_group("Handling")
@export var tire_friction: float = 2.0
@export var drift_factor: float = 0.5
@export var downforce: float = 10.0
@export_range(10, 60) var max_steering_angle: float = 30.0
@export var acceleration_power: float = 50.0
@export var top_speed_kph: float = 180.0
@export var brake_power: float = 40.0

@export_group("Suspension Damping")
@export var damping_compression: float = 0.8
@export var damping_relaxation: float = 0.9

@export_group("Wheel Alignment")
@export var front_wheel_pos: Vector3 = Vector3(1.0, 0.5, -1.5)
@export var rear_wheel_pos: Vector3 = Vector3(1.0, 0.5, 1.5)
