# Gökyüzü Fotoğraflarında Takımyıldız Tanıma

Sayısal Görüntü İşleme dersi dönem projesi (Karamanoğlu Mehmetbey Üniversitesi, 2026-2027 Güz).

Program bir gece gökyüzü fotoğrafındaki yıldızları bulur, bu yıldızların dizilişini bir yıldız kataloğuyla karşılaştırır ve fotoğrafın gökyüzünün neresini gösterdiğini hesaplar. Sonuçta takımyıldız çizgilerini ve adlarını fotoğrafın üstüne çizer.

**Eğitim yoktur.** Projede makine öğrenmesi kullanılmamıştır. Yıldızlar dersin görüntü işleme yöntemleriyle bulunur, takımyıldız üçgen geometrisiyle tanınır.

![Gerçek fotoğraflarda sonuç](sekiller/4_gercek_fotograf_ornekleri.png)

Gerçek fotoğraf testinde 86 takımyıldız fotoğrafının 80'i doğru çözüldü, yanlış cevap yok (ayrıntılar aşağıda).

## Yöntem

**1. Yıldız bulma (dersin konuları)**: `yildiz_bul.m`
- **Gri dönüşüm.**
- **3x3 medyan filtre:** Sıcak pikselleri (darbe gürültüsü) siler.
- **Gauss filtresi:** Sensör gürültüsünü azaltır, sönük yıldızları belirginleştirir.
- **Arka plan çıkarma:** Görüntü 1/8'e küçültülür ve 7x7 medyan filtreyle ışık kirliliğinin oluşturduğu arka plan tahmin edilip çıkarılır. Karşılaştırma için morfolojik açma (top-hat) da denendi.
- **Eşikleme:** Eşik 5 x gürültü seviyesidir. Gürültü seviyesi medyan mutlak sapmayla hesaplanır.
- **Temizleme:** `bwareaopen` ile tek piksellik parçalar atılır.
- **Yıldız merkezleri:** `bwlabel` ile bulunan her bileşenin parlaklık ağırlıklı merkezi alınır.

**2. Eşleştirme (geometri)**: `coz.m`
- **Üçgen özellikleri:** En parlak 18 yıldızdan üçgenler kurulur. Her üçgenin kenar oranları (b/a, c/a) döndürmeden ve ölçekten bağımsızdır.
- **Katalog üçgenleri:** Katalogda 4,5 kadirden parlak yıldızlardan kurulan 469.499 üçgen önceden hesaplanır (`ucgen_katalog.m`).
- **Aday çözüm:** Oranları ve yönü uyan her eşleşme için gnomonik izdüşüm ve benzerlik dönüşümüyle fotoğrafın merkezi, dönmesi ve görüş açısı hesaplanır.
- **Doğrulama:** Alandaki en parlak katalog yıldızları fotoğrafa izdüşürülür ve bulunan yıldızlarla karşılaştırılır (`dogrula.m`). Şans eseri beklenen eşleşme sayısı çıkarılır ve fotoğraftaki yıldızların en az %35'inin doğrulanması istenir. Böylece çok yıldızlı fotoğraflarda yanlış çözüm kabul edilmez.
- **İyileştirme:** En iyi aday, doğrulanan bütün yıldızlarla yeniden hesaplanır (`iyilestir.m`).

**3. Sonuç**: `takimyildiz_bul.m`, `ciz.m`
- Takımyıldız çizgileri fotoğrafa izdüşürülür.
- Merkezdeki takımyıldız, merkeze en yakın katalog yıldızının takımyıldızı olarak alınır. Bu yaklaşım takımyıldız sınırının yaklaşık 0,5 derece yakınında hata verebilir.

## Sentetik test yöntemi

Doğru cevabı kesin olarak bilinen test görüntüleri katalogdan üretilir (`gokyuzu_uret.m`). Her görüntüde yön, dönme ve görüş açısı (40-70 derece) rastgele seçilir. Üç zorluk seviyesi var:

| Zorluk | Görünen en sönük yıldız | Işık kirliliği | Gürültü (σ) | Sıcak piksel |
|---|---|---|---|---|
| kolay | 6,0 kadir | az | 0,01 | yok |
| orta | 5,0 kadir | orta | 0,03 | %0,05 |
| zor (şehir) | 4,0 kadir | çok | 0,06 | %0,2 |

