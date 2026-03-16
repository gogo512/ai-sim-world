extends Camera3D

## 自由飞行相机控制器

@export var move_speed: float = 10.0
@export var look_sensitivity: float = 0.3
@export var fast_multiplier: float = 3.0

var rotation_x: float = 0.0
var rotation_y: float = 0.0
var is_active: bool = false

func _ready():
    # 设置初始旋转
    rotation_x = rotation_degrees.x
    rotation_y = rotation_degrees.y

func _input(event):
    if not current:
        return
    
    # 鼠标控制视角
    if event is InputEventMouseMotion and is_active:
        rotation_y -= event.relative.x * look_sensitivity
        rotation_x -= event.relative.y * look_sensitivity
        rotation_x = clamp(rotation_x, -89, 89)
        
        rotation_degrees = Vector3(rotation_x, rotation_y, 0)
    
    # 切换鼠标捕获
    if event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
        is_active = !is_active
        Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED if is_active else Input.MOUSE_MODE_VISIBLE)

func _process(delta):
    if not current:
        return
    
    # 激活时捕获鼠标
    if current and not is_active and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        is_active = true
        Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
    
    var speed = move_speed
    if Input.is_key_pressed(KEY_SHIFT):
        speed *= fast_multiplier
    
    # WASD移动
    var input_dir = Vector3.ZERO
    
    if Input.is_key_pressed(KEY_W):
        input_dir.z -= 1
    if Input.is_key_pressed(KEY_S):
        input_dir.z += 1
    if Input.is_key_pressed(KEY_A):
        input_dir.x -= 1
    if Input.is_key_pressed(KEY_D):
        input_dir.x += 1
    if Input.is_key_pressed(KEY_Q):
        input_dir.y -= 1
    if Input.is_key_pressed(KEY_E):
        input_dir.y += 1
    
    if input_dir != Vector3.ZERO:
        input_dir = input_dir.normalized()
        var move_dir = transform.basis * input_dir
        global_position += move_dir * speed * delta

func _exit_tree():
    Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
