extends MeshInstance3D

@onready var mainCamera: Camera3D = %Camera3D

func _ready() -> void:
	pass
	
func _physics_process(delta: float) -> void:
	self.position = Vector3(mainCamera.position.x, self.position.y, mainCamera.position.z)
	
