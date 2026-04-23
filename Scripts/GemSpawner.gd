extends Node2D
class_name GemSpawner

@export var gem_scene: PackedScene
@export var max_gems_on_map: int = 120
@export var map_radius_tiles: int = 35
@export var tile_size: int = 64
@export var spawn_interval: float = 2.5

func _ready() -> void:
	print("[GemSpawner] Ready, waiting for physics synchronization...")
	_start_delayed_spawn()

func _start_delayed_spawn() -> void:
	# Wait for a few physics frames to ensure world_2d and direct_space_state are ready
	for i in range(5):
		await get_tree().physics_frame
	
	print("[GemSpawner] Physics ready, starting initial spawn...")
	for i in range(max_gems_on_map):
		spawn_gem()
	
	# Setup repeating timer for replenishment
	var timer = Timer.new()
	timer.wait_time = spawn_interval
	timer.autostart = true
	timer.timeout.connect(_check_and_spawn)
	add_child(timer)

func _check_and_spawn() -> void:
	var current_gems = get_tree().get_nodes_in_group("gems").size()
	if current_gems < max_gems_on_map:
		spawn_gem()

func spawn_gem() -> void:
	if gem_scene == null:
		return
		
	var world_2d = get_world_2d()
	if not world_2d: 
		return
		
	var space_state = world_2d.direct_space_state
	if not space_state:
		# If it's still null, we just skip this attempt
		return
		
	var border = map_radius_tiles * tile_size - 100
	var spawn_pos := Vector2.ZERO
	var found_spot = false
	
	for i in range(10):
		var test_pos = Vector2(randf_range(-border, border), randf_range(-border, border))
		var query = PhysicsPointQueryParameters2D.new()
		query.position = test_pos
		query.collision_mask = 1 # StaticBody2D layer
		
		var results = space_state.intersect_point(query)
		if results.is_empty():
			spawn_pos = test_pos
			found_spot = true
			break
			
	if not found_spot:
		return
		
	var gem = gem_scene.instantiate()
	gem.position = spawn_pos
	
	# Set rarity BEFORE add_child so _ready() uses the right type
	var r = randf()
	if r < 0.6:
		gem.type = Gem.GemType.COMMON
	elif r < 0.85:
		gem.type = Gem.GemType.RARE
	elif r < 0.98:
		gem.type = Gem.GemType.EPIC
	else:
		gem.type = Gem.GemType.LEGENDARY
	
	add_child(gem)
