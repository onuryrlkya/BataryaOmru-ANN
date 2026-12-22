#set page(paper:"a4",margin:70.87pt,numbering:none)
#set text(font:"Times New Roman",size:11.96pt,lang:"tr")
#let row(y,t)=place(top+center,dy:y - 70.87pt - 7.9pt,t)
#place(top+center,image("ostim.png",width:79.37pt))
#row(172pt,[*OSTİM TEKNİK ÜNİVERSİTESİ*])
#row(190pt,[*FEN BİLİMLERİ ENSTİTÜSÜ*])
#row(208pt,[Yapay Zekâ Mühendisliği Yüksek Lisans Programı])
#row(295pt,[*YZM 503 – Yapay Sinir Ağları*])
#row(313pt,[2026–2027 Güz Dönemi])
#row(400pt,[Dönem Sonu (Final) Ödevi – Araştırma Raporu])
#row(424pt,[*Batarya Ömrü Tahmini*])
#row(442pt,[*Lityum İyon Bataryaların Çevrim Ömrünü*])
#row(460pt,[*İlk 50 Çevrimden Tahmin Etmek*])
#row(548pt,[*Hazırlayan*])
#row(566pt,[Onur YERLİKAYA])
#row(653pt,[*Öğretim Üyesi*])
#row(671pt,[Dr. Öğr. Üyesi NOOSHIN NEMATI TOLAKAN])
#row(758pt,[Ankara, 2026])
#pagebreak()
#set page(numbering:"1",footer-descent:40%)
#set par(justify:true,leading:10.1pt,spacing:16pt)
#set heading(numbering:"1.1")
#show heading.where(level:1):set text(size:17.22pt)
#show heading.where(level:2):set text(size:14.35pt)
#show heading.where(level:1):set block(above:34pt,below:24pt)
#show heading.where(level:2):set block(above:28pt,below:22pt)
#let bas(t)=block(above:36pt,below:24pt)[#text(size:14.35pt,weight:"bold")[#t]]
#let tab(title,n,..a)=block(breakable:false,above:18pt,below:18pt)[#set text(size:10.91pt)
#set par(justify:false)
#align(center)[#text(size:11.96pt)[#title]
#v(-3pt)
#align(center,table(columns:n,align:(i,j)=>if i==0 {left} else {right},inset:(x:6pt,y:3pt),stroke:none,table.hline(stroke:0.6pt),..a.pos(),table.hline(stroke:0.6pt)))]]
#let fig(f,t)=block(breakable:false,above:15pt,below:15pt)[#align(center)[#image(f,width:96%)
#text(size:11pt)[#t]]]
#align(center)[#text(size:17.22pt,weight:"bold")[Lityum iyon bataryaların çevrim ömrünü \ ilk 50 çevrimden tahmin etmek]
#v(0pt)
#text(size:14.35pt)[Yapay sinir ağlarında eğim tabanlı özellik çıkarımının incelenmesi]]
#bas[Öz]
Bir bataryanın kaç çevrim dayanacağını tahmin etmek için ilk 50 çevrimde hangi bilgilere bakmam gerekir? Bu çalışmada önce Severson ve arkadaşlarının kullandığı deşarj eğrileri arasındaki farkı ele aldım. Attia ve arkadaşlarının paylaştığı verilerle küçük bir yapay sinir ağı eğittim. Daha sonra ilk ve son eğriyi karşılaştırmak yerine aradaki ölçümleri de kullanarak kapasitenin değişim eğimini hesapladım.

Aynı ağla yaptığım denemede ortalama mutlak hata birinci test grubunda 154,36 çevrimden 111,76 çevrime, ikinci grupta ise 424,81 çevrimden 185,57 çevrime düştü. Nöron sayısını artırdığımda bu kadar belirgin bir fark görmedim. İkinci grupta uzun ömürlü hücrelerin ömrünü hâlâ olduğundan kısa tahmin ettiğim için sonuçları iki grup için ayrı değerlendirdim.

