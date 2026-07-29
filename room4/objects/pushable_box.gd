extends CharacterBody2D
## 可推动的箱子 —— 不需要改动 knight_1.gd(队友的共用代码不能碰)。
## 原理:箱子自己检测"玩家贴着我并且正在朝我走",满足就自己移动。
##
## 场景树:
## PushableBox (CharacterBody2D) [挂本脚本]
## ├── Sprite2D                  (箱子贴图, 16x16)
## ├── CollisionShape2D          (RectangleShape2D 14x14, 比16小防卡墙)
## └── PushDetector (Area2D)     (Mask 勾第1层, 即玩家身体所在层)
##     └── CollisionShape2D      (RectangleShape2D 20x20, 比箱子大一圈)
##
## 碰撞设置(检查器):
## PushableBox 本体: Layer = 1, Mask = 1
##   (在第1层 → 能压住压力板、挡住玩家;Mask 1 → 会被墙挡住)

@export var push_speed: float = 45.0
## 玩家速度朝箱子方向的分量超过这个值才算"在推"
@export var push_threshold: float = 30.0

@onready var detector: Area2D = $PushDetector

var player: CharacterBody2D = null

func _ready() -> void:
	detector.body_entered.connect(_on_detector_entered)
	detector.body_exited.connect(_on_detector_exited)

func _on_detector_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		player = body

func _on_detector_exited(body: Node2D) -> void:
	if body == player:
		player = null

func _physics_process(_delta: float) -> void:
	velocity = Vector2.ZERO

	if player != null and is_instance_valid(player):
		var to_box := global_position - player.global_position
		# 只允许四方向推
		var push_dir: Vector2
		if abs(to_box.x) > abs(to_box.y):
			push_dir = Vector2(sign(to_box.x), 0)
		else:
			push_dir = Vector2(0, sign(to_box.y))

		# 玩家的速度在"朝箱子"方向上的分量够大 = 正在推
		if player.velocity.dot(push_dir) > push_threshold:
			velocity = push_dir * push_speed

	move_and_slide()
