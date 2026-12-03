# IzSuren — Altium güç devresi projesi

## Altium'da açma

GitHub'da **Code → Download ZIP** seçin, ZIP'in tamamını bir klasöre çıkarın ve
[IzSuren-GucDevresi.PrjPcb](IzSuren-GucDevresi/IzSuren-GucDevresi.PrjPcb) dosyasını Altium'da açın.
Projects panelinde aynı proje altında şema, PCB, ActiveBOM ve footprint kütüphanesi görünür.
Malzeme listesini açmak için **IzSuren-GucDevresi.BomDoc** dosyasına çift tıklayın.

Dosyaları birlikte indirin; `.BomDoc` veya `.SchDoc` dosyasını tek başına indirmek proje bağlamını sağlamaz.
Proje içindeki bütün belge ve kütüphane yolları görecelidir; eski bilgisayarın Masaüstü/Downloads yoluna ihtiyaç yoktur.

## Dosyalar

- [Altium projesi](IzSuren-GucDevresi/IzSuren-GucDevresi.PrjPcb)
- [Şema](IzSuren-GucDevresi/BITIRME.SchDoc)
- [ActiveBOM](IzSuren-GucDevresi/IzSuren-GucDevresi.BomDoc)
- [Mevcut PCB yerleşim taslağı](IzSuren-GucDevresi/PCBsch.PcbDoc)
- [Projeye ekli footprint kütüphanesi](IzSuren-GucDevresi/Libraries/IzSuren_Sourcing.PcbLib)

## Malzeme listesi

Aşağıdaki tablo şemadaki 46 bileşenden oluşturulmuştur; satıcı bağlantıları Selected Part / Product URL alanlarındandır.
ActiveBOM da şemadan beslenir. PCB taslağında mevcut 42 bileşen korunmuştur; C21, C22, C23 ve C25 PCB'ye eklenmemiştir.
Bu onarım proje/BOM bağlantısını düzeltir; devre değerlerini değiştirmez. PCB, yolları tamamlanmış veya üretim onayı verilmiş bir kart değildir.

| Bileşenler | Adet | Değer | Paket | Seçili ürün / satıcı |
| --- | ---: | --- | --- | --- |
| C1, C2, C7, C12, C14 | 5 | 1uF | 0805 | [GRT21BR71H105KE01L](https://www.ozdisan.com/p/smt-smd-ve-mlcc-kapasitorler-184/murata-grt21br71h105ke01l-737469) |
| C3, C6, C13 | 3 | 100nF | 0805 | [CL21B104KBCNNNC](https://www.ozdisan.com/p/smt-smd-ve-mlcc-kapasitorler-184/samsung-cl21b104kbcnnnc-14777) |
| C4, C5 | 2 | 330pF | 1206 | [330pF 50V C0G 5% 1206 (seller listing)](https://arkotekelektronik.com/smd-kondansator-1206-330pf-50v) |
| C8, C9, C10, C11 | 4 | 2.2uF | 1206 | [CL31B225KBHNNNE](https://www.ozdisan.com/p/smt-smd-ve-mlcc-kapasitorler-184/samsung-cl31b225kbhnnne-347150) |
| C16, C17, C18, C19, C20 | 5 | 100uF | 1210 | [CL32A107MQVNNNE](https://www.ozdisan.com/p/smt-smd-ve-mlcc-kapasitorler-184/samsung-cl32a107mqvnnne-359758) |
| C21, C22 | 2 | 330uF | SMD D10 H12.6 F12 | [Panasonic 25SVPF330M](https://robotistanpro.com/panasonic-25svpf330m) |
| C23 | 1 | 270uF | SMD D8 H6.9 E7 | [Panasonic 16SVPF270M](https://robotistanpro.com/panasonic-16svpf270m) |
| C24, C25 | 2 | 100pF | 0805 | [Samsung CL21C101JBANNNC](https://www.ozdisan.com/p/smt-smd-ve-mlcc-kapasitorler-184/samsung-cl21c101jbannnc-5599) |
| D1, D2 | 2 | BAS21 | SOT-23 | [Nexperia BAS21,215](https://robotistanpro.com/nexperia-bas21215) |
| J1, J2 | 2 | DB2062B-4.0-2P-WT | SMD 2P 4.00mm | [DORABO DB2062B-4.0-2P-WT](https://robotistanpro.com/dorabo-db2062b-40-2p-wt) |
| L1 | 1 | 6.8uH | XAL1510 | [Coilcraft XAL1510-682MED](https://robotistanpro.com/coilcraft-xal1510-682med) |
| Q1, Q2 | 2 | AOD4184A | TO-252 / DPAK | [AOS AOD4184A](https://robotistanpro.com/aos-aod4184a) |
| R1 | 1 | 102k | 1206 | [Royal OHM 102k 1% 1206 / KOD02331](https://arkotekelektronik.com/102k-1206-smd-direnc-63315) |
| R2 | 1 | 21k | 1206 | [Royal OHM 21k 1% 1206 / KOD02545](https://arkotekelektronik.com/21k-1206-smd-direnc-63529) |
| R3, R10 | 2 | 3.74k | 0805 | [Royal OHM 3.74k 1% 0805 / KOD01885](https://arkotekelektronik.com/374k-0805-smd-direnc-1) |
| R4 | 1 | 1.21k | 0805 | [Royal OHM 1.21k 1% 0805 / KOD01523](https://arkotekelektronik.com/121k-0805-smd-direnc-1) |
| R6, R7, R15 | 3 | 0R | 0805 | [0805W8J0000T5E](https://www.ozdisan.com/p/smt-smd-ve-cip-direncler-194/royalohm-0805w8j0000t5e-638016) |
| R8 | 1 | 10k | 0805 | [RC0805JR-0710KL](https://www.ozdisan.com/p/smt-smd-ve-cip-direncler-194/yageo-rc0805jr-0710kl-515420) |
| R9 | 1 | 18k | 0805 | [Royal OHM 18k 1% 0805 / KOD01705](https://arkotekelektronik.com/18k-0805-smd-direnc-62688) |
| R11, R16, R17 | 3 | 0.01R | 2512 | [PE2512FKE070R01L](https://www.ozdisan.com/p/smt-smd-ve-cip-direncler-194/yageo-pe2512fke070r01l-856430) |
| R13 | 1 | 1M | 0805 | [Royal OHM 1M 1% 0805 / KOD01721](https://arkotekelektronik.com/1m-0805-smd-direnc-1) |
| U1 | 1 | LM25116MHX/NOPB | HTSSOP-20 + EP | [Texas Instruments LM25116MHX/NOPB](https://robotistanpro.com/ti-lm25116mhx-nopb) |
