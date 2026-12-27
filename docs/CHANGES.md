# Bu branch'te ne değişti (iyilestirme)

Başlangıç noktası: `5f065c6`. Sayılar test seti doğruluğudur (aynı track bazlı ayrım).

| Yöntem | Önce | Şimdi | Resmî GTSRB test seti |
|---|---|---|---|
| KNN | 46.6 | 83.9 | 81.3 |
| Mahalanobis | 43.3 | 86.4 | 80.4 |
| SVM | 24.9 | 60.1 | 58.5 |
| Naive Bayes | 21.2 | 45.0 | 43.1 |
| CNN | 87.3 | **95.7** | **95.3** |

CNN görüntünün tamamını, diğerleri seçilen 13 bölge ortalamasını kullanıyor. Kenar yönü + LDA özellikleri bir önceki commit'te (`3a637eb`) vardı, ödev istemediği için çıkarıldı.

## Pseudocode'a göre düzeltilenler

- **Task 1:** Çözünürlük 32x32'de kesiliyordu ve eğri düzleşmeden 16x16 seçiliyordu. Artık orijinal boyuta kadar çıkıyor, görüntüler hiç büyütülmüyor, plato toleransı açık (0.1 bit). Seçilen: 32x32. Pseudocode'daki "tanıma başarısı korunuyor mu" kontrolü eklendi. Seçilen boyuttaki görüntüler `processed_images.mat` olarak kaydediliyor.
- **Task 2:** Eski kural 256 seviye seçiyordu, yani hiç kuantalama yapılmıyordu. Artık her görüntü için histogram, dolu bin sayısı ve entropi hesaplanıyor; 256 seviye kadar iyi tanıyan en küçük sayı seçiliyor (32). Önce her görüntünün kullandığı parlaklık aralığı 0-255'e yayılıyor, yoksa karanlık tabelalar 3-4 tona düşüyor.
- **Task 5:** Forward selection hedefi geçer geçmez duruyordu. Artık tepeyi geçene kadar arıyor, sonra tepeye bir standart hata kadar yakın en küçük küme seçiliyor.
- **Task 6, KNN:** Ödevin istediği sıralama mekanizması geri geldi (k-means grupları + merkeze uzaklık sırası). Sonuç kaba kuvvetle birebir aynı, mesafelerin beşte biri hesaplanıyor.
- **Task 7:** Tek görüntülük gruplar ayrı raporlanıyor, çünkü büyük Q'da oranı yapay olarak %100'e çıkarıyorlar. Çakışan tabelalar resimle gösteriliyor.
- **Task 8:** 8x8 grid ve gerekli doğruluk (`requiredAccuracy`) eklendi. Hiçbir grid hedefe ulaşmadığı için en iyisi, 8x8 seçiliyor. Daha ince grid'ler denendi: 10x10 doğruluğu 4.7 puan artırıyor ama 13 yerine 19 özellik istiyor.
- **Task 9:** Arayüzde giriş kontrolü, CNN önerisi, bütün grafikler ve "Random test image" var. `results` klasörü yoksa oluşturuluyor.
- **Task 10:** Uçtan uca entegrasyon testi, `report.html`, resmî test seti kontrolü.
- Klasör yapısı pseudocode'daki gibi: `src/interfaces/` ve `docs/` eklendi.

## Doğruluğu artıran diğer değişiklikler

- Kenar payı kesiliyor: `max(5, boyut/12)`. `Train.csv`'deki resmî çerçeveyle görüntülerin %99.9'unda en fazla 1 piksel fark var.
- SVM: momentum. Mahalanobis: daha geniş `reg` aralığı.
- CNN: 32x32 giriş, iki konvolüsyon katmanı, eğitimde rastgele 2 piksel kaydırma, azalan öğrenme hızı.

## Dokunulmayanlar

Track bazlı ayrım (`splitData`), görüntü yükleme (`loadImages`), Naive Bayes ve Mahalanobis hesapları, CNN kayıp fonksiyonu.