- **Ayar kümesi:** Tohum 1001-1100. Filtre ayarları burada seçildi.
- **Test kümesi:** Tohum 5001-5100. Son ölçüm için kullanıldı. Üçgen kurulan yıldız sayısı bu kümedeki hatalar görüldükten sonra değiştirildi (Sonuç 2'nin son maddesi).
- **Doğru çözüm:** Görüntü merkezinin gökyüzündeki konum hatası 1 dereceden küçük.

## Sonuç 1: Gerçek fotoğraflar (asıl test)

**Veri:** NOIRLab'in astrofotoğrafçı Eckhard Slawik ile hazırladığı takımyıldız fotoğrafı serisi (Wikimedia Commons, CC BY 4.0). Her takımyıldız için bir gerçek fotoğraf var: 86 fotoğraf, 85 takımyıldız (Yılan iki parça). Seride yalnızca Sunak (Ara), Kuzey Tacı (Corona Borealis) ve Aslan (Leo) yok. Fotoğrafların üzerinde çizgi veya yazı yok, hepsi eleme yapılmadan kullanıldı. Liste ve kaynaklar `gercek_noirlab/liste.csv` dosyasında, fotoğraflar `python gercek_noirlab/indir.py` ile indirilir.

**Doğru sayılma koşulu:** Fotoğrafın ait olduğu takımyıldız, programın bulduğu görüntü merkezinde ya da çizgileri görüntüde görünen takımyıldızlar arasında olmalı.

| Sürüm | Doğru | Yanlış | Çözülemedi |
|---|---|---|---|
| İlk sürüm | 64 | 0 | 22 |
| **Son sürüm** | **80 (%93)** | **0** | **6** |

![Gerçek fotoğraf örnekleri](sekiller/4_gercek_fotograf_ornekleri.png)

- **Çözümlerin tutarlılığı:** Slawik'in fotoğrafları aynı ölçekte çekilmiş. Program doğru çözülen fotoğraflarda her 1000 piksel için birbirine yakın görüş açıları (8,4-9,0°) buldu. Bu yakınlık çözümlerin doğruluğunu destekliyor.
- **Çözülemeyen 6 fotoğraf:** Çoban (Boötes), Ejderha (Draco), Irmak (Eridanus), Su Yılanı (Hydra), Balıklar (Pisces) ve Başak (Virgo). Hepsi çok büyük takımyıldızlar ve fotoğrafları 58-107° gibi çok geniş açılı. Su Yılanı fotoğrafı (~107°) programın kabul ettiği 15-100° aralığının dışında.
- **Sürüm değişikliği:** İlk sürümün başarısızlıkları incelenince çözücüde bir hata bulundu. Geniş görüş açısı aralığında (15-100°) üçgenler "her ölçekte 3-30° aralığına girmeli" koşuluyla eleniyordu ve neredeyse hiç üçgen kalmıyordu. Arama iki aşamalı hale getirildi: önce eski hızlı arama, sonuç çıkmazsa "en az bir ölçekte girebilen" üçgenlerle geniş arama. Bu değişiklik gerçek fotoğrafların sonuçları görüldükten sonra yapıldığı için iki sürümün sonucu da yukarıda veriliyor. Sentetik testler değişiklikten sonra baştan çalıştırıldı.

**Diğer 8 gerçek fotoğraf** (`gercek/`, farklı fotoğrafçılardan, Wikimedia Commons, kaynaklar `gercek/kaynaklar.csv` içinde, sonuçlar `gercek/sonuc/` klasöründe):

| Fotoğraf | Beklenen | Sonuç |
|---|---|---|
| 01_Ori | Orion | doğru (merkez Orion, görüş 64°) |
| 03_Ori | Orion | doğru (merkez Orion, görüş 17°) |
| 04_Ori | Orion | doğru (bulutsuları yoğun işlenmiş fotoğraf, görüş 17°; ilk sürümde çözülemiyordu) |
| 06_Cas | Kraliçe | doğru (merkez Cassiopeia, görüş 26°) |
| 08_Cyg | Kuğu | çözülemedi (dar açılı bulutsu fotoğrafı) |
| 11_Cru | Güney Haçı | doğru (Centaurus, Crux, Musca) |
| 13_Cru | Güney Haçı | doğru (çok yoğun Samanyolu, görüş 14°; ilk sürümde çözülemiyordu) |
| 14_Cru | Güney Haçı | doğru (Carina, Musca, Centaurus, Crux) |

8 fotoğrafta 7 doğru, 0 yanlış, 1 çözülemedi.

## Sonuç 2: Sentetik test görüntüleri (filtrelerin etkisi)

Gerçek fotoğraflarda doğru konumu derece hassasiyetinde bilmediğimiz için yöntemlerin karşılaştırması sentetik görüntülerle yapıldı (test kümesi, her zorlukta 100 görüntü, son sürüm):

| Filtre / arka plan çıkarma | kolay | orta | zor |
|---|---|---|---|
| yok / yok | %100 | %96 | %8 |
| medyan / yok | %100 | %85 | %4 |
| yok / medyan | %100 | %100 | %44 |
| medyan / top-hat | %100 | %100 | %73 |
| medyan / medyan | %100 | %100 | %91 |
| **medyan + Gauss / medyan (varsayılan)** | **%100** | **%100** | **%93** |

![Ayarlara göre başarı](sekiller/3_ayarlara_gore_basari.png)

- **Arka plan çıkarma:** Işık kirliliği varken en önemli adım. Zor görüntülerde başarıyı %4-8'den %91-93'e çıkarıyor.
- **Medyan filtre:** Sıcak pikselleri temizliyor. Top-hat ile birlikte kullanıldığında sahte yıldız oranı çok yüksek (zor görüntülerde kesinlik %14). Medyan arka planla kesinlik %95-98.
- **Gauss filtresi:** Sönük yıldızların bulunmasını artırıyor (duyarlılık zor görüntülerde %56'dan %65'e).
- **Doğru çözümlerde hata:** Merkez hatası medyanı 0,002-0,006°, dönme ve görüş açısı hatası 0,01°'nin altında. Ortalama süre kolay ve orta görüntülerde ~2 saniye, zor görüntülerde ~7 saniye (çözülemeyenlerde arama 30 saniyelik süre sınırına kadar sürüyor).
- **Yanlış kabul:** 1800 test denemesinde (6 ayar x 3 zorluk x 100) 5 yanlış çözüm kabul edildi. Hepsi en zayıf ayarlardan birinde (filtre yok / medyan arka plan), zor görüntülerde ve kabul için gereken en az 6 eşleşmeyle oldu. Varsayılan ayarda yanlış kabul yok.
- **Kalan başarısızlıklar:** Zor görüntülerde çözülemeyenlerin hepsinde yalnızca 4-6 yıldız bulunabilmiş. Program bu durumda "çözülemedi" diyor.
- **Üçgen yıldız sayısı:** İlk sürümde üçgenler en parlak 12 yıldızdan kuruluyordu, test görüntülerindeki hatalar incelendikten sonra 18'e çıkarıldı.

## Çalıştırma

GNU Octave (image paketiyle) ya da MATLAB (Image Processing Toolbox). Kodlar MATLAB dilinde yazıldı ve Octave 11.3'te test edildi. MATLAB'da test edilmedi.

```matlab
ana                     % adım adım gösterim (gercek/01_Ori.jpg)
```

- Kendi fotoğrafını denemek için `ana.m` içindeki `dosya` değişkenini değiştir.
- Toplu ölçüm için `degerlendir('test','zor',1,1)` çalıştır, ardından `ozet('test')` ile tabloyu al.

İlk çalıştırmada `veri/ucgenler.mat` (üçgen kataloğu) yaklaşık 3 saniyede oluşturulur.

`veri/yildizlar.csv`, `veri/cizgiler.csv` ve `veri/takimyildizlar.csv` klasörde hazır, programı çalıştırmak için başka bir şey indirmek gerekmez. Bu dosyaları baştan üretmek istersen ham HYG kataloğunu (`hygdata_v41.csv`, 34 MB, https://github.com/astronexus/HYG-Database/tree/main/hyg/CURRENT) `veri/` klasörüne koyup `python veri_hazirla.py` çalıştır.

## Dosyalar

| Dosya | Görev |
|---|---|
| `ana.m` | Adım adım gösterim |
| `yildiz_bul.m` | Filtre, arka plan çıkarma, eşikleme, yıldız merkezleri |
| `coz.m`, `dogrula.m`, `iyilestir.m` | Üçgen eşleştirme, doğrulama, iyileştirme |
| `ucgen_katalog.m`, `ucgen_ozellik.m` | Katalog üçgenleri ve üçgen özellikleri |
| `tegetsel.m`, `ters_tegetsel.m`, `gok_piksel.m`, `benzerlik_uydur.m`, `yon_vektoru.m` | Gökyüzü geometrisi |
| `takimyildiz_bul.m`, `ciz.m` | Takımyıldız adları ve çizimi |
| `gokyuzu_uret.m` | Doğru cevabı bilinen sentetik test görüntüsü |
| `degerlendir.m`, `bulma_basarisi.m`, `ozet.m` | Toplu ölçüm ve özet tablo |
| `gercek_dene.m` | `gercek/` klasöründeki 8 fotoğrafın denemesi |
| `gercek_toplu.m` | NOIRLab serisinin toplu çözümü (paralel çalıştırılabilir) |
| `gercek_noirlab/` | NOIRLab fotoğraf listesi, indirme betiği ve sonuçlar |
| `rapor_sekilleri.m` | Rapordaki şekiller |
| `veri_hazirla.py` | Katalogları CSV'ye çevirir (bir kez çalıştırıldı) |

## Kaynaklar ve lisanslar

- **Yıldız kataloğu:** HYG Database v4.1, D. Nash, https://github.com/astronexus/HYG-Database (CC BY-SA 4.0).
- **Takımyıldız çizgileri:** Stellarium modern gökyüzü kültürü, https://github.com/Stellarium/stellarium (GPL-2.0).
- **Gerçek fotoğraflar:** Wikimedia Commons. Yazar ve lisans bilgileri `gercek/kaynaklar.csv` dosyasında (CC BY / CC BY-SA).
- **Yöntem:** E. J. Groth (1986), The Astronomical Journal 91, 1244 (üçgen eşleştirme); D. Lang ve diğerleri (2010), The Astronomical Journal 139, 1782 (Astrometry.net).
- **Ders kitabı:** R. C. Gonzalez ve R. E. Woods, Digital Image Processing, 3. baskı.
