extends Area2D
## 关卡出口:玩家走进来就切换到下一个场景。你和队友都能用。
## 场景树:
## LevelExit (Area2D) [挂本脚本]
## ├── Sprite2D 或 AnimatedSprite2D   (出口贴图,比如楼梯/传送门)
## └── CollisionShape2D
##
## 用法:
## 1. 队友在 game.tscn 放一个,检查器里 Next Scene Path 填
##    "res://scene/level_2.tscn"
## 2. 你在 level_2.tscn 放一个,Next Scene Path 留空 = 通关画面由
##    level_2.gd 处理(见 level_2.gd 的 win())

@export_file("*.tscn") var next_scene_path: String = ""

signal player_entered

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("Player"):
		return
	player_entered.emit()
	if next_scene_path != "":
		# 用 call_deferred:在物理回调里直接切场景会报错
		get_tree().call_deferred("change_scene_to_file", next_scene_path)
