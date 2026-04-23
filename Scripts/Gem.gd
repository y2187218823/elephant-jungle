extends Area2D
class_name Gem

enum GemType { COMMON, RARE, EPIC, LEGENDARY }
@export var type: GemType = GemType.COMMON

const GEM_SHEET = "res://Assets/gems.png"

# gems.png is 128x64 — each gem is 32x32 px
# Row 0: [Blue][Purple][Green][Pink]
# Row 1: [Orange][Blue Rhombus][Red]
const GEM_RECTS = [
	Rect2(64, 0,  32, 32),  # COMMON    - Green  (row0 col2)
	Rect2(0,  32, 32, 32),  # RARE      - Orange (row1 col0)
	Rect2(32, 0,  32, 32),  # EPIC      - Purple (row0 col1)
	Rect2(64, 32, 32, 32),  # LEGENDARY - Red    (row1 col2)
]

const GEM_COLORS = [
	Color(0.3, 0.9, 0.3),  # COMMON    - Green
	Color(1.0, 0.8, 0.2),  # RARE      - Orange
	Color(0.8, 0.4, 1.0),  # EPIC      - Purple
	Color(1.0, 0.35, 0.2), # LEGENDARY - Red
]

const GEM_NAMES = ["普通翡翠", "稀有黄钻", "紫色秘宝", "传说红星"]

func _ready() -> void:
	var sprite = $Sprite2D
	if sprite:
		var tex = load(GEM_SHEET)
		if tex:
			sprite.texture = tex
			sprite.region_enabled = true
			sprite.region_rect = GEM_RECTS[int(type)]
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sprite.scale = Vector2(2, 2)  # 32x32 → 64x64 on screen
		else:
			push_error("FAILED to load gems sheet: " + GEM_SHEET)

	add_to_group("gems")
	set_meta("gem_type", int(type))
