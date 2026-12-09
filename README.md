# Genetik Algoritma: Fonksiyon Minimizasyonu ve Simulink'te PID Ayarı

Optimizasyon dersi final ödevi (Aralık 2026) · Harettin Can Akbaş

Bu depoda aynı genetik algoritma (GA) iki problemde kullanılıyor. Algoritma sıfırdan yazıldı: ikili kodlama, rulet tekerleği seçimi, tek noktalı çaprazlama, bit çevirme mutasyonu ve elitizm. Hazır `ga` fonksiyonu kullanılmadı.

| | Problem | Öne çıkan sonuç |
|---|---|---|
| [01-fonksiyon-minimizasyonu](01-fonksiyon-minimizasyonu/) | Çok vadili bir fonksiyonun global minimumu | Popülasyon yerel minimumda (x = 17) takılıyor, tek bir mutasyon onu global minimuma (x = 25) taşıyor |
| [02-pid-simulink](02-pid-simulink/) | Gerilimi ±24 V ile sınırlı bir DC motorun PID kazançları | GA'nın ayarı %1,1 aşım yapıyor; doğrusal modele göre yapılan ayarlar %9–22 aşıyor |

![Kritik an: tek bir bit, yeni bir vadi](01-fonksiyon-minimizasyonu/gorseller/slayt15.png)

![PID karşılaştırması](02-pid-simulink/gorseller/karsilastirma.png)

## Çalıştırma

Kodlar MATLAB'da çalışır. Birinci kısım GNU Octave'da da çalışır. İkinci kısım Simulink ister; Simulink yoksa aynı sistemi kodla simüle eden yedek yola geçer.

```matlab
cd 01-fonksiyon-minimizasyonu/kod
ga_ornek          % sunumdaki örnek, adım adım çıktı + animasyon

cd ../../02-pid-simulink
ga_pid            % Simulink modelini kurar, GA ile PID ayarlar, karşılaştırır
```

## Sonuçlar neden her bilgisayarda aynı?

MATLAB ve Octave'ın `rand` fonksiyonu aynı tohumla bile farklı sayılar üretir. Bu yüzden iki kısım da küçük bir Park–Miller üreteci (`rasgele.m`) kullanıyor. Tohum sabit olduğu için sunumdaki tablolar, kodun her ortamda verdiği çıktıyla birebir aynı.

## Linux'ta MATLAB notu

Sistem dili Türkçeyse (`tr_TR`) MATLAB grafik penceresi açamayabilir ve `UIControlFontName is an invalid class name` hatası verir. Sebep "Türkçe I" sorunu: büyük "I" harfi küçültülünce "ı" olur ve özellik adları eşleşmez. MATLAB'ı İngilizce yerel ayarla başlatmak sorunu çözer:

```sh
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 matlab
```

## Lisans

[MIT](LICENSE)
