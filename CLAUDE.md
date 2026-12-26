# CLAUDE.md

**Nazarella**: üçlü eşleştirme oyunu, önce iPhone. Hikâye ve 100 bölüm `docs/PLAN.md`, gelir `docs/GELIR.md`.

## Temel
- Godot 4.7.2, GL Compatibility, dikey 780×1688 (telefon noktasının 2 katı). Paket kimliği `akin.ai7` (ilk mağaza yüklemesinden sonra değişmez).
- `scripts/core/board.gd` kuralların tamamı, ekran bilmez; her hamle adım listesi döndürür (`swap, combo, convert, clear, fall, spread, jump, fade, shuffle, fiesta, end`). `scripts/ui/board_view.gd` bu adımları oynatır. Yeni engel önce burada ve `tests/run.gd`'de yazılır.
- Üç engel türü var. Yuvayı kaplayan (`block`: mermer, kireç, sandık, Kem Göz; içinde boncuk yok, boncuklar arkasından düşer). Yolcu (`kind >= ITEM`: balon, kedi, anahtar; kimliği var, eşleşmez, kaydırılmaz). Üste konan (`lock` kafes, `fog` sis, `ash` kül/toprak, `faded` soluk). Kaydırılabilir mi: `movable(i)`.
- Bölümler `data/levels.json`; 11–100'ün tasarımı `tools/levels/yap.py` içinde, elle json düzenleme: `python tools/levels/yap.py 45,51-53`. Harita harfleri dosyanın başında. En çok 3 hedef (karta sığan bu). `map` 8 satır × 7 sütun (`o` hücre, `.` boşluk, `a` kül, `A` iki kat kül), `over` ikinci katman (kül üstüne kafes gibi), `heads` toprak altındaki 2×2 başlar, `board` öğretici başlangıç dizilimi (`?` rastgele, sayı `Board.KINDS` sırası), `powers` hazır güçler.
- Animasyon beklerken ayrı saat (`_wait(süre)`) kullanma: takılan telefonda saat animasyondan önce dolar. Tween'in bitmesini bekle (`_do_fall`).
- Diyarlar `scripts/core/journey.gd`: resim adları, diyar metinleri (`r2_...`), her bölümün kedi sözü (`tip_45`). Diyar sonundaki şaka `region_end.gd` `_joke`.
- Diğer metinler `scripts/core/texts.gd` içinde [Türkçe, İngilizce]. Kedi (Boncuk) komik ve kısa konuşur.
- Kayıt `user://save.json`; alan eklerken varsayılan ver, ad değiştirme.
- `Candy`, `Crush`, `Saga` sözcükleri ve şeker görselleri kullanılmaz (Apple 4.1, 5.2.1).

## Komutlar
```bash
godot --headless --import
for k in 0 1 2; do godot --headless -s tests/run.gd -- $k/3 & done; wait   # kurallar, 100 bölümün bütünlüğü, metin ve resimler
godot --headless -s tests/bot.gd -- 300 7,8               # zorluk: bölüm başına kazanma oranı
xvfb-run -a -s "-screen 0 800x1720x24" godot --path . --resolution 780x1688 --audio-driver Dummy -s tests/play.gd -- KLASOR tur   # gerçek dokunuşla; ayrıca: ek | boy ETIKET | 5,6,7 | diyar 1,2 (diyar sonu, tanıtım, harita) | bak 21,45 3 (3 hamle, hızlı görüntü) | sonuna en
godot --headless --path . --fixed-fps 60 --audio-driver Dummy -s tests/play.gd -- KLASOR cok 0 1 45   # cizimsiz: 45 sn'de ~200 bolum; hata cikan tohumu yazar
godot --headless --path . --audio-driver Dummy -s tests/play.gd -- KLASOR cok 7 3 60 titrek           # duzensiz kare suresi (takilan telefon)
godot --headless --export-debug "Android deneme" build/nazarella-deneme.apk
```
- `.github/workflows/test.yml` her göndermede bunları çalıştırır (depo herkese açık; gizliye alınırsa Actions başlamaz ve iPhone hattı kodu indiremez).

