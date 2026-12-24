# Gelir planı

Oyun ücretsiz. Para **isteyene** satılır, oyun kimseyi kilitlemez: can yok, bekleme yok.

## Kaynaklar

1. **Ödüllü video (oyuncu kendi isterse):** kaybedince +5 hamle, günde bir hediye, kazancı ikiye katlama.
2. **Uygulama içi satın alma:** jeton paketleri, bir kerelik başlangıç paketi, "reklamsız" paketi. Rastgele kutu satılmaz (Apple 3.1.1 olasılık bildirimi ister).
3. **Bölüm arası reklam:** ilk 20 bölümde hiç yok. Sonrasında en çok 3–4 bölümde bir, "reklamsız" alan görmez. Oyuncu kaçırırsa kaldırılır.

## Bugün oyunda hazır olan

Jeton ekonomisi çalışıyor. Bölüm kazanınca 20 + kalan hamle başına 5 (en çok 70) jeton. +5 hamle 60, çekiç 50, karıştırma 30 jeton. 1.0'da gerçek para ve reklam yok.

1.1'in oyun tarafı yazıldı ve sahte dükkân/sahte videoyla denendi: jeton dükkânı, günün hediyesi (video: 50 jeton + 1 çekiç), kaybedince "Video izle, +5 hamle" (bölümde bir kez), kazanınca "2 kat jeton". Gerçek Apple ödemesi ve gerçek reklam **henüz bağlı değil**.

## Apple'daki ürünler (hepsi tüketilir tür)

| Ürün kimliği | İçerik | Önerilen fiyat |
|---|---|---|
| `akin.ai7.jeton300` | 300 jeton | 0,99 $ |
| `akin.ai7.baslangic` | 500 jeton + 5 çekiç + 5 karıştırma, bir kez | 1,99 $ |
| `akin.ai7.jeton1000` | 1.000 jeton | 2,99 $ |
| `akin.ai7.jeton4000` | 4.000 jeton | 9,99 $ |

Kimlik bir kez açılınca değişmez ve silinse de yeniden kullanılamaz. Fiyat koda yazılmaz, App Store'dan okunur. "Reklamsız" paketi ancak 1.2'de bölüm arası reklam gelirse açılır; o ürün kalıcı türdür ve "Satın alımları geri yükle" düğmesi ister.

## Sıra

| Ne zaman | Ne |
|---|---|
| 1.0 (ilk App Store sürümü) | Para yok, reklam yok. Onay kolay olur, oyuncular sevip devam ediyor mu ona bakılır |
| 1.1 | Ödüllü video (AdMob), jeton paketleri, başlangıç paketi |
| 1.2 | Gerekirse 20. bölümden sonra seyrek bölüm arası reklam ve "reklamsız" paketi; sayılara göre fiyat, ikinci 100 bölüm |

1.1 çıkmadan önce değişecekler: gizlilik sayfası, App Privacy yanıtları, mağaza metnindeki "internetsiz" satırı, inceleme notu.

## Örnek hesap (tahmin değil, varsayımla aritmetik)

Günde 1.000 oyuncu; kişi başı 1,5 ödüllü video, 1.000 gösterime 6 $; oyuncuların %0,5'i günde ortalama 2,5 $ harcar:

- Reklam: 1.500 × 6 / 1.000 = **9 $/gün**
- Satış: 5 kişi × 2,5 $ = 12,5 $; Apple payı %15 düşünce **10,6 $/gün**
- Toplam yaklaşık **20 $/gün, 590 $/ay**

Oranlar oyuncunun ülkesine göre çok değişir. Oyuncu reklam ve tanıtımla gelir; onun masrafı bu hesapta yok.

## Kullanıcının yapacakları (yayından önce)

- App Store Connect'te Ücretli Uygulamalar sözleşmesi, banka ve vergi bilgisi
- Apple Küçük İşletme Programı başvurusu (yıllık 1 milyon $ altında pay %15)
- AdMob'da Nazarella için yeni uygulama ve reklam birimleri
