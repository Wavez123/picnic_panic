extends Node3D

# --- Configuration Properties ---
# Multiplier for click-and-drag pan. Reduced drag_speed to make it less sensitive.
@export var drag_speed: float = 3.0
@export var zoom_speed: float = 0.5   # Speed for mouse wheel/trigger zoom
@export_range(5,40,0.25) var movement_speed: float = 20.0 # Speed of keyboard/joystick panning (WASD/Left Stick)
@export var min_zoom_distance: float = 5.0 # Closest the camera can be (local Y of Camera3D)
@export var max_zoom_distance: float = 30.0 # Farthest the camera can be (local Y of Camera3D)

# --- Node References ---
@onready var camera_node: Camera3D = %Camera3D
@onready var rayshapecast: ShapeCast3D = $SubViewportContainer/SubViewport/ShapeCast3D 
# Assuming 'State' and 'damage' are defined elsewhere, keep the variable definition
var damage = 1 # Placeholder damage value (Replace 10 with State.player_damage.value if defined)

# --- State Variables ---
var is_dragging: bool = false
var drag_plane_origin: Vector3 = Vector3.ZERO # Stores the raycast hit point on drag start

# --- Core Logic ---

func _ready():
	# Set the default input mode to CAPTURED/hidden for clean movement
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	# Ensure camera is slightly back from the pivot point for initial zoom
	camera_node.position.y = (min_zoom_distance + max_zoom_distance) / 2.0

# Handles instantaneous events (clicks, key presses, mouse button state)
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause_kb") or event.is_action_pressed(&"pause_gp"):
		toggle_pause()

func toggle_pause() -> void:
	get_tree().paused = !get_tree().paused

func _unhandled_input(event: InputEvent) -> void:
	# 2. CLICK-AND-DRAG PAN (Middle Mouse Button)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_MIDDLE:
		if event.pressed:
			is_dragging = true
			# Confine mouse when dragging for smooth panning
			Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED) 
			# Capture the world position where the mouse ray hits the ground/map
			drag_plane_origin = _get_raycast_hit_point(event.position)
		else:
			is_dragging = false
			# Restore cursor to CAPTURED mode after drag
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		return

	# 3. ZOOM (Mouse Wheel Events)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_UP:
		_handle_zoom(-zoom_speed) # Negative delta moves closer (Zoom In)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_handle_zoom(zoom_speed) # Positive delta moves farther (Zoom Out)
	
	# 4. ACTION (Left Mouse Button)
	# The controller action (Joy Button South) will be handled in _physics_process
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_handle_action()

# Use _physics_process for continuous, frame-rate independent updates (movement, triggers)
func _physics_process(delta: float) -> void:
	# 1. Handle Continuous Zoom (Triggers)
	var zoom_axis = Input.get_axis("zoom_out", "zoom_in") # Left Trigger (neg) to Right Trigger (pos)
	if zoom_axis != 0.0:
		_handle_zoom(zoom_axis * zoom_speed)
	
	# 2. Handle Continuous Pan (Joystick/WASD)
	_handle_continuous_pan(delta)

	# 3. Handle Drag Pan (Mouse Movement)
	if is_dragging:
		_handle_drag_pan()
		
	# 4. Handle Controller Action (South Button)
	if Input.is_action_just_pressed("action_button_kb") or Input.is_action_just_pressed("action_button_gp"):
		_handle_action()
	
	_clamp_position()
#var move_dir: Vector2 = Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")

# --- Helper Functions ---

# Handles the 'action' button press logic (LMB or Controller South Button)
func _handle_action() -> void:
	# This logic is correct for checking for collisions and applying damage
	print("Action Fired (Smashing)")
	if rayshapecast.is_colliding():
		for i in range(rayshapecast.get_collision_count()):
			var collider = rayshapecast.get_collider(i)
			print(collider)
			if collider.is_in_group("enemy"):
				# Assuming 'hit' is a method on the enemy node
				# Note: You may want to call this on the collider itself if it's the enemy
				collider.hit(damage) 

# Adjusts the Camera3D's local Y position (height) for zoom.
func _handle_zoom(delta: float) -> void:
	# Get current Y position of the child camera relative to this parent Node3D
	var new_y = camera_node.position.y + delta
	
	# Clamp the zoom distance using the camera's local Y position
	new_y = clamp(new_y, min_zoom_distance, max_zoom_distance)
	
	# Apply the new zoom
	camera_node.position.y = new_y

# Handles WASD/Joystick movement for panning (translates the parent Node3D)
func _handle_continuous_pan(delta: float) -> void:
	# Get combined movement vector from WASD and Left Joystick
	var move_dir = Vector2.ZERO
	var move_dir_kb: Vector2 = Input.get_vector("move_left_kb", "move_right_kb", "move_forward_kb", "move_backward_kb")
	var move_dir_gp: Vector2 = Input.get_vector("move_left_gp", "move_right_gp", "move_forward_gp", "move_backward_gp")
	if move_dir_kb == Vector2.ZERO:
		move_dir = move_dir_gp
	elif move_dir_gp == Vector2.ZERO:
		move_dir = move_dir_kb
	
	if move_dir != Vector2.ZERO:
		rayshapecast
		# Panning speed is adjusted by the camera's current zoom height
		var pan_multiplier = camera_node.position.y / 15.0 
		
		# Calculate movement vector based on the parent Node3D's orientation (self)
		var input_dir = (camera_node.transform.basis * Vector3(move_dir.x, 0, -move_dir.y)).normalized() # -move_dir.y because up/forward is usually negative Z
		
		# Apply movement to the parent Node3D (self)
		camera_node.translate(input_dir * movement_speed * pan_multiplier * delta)
		rayshapecast.global_position.x = camera_node.global_position.x
		rayshapecast.global_position.z = camera_node.global_position.z

# Handles the click-and-drag movement (Middle Mouse Button)
func _handle_drag_pan() -> void:
	# Raycast again to find where the mouse is pointing NOW
	var current_hit_point = _get_raycast_hit_point(get_viewport().get_mouse_position())
	
	if current_hit_point != Vector3.ZERO:
		# Calculate the vector from the initial hit point (origin) to the current hit point.
		var drag_vector = drag_plane_origin - current_hit_point
		
		# Move the entire camera controller (the parent Node3D, self)
		# We apply the drag vector directly for a "sticky" map feel.
		camera_node.global_position += drag_vector

		# Re-set the drag_plane_origin to the new hit point after moving the camera
		drag_plane_origin = _get_raycast_hit_point(get_viewport().get_mouse_position())

func _clamp_position():
	camera_node.global_position.x = clamp(camera_node.global_position.x, -105, 105)
	camera_node.global_position.z = clamp(camera_node.global_position.z, -105, 105)

# Casts a ray from the mouse position into the 3D world to find a hit point on the map.
func _get_raycast_hit_point(mouse_pos: Vector2) -> Vector3:
	# The raycast must originate from the child Camera3D node
	var ray_origin = camera_node.project_ray_origin(mouse_pos)
	var ray_direction = camera_node.project_ray_normal(mouse_pos)

	# Use PhysicsDirectSpaceState to perform the raycast
	var space = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_origin + ray_direction * 1000)
	
	# IMPORTANT: Add a collider (like a StaticBody3D with a CollisionShape) to your map/ground
	# or this raycast will return empty!
	query.collide_with_areas = true
	query.collide_with_bodies = true
	
	var result = space.intersect_ray(query)

	if result.is_empty():
		return Vector3.ZERO
	else:
		return result.position
