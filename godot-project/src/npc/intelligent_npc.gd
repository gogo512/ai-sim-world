class_name IntelligentNPC
extends CharacterBody3D

## 智能NPC - 由LLM驱动的非玩家角色

signal dialogue_started(player: Node3D)
signal dialogue_ended()
signal action_performed(action: String, details: Dictionary)

@export var npc_name: String = "NPC"
@export var personality: String = "友善、好奇、乐于助人"
@export var role: String = "村民"  # 商人、守卫、村民等
@export var detection_radius: float = 5.0
@export var interaction_cooldown: float = 2.0

@onready var llm_client: LLMClient = $LLMClient
@onready var memory: NPCMemory = $Memory
@onready var detection_area: Area3D = $DetectionArea
@onready var dialogue_ui: CanvasLayer = $DialogueUI

var nearby_players: Array = []
var current_player: Node3D = null
var is_in_dialogue: bool = false
var last_interaction_time: float = 0.0
var conversation_history: Array = []
var pending_action: Dictionary = {}

func _ready():
    # 初始化碰撞区域
    if detection_area:
        detection_area.get_child(0).shape.radius = detection_radius
        detection_area.body_entered.connect(_on_body_entered)
        detection_area.body_exited.connect(_on_body_exited)
    
    # 连接LLM响应
    llm_client.response_received.connect(_on_llm_response)
    llm_client.request_failed.connect(_on_llm_failed)
    
    # 初始化UI
    if dialogue_ui:
        dialogue_ui.hide()

func _physics_process(delta):
    # 基础AI行为 (巡逻、 idle等)
    _perform_idle_behavior(delta)
    
    # 处理待执行动作
    if pending_action.has("action"):
        _execute_action(pending_action)
        pending_action = {}

func _perform_idle_behavior(delta):
    """NPC空闲时的基础行为"""
    if is_in_dialogue:
        return
    
    # 简单的随机移动
    if randf() < 0.01:
        var random_direction = Vector3(randf() - 0.5, 0, randf() - 0.5).normalized()
        velocity = random_direction * 2.0
    else:
        velocity = velocity.move_toward(Vector3.ZERO, delta * 5.0)
    
    move_and_slide()

func interact(player: Node3D, interaction_type: String = "talk", context: Dictionary = {}):
    """
    玩家与NPC交互
    
    Args:
        player: 玩家节点
        interaction_type: 交互类型 (talk, trade, quest等)
        context: 额外上下文
    """
    if Time.get_unix_time_from_system() - last_interaction_time < interaction_cooldown:
        return
    
    last_interaction_time = Time.get_unix_time_from_system()
    current_player = player
    is_in_dialogue = true
    
    dialogue_started.emit(player)
    
    # 构建提示词
    var prompt = _build_interaction_prompt(interaction_type, context)
    
    # 发送给LLM
    var llm_context = {
        "personality": personality,
        "role": role,
        "memories": memory.get_memory_summary(),
        "current_situation": _get_current_situation(),
        "conversation_history": conversation_history
    }
    
    llm_client.send_message(prompt, llm_context, str(get_instance_id()))
    
    # 记录交互
    memory.add_memory("Interacted with player using: " + interaction_type, 0.6, player.name)

func _build_interaction_prompt(interaction_type: String, context: Dictionary) -> String:
    """构建LLM提示词"""
    var prompt = ""
    
    match interaction_type:
        "talk":
            prompt = "玩家正在和你交谈。请自然地回应。"
            if context.has("player_message"):
                prompt += " 玩家说: \"" + context.player_message + "\""
        "greet":
            prompt = "玩家第一次接近你。请友好地打招呼。"
        "trade":
            prompt = "玩家想要和你交易。作为" + role + "，你有哪些商品？"
        "quest":
            prompt = "玩家询问是否有任务。作为" + role + "，你能提供什么帮助？"
        _:
            prompt = "玩家与你互动。"
    
    return prompt

