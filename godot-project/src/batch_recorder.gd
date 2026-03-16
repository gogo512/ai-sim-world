extends Node

## 批量录制控制器 - 用于自动化多角度录制

@export var auto_record: bool = false
@export var record_duration: float = 30.0  # 每个视角录制时长
@export var cameras_to_use: Array[String] = ["free_fly", "npc_follow", "cinematic"]
@export var npcs_to_follow: Array[int] = [0, 1, 2]  # 要跟随的NPC索引

@onready var camera_system: Node = $"../CameraSystem"
@onready var video_recorder: Node = $"../VideoRecorder"
@onready var npc_container: Node3D = $"../NPCs"

var is_batch_recording: bool = false
var current_recording_index: int = 0
var recording_timer: float = 0.0
var recordings_queue: Array = []

signal batch_recording_completed(all_files: Array)

func _ready():
    if auto_record:
        start_batch_recording()

func start_batch_recording():
    """开始批量录制多个视角"""
    if is_batch_recording:
        return
    
    is_batch_recording = true
    current_recording_index = 0
    recordings_queue = []
    
    # 构建录制队列
    _build_recording_queue()
    
    print("Starting batch recording with " + str(recordings_queue.size()) + " shots")
    
    # 开始第一个录制
    _start_next_recording()

func _build_recording_queue():
    """构建录制任务队列"""
    # 自由飞行视角
    if cameras_to_use.has("free_fly"):
        recordings_queue.append({
            "type": "free_fly",
            "camera": "free_fly",
            "duration": record_duration,
            "name": "free_exploration"
        })
    
    # NPC跟随视角
    if cameras_to_use.has("npc_follow"):
        for npc_idx in npcs_to_follow:
            if npc_container and npc_idx < npc_container.get_child_count():
                recordings_queue.append({
                    "type": "npc_follow",
                    "camera": "npc_follow",
                    "npc_index": npc_idx,
                    "duration": record_duration,
                    "name": "follow_npc_" + str(npc_idx)
                })
    
    # 电影模式
    if cameras_to_use.has("cinematic"):
        recordings_queue.append({
            "type": "cinematic",
            "camera": "cinematic",
            "duration": record_duration,
            "name": "cinematic_sequence"
        })

func _start_next_recording():
    """开始下一个录制任务"""
    if current_recording_index >= recordings_queue.size():
        _finish_batch_recording()
        return
    
    var task = recordings_queue[current_recording_index]
    
    # 设置相机
    match task.type:
        "free_fly":
            camera_system.switch_camera("free_fly")
            # 设置一些有趣的初始位置
            camera_system.set_free_cam_position(
                Vector3(20, 15, 20),
                Vector3(0, 0, 0)
            )
        
        "npc_follow":
            var npc = npc_container.get_child(task.npc_index)
            if npc:
                camera_system.follow_npc(npc, "third_person")
        
        "cinematic":
            camera_system.switch_camera("cinematic")
            if npc_container and npc_container.get_child_count() > 0:
                var cinema_cam = camera_system.cameras.get("cinematic")
                if cinema_cam:
                    cinema_cam.create_preset_shot("establishing", npc_container.get_child(0))
                    cinema_cam.start_playback()
    
    # 开始录制
    var output_path = "res://recordings/batch_" + task.name + "_"
    video_recorder.output_format = "png_sequence"
    video_recorder.start_recording(null, output_path)
    
    recording_timer = 0.0
    
    print("Recording [" + str(current_recording_index + 1) + "/" + str(recordings_queue.size()) + "]: " + task.name)

func _process(delta):
    if not is_batch_recording:
        return
    
    if not video_recorder.is_recording:
        return
    
    recording_timer += delta
    
    var current_task = recordings_queue[current_recording_index]
    
    # 检查是否超时
    if recording_timer >= current_task.duration:
        # 停止当前录制
        var output = video_recorder.stop_recording()
        print("Saved: " + output)
        
        # 移动到下一个
        current_recording_index += 1
        
        # 短暂延迟后开始下一个
        await get_tree().create_timer(1.0).timeout
        _start_next_recording()

func _finish_batch_recording():
    """完成批量录制"""
    is_batch_recording = false
    
    print("Batch recording completed!")
    print("Total recordings: " + str(recordings_queue.size()))
    
    batch_recording_completed.emit([])

func stop_batch_recording():
    """停止批量录制"""
    if video_recorder.is_recording:
        video_recorder.stop_recording()
    
    is_batch_recording = false
    print("Batch recording stopped")

func generate_timelapse(interval: float = 1.0, duration: float = 60.0):
    """生成延时摄影"""
    print("Starting timelapse recording...")
    
    # 使用PNG序列，降低采样率
    video_recorder.output_format = "png_sequence"
    video_recorder.fps = int(1.0 / interval)
    
    # 选择一个好的俯瞰位置
    camera_system.switch_camera("free_fly")
    camera_system.set_free_cam_position(
        Vector3(0, 30, 0),
        Vector3(0, 0, 0)
    )
    
    video_recorder.start_recording()
    
    # 在指定时间后停止
    await get_tree().create_timer(duration).timeout
    
    var output = video_recorder.stop_recording()
    print("Timelapse saved to: " + output)
    
    return output
