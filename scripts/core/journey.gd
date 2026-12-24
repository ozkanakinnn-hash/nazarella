class_name Journey
extends RefCounted
## On diyar: resim adlari ve metinleri. Metinler [Turkce, Ingilizce]; r<diyar>_... ve tip_<bolum>.

const PLACES := ["nazarkoy", "efes", "pamukkale", "kapadokya", "nemrut", "mardin", "van", "rize", "safranbolu", "istanbul"]


static func region_of(id: int) -> int:
	return clampi((id - 1) / 10 + 1, 1, 10)


static func place(region: int) -> String:
	return PLACES[region - 1]


## Diyarin kac bolumu bitti, 0..1
static func done(region: int, level: int) -> float:
	return clampf((level - 1 - (region - 1) * 10) / 10.0, 0.0, 1.0)


## Hedefin resmi: boncuk ya da engel
static func goal_art(k: String) -> String:
	if Board.KINDS.has(k): return "beads/" + k
	if k == "kem": return "characters/kem"
	return "obstacles/" + {"telkari": "kafes"}.get(k, k)


const T := {
	"r1_name": ["Nazarköy", "Bead Village"],
	"r1_done": ["Nazarköy renklendi!", "Bead Village is back in colour!"],
	"r1_text": ["Kem Göz bütün külleri toplayıp köyün üstüne üflemek istedi. Rüzgâr ters esti.", "Grim Eye tried to blow all the ash over the village. The wind blew back."],
	"r1_kem": ["Öhö! Bu… bu planın bir parçasıydı!", "Cough! That… that was part of the plan!"],
	"r1_win": ["Köy biraz daha renklendi. Tavuklar alkışladı.", "The village got brighter. The chickens applauded."],

	"r2_name": ["Efes", "Ephesus"],
	"r2_intro": ["Kem Göz kendini çok beğenmiş. Antik kentin her köşesine kendi heykelini dikiyor.", "Grim Eye is very fond of himself. He is putting up statues of his own face all over the ancient city."],
	"r2_done": ["Efes renklendi!", "Ephesus is back in colour!"],
	"r2_text": ["En büyük heykel devrildi, burnunun üstüne düştü. Kem Göz'ün burnu bile yoktu.", "The biggest statue toppled and landed on its nose. Grim Eye doesn't even have a nose."],
	"r2_kem": ["Sanattan hiç anlamıyorsunuz!", "You people know nothing about art!"],
	"r2_win": ["Bir heykel daha toz oldu. Müze müdürü teşekkür etti.", "One more statue turned to dust. The museum says thanks."],

	"r3_name": ["Pamukkale", "Pamukkale"],
	"r3_intro": ["Kem Göz çatlakları kapansın diye sıcak havuza girdi. Şimdi her yere kireç yayılıyor.", "Grim Eye climbed into the hot pools to fill his cracks. Now limescale is spreading everywhere."],
	"r3_done": ["Pamukkale renklendi!", "Pamukkale is back in colour!"],
	"r3_text": ["Kem Göz havuzda gençleşecekti. Kireç tuttu, üç gün kımıldayamadı.", "Grim Eye wanted to look younger. He got covered in lime and couldn't move for three days."],
	"r3_kem": ["Kaşınıyorum ama kaşıyamıyorum!", "I'm itchy and I can't scratch!"],
	"r3_win": ["Su yine masmavi. Ördekler geri döndü.", "The water is blue again. The ducks are back."],

	"r4_name": ["Kapadokya", "Cappadocia"],
	"r4_intro": ["Kem Göz renkleri sıcak hava balonlarına yükledi, kaçıracak. Balonları ondan önce biz uçuralım.", "Grim Eye loaded the colours onto hot-air balloons to sneak them away. Let's launch them before he does."],
	"r4_done": ["Kapadokya renklendi!", "Cappadocia is back in colour!"],
	"r4_text": ["Kem Göz son balona atlayıp kaçtı. Kedi balona tek tırnağını değdirdi. Pat!", "Grim Eye jumped into the last balloon. The cat touched it with one claw. Pop!"],
	"r4_kem": ["Düşmüyorum, alçalıyorum!", "I'm not falling, I'm descending!"],
	"r4_win": ["Bir balon daha gökyüzünde. Periler el salladı.", "Another balloon is in the sky. The fairies waved."],

	"r5_name": ["Nemrut", "Mount Nemrut"],
	"r5_intro": ["Dağın tepesinde dev taş başlar var. Kem Göz üstlerini toprakla örttü, aralarına saklandı.", "Giant stone heads sit on this mountain. Grim Eye buried them in soil and hid among them."],
	"r5_done": ["Nemrut renklendi!", "Mount Nemrut is back in colour!"],
	"r5_text": ["Kem Göz taş başların arasında kımıldamadan durdu. Turistler onu en komik heykel seçti.", "Grim Eye stood perfectly still among the heads. The tourists voted him the funniest statue."],
	"r5_kem": ["Flaş patlatmayın, tek gözüm var!", "No flash! I only have one eye!"],
	"r5_win": ["Taş başlardan biri gülümsedi. Ya da bize öyle geldi.", "One of the stone heads smiled. Or maybe we imagined it."],

	"r6_name": ["Mardin", "Mardin"],
	"r6_intro": ["Kem Göz boncukları gümüş telkâri kafeslere kilitledi. Kafesleri ustalardan ödünç almış, geri de vermemiş.", "Grim Eye locked the beads in silver filigree cages. He borrowed the cages and never gave them back."],
	"r6_done": ["Mardin renklendi!", "Mardin is back in colour!"],
	"r6_text": ["Kem Göz son kafesi kilitledi, anahtarı içeride unuttu. Kendisi de içerideydi.", "Grim Eye locked the last cage and left the key inside. He was inside too."],
	"r6_kem": ["Çilingir çağırın! Ama kimseye söylemeyin.", "Call a locksmith! But don't tell anyone."],
	"r6_win": ["Bir kilit daha açıldı. Güvercinler takla attı.", "One more lock is open. The pigeons did a somersault."],

	"r7_name": ["Van", "Van"],
	"r7_intro": ["Boncuk'un kuzenleri Van'da yaşar. Kem Göz renkleri kedilerin mahallesine saklamış. Kötü fikir.", "Boncuk's cousins live in Van. Grim Eye hid the colours in a neighbourhood full of cats. Bad idea."],
	"r7_done": ["Van renklendi!", "Van is back in colour!"],
	"r7_text": ["Meğer Kem Göz'ün kedilere alerjisi varmış. Hapşırdıkça çaldığı renkler etrafa saçıldı.", "It turns out Grim Eye is allergic to cats. Every sneeze sent the stolen colours flying."],
	"r7_kem": ["Hap… hap… HAPŞU! Geri verin onları!", "Ah… ah… ACHOO! Give those back!"],
	"r7_win": ["Kuzenler mırladı. Kem Göz hapşırdı.", "The cousins purred. Grim Eye sneezed."],

	"r8_name": ["Rize", "Rize"],
	"r8_intro": ["Kem Göz çay bahçelerini sisle kapladı. Boncuklar içeride bir yerde. Kem Göz de öyle.", "Grim Eye covered the tea gardens in fog. The beads are in there somewhere. So is he."],
	"r8_done": ["Rize renklendi!", "Rize is back in colour!"],
	"r8_text": ["Kem Göz kendi sisinde kayboldu, Ela'ya yol sordu. Ela tarif etti. Çıkmaz sokağı.", "Grim Eye got lost in his own fog and asked Ela the way. She told him. To a dead end."],
	"r8_kem": ["Buradan üçüncü kez geçiyorum!", "This is the third time I've passed here!"],
	"r8_win": ["Sis çekildi, çay demlendi.", "The fog lifted and the tea is ready."],

	"r9_name": ["Safranbolu", "Safranbolu"],
	"r9_intro": ["Kem Göz renkleri eski konakların sandıklarına kilitledi. Anahtarları ortalığa saçtı, çünkü cebi yok.", "Grim Eye locked the colours in chests in the old mansions. He left the keys lying around because he has no pockets."],
	"r9_done": ["Safranbolu renklendi!", "Safranbolu is back in colour!"],
	"r9_text": ["Kem Göz bir sandığa saklandı. Sandık lokum dükkânına satıldı. Şimdi her yanı pudra şekeri.", "Grim Eye hid in a chest. The chest was sold to a sweet shop. Now he is covered in icing sugar."],
	"r9_kem": ["Ben lokum değilim! Isırmayın!", "I am not a sweet! Stop nibbling!"],
	"r9_win": ["Bir sandık daha açıldı. İçinden biraz da naftalin çıktı.", "One more chest is open. It also had some mothballs in it."],

	"r10_name": ["İstanbul", "Istanbul"],
	"r10_intro": ["Son diyar. Kem Göz artık saklanmıyor. Boncukların tam ortasına oturdu, renkleri tek tek solduruyor.", "The last land. Grim Eye has stopped hiding. He sits right among the beads, fading them one by one."],
	"r10_done": ["Kolye tamamlandı!", "The necklace is complete!"],
	"r10_text": ["Nuri Usta çatlağı altınla onardı. Meğer yüzüncü boncuk Kem Göz'müş. Artık ipte, en ortada.", "Master Nuri mended the crack with gold. Grim Eye was the hundredth bead all along!"],
	"r10_kem": ["Artık acımıyor… Teşekkür ederim.", "It doesn't hurt any more… Thank you."],
	"r10_win": ["İstanbul biraz daha parladı. Martılar simit istedi.", "Istanbul shines a little brighter. The seagulls want a snack."],

	# Kedinin bolum basinda soyledikleri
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
	"tip_11": ["Mermerin yanında eşleştir, kırılsın. Üstündeki surat mı? Kem Göz, tabii.", "Match next to marble to break it. The face on it? Grim Eye, of course."],
	"tip_12": ["Altın çerçeveli mermer iki kat sağlam. Önce çatlar, sonra kırılır.", "Gold-framed marble is twice as tough. First it cracks, then it breaks."],
	"tip_13": ["Çubuk ve kor da mermer kırar. Ben kırmam, tırnaklarım yeni törpülendi.", "Rods and embers break marble too. I don't. I just had my claws done."],
	"tip_14": ["Müzede 'dokunmayın' yazar. Bunlar sahte, dokun dokun.", "Museums say do not touch. These are fakes. Touch away."],
	"tip_15": ["Heykel dikmiş, külünü süpürmemiş. İkisini birden toplayalım.", "He put up statues and never swept the ash. Let's clear both."],
	"tip_16": ["Burası büyük tiyatro. Güçleri birleştir, gösteri başlasın!", "This is the great theatre. Combine your powers and start the show!"],
	"tip_17": ["Kem Göz kendine taht yapmış. Önce kenarları aç, sonra ortası kolay.", "Grim Eye built himself a throne. Open the sides first, then the middle is easy."],
	"tip_18": ["Eski hamam. Sıcak, sakin, güzel. Beş dakika uyusam?", "The old baths. Warm, quiet, lovely. Can I nap for five minutes?"],
	"tip_19": ["Kütüphanenin kapısını mermerle kapatmış. İçeride kedi hikâyesi varsa okurum.", "He blocked the library door with marble. If there's a cat story in there, I'll read it."],
	"tip_20": ["En büyük heykel bu. Burnu da kocaman. Kem Göz'ün burnu yok ki!", "This is the biggest statue. Huge nose too. But Grim Eye has no nose!"],
	"tip_21": ["Kireç yayılır! Her hamlede birinin yanında eşleştir, yoksa çoğalır.", "Limescale spreads! Match next to it every move or it grows."],
	"tip_22": ["Kireç temizlediğin hamlede yayılmaz. Acele et ama bana su sıçratma.", "It won't spread on a move that clears some. Hurry, but don't splash me."],
	"tip_23": ["Kem Göz havuza girdi, çıkamıyor. Biz işimize bakalım.", "Grim Eye got in the pool and can't get out. Back to work."],
	"tip_24": ["Havuzun dibi küllü. Kim getirdi diye sorma, utanıyor.", "There is ash at the bottom of the pool. Don't ask who brought it. He's shy."],
	"tip_25": ["Mermerle kireç kuzenmiş. İnatları aynı.", "Marble and limescale are cousins. Equally stubborn."],
	"tip_26": ["Kireç çok ama güçlerin de var. Korla başla, su ısınsın.", "Lots of lime, but you have powers. Start with the ember and warm the water."],
	"tip_27": ["Dört köşeden geliyor! Birini tamamen bitir, sonra ötekine geç.", "It's coming from four corners! Finish one completely, then go for the next."],
	"tip_28": ["Teraslar bembeyaz. Ben de beyaz olsam kimse beni bulamazdı.", "The terraces are pure white. If I were white, nobody would ever find me."],
	"tip_29": ["Kireç mermerin arkasına saklanmış. Önce duvarı kır.", "The lime is hiding behind marble. Break the wall first."],
	"tip_30": ["Kem Göz tepeden tırnağa kireç tuttu. Eski çaydanlığa benzedi.", "Grim Eye is covered in lime from top to bottom. He looks like an old kettle."],
	"tip_31": ["Balonun üstündeki boncukları patlat. Balon yükselir, tepeden uçar.", "Pop the beads above a balloon. It rises and flies off the top."],
	"tip_32": ["Bu balonlar patlamaz, merak etme. Denedim.", "These balloons don't pop, don't worry. I tried."],
	"tip_33": ["Dikey çubuk balona asansör olur.", "A vertical rod is a lift for balloons."],
	"tip_34": ["Peri bacalarına kül konmuş. Periler sıra kimde diye tartışıyor.", "There's ash on the fairy chimneys. The fairies are arguing over whose turn it is."],
	"tip_35": ["Balonların yolunda mermer var. Yolu aç, trafik sıkışmasın.", "Marble is blocking the balloons. Clear the way before there's a traffic jam."],
	"tip_36": ["Üç balon, iki güç. Hesabı sen yap, ben kediyim.", "Three balloons, two powers. You do the maths. I'm a cat."],
	"tip_37": ["Balonlar en dipte. Sabır, sabır… sonra hop!", "The balloons are right at the bottom. Patience, patience… then up!"],
	"tip_38": ["Rüzgâr bugün bizden yana. Manzaranın tadını çıkar.", "The wind is on our side today. Enjoy the view."],
	"tip_39": ["Balonlar ağırlaşsın diye araya kireç koymuş. Aklınca.", "He put lime in between to weigh the balloons down. So he thinks."],
	"tip_40": ["Son balonlar! Kem Göz de birinde. Tırnağımla küçük bir işim var.", "The last balloons! Grim Eye is in one of them. My claw has a small job to do."],
	"tip_41": ["Toprağın altında dev taş başlar var. Üstünde eşleştir, kaz!", "There are giant stone heads under the soil. Match on top of it to dig!"],
	"tip_42": ["Bir baş dört kare kaplar. Köşesini bulduysan gerisi yakında.", "One head covers four squares. Find a corner and the rest is close."],
	"tip_43": ["Koyu toprak iki kat. Kürek getiren var mı?", "Dark soil is double. Did anyone bring a shovel?"],
	"tip_44": ["Burada kış uzun sürer. Taşlar üşümez, ben üşürüm.", "Winter is long up here. Stones don't feel the cold. I do."],
	"tip_45": ["Mermerin yanını da kaz. Arkeoloji sabır işi, ben gözcüyüm.", "Dig around the marble too. Archaeology takes patience. I'm the lookout."],
	"tip_46": ["Korla kazmak kitapta yazmaz ama hızlıdır.", "The books don't mention digging with embers, but it's quick."],
	"tip_47": ["Üç baş var, biri göz kırptı. Taş göz kırpmaz!", "Three heads, and one of them winked. Stones don't wink!"],
	"tip_48": ["Güneş doğuyor. Herkes bunu görmeye gelir, ben kahvaltıya geldim.", "The sun is rising. Everyone comes to see it. I came for breakfast."],
	"tip_49": ["Kireç başlara da bulaşmış. Cilt bakımı sanıyorlar.", "The lime got on the heads too. They think it's a face mask."],
	"tip_50": ["Kem Göz taşların arasında saklanıyor. Turistler çoktan fotoğrafını çekti.", "Grim Eye is hiding among the stones. The tourists already took his photo."],
	"tip_51": ["Gümüş kafesteki boncuk kaymaz. Onu bir üçlüye kat, kafes açılsın.", "A bead in a silver cage won't move. Include it in a match to open the cage."],
	"tip_52": ["Güçler de kafes açar. Anahtara gerek yok.", "Powers open cages too. No key needed."],
	"tip_53": ["Koyu kafes iki kat gümüş. Usta epey uğraşmış.", "Dark cages are double silver. The master worked hard on those."],
	"tip_54": ["Dar sokaklar, uzun merdivenler. Siz yürüyün, ben damdan gelirim.", "Narrow streets, long stairs. You walk. I'll take the rooftops."],
	"tip_55": ["Kafeslerin altı küllü. Bir eşleşme ikisini de halleder.", "There's ash under the cages. One match can deal with both."],
	"tip_56": ["Telkâri ustası bize iki güç verdi. Bahşiş bile istemedi.", "The silversmith gave us two powers. He didn't even ask for a tip."],
	"tip_57": ["Kafesler duvar olmuş. Ortadan bir kapı aç.", "The cages have made a wall. Open a door in the middle."],
	"tip_58": ["Buranın güvercinleri takla atar. Bölüm de onlar kadar rahat.", "The pigeons here do somersaults. This level is just as easygoing."],
	"tip_59": ["Balonlar kafeslerin altında kalmış. Önce kilitleri aç.", "The balloons are stuck under the cages. Open the locks first."],
	"tip_60": ["Kem Göz anahtarı içeride unutmuş. Kendisi de içeride. Gülmüyorum.", "Grim Eye left the key inside. He's inside too. I'm not laughing."],
	"tip_61": ["Kuzenlerim! Yanlarında eşleştir, gelsinler. Her hamlede başka yere zıplarlar.", "My cousins! Match next to them to catch them. They jump somewhere new every move."],
	"tip_62": ["Bir gözü mavi, bir gözü kehribar. Evet, kıskanıyorum.", "One blue eye, one amber eye. Yes, I'm jealous."],
	"tip_63": ["Kovalarsan kaçar. Büyük eşleştir, kendiliğinden yakalanır.", "If you chase them, they run. Make big matches and they'll be right there."],
	"tip_64": ["Küle basıp her yere pati izi yapmışlar. Bana bakma.", "They walked through ash and left paw prints everywhere. Don't look at me."],
	"tip_65": ["Mermer çok, saklanacak yer çok. Kediler için cennet.", "Lots of marble, lots of hiding places. Cat heaven."],
	"tip_66": ["Güçlerini kullan ama yumuşak ol. Onlar aileden.", "Use your powers, but be gentle. They're family."],
	"tip_67": ["Dört kuzen birden! Bayramda bile bu kadar kalabalık olmayız.", "Four cousins at once! Even holidays aren't this crowded."],
	"tip_68": ["Yüzen kedi gördün mü? Kuzenlerim gölde yüzer. Ben kıyıdan bakarım.", "Ever seen a cat swim? My cousins swim in the lake. I watch from the shore."],
	"tip_69": ["Kafesler boncuklar için. Kediyi kimse kafese koyamaz.", "The cages are for the beads. Nobody puts a cat in a cage."],
	"tip_70": ["Kem Göz hapşırmaya başladı. Her hapşırıkta renk saçıyor. Devam!", "Grim Eye has started sneezing. Every sneeze spills colour. Keep going!"],
	"tip_71": ["Sisin altında boncuk var. Yanında eşleştir, sis dağılsın.", "There are beads under the fog. Match next to it to clear it."],
	"tip_72": ["Sisteki boncuk kaymaz ama eşleşebilir. Şansına güven.", "Beads in the fog won't slide, but they can still match. Trust your luck."],
	"tip_73": ["Cam çubuk sisi rüzgâr gibi süpürür.", "A glass rod sweeps the fog away like the wind."],
	"tip_74": ["Çay içer misin? Sis dağılana kadar demlenir.", "Tea? It will be ready by the time the fog lifts."],
	"tip_75": ["Sisin altında kül var. Görmedim, kokusunu aldım.", "There's ash under the fog. I didn't see it. I smelled it."],
	"tip_76": ["Dere coşmuş. Güçlerin de coşsun!", "The river is wild today. Let your powers run wild too!"],
	"tip_77": ["Her yer sis. Patimi göremiyorum. Patim nerede?", "Fog everywhere. I can't see my paw. Where is my paw?"],
	"tip_78": ["Horon başladı. Üçlüleri yap, ritmi kaçırma.", "The horon dance has started. Match in threes and keep the beat."],
	"tip_79": ["Sisin içinden miyav sesi geldi. Kuzen, sen misin?", "I heard a meow in the fog. Cousin, is that you?"],
	"tip_80": ["Biri bize yol sordu. Sesi aynı Kem Göz.", "Somebody just asked us for directions. He sounded exactly like Grim Eye."],
	"tip_81": ["Anahtarın yanında eşleştir, sandık açılsın. İçinden güç çıkar.", "Match next to a key to open a chest. There's a power inside."],
	"tip_82": ["Her anahtar bir sandık açar. Hangisini? Sürpriz.", "Every key opens one chest. Which one? Surprise."],
	"tip_83": ["Sandık çekiçle de açılır. Ama hiç zarif olmaz.", "A hammer opens chests too. It just isn't elegant."],
	"tip_84": ["Eski konakların merdivenleri gıcırdar. Ben çıkınca gıcırdamaz.", "Stairs creak in these old mansions. They don't creak for me."],
	"tip_85": ["Anahtarı mermerin arkasına koymuş. Bu evi kim döşemiş?", "He put the keys behind marble. Who decorated this house?"],
	"tip_86": ["Sandıktan çıkan gücü yanındaki güçle birleştir, şenlik olsun.", "Combine the power from a chest with the one next to it. Party time."],
	"tip_87": ["Dört sandık, dört anahtar. Birini ben yutmadım, yemin ederim.", "Four chests, four keys. I did not swallow one. I swear."],
	"tip_88": ["Lokum kokusu geliyor. Önce bölüm, sonra lokum. Ya da tersi.", "I smell Turkish delight. Level first, sweets later. Or the other way round."],
	"tip_89": ["Anahtarlar siste kaybolmuş. Önce sisi dağıt.", "The keys are lost in the fog. Clear the fog first."],
	"tip_90": ["Sandıklardan biri hapşırdı. Kem Göz'ü bulduk galiba.", "One of the chests just sneezed. I think we found Grim Eye."],
	"tip_91": ["İşte Kem Göz! Yanında eşleştir, gücü azalsın. Üç hamlede bir renk soldurur.", "There he is! Match next to him to weaken him. Every third move he fades some beads."],
	"tip_92": ["Soluk boncuk eşleşmez. Yanında eşleştir, rengi geri gelsin.", "Faded beads won't match. Match next to them to bring the colour back."],
	"tip_93": ["Kem Göz'ün üstündeki sayıya bak. Bir olunca yine renk çalacak.", "Watch the number on Grim Eye. At one, he's about to steal colour again."],
	"tip_94": ["Vapur geldi. Martılar simidimi istiyor. Vermem.", "The ferry is here. The seagulls want my simit. No chance."],
	"tip_95": ["Efes'teki heykellerini de getirmiş. Ne özgüven!", "He even brought his statues from Ephesus. What confidence!"],
	"tip_96": ["Güçleri doğrudan Kem Göz'e gönder. Gıdıklanıyor.", "Send your powers straight at Grim Eye. He's ticklish."],
	"tip_97": ["Sisin arkasından renk çalıyor. Ayıp denen bir şey var!", "He's stealing colours from behind the fog. Some people have no manners!"],
	"tip_98": ["Kapalıçarşı'da kaybolduk. Olsun, bana tasma aldık.", "We got lost in the Grand Bazaar. Never mind, I got a new collar."],
	"tip_99": ["Bundan sonra tek boncuk kalıyor. Gözüme toz kaçtı, ağlamıyorum.", "Only one bead left after this. There's something in my eye. I'm not crying."],
	"tip_100": ["Yüzüncü boncuk! Kem Göz neden hep kızgın, anladım. Çatlağı acıyor.", "The hundredth bead! I see why Grim Eye is always angry. His crack hurts."],
}
