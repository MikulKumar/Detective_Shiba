extends CanvasLayer

var  button_type = null 

func _on_story_mode_pressed() -> void:
	button_type = "story"
	$fade_transition.show()
	$fade_transition/fade_timer.start()
	$fade_transition/AnimationPlayer.play("fade_in")


func _on_free_play_pressed() -> void:
	button_type = "free"
	$fade_transition.show()
	$fade_transition/fade_timer.start()
	$fade_transition/AnimationPlayer.play("fade_in")


func _on_fade_timer_timeout() -> void:
	if button_type == "story":
		get_tree().change_scene_to_file("res://sprites/main.tscn")
	elif button_type == "free":
		get_tree().change_scene_to_file("res://sprites/main.tscn")
