extends Node2D
## Room 4 总管:处理"玩家死了怎么办"(骑士死后 queue_free, 原项目会软锁)
## 和"走到出口怎么办"。不改动 knight_1.gd 一行代码。
##
## 场景树(最小):
## Room4 (Node2D) [挂本脚本]
## ├── Ground (TileMapLayer)
## ├── Walls (TileMapLayer)          (tile 带碰撞)
## ├── knight1                       (实例化 res://character/knight/knight_1.tscn)
## │   └── Camera2D                  (必须自己加, 摄像机在队友的 game.tscn 里,
## │                                  不在 knight_1.tscn 里, 忘加就只有全图固定视角)
## ├── PatrolEnemy ×N
## ├── PushableBox
## ├── PressurePlate ×2
## ├── PlateDoor                     (Plate Paths 关联两块压力板)
## ├── RoomExit                      (挂 level_exit.gd, Next Scene Path 留空)
## └── UI                            (实例化 res://ui.tscn)
##     └── HUD (Control)             (队友做好的心形血量显示, 挂 hud.gd)

@onready var ui: CanvasLayer = $UI
@onready var hud: Control = $UI/HUD
@onready var room_exit: Area2D = $RoomExit

var player: Node2D = null
var game_over := false
var player_was_alive := false

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	if player == null:
		push_error("Room4: 场景里没有找到 Player 组的节点, 先把 knight1 拖进来")
		return

	player_was_alive = true

	# 把骑士的状态接到队友现成的 HUD 上, 不用自己写显示逻辑
	player.health_changed.connect(hud.update_health)

	# 玩家走到出口时触发通关
	room_exit.player_entered.connect(_on_win)

func _process(_delta: float) -> void:
	if game_over:
		# 死亡/通关后按 E(interact) 重开本关
		if Input.is_action_just_pressed("interact"):
			get_tree().reload_current_scene()
		return

	# 骑士死亡时会 queue_free 自己, 靠这个检测"人没了"
	if player_was_alive and (not is_instance_valid(player) or player.is_dead):
		_on_player_died()
		return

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
