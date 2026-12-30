extends Node

# Oyuncunun ilerlemesini ve ayarlarını saklar (autoload). Oyun kapansa da silinmez.

# Kayıttaki bölüm numaraları bu listenin sırasına göredir
const BOLUMLER : Array[String] = [
	"res://Scenes/Levels/Level_01.tscn",
	"res://Scenes/Levels/Level_02.tscn",
	"res://Scenes/Levels/Level_03.tscn",
	"res://Scenes/Levels/Level_04.tscn",
]
const ANA_MENU := "res://Scenes/Menu/AnaMenu.tscn"
const INTRO := "res://Scenes/Menu/Intro.tscn"
const OUTRO := "res://Scenes/Menu/Outro.tscn"
const DOSYA := "user://kayit.cfg"

var oynandi : bool = false # Daha önce hiç oynandı mı (Oyna / Devam Et)
var son_bolum : int = 0 # Devam Et'in açacağı bölüm (0 = Level 1)
var acik_bolum : int = 0 # Kilidi açık en son bölüm (0 = Level 1)
var ses : float = 1.0 # 0 ile 1 arası
var introdan_menuye : bool = false # Intro Ayarlar'dan açıldıysa bitince menüye dön

func _ready():
	yukle()
	sesi_uygula()

# Bir bölüm başlayınca GameUI çağırır
func bolum_basladi(yol : String):
	var sira := BOLUMLER.find(yol)
	if sira == -1:
		return
	oynandi = true
	son_bolum = sira
	acik_bolum = maxi(acik_bolum, sira)
	kaydet()

# Bir bölüm bitince kapı çağırır, sonraki bölümün kilidi açılır
func bolum_bitti(yol : String):
	var sira := BOLUMLER.find(yol)
	if sira == -1 or sira + 1 >= BOLUMLER.size():
		return
	son_bolum = sira + 1
	acik_bolum = maxi(acik_bolum, sira + 1)
	kaydet()

func bolum_acik_mi(sira : int) -> bool:
	return sira <= acik_bolum

func ilerlemeyi_sifirla():
	oynandi = false
	son_bolum = 0
	acik_bolum = 0
	kaydet()

func ses_ayarla(deger : float):
	ses = clampf(deger, 0.0, 1.0)
	sesi_uygula()

func sesi_uygula():
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(ses, 0.0001)))
	AudioServer.set_bus_mute(0, ses <= 0.001)

func kaydet():
	var dosya := ConfigFile.new()
	dosya.set_value("ilerleme", "oynandi", oynandi)
	dosya.set_value("ilerleme", "son_bolum", son_bolum)
	dosya.set_value("ilerleme", "acik_bolum", acik_bolum)
	dosya.set_value("ayarlar", "ses", ses)
	dosya.save(DOSYA)

func yukle():
	var dosya := ConfigFile.new()
	if dosya.load(DOSYA) != OK:
		return
	var son := BOLUMLER.size() - 1
	oynandi = bool(dosya.get_value("ilerleme", "oynandi", false))
	son_bolum = clampi(int(dosya.get_value("ilerleme", "son_bolum", 0)), 0, son)
	acik_bolum = clampi(int(dosya.get_value("ilerleme", "acik_bolum", 0)), 0, son)
	ses = clampf(float(dosya.get_value("ayarlar", "ses", 1.0)), 0.0, 1.0)
