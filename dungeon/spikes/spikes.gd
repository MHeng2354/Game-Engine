extends StaticBody2D


@export var active_on_ready: bool = true


@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var do_damage: DoDamage = $do_damage


var active: bool = false


func _ready() -> void:
	set_spikes(active_on_ready)


func set_spikes(value: bool) -> void:
	active = value

	# Enable or disable the physical spike collision.
	collision.set_deferred("disabled", not active)

	if active:
		do_damage.activate()
		sprite.play("up")
	else:
		do_damage.deactivate()
		sprite.play("down")


func _on_lever_toggled(lever_active: bool) -> void:
	# Lever ON means spikes go down.
	set_spikes(not lever_active)
