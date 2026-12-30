extends CanvasLayer

# Bölüm oynarken Esc'ye basınca açılan menü (autoload, bütün bölümlerde çalışır)

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS # Oyun dururken de çalışsın
	hide()
	$Kutu/DevamEt.pressed.connect(devam_et)
	$Kutu/Atla.pressed.connect(introyu_atla)
	$Kutu/AnaMenu.pressed.connect(ana_menuye_don)

func _unhandled_input(event):
	if not event.is_action_pressed("ui_cancel") or event.is_echo():
		return
	if visible:
		devam_et()
	elif durdurulabilir_mi():
		durdur()
	else:
		return
	get_viewport().set_input_as_handled()

# Sadece bölümde, introda ve outrodayken; ara videoda ve bölüm geçişinde açılmasın
func durdurulabilir_mi() -> bool:
	var sahne := get_tree().current_scene
	if sahne == null or not (sahne.scene_file_path in [Kayit.INTRO, Kayit.OUTRO] or sahne.scene_file_path in Kayit.BOLUMLER):
		return false
	if SceneTransition.scene_transition_anim.is_playing():
		return false
	return get_tree().get_nodes_in_group("AraVideo").is_empty()

func introda_mi() -> bool:
	return get_tree().current_scene.scene_file_path == Kayit.INTRO

func introyu_atla():
	hide()
	get_tree().paused = false
	get_tree().current_scene.atla()

func durdur():
	$Kutu/Atla.visible = introda_mi()
	get_tree().paused = true
	show()
	$Kutu/DevamEt.grab_focus()

func devam_et():
	hide()
	# Boşluk ile seçince zürafa zıplamasın diye tuş bırakılana kadar bekle
	while Input.is_action_pressed("Jump"):
		await get_tree().process_frame
	if not visible:
		get_tree().paused = false

func ana_menuye_don():
	hide()
	get_tree().paused = false
	SceneTransition.load_scene(load(Kayit.ANA_MENU))
