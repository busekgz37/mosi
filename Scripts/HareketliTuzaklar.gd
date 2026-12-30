extends TileMapLayer

# Traps katmanına boyanan çark ve dikenleri oyun başlayınca hareketlendirir.

# --------- VARIABLES ---------- #

@export_group("Çark")
@export var cark_hizi : float = 240.0 # Derece/saniye, negatif değer ters yöne döndürür

@export_group("Diken")
@export var kapali_sure : float = 1.5 # Yerin içinde bekleme süresi (saniye)
@export var uyari_suresi : float = 0.4 # Çıkmadan önce uçlarının görünme süresi
@export var cikma_suresi : float = 0.12 # Yukarı fırlama süresi
@export var acik_sure : float = 1.2 # Yukarıda bekleme süresi
@export var inme_suresi : float = 0.35 # Geri girme süresi

const DIKEN_KARO := Vector2i(0, 5)
const CARK_KARO := Vector2i(1, 5)
const DIKEN_BOYU := 36.0 # Dikenin karodaki yüksekliği (piksel)
const UYARI_BOYU := 8.0 # Uyarı sırasında görünen uç
const OLDUREN_BOY := 18.0 # Diken bu kadar çıkınca öldürmeye başlar

var carklar : Array[Node2D] = []
var dikenler : Array[Sprite2D] = []
var diken_sekilleri : Array[CollisionShape2D] = []
var zaman : float = 0.0

# --------- BUILT-IN FUNCTIONS ---------- #

func _ready():
	var cark_govdesi := govde_olustur("Carklar", 2, true)
	var diken_govdesi := govde_olustur("Dikenler", 2, true)
	var diken_zemini := govde_olustur("DikenZemini", 1, false)
	for hucre in get_used_cells():
		var karo := get_cell_atlas_coords(hucre)
		if karo == CARK_KARO:
			cark_ekle(hucre, cark_govdesi)
		elif karo == DIKEN_KARO:
			diken_ekle(hucre, diken_govdesi, diken_zemini)
	dikenleri_ayarla(0.0)

func _physics_process(delta):
	for cark in carklar:
		cark.rotation_degrees = wrapf(cark.rotation_degrees + cark_hizi * delta, 0.0, 360.0)
	zaman = fmod(zaman + delta, kapali_sure + uyari_suresi + cikma_suresi + acik_sure + inme_suresi)
	dikenleri_ayarla(diken_yuksekligi())

# --------- CUSTOM FUNCTIONS ---------- #

func govde_olustur(isim : String, katman : int, olduren : bool) -> StaticBody2D:
	var govde := StaticBody2D.new()
	govde.name = isim
	govde.collision_layer = katman
	govde.collision_mask = 0
	if olduren:
		govde.add_to_group("Traps")
	add_child(govde)
	return govde

func karo_resmi(hucre : Vector2i) -> Texture2D:
	return (tile_set.get_source(get_cell_source_id(hucre)) as TileSetAtlasSource).texture

# Duran karoyu kaldırıp yerine dönen bir çark koyar
func cark_ekle(hucre : Vector2i, govde : StaticBody2D):
	var merkez := map_to_local(hucre)
	var resim_merkezi := Vector2(CARK_KARO * 64) + Vector2(32, 32)
	# Dönerken köşeler görünmesin diye resim daire şeklinde kesilir
	var noktalar := PackedVector2Array()
	var resim_noktalari := PackedVector2Array()
	for i in 32:
		var nokta := Vector2.from_angle(TAU * i / 32.0) * 34.5
		noktalar.append(nokta)
		resim_noktalari.append(resim_merkezi + nokta)
	var cark := Polygon2D.new()
	cark.polygon = noktalar
	cark.uv = resim_noktalari
	cark.texture = karo_resmi(hucre)
	cark.position = merkez
	add_child(cark)
	carklar.append(cark)

	var sekil := CollisionShape2D.new()
	sekil.shape = CircleShape2D.new()
	sekil.shape.radius = 28.0
	sekil.position = merkez
	govde.add_child(sekil)
	erase_cell(hucre)

# Duran karoyu kaldırıp yerine yerden çıkan bir diken koyar
func diken_ekle(hucre : Vector2i, govde : StaticBody2D, zemin : StaticBody2D):
	var merkez := map_to_local(hucre)
	var diken := Sprite2D.new()
	diken.texture = karo_resmi(hucre)
	diken.centered = false
	diken.region_enabled = true
	diken.region_filter_clip_enabled = true
	diken.position = merkez
	add_child(diken)
	dikenler.append(diken)

	var sekil := CollisionShape2D.new()
	sekil.shape = RectangleShape2D.new()
	sekil.shape.size = Vector2(48, 24)
	sekil.position = merkez + Vector2(0, 20)
	sekil.disabled = true
	govde.add_child(sekil)
	diken_sekilleri.append(sekil)

	# Dikenin altı boşluk ya da suysa, kapalıyken oyuncu aşağı düşmesin
	if not altinda_zemin_var(hucre):
		var taban := CollisionShape2D.new()
		taban.shape = RectangleShape2D.new()
		taban.shape.size = Vector2(64, 16)
		taban.position = merkez + Vector2(0, 40)
		zemin.add_child(taban)
	erase_cell(hucre)

func altinda_zemin_var(hucre : Vector2i) -> bool:
	var ground := get_parent().get_node_or_null("Ground") as TileMapLayer
	if ground == null:
		return false
	var karo := ground.get_cell_tile_data(hucre + Vector2i.DOWN)
	return karo != null and karo.get_collision_polygons_count(0) > 0

# Şu anda dikenlerin kaç piksel yukarıda olması gerektiği
func diken_yuksekligi() -> float:
	var t := zaman
	if t < kapali_sure:
		return 0.0
	t -= kapali_sure
	if t < uyari_suresi:
		return UYARI_BOYU
	t -= uyari_suresi
	if t < cikma_suresi:
		return lerpf(UYARI_BOYU, DIKEN_BOYU, t / cikma_suresi)
	t -= cikma_suresi
	if t < acik_sure:
		return DIKEN_BOYU
	t -= acik_sure
	return lerpf(DIKEN_BOYU, 0.0, clampf(t / maxf(inme_suresi, 0.001), 0.0, 1.0))

func dikenleri_ayarla(boy : float):
	for diken in dikenler:
		diken.visible = boy > 0.5
		# 62: yandaki çark karosundan taşan 2 pikseli alma
		diken.region_rect = Rect2(DIKEN_KARO.x * 64, DIKEN_KARO.y * 64 + 64 - DIKEN_BOYU, 62, boy)
		diken.offset = Vector2(-32, 32 - boy)
	for sekil in diken_sekilleri:
		sekil.disabled = boy < OLDUREN_BOY
