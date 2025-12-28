extends Node2D

const ENEMY_SCENE = preload("res://scenes/Enemy.tscn")

var player: Node2D
var spawn_timer: float = 0.0
var spawn_interval: float = 2.0
var is_spawning: bool = true

func _ready():
	pass

func _process(delta):
	if not is_spawning or player == null:
		return
	
	spawn_timer += delta
	if spawn_timer >= spawn_interval:
		spawn_timer = 0.0
		spawn_enemy()
		# Gradually decrease spawn interval
		spawn_interval = max(0.8, spawn_interval - 0.02)

func spawn_enemy():
	if player == null:
		return
	
	var enemy = ENEMY_SCENE.instantiate()
	get_tree().root.add_child(enemy)
	
	# Spawn from random side
	var viewport_size = get_viewport_rect().size
	var side = randi() % 4
	var spawn_pos: Vector2
	
	match side:
		0:  # Top
			spawn_pos = Vector2(randf() * viewport_size.x, -50)
		1:  # Right
			spawn_pos = Vector2(viewport_size.x + 50, randf() * viewport_size.y)
		2:  # Bottom
			spawn_pos = Vector2(randf() * viewport_size.x, viewport_size.y + 50)
		3:  # Left
			spawn_pos = Vector2(-50, randf() * viewport_size.y)
	
	enemy.global_position = spawn_pos
	enemy.target = player.global_position

func stop_spawning():
	is_spawning = false