*Anahtar kelimeler:* Yapay sinir ağları, batarya ömrü, çevrim, özellik çıkarımı.
#bas[Abstract]
I studied how to predict the cycle life of lithium-ion cells using measurements up to cycle 50. Using the discharge curves shared by Attia and colleagues, I compared the difference between two curves with a linear trend estimated from cycles 2 to 50. I kept the neural network architecture fixed. Mean absolute error fell from 154.36 to 111.76 cycles on the first test set and from 424.81 to 185.57 cycles on the second. Increasing the network width produced smaller changes. The model still underestimated the lifetime of long-lived cells in the second group. Both test sets were examined during development, so these results are exploratory.

*Keywords:* Artificial neural networks, battery cycle life, feature extraction.

= Giriş
Elektrikli araçlarla ilgili bu konuyu seçerken aklıma ilk gelen soru, ikinci el bir araç alırken bataryanın ne kadar daha dayanacağını nasıl anlayabileceğimizdi. Veri setini incelediğimde elimdeki ölçümlerle bu sorunun ancak bir bölümünü ele alabileceğimi gördüm. Çünkü elimde araçların kilometre bilgisi ya da sürüş geçmişi yoktu. Laboratuvarda şarj ve deşarj edilen tek tek hücrelerin ölçümleri vardı.

Bu yüzden problemi biraz daralttım. İlk 50 çevrimi gözlemlediğim bir hücrenin ömrü boyunca toplam kaç çevrim yapacağını tahmin etmeye çalıştım. Örneğin 50. çevrimde modelin çıktısı 900 ise bu, hücrenin toplam 900 çevrim dayanacağı tahminidir. Kalan ömür hesabı yapmak isteseydim bu sayıdan 50’yi çıkarmam gerekirdi.

= Literatür taraması
== Severson ve arkadaşları (2019)
Severson ve arkadaşları farklı hızlı şarj koşullarında 124 hücreyi incelemiş. Elastic Net regresyonunu kullanan araştırmacılar, kapasitedeki düşüş henüz belirgin değilken deşarj eğrisinin şeklinin nasıl değiştiğine bakmış. Kullandıkları özelliklerden biri, 100. ve 10. çevrimlerde aynı gerilim noktalarına karşılık gelen kapasite değerlerinin farkının varyansı. İlk 100 çevrimle yaptıkları ömür tahmininde yüzde 9,1 test hatası raporlamışlar [1].

Bu çalışmada özellikle iki eğrinin farkını alma fikrinden yararlandım. İlk denememde gözlem süresini 50 çevrimle sınırladım ve dört özelliği yapay sinir ağına verdim. Dolayısıyla aşağıdaki tablolarda V1 olarak geçen sonuçlar benim kurduğum başlangıç modeline ait. Makaledeki yüzde 9,1 ile kendi sonuçlarımı doğrudan karşılaştırmadım.

== Attia ve arkadaşları (2021)
Attia ve arkadaşları, farklı çevrimlere ait kapasite eğrilerini bir matris içinde gösterip bu matristen çeşitli özellikler çıkarmışlar [2]. Az sayıda hücreyle çalışırken iyi seçilmiş özellikleri kullanan basit modellerin de daha karmaşık modellerle benzer sonuçlar verebildiğini göstermişler. Ayrıca tek bir çevrimdeki ölçümün etkisini azaltmak için komşu çevrimlerin ortalamasını almayı denemişler.

Bu çalışmanın veri dosyalarını ve hücre gruplarını kullandım [6]. Başlangıçta ve sonda üçer çevrimin ortalamasını aldığım deneyi de buradan yola çıkarak ekledim.

== Zhang ve arkadaşları (2024) – BatteryML
BatteryML çalışmasında araştırmacılar farklı batarya veri setlerini ortak bir düzende işlemiş ve aynı tahmin görevinde birden fazla modeli karşılaştırmışlar [3]. Örneğin makaledeki MATR1 ve MATR2 gruplarında LSTM’nin tahmin hatası MLP’den düşük çıkmış. SNL grubunda ise bu iki modelin sıralaması değişmiş. Yani model seçerken hangi hücrelerde deneme yapıldığının da sonuç üzerinde etkisi var.

Ben de ağları karşılaştırırken iki test grubunun sonuçlarını ayrı tuttum. V3’te aynı girdilerle altı farklı ağ eğittim. BatteryML’deki LSTM deneyini kendi çalışmamda tekrarlamadım.

