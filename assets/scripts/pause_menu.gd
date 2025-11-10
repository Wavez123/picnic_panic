extends Panel
@export var transition_type : Tween.TransitionType

func _notification(what: int) -> void:
	match what:
		Node.NOTIFICATION_PAUSED:
			hide()
			$VBoxContainer2.hide()
			$InputSettings.hide()
		Node.NOTIFICATION_UNPAUSED:
			size.x = 210.0
			show()
			$VBoxContainer/ResumeButton.grab_focus()

func _on_resume_button_pressed() -> void:
	get_tree().paused = !get_tree().paused

func _on_settings_button_pressed() -> void:
	$InputSettings.hide()
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(self, "size", Vector2(480.0, 400.0), 1).set_trans(transition_type)
	$VBoxContainer2.show()
# default size x 100.0 y 343.0
func _on_controls_button_pressed() -> void:
	$VBoxContainer2.hide()
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(self, "size", Vector2(578.0, 400.0), 1).set_trans(transition_type)
	$InputSettings.show()
	#size.x = 193.0 initial_size
	# size.x = 478.0 settings slide out size

func _on_main_menu_button_pressed() -> void:
	pass # Replace with function body.

func _on_quit_button_2_pressed() -> void:
	get_tree().quit()
