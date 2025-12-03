extends Node3D

func _ready():
	for i in range(20):
		var cube = MeshInstance3D.new()
		var mesh = BoxMesh.new()
		mesh.size = Vector3(10, 10, 10)
		cube.mesh = mesh
		
		# Random position range -200 to +200
		var x = randf_range(-200, 200)
		var z = randf_range(-200, 200)
		
		# y=5 so it sits on the ground (assuming ground is at y=0)
		cube.position = Vector3(x, 5, z)
		
		add_child(cube)
