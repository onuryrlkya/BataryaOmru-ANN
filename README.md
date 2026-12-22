# İlk 50 çevrimden batarya ömrü tahmini

**Onur Yerlikaya · OSTİM Teknik Üniversitesi · YZM 503 Yapay Sinir Ağları**

[Final raporu (PDF)](rapor/YZM503_Batarya_Omru.pdf) · [Deneylerin ayrıntıları](belgeler/bulgular.md) · [Sonuç tabloları](sonuclar) · [Grafikler](gorseller)

Bir hücrenin ömrünü tahmin ederken sadece iki deşarj eğrisini karşılaştırmak yeterli mi? Bu çalışmada 2. çevrimden 50. çevrime kadar ölçülen 49 eğrinin tamamını kullanmayı denedim. Her gerilim noktasında kapasitenin değişim eğimini hesapladım. Girdi sayısını ve ağın yapısını sabit tutarak bu değişikliğin etkisini ölçtüm.

![İlk eğitim hücresinde kapasite ölçümleri, iki uç arasındaki fark ve doğrusal eğilim](rapor/kaynak/egim.png)

## Deneyler ve sonuçlar

Tablodaki değerler ortalama mutlak hatayı (MAE) çevrim cinsinden gösteriyor. Daha küçük değer daha iyi. Her satır beş başlangıcın ortalamasıdır.

| Deney | 50. çevrimde kullanılan yöntem | Test 1 · 43 hücre | Test 2 · 40 hücre | Çalıştır |
|---|---|---:|---:|---|
| [V1](sonuclar/v1/ozet.csv) | İki uç, 8 nöron | 154,36 | 424,81 | [Colab](https://colab.research.google.com/github/onuryrlkya/BataryaOmru-ANN/blob/main/notebooks/ANN_v1.ipynb) |
| [V2](sonuclar/v2/ozet.csv) | Eğim, 8 nöron | 111,76 | **185,57** | [Colab](https://colab.research.google.com/github/onuryrlkya/BataryaOmru-ANN/blob/main/notebooks/ANN_v2.ipynb) |
| [V3](sonuclar/v3/ozet.csv) | Eğim, 16 nöron | **110,79** | 187,81 | [Colab](https://colab.research.google.com/github/onuryrlkya/BataryaOmru-ANN/blob/main/notebooks/ANN_v3.ipynb) |
| [V4](sonuclar/v4/ozet.csv) | RMSprop, %15 dropout, 500 epoch | 116,34 | 191,84 | [Colab](https://colab.research.google.com/github/onuryrlkya/BataryaOmru-ANN/blob/main/notebooks/ANN_v4.ipynb) |

**En büyük farkı girdiyi değiştirince gördüm.** V2, V1’e göre hatayı ilk grupta yaklaşık %27,6 ve ikinci grupta %56,3 azalttı. İkinci grupta V2’nin R² değeri yalnızca 0,049 oldu. Uzun ömürlü hücrelerde tahminler düşük kaldı.

![İki test grubunda gerçek ömür ve tahminler](rapor/kaynak/scatter.png)

Hedef laboratuvar hücresinin toplam çevrim ömrüdür. Sonuçlar araç menziline veya bataryanın kalan yılına doğrudan çevrilemez. İki test grubunu geliştirme sırasında tekrar incelediğim için bulgular keşifseldir. V4’te 41 eğitim hücresindeki iç içe çapraz doğrulama yalnızca o aşamadaki ayar seçimini değerlendiriyor. Dış kat MAE değeri 184,14 çevrimdir.

## Nasıl çalıştırılır?

Tablodan bir Colab bağlantısı açıp **Çalışma zamanı → Tümünü çalıştır** seçeneğini kullanın. Dört defter birbirinden bağımsızdır. CPU yeterlidir. İlk çalıştırmada yaklaşık 35 MB veri indirilir. Son hücre sonuçları ZIP olarak hazırlar.

| Klasör | İçerik |
|---|---|
| [notebooks](notebooks) | Eğitim, tahmin, çapraz doğrulama ve grafik kodları |
| [sonuclar](sonuclar) | Colab çıktıları. Her sürümde özetler, tahminler, metrikler ve epoch kayıtları |
| [gorseller](gorseller) | Her deneyin özgün PNG dosyaları |
| [kod](kod) | Rapor grafiklerini üreten ve kayıtlı sonuçları denetleyen Python betikleri |
| [rapor](rapor) | 11 sayfalık PDF, Typst kaynağı, kapak logosu ve rapor görselleri |
| [belgeler](belgeler) | Deneylerin yorumu, bootstrap karşılaştırmaları ve sınırlılıklar |

### Yerel çalışma

Python 3.13 ile kullanılan paket sürümleri [requirements.txt](requirements.txt) dosyasında. Aşağıdaki komutlar depo kökünde çalışır.

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python kod/kontrol.py
python kod/grafikler.py
python -c "import typst; typst.compile('rapor/kaynak/makale.typ', output='rapor/yeniden.pdf')"
```

Grafik betiği rapordaki üç PNG dosyasını yeniden üretir. Raporun aynı görünmesi için Times New Roman gerekir. Defterleri yerelde çalıştırmak için Jupyter veya VS Code içinde bu sanal ortamı seçin. Yeni çıktılar çalışma dizinine yazılır. Paket sürümüne göre küçük sayısal farklar oluşabilir.

## Kaynaklar

- [Severson ve ark. (2019), Nature Energy](https://doi.org/10.1038/s41560-019-0356-8) — hücre verileri ve erken tahmin yaklaşımı.
- [Attia ve ark. (2021), Journal of The Electrochemical Society](https://doi.org/10.1149/1945-7111/ac2704) — özellik çıkarımı ve model karşılaştırmaları.
- [Attia ve ark. veri deposu, sabit sürüm](https://github.com/petermattia/revisit-severson-et-al/tree/3a77c7d513126e921896315038d0f8f2645e440d) — işlenmiş deşarj eğrileri ve etiketler. Defterler arşivi kaynağından indirir.
