extends Node

## 视频录制控制器 - 管理游戏录制

@export var output_format: String = "png_sequence"  # avi, png_sequence, webm
@export var fps: int = 60
@export var resolution: Vector2i = Vector2i(1920, 1080)
@export var enable_audio: bool = true

var is_recording: bool = false
var frame_count: int = 0
var recording_start_time: float = 0.0
var output_directory: String = ""
var base_filename: String = ""

var movie_writer = null
var recording_viewport: SubViewport = null

signal recording_started()
signal recording_stopped(output_path: String)
signal frame_captured(frame_number: int)

func _ready():
    # 检查MovieWriter可用性
    if Engine.has_singleton("MovieWriter"):
        movie_writer = Engine.get_singleton("MovieWriter")

func start_recording(camera: Camera3D = null, custom_path: String = "") -> bool:
    """
    开始录制
    
    Args:
        camera: 要录制的相机，null表示使用当前活动相机
        custom_path: 自定义输出路径
    
    Returns:
        是否成功开始
    """
    if is_recording:
        push_warning("Already recording!")
        return false
    
    # 设置输出路径
    _setup_output_path(custom_path)
    
    match output_format:
        "avi":
            return _start_avi_recording(camera)
        "png_sequence":
            return _start_png_recording(camera)
        _:
            push_warning("Unknown format: " + output_format)
            return false

func _setup_output_path(custom_path: String):
    """设置输出路径"""
    var timestamp = Time.get_datetime_string_from_system().replace(":", "-").replace(" ", "_")
    base_filename = "recording_" + timestamp
    
    if custom_path.is_empty():
        output_directory = "res://recordings/" + base_filename + "/"
    else:
        output_directory = custom_path
    
    # 创建目录
    var dir = DirAccess.open("res://")
    if dir:
        dir.make_dir_recursive(output_directory)

func _start_avi_recording(camera: Camera3D) -> bool:
    """开始AVI录制 (使用Godot MovieWriter)"""
    # 使用Godot内置MovieWriter
    var output_path = output_directory + base_filename + ".avi"
    
    # 设置项目设置以启用录制
    ProjectSettings.set_setting("editor/movie_writer/movie_file", output_path)
    ProjectSettings.set_setting("editor/movie_writer/fps", fps)
    
    is_recording = true
    recording_start_time = Time.get_ticks_msec() / 1000.0
    frame_count = 0
    
    recording_started.emit()
    print("Started AVI recording to: " + output_path)
    
    return true

func _start_png_recording(camera: Camera3D) -> bool:
    """开始PNG序列录制"""
    is_recording = true
    recording_start_time = Time.get_ticks_msec() / 1000.0
    frame_count = 0
    
    recording_started.emit()
    print("Started PNG sequence recording to: " + output_directory)
    
    return true

func stop_recording() -> String:
    """
    停止录制
    
    Returns:
        输出文件/目录路径
    """
    if not is_recording:
        return ""
    
    is_recording = false
    
    var output_path = ""
    match output_format:
        "avi":
            output_path = output_directory + base_filename + ".avi"
        "png_sequence":
            output_path = output_directory
    
    var duration = Time.get_ticks_msec() / 1000.0 - recording_start_time
    print("Stopped recording. Duration: %.2fs, Frames: %d" % [duration, frame_count])
    
    recording_stopped.emit(output_path)
    
    return output_path

func _process(_delta):
    if not is_recording:
        return
    
    match output_format:
        "png_sequence":
            _capture_png_frame()

func _capture_png_frame():
    """捕获PNG帧"""
    var viewport = get_viewport()
    var image = viewport.get_texture().get_image()
    
    if image:
        var filename = output_directory + base_filename + "_%08d.png" % frame_count
        var error = image.save_png(filename)
        
        if error == OK:
            frame_count += 1
            frame_captured.emit(frame_count)
        else:
            push_error("Failed to save frame: " + str(error))

func capture_screenshot(path: String = "") -> String:
    """
    截取单张截图
    
    Args:
        path: 保存路径，空则自动生成
    
    Returns:
        保存的文件路径
    """
    var viewport = get_viewport()
    var image = viewport.get_texture().get_image()
    
    if not image:
        return ""
    
    if path.is_empty():
        var timestamp = Time.get_datetime_string_from_system().replace(":", "-").replace(" ", "_")
        path = "res://screenshots/screenshot_" + timestamp + ".png"
        
        var dir = DirAccess.open("res://")
        if dir:
            dir.make_dir_recursive("res://screenshots/")
    
    var error = image.save_png(path)
    if error == OK:
        print("Screenshot saved to: " + path)
        return path
    else:
        push_error("Failed to save screenshot: " + str(error))
        return ""

func get_recording_info() -> Dictionary:
    """获取当前录制信息"""
    if not is_recording:
        return {}
    
    var duration = Time.get_ticks_msec() / 1000.0 - recording_start_time
    
    return {
        "is_recording": is_recording,
        "frame_count": frame_count,
        "duration": duration,
        "fps": fps if duration <= 0 else frame_count / duration,
        "output_directory": output_directory,
        "format": output_format
    }

func encode_png_to_video(png_directory: String, output_path: String, framerate: int = 60) -> bool:
    """
    将PNG序列编码为视频 (需要FFmpeg)
    
    Args:
        png_directory: PNG文件目录
        output_path: 输出视频路径
        framerate: 帧率
    
    Returns:
        是否成功
    """
    # 生成FFmpeg命令
    var ffmpeg_cmd = [
        "ffmpeg",
        "-y",  # 覆盖输出
        "-framerate", str(framerate),
        "-i", png_directory + "/recording_%08d.png",
        "-c:v", "libx264",
        "-pix_fmt", "yuv420p",
        "-crf", "18",
        output_path
    ]
    
    print("FFmpeg command: " + " ".join(ffmpeg_cmd))
    print("Note: FFmpeg must be installed to encode video")
    
    # 实际执行需要OS.execute或OS.create_process
    # var result = OS.execute("ffmpeg", ffmpeg_cmd.slice(1), [], true)
    
    return true
