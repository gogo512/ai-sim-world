class_name LLMClient
extends Node

## LLM客户端 - 处理与大语言模型的交互

signal response_received(response: String, request_id: String)
signal request_failed(error: String, request_id: String)

@export var provider: String = "openai"  # openai, local, azure
@export var model: String = "gpt-4"
@export var temperature: float = 0.7
@export var max_tokens: int = 500
@export var timeout: float = 30.0

var http_request: HTTPRequest
var pending_requests: Dictionary = {}
var api_key: String = ""
var base_url: String = "https://api.openai.com/v1/chat/completions"

func _ready():
    http_request = HTTPRequest.new()
    add_child(http_request)
    http_request.request_completed.connect(_on_request_completed)
    
    # 从环境变量加载API key
    api_key = OS.get_environment("OPENAI_API_KEY")
    if api_key.is_empty():
        push_warning("OPENAI_API_KEY not set. LLM features will not work.")

func send_message(prompt: String, context: Dictionary = {}, request_id: String = "") -> String:
    """
    发送消息到LLM并获取响应
    
    Args:
        prompt: 用户提示词
        context: 额外的上下文信息
        request_id: 请求标识符
    
    Returns:
        request_id for tracking
    """
    if request_id.is_empty():
        request_id = str(Time.get_unix_time_from_system()) + "_" + str(randi())
    
    var messages = _build_messages(prompt, context)
    
    match provider:
        "openai":
            return await _send_openai_request(messages, request_id)
        "local":
            return await _send_local_request(messages, request_id)
        _:
            request_failed.emit("Unknown provider: " + provider, request_id)
            return request_id
    
    return request_id

func _build_messages(prompt: String, context: Dictionary) -> Array:
    var messages = []
    
    # 系统提示词
    var system_prompt = """You are an AI NPC in a simulation world. 
Respond as your character would, based on your personality, memories, and current situation.
Keep responses concise (1-3 sentences) and in character."""
    
    if context.has("personality"):
        system_prompt += "\n\nYour personality: " + context.personality
    if context.has("memories"):
        system_prompt += "\n\nYour memories: " + context.memories
    if context.has("current_situation"):
        system_prompt += "\n\nCurrent situation: " + context.current_situation
    
    messages.append({"role": "system", "content": system_prompt})
    
    # 历史对话
    if context.has("conversation_history"):
        for msg in context.conversation_history:
            messages.append(msg)
    
    # 当前消息
    messages.append({"role": "user", "content": prompt})
    
    return messages

func _send_openai_request(messages: Array, request_id: String) -> String:
    if api_key.is_empty():
        request_failed.emit("API key not configured", request_id)
        return request_id
    
    var headers = [
        "Content-Type: application/json",
        "Authorization: Bearer " + api_key
    ]
    
    var body = {
        "model": model,
        "messages": messages,
        "temperature": temperature,
        "max_tokens": max_tokens
    }
    
    var json_body = JSON.stringify(body)
    pending_requests[request_id] = {"start_time": Time.get_ticks_msec()}
    
    var error = http_request.request(base_url, headers, HTTPClient.METHOD_POST, json_body)
    if error != OK:
        request_failed.emit("HTTP request failed: " + str(error), request_id)
    
    return request_id

func _send_local_request(messages: Array, request_id: String) -> String:
    # 本地模型支持 (llama.cpp等)
    var local_url = ProjectSettings.get_setting("ai/llm/local_model_path", "http://localhost:8080/completion")
    
    var headers = ["Content-Type: application/json"]
    
    var prompt_text = ""
    for msg in messages:
        prompt_text += msg.role + ": " + msg.content + "\n"
    
    var body = {
        "prompt": prompt_text,
        "temperature": temperature,
        "max_tokens": max_tokens,
        "stop": ["User:", "Assistant:"]
    }
    
    var json_body = JSON.stringify(body)
    pending_requests[request_id] = {"start_time": Time.get_ticks_msec()}
    
    var error = http_request.request(local_url, headers, HTTPClient.METHOD_POST, json_body)
    if error != OK:
        request_failed.emit("Local LLM request failed: " + str(error), request_id)
    
    return request_id

func _on_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray):
    # 找到对应的request_id
    var request_id = ""
    for id in pending_requests.keys():
        request_id = id
        break
    
    if request_id.is_empty():
        return
    
    pending_requests.erase(request_id)
    
    if result != HTTPRequest.RESULT_SUCCESS:
        request_failed.emit("Request failed with result: " + str(result), request_id)
        return
    
    if response_code != 200:
        request_failed.emit("HTTP error: " + str(response_code), request_id)
        return
    
    var json = JSON.new()
    var error = json.parse(body.get_string_from_utf8())
    if error != OK:
        request_failed.emit("JSON parse error", request_id)
        return
    
    var response_data = json.data
    var response_text = ""
    
    if response_data.has("choices") and response_data.choices.size() > 0:
        response_text = response_data.choices[0].message.content
    elif response_data.has("content"):
        response_text = response_data.content
    else:
        response_text = str(response_data)
    
    response_received.emit(response_text.strip_edges(), request_id)
