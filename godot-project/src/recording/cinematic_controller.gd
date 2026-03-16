extends Camera3D

## 电影模式相机控制器

@export var waypoint_reach_distance: float = 0.5
@export var default_move_speed: float = 2.0
@export var smooth_rotation: bool = true

var waypoints: Array = []
var current_waypoint_index: int = 0
var is_playing: bool = false
var playback_speed: float = 1.0

# 电影效果设置
@export var depth_of_field_enabled: bool = true
@export var motion_blur_enabled: bool = false
@export var vignette_intensity: float = 0.3

func _ready():
    pass

func add_waypoint(position: Vector3, look_at_target: Vector3 = Vector3.ZERO, duration: float = 5.0):
    """
    添加相机路径点
    
    Args:
        position: 相机位置
        look_at_target: 看向的目标点
        duration: 在该点的停留时间
    """
    waypoints.append({
        "position": position,
        "look_at": look_at_target,
        "duration": duration,
        "ease_in": true,
        "ease_out": true
    })

func clear_waypoints():
    """清除所有路径点"""
    waypoints.clear()
    current_waypoint_index = 0

func start_playback(speed: float = 1.0):
    """开始播放电影序列"""
    if waypoints.is_empty():
        push_warning("No waypoints set for cinematic camera!")
        return
    
    is_playing = true
    playback_speed = speed
    current_waypoint_index = 0
    
    # 设置到第一个路径点
    _move_to_waypoint(0)

func stop_playback():
    """停止播放"""
    is_playing = false

func pause_playback():
    """暂停播放"""
    is_playing = false

func _process(delta):
    if not is_playing or waypoints.is_empty():
        return
    
    var current_waypoint = waypoints[current_waypoint_index]
    var target_pos = current_waypoint.position
    
    # 移动相机
    var move_speed = default_move_speed * playback_speed
    global_position = global_position.move_toward(target_pos, move_speed * delta)
    
    # 旋转相机
    if smooth_rotation:
        var target_look = current_waypoint.look_at
        if target_look != Vector3.ZERO:
            var target_transform = transform.looking_at(target_look, Vector3.UP)
            transform = transform.interpolate_with(target_transform, delta * 2.0)
    else:
        if current_waypoint.look_at != Vector3.ZERO:
            look_at(current_waypoint.look_at)
    
    # 检查是否到达路径点
    if global_position.distance_to(target_pos) < waypoint_reach_distance:
        _on_waypoint_reached()

func _on_waypoint_reached():
    """到达路径点后的处理"""
    current_waypoint_index += 1
    
    if current_waypoint_index >= waypoints.size():
        # 循环播放
        current_waypoint_index = 0
    
    _move_to_waypoint(current_waypoint_index)

func _move_to_waypoint(index: int):
    """移动到指定路径点"""
    if index < 0 or index >= waypoints.size():
        return
    
    var waypoint = waypoints[index]
    
    # 创建过渡动画
    var tween = create_tween()
    tween.set_trans(Tween.TRANS_CUBIC)
    tween.set_ease(Tween.EASE_IN_OUT)
    
    # 这里可以添加更多效果

func create_preset_shot(shot_type: String, target: Node3D = null):
    """
    创建预设镜头
    
    Args:
        shot_type: 镜头类型 (establishing, close_up, over_shoulder, etc.)
        target: 目标对象
    """
    if not target:
        return
    
    clear_waypoints()
    
    match shot_type:
        "establishing":
            # 建立镜头 - 展示环境
            add_waypoint(target.global_position + Vector3(0, 10, 20), target.global_position, 5.0)
            add_waypoint(target.global_position + Vector3(15, 8, 15), target.global_position + Vector3(5, 0, 0), 5.0)
        
        "close_up":
            # 特写镜头
            add_waypoint(target.global_position + Vector3(0, 1.7, 1.5), target.global_position + Vector3(0, 1.7, 0), 3.0)
        
        "over_shoulder":
            # 过肩镜头
            add_waypoint(target.global_position + Vector3(-1, 1.7, -1), target.global_position + Vector3(2, 1.7, 2), 4.0)
        
        "tracking":
            # 跟踪镜头
            for i in range(5):
                var angle = i * PI / 2
                var pos = target.global_position + Vector3(cos(angle) * 5, 2, sin(angle) * 5)
                add_waypoint(pos, target.global_position, 3.0)

func apply_cinematic_effects(enable: bool):
    """应用电影效果"""
    # 这里可以添加后期处理效果
    # 如景深、晕影、色调映射等
    pass
