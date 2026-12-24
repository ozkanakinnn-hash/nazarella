# Nazarella: 100 bölüm planı

Kolyede 100 boncuk var. Her bölüm bir boncuk, her on bölüm bir diyar. Her diyar **bir yeni engel** öğretir, Kem Göz'ün bir planı da elinde patlar.

| Bölüm | Diyar | Yeni engel | Kem Göz'ün planı |
|---|---|---|---|
| 1–10 | Nazarköy | **Kül:** üstünde eşleştirince temizlenir, koyusu iki kat | Külü köye üfler, rüzgâr ters eser |
| 11–20 | Efes | **Mermer:** yanında eşleştirince kırılır | Kendi heykelini diker, burnu üstüne düşer |
| 21–30 | Pamukkale | **Kireç:** temizlenmezse yayılır | Havuza girer, kireç tutar, kımıldayamaz |
| 31–40 | Kapadokya | **Balon:** eşleştirdikçe yükselir, tepeye çıkar | Renkleri balonla kaçırır, kedi balonu patlatır |
| 41–50 | Nemrut | **Taş baş:** üstündeki toprağı kazınca ortaya çıkar | Heykellerin arasına saklanır, turistler onunla fotoğraf çektirir |
| 51–60 | Mardin | **Telkâri:** boncuğu kilitler | Boncukları kilitler, anahtarı içeride unutur |
| 61–70 | Van | **Kedi:** her hamlede başka yere zıplar | Kedilere alerjisi çıkar, hapşırdıkça renk saçar |
| 71–80 | Rize | **Sis:** boncukları gizler | Siste kendi kaybolur, Ela'ya yol sorar |
| 81–90 | Safranbolu | **Sandık:** anahtarın yanında eşleştirince açılır, içinden güç çıkar | Sandığa saklanır, sandık lokum dükkânına satılır |
| 91–100 | İstanbul | **Kem Göz:** üç hamlede bir dört boncuğu soldurur, yanında eşleştirince renk döner | Son plan. Çatlağı onarılır, 100. boncuk olur |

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

Ölçülen, 100 bölümün tamamı (kazanma oranı · hamle; sütunlar bölümün diyardaki sırası, bölüm başına 60 oyun, sapma ±%6):

| Diyar | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Nazarköy | %100 · 14 | %100 · 16 | %100 · 16 | %98 · 15 | %97 · 19 | %88 · 17 | %82 · 15 | %87 · 19 | %87 · 18 | %58 · 23 |
| Efes | %97 · 16 | %97 · 17 | %83 · 15 | %92 · 21 | %92 · 18 | %92 · 17 | %82 · 20 | %97 · 19 | %87 · 21 | %52 · 19 |
| Pamukkale | %95 · 15 | %92 · 15 | %90 · 17 | %82 · 18 | %87 · 19 | %93 · 15 | %78 · 26 | %92 · 17 | %83 · 24 | %63 · 20 |
| Kapadokya | %97 · 14 | %95 · 16 | %88 · 19 | %83 · 20 | %78 · 18 | %90 · 18 | %67 · 31 | %90 · 19 | %77 · 20 | %52 · 22 |
| Nemrut | %92 · 14 | %87 · 15 | %90 · 18 | %80 · 17 | %88 · 19 | %87 · 25 | %82 · 15 | %92 · 20 | %75 · 19 | %52 · 24 |
| Mardin | %90 · 14 | %87 · 15 | %88 · 25 | %85 · 20 | %75 · 17 | %83 · 21 | %73 · 28 | %93 · 21 | %90 · 21 | %52 · 28 |
| Van | %88 · 14 | %87 · 17 | %88 · 19 | %85 · 20 | %88 · 20 | %87 · 15 | %75 · 21 | %88 · 19 | %72 · 19 | %42 · 14 |
| Rize | %87 · 14 | %83 · 18 | %78 · 15 | %82 · 19 | %70 · 17 | %85 · 17 | %62 · 21 | %85 · 20 | %72 · 20 | %45 · 15 |
| Safranbolu | %90 · 14 | %80 · 16 | %85 · 17 | %80 · 18 | %68 · 18 | %85 · 15 | %72 · 23 | %90 · 19 | %67 · 19 | %38 · 19 |
| İstanbul | %85 · 14 | %83 · 16 | %78 · 17 | %73 · 18 | %67 · 18 | %83 · 16 | %68 · 16 | %85 · 18 | %65 · 19 | %38 · 26 |

Hedef oranlar ve bölüm tasarımları `tools/levels/yap.py` içinde. Komut bir bölümü yazar, otomatik oyuncuya sınırsız hamleyle oynatır, kaçıncı hamlede kazandığına bakıp hamle sayısını seçer; boncuk hedefini de bölüm yaklaşık 13–32 hamle sürecek şekilde ölçekler.

Kurallar: iki zor bölüm art arda gelmez. Kayıpların çoğu "az kaldı" olmalı. Gerçek oyuncular otomatik oyuncudan kötü oynar; TestFlight'tan sonra sayılar onlara göre düzeltilir.
