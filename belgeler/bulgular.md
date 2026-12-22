# Erken çevrim verileriyle hücre ömrü tahmini
## Bulgular ve tartışma taslağı

[Severson ve arkadaşlarının (2019)](https://doi.org/10.1038/s41560-019-0356-8) laboratuvar hücreleri için [Attia ve arkadaşlarının işlediği deşarj eğrileri](https://github.com/petermattia/revisit-severson-et-al) kullanıldı. Hedef, hücrenin toplam çevrim ömrüdür. Modellerin girdileri 2–50. çevrimlerle sınırlandırıldı. Eğitim grubunda 41, test gruplarında sırasıyla 43 ve 40 hücre vardı. Her başlangıç için ayrı hesaplanan ortalama mutlak hata (MAE), beş başlangıç üzerinden ortalandı.

| Model | Test 1 MAE (çevrim) | Test 2 MAE (çevrim) |
|---|---:|---:|
| V1 · Uç eğrilerin farkı, 8 tanh | 154,36 | 424,81 |
| V1 · Üçer çevrim ortalaması, 8 tanh | 123,66 | 376,74 |
| V2 · Eğim, 8 tanh | 111,76 | 185,57 |
| V3 · Eğim, 16 tanh | 110,79 | 187,81 |
| V4 · Eğim, 16 tanh, RMSprop ve dropout | 116,34 | 191,84 |

### Deşarj eğrilerinin temsil biçimi

V2'de her gerilim noktası için kapasitenin çevrim numarasına göre doğrusal eğimi hesaplandı. Eğimin 48 ile çarpılmasıyla elde edilen değişim vektöründen log varyans, minimum, ortalama ve maksimum çıkarıldı. Ağ yapısı ve girdi sayısı sabit tutuldu. Uç eğrilerin farkına kıyasla MAE ilk grupta 42,60, ikinci grupta 239,24 çevrim azaldı.

Üçer çevrim ortalaması kullanan modele göre V2'nin MAE farkı ilk grupta −11,91 çevrim (%95 eşleştirilmiş bootstrap aralığı −41,29 ile 13,99), ikinci grupta −191,16 çevrimdi (−218,65 ile −163,61). İlk gruptaki aralık sıfırı içerdi. Aralıklar 10.000 hücre örneklemesine dayanır. Eğitim verisinin yeniden örneklenmesinden kaynaklanabilecek değişkenliği içermez. Çoklu karşılaştırma düzeltmesi uygulanmadı.

### Eğitim ayarlarının seçimi

V4'te 24 ayarın 150, 300 ve 500. epoch sonuçları değerlendirildi. Eğitim grubunun tamamındaki üç katlı iç doğrulama, RMSprop, 0,02 öğrenme oranı, 0,15 dropout, sıfır L2 ve 500 epoch seçti. Seçilen ayarın iç doğrulama MAE değeri 130,94 çevrimdi. Beş dış katın her birinde seçim baştan yapıldığında 41 hücre üzerinden hesaplanan MAE 184,14 çevrim oldu. Dış kat ortalamaları 94,60 ile 300,31 çevrim arasında değişti. Bu dağılım, hata tahmininin örneklem bileşimine duyarlı olduğunu düşündürmektedir.

V4'ün test gruplarındaki R² değerleri 0,798 ve −0,078 idi. İkinci grupta karesel hata, grubun gerçek ortalamasını kullanan sabit tahminin hatasını aştı. V4 her iki grupta da V2'den daha yüksek MAE verdi. V4'te güncelleme sıklığı ve eğitim uygulaması da değiştiği için fark yalnızca optimizasyon algoritmasına atfedilemez.

### Tekrarlanabilirlik ve kapsam

Colab ve yerel V4 çalıştırmaları aynı ayarı seçti. 415 test tahmini ve özet test metrikleri iki ondalık basamakta eşleşti. 72 aday arasında en büyük iç doğrulama MAE farkı 0,208 çevrimdi. İki adayın sırası değişti.

Test grupları geliştirme sürecinde tekrar incelendi. Dış katlar yalnızca V4 ayar seçimini değerlendirir. Özellik ve mimari seçiminin tamamı için bağımsız doğrulama sağlamaz. Bulgular keşifseldir. Araç paketlerine ve saha koşullarına genelleme, farklı hücrelerde önceden belirlenmiş bir değerlendirme gerektirir.
