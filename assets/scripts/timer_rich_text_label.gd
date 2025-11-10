extends RichTextLabel

func _ready() -> void:
	State.round_time.reactive_changed.connect(func(_reactive):
		var total_time_in_secs = _reactive.value
		var m = int(total_time_in_secs / 60.0)
		var s = total_time_in_secs - m * 60
		self.text = "[font=res://assets/fonts/Delius-Regular.ttf][font_size=32]" + '%02d:%02d' % [m, s]
		)
