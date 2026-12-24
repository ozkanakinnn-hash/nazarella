# CLAUDE.md

**Nazarella**: üçlü eşleştirme oyunu, önce iPhone. Hikâye ve 100 bölüm `docs/PLAN.md`, gelir `docs/GELIR.md`.

## Temel
- Godot 4.7.2, GL Compatibility, dikey 780×1688 (telefon noktasının 2 katı). Paket kimliği `akin.ai6` (ilk mağaza yüklemesinden sonra değişmez).
- `scripts/core/board.gd` kuralların tamamı, ekran bilmez; her hamle adım listesi döndürür (`swap, combo, convert, clear, fall, shuffle, fiesta, end`). `scripts/ui/board_view.gd` bu adımları oynatır. Yeni engel önce burada ve `tests/run.gd`'de yazılır.
- Bölümler `data/levels.json`: `map` 8 satır × 7 sütun (`o` hücre, `.` boşluk, `a` kül, `A` iki kat kül), `board` öğretici başlangıç dizilimi (`?` rastgele, sayı `Board.KINDS` sırası), `powers` hazır güçler.
- Metinler `scripts/core/texts.gd` içinde [Türkçe, İngilizce]. Kedi (Boncuk) komik ve kısa konuşur.
- Kayıt `user://save.json`; alan eklerken varsayılan ver, ad değiştirme.
- `Candy`, `Crush`, `Saga` sözcükleri ve şeker görselleri kullanılmaz (Apple 4.1, 5.2.1).

## Komutlar
```bash
godot --headless --import
godot --headless -s tests/run.gd                          # kurallar ve bölüm bütünlüğü
godot --headless -s tests/bot.gd -- 300 7,8               # zorluk: bölüm başına kazanma oranı
xvfb-run -a -s "-screen 0 800x1720x24" godot --path . --resolution 780x1688 --audio-driver Dummy -s tests/play.gd -- KLASOR tur   # gerçek dokunuşla; ayrıca: ek | boy ETIKET | 5,6,7 | sonuna en
godot --headless --export-debug "Android deneme" build/nazarella-deneme.apk
```
- `.github/workflows/test.yml` bunların hepsini çalıştırır, ama gizli depoda Actions başlamıyor (hesap ödeme sınırı); o zamana kadar göndermeden önce burada çalıştır.

## Görsel ve ses
- Görseller Blender Python ile üretilir: `tools/art/beads.py`, `chars.py`, `dio.py`, `obst.py`, `bg.py` → `out/`, sonra `sprites.py out assets`. Elle çizim yok.
- Sesler ve müzik `tools/audio/make.py assets/audio` (dışarıdan ses yok).
- Renkler `scripts/ui/ui.gd`; başlık Grandstander, metin Rubik (İĞŞ var). Dünya soluk başlar, hedef doldukça renklenir (`fade.gdshader`): oyunun ana fikri, bozma.
- Kart (`Sheet`) z_index 60: güç taşları ve uçan boncuklar altında kalmalı.
- Anahtar deposu, şifre, `.p8` depoya girmez.
