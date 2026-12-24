# Nazarella: 100 bölüm planı

Kolyede 100 boncuk var. Her bölüm bir boncuk, her on bölüm bir diyar. Her diyar **bir yeni engel** öğretir, Kem Göz'ün bir planı da elinde patlar.

| Bölüm | Diyar | Yeni engel | Kem Göz'ün planı |
|---|---|---|---|
| 1–10 | Nazarköy | **Kül:** üstünde eşleştirince temizlenir, koyusu iki kat | Külü köye üfler, rüzgâr ters eser |
| 11–20 | Efes | **Mermer:** yanında eşleştirince kırılır | Kendi heykelini diker, burnu üstüne düşer |
| 21–30 | Pamukkale | **Kireç:** temizlenmezse yayılır | Havuza girer, kireç tutar, kımıldayamaz |
| 31–40 | Kapadokya | **Balon:** eşleştirdikçe yükselir, tepeye çıkar | Renkleri balonla kaçırır, kedi balonu patlatır |
| 41–50 | Nemrut | **Taş baş:** altını kazıp ortaya çıkar | Heykellerin arasına saklanır, turistler onunla fotoğraf çektirir |
| 51–60 | Mardin | **Telkâri:** boncuğu kilitler | Boncukları kilitler, anahtarı içeride unutur |
| 61–70 | Van | **Kedi:** her hamlede başka yere zıplar | Kedilere alerjisi çıkar, hapşırdıkça renk saçar |
| 71–80 | Rize | **Sis:** boncukları gizler | Siste kendi kaybolur, Ela'ya yol sorar |
| 81–90 | Safranbolu | **Sandık:** anahtar toplayınca açılır | Sandığa saklanır, sandık lokum dükkânına satılır |
| 91–100 | İstanbul | **Kem Göz:** üç hamlede bir bir rengi soldurur | Son plan. Çatlağı onarılır, 100. boncuk olur |

## Her diyarın ritmi

| Sıra | Görev | Duygu |
|---|---|---|
| 1–2 | Yeni engel, kaybetmesi zor | "Anladım" |
| 3–5 | Engel başka hedeflerle birleşir | "İyiyim" |
| 6 | Güç taşları hazır gelir | "Bum!" |
| 7 | İlk gerçek zorluk | "Az kaldı!" |
| 8 | Nefes, rahat bölüm | "Oh" |
| 9 | Isınma | "Geliyor" |
| 10 | Diyarın finali, en zoru | "Başardım!" |

## Zorluk nasıl ölçülür

Otomatik oyuncu (`tests/bot.gd`) her bölümü 300 kez oynar. Hamlelerinin %15'ini dikkatsiz yapar. **Kazanma oranı** zorluk sayımızdır; hamle sayısı ve hedefle ayarlanır.

Ölçülen (Nazarköy):

| Bölüm | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Kazanma | %99 | %100 | %100 | %97 | %93 | %92 | %84 | %88 | %89 | %61 |
| Hamle | 14 | 16 | 16 | 15 | 19 | 17 | 15 | 19 | 18 | 23 |

Hedeflenen (otomatik oyuncu, henüz yapılmadı):

| Diyar | Açılış | 7. bölüm | Final |
|---|---|---|---|
| 2–3 | %95 | %78 | %58 |
| 4–6 | %90 | %70 | %50 |
| 7–9 | %85 | %62 | %43 |
| 10 | %80 | %55 | %35 |

Kurallar: iki zor bölüm art arda gelmez. Kayıpların çoğu "az kaldı" olmalı. Gerçek oyuncular otomatik oyuncudan kötü oynar; TestFlight'tan sonra sayılar onlara göre düzeltilir.