## iPhone
- Hat Butcee deposunda: `.github/workflows/nazarella-ios.yml` (durum | kimlik | dene | yukle | testflight | magaza). Apple anahtarları orada; bu depoyu herkese açık adresinden indirir. Yapı numarası çalışma numarasıdır, sürüm `ios/RELEASE_VERSION` = `export_presets.cfg` short_version.
- Deneme (debug) sürümünde haritada diyar adına 5 kez dokunmak bütün bölümleri açar; mağaza sürümünde yok.
- `NAZARELLA_DENEME=3` ortam değişkeni oyunu kendi kendine oynatır (`scripts/ui/demo.gd`, simülatör için). Açılış resmi `ios/acilis@2x/@3x.png`.

- Mağaza metni ve görselleri `ios/magaza` (`metin.json`, `tr/`, `en-US/`), `magaza` işlemi yükler; incelemeye göndermez. Görseller: `play.gd -- HAM/tr vitrin 6:1:0.65p,h9,s7` ve `vitrin 35:1:0.6,64:2:0.6,97:5:0.55` (1100×2380; `HAM/en` için sonuna en), sonra `tools/store/vitrin.py HAM ios/magaza 13 13`.
- Metinde "reklam yok" sözü verme: reklam ve satın alma sonradan eklenecek. İngilizce ABD yazımı (color).

## Görsel ve ses
- Görseller Blender Python ile üretilir: `tools/art/beads.py`, `chars.py`, `dio.py`, `obst.py`, `obst2.py`, `bg.py`, `bg_diyar.py` → `out/`, sonra `sprites.py out assets`. Elle çizim yok.
- Sesler ve müzik `tools/audio/make.py assets/audio [yalnız,bunlar]` (dışarıdan ses yok).
- Renkler `scripts/ui/ui.gd`; başlık Grandstander, metin Rubik (İĞŞ var). Dünya soluk başlar, hedef doldukça renklenir (`fade.gdshader`): oyunun ana fikri, bozma.
- Kart (`Sheet`) z_index 60: güç taşları ve uçan boncuklar altında kalmalı.
- Anahtar deposu, şifre, `.p8` depoya girmez.

## Satın alma ve reklam (1.1)
- `Shop` (kural) → `IosStore` (iPhone eklentisi) ya da `FakeStore` (deneme). Sıra değişmez: jetonu ver, diske yaz, **sonra** işlemi kapat. Verilen işlem numaraları `Save.d.paid` içinde metin olarak durur.
- `Ads` yalnız oyuncu düğmeye basınca video açar; ödül video kapanınca verilir. `data/ads.json` boşsa düğmeler görünmez, dükkân ürün gelmezse açılmaz.
- Eklenti `hrk4649/godot_ios_plugin_iap` 0.5.0, Butcee `nazarella-eklenti.yml` ile Godot 4.7.2 için kaynaktan derlenir. Hat (`nazarella-ios.yml`) onu dışa aktarmadan önce takar.
- Ürünler `ios/magaza/urunler.json` → `islem=urunler` ile açıldı (Aralık 2026, dördü de READY_TO_SUBMIT). Kimlikler kalıcıdır.
- Denetim: `tests/shop.gd` (kurallar) ve `tests/play.gd -- <klasör> dukkan [en]` (dokunuşla).
- Mağazadaki 1.0 = `043cfac`. 1.0 düzeltmesi gerekirse bu kayıttan çıkılır, 1.1 koduyla gönderilmez.
- Reklam kimlikleri `data/ads.json` (gizli değil). AdMob eklentisi depoda durmaz: hat `tools/ci/ios_reklam.py gercek|deneme|kapali` ile geçici kopyaya kurar. `deneme` Google örnek reklamıdır, yüklenmez. `ornek` TestFlight içindir: örnek reklam + sürüm 1.0.9 (App Store kaydına bağlanamaz). Yayın sürümü `gercek` ile yüklenir.
