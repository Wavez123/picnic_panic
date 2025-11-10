extends Timer
var total_time_in_secs : int = 0

func _on_timeout() -> void:
	total_time_in_secs += 1
	State.round_time.value = total_time_in_secs
	State.round_time.manually_emit()
