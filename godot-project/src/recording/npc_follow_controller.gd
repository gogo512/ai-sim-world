extends Camera3D

## NPC跟随相机控制器

@export var follow_distance: float = 5.0
@export var follow_height: float = 2.0
@export var follow_speed: float = 5.0
@export var rotation_speed: float = 3.0

var target: Node3D = null
var follow_mode: String = "third_person"  # first_person, third_person, orbit
var orbit_angle: float = 0.0
var orbit_speed: float = 0.5

func _ready():
    pass

func set_target(npc: Node3D, mode: String = "third_person"):
    """设置跟随目标"""
    target = npc
    follow_mode = mode
    
    if mode == "first_person":
        # 第一人称模式
        follow_distance = 0.0
        follow_height = 1.7  # 眼睛高度

func _process(delta):
    if not target:
        return
    
    match follow_mode:
        "first_person":
            _update_first_person(delta)
        "third_person":
            _update_third_person(delta)
        "orbit":
            _update_orbit(delta)

func _update_first_person(delta):
    """第一人称视角更新"""
    # 直接设置到NPC头部位置
    var head_pos = target.global_position + Vector3(0, follow_height, 0)
    global_position = head_pos
    
    # 跟随NPC的旋转
    if target is CharacterBody3D or target.has_method("get_facing_direction"):
        var facing = -target.global_transform.basis.z
        var target_rotation = atan2(facing.x, facing.z)
        rotation.y = lerp_angle(rotation.y, target_rotation, rotation_speed * delta)

func _update_third_person(delta):
    """第三人称视角更新"""
    var target_pos = target.global_position
    
    # 计算目标位置
    var offset = Vector3(0, follow_height, follow_distance)
    var desired_pos = target_pos + offset
    
    # 平滑跟随
    global_position = global_position.lerp(desired_pos, follow_speed * delta)
    
    # 始终看向目标
    look_at(target_pos + Vector3(0, 1, 0))

func _update_orbit(delta):
    """环绕视角更新"""
    if not target:
        return
    
    # 更新环绕角度
    orbit_angle += orbit_speed * delta
    
    var target_pos = target.global_position
    
    # 计算环绕位置
    var x = target_pos.x + cos(orbit_angle) * follow_distance
    var z = target_pos.z + sin(orbit_angle) * follow_distance
    var y = target_pos.y + follow_height
    
    global_position = Vector3(x, y, z)
    look_at(target_pos + Vector3(0, 1, 0))

func set_orbit_angle(angle: float):
    """设置环绕角度"""
    orbit_angle = angle

func set_follow_offset(height: float, distance: float):
    """设置跟随偏移"""
    follow_height = height
    follow_distance = distance
