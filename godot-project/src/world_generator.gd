extends Node

## 自动场景生成器 - 用于快速创建测试场景

@export var npc_count: int = 5
@export var world_size: float = 50.0
@export var generate_on_ready: bool = true

var npc_scene = preload("res://scenes/intelligent_npc_scene.tscn")

func _ready():
    if generate_on_ready:
        generate_world()

func generate_world():
    """生成完整的世界场景"""
    print("Generating AI Simulation World...")
    
    # 生成NPC
    _generate_npcs()
    
    # 生成环境物体
    _generate_environment()
    
    print("World generation complete!")

func _generate_npcs():
    """生成智能NPC"""
    var npc_container = get_node_or_null("../NPCs")
    if not npc_container:
        npc_container = Node3D.new()
        npc_container.name = "NPCs"
        get_parent().add_child(npc_container)
    
    # NPC配置
    var npc_configs = [
        {"name": "艾丽斯", "role": "商人", "personality": "精明、健谈、喜欢讲价", "pos": Vector3(10, 0, 10)},
        {"name": "鲍勃", "role": "守卫", "personality": "严肃、忠诚、警惕", "pos": Vector3(-10, 0, 10)},
        {"name": "卡罗尔", "role": "村民", "personality": "友善、好奇、乐于助人", "pos": Vector3(10, 0, -10)},
        {"name": "大卫", "role": "铁匠", "personality": "粗犷、直率、技艺高超", "pos": Vector3(-10, 0, -10)},
        {"name": "伊芙", "role": "学者", "personality": "智慧、内向、热爱知识", "pos": Vector3(0, 0, 15)}
    ]
    
    for i in range(min(npc_count, npc_configs.size())):
        var config = npc_configs[i]
        var npc = npc_scene.instantiate() if npc_scene else _create_simple_npc(config)
        
        if npc_scene:
            npc.npc_name = config.name
            npc.role = config.role
            npc.personality = config.personality
        
        npc.position = config.pos
        npc_container.add_child(npc)
    
    print("Generated " + str(min(npc_count, npc_configs.size())) + " NPCs")

func _create_simple_npc(config: Dictionary) -> Node3D:
    """创建简单的NPC（当预制场景不存在时）"""
    var npc = CharacterBody3D.new()
    npc.name = config.name
    
    # 添加碰撞体
    var collision = CollisionShape3D.new()
    var shape = CapsuleShape3D.new()
    collision.shape = shape
    collision.position.y = 1
    npc.add_child(collision)
    
    # 添加可视化网格
    var mesh = MeshInstance3D.new()
    var capsule = CapsuleMesh.new()
    mesh.mesh = capsule
    mesh.position.y = 1
    
    # 随机颜色
    var material = StandardMaterial3D.new()
    material.albedo_color = Color(randf(), randf(), randf())
    mesh.material_override = material
    
    npc.add_child(mesh)
    
    # 添加名称标签
    var label = Label3D.new()
    label.text = config.name
    label.position.y = 2.2
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.font_size = 32
    label.outline_size = 4
    npc.add_child(label)
    
    return npc

func _generate_environment():
    """生成环境装饰"""
    var env_container = Node3D.new()
    env_container.name = "Environment"
    get_parent().add_child(env_container)
    
    # 生成一些树
    for i in range(10):
        var tree = _create_tree()
        tree.position = Vector3(
            randf() * world_size - world_size/2,
            0,
            randf() * world_size - world_size/2
        )
        # 避免在中心生成
        if tree.position.length() < 10:
            tree.position = tree.position.normalized() * 15
        env_container.add_child(tree)
    
    # 生成一些石头
    for i in range(8):
        var rock = _create_rock()
        rock.position = Vector3(
            randf() * world_size - world_size/2,
            0,
            randf() * world_size - world_size/2
        )
        if rock.position.length() < 8:
            rock.position = rock.position.normalized() * 12
        env_container.add_child(rock)

func _create_tree() -> Node3D:
    """创建一棵树"""
    var tree = Node3D.new()
    
    # 树干
    var trunk = MeshInstance3D.new()
    var trunk_mesh = CylinderMesh.new()
    trunk_mesh.top_radius = 0.2
    trunk_mesh.bottom_radius = 0.3
    trunk_mesh.height = 2.0
    trunk.mesh = trunk_mesh
    trunk.position.y = 1.0
    
    var trunk_mat = StandardMaterial3D.new()
    trunk_mat.albedo_color = Color(0.4, 0.25, 0.1)
    trunk.material_override = trunk_mat
    
    tree.add_child(trunk)
    
    # 树叶
    var leaves = MeshInstance3D.new()
    var leaves_mesh = SphereMesh.new()
    leaves_mesh.radius = 1.5
    leaves_mesh.height = 2.0
    leaves.mesh = leaves_mesh
    leaves.position.y = 2.5
    
    var leaves_mat = StandardMaterial3D.new()
    leaves_mat.albedo_color = Color(0.2, 0.6, 0.2)
    leaves.material_override = leaves_mat
    
    tree.add_child(leaves)
    
    return tree

func _create_rock() -> Node3D:
    """创建一块石头"""
    var rock = MeshInstance3D.new()
    var rock_mesh = SphereMesh.new()
    rock_mesh.radius = randf_range(0.3, 0.8)
    rock_mesh.height = rock_mesh.radius * 2
    rock.mesh = rock_mesh
    rock.position.y = rock_mesh.radius * 0.5
    
    var rock_mat = StandardMaterial3D.new()
    rock_mat.albedo_color = Color(0.5, 0.5, 0.55)
    rock.material_override = rock_mat
    
    return rock

func clear_world():
    """清除生成的世界"""
    var npc_container = get_node_or_null("../NPCs")
    if npc_container:
        for child in npc_container.get_children():
            child.queue_free()
    
    var env_container = get_node_or_null("../Environment")
    if env_container:
        env_container.queue_free()
    
    print("World cleared")
