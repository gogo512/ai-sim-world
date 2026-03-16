extends Node

## 游戏主控制器

@onready var camera_system: MultiCameraSystem = $"../CameraSystem"
@onready var video_recorder = $"../VideoRecorder"
@onready var npc_container: Node3D = $"../NPCs"
@onready var ui: CanvasLayer = $"../UI"

@onready var start_btn: Button = $"../UI/RecordingPanel/VBoxContainer/StartRecordBtn"
@onready var stop_btn: Button = $"../UI/RecordingPanel/VBoxContainer/StopRecordBtn"
@onready var status_label: Label = $"../UI/RecordingPanel/VBoxContainer/StatusLabel"
@onready var camera_label: Label = $"../UI/RecordingPanel/VBoxContainer/CameraLabel"

var npcs: Array = []
var selected_npc: Node3D = null

func _ready():
    # 连接UI按钮
    start_btn.pressed.connect(_on_start_recording)
    stop_btn.pressed.connect(_on_stop_recording)
    
    $"../UI/RecordingPanel/VBoxContainer/HBoxContainer/FreeCamBtn".pressed.connect(_on_free_cam)
    $"../UI/RecordingPanel/VBoxContainer/HBoxContainer/FollowBtn".pressed.connect(_on_follow_cam)
    $"../UI/RecordingPanel/VBoxContainer/HBoxContainer/CinemaBtn".pressed.connect(_on_cinema_cam)
    
    # 连接相机切换信号
    camera_system.camera_switched.connect(_on_camera_switched)
    
    # 连接录制信号
    video_recorder.recording_started.connect(_on_recording_started)
    video_recorder.recording_stopped.connect(_on_recording_stopped)
    
    # 生成NPC
    _spawn_npcs()
    
    # 初始化完成
    print("Game Controller initialized")
    print("Controls:")
    print("  WASD - Move (Free Cam)")
    print("  Mouse - Look (Free Cam, hold Right Click)")
    print("  Q/E - Up/Down (Free Cam)")
    print("  ESC - Toggle mouse capture")
    print("  F5 - Quick Screenshot")
    print("  F6 - Start/Stop Recording")

func _spawn_npcs():
    """生成测试NPC"""
    var npc_scene = load("res://scenes/intelligent_npc_scene.tscn")
    if not npc_scene:
        push_warning("NPC scene not found, creating procedural NPCs")
        _create_procedural_npcs()
        return
    
    for i in range(5):
        var npc = npc_scene.instantiate()
        npc.position = Vector3(randf() * 40 - 20, 0, randf() * 40 - 20)
        npc.npc_name = "NPC_" + str(i + 1)
        npc_container.add_child(npc)
        npcs.append(npc)
    
    print("Spawned " + str(npcs.size()) + " NPCs")

func _create_procedural_npcs():
    """创建程序化的测试NPC"""
    # 如果没有预制场景，这里创建简单的占位NPC
    for i in range(3):
        var npc = Node3D.new()
        npc.name = "NPC_" + str(i + 1)
        npc.position = Vector3(randf() * 20 - 10, 0, randf() * 20 - 10)
        npc_container.add_child(npc)
        npcs.append(npc)

func _process(_delta):
    # 快捷键处理
    if Input.is_action_just_pressed("ui_filedialog_show_hidden"):  # F5
        video_recorder.capture_screenshot()
    
    if Input.is_key_pressed(KEY_F6):
        if video_recorder.is_recording:
            _on_stop_recording()
        else:
            _on_start_recording()
    
    # 数字键切换NPC跟随
    for i in range(min(9, npcs.size())):
        if Input.is_key_pressed(KEY_1 + i):
            _follow_npc(npcs[i])

func _on_start_recording():
    var success = video_recorder.start_recording(camera_system.active_camera)
    if success:
        start_btn.disabled = true
        stop_btn.disabled = false

func _on_stop_recording():
    var path = video_recorder.stop_recording()
    start_btn.disabled = false
    stop_btn.disabled = true
    print("Recording saved to: " + path)

func _on_recording_started():
    status_label.text = "Status: Recording..."
    status_label.modulate = Color.RED

func _on_recording_stopped(output_path: String):
    status_label.text = "Status: Saved to " + output_path.get_file()
    status_label.modulate = Color.GREEN

func _on_free_cam():
    camera_system.switch_camera("free_fly")

func _on_follow_cam():
    if npcs.size() > 0:
        _follow_npc(npcs[0])

func _on_cinema_cam():
    camera_system.switch_camera("cinematic")
    # 设置一些电影镜头
    var cinema_cam = camera_system.cameras.get("cinematic")
    if cinema_cam and npcs.size() > 0:
        cinema_cam.create_preset_shot("establishing", npcs[0])
        cinema_cam.start_playback()

func _follow_npc(npc: Node3D):
    selected_npc = npc
    camera_system.follow_npc(npc, "third_person")
    camera_label.text = "Camera: Follow (" + npc.name + ")"

func _on_camera_switched(camera_name: String):
    camera_label.text = "Camera: " + camera_name.capitalize()
