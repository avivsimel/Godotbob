extends Node2D

const ENEMY_SCENE = preload("res://scenes/Enemy.tscn")

var player: Node2D
var spawn_timer: float = 0.0
var spawn_interval: float = 2.0
var is_spawning: bool = true

func _ready():
	# Wait a bit before starting to spawn
	await get_tree().create_timer(1.0).timeout

func _process(delta):
	if not is_spawning:
		return
	
	if player == null:
		# Try to get player from parent
		var main = get_parent()
		if main:
			player = main.get_node_or_null("Player")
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
	# Add to Main scene (parent of EnemySpawner)
	var main_scene = get_parent()
	if main_scene:
		main_scene.add_child(enemy)
		
		# Spawn from random side
		var viewport = get_viewport()
		if viewport:
			var viewport_size = viewport.get_visible_rect().size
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
			if player:
				enemy.target = player.global_position

func stop_spawning():
	is_spawning = false

