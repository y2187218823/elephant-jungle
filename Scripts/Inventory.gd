extends Node

signal gems_updated

var _gems: Dictionary = {}
const SAVE_PATH: String = "user://save.json"

func _ready() -> void:
    load_data()

func add_gem(type: int, amount: int) -> void:
    # 为了方便 JSON 序列化和读取，使用枚举值的 String 形式作 key
    var type_str = str(type)
    
    if not _gems.has(type_str):
        _gems[type_str] = 0
        
    _gems[type_str] += amount
    
    save_data()
    gems_updated.emit()

func get_gem_count(type: int) -> int:
    var type_str = str(type)
    return _gems.get(type_str, 0)

func get_all_gems() -> Dictionary:
    return _gems

func save_data() -> void:
    var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file:
        var json_string = JSON.stringify(_gems)
        file.store_string(json_string)

func load_data() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
        
    var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file:
        var json_string = file.get_as_text()
        var temp_dict = JSON.parse_string(json_string)
        if temp_dict is Dictionary:
            _gems = temp_dict
            
        # 延迟通知，避免由于有些节点还没 load 就触发
        call_deferred("emit_signal", "gems_updated")
