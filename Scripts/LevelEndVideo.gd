extends CanvasLayer
 
@onready var video_player: VideoStreamPlayer = $Control/VideoStreamPlayer 
var next_scene: PackedScene
var finished_once := false
 
func _ready() -> void:
	video_player.finished.connect(_on_video_finished)
	add_to_group("AraVideo") 
	arayuzu_goster(false) 
 
func play_video(video: VideoStream, target_scene: PackedScene) -> void:
	next_scene = target_scene
	video_player.stream = video
	video_player.play()
 
func _on_video_finished() -> void:
	if finished_once:
		return
	finished_once = true
	video_player.stop()
	queue_free()
	if next_scene != null:
		SceneTransition.load_scene(next_scene)
	else:
		arayuzu_goster(true)
		push_warning("Sonraki bölüm atanmadı.")

func arayuzu_goster(gorunsun: bool) -> void:
	for arayuz in get_tree().get_nodes_in_group("GameUI"):
		arayuz.get_parent().visible = gorunsun
