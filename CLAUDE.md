# CLAUDE.md

**Nazarella**: üçlü eşleştirme oyunu, önce iPhone. Hikâye ve 100 bölüm `docs/PLAN.md`, gelir `docs/GELIR.md`.

## Temel
- Godot 4.7.2, GL Compatibility, dikey 780×1688 (telefon noktasının 2 katı). Paket kimliği `akin.ai7` (ilk mağaza yüklemesinden sonra değişmez).
- `scripts/core/board.gd` kuralların tamamı, ekran bilmez; her hamle adım listesi döndürür (`swap, combo, convert, clear, fall, shuffle, fiesta, end`). `scripts/ui/board_view.gd` bu adımları oynatır. Yeni engel önce burada ve `tests/run.gd`'de yazılır.
- Bölümler `data/levels.json`: `map` 8 satır × 7 sütun (`o` hücre, `.` boşluk, `a` kül, `A` iki kat kül), `board` öğretici başlangıç dizilimi (`?` rastgele, sayı `Board.KINDS` sırası), `powers` hazır güçler.
- Animasyon beklerken ayrı saat (`_wait(süre)`) kullanma: takılan telefonda saat animasyondan önce dolar. Tween'in bitmesini bekle (`_do_fall`).
- Metinler `scripts/core/texts.gd` içinde [Türkçe, İngilizce]. Kedi (Boncuk) komik ve kısa konuşur.
- Kayıt `user://save.json`; alan eklerken varsayılan ver, ad değiştirme.
- `Candy`, `Crush`, `Saga` sözcükleri ve şeker görselleri kullanılmaz (Apple 4.1, 5.2.1).

## Komutlar
```bash
godot --headless --import
godot --headless -s tests/run.gd                          # kurallar ve bölüm bütünlüğü
godot --headless -s tests/bot.gd -- 300 7,8               # zorluk: bölüm başına kazanma oranı
xvfb-run -a -s "-screen 0 800x1720x24" godot --path . --resolution 780x1688 --audio-driver Dummy -s tests/play.gd -- KLASOR tur   # gerçek dokunuşla; ayrıca: ek | boy ETIKET | 5,6,7 | sonuna en
godot --headless --path . --fixed-fps 60 --audio-driver Dummy -s tests/play.gd -- KLASOR cok 0 1 45   # cizimsiz: 45 sn'de ~200 bolum; hata cikan tohumu yazar
godot --headless --path . --audio-driver Dummy -s tests/play.gd -- KLASOR cok 7 3 60 titrek           # duzensiz kare suresi (takilan telefon)
godot --headless --export-debug "Android deneme" build/nazarella-deneme.apk
```
- `.github/workflows/test.yml` bunların hepsini çalıştırır, ama gizli depoda Actions başlamıyor (hesap ödeme sınırı); o zamana kadar göndermeden önce burada çalıştır.

## iPhone
- Hat Butcee deposunda: `.github/workflows/nazarella-ios.yml` (durum | kimlik | dene | yukle | testflight). Apple anahtarları orada; bu depoyu herkese açık adresinden indirir. Yapı numarası çalışma numarasıdır, sürüm `ios/RELEASE_VERSION` = `export_presets.cfg` short_version.
- `NAZARELLA_DENEME=3` ortam değişkeni oyunu kendi kendine oynatır (`scripts/ui/demo.gd`, simülatör için). Açılış resmi `ios/acilis@2x/@3x.png`.

## Görsel ve ses
- Görseller Blender Python ile üretilir: `tools/art/beads.py`, `chars.py`, `dio.py`, `obst.py`, `bg.py` → `out/`, sonra `sprites.py out assets`. Elle çizim yok.
- Sesler ve müzik `tools/audio/make.py assets/audio` (dışarıdan ses yok).
- Renkler `scripts/ui/ui.gd`; başlık Grandstander, metin Rubik (İĞŞ var). Dünya soluk başlar, hedef doldukça renklenir (`fade.gdshader`): oyunun ana fikri, bozma.
- Kart (`Sheet`) z_index 60: güç taşları ve uçan boncuklar altında kalmalı.
- Anahtar deposu, şifre, `.p8` depoya girmez.
