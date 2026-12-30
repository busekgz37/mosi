extends Control

@onready var score_texture = %Score/ScoreTexture
@onready var score_label = %Score/ScoreLabel

var uyari_yazisi : Label
var uyari_tween : Tween

func _ready():
	add_to_group("GameUI")
	var marul_sayisi := 0
	for marul in get_tree().get_nodes_in_group("Marul"):
		if owner.is_ancestor_of(marul):
			marul_sayisi += 1
	GameManager.bolumu_baslat(marul_sayisi)
	Kayit.bolum_basladi(owner.scene_file_path) 
	uyari_yazisini_olustur()

func _process(_delta):
	score_label.text = "%d / %d" % [GameManager.score, GameManager.toplam_marul]

func uyari_goster(yazi : String):
	uyari_yazisi.text = yazi
	uyari_yazisi.modulate.a = 1.0
	if uyari_tween:
		uyari_tween.kill()
	uyari_tween = create_tween()
	uyari_tween.tween_interval(1.8)
	uyari_tween.tween_property(uyari_yazisi, "modulate:a", 0.0, 0.4)

func uyari_yazisini_olustur():
	uyari_yazisi = Label.new()
	uyari_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	uyari_yazisi.add_theme_font_override("font", score_label.get_theme_font("font"))
	uyari_yazisi.add_theme_font_size_override("font_size", 40)
	uyari_yazisi.add_theme_color_override("font_color", Color(1, 0, 0.016))
	uyari_yazisi.add_theme_color_override("font_outline_color", Color.WHITE)
	uyari_yazisi.add_theme_constant_override("outline_size", 10)
	uyari_yazisi.modulate.a = 0.0
	get_parent().add_child.call_deferred(uyari_yazisi)
	uyari_yazisi.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	uyari_yazisi.offset_top = 90.0
