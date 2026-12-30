# Moşi
## Proje Hakkında
Moşi, hayvanat bahçesinde yaşayan meraklı bir zürafanın hikayesini anlatan 2D bir platform oyunudur. Moşi dışarıdaki ormanı çok merak eder ve bir gün bekçi zebra arkasını döndüğünde hayvanat bahçesinden kaçar.

Oyunun temel fikri, kaçarken keşfetmek. Oyuncu zebralardan ve tuzaklardan kaçarak Moşi'yi ormanın içinde ilerletir.

Bu oyun, Oyun için Programlama dersi kapsamında Buse Kocagöz tarafından **13 Studios** adıyla geliştirildi.

![Moşi ana ekranı](ekran_goruntuleri/ana_menu.png)

## Oynanış

**Amaç:** Her bölümdeki bütün marulları toplayıp kapıya ulaşmak.

**Oyun döngüsü:** Keşfet → marulları topla → kapının kilidini aç → sonraki bölüme geç

**Mekanikler**

- Bütün marullar toplanmadan kapı açılmaz. Toplanan marul sayısı sol üstte görünür.
- Zebralara çarpınca Moşi ölür, üstlerine zıplayınca zebra yenilir.
- Dikenler yerden çıkıp geri girer, doğru zamanda geçmek gerekir.
- Dönen çarklar, su ve lav da Moşi'yi öldürür.
- Hareketli platformlar boşlukları geçmeye yarar.
- Moşi ölünce bölümün başına döner ama topladığı marullar gitmez.

Oyunda 4 bölüm var. Bir bölüm bitince sonrakinin kilidi açılır.

## Kontroller

| Tuş | Ne yapar |
|---|---|
| ← → | Hareket |
| Boşluk | Zıplama, havadayken tekrar basınca çift zıplama |
| Esc | Oyunu durdurma |

Hikaye ekranlarında Boşluk, → ya da fare tıklamasıyla ilerlenir, ← ile geri dönülür.

## Özellikler

- 4 bölüm ve bölüm seçme ekranı
- Oyunun hikayesini anlatan giriş ve bitiş sahneleri
- Çift zıplama
- Bütün marullar toplanınca açılan kapılar
- Devriye gezen zebralar
- Yerden çıkan dikenler, dönen çarklar ve hareketli platformlar
- Otomatik kayıt, oyuncu kaldığı yerden devam edebilir
- Ana menü, ses ayarı ve oyunu durdurma ekranı

## Ekran Görüntüleri

| Bölüm 1 | Bölüm 2 |
|---|---|
| ![Bölüm 1](ekran_goruntuleri/bolum_1.png) | ![Bölüm 2](ekran_goruntuleri/bolum_2.png) |

| Bölüm 3 | Bölüm 4 |
|---|---|
| ![Bölüm 3](ekran_goruntuleri/bolum_3.png) | ![Bölüm 4](ekran_goruntuleri/bolum_4.png) |

Giriş sahnesinden bir kare:

![Giriş sahnesi](Assets/Intro/intro_01.png)

## Kurulum ve Çalıştırma

1. [Godot Engine](https://godotengine.org/download) **4.7** ya da daha yeni bir 4.x sürümünü indirin.
2. Bu depoyu **Code > Download ZIP** ile indirip klasöre çıkarın.
3. Godot'yu açın, **Import** butonuna basıp klasördeki `project.godot` dosyasını seçin.
4. Proje açılınca sağ üstteki oynat butonuna ya da **F5**'e (Mac'te **Cmd + B**) basın.

Oyunu kurmadan oynamak için: https://buseekgz.itch.io/mosi

## Teknolojiler

- **Oyun motoru:** Godot Engine 4.7
- **Programlama dili:** GDScript
- **Çizim:** Adobe Fresco
- **Görsel düzenleme:** Adobe Photoshop, Adobe Illustrator
- **Video:** Adobe Firefly, Adobe Premiere Pro

## Kaynaklar ve Krediler

**Görseller**

- Ana karakter, düşman, marul, kapı, karolar ve arka planlar dahil oyun içindeki çizimler Buse Kocagöz'e aittir.
- Giriş ve bitiş sahnelerindeki kareler, Buse Kocagöz'ün kendi çizimleri kullanılarak yapay zeka ile oluşturuldu.
- Bölümler arasındaki videoda karakter Adobe Firefly ile hareketlendirildi, arka plan ve yazılar Adobe Premiere Pro'da eklendi.

**Kod**

- Proje, [2D Platformer Starter Kit](https://github.com/AdilDevStuff/2D-Platformer-Starter-Kit) (Games2Play Studios) üzerine geliştirildi. Lisans: MIT, ayrıntılar `LICENSE` dosyasında.
- Bölüm mekanikleri, menü ve kayıt sistemi yazılırken ve hatalar düzeltilirken yapay zekadan (Claude) destek alındı.

**Ses ve efektler**

- Ses efektleri başlangıç paketinden, Gdfxr ile üretildi.
- Parıltı ve toz efektlerinin görselleri başlangıç paketinden, [Kenney](https://www.kenney.nl) kaynaklı. Lisans: CC0 1.0

**Fontlar**

- [Poppins](https://fonts.google.com/specimen/Poppins), lisans: SIL Open Font License 1.1
- [DynaPuff](https://fonts.google.com/specimen/DynaPuff), lisans: SIL Open Font License 1.1
