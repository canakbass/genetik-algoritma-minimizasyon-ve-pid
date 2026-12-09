# 1. Kısım: Çok vadili bir fonksiyonun minimumu

## Problem

$$f(x) = \frac{(x-25)^2}{20} + 10\left[1 - \cos\frac{2\pi(x-25)}{8}\right], \qquad x \in \{0, 1, \dots, 31\}$$

Fonksiyonun beş vadisi (yerel minimumu) var: x = 1, 9, 17, 25, 31. Global minimum x = 25'te, f = 0. Cevabı bilinen bir problem seçildi ki algoritmanın doğru bulup bulmadığı kontrol edilebilsin.

## Algoritma

| Bileşen | Seçim |
|---|---|
| Kodlama | 5 bitlik ikili kromozom (0–31) |
| Popülasyon | N = 6 |
| Uygunluk | F = 1 / (1 + f) |
| Seçim | Rulet tekerleği |
| Çaprazlama | Tek noktalı, Pc = 0.8 |
| Mutasyon | Bit çevirme, Pm = 0.05 |
| Elitizm | En iyi birey yeni neslin en kötüsünün yerine |
| Durdurma | 30 nesil |

![Akış şeması](gorseller/slayt05.png)

## Sonuç

- Nesil 3'te popülasyonun tamamı x = 17'de, yani bir yerel minimumda.
- 8. nesilden 9. nesle geçerken bir mutasyon `10001`'i `11001` yapıyor: 17 → 25. Bu bitin ağırlığı 8, iki vadi arasındaki uzaklık da 8.
- Nesil 11'de popülasyonun tamamı global minimumda.

![30 nesil boyunca popülasyon](gorseller/slayt14.png)

200 bağımsız çalıştırmada (`basari_deneyi.m`) GA global minimumu %95,5 oranında buldu. Karşılaştırma olarak yerel arama (`yerel_arama.m`) 32 başlangıç noktasının yalnızca 9'unda buluyor. Mutasyon kapatılınca (Pm = 0) GA'nın başarısı %26,5'e düşüyor.

> Not: Uzay yalnızca 32 nokta. Adımları elle izleyebilmek için bilerek küçük tutuldu. Gerçek problemlerde uzay çok büyüktür ve tek tek denemek imkânsızdır.

## Dosyalar

| Dosya | Açıklama |
|---|---|
| `kod/ga_ornek.m` | Ana kod. İlk nesli adım adım yazdırır (sunumdaki tabloların aynısı), 30 neslin özetini verir, yakınsama grafiği ve animasyon çizer |
| `kod/rasgele.m` | Park–Miller rastgele sayı üreteci |
| `kod/yerel_arama.m` | Karşılaştırma: yerel arama hangi vadide takılıyor? |
| `kod/ga_calistir.m` | `ga_ornek.m` ile aynı algoritmanın sessiz fonksiyon hali |
| `kod/basari_deneyi.m` | 200 tohumla başarı oranı; Pm, N ve G'nin etkisi |
| `sunum/` | 20 slaytlık sunum (pptx ve pdf); konuşma notları pptx'te |
