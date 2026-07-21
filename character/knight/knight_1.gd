extends CharacterBody2D


# ==========================
# MOVEMENT
# ==========================

@export var speed: float = 100.0


# ==========================
# COMBAT
# ==========================

@export var max_health: int = 5

var health: int = 5
var coins: int = 0
var keys: int = 0

signal health_changed(
	current_health: int,
	max_health: int
)

signal coins_changed(amount: int)

signal keys_changed(amount: int)
@export var hurt_invulnerability_time: float = 0.5

# Attack animation frames where do_damage is active.
@export var attack_start_frame: int = 2
@export var attack_end_frame: int = 3


# ==========================
# NODE REFERENCES
# ==========================

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var do_damage: DoDamage = $do_damage
@onready var body_collision: CollisionShape2D = $CollisionShape2D


# ==========================
# VARIABLES
# ==========================

var is_attacking: bool = false
var is_hurt: bool = false
var is_dead: bool = false

var can_take_damage: bool = true
var damage_area_active: bool = false

var facing_direction: Vector2 = Vector2.RIGHT


# ==========================
# READY
# ==========================

func _ready() -> void:
	add_to_group("Player")

	health = max_health

	health_changed.emit(
		health,
		max_health
	)

	coins_changed.emit(coins)
	keys_changed.emit(keys)
	do_damage.deactivate()

	animated_sprite.play("idle")


# ==========================
# PHYSICS PROCESS
# ==========================

func _physics_process(_delta: float) -> void:
	if is_dead:
		return

	if is_hurt:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if is_attacking:
		velocity = Vector2.ZERO

		update_attack_damage_area()

		move_and_slide()
		return

	if Input.is_action_just_pressed("attack"):
		start_attack()
		return

	handle_movement()

	move_and_slide()


# ==========================
# MOVEMENT
# ==========================

func handle_movement() -> void:
	var input_direction := Input.get_vector(
		"left",
		"right",
		"up",
		"down"
	)

	velocity = input_direction * speed

	if input_direction != Vector2.ZERO:
		facing_direction = input_direction.normalized()

		update_facing_direction()

		if animated_sprite.animation != "run":
			animated_sprite.play("run")

	else:
		if animated_sprite.animation != "idle":
			animated_sprite.play("idle")


func update_facing_direction() -> void:
	if facing_direction.x == 0:
		return

	animated_sprite.flip_h = facing_direction.x < 0

	# Flip the do_damage area together with the player direction.
	do_damage.scale.x = (
		-1.0 if animated_sprite.flip_h else 1.0
	)


# ==========================
# ATTACK SYSTEM
# ==========================

func start_attack() -> void:
	if is_dead:
		return

	if is_hurt:
		return

	if is_attacking:
		return

	is_attacking = true
	velocity = Vector2.ZERO

	deactivate_damage_area()

	animated_sprite.play("attack")


func update_attack_damage_area() -> void:
	if animated_sprite.animation != "attack":
		deactivate_damage_area()
		return

	var current_frame: int = animated_sprite.frame

	var should_be_active: bool = (
		current_frame >= attack_start_frame
		and current_frame <= attack_end_frame
	)

	if should_be_active:
		activate_damage_area()
	else:
		deactivate_damage_area()


func activate_damage_area() -> void:
	# Avoid clearing the already-hit list every physics frame.
	if damage_area_active:
		return

	damage_area_active = true
	do_damage.activate()


func deactivate_damage_area() -> void:
	if not damage_area_active:
		do_damage.deactivate()
		return

	damage_area_active = false
	do_damage.deactivate()


# ==========================
# RECEIVE DAMAGE
# ==========================

func take_damage(amount: int = 1) -> void:
	if is_dead:
		return

	if not can_take_damage:
		return

	health -= amount
	health = clampi(
		health,
		0,
		max_health
	)

	health_changed.emit(
		health,
		max_health
	)

	if health <= 0:
		die()
	else:
		play_hit_animation()


func play_hit_animation() -> void:
	is_hurt = true
	is_attacking = false
	can_take_damage = false

	velocity = Vector2.ZERO

	deactivate_damage_area()

	animated_sprite.play("hit")

	start_invulnerability_timer()


func start_invulnerability_timer() -> void:
	await get_tree().create_timer(
		hurt_invulnerability_time
	).timeout

	if not is_dead:
		can_take_damage = true


# ==========================
# DEATH
# ==========================

func die() -> void:
	if is_dead:
		return

	is_dead = true
	is_attacking = false
	is_hurt = false
	can_take_damage = false

	velocity = Vector2.ZERO

	deactivate_damage_area()

	body_collision.set_deferred("disabled", true)

	animated_sprite.play("die")


# ==========================
# ANIMATION FINISHED
# ==========================

func _on_animated_sprite_2d_animation_finished() -> void:
	match animated_sprite.animation:
		"attack":
			is_attacking = false

			deactivate_damage_area()

			if not is_dead:
				animated_sprite.play("idle")

		"hit":
			is_hurt = false

			if not is_dead:
				animated_sprite.play("idle")

		"die":
			queue_free()
