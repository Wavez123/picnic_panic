extends RichTextLabel

func _ready() -> void:
	text = "[font=res://assets/fonts/Delius-Regular.ttf][font_size=32]Acorns: " + str(State.player_currency.value)
	State.player_currency.reactive_changed.connect(func(_reactive):	text = "[font=res://assets/fonts/Delius-Regular.ttf][font_size=32]Acorns: " + str(State.player_currency.value))
