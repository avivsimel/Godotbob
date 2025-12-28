extends CharacterBody2D

@onready var sprite = $Sprite2D

var target: Vector2
var speed: float = 100.0

func _ready():
	add_to_group("enemies")
	
	# Create enemy sprite (red circle)
	var image = Image.create(40, 40, false, Image.FORMAT_RGBA8)
	image.fill(Color.RED)
	var texture = ImageTexture.create_from_image(image)
	sprite.texture = texture
	
	# Draw a circle
	var circle_radius = 20
	for x in range(40):
		for y in range(40):
			var dist = Vector2(x - 20, y - 20).length()
			if dist <= circle_radius:
				image.set_pixel(x, y, Color.RED)
	texture.update(image)

func _physics_process(delta):
	if target:
		var direction = (target - global_position).normalized()
		velocity = direction * speed
		move_and_slide()
		
		# Remove if reached target or off screen
		if global_position.distance_to(target) < 10:
			queue_free()
		
		var viewport_size = get_viewport_rect().size
		if global_position.x < -100 or global_position.x > viewport_size.x + 100 or \
		   global_position.y < -100 or global_position.y > viewport_size.y + 100:
			queue_free()

func _on_bullet_hit():
	# Spawn drop (ammo or health)
	var drop_scene = preload("res://scenes/Drop.tscn")
	var drop = drop_scene.instantiate()
	get_tree().root.add_child(drop)
	drop.global_position = global_position
	drop.randomize_type()
	
	queue_free()

