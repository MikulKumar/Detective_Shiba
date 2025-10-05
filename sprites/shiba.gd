extends CharacterBody2D

# Movement variables
@export var speed: float = 300.0
@export var acceleration: float = 1500.0
@export var friction: float = 600.0
#speed
@export var instant_stop: bool = true  # Set to false for sliding
@export var sprint_speed: float = 500.0
#stamina
@export var max_stamina: float = 5.0
@export var stamina_drain_rate: float = 1.0  # How fast stamina drains per second
@export var stamina_regen_rate: float = 0.5  # How fast stamina regens per second
var current_stamina: float = 5.0
var is_sprinting: bool = false
#footstep sound
@onready var footstep_sound = $foot as AudioStreamPlayer2D
@export var walk_footstep_interval: float = 0.4  # Seconds between steps when walking
@export var sprint_footstep_interval: float = 0.25  # Seconds between steps when sprinting
var footstep_timer: float = 0.0


@onready var animated_sprite = $AnimatedSprite2D
func _physics_process(delta: float) -> void:
	# Get input for 4-directional movement (no diagonals)
	var input_dir = Vector2.ZERO
	
	if Input.is_action_pressed("ui_right"):
		input_dir.x = 1
	elif Input.is_action_pressed("ui_left"):
		input_dir.x = -1
	elif Input.is_action_pressed("ui_down"):
		input_dir.y = 1
	elif Input.is_action_pressed("ui_up"):
		input_dir.y = -1
	
	# Handle stamina and sprinting
	var wants_to_sprint = Input.is_action_pressed("sprint") and input_dir != Vector2.ZERO
	
	if wants_to_sprint and current_stamina > 0:
		# Sprinting - drain stamina
		is_sprinting = true
		current_stamina -= stamina_drain_rate * delta
		current_stamina = max(current_stamina, 0)  # Don't go below 0
	else:
		# Not sprinting - regenerate stamina
		is_sprinting = false
		if current_stamina < max_stamina:
			current_stamina += stamina_regen_rate * delta
			current_stamina = min(current_stamina, max_stamina)  # Don't exceed max
	
	# Set speed based on sprinting
	var current_speed = sprint_speed if is_sprinting else speed
	
	# Apply acceleration or friction
	# Apply acceleration or friction
	# Apply acceleration or friction
	if input_dir != Vector2.ZERO:
		velocity = velocity.move_toward(input_dir * current_speed, acceleration * delta)
		play_walk_animation(input_dir, is_sprinting)
		
		# Footstep sounds
		if footstep_timer <= 0:
			print("Playing footstep sound")  # Debug line
			if footstep_sound:
				footstep_sound.play()
			# Reset timer based on sprint state
			if is_sprinting:
				footstep_timer = sprint_footstep_interval
			else:
				footstep_timer = walk_footstep_interval
		else:
			footstep_timer -= delta
	else:
		if instant_stop:
			velocity = Vector2.ZERO
		else:
			velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		play_idle_animation()
		# Reset timer when stopped
		footstep_timer = 0
	
	# Move the character
	move_and_slide()

func play_walk_animation(direction: Vector2, is_sprinting: bool = false):
	# Set animation speed
	if is_sprinting:
		animated_sprite.speed_scale = 1.5  # Play 1.5x faster when sprinting
	else:
		animated_sprite.speed_scale = 1.0  # Normal speed
	
	# Determine which direction animation to play
	if abs(direction.x) > abs(direction.y):
		# Horizontal movement
		if direction.x > 0:
			animated_sprite.play("right")
		else:
			animated_sprite.play("left")
	else:
		# Vertical movement
		if direction.y > 0:
			animated_sprite.play("down")
		else:
			animated_sprite.play("up")

func play_idle_animation():
	# If idle animation is playing and finished, switch to idle_loop
	if animated_sprite.animation == "idle" and not animated_sprite.is_playing():
		animated_sprite.play("idle_loop")
	# If not playing idle or idle_loop, start with idle
	elif animated_sprite.animation != "idle" and animated_sprite.animation != "idle_loop":
		animated_sprite.play("idle")


func _process(_delta):
	# Get all nodes in the "layering_objects" group
	var layering_objects = get_tree().get_nodes_in_group("layering_objects")
	
	# Update z-index for each object based on player position
	for obj in layering_objects:
		if obj is Sprite2D or obj is AnimatedSprite2D:
			if position.y < obj.global_position.y:
				obj.z_index = 10  # Object in front of player
			else:
				obj.z_index = 5  # Object behind player
