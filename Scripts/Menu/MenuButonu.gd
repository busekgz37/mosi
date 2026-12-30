class_name MenuButonu
extends Button

# Üstüne gelince ya da klavyeyle seçilince hafifçe büyüyen buton

const BUYUME := 1.07
var tween : Tween

func _ready():
	mouse_entered.connect(_uzerine_gelindi)
	mouse_exited.connect(_uzerinden_gidildi)
	focus_entered.connect(buyut.bind(BUYUME))
	focus_exited.connect(buyut.bind(1.0))

# Fare ve klavye aynı anda iki ayrı butonu seçili göstermesin
func _uzerine_gelindi():
	if disabled:
		return
	if focus_mode == Control.FOCUS_NONE:
		buyut(BUYUME)
	else:
		grab_focus()

func _uzerinden_gidildi():
	if focus_mode == Control.FOCUS_NONE:
		buyut(1.0)

func buyut(oran : float):
	pivot_offset = size / 2.0
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ONE * oran, 0.1)
