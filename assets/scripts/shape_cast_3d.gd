extends ShapeCast3D

@onready var camera = %Camera3D
@export_range(0.5, 20 , 0.5) var radius
@export_range(0.1, 1.0, 0.1, "or_greater") var aim_sens: float = 0.1
var aim_dir: Vector2 # Input direction for look/aim


func _ready() -> void:
	self.position = Vector3(%Camera3D.position.x, self.position.y, %Camera3D.position.z)
	self.radius = radius
	if $MeshInstance3D.mesh:
		print("Mesh resource found!")
	else:
		print("No mesh assigned to this MeshInstance3D.")
#	$MeshInstance3D.mesh.set_top_radius = radius
#	$MeshInstance3D.mesh.set_bottom_radius = radius

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		_handle_mouse()
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion:
		_handle_joystick()
	elif event is InputEventScreenTouch or event is InputEventScreenDrag:
		# This event originated from a touchscreen
		print("Touchscreen input detected!")

func change_size(size : float):
	self.radius = size
	#$MeshInstance3D.mesh.set_top_radius = size
	#$MeshInstance3D.mesh.set_bottom_radius = size

func _handle_mouse():
	camera = get_viewport().get_camera_3d()
	var mouse_pos = get_viewport().get_mouse_position()
	var ray_origin = camera.project_ray_origin(mouse_pos)
	var ray_normal = camera.project_ray_normal(mouse_pos)

	var plane := Plane(Vector3.UP)

	var intersection = plane.intersects_ray(ray_origin,ray_normal)
	#var ray_end = ray_origin + ray_normal * 150
	global_position.x = intersection.x
	global_position.z = intersection.z
	
func _handle_joystick():
	var joypad_dir: Vector2 = Input.get_vector(&"aim_left", &"aim_right", &"aim_up", &"aim_down")
	if joypad_dir.length() > 0:
		aim_dir += joypad_dir
		self.position.x += aim_dir.x * aim_sens
		self.position.z += aim_dir.y * aim_sens
		aim_dir = Vector2.ZERO
