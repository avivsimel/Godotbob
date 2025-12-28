extends CharacterBody2D

signal health_changed(health: int)
signal ammo_changed(ammo: int)
signal game_over

@onready var gun = $Gun
@onready var sprite = $Sprite2D
@onready var collision_shape = $CollisionShape2D

const SPRITE_NORMAL = preload("res://sprites/player_normal.svg")
const SPRITE_EATING = preload("res://sprites/player_eating.svg")

var health: int = 3
var max_health: int = 6
var ammo: int = 30
var screen_center: Vector2
var collision_cooldown: float = 0.0
var eating_timer: float = 0.0
var is_eating: bool = false

func _ready():
	# Wait for viewport to be ready
	await get_tree().process_frame
	
	# Lock player to screen center
	var viewport = get_viewport()
	screen_center = viewport.get_visible_rect().size / 2
	global_position = screen_center
	
	# Load normal sprite
	if sprite:
		var texture = SPRITE_NORMAL
		if texture:
			sprite.texture = texture
		else:
			# Fallback: create a simple blue circle
			var image = Image.create(30, 30, false, Image.FORMAT_RGBA8)
			image.fill(Color(0, 0, 0, 0))
			var radius = 15
			for x in range(30):
				for y in range(30):
					var dist = Vector2(x - 15, y - 15).length()
					if dist <= radius:
						image.set_pixel(x, y, Color(0.2, 0.6, 1, 1))
			var fallback_texture = ImageTexture.create_from_image(image)
			sprite.texture = fallback_texture
	
	# Make sure gun is initialized
	if gun:
		gun.player = self
	
	health_changed.emit(health)
	ammo_changed.emit(ammo)

func _process(delta):
	# Keep player locked to center
	var viewport = get_viewport()
	if viewport:
		screen_center = viewport.get_visible_rect().size / 2
		global_position = screen_center
	
	# Update collision cooldown
	if collision_cooldown > 0:
		collision_cooldown -= delta
	
	# Update eating animation
	if is_eating:
		eating_timer -= delta
		if eating_timer <= 0:
			is_eating = false
			if sprite:
				sprite.texture = SPRITE_NORMAL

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
	# Show eating animation
	is_eating = true
	eating_timer = 0.3
	if sprite:
		sprite.texture = SPRITE_EATING

func use_ammo():
	if ammo > 0:
		ammo -= 1
		ammo_changed.emit(ammo)
		return true
	return false

