extends CharacterBody2D

@export var speed: float = 80.0
@export var stop_radius: float = 50        # how close before stopping (pixels)
@export var player_path: NodePath            # assign your Player here in the Inspector

@onready var player: Node2D = get_node_or_null(player_path)
@onready var sprite: Sprite2D = $Sprite2D
@onready var anim: AnimationPlayer = $Sprite2D/AnimationPlayer

func _physics_process(_delta):
	if player == null:
		return

	var to_player := player.global_position - global_position
	var dist := to_player.length()

	if dist > stop_radius:
		var dir := to_player / dist  # normalized
		velocity = dir * speed
		_play_walk_for_dir(dir)
	else:
		velocity = Vector2.ZERO
		anim.stop()  # or play an idle if you have one

	move_and_slide()

func _play_walk_for_dir(dir: Vector2) -> void:
	# Decide if we look horizontal or vertical based on dominant axis
	if abs(dir.x) > abs(dir.y):
		# Horizontal: always play walk_right, flip when going left
		if dir.x >= 0.0:
			sprite.flip_h = false
		else:
			sprite.flip_h = true
		_play_if_changed("walk_right")
	else:
		# Vertical: play up/down, no flip
		sprite.flip_h = false
		if dir.y > 0.0:
			_play_if_changed("walk_down")
		else:
			_play_if_changed("walk_up")

func _play_if_changed(anim_name: String) -> void:
	if anim.current_animation != anim_name or !anim.is_playing():
		anim.play(anim_name)
