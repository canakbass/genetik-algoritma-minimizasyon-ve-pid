# 2. Kısım: Simulink'te GA ile PID ayarı

## Problem

Bir DC motorun hızını 1 rad/s'ye getiren PID kazançlarını (Kp, Ki, Kd) bulmak. Motor sürücüsü en fazla **±24 V** verebiliyor.

Motor parametreleri, University of Michigan *Control Tutorials for MATLAB & Simulink* sitesindeki "DC Motor Speed" örneğinden alındı:

$$\frac{\omega(s)}{V(s)} = \frac{K}{(Js+b)(Ls+R)+K^2}, \qquad J = 0.01,\ b = 0.1,\ K = 0.01,\ R = 1,\ L = 0.5$$

**Neden Simulink?** Gerilim sınırı (doygunluk) doğrusal olmayan bir etkidir. Doğrusal modele göre yapılan klasik ayarlar bunu hesaba katmaz. Doygunluk sırasında integral terimi birikir ("integral windup") ve sistem fazla aşar. GA ise her aday kazanç üçlüsünü, sınırın gerçekten var olduğu Simulink modelinde dener.

![Simulink modeli](gorseller/simulink_model.png)

## Yöntem

- **Maliyet:** ITAE = ∫ t·|e(t)| dt. Modelin alt kısmındaki zincirle hesaplanır: |e| → t ile çarpım → integral.
- **Uygunluk:** F = 1 / (1 + ITAE).
- **GA:** 1. kısımdaki algoritmanın aynısı. Kromozom 30 bit: Kp ∈ [0, 200], Ki ∈ [0, 100] ve Kd ∈ [0, 20] için 10'ar bit. N = 20, Pc = 0.8, Pm = 0.05, 30 nesil.
- **Değerlendirme:** Her birey için model bir kez çalıştırılır. Kazançlar `Simulink.SimulationInput` ile verilir; Fast Restart açıktır. Çözücü sabit adımlı `ode4`, adım 1 ms.
- Elitizmde zaten bilinen bireyler yeniden simüle edilmez. Toplam yaklaşık 620 simülasyon yapılır ve bu birkaç dakika sürer.

![GA ilerlemesi](gorseller/ga_ilerleme.png)

## Sonuç

| Ayar | Kp | Ki | Kd | Aşım | Yerleşme (%2) | ITAE |
|---|---|---|---|---|---|---|
| **GA (bu çalışma)** | 184.16 | 46.82 | 7.097 | **%1.1** | **0.39 s** | **0.0314** |
| Doğrusal tasarım (Control Tutorials) | 100 | 200 | 10 | %22.5 | 1.69 s | 0.1678 |
| MATLAB `pidtune` (doğrusal model) | 18.22 | 51.33 | 0.958 | %9.1 | 1.59 s | 0.1164 |

![Karşılaştırma](gorseller/karsilastirma.png)

Kesikli çizgi, doğrusal tasarımın gerilim sınırı yok sayıldığında ("kâğıt üzerinde") nasıl görüneceğini gösteriyor.

## Dosyalar

| Dosya | Açıklama |
|---|---|
| `ga_pid.m` | Ana script: GA, canlı grafik, karşılaştırma tablosu ve grafikleri |
| `pid_model_olustur.m` | Simulink modelini (`dc_motor_pid.slx`) bloklarıyla kurar; ilk çalıştırmada otomatik çağrılır |
| `pid_degerlendir.m` | Bir bireyin ITAE değerini Simulink ile ölçer |
| `pid_kod_sim.m` | Aynı sistemin kodla simülasyonu (RK4). Simulink yoksa, ör. Octave'da kullanılır; sonuçlar Simulink'le aynıdır |
| `rasgele.m` | Park–Miller rastgele sayı üreteci |

Gerekenler: MATLAB ve Simulink. `pidtune` karşılaştırması için ayrıca Control System Toolbox.
