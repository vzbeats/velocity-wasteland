extends Control

func _ready():
	$VBoxContainer/Btn_TukTuk.pressed.connect(_on_tuktuk_pressed)
	$VBoxContainer/Btn_Muscle.pressed.connect(_on_muscle_pressed)

func _on_tuktuk_pressed():
	var profile = load("res://Resources/TukTuk_Profile.tres")
	if profile:
		GameManager.selected_vehicle = profile
		get_tree().change_scene_to_file("res://Scenes/World.tscn")
	else:
		print("Error: TukTuk profile not found!")

func _on_muscle_pressed():
	var profile = load("res://Resources/MuscleBuggy_Stats.tres")
	if profile:
		GameManager.selected_vehicle = profile
		get_tree().change_scene_to_file("res://Scenes/World.tscn")
	else:
		print("Error: Muscle Buggy profile not found!")
