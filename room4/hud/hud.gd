extends Control
## Room4 自己的 HUD:血条 + 金币 + 药水数量。
## 跟队友 UI/hud.gd 完全独立的场景/脚本,不共用节点也不共用UID,
## 心形贴图直接沿用队友原本那两张png当 full/empty texture 就好(不是共用同一个节点)。
##
## 场景树:
## Room4HUD (CanvasLayer)          [场景根节点, 不挂脚本]
## └── HUD (Control)               [挂本脚本]
##     ├── Hearts (HBoxContainer)
##     │   ├── Heart1..Heart5 (TextureRect, 64x64)
##     ├── CoinIcon (TextureRect)
##     ├── CoinCount (Label)
##     └── PotionDisplay (HBoxContainer)   (锚点/offset 自己调到画面左下角)
##         ├── PotionIcon (TextureRect)
##         └── PotionCount (Label)

@export var full_heart_texture: Texture2D
@export var empty_heart_texture: Texture2D
@export var potion_icon_texture: Texture2D

@onready var hearts: Array[TextureRect] = [
	$Hearts/Heart1,
	$Hearts/Heart2,
	$Hearts/Heart3,
	$Hearts/Heart4,
	$Hearts/Heart5
]

@onready var coin_count: Label = $CoinCount
@onready var potion_display: HBoxContainer = $PotionDisplay
@onready var potion_icon: TextureRect = $PotionDisplay/PotionIcon
@onready var potion_count: Label = $PotionDisplay/PotionCount

func _ready() -> void:
	if potion_icon_texture != null:
		potion_icon.texture = potion_icon_texture

	update_health(5, 5)
	update_coins(0)
	update_potions(0)

func update_health(current_health: int, max_health: int) -> void:
	for index in range(hearts.size()):
		var heart := hearts[index]
		if index < current_health and index < max_health:
			heart.texture = full_heart_texture
		else:
			heart.texture = empty_heart_texture

func update_coins(amount: int) -> void:
	coin_count.text = str(amount)

func update_potions(amount: int) -> void:
	potion_count.text = "x%d" % amount
	potion_display.visible = amount > 0