== Zhang ve arkadaşları (2025) – BatLiNet
BatLiNet çalışmasında bir hücrenin kendi ölçümlerinden ömrünü tahmin etmenin yanında, iki hücrenin ömürleri arasındaki farkı öğrenen bir ağ da kullanılmış [4]. Araştırmacılar bu iki yaklaşımı birleştirdiklerinde farklı yaşlanma koşullarında daha tutarlı tahminler elde etmişler. Ayrıca az sayıda örneğin bulunduğu farklı batarya kimyalarında öğrenilen bilgiyi aktarmayı denemişler.

Burada benim için önemli olan, hücreler arasındaki farkın modele nasıl verildiğiydi. Benim hesabımda bir hücreyi kendi geçmişiyle karşılaştırdım. Özellikle ikinci test grubunda uzun ömürlü hücreleri incelerken bu ayrım dikkatimi çekti.

== Zou, Zhang ve Lv (2026)
Araştırmacılar erken çevrimlerden tahmin yapan bir modelin çıktısını, geçmişte benzer ölçümler veren hücrelerden elde ettikleri tahminle birleştirmişler [5]. Severson veri setinde hücreleri 20 kez farklı gruplara ayırarak yöntemi sınamışlar. Sadece denetimli modeli kullandıkları duruma göre ortalama mutlak hata, 10 çevrimde 10,08 ve 20 çevrimde 11,90 çevrim azalmış. 50 ve 100 çevrimde ise benzer bir iyileşme için yeterli kanıt bulamamışlar.

Bu sonuç, gözlem süresini değiştirince aynı yöntemin katkısının da değişebileceğini gösteriyor. Benim çalışmamda da ilk denemeyi 20, 50 ve 100 çevrimle yaptım. Eğim yöntemini ise yalnızca 50. çevrimde sınadım.

== Kendi çalışmamda neyi değiştirdim?
Severson ve arkadaşlarının iki eğri arasındaki fark hesabını ve Attia ve arkadaşlarının yerel ortalama yaklaşımını karşılaştırma için kullandım. Benim denediğim değişiklik, 2. çevrimden 50. çevrime kadar aynı gerilim noktasındaki bütün ölçümlerden bir eğim elde etmekti. Böylece giriş sayısını ve ağın yapısını sabit tutup değişimi hesaplama biçiminin tahmine katkısını inceleyebildim.

= Yöntem
== Veri seti ve hedef değer
Veri setinde lityum demir fosfat ve grafit elektrotlu hücreler bulunuyor. Ömür sonu için nominal kapasitenin yüzde 80’i esas alınmış [1]. Kodda hücrelerin toplam çevrim ömürlerini hazır etiketlerden okudum. Bu etiketleri giriş olarak kullanmadım.
#tab([Tablo 1: Kullandığım hücre grupları],3,[Grup],[Hücre sayısı],[Kullanım amacı],table.hline(),[Eğitim],[41],[Ağı eğitme ve ayar seçimi],[Test 1],[43],[İlk test grubu],[Test 2],[40],[İkinci test grubu])
Her hücrenin dosyasında 1.000 gerilim noktası ve 99 çevrim sütunu var. İlk sütun 2. çevrime ait. Bu sebeple ilk 50 çevrim derken aslında 2. çevrimden 50. çevrime kadar olan 49 ölçümü kullandım. Bir hücrenin bütün ölçümlerini aynı grupta tuttum. Aksi durumda ağın daha önce gördüğü bir hücre üzerinde test yapmış olacaktım.

== Veri ön işleme
Girdileri eğitim grubunun ortalamasına ve standart sapmasına göre ölçekledim. Çevrim ömrünün doğal logaritmasını alıp onu da standartlaştırdım. Ağın çıktısına ters dönüşüm uyguladım. Böylece yaptığım hatayı tekrar çevrim cinsinden görebildim.

== İlk kurduğum yapay sinir ağı
Başlangıç için çok katmanlı algılayıcı (MLP) kullandım. Girişte dört değer, gizli katmanda sekiz tanh nöronu ve çıkışta tek bir doğrusal nöron vardı. Ağırlık ve bias değerlerini saydığımda toplam $4 times 8 + 8 + 8 times 1 + 1 = 49$ eğitilebilir parametre elde ettim.

