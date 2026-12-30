extends Control

# Hikaye karelerini gösterir. Hem Intro.tscn hem Outro.tscn bunu kullanır.

@export var kareler : Array[Texture2D] = []
@export var gecis_suresi : float = 0.25 # Saniye, 0 ise geçiş anında olur
@export var outro_mu : bool = false # Outro bitince hep ana menüye döner

@onready var kare = $Kare
@onready var eski_kare = $EskiKare
@onready var ileri_butonu = $Ileri

var sira : int = 0
var bitti : bool = false
var tween : Tween

func _ready():
	if has_node("Atla"):
		$Atla.pressed.connect(atla)
	ileri_butonu.pressed.connect(ileri)
	kare.texture = kareler[0]
	eski_kare.hide()

func _unhandled_input(event):
	if event.is_echo():
		return
	if event.is_action_pressed("ui_left"):
		geri()
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("ui_accept"):
		ileri()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		ileri()

func ileri():
	if sira + 1 < kareler.size():
		kareyi_goster(sira + 1)
	else:
		atla()

func geri():
	if sira > 0:
		kareyi_goster(sira - 1)

# Yeni kare hemen gelir, eski kare üstünde yavaşça kaybolur
func kareyi_goster(yeni_sira : int):
	if bitti:
		return
	eski_kare.texture = kare.texture
	eski_kare.modulate.a = 1.0
	eski_kare.show()
	sira = yeni_sira
	kare.texture = kareler[sira]
	ileri_butonu.text = son_yazi() if sira == kareler.size() - 1 else "İleri"
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(eski_kare, "modulate:a", 0.0, gecis_suresi)
	tween.tween_callback(eski_kare.hide)

func menuye_mi() -> bool:
	return outro_mu or Kayit.introdan_menuye

func son_yazi() -> String:
	return "Ana Menü" if menuye_mi() else "Başla"

# Intro bitince ya da atlanınca: ilk oyunda Level 1, Ayarlar'dan açıldıysa ana menü
func atla():
	if bitti:
		return
	bitti = true
	var hedef := Kayit.ANA_MENU if menuye_mi() else Kayit.BOLUMLER[0]
	SceneTransition.load_scene(load(hedef))
