extends StaticBody2D


signal toggled(active: bool)


# ==========================
# COIN SETTINGS
# ==========================

@export var coin_scene: PackedScene
@export var min_coins: int = 2
@export var max_coins: int = 5


# ==========================
# NODE REFERENCES
# ==========================

@onready var interaction_area: Area2D = $Area2D
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


# ==========================
# VARIABLES
# ==========================

var player_near: bool = false
var active: bool = false
var coins_spawned: bool = false


# ==========================
# READY
# ==========================

func _ready() -> void:
	if not interaction_area.body_entered.is_connected(
		_on_body_entered
	):
		interaction_area.body_entered.connect(
			_on_body_entered
		)

	if not interaction_area.body_exited.is_connected(
		_on_body_exited
	):
		interaction_area.body_exited.connect(
			_on_body_exited
		)

	sprite.play("closed")


# ==========================
# PROCESS
# ==========================

func _process(_delta: float) -> void:
	if not player_near:
		return

	if not Input.is_action_just_pressed("interact"):
		return

	if active:
		return

	open_chest()


# ==========================
# CHEST
# ==========================

func open_chest() -> void:
	active = true

	sprite.play("open")
	toggled.emit(active)

	if not coins_spawned:
		spawn_coins()
		coins_spawned = true


func spawn_coins() -> void:
	if coin_scene == null:
		push_error("Coin Scene is not assigned.")
		return

	var amount := randi_range(min_coins, max_coins)

	for index in range(amount):
		var coin := coin_scene.instantiate() as CharacterBody2D

		if coin == null:
			push_error("Coin root must be CharacterBody2D.")
			continue

		get_tree().current_scene.add_child(coin)

		# Random spread that still points downward.
		var spread := deg_to_rad(
			randf_range(-20.0, 20.0)
		)

		var direction := Vector2.DOWN.rotated(spread)

		# Spawn slightly below the chest instead of inside it.
		coin.global_position = (
			global_position
			+ Vector2.DOWN * 10.0
		)

		coin.pop_out(direction)
			


# ==========================
# INTERACTION
# ==========================

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		player_near = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		player_near = false
