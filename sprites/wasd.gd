extends Sprite2D

func _ready():
	# Wait 5 seconds
	await get_tree().create_timer(5.0).timeout
	
	# Fade out over 1 second
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	await tween.finished
	
	# Delete the node
	queue_free()