#align(center)[*4 giriş* $arrow.r$ *8 nöron (tanh)* $arrow.r$ *1 çıkış* $arrow.r$ *Çevrim ömrü*]

== Hatayı nasıl ölçtüm?
En çok ortalama mutlak hataya (MAE) baktım. Örneğin gerçek ömür 800, tahmin 720 çevrimse bu hücrenin mutlak hatası 80 çevrimdir.

$ "MAE" = 1/n sum_(i=1)^n abs(y_i - hat(y)_i) $

Büyük hataların etkisini görmek için RMSE, hatayı gerçek ömre oranlamak için MAPE, grubun ortalamasına göre tahminin durumunu görmek için de $R^2$ değerini hesapladım.

== İki ölçüm arasındaki farktan eğime geçiş
İlk denemede her gerilim noktasında 50. çevrimdeki kapasiteden 2. çevrimdeki kapasiteyi çıkardım. Burada aklıma takılan konu, bu iki ölçümden birinin diğerlerine göre yüksek ya da düşük olmasıydı. Böyle bir durumda aradaki 47 ölçümün nasıl değiştiğini hiç dikkate almamış oluyordum.
#fig("egim.png",[Şekil 1: Eğitim grubundaki ilk hücrenin 501. gerilim noktasında aldığım kapasite değerleri. Kesikli çizgi sadece iki uç ölçümü birleştiriyor.])
İkinci denemede 2–4 ve 48–50. çevrimlerin ortalamalarını alıp farklarını hesapladım. Daha sonra bütün ölçümlere bir doğru uydurdum. Şekil 1’de bu işlemi tek bir noktada gösterdim. Hesaplamayı ise her hücre için 1.000 noktada ayrı ayrı yaptım.

== Eğim hesabı
Çevrim numarasına $t$, gerilim noktasına $j$, o noktadaki kapasiteye $Q_j(t)$ dedim. 2 ile 50 arasındaki sayıların ortalaması 26 olduğu için eğimi aşağıdaki gibi hesapladım.

$ b_j = (sum_(t=2)^50 (t-26) Q_j(t)) / (sum_(t=2)^50 (t-26)^2), quad D_j = 48 b_j $

Eğimi 48 ile çarptım çünkü 2. ve 50. çevrim arasında 48 adım var. Böylece her bir noktada toplam değişim için bir tahmin elde ettim. Bu 1.000 değerin ortalamasını, en küçüğünü, en büyüğünü ve varyansının onluk logaritmasını giriş olarak kullandım. Sıfırın logaritmasını almamak için varyansa $10^(-12)$ ekledim.

Bu işlemde ağı büyütmedim. Sadece ağa verdiğim dört sayıyı nasıl hesapladığımı değiştirdim. Yöntemin zayıf tarafı, çevrimler arasındaki değişim doğrusal değilse tek bir eğimin bu değişimi tam olarak gösterememesi.

== Deneysel tasarım
Deneyleri Google Colab üzerinde dört ayrı defterde çalıştırdım. İlk üçünde scikit-learn kütüphanesindeki MLPRegressor sınıfını kullandım. Aynı deneyi 42, 123, 456, 789 ve 2026 başlangıç değerleriyle tekrarladım. Sonuç tablolarında bu beş eğitimin hata ortalamalarını verdim.
#tab([Tablo 2: Deneylerin sırası],3,[Deney],[Değiştirdiğim özellik],[Karşılaştırma],table.hline(),[V1],[Gözlem süresi],[20, 50 ve 100 çevrim],[V2],[Girdi hesabı],[Fark, ortalama, aşamalar, eğim],[V3],[Ağ yapısı],[8, 16 ve 8 + 4 nöron],[V4],[Eğitim ayarları],[24 ayar, 3 epoch değeri])
== Epoch ve aktivasyon seçimi
İlk üç deneyde 41 hücreyi beş parçaya ayırdım. Sırayla bir parçayı doğrulama için ayırıp diğer dört parçada eğitim yaptım. Her seferinde ölçekleme değerlerini o anki eğitim grubundan hesapladım. Adam ile öğrenme oranını 0,005, mini grup boyutunu 8, L2 katsayısını 0,01 aldım. En fazla 150 epoch boyunca doğrulama hatasını takip ettim. Ortalama doğrulama hatasının en düşük olduğu epoch sayısını seçtim.
#fig("curve.png",[Şekil 2: V3’te iki ağın eğitim ve doğrulama hataları. Dikey eksenler farklı ölçeklerde.])
ReLU kullandığım iki gizli katmanlı ağda en düşük doğrulama hatası ilk epoch’ta çıktı. Bu durum ilk başta bana garip geldi. Aslında ağın bir epoch’ta yeterince öğrendiği anlamına gelmiyor. Aynı ayarlarla eğitime devam ettiğimde doğrulama hatası daha aşağıya inmedi.

