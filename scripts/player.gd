extends CharacterBody2D

@export var speed: float = 200.0

@onready var animator: AnimationPlayer = $Sprite2D/AnimationPlayer
@onready var sprite: Sprite2D = $Sprite2D

var last_side := "down"  # "left"|"right"|"up"|"down"

func _physics_process(_delta):
	# 1) Update last_side based on JUST-PRESSED keys (captures user intent order)
	if Input.is_action_just_pressed("ui_left"):
		last_side = "left"
	elif Input.is_action_just_pressed("ui_right"):
		last_side = "right"
	elif Input.is_action_just_pressed("ui_up"):
		last_side = "up"
	elif Input.is_action_just_pressed("ui_down"):
		last_side = "down"

	# 2) Gather movement input
	var dir := Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)

	if dir != Vector2.ZERO:
		dir = dir.normalized()
		velocity = dir * speed

		var side_for_anim := _pick_side_for_animation(dir)
		_play_walk(side_for_anim)
	else:
		velocity = Vector2.ZERO
		animator.stop()

	move_and_slide()

func _pick_side_for_animation(dir: Vector2) -> String:
	# If diagonal, prefer the last pressed direction—BUT only if that key is still held.
	if dir.x != 0.0 and dir.y != 0.0:
		if _is_side_currently_pressed(last_side):
			return last_side
		# Fallback: if last_side not held anymore, pick by current nonzero axis
		# This preserves responsiveness when keys change quickly.
	# Non-diagonal (or fallback)
	if abs(dir.x) > abs(dir.y):
		return "right" if dir.x > 0.0 else "left"
	else:
		return "down" if dir.y > 0.0 else "up"

func _is_side_currently_pressed(side: String) -> bool:
	match side:
		"left":  return Input.is_action_pressed("ui_left")
		"right": return Input.is_action_pressed("ui_right")
		"up":    return Input.is_action_pressed("ui_up")
		"down":  return Input.is_action_pressed("ui_down")
		_:       return false

func _play_walk(side: String) -> void:
	# Handle horizontal flip if you only have a right-facing row
	if side == "left":
		sprite.flip_h = true
		animator.play("walk_right")  # reuse right-facing anim mirrored
	elif side == "right":
		sprite.flip_h = false
		animator.play("walk_right")
	else:
		# Vertical rows: no flip
		sprite.flip_h = false
		animator.play("walk_%s" % side)
