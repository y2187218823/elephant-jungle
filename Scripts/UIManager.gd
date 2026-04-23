extends CanvasLayer

var backpack_panel: Panel
var dimmer: ColorRect
var item_labels: Dictionary = {}
var is_open: bool = false
var is_animating: bool = false

const GEM_SHEET = "res://Assets/gems.png"
const GEM_DATA = [
	{ "name": "普通翡翠", "color": Color(0.3, 0.9, 0.3),  "rect": Rect2(64, 0,  32, 32) },
	{ "name": "稀有黄钻", "color": Color(1.0, 0.8, 0.2),  "rect": Rect2(0,  32, 32, 32) },
	{ "name": "紫色秘宝", "color": Color(0.8, 0.4, 1.0),  "rect": Rect2(32, 0,  32, 32) },
	{ "name": "传说红星", "color": Color(1.0, 0.35, 0.2), "rect": Rect2(64, 32, 32, 32) },
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_backpack()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_focus_next") and not is_animating:
		if is_open:
			_close_backpack()
		else:
			_open_backpack()

func _build_backpack() -> void:
	dimmer = ColorRect.new()
	dimmer.color = Color(0, 0, 0, 0)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dimmer)

	backpack_panel = Panel.new()
	backpack_panel.visible = false
	var W = 480.0; var H = 400.0
	backpack_panel.custom_minimum_size = Vector2(W, H)
	backpack_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	backpack_panel.pivot_offset = Vector2(W / 2, H / 2)

	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.13, 0.07, 0.95)
	sb.border_width_left = 3; sb.border_width_right = 3
	sb.border_width_top = 3; sb.border_width_bottom = 3
	sb.border_color = Color(0.35, 0.60, 0.35, 0.9)
	sb.set_corner_radius_all(14)
	sb.shadow_color = Color(0, 0, 0, 0.5); sb.shadow_size = 12
	backpack_panel.add_theme_stylebox_override("panel", sb)
	add_child(backpack_panel)

	var title_row = HBoxContainer.new()
	title_row.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	title_row.offset_top = 14; title_row.offset_left = 20; title_row.offset_right = -20
	title_row.custom_minimum_size = Vector2(0, 40)
	backpack_panel.add_child(title_row)

	var title = Label.new()
	title.text = "🎒  物品清单 / INVENTORY"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
	title_row.add_child(title)

	var sep = HSeparator.new()
	sep.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	sep.offset_top = 55; sep.offset_left = 16; sep.offset_right = -16; sep.offset_bottom = 57
	backpack_panel.add_child(sep)

	var grid = GridContainer.new()
	grid.columns = 2
	grid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grid.offset_top = 66; grid.offset_left = 16
	grid.offset_right = -16; grid.offset_bottom = -50
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	backpack_panel.add_child(grid)

	var sheet = load(GEM_SHEET)
	for i in range(GEM_DATA.size()):
		_add_gem_card(grid, i, sheet)

	var hint = Label.new()
	hint.text = "[TAB]  关闭背包"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.5, 0.8, 0.5, 0.7))
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_bottom = -10; hint.offset_top = -36
	backpack_panel.add_child(hint)

func _add_gem_card(parent: Node, idx: int, sheet: Texture2D) -> void:
	var data = GEM_DATA[idx]

	var card = PanelContainer.new()
	var csb = StyleBoxFlat.new()
	csb.bg_color = Color(0.12, 0.20, 0.12, 0.85)
	csb.set_corner_radius_all(10)
	csb.border_width_left = 2; csb.border_width_right = 2
	csb.border_width_top = 2; csb.border_width_bottom = 2
	csb.border_color = Color(data.color.r, data.color.g, data.color.b, 0.4)
	card.add_theme_stylebox_override("panel", csb)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(card)

	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	card.add_child(row)

	var icon = TextureRect.new()
	if sheet:
		var atlas = AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = data.rect
		icon.texture = atlas
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.custom_minimum_size = Vector2(52, 52)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(icon)

	var col = VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(col)

	var name_lbl = Label.new()
	name_lbl.text = data.name
	name_lbl.add_theme_color_override("font_color", data.color)
	name_lbl.add_theme_font_size_override("font_size", 16)
	col.add_child(name_lbl)

	var cnt_lbl = Label.new()
	cnt_lbl.text = "数量: 0"
	cnt_lbl.add_theme_font_size_override("font_size", 18)
	cnt_lbl.add_theme_color_override("font_color", Color.WHITE)
	col.add_child(cnt_lbl)

	item_labels[data.name] = cnt_lbl

func _open_backpack() -> void:
	is_animating = true
	is_open = true
	backpack_panel.scale = Vector2(0.7, 0.7)
	backpack_panel.modulate.a = 0.0
	backpack_panel.visible = true
	_refresh_counts()
	get_tree().paused = true

	var tw = create_tween().set_parallel(true)
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(backpack_panel, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(backpack_panel, "modulate:a", 1.0, 0.25)
	tw.tween_property(dimmer, "color", Color(0, 0, 0, 0.55), 0.25)
	tw.chain().tween_callback(func():
		is_animating = false
	)

func _close_backpack() -> void:
	is_animating = true
	var tw = create_tween().set_parallel(true)
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(backpack_panel, "scale", Vector2(0.7, 0.7), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_property(backpack_panel, "modulate:a", 0.0, 0.2)
	tw.tween_property(dimmer, "color", Color(0, 0, 0, 0), 0.2)
	tw.chain().tween_callback(func():
		backpack_panel.visible = false
		is_open = false
		is_animating = false
		get_tree().paused = false
	)

func _refresh_counts() -> void:
	var gems = Inventory.get_all_gems()
	for i in range(GEM_DATA.size()):
		var name = GEM_DATA[i].name
		if item_labels.has(name):
			item_labels[name].text = "数量: %d" % int(gems.get(str(i), 0))
