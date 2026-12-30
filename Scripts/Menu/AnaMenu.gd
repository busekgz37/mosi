extends Control

const LOGO := "res://Assets/Menu/logo.png" # Dosya varsa menüde gösterilir

@onready var ana_panel = $AnaPanel
@onready var bolumler_panel = $BolumlerPanel
@onready var ayarlar_panel = $AyarlarPanel
@onready var nasil_panel = $NasilPanel
@onready var oyna_butonu = $AnaPanel/Kutu/Oyna
@onready var bolum_kutusu = $BolumlerPanel/Kutu/Bolumler
@onready var ses_ayari = $AyarlarPanel/Zemin/Kutu/SesSatiri/Ses
@onready var ses_yuzdesi = $AyarlarPanel/Zemin/Kutu/SesSatiri/Yuzde
@onready var sifirla_butonu = $AyarlarPanel/Zemin/Kutu/Sifirla
@onready var logo = $AnaPanel/Kutu/Logo

var sifirlama_onayi : bool = false
var aciliyor : bool = false

func _ready():
	if ResourceLoader.exists(LOGO):
		logo.texture = load(LOGO)
		logo.show()
	oyna_butonu.pressed.connect(func(): bolumu_ac(Kayit.son_bolum))
	$AnaPanel/Kutu/Bolumler.pressed.connect(func(): panel_goster(bolumler_panel))
	$AnaPanel/Kutu/Ayarlar.pressed.connect(func(): panel_goster(ayarlar_panel))
	$AnaPanel/Kutu/Cikis.pressed.connect(func(): get_tree().quit())
	$BolumlerPanel/Kutu/Geri.pressed.connect(func(): panel_goster(ana_panel))
	$AyarlarPanel/Zemin/Kutu/Nasil.pressed.connect(func(): panel_goster(nasil_panel))
	$AyarlarPanel/Zemin/Kutu/Hikaye.pressed.connect(func(): introyu_ac(true))
	$AyarlarPanel/Zemin/Kutu/Geri.pressed.connect(func(): panel_goster(ana_panel))
	$NasilPanel/Zemin/Kutu/Geri.pressed.connect(func(): panel_goster(ayarlar_panel))
	sifirla_butonu.pressed.connect(_on_sifirla)
	ses_ayari.value = Kayit.ses * 100.0
	ses_yuzdesi.text = "%%%d" % ses_ayari.value
	ses_ayari.value_changed.connect(_on_ses_degisti)
	panel_goster(ana_panel)

# Esc ile bir önceki ekrana dön
func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		if nasil_panel.visible:
			panel_goster(ayarlar_panel)
		elif not ana_panel.visible:
			panel_goster(ana_panel)
		get_viewport().set_input_as_handled()

func panel_goster(panel : Control):
	if ayarlar_panel.visible and panel != ayarlar_panel:
		Kayit.kaydet()
	oyna_butonu.text = "Devam Et" if Kayit.oynandi else "Oyna"
	sifirlama_onayi = false
	sifirla_butonu.text = "İlerlemeyi Sıfırla"
	if panel == bolumler_panel:
		bolumleri_doldur()
	for p in [ana_panel, bolumler_panel, ayarlar_panel, nasil_panel]:
		p.visible = p == panel
	# Klavye ile gezinme için ilk buton odaklanır
	match panel:
		ana_panel: oyna_butonu.grab_focus()
		bolumler_panel: bolum_kutusu.get_child(mini(Kayit.son_bolum, bolum_kutusu.get_child_count() - 1)).grab_focus()
		ayarlar_panel: $AyarlarPanel/Zemin/Kutu/Nasil.grab_focus()
		nasil_panel: $NasilPanel/Zemin/Kutu/Geri.grab_focus()

func bolumleri_doldur():
	for eski in bolum_kutusu.get_children():
		bolum_kutusu.remove_child(eski)
		eski.queue_free()
	for sira in Kayit.BOLUMLER.size():
		var buton := MenuButonu.new()
		buton.custom_minimum_size = Vector2(150, 130)
		if Kayit.bolum_acik_mi(sira):
			buton.text = "%d" % (sira + 1)
			buton.add_theme_font_size_override("font_size", 56)
			buton.pressed.connect(bolumu_ac.bind(sira))
		else:
			buton.text = "%d\nKilitli" % (sira + 1)
			buton.disabled = true
			buton.focus_mode = Control.FOCUS_NONE
		bolum_kutusu.add_child(buton)

func introyu_ac(menuye_don : bool):
	if aciliyor:
		return
	aciliyor = true
	Kayit.introdan_menuye = menuye_don
	SceneTransition.load_scene(load(Kayit.INTRO))

func bolumu_ac(sira : int):
	if not Kayit.oynandi: # İlk kez oynuyorsa önce hikayeyi görsün
		introyu_ac(false)
		return
	if aciliyor: # Çift tıklanınca iki kere açılmasın
		return
	aciliyor = true
	SceneTransition.load_scene(load(Kayit.BOLUMLER[sira]))

func _on_ses_degisti(deger : float):
	Kayit.ses_ayarla(deger / 100.0)
	ses_yuzdesi.text = "%%%d" % deger
	AudioManager.coin_pickup_sfx.play() # Ses seviyesini duyur

func _on_sifirla():
	if not sifirlama_onayi:
		sifirlama_onayi = true
		sifirla_butonu.text = "Emin misin? Tekrar bas"
		return
	Kayit.ilerlemeyi_sifirla()
	sifirlama_onayi = false
	sifirla_butonu.text = "Sıfırlandı"