== Son deneyde yaptığım değişiklik
V4’te NumPy ile ileri ve geri yayılım hesaplarını yaptım. Her epoch’ta bütün eğitim grubunu bir kerede kullandım. Dolayısıyla bu deneyde 500 epoch ile V3’teki 150 epoch’u karşılaştırırken ağırlıkların kaç defa güncellendiğini de hesaba katmak gerekiyor.

= Sonuçlar
== İlk denemede gözlem süresi
#tab([Tablo 3: İki uç eğriyi kullanan sekiz nöronlu ağın MAE değerleri],3,[Son çevrim],[Test 1],[Test 2],table.hline(),[20],[218,65],[569,36],[50],[154,36],[424,81],[100],[93,05],[365,54])
İlk modelde 100. çevrime kadar beklediğimde hata azaldı. Yine de ikinci test grubundaki hata oldukça yüksekti. Bu yüzden 50. çevrimi ara bir nokta olarak seçtim ve aynı sürede daha iyi tahmin yapıp yapamayacağıma baktım.

== Girdilerin değiştirilmesi
#tab([Tablo 4: 50. çevrimde farklı yöntemlerin ortalama mutlak hatası],3,[Yöntem],[Test 1],[Test 2],table.hline(),[Elastic Net, iki uç],[137,81],[346,37],[MLP, iki uç],[154,36],[424,81],[MLP, üçer çevrim ortalaması],[123,66],[376,74],[MLP, üç aşama],[111,61],[311,51],[*MLP, eğim*],[*111,76*],[*185,57*])
Üç aşamalı yöntemde başlangıç, orta ve son bölümlerden üçer çevrimin ortalamasını aldım. Ardışık iki farkın her birinden minimum ve log varyans çıkardım. İlk test grubunda bu yöntemin hatası eğim yönteminden sadece 0,15 çevrim daha düşüktü. İkinci grupta ise aradaki fark yaklaşık 126 çevrime çıktı.

İki uç ölçümü kullanan MLP’ye göre eğim yöntemiyle hatayı ilk grupta yaklaşık yüzde 27,6, ikinci grupta yüzde 56,3 azalttım. Bu oranlar kendi başlangıç modelime göre hesapladığım hata azalmalarıdır.
#fig("scatter.png",[Şekil 3: Eğim yönteminde her hücre için beş tahminin ortalaması. Kesikli çizgi gerçek değerle tahminin eşit olduğu noktaları gösteriyor.])

== Ağın genişliği ve derinliği
#tab([Tablo 5: V3’te ağ yapısına göre sonuçlar (MAE, çevrim)],5,[Gizli katman],[Fonksiyon],[Epoch],[Test 1],[Test 2],table.hline(),[8],[tanh],[150],[111,76],[185,57],[16],[tanh],[150],[110,79],[187,81],[8 + 4],[tanh],[150],[109,74],[187,19],[8],[ReLU],[4],[248,76],[378,96],[16],[ReLU],[3],[250,64],[343,62],[8 + 4],[ReLU],[1],[251,47],[441,79])
Doğrulamada 16 nöronlu tanh ağı 143,75 çevrim ile en düşük hatayı verdi. Bu nedenle sonraki deneyde bu ağı kullandım. Test 1’de en düşük değer iki gizli katmanlı ağda çıktı. Test 2’de ise sekiz nöronlu ağ daha iyi sonuç verdi.

