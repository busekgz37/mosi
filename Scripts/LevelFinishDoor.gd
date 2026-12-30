extends Area2D
 
@export var next_scene: PackedScene
@export var ending_video: VideoStream
var triggered := false
const VIDEO_SCREEN = preload("res://Scenes/Prefabs/LevelEndVideo.tscn") 
const KILITLI_RENK := Color(0.45, 0.45, 0.45)

func _ready() -> void:
	GameManager.marullar_tamam.connect(_on_marullar_tamam)
	await get_tree().process_frame
	if not GameManager.hepsi_toplandi():
		$Sprite2D.modulate = KILITLI_RENK


func _on_marullar_tamam() -> void:
	create_tween().tween_property($Sprite2D, "modulate", Color.WHITE, 0.4)
	for body in get_overlapping_bodies(): 
		_on_body_entered(body)
 
func _on_body_entered(body: Node2D) -> void:
	if triggered or not body.is_in_group("Player"):
		return
	if not GameManager.hepsi_toplandi():
		get_tree().call_group("GameUI", "uyari_goster", "Kapı kilitli! %d marul daha topla" % GameManager.kalan_marul())
		return
	triggered = true
	Kayit.bolum_bitti(owner.scene_file_path) 
	set_deferred("monitoring", false)
	AudioManager.level_complete_sfx.play() 
	await body.kapidan_gir(global_position)
	if ending_video == null or ending_video.file.is_empty(): 
		if next_scene != null:
			SceneTransition.load_scene(next_scene)
		else:
			body.kapidan_don()
		return
	var video_screen = VIDEO_SCREEN.instantiate()
	get_tree().root.add_child(video_screen)
	video_screen.play_video(ending_video, next_scene) 
