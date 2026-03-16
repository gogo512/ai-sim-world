class_name MultiCameraSystem
extends Node3D

## 多相机系统 - 支持任意视角切换和录制

signal camera_switched(camera_name: String)
signal recording_started(camera_name: String)
signal recording_stopped(output_path: String)

@export var enable_free_cam: bool = true
@export var enable_npc_follow: bool = true
@export var enable_cinematic: bool = true

var cameras: Dictionary = {}  # 相机字典
var active_camera: Camera3D = null
var recording_camera: Camera3D = null
var is_recording: bool = false
var recording_frame_count: int = 0

# 视角模式
enum ViewMode {
    FIRST_PERSON,   # 第一人称
    THIRD_PERSON,   # 第三人称
    FREE_FLY,       # 自由飞行
    NPC_FOLLOW,     # 跟随NPC
    CINEMATIC       # 电影模式
}

var current_view_mode: ViewMode = ViewMode.FREE_FLY
var target_npc: Node3D = null
var npc_offset: Vector3 = Vector3(0, 2, 5)

func _ready():
    # 初始化主相机
    _setup_main_camera()
    
    # 创建其他视角相机
    _create_free_fly_camera()
    _create_cinematic_camera()
    _create_npc_follow_camera()

func _setup_main_camera():
    """设置主相机"""
    var main_cam = Camera3D.new()
    main_cam.name = "MainCamera"
    main_cam.current = true
    add_child(main_cam)
    
    cameras["main"] = main_cam
    active_camera = main_cam

func _create_free_fly_camera():
    """创建自由飞行相机"""
    var free_cam = Camera3D.new()
    free_cam.name = "FreeFlyCamera"
    free_cam.position = Vector3(10, 10, 10)
    free_cam.look_at(Vector3.ZERO)
    
    # 添加控制脚本
    free_cam.set_script(load("res://src/recording/free_fly_controller.gd"))
    
    add_child(free_cam)
    cameras["free_fly"] = free_cam

func _create_cinematic_camera():
    """创建电影模式相机"""
    var cinema_cam = Camera3D.new()
    cinema_cam.name = "CinematicCamera"
    cinema_cam.position = Vector3(0, 5, 10)
    
    # 添加电影级控制
    cinema_cam.set_script(load("res://src/recording/cinematic_controller.gd"))
    
    add_child(cinema_cam)
    cameras["cinematic"] = cinema_cam

func _create_npc_follow_camera():
    """创建NPC跟随相机"""
    var follow_cam = Camera3D.new()
    follow_cam.name = "NPCFollowCamera"
    
    # 添加跟随脚本
    follow_cam.set_script(load("res://src/recording/npc_follow_controller.gd"))
    
    add_child(follow_cam)
    cameras["npc_follow"] = follow_cam

func switch_camera(camera_name: String, transition_time: float = 0.5):
    """
    切换到指定相机
    
    Args:
        camera_name: 相机名称
        transition_time: 过渡时间
    """
    if not cameras.has(camera_name):
        push_warning("Camera not found: " + camera_name)
        return
    
    var new_camera = cameras[camera_name]
    
    if active_camera == new_camera:
        return
    
    # 如果有过渡效果，创建过渡动画
    if transition_time > 0:
        await _camera_transition(active_camera, new_camera, transition_time)
    
    # 切换相机
    if active_camera:
        active_camera.current = false
    
    new_camera.current = true
    active_camera = new_camera
    
    # 更新视角模式
    _update_view_mode(camera_name)
    
    camera_switched.emit(camera_name)
    print("Switched to camera: " + camera_name)