func _get_current_situation() -> String:
    """获取当前情况描述"""
    var situation = "You are a " + role + " named " + npc_name + "."
    situation += " You are at position " + str(global_position.round()) + "."
    
    if nearby_players.size() > 0:
        situation += " There are " + str(nearby_players.size()) + " players nearby."
    
    return situation

func _on_llm_response(response: String, request_id: String):
    """处理LLM响应"""
    if request_id != str(get_instance_id()):
        return
    
    # 解析响应 (可能包含动作指令)
    var parsed = _parse_response(response)
    
    # 显示对话
    _show_dialogue(parsed.text)
    
    # 执行动作
    if parsed.has("action"):
        pending_action = parsed.action
    
    # 记录对话
    conversation_history.append({"role": "assistant", "content": parsed.text})
    memory.add_memory("Said to player: " + parsed.text, 0.5)
    
    # 限制历史长度
    if conversation_history.size() > 10:
        conversation_history.pop_front()

func _parse_response(response: String) -> Dictionary:
    """解析LLM响应，提取文本和动作"""
    var result = {"text": response, "action": null}
    
    # 检查是否有动作标记 [ACTION:...]
    var action_regex = RegEx.new()
    action_regex.compile("\\[ACTION:(.+?)\\]")
    
    var matches = action_regex.search_all(response)
    if matches.size() > 0:
        var action_text = matches[0].get_string(1)
        result.action = JSON.parse_string(action_text)
        
        # 从文本中移除动作标记
        result.text = action_regex.sub(response, "", true).strip_edges()
    
    return result

func _execute_action(action: Dictionary):
    """执行NPC动作"""
    if not action.has("type"):
        return
    
    match action.type:
        "move":
            if action.has("position"):
                var target = Vector3(action.position.x, action.position.y, action.position.z)
                # 使用导航移动到目标
                print(npc_name + " moving to " + str(target))
        "give_item":
            if action.has("item") and current_player:
                print(npc_name + " giving " + action.item + " to " + current_player.name)
        "emote":
            if action.has("emote"):
                _play_emote(action.emote)
        _:
            print(npc_name + " performing action: " + action.type)
    
    action_performed.emit(action.type, action)

func _play_emote(emote_name: String):
    """播放表情动画"""
    print(npc_name + " emotes: " + emote_name)
    # 这里可以播放实际的动画

func _show_dialogue(text: String):
    """显示对话UI"""
    if dialogue_ui:
        # 更新UI显示
        dialogue_ui.show()
        # 这里应该设置Label文本等
    
    print(npc_name + ": " + text)

func _on_llm_failed(error: String, request_id: String):
    """处理LLM请求失败"""
    if request_id != str(get_instance_id()):
        return
    
    _show_dialogue("... (seems confused)")
    push_error("LLM request failed: " + error)

func end_dialogue():
    """结束对话"""
    is_in_dialogue = false
    current_player = null
    
    if dialogue_ui:
        dialogue_ui.hide()
    
    dialogue_ended.emit()

func _on_body_entered(body: Node3D):
    """检测玩家进入范围"""
    if body.is_in_group("players"):
        nearby_players.append(body)
        if not is_in_dialogue:
            interact(body, "greet")

func _on_body_exited(body: Node3D):
    """检测玩家离开范围"""
    if body.is_in_group("players"):
        nearby_players.erase(body)
        if body == current_player:
            end_dialogue()

# 保存/加载
func save_data() -> Dictionary:
    return {
        "name": npc_name,
        "position": [global_position.x, global_position.y, global_position.z],
        "memory_path": "user://npc_" + str(get_instance_id()) + "_memory.json"
    }

func load_data(data: Dictionary):
    npc_name = data.get("name", npc_name)
    if data.has("position"):
        global_position = Vector3(data.position[0], data.position[1], data.position[2])
    if data.has("memory_path"):
        memory.load_from_disk(data.memory_path)
