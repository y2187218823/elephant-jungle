extends Node2D

const TILE_SIZE = 64
const MAP_RADIUS = 32

var grass_tex: Texture2D
var water_tex: Texture2D
var obstacle_scene: PackedScene

enum TileType { GRASS, WATER }
var terrain_map: Array = []
var variant_map: Array = []

# plains.png: 96x192 -> 6 cols x 12 rows at 16x16
# Confirmed safe grass variants: row 0, cols 0-2
const GRASS_SRC = [
    Rect2(0,  0, 16, 16),
    Rect2(16, 0, 16, 16),
    Rect2(32, 0, 16, 16),
]
# water1.png: 96x64 -> 6 cols x 4 rows at 16x16
const WATER_SRC = Rect2(0, 0, 16, 16)

func _ready() -> void:
    y_sort_enabled = true
    grass_tex  = load("res://Assets/mystic_woods_free_2.2/sprites/tilesets/plains.png")
    water_tex  = load("res://Assets/mystic_woods_free_2.2/sprites/tilesets/water1.png")
    obstacle_scene = load("res://Scenes/Obstacle.tscn")

    _generate_terrain()
    _spawn_obstacles()
    queue_redraw()

func _generate_terrain() -> void:
    var noise = FastNoiseLite.new()
    noise.seed = randi()
    noise.frequency = 0.065
    noise.fractal_octaves = 3

    for ix in range(MAP_RADIUS * 2):
        var row: Array = []
        var vrow: Array = []
        for iy in range(MAP_RADIUS * 2):
            var x = ix - MAP_RADIUS
            var y = iy - MAP_RADIUS
            var n = noise.get_noise_2d(x, y)
            if n < -0.28:
                row.append(TileType.WATER)
                vrow.append(0)
            else:
                row.append(TileType.GRASS)
                vrow.append(randi() % 3 if randf() < 0.3 else 0)
        terrain_map.append(row)
        variant_map.append(vrow)

func _is_water(ix: int, iy: int) -> bool:
    if ix < 0 or ix >= MAP_RADIUS * 2 or iy < 0 or iy >= MAP_RADIUS * 2:
        return true
    return terrain_map[ix][iy] == TileType.WATER

func _spawn_obstacles() -> void:
    if not obstacle_scene: return
    var border = (MAP_RADIUS - 3) * TILE_SIZE
    var spawned = 0
    var attempts = 0
    while spawned < 280 and attempts < 3000:
        attempts += 1
        var px = randf_range(-border, border)
        var py = randf_range(-border, border)
        if Vector2(px, py).length() < 180: continue
        var ix = int(px / TILE_SIZE) + MAP_RADIUS
        var iy = int(py / TILE_SIZE) + MAP_RADIUS
        if _is_water(ix, iy): continue
        var obs = obstacle_scene.instantiate()
        obs.position = Vector2(px, py)
        add_child(obs)
        spawned += 1

func _draw() -> void:
    # Huge seamless background (covers area well beyond camera reach)
    var big = MAP_RADIUS * TILE_SIZE * 6
    draw_rect(Rect2(-big, -big, big * 2, big * 2), Color(0.22, 0.48, 0.20))

    # Draw each terrain tile
    for ix in range(terrain_map.size()):
        var x = ix - MAP_RADIUS
        for iy in range(terrain_map[ix].size()):
            var y = iy - MAP_RADIUS
            var dest = Rect2(x * TILE_SIZE, y * TILE_SIZE, TILE_SIZE, TILE_SIZE)
            match terrain_map[ix][iy]:
                TileType.WATER:
                    if water_tex:
                        draw_texture_rect_region(water_tex, dest, WATER_SRC)
                    else:
                        draw_rect(dest, Color(0.22, 0.50, 0.76))
                TileType.GRASS:
                    if grass_tex:
                        draw_texture_rect_region(grass_tex, dest, GRASS_SRC[variant_map[ix][iy]])
                    # If no texture, the base huge rect already covers grass in green
