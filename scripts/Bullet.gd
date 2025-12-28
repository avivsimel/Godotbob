extends CharacterBody2D

@onready var sprite = $Sprite2D

var direction: Vector2 = Vector2(1, 0)
var speed: float = 500.0

func _ready():
	# Create bullet sprite
	var image = Image.create(6, 6, false, Image.FORMAT_RGBA8)
	image.fill(Color.YELLOW)
	var texture = ImageTexture.create_from_image(image)
	sprite.texture = texture
	
	# Set collision layer and mask
	collision_layer = 0
	collision_mask = 2  # Enemy layer

func _physics_process(delta):
	velocity = direction * speed
	var collision = move_and_slide()
	
	# Check for collisions with enemies
	for i in get_slide_collision_count():
		var collision_info = get_slide_collision(i)
		var collider = collision_info.get_collider()
		if collider.is_in_group("enemies"):
			collider._on_bullet_hit()
			queue_free()
			return
	
	# Remove bullet if it goes off screen
	var viewport_size = get_viewport_rect().size
	if global_position.x < -50 or global_position.x > viewport_size.x + 50 or \
	   global_position.y < -50 or global_position.y > viewport_size.y + 50:
		queue_free()

