class_name NPCMemory
extends Node

## NPC记忆系统 - 管理NPC的记忆和经历

@export var max_short_term_memories: int = 10
@export var max_long_term_memories: int = 100
@export var memory_decay_time: float = 300.0  # 5分钟

var short_term_memory: Array = []  # 短期记忆
var long_term_memory: Array = []   # 长期记忆
var memory_importance: Dictionary = {}

func _ready():
    pass

func add_memory(event: String, importance: float = 0.5, source: String = ""):
    """
    添加新记忆
    
    Args:
        event: 记忆内容
        importance: 重要性 (0.0 - 1.0)
        source: 记忆来源
    """
    var memory = {
        "id": str(Time.get_unix_time_from_system()) + "_" + str(randi()),
        "event": event,
        "importance": importance,
        "source": source,
        "timestamp": Time.get_unix_time_from_system(),
        "access_count": 0
    }
    
    short_term_memory.append(memory)
    
    # 短期记忆溢出时，将重要的转移到长期记忆
    if short_term_memory.size() > max_short_term_memories:
        var oldest = short_term_memory.pop_front()
        if oldest.importance > 0.7:
            _store_long_term(oldest)
    
    # 非常重要的记忆直接存入长期记忆
    if importance > 0.9:
        _store_long_term(memory)

func _store_long_term(memory: Dictionary):
    """存储到长期记忆"""
    long_term_memory.append(memory)
    
    # 长期记忆溢出时，删除最不重要的
    if long_term_memory.size() > max_long_term_memories:
        long_term_memory.sort_custom(func(a, b): return a.importance < b.importance)
        long_term_memory.pop_front()

func query_memories(query: String, limit: int = 5) -> Array:
    """
    检索相关记忆
    
    Args:
        query: 查询关键词
        limit: 返回数量限制
    
    Returns:
        相关记忆列表
    """
    var all_memories = short_term_memory + long_term_memory
    var scored_memories = []
    
    for memory in all_memories:
        var score = _calculate_relevance(memory, query)
        scored_memories.append({"memory": memory, "score": score})
    
    # 按相关性排序
    scored_memories.sort_custom(func(a, b): return a.score > b.score)
    
    var results = []
    for i in range(min(limit, scored_memories.size())):
        var mem = scored_memories[i].memory
        mem.access_count += 1
        results.append(mem.event)
    
    return results

func _calculate_relevance(memory: Dictionary, query: String) -> float:
    """计算记忆与查询的相关性分数"""
    var score = memory.importance
    
    # 简单关键词匹配
    var query_words = query.to_lower().split(" ")
    var event_lower = memory.event.to_lower()
    
    for word in query_words:
        if event_lower.find(word) != -1:
            score += 0.2
    
    # 时间衰减
    var age = Time.get_unix_time_from_system() - memory.timestamp
    var decay = age / memory_decay_time
    score *= max(0.1, 1.0 - decay * 0.1)
    
    # 访问频率加权
    score += memory.access_count * 0.05
    
    return score

func get_memory_summary() -> String:
    """获取记忆摘要用于LLM上下文"""
    var summary = ""
    
    if short_term_memory.size() > 0:
        summary += "Recent memories:\n"
        for i in range(min(3, short_term_memory.size())):
            var mem = short_term_memory[short_term_memory.size() - 1 - i]
            summary += "- " + mem.event + "\n"
    
    if long_term_memory.size() > 0:
        summary += "\nImportant long-term memories:\n"
        var important = long_term_memory.filter(func(m): return m.importance > 0.8)
        for i in range(min(3, important.size())):
            summary += "- " + important[i].event + "\n"
    
    return summary

func clear_memories():
    """清除所有记忆"""
    short_term_memory.clear()
    long_term_memory.clear()

func save_to_disk(path: String):
    """保存记忆到磁盘"""
    var data = {
        "short_term": short_term_memory,
        "long_term": long_term_memory
    }
    var file = FileAccess.open(path, FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(data))
        file.close()

func load_from_disk(path: String):
    """从磁盘加载记忆"""
    if not FileAccess.file_exists(path):
        return
    
    var file = FileAccess.open(path, FileAccess.READ)
    if file:
        var json = JSON.new()
        var error = json.parse(file.get_as_text())
        file.close()
        
        if error == OK:
            var data = json.data
            if data.has("short_term"):
                short_term_memory = data.short_term
            if data.has("long_term"):
                long_term_memory = data.long_term
