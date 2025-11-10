extends RichTextLabel

func _ready() -> void:
	text = "[font=res://assets/fonts/Delius-Regular.ttf][font_size=32]Health: " + str(State.food_health.value) + "/100"
	State.food_health.reactive_changed.connect(func(_reactive):	text = "[font=res://assets/fonts/Delius-Regular.ttf][font_size=32]Health: " + str(State.food_health.value) + "/100")
