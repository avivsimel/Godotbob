extends Node2D

@onready var sprite = $Sprite2D
@onready var bullet_spawn_point = $BulletSpawnPoint

const BULLET_SCENE = preload("res://scenes/Bullet.tscn")

var player: Node2D

func _ready():
	# Create gun sprite (rectangle pointing up)
	var image = Image.create(4, 20, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var texture = ImageTexture.create_from_image(image)
	sprite.texture = texture
	sprite.offset = Vector2(0, -10)  # Offset so gun extends from center

func _process(_delta):
	if player == null:
		player = get_parent()
	
	# Rotate gun to point at cursor
	var mouse_pos = get_global_mouse_position()
	var direction = (mouse_pos - global_position).normalized()
	var angle = atan2(direction.y, direction.x)
	rotation = angle + PI / 2  # Adjust for vertical sprite orientation

func shoot():
	if player == null:
		player = get_parent()
	
	if player.use_ammo():
		var bullet = BULLET_SCENE.instantiate()
		get_tree().root.add_child(bullet)
		bullet.global_position = bullet_spawn_point.global_position
		var direction = (get_global_mouse_position() - global_position).normalized()
		bullet.direction = direction

