extends CharacterBody2D

@export var speed: float = 200.0

var last_dir := Vector2.DOWN  # remember last facing for idle
@onready var animator := $Sprite2D/AnimationPlayer
func _physics_process(_delta):
	# Get Inputs
	var dir := Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)
	# If we are moving
	if dir != Vector2.ZERO:
		dir = dir.normalized()
		velocity = dir * speed
		
		# Choose anim by dominant axis
		if abs(dir.x) > abs(dir.y):
			if dir.x > 0:
				# unflip the character
				$Sprite2D.flip_h = false;
				last_dir = Vector2.RIGHT;
			else:
				# flip the character
				$Sprite2D.flip_h = true;
				last_dir = Vector2.LEFT;
			_play_walk("right");
		else:
			if dir.y > 0:
				_play_walk("down");
				last_dir = Vector2.DOWN;
			else:
				_play_walk("up");
				last_dir = Vector2.UP;
	else:
		velocity = Vector2.ZERO;
		animator.stop()
	
	move_and_slide()

func _play_walk(side: String):
	var anim_name := "walk_%s" % side
	animator.play(anim_name)

		
