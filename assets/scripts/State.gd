extends Node

var game_volume : ReactiveInt = ReactiveInt.new(100)
var food_health : ReactiveInt = ReactiveInt.new(100)

var game_seed : ReactiveInt = ReactiveInt.new(0)
var game_round : ReactiveInt = ReactiveInt.new(0)
var round_time : ReactiveInt = ReactiveInt.new(1)

var player_currency : ReactiveInt = ReactiveInt.new(0)
var player_damage : ReactiveInt = ReactiveInt.new(1)
var player_cards : ReactiveArray = ReactiveArray.new()

func _init() -> void:
	# Setting up some heroes for testing purposes...
	pass
