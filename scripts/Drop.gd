extends Area2D

@onready var sprite = $Sprite2D

const AMMO_DROP_SPRITE = preload("res://sprites/ammo_drop.svg")
const HEALTH_DROP_SPRITE = preload("res://sprites/health_drop.svg")

enum DropType { AMMO, HEALTH }
var drop_type: DropType = DropType.AMMO
var lifetime: float = 10.0

func _ready():
	body_entered.connect(_on_body_entered)
	
	# Set sprite based on type
	if sprite:
		if drop_type == DropType.AMMO:
			sprite.texture = AMMO_DROP_SPRITE
		else:
			sprite.texture = HEALTH_DROP_SPRITE

func _process(delta):
	lifetime -= delta
	if lifetime <= 0:
		queue_free()

func randomize_type():
	drop_type = DropType.AMMO if randf() < 0.7 else DropType.HEALTH
	
	# Update sprite based on type
	if sprite:
		if drop_type == DropType.AMMO:
			sprite.texture = AMMO_DROP_SPRITE
		else:
			sprite.texture = HEALTH_DROP_SPRITE

func _on_body_entered(body):
	if body.name == "Player":
		var player = body
		if drop_type == DropType.AMMO:
			player.add_ammo(10)
		else:
			player.add_health(1)
		queue_free()

