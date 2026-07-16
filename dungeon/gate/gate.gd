extends AnimatableBody2D

@onready var checkplayer: RayCast2D = $checkplayer
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if checkplayer.is_colliding():
		if animated_sprite.animation != "open":
			animated_sprite.play("open")
			collision_shape.disabled = true
	else:
		if animated_sprite.animation != "closed":
			animated_sprite.play("closed")
			collision_shape.disabled = false
