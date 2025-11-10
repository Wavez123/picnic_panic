extends Node3D

@export var ant_scene: PackedScene
@export var beetle_scene: PackedScene
@export var SEED: int
@export_range(5,30) var max_rounds : int = 20
var round_status = false

func _ready() -> void:
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	var current_seed = rng.randi_range(0,10000000)
	SEED = current_seed
	seed(SEED)
	State.game_seed.value = SEED
	State.game_round.reactive_changed.connect(func(_reactive): spawn_mobs(2*State.game_round.value))
	State.game_round.value = 1

func spawn_mobs(count : int):
	var beetle = beetle_scene.instantiate()

	var mob_spawn_location = get_node("SpawnPath/SpawnLocation")

	mob_spawn_location.progress_ratio = randf()
	beetle.position = mob_spawn_location.position
	beetle.name = "Beetle 1"
	add_child(beetle)
	for i in count:
		var ant = ant_scene.instantiate()
		
		mob_spawn_location = get_node("SpawnPath/SpawnLocation")
		
		mob_spawn_location.progress_ratio = randf()
		ant.position = mob_spawn_location.position
		ant.name = "Ant "+str(i)
		add_child(ant)

func _physics_process(delta: float) -> void:
	if State.game_round.value >= max_rounds:
		pass
	round_status = false
	for node in get_children():
		if node.is_in_group("enemy"):
			#print("enemy node found: " + node.name)
			round_status = true
			
	if round_status == false:
		State.game_round.value += 1
#State.round_time.reactive_changed.disconnect(func(_reactive):
	#for x in count:
		#if _reactive.value % 2 == 0:
			#var ant = ant_scene.instantiate()
			#
			#var mob_spawn_location = get_node("SpawnPath/SpawnLocation")
			#
			#mob_spawn_location.progress_ratio = randf()
			#ant.position = mob_spawn_location.position
			#add_child(ant)
		#)
