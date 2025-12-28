extends CharacterBody2D

signal health_changed(health: int)
signal ammo_changed(ammo: int)
signal game_over

@onready var gun = $Gun
@onready var sprite = $Sprite2D
@onready var collision_shape = $CollisionShape2D

var health: int = 3
var max_health: int = 6
var ammo: int = 30
var screen_center: Vector2
var collision_cooldown: float = 0.0

func _ready():
	# Lock player to screen center
	screen_center = get_viewport_rect().size / 2
	global_position = screen_center
	
	# Create a simple circle sprite
	var image = Image.create(30, 30, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var texture = ImageTexture.create_from_image(image)
	sprite.texture = texture
	
	# Draw a circle on the sprite
	var circle_radius = 15
	for x in range(30):
		for y in range(30):
			var dist = Vector2(x - 15, y - 15).length()
			if dist <= circle_radius:
				image.set_pixel(x, y, Color.BLUE)
	texture.update(image)
	
	health_changed.emit(health)
	ammo_changed.emit(ammo)

func _process(delta):
	# Keep player locked to center
	global_position = screen_center
	
	# Update collision cooldown
	if collision_cooldown > 0:
		collision_cooldown -= delta

func _physics_process(_delta):
	# Check for collisions with enemies
	if collision_cooldown <= 0:
		var space_state = get_world_2d().direct_space_state
		var query = PhysicsShapeQueryParameters2D.new()
		query.shape = collision_shape.shape
		query.transform = global_transform
		query.collision_mask = 2  # Enemy layer
		
		var results = space_state.intersect_shape(query)
		for result in results:
			var collider = result.collider
			if collider.is_in_group("enemies"):
				take_damage()
				collider.queue_free()
				collision_cooldown = 0.5  # Cooldown to prevent multiple hits

func take_damage():
	health -= 1
	health_changed.emit(health)
	if health <= 0:
		game_over.emit()

func add_health(amount: int):
	health = min(health + amount, max_health)
	health_changed.emit(health)

func add_ammo(amount: int):
	ammo += amount
	ammo_changed.emit(ammo)

func use_ammo():
	if ammo > 0:
		ammo -= 1
		ammo_changed.emit(ammo)
		return true
	return false