func _camera_transition(from_cam: Camera3D, to_cam: Camera3D, duration: float):
    """相机过渡效果"""
    var tween = create_tween()
    
    # 保存原始位置和旋转
    var start_pos = from_cam.global_position
    var start_rot = from_cam.global_rotation
    var end_pos = to_cam.global_position
    var end_rot = to_cam.global_rotation
    
    # 临时过渡相机
    var transition_cam = Camera3D.new()
    transition_cam.global_position = start_pos
    transition_cam.global_rotation = start_rot
    transition_cam.current = true
    add_child(transition_cam)
    
    # 动画
    tween.parallel().tween_property(transition_cam, "global_position", end_pos, duration)
    tween.parallel().tween_property(transition_cam, "global_rotation", end_rot, duration)
    
    await tween.finished
    
    transition_cam.queue_free()

func _update_view_mode(camera_name: String):
    """根据相机名称更新视角模式"""
    match camera_name:
        "main":
            current_view_mode = ViewMode.FREE_FLY
        "free_fly":
            current_view_mode = ViewMode.FREE_FLY
        "cinematic":
            current_view_mode = ViewMode.CINEMATIC
        "npc_follow":
            current_view_mode = ViewMode.NPC_FOLLOW

func follow_npc(npc: Node3D, mode: String = "third_person"):
    """
    设置相机跟随NPC
    
    Args:
        npc: 目标NPC
        mode: 跟随模式 (first_person, third_person, orbit)
    """
    target_npc = npc
    
    var follow_cam = cameras.get("npc_follow")
    if follow_cam and follow_cam.has_method("set_target"):
        follow_cam.set_target(npc, mode)
    
    switch_camera("npc_follow")

func set_free_cam_position(pos: Vector3, look_at_target: Vector3 = Vector3.ZERO):
    """设置自由相机位置"""
    var free_cam = cameras.get("free_fly")
    if free_cam:
        free_cam.global_position = pos
        free_cam.look_at(look_at_target)

func start_recording(camera_name: String = "") -> bool:
    """
    开始录制
    
    Args:
        camera_name: 指定录制哪个相机，空字符串表示当前活动相机
    
    Returns:
        是否成功开始录制
    """
    if is_recording:
        push_warning("Already recording!")
        return false
    
    if not camera_name.is_empty():
        switch_camera(camera_name)
    
    recording_camera = active_camera
    is_recording = true
    recording_frame_count = 0
    
    # 创建录制目录
    var recording_dir = ProjectSettings.get_setting("recording/output_path", "res://recordings/")
    var dir = DirAccess.open("res://")
    if dir:
        dir.make_dir_recursive(recording_dir)
    
    recording_started.emit(recording_camera.name)
    print("Started recording from camera: " + recording_camera.name)
    
    return true

func stop_recording() -> String:
    """
    停止录制
    
    Returns:
        录制文件路径
    """
    if not is_recording:
        return ""
    
    is_recording = false
    
    var output_path = _generate_output_path()
    
    recording_stopped.emit(output_path)
    print("Stopped recording. Frames captured: " + str(recording_frame_count))
    
    return output_path

func _generate_output_path() -> String:
    """生成输出文件路径"""
    var timestamp = Time.get_datetime_string_from_system().replace(":", "-")
    var base_path = ProjectSettings.get_setting("recording/output_path", "res://recordings/")
    return base_path + "recording_" + timestamp + ".avi"

func capture_frame() -> Image:
    """捕获当前帧"""
    if not active_camera:
        return null
    
    var viewport = get_viewport()
    var texture = viewport.get_texture()
    return texture.get_image()

func save_frame(path: String) -> bool:
    """保存当前帧到文件"""
    var image = capture_frame()
    if image:
        var error = image.save_png(path)
        if error == OK:
            recording_frame_count += 1
            return true
    return false

func get_available_cameras() -> Array:
    """获取所有可用相机名称"""
    return cameras.keys()

func get_camera_position(camera_name: String = "") -> Vector3:
    """获取相机位置"""
    var cam = active_camera
    if not camera_name.is_empty() and cameras.has(camera_name):
        cam = cameras[camera_name]
    
    return cam.global_position if cam else Vector3.ZERO

func get_active_camera() -> Camera3D:
    """获取当前活动相机"""
    return active_camera
