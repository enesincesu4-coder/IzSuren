# IzSuren güç devresi — R3 / tüm komponentler SMD

LM25116 ile 5 V / 7 A hedefli senkron buck güç devresi. Kullanıcının belirttiği maksimum giriş 12,5 V'tur. 7 V minimum giriş ve 40 °C ortam, hesap raporundaki analiz varsayımlarıdır.

**Güncel şema ve BOM, 46 komponentin tamamını SMD olarak içerir. Dirençler ve MLCC kondansatörler 0805 veya daha büyüktür.** PCB yerleşimi, yönlendirme ve fiziksel testler tamamlanmadı; bu sürüm üretim onayı değildir.

## Altium'da açma

`IzSuren-GucDevresi.PrjPcb` dosyasını açın. Şema `BITIRME.SchDoc`, ActiveBOM `IzSuren-GucDevresi.BomDoc` dosyasıdır. Kullanılan 13 footprint, proje içindeki `Libraries/IzSuren_Sourcing.PcbLib` dosyasında bulunur; şemadaki model bağlantıları göreli yoldur. Şema sembolleri SchDoc içinde gömülüdür. Sembolün eski kaynak kütüphanesi adı satın alınacak parçayı belirlemez; güncel seçim `MPN`, `Selected Part`, `Selected Package` ve `Product URL` alanlarıdır.

## SMD tedarik değişiklikleri

| Konum | Seçilen ürün | Paket / özellik | Satıcı |
|---|---|---|---|
| C21, C22 | [Panasonic 25SVPF330M](https://robotistanpro.com/panasonic-25svpf330m) | 330 µF / 25 V, SMD F12, ESR ≤14 mΩ, 5 A ripple | Robotistan Pro |
| C23 | [Panasonic 16SVPF270M](https://robotistanpro.com/panasonic-16svpf270m) | 270 µF / 16 V, SMD E7, ESR ≤22 mΩ, 3,3 A ripple | Robotistan Pro |
| J1, J2 | [DORABO DB2062B-4.0-2P-WT](https://robotistanpro.com/dorabo-db2062b-40-2p-wt) | SMD, 2 kutup, 4 mm, nominal 9 A | Robotistan Pro |

Klemens için devrede 2 adet gerekir; satıcı minimumu ve katı 5'tir. Her kutupta iki fiziksel SMD ped vardır; aynı numaralı iki pedin ikisi de ilgili bakır ağına bağlanır. Kondansatörlerin pozitif pedi 1, negatif pedi 2'dir. Yeni footprintler üretici ölçülerine göre hazırlanmıştır; kütüphanede 3D gövde bulunmaz.

Tedarik **Arkotek + Özdisan + Robotistan Pro** olmak üzere üç mağazada tutuldu. `IzSuren-3-Magaza-Siparis.html` ve `IzSuren-BOM.csv`, 22 ürün grubunu; devrede gerekli adet ile satın alma adedini ayrı gösterir. Linkler ActiveBOM içinde de yer alır. Yeni SMD ürünlerin stok kontrolü 3 Aralık 2026, diğer satırların önceki kontrolü 1 Aralık 2026 tarihindedir. Robotistan Pro stoğu tedarikçi stoğudur; belirtilen teslimat 2–4 haftadır. Sipariş verilmedi.

## Doğrulama ve hesaplar

- Altium native API derlemesi: `COMPILE=True`; uygulamadan 46 şema komponenti ve 13 footprint okundu.
- Şema–BOM parça/paket/URL eşleşmesi, sembol pinleri–footprint ped numaraları ve tüm pedlerin üst bakır katmanda, deliksiz olması kontrol edildi.
- SMD dönüşümünde elektriksel topoloji korundu. R11 şöntü kısa devre edilmez: R11 || (R16 + R17) = 6,667 mΩ. CS/CSG, bankanın ortak uçlarından Kelvin bağlanmalıdır.
- Yeni 22 mΩ çıkış ESR değeriyle ön kontrol döngüsü hesabı yenilendi. Örnek tam yük kaybı yaklaşık 2,21 W, hesap verimi %94,1; bunlar ölçüm sonucu değildir. Kablo/klemens kayıpları hariçtir.

`IzSuren-Guc-Kayip-Hesabi.pdf` ve HTML sürümü hesap varsayımlarını ve PCB test gerekliliklerini açıklar. `Verification-R3/validation.json` ile native kontrol kaydı, denetimin kapsamını gösterir. PCB yerleşimi, yük adımı, giriş aşımı, kısa devre ve termal testler sonraki aşamadır. `PCB1.PcbDoc` mevcut boş taslak olarak tutulur ve projeye bağlı değildir.

## Kütüphane kökeni

aKaReZa kütüphanesinden alınan pasif/diyot/bobin footprintleri ve yeni ped çizimlerinde kullanılan temel kayıtlar GPL-3.0 kapsamındadır. Kaynak ve değişiklik bilgileri `Libraries/SOURCE.txt`, lisans `Libraries/LICENSE-aKaReZa-GPL-3.0.txt` içindedir. U1 ve MOSFETlerin mevcut projeden gelen üretici footprintleri korunmuştur.
