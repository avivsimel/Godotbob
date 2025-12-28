extends Area2D

@onready var sprite = $Sprite2D

enum DropType { AMMO, HEALTH }
var drop_type: DropType = DropType.AMMO
var lifetime: float = 10.0

func _ready():
	body_entered.connect(_on_body_entered)
	
	# Create drop sprite
	var image = Image.create(20, 20, false, Image.FORMAT_RGBA8)
	var texture = ImageTexture.create_from_image(image)
	sprite.texture = texture
	
	# Set color based on type
	if drop_type == DropType.AMMO:
		image.fill(Color(0, 1, 1, 1))  # Cyan for ammo
	else:
		image.fill(Color(0, 1, 0, 1))  # Green for health
	
	# Draw circle
	var circle_radius = 10
	for x in range(20):
		for y in range(20):
			var dist = Vector2(x - 10, y - 10).length()
			if dist <= circle_radius:
				var color = Color(0, 1, 1, 1) if drop_type == DropType.AMMO else Color(0, 1, 0, 1)
				image.set_pixel(x, y, color)
	texture.update(image)

func _process(delta):
	lifetime -= delta
	if lifetime <= 0:
		queue_free()

func randomize_type():
	drop_type = DropType.AMMO if randf() < 0.7 else DropType.HEALTH
	
	# Update sprite color
	var image = Image.create(20, 20, false, Image.FORMAT_RGBA8)
	var texture = ImageTexture.create_from_image(image)
	
	var color = Color(0, 1, 1, 1) if drop_type == DropType.AMMO else Color(0, 1, 0, 1)
	image.fill(color)
	
	var circle_radius = 10
	for x in range(20):
		for y in range(20):
			var dist = Vector2(x - 10, y - 10).length()
			if dist <= circle_radius:
				image.set_pixel(x, y, color)
	
	texture.update(image)
	sprite.texture = texture

func _on_body_entered(body):
	if body.name == "Player":
		var player = body
		if drop_type == DropType.AMMO:
			player.add_ammo(10)
		else:
			player.add_health(1)
		queue_free()