== Eğitim ayarlarının karşılaştırılması
Öğrenme oranı olarak 0,005 ve 0,02 değerlerini denedim. Dropout oranını 0 veya 0,15, L2 katsayısını 0 veya 0,01 aldım. Üç güncelleme yöntemiyle toplam 24 ayar oluştu. Her eğitimin 150, 300 ve 500. epoch’taki sonuçlarına baktım. Böylece 72 seçeneği değerlendirdim.
#tab([Tablo 6: Her yöntem için en düşük iç doğrulama MAE değeri],4,[Yöntem],[150 epoch],[300 epoch],[500 epoch],table.hline(),[Adam],[143,05],[134,21],[135,45],[RMSprop],[140,04],[137,16],[130,94],[Tam grup gradyan inişi],[183,83],[172,34],[164,74])
Kodda SGD olarak geçen son yöntemde her adımda tüm eğitim grubunu kullandım. Tabloda her sütunda farklı ayarlar öne çıkabildiği için satırlar tek bir eğitimin gelişimini göstermiyor.

En düşük iç doğrulama hatasını RMSprop ile 500. epoch’ta elde ettim. Öğrenme oranı 0,02, dropout 0,15 ve L2 katsayısı sıfırdı. Bu ayarı seçerken elde ettiğim 130,94 çevrimlik hatanın yeni hücrelerde de aynı çıkıp çıkmayacağını ayrıca kontrol ettim.

Bunun için 41 hücreyi beş dış kata böldüm. Her defasında bir katı ayırdım, kalan hücreler üzerinde üç katlı doğrulamayla ayarları tekrar seçtim. Dışarıda kalan her hücreyi bir kez değerlendirdim. Ortalama hata 184,14 çevrim oldu. Bu değer tek bir ayarın değil, ayar seçimiyle birlikte bütün V4 eğitim sürecinin hatasıdır.

== Tartışma
Dikkatimi en çok çeken sonuç, ağın nöron sayısını iki katına çıkardığımda ilk grupta hatanın sadece bir çevrim kadar azalmasıydı. Oysa sekiz nöronlu ağı koruyup girdiyi değiştirdiğimde aynı grupta yaklaşık 43 çevrimlik bir düşüş elde ettim.
#tab([Tablo 7: Eğim girdisi kullanan modellerin test sonuçları],6,[Model],[Grup],[MAE],[RMSE],[MAPE (\%)],[$R^2$],table.hline(),[V2],[1],[111,76],[162,07],[16,99],[0,828],[V2],[2],[185,57],[296,77],[15,05],[0,049],[V4],[1],[116,34],[175,49],[17,27],[0,798],[V4],[2],[191,84],[316,24],[15,15],[−0,078])
Sadece yüzde hataya baksaydım V2’nin ikinci grupta daha başarılı olduğunu düşünebilirdim. Şekil 3’e baktığımda ise ikinci grupta gerçek ömür 1.935 çevrime kadar çıkarken beş başlangıcın ortalama tahmininin en fazla 1.091 çevrim olduğunu gördüm. Model uzun ömürlü hücrelerde düşük tahminler yapmış. V4’ün ikinci gruptaki negatif $R^2$ değeri de grubun gerçek ortalamasını sabit tahmin olarak kullanmanın karesel hata açısından daha iyi sonuç vereceğini gösteriyor.

#pagebreak()
== İki yöntemin aynı hücrelerde karşılaştırılması
Bir yöntemin hatasını başka bir yöntemle karşılaştırırken aynı hücreleri eşleştirdim. Önce her hücre için beş başlangıcın mutlak hatasını ortaladım. Sonra eğim yönteminin hatasından karşılaştırdığım yöntemin hatasını çıkardım. Eksi değer, eğim yönteminin daha düşük hata verdiğini gösteriyor.
#tab([Tablo 8: MAE farkı ve yüzde 95 bootstrap aralığı (çevrim)],4,[Karşılaştırma],[Grup],[Fark],[Alt ve üst sınır],table.hline(),[Eğim − iki uç],[1],[−42,60],[−87,66 / −4,02],[Eğim − iki uç],[2],[−239,24],[−274,29 / −203,90],[Eğim − ortalama],[1],[−11,91],[−41,29 / 13,99],[Eğim − ortalama],[2],[−191,16],[−218,65 / −163,61])
Her test grubunda hücreleri geri koyarak 10.000 kez örnekledim. İlk grupta üçer çevrim ortalamasına göre farkın aralığı sıfırı içeriyor. Bu nedenle eğimin o grupta ortalama yönteminden kesin olarak daha iyi olduğunu söyleyemiyorum. Bu hesapta eğitim grubunu değiştirmedim ve çoklu karşılaştırma düzeltmesi yapmadım.

