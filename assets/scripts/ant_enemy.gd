extends CharacterBody3D

var target = null
var hp  = 1.0
var state_machine

@export_range(0.1, 4.0, 0.1) var SPEED = 3
const ATTACK_RANGE = 2
const DAMAGE = 1.0

@export var target_path : NodePath

@onready var nav_agent = $NavigationAgent3D
@onready var anim_tree = $AnimationTree
@onready var collisionshape = $CollisionShape3D

func _ready() -> void:
	var foods = get_tree().get_nodes_in_group("food")
	target = foods[randi_range(0,foods.size()-1)]
	state_machine = anim_tree.get("parameters/playback")
	
func _physics_process(delta: float) -> void:
	match state_machine.get_current_node():
		"Idle":
			anim_tree.set("parameters/conditions/is_walking", true)
		"walk":
			if is_instance_valid(target):
				velocity = Vector3.ZERO
				nav_agent.set_target_position(target.global_position)
				var next_nav_point = nav_agent.get_next_path_position()
				velocity = (next_nav_point - global_position).normalized() * SPEED
				look_at(Vector3(next_nav_point.x, global_position.y, next_nav_point.z), Vector3.UP)
				if target_in_range():
					anim_tree.set("parameters/conditions/is_attacking", true)
				else:
					move_and_slide()
		"bite":
			if is_instance_valid(target):
				anim_tree.set("parameters/conditions/is_walking", !target_in_range())
				look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
		"smash":
			anim_tree.set("parameters/conditions/is_dead", true)

func target_in_range():
	return position.distance_to(target.global_position) < ATTACK_RANGE

func hit_food():
	if is_instance_valid(target):
		if target.health <= DAMAGE:
			var newDamage = target.health
			var foods = get_tree().get_nodes_in_group("food")
			target._hit(newDamage)
			target = foods[randi_range(0,foods.size()-1)]
		else:
			target._hit(DAMAGE)
	
func hit(damage):
	hp -= damage
	if hp <= 0:
		anim_tree.set("parameters/conditions/is_dead", true)
		State.player_currency.value += 1
		self.remove_from_group("enemy")
		$MeshInstance3D.visible = false

	else:
		pass
