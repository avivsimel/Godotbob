extends Node2D

@onready var player = $Player
@onready var enemy_spawner = $EnemySpawner
@onready var health_label = $UI/HealthLabel
@onready var ammo_label = $UI/AmmoLabel
@onready var game_over_label = $UI/GameOverLabel

var game_over = false

func _ready():
	# Connect player signals
	player.health_changed.connect(_on_health_changed)
	player.ammo_changed.connect(_on_ammo_changed)
	player.game_over.connect(_on_game_over)
	
	# Connect enemy spawner to player
	enemy_spawner.player = player

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not game_over:
			player.gun.shoot()

func _on_health_changed(health: int):
	health_label.text = "Health: " + str(health)

func _on_ammo_changed(ammo: int):
	ammo_label.text = "Ammo: " + str(ammo)

func _on_game_over():
	game_over = true
	game_over_label.visible = true
	enemy_spawner.stop_spawning()
	get_tree().paused = true