== Araştırmanın sınırlılıkları
Eğitimde sadece 41 hücre vardı. V4’te dış katların ortalama hataları 94,60 ile 300,31 çevrim arasında değişti. Ayrıca önceki deneylerde test sonuçlarını gördükten sonra yeni denemelere karar verdim. Bu nedenle son tabloları tamamen yeni verilerde yapılmış bağımsız bir doğrulama olarak değerlendirmiyorum. Bir diğer sınırlılık, V4’te hem güncelleme yönteminin hem de grup boyutunun değişmesi. Sonuçtaki farkı tek başına RMSprop’a bağlayamam.

== Sonuç ve gelecek çalışmalar
Bu çalışmada benim için en yararlı değişiklik, iki eğri arasındaki fark yerine 49 ölçümün eğimini kullanmak oldu. Daha fazla katman eklemenin iki grupta da aynı faydayı sağlamadığını gördüm. Tekrar çalışacak olsam önce 50 çevrimlik yöntemi sabitler, daha önce kullanmadığım bir hücre grubunda denerdim. Özellikle uzun ömürlü hücreler için eğriyi iki zaman aralığına bölüp ayrı eğimler hesaplamanın düşük tahmin sorununu azaltıp azaltmadığını incelerdim.

#pagebreak()
= Referanslar
#let ref(n,t)=block(breakable:false,above:12pt)[#grid(columns:(25pt,1fr),[\[#n\]],t)]
#ref(1)[K. A. Severson ve diğerleri (2019). “Data-driven prediction of battery cycle life before capacity degradation.” _Nature Energy_, 4, 383–391. \
#link("https://doi.org/10.1038/s41560-019-0356-8")[doi.org/10.1038/s41560-019-0356-8]]
#ref(2)[P. M. Attia ve diğerleri (2021). “Statistical Learning for Accurate and Interpretable Battery Lifetime Prediction.” _Journal of The Electrochemical Society_, 168, 090547. \
#link("https://doi.org/10.1149/1945-7111/ac2704")[doi.org/10.1149/1945-7111/ac2704]]

#ref(3)[H. Zhang, X. Gui, S. Zheng, Z. Lu, Y. Li ve J. Bian (2024). “BatteryML: An Open-Source Platform for Machine Learning on Battery Degradation.” _International Conference on Learning Representations (ICLR)_. \
#link("https://proceedings.iclr.cc/paper_files/paper/2024/file/4048c740bec4c682b17c640f584d2762-Paper-Conference.pdf")[ICLR 2024 bildiri metni]]
#ref(4)[H. Zhang ve diğerleri (2025). “Battery lifetime prediction across diverse ageing conditions with inter-cell deep learning.” _Nature Machine Intelligence_, 7, 270–277. \
#link("https://doi.org/10.1038/s42256-024-00972-x")[doi.org/10.1038/s42256-024-00972-x]]
#ref(5)[Y. Zou, Y. Zhang ve K. Lv (2026). “Retrieval-Augmented Degradation Priors for Data-Efficient Early Lithium-Ion Battery Lifetime Prediction.” _Batteries_, 12(8), 284. \
#link("https://doi.org/10.3390/batteries12080284")[doi.org/10.3390/batteries12080284]]
#ref(6)[P. M. Attia. _Revisit Severson et al._ İşlenmiş kapasite eğrileri, çevrim ömrü etiketleri ve veri hazırlama kodu. GitHub, 3a77c7d sürümü. \
#link("https://github.com/petermattia/revisit-severson-et-al/tree/3a77c7d513126e921896315038d0f8f2645e440d")[github.com/petermattia/revisit-severson-et-al]]

