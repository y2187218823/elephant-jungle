extends CharacterBody2D

const SPEED = 250.0
const FRAME_SIZE = 48
const SHEET_PATH = "res://Assets/mystic_woods_free_2.2/sprites/characters/player.png"

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	print("[Player] Building Mystic Woods Animations...")
	y_sort_enabled = true
	_setup_dynamic_animations()
	
	var cam = get_node_or_null("Camera2D")
	if cam:
		cam.make_current()

func _setup_dynamic_animations() -> void:
	var sheet = load(SHEET_PATH)
	if not sheet:
		push_error("FAILED to load player sprite sheet at: " + SHEET_PATH)
		return
	
	var sf = SpriteFrames.new()
	if sf.has_animation("default"): sf.remove_animation("default")
	
	# Rows: 0=IdleDown, 1=IdleSide, 2=IdleUp, 3=WalkDown, 4=WalkSide, 5=WalkUp
	var anims = {
		"idle_down": 0, "idle_side": 1, "idle_up": 2,
		"walk_down": 3, "walk_side": 4, "walk_up": 5
	}
	
	for anim_name in anims:
		var row = anims[anim_name]
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, 6.0 if "idle" in anim_name else 10.0)
		sf.set_animation_loop(anim_name, true)
		
		for i in range(6):
			var atlas = AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(i * FRAME_SIZE, row * FRAME_SIZE, FRAME_SIZE, FRAME_SIZE)
			sf.add_frame(anim_name, atlas)
			
	anim_sprite.sprite_frames = sf
	anim_sprite.animation = "idle_down"
	anim_sprite.scale = Vector2(4, 4)
	anim_sprite.play()

func _physics_process(_delta: float) -> void:
	if get_tree().paused: return
	
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * SPEED
	
	_update_animation(direction)
	move_and_slide()

func _update_animation(dir: Vector2) -> void:
	if dir.length() < 0.1:
		var current = anim_sprite.animation
		if "walk_" in current:
			anim_sprite.play(current.replace("walk_", "idle_"))
		return
		
	if dir.x != 0:
		anim_sprite.flip_h = (dir.x < 0)
		
	if abs(dir.x) > abs(dir.y):
		anim_sprite.play("walk_side")
	else:
		if dir.y > 0: anim_sprite.play("walk_down")
		else: anim_sprite.play("walk_up")


