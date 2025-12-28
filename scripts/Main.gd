extends Node2D

@onready var player = $Player
@onready var enemy_spawner = $EnemySpawner
@onready var health_container = $UI/HealthContainer
@onready var ammo_label = $UI/AmmoLabel
@onready var game_over_label = $UI/GameOverLabel
@onready var crosshair = $UI/Crosshair

const HEART_FULL = preload("res://sprites/heart_full.svg")
const HEART_EMPTY = preload("res://sprites/heart_empty.svg")
const CROSSHAIR_SPRITE = preload("res://sprites/crosshair.svg")

var game_over = false
var hearts: Array = []

func _ready():
	# Wait for scene tree to be ready
	await get_tree().process_frame
	
	# Create white background
	var bg = $Background
	if bg:
		var viewport = get_viewport()
		var viewport_size = viewport.get_visible_rect().size
		
		var bg_image = Image.create(int(viewport_size.x), int(viewport_size.y), false, Image.FORMAT_RGBA8)
		bg_image.fill(Color.WHITE)
		var bg_texture = ImageTexture.create_from_image(bg_image)
		bg.texture = bg_texture
		bg.position = viewport_size / 2
	
	# Setup crosshair
	if crosshair:
		crosshair.texture = CROSSHAIR_SPRITE
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	
	# Setup hearts
	if health_container:
		for i in range(health_container.get_child_count()):
			var heart = health_container.get_child(i)
			if heart:
				hearts.append(heart)
				if i < 3:
					heart.texture = HEART_FULL
					heart.visible = true
				else:
					heart.visible = false
	
	# Connect player signals
	player.health_changed.connect(_on_health_changed)
	player.ammo_changed.connect(_on_ammo_changed)
	player.game_over.connect(_on_game_over)
	
	# Connect enemy spawner to player
	enemy_spawner.player = player

func _process(_delta):
	# Update crosshair position to follow mouse
	if not game_over and crosshair:
		crosshair.global_position = get_global_mouse_position()

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not game_over and player and player.gun:
			player.gun.shoot()

func _on_health_changed(health: int):
	# Update heart display
	for i in range(hearts.size()):
		if i < hearts.size() and hearts[i]:
			if i < health:
				hearts[i].texture = HEART_FULL
				hearts[i].visible = true
			elif i < player.max_health:
				hearts[i].texture = HEART_EMPTY
				hearts[i].visible = true
			else:
				hearts[i].visible = false

func _on_ammo_changed(ammo: int):
	ammo_label.text = "Ammo: " + str(ammo)

func _on_game_over():
	game_over = true
	game_over_label.visible = true
	enemy_spawner.stop_spawning()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
