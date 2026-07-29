extends Node2D
## Room 4 总管:处理"玩家死了怎么办"、"走到出口怎么办",
## 现在还多管"药水存几瓶、按C喝药水"。
## 血条/金币显示改用 Room4 自己的 HUD(room4_hud.gd),
## 跟队友共用的 UI/hud.gd 完全分开。
##
## 场景树(最小):
## Room4 (Node2D) [挂本脚本]
## ├── Ground / Walls
## ├── knight1
## ├── PatrolEnemy ×N / PushableBox / PressurePlate ×2 / PlateDoor
## ├── Merchant                      (挂 merchant.gd)
## ├── RoomExit
## ├── UI                            (队友的 res://UI/ui.tscn, 只借它的暂停菜单,
## │                                  里面原本的 HUD 子节点会被藏起来不用)
## └── Room4HUD                      (自己的 res://room4/objects/room4_hud.tscn)

@onready var Hud: CanvasLayer = $Hud
@onready var hud: Control = $Hud/hud    # 自己的HUD
@onready var room_exit: Area2D = $RoomExit
@onready var merchant: StaticBody2D = $Merchant

var player: Node2D = null
var game_over := false
var player_was_alive := false
var potion_count := 0

const MAX_POTIONS_TO_DRINK_AT_FULL_HEALTH := false  # 满血时不给喝, 避免浪费

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	if player == null:
		push_error("Room4: 场景里没有找到 Player 组的节点, 先把 knight1 拖进来")
		return

	player_was_alive = true

	player.health_changed.connect(hud.update_health)
	player.coins_changed.connect(hud.update_coins)
	hud.update_potions(potion_count)

	if merchant != null:
		merchant.purchased.connect(_on_merchant_purchased)

	room_exit.player_entered.connect(_on_win)

func _process(_delta: float) -> void:
	if game_over:
		if Input.is_action_just_pressed("interact"):
			get_tree().reload_current_scene()
		return

	if player_was_alive and (not is_instance_valid(player) or player.is_dead):
		_on_player_died()
		return

func _unhandled_input(event: InputEvent) -> void:
	if game_over:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_C:
			_drink_potion()

func _drink_potion() -> void:
	if potion_count <= 0:
		print("没有药水可以喝")
		return
	if player == null or not is_instance_valid(player):
		return
	if player.health >= player.max_health:
		print("血是满的, 先不喝")
		return

	potion_count -= 1
	hud.update_potions(potion_count)

	player.health = min(player.health + 1, player.max_health)
	player.health_changed.emit(player.health, player.max_health)

func _on_merchant_purchased(_item_name: String, reward_type: int) -> void:
	if reward_type == 2:  # 对应 merchant.gd 里 RewardType.POTION
		potion_count += 1
		hud.update_potions(potion_count)

func _on_player_died() -> void:
	if game_over:
		return
	game_over = true
	print("你死了, 按 E 重来")

func _on_win() -> void:
	if game_over:
		return
	game_over = true
	print("通关! 按 E 再玩一次")
