extends Node
## Butun metinler: anahtar -> [Turkce, Ingilizce]. Yeni metin iki dilde yazilir.

const T := {
	"play": ["Oyna", "Play"],
	"level": ["Bölüm %d", "Level %d"],
	"moves": ["hamle", "moves"],
	"hammer": ["Çekiç", "Hammer"],
	"shuffle": ["Karıştır", "Shuffle"],
	"goal": ["Hedef", "Goal"],
	"start": ["Başla", "Start"],
	"next": ["Devam", "Continue"],
	"retry": ["Yeniden dene", "Try again"],
	"map": ["Haritaya dön", "Back to map"],
	"close": ["Kapat", "Close"],
	"skip": ["Geç", "Skip"],
	"cancel": ["Vazgeç", "Cancel"],
	"buy": ["Al", "Get it"],
	"settings": ["Ayarlar", "Settings"],
	"paused": ["Mola", "Paused"],
	"resume": ["Oyuna dön", "Resume"],
	"sound": ["Ses", "Sound"],
	"music": ["Müzik", "Music"],
	"haptics": ["Titreşim", "Vibration"],
	"language": ["Dil", "Language"],
	"lang_name": ["Türkçe", "English"],
	"story_again": ["Hikâyeyi izle", "Watch the story"],
	"on": ["Açık", "On"],
	"off": ["Kapalı", "Off"],
	"win_title": ["Boncuk ipe dizildi!", "Bead on the string!"],
	"lose_title": ["Hamlen bitti", "Out of moves"],
	"more_moves": ["+5 hamle", "+5 moves"],
	"need_coins": ["Jetonun yetmiyor. Bölüm kazandıkça birikir.", "Not enough coins. Win levels to earn more."],
	"buy_hammer": ["Çekiç bitti. Bir tane daha alalım mı?", "No hammers left. Get one more?"],
	"buy_shuffle": ["Karıştırma bitti. Bir tane daha alalım mı?", "No shuffles left. Get one more?"],
	"region_gift": ["Hediyen", "Your gift"],
	"shop": ["Jeton dükkânı", "Coin shop"],
	"shop_once": ["Bir kerelik", "One time"],
	"shop_have": ["Jetonun: %s", "You have %s coins"],
	"shop_note": ["Ödeme Apple hesabınla yapılır. Oyunun hiçbir bölümü satın alma istemez.", "Payment is through your Apple account. No level ever requires a purchase."],
	"shop_wait": ["Apple'dan yanıt bekleniyor…", "Waiting for Apple…"],
	"shop_ok": ["Teşekkürler! Jetonların kesende.", "Thank you! The coins are in your purse."],
	"shop_cancelled": ["Vazgeçtin, ödeme alınmadı.", "Cancelled. You were not charged."],
	"shop_pending": ["Onay bekleniyor. Onaylanınca jetonların kendiliğinden gelir.", "Waiting for approval. Your coins arrive on their own once it is approved."],
	"shop_error": ["Satın alma tamamlanamadı. Biraz sonra yeniden dene.", "The purchase did not go through. Please try again later."],
	"shop_trial": ["Deneme", "Trial"],
	"get_coins": ["Jeton al", "Get coins"],
	"video_moves": ["Video izle, +5 hamle", "Watch a video, +5 moves"],
	"video_double": ["Video izle, 2 kat jeton", "Watch a video, 2x coins"],
	"video_load": ["Video geliyor", "Loading video"],
	"video_trial": ["Deneme videosu", "Trial video"],
	"video_note": ["Sonuna kadar izlersen ödül senin.", "Watch to the end and the reward is yours."],
	"video_none": ["Şu an gösterilecek video yok. Biraz sonra yeniden dene.", "No video is available right now. Please try again later."],
	"gift_title": ["Günün hediyesi", "Daily gift"],
	"gift_text": ["Kısa bir video izle, 50 jeton ve bir çekiç kazan. Her gün bir kez.", "Watch a short video for 50 coins and a hammer. Once a day."],
	"gift_go": ["Videoyu izle", "Watch the video"],
	"gift_ok": ["+50 jeton, +1 çekiç", "+50 coins, +1 hammer"],
	"ad_privacy": ["Reklam gizliliği", "Ad privacy"],
	"soon": ["Yeni diyar yakında", "A new land is coming soon"],
	"all_done": ["Yüz boncuğun hepsi ipte!", "All one hundred beads are on the string!"],
	"region_go": ["Yola çık", "Let's go"],
	"beads": ["%d / 100 boncuk", "%d / 100 beads"],
	# hikaye
	"s1": ["Bu kolye dünyanın bütün renklerini korur. Ela da kolyeyi korur.", "This necklace guards every color in the world. Ela guards the necklace."],
	"s2": ["Kedi Boncuk kolyeyi görür. Kolye sallanır. Kedi dayanamaz.", "Boncuk the cat sees the necklace. It swings. The cat cannot resist."],
	"s2b": ["Ben yapmadım. Kuş yaptı.", "It wasn't me. It was a bird."],
	"s3": ["Yüz boncuk on diyara saçılır. Her yer solar.", "A hundred beads scatter over ten lands. Everything turns gray."],
	"s4": ["Renkler artık benim! Mu ha ha… öhö, öhö.", "The colors are mine now! Mwa ha ha… cough, cough."],
	"s4b": ["Bu çatlak cam gözün adı Kem Göz. Planları hep elinde patlar.", "This cracked glass eye is Grim Eye. His plans always backfire."],
	"s5": ["Ela ile suçlu kedi yola düşer. Yanlarında ip, çekiç ve biraz mama.", "Ela and the guilty cat set off with string, a hammer and some snacks."],
	"s5a": ["Hepsini toplayacağız. Sen de geliyorsun, Boncuk.", "We will find them all. You are coming too, Boncuk."],
	"s5b": ["Mama var mı?", "Will there be snacks?"],
	# kedi tepkileri
	"c_good": ["Güzel! Kuyruğum bile alkışladı.|Oh, tertemiz.|Bunu ben öğrettim.", "Nice! Even my tail clapped.|Oh, squeaky clean.|I taught you that."],
	"c_chain": ["Üst üste patladı! Bunu planladın, değil mi?|Dur, dur, dur… vay be!|Ben hiçbir şeye dokunmadım!", "Chain reaction! You planned that, right?|Wait, wait, wait… wow!|I didn't touch anything!"],
	"c_power": ["Bum! Tüylerim diken diken.|Bir daha yap, bir daha!|Komşular ne der?", "Boom! My fur is standing up.|Do it again, again!|What will the neighbors say?"],
	"c_no": ["Olmadı. Üç tane yan yana lazım.|Hmm. Patimle mi göstereyim?|O ikisi küs.", "Nope. You need three in a row.|Hmm. Shall I point with my paw?|Those two aren't speaking."],
	"c_low": ["Az hamle kaldı. Ben bakamıyorum.|Son hamleler! Tırnak yiyorum, seninkileri.", "Few moves left. I can't look.|Last moves! I'm biting nails. Yours."],
	"c_shuffle": ["Karıştırdım. Ayakkabılarını değil, boncukları.", "All mixed up. The beads, not your shoes."],
	"c_hammer": ["Hangisini kıralım? Dokun.", "Which one shall we smash? Tap it."],
	"c_idle": ["Uyudun mu? Ben uyudum.|Şuraya bak, parlıyor.", "Did you fall asleep? I did.|Look there, it's glowing."],
	"c_spread": ["Kireç yayıldı! Sıradaki hamlede yanını temizle.|Bak, yine çoğaldı. Yanında eşleştir!", "The lime spread! Clear next to it on your next move.|Look, it grew again. Match beside it!"],
	"c_fade": ["Kem Göz renk çaldı! Yanlarında eşleştir, geri gelsin.|Soldular! Yanlarını patlat, renklensinler.", "Grim Eye stole some color! Match beside those beads to bring it back.|They faded! Match next to them."],
	# engele dokununca kedi anlatir
	"how_mermer": ["Mermer kaymaz. Yanında eşleştir, kırılsın.", "Marble won't slide. Match next to it to break it."],
	"how_kirec": ["Kirecin yanında eşleştir, yoksa yayılır.", "Match next to the lime or it will spread."],
	"how_sandik": ["Sandık kilitli. Bir anahtarın yanında eşleştir.", "The chest is locked. Match next to a key."],
	"how_kem": ["Dokunma, sinirli! Yanında eşleştir.", "Don't poke him, he's grumpy! Match next to him."],
	"how_sis": ["Orada ne var, ben de görmüyorum. Yanında eşleştir.", "I can't see what's in there either. Match next to it."],
	"how_telkari": ["Kafes kilitli. O boncuğu bir üçlüye kat.", "The cage is locked. Make that bead part of a match."],
	"how_balon": ["Balonu itme. Üstündeki boncukları patlat.", "Don't push the balloon. Pop the beads above it."],
	"how_kedi": ["Kuzenim taşınmayı sevmez. Yanında eşleştir.", "My cousin doesn't like being moved. Match next to him."],
	"how_anahtar": ["Anahtarın yanında eşleştir, bir sandık açsın.", "Match next to the key and it will open a chest."],
	"win_text": ["Boncuk yerine geçti. Kedi de mamasını hak etti.|Kem Göz sinirden bir çatlak daha verdi.|Bir boncuk daha! Ela düğümü sıkı attı.", "The bead is back. The cat earned a snack.|Grim Eye cracked a little more from anger.|One more bead! Ela tied the knot tight."],
	"lose_text": ["Kem Göz sevinçten göz kırptı. Bir daha dene, bozulsun.|Kedi bunu görmemiş gibi yaptı.|Az kaldı! Kem Göz kutlama pastası bile söyledi, iptal ettirelim.", "Grim Eye winked with joy. Try again and spoil it.|The cat pretended not to see.|So close! Grim Eye ordered a cake. Let's cancel it."],
	"p_line": ["Cam çubuk", "Glass rod"], "p_bird": ["Kırlangıç", "Swallow"], "p_kor": ["Kor", "Ember"], "p_prism": ["Prizma", "Prism"],
}

var lang := 0


func t(key: String) -> String:
	if T.has(key): return T[key][lang]
	return Journey.T[key][lang] if Journey.T.has(key) else key


## "a|b|c" icinden rastgele biri
func any(key: String) -> String:
	var o := t(key).split("|")
	return o[randi() % o.size()]


## 1.000 / 1,000
func num(n: int) -> String:
	var t := str(n)
	for i in range(t.length() - 3, 0, -3): t = t.insert(i, "." if lang == 0 else ",")
	return t
