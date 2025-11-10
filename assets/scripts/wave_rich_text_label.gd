extends RichTextLabel

func _ready() -> void:
	State.game_round.reactive_changed.connect(func(_reactive):
		_reactive.value
		self.text = "[font=res://assets/fonts/Delius-Regular.ttf][font_size=20]Wave " + str(_reactive.value) + "  / 25"
		)
