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
	"region": ["Nazarköy", "Bead Village"],
	"region_done": ["Nazarköy renklendi!", "Bead Village is back in colour!"],
	"region_text": ["Kem Göz bütün külleri toplayıp köyün üstüne üflemek istedi. Rüzgâr ters esti.", "Grim Eye tried to blow all the ash over the village. The wind blew back."],
	"region_kem": ["Öhö! Bu… bu planın bir parçasıydı!", "Cough! That… that was part of the plan!"],
	"region_gift": ["Hediyen", "Your gift"],
	"soon": ["Efes yakında", "Ephesus is coming soon"],
	"soon_text": ["İlk on boncuk tamam. Kalan doksanı yolda.", "The first ten beads are done. Ninety to go."],
	"beads": ["%d / 100 boncuk", "%d / 100 beads"],
	# hikaye
	"s1": ["Bu kolye dünyanın bütün renklerini korur. Ela da kolyeyi korur.", "This necklace guards every colour in the world. Ela guards the necklace."],
	"s2": ["Kedi Boncuk kolyeyi görür. Kolye sallanır. Kedi dayanamaz.", "Boncuk the cat sees the necklace. It swings. The cat cannot resist."],
	"s2b": ["Ben yapmadım. Kuş yaptı.", "It wasn't me. It was a bird."],
	"s3": ["Yüz boncuk on diyara saçılır. Her yer solar.", "A hundred beads scatter over ten lands. Everything turns grey."],
	"s4": ["Renkler artık benim! Mu ha ha… öhö, öhö.", "The colours are mine now! Mwa ha ha… cough, cough."],
	"s4b": ["Bu çatlak cam gözün adı Kem Göz. Planları hep elinde patlar.", "This cracked glass eye is Grim Eye. His plans always backfire."],
	"s5": ["Ela ile suçlu kedi yola düşer. Yanlarında ip, çekiç ve biraz mama.", "Ela and the guilty cat set off with string, a hammer and some snacks."],
	"s5a": ["Hepsini toplayacağız. Sen de geliyorsun, Boncuk.", "We will find them all. You are coming too, Boncuk."],
	"s5b": ["Mama var mı?", "Will there be snacks?"],
	# bolum ipuclari (kedi soyler)
	"tip_1": ["Miyav! İki boncuğu kaydır, üçlü yap. Çok kolay, ben bile yaparım.", "Meow! Swipe two beads, make three. So easy even I can do it."],
	"tip_2": ["Dördünü yan yana getir, cam çubuk çıksın. Dokun, bütün sırayı süpürsün.", "Line up four for a glass rod. Tap it to sweep a whole line."],
	"tip_3": ["Kem Göz kül serpmiş. Külün üstünde eşleştir, temizlensin. Süpürge bana yasak.", "Grim Eye spilled ash. Match on top of it to clean it. I'm banned from brooms."],
	"tip_4": ["Dört boncukla kare yap, kırlangıç çıksın. Bu sefer gerçekten kuş yaptı!", "Make a square of four for a swallow. This time it really was a bird!"],
	"tip_5": ["Boncukları L gibi diz, kor çıksın. Bum diye patlar. Kulaklarımı kapattım.", "Make an L shape for an ember. It goes boom. My ears are covered."],
	"tip_6": ["İki gücü birbirine kaydır. Ne olacağını söylemem, zıplayıp kaçarım.", "Swipe two powers together. I won't say what happens, I'll just run."],
	"tip_7": ["Kem Göz külden portresini yapmış. Hiç benzememiş. Silelim.", "Grim Eye made his portrait out of ash. It looks nothing like him. Wipe it."],
	"tip_8": ["Beşini yan yana getir, prizma çıksın. Bir rengi komple yutar.", "Line up five for a prism. It swallows a whole colour."],
	"tip_9": ["Koyu kül iki kat. İki kez temizle. Evet, ben de üşendim.", "Dark ash is double. Clean it twice. Yes, I'm tired too."],
	"tip_10": ["Son boncuk! Kem Göz bütün külünü buraya yığmış. Mama molası verseydik…", "Last bead! Grim Eye piled all his ash here. Can we take a snack break first…"],
	# kedi tepkileri
	"c_good": ["Güzel! Kuyruğum bile alkışladı.|Oh, tertemiz.|Bunu ben öğrettim.", "Nice! Even my tail clapped.|Oh, squeaky clean.|I taught you that."],
	"c_chain": ["Üst üste patladı! Bunu planladın, değil mi?|Dur, dur, dur… vay be!|Ben hiçbir şeye dokunmadım!", "Chain reaction! You planned that, right?|Wait, wait, wait… wow!|I didn't touch anything!"],
	"c_power": ["Bum! Tüylerim diken diken.|Bir daha yap, bir daha!|Komşular ne der?", "Boom! My fur is standing up.|Do it again, again!|What will the neighbours say?"],
	"c_no": ["Olmadı. Üç tane yan yana lazım.|Hmm. Patimle mi göstereyim?|O ikisi küs.", "Nope. You need three in a row.|Hmm. Shall I point with my paw?|Those two aren't speaking."],
	"c_low": ["Az hamle kaldı. Ben bakamıyorum.|Son hamleler! Tırnak yiyorum, seninkileri.", "Few moves left. I can't look.|Last moves! I'm biting nails. Yours."],
	"c_shuffle": ["Karıştırdım. Ayakkabılarını değil, boncukları.", "All mixed up. The beads, not your shoes."],
	"c_hammer": ["Hangisini kıralım? Dokun.", "Which one shall we smash? Tap it."],
	"c_idle": ["Uyudun mu? Ben uyudum.|Şuraya bak, parlıyor.", "Did you fall asleep? I did.|Look there, it's glowing."],
	"win_text": ["Boncuk yerine geçti. Kedi de mamasını hak etti.|Kem Göz sinirden bir çatlak daha verdi.|Köy biraz daha renklendi. Tavuklar alkışladı.", "The bead is back. The cat earned a snack.|Grim Eye cracked a little more from anger.|The village got brighter. The chickens applauded."],
	"lose_text": ["Kem Göz sevinçten göz kırptı. Bir daha dene, bozulsun.|Kedi bunu görmemiş gibi yaptı.|Az kaldı! Kem Göz kutlama pastası bile söyledi, iptal ettirelim.", "Grim Eye winked with joy. Try again and spoil it.|The cat pretended not to see.|So close! Grim Eye ordered a cake. Let's cancel it."],
	"p_line": ["Cam çubuk", "Glass rod"], "p_bird": ["Kırlangıç", "Swallow"], "p_kor": ["Kor", "Ember"], "p_prism": ["Prizma", "Prism"],
}

var lang := 0


func t(key: String) -> String:
	return T[key][lang] if T.has(key) else key


## "a|b|c" icinden rastgele biri
func any(key: String) -> String:
	var o := t(key).split("|")
	return o[randi() % o.size()]
