extends Node2D

@onready var sprite = $Sprite2D
@onready var bullet_spawn_point = $BulletSpawnPoint

const BULLET_SCENE = preload("res://scenes/Bullet.tscn")
const GUN_LEFT = preload("res://sprites/gun_left.svg")
const GUN_RIGHT = preload("res://sprites/gun_right.svg")

var player: Node2D

func _ready():
	# Start with right sprite
	if sprite:
		var texture = GUN_RIGHT
		if texture:
			sprite.texture = texture
		else:
			# Fallback: create a simple gun sprite
			var image = Image.create(15, 10, false, Image.FORMAT_RGBA8)
			image.fill(Color(0.8, 0.8, 0.8, 1))
			var fallback_texture = ImageTexture.create_from_image(image)
			sprite.texture = fallback_texture

func _process(_delta):
	if player == null:
		player = get_parent()
	
	# Rotate gun to point at cursor
	var mouse_pos = get_global_mouse_position()
	var direction = (mouse_pos - global_position).normalized()
	var angle = atan2(direction.y, direction.x)
	
	# Switch sprite based on direction (left or right)
	# For left side (angle < -PI/2 or angle > PI/2), use left sprite
	# For right side, use right sprite
	if sprite:
		if angle < -PI / 2 or angle > PI / 2:
			sprite.texture = GUN_LEFT
			rotation = angle + PI / 2  # Adjust rotation for left sprite
		else:
			sprite.texture = GUN_RIGHT
			rotation = angle + PI / 2  # Adjust rotation for right sprite

func shoot():
	if player == null:
		player = get_parent()
	
	if player and player.has_method("use_ammo") and player.use_ammo():
		var bullet = BULLET_SCENE.instantiate()
		# Add to Main scene (parent of Player)
		var main_scene = get_tree().current_scene
		if main_scene:
			main_scene.add_child(bullet)
			if bullet_spawn_point:
				bullet.global_position = bullet_spawn_point.global_position
			else:
				bullet.global_position = global_position
			var mouse_pos = get_global_mouse_position()
			var direction = (mouse_pos - global_position).normalized()
			bullet.direction = direction
