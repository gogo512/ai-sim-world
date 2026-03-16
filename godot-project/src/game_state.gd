extends Node

## 游戏状态管理器 - 全局状态和数据管理

var player_position: Vector3 = Vector3.ZERO
var player_rotation: Vector3 = Vector3.ZERO
var current_camera_mode: String = "main"

var npc_data: Dictionary = {}
var world_state: Dictionary = {
    "time_of_day": 12.0,  # 0-24
    "weather": "clear",   # clear, rain, fog
    "player_interactions": 0,
    "total_dialogues": 0
}

var recording_history: Array = []
var is_recording: bool = false

signal world_state_changed(key: String, value)
signal npc_data_updated(npc_id: String)
signal recording_started()
signal recording_stopped(output_path: String)

func _ready():
    print("GameState initialized")

func update_player_state(pos: Vector3, rot: Vector3):
    player_position = pos
    player_rotation = rot

func update_world_state(key: String, value):
    world_state[key] = value
    world_state_changed.emit(key, value)

func register_npc(npc_id: String, data: Dictionary):
    npc_data[npc_id] = data

func update_npc(npc_id: String, key: String, value):
    if npc_data.has(npc_id):
        npc_data[npc_id][key] = value
        npc_data_updated.emit(npc_id)

func get_npc(npc_id: String) -> Dictionary:
    return npc_data.get(npc_id, {})

func record_interaction(interaction_type: String, data: Dictionary = {}):
    world_state.player_interactions += 1
    
    var record = {
        "type": interaction_type,
        "timestamp": Time.get_unix_time_from_system(),
        "data": data
    }
    
    recording_history.append(record)
    
    # 限制历史记录大小
    if recording_history.size() > 1000:
        recording_history.pop_front()

func start_recording_session():
    is_recording = true
    recording_started.emit()

func stop_recording_session(output_path: String):
    is_recording = false
    recording_stopped.emit(output_path)
    
    # 记录这次录制
    record_interaction("recording", {"output_path": output_path})

func save_game(path: String = "user://savegame.json"):
    var save_data = {
        "player_position": [player_position.x, player_position.y, player_position.z],
        "player_rotation": [player_rotation.x, player_rotation.y, player_rotation.z],
        "world_state": world_state,
        "npc_data": npc_data,
        "recording_history": recording_history
    }
    
    var file = FileAccess.open(path, FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(save_data))
        file.close()
        print("Game saved to: " + path)
        return true
    return false

func load_game(path: String = "user://savegame.json"):
    if not FileAccess.file_exists(path):
        return false
    
    var file = FileAccess.open(path, FileAccess.READ)
    if not file:
        return false
    
    var json = JSON.new()
    var error = json.parse(file.get_as_text())
    file.close()
    
    if error != OK:
        return false
    
    var data = json.data
    
    if data.has("player_position"):
        var pos = data.player_position
        player_position = Vector3(pos[0], pos[1], pos[2])
    
    if data.has("player_rotation"):
        var rot = data.player_rotation
        player_rotation = Vector3(rot[0], rot[1], rot[2])
    
    if data.has("world_state"):
        world_state = data.world_state
    
    if data.has("npc_data"):
        npc_data = data.npc_data
    
    if data.has("recording_history"):
        recording_history = data.recording_history
    
    print("Game loaded from: " + path)
    return true

func get_stats() -> Dictionary:
    return {
        "player_interactions": world_state.get("player_interactions", 0),
        "total_dialogues": world_state.get("total_dialogues", 0),
        "npc_count": npc_data.size(),
        "recording_count": recording_history.filter(func(r): return r.type == "recording").size()
    }
