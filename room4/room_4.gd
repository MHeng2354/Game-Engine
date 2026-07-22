extends Node2D
## Level 2 总管:处理"玩家死了怎么办"(骑士死后 queue_free, 原项目会软锁)
## 和"走到出口怎么办"。不改动 knight_1.gd 一行代码。
##
## 场景树(最小):
## Level2 (Node2D) [挂本脚本]
## ├── Ground (TileMapLayer)
## ├── Walls (TileMapLayer)          (tile 带碰撞)
## ├── knight1                       (实例化 res://character/knight/knight_1.tscn)
## │   └── Camera2D                  (⚠ 必须自己加! 摄像机在队友的 game.tscn 里,
## │                                  不在 knight_1.tscn 里, 忘加就只有全图固定视角)
## ├── PatrolEnemy ×N
## ├── PushableBox
## ├── PressurePlate ×2
## ├── PlateDoor                     (Plate Paths 关联两块压力板)
## ├── LevelExit (挂 level_exit.gd, Next Scene Path 留空)
## └── UI (CanvasLayer)
##     ├── HpLabel (Label)           (左上角)
##     └── MessageLabel (Label)      (居中, 默认隐藏)

@onready var hp_label: Label = $UI/HpLabel
@onready var message_label: Label = $UI/MessageLabel
@onready var level_exit: Area2D = $LevelExit

var player: Node2D = null
var game_over := false
var player_was_alive := false

func _ready() -> void:
	message_label.visible = false
	player = get_tree().get_first_node_in_group("Player")
	if player != null:
		player_was_alive = true
	level_exit.player_entered.connect(_on_win)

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

	if is_instance_valid(player):
		hp_label.text = "HP: %d / %d" % [player.health, player.max_health]

func _on_player_died() -> void:
	game_over = true
	message_label.text = "你死了\n按 E 重来"
	message_label.visible = true

func _on_win() -> void:
	if game_over:
		return
	game_over = true
	message_label.text = "通关!\n按 E 再玩一次"
	message_label.visible = true
