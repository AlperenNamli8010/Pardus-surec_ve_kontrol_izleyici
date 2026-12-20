# Pardus Süreç ve Kaynak İzleyici

Pardus için Bash ile geliştirilen bir sistem izleme ve süreç yönetimi aracıdır. CPU, RAM ve disk kullanımını takip etmeyi, çalışan süreçleri yönetmeyi, kaynak kullanım eşiklerini denetlemeyi ve otomatik rapor oluşturmayı sağlar. Komut satırı (CLI), terminal (TUI) ve grafiksel (GUI) arayüzleri destekler.

## Özellikler

- CPU ve RAM kullanımına göre en fazla kaynak tüketen 10 süreci listeleme
- Toplam CPU, RAM ve kök disk bölümü kullanımını görüntüleme
- Süreçleri sonlandırma, duraklatma, devam ettirme ve önceliklerini değiştirme
- Yapılandırılabilir kaynak kullanım eşikleri ve uyarılar
- Tarih ve saat bilgisi içeren kaynak raporları, işlem ve hata kayıtları
- Cron ile her 5 dakikada bir otomatik raporlama ve aynı görevin tekrar eklenmesini önleme
- CLI, Whiptail (TUI) ve Zenity (GUI) desteği
- Geçersiz PID ve öncelik değerleri için doğrulama, PID 1 koruması

## Geliştirme Ortamı

| Bileşen | Kullanılan teknoloji |
| --- | --- |
| İşletim sistemi | Pardus 25.2 XFCE (64-bit) |
| Sanallaştırma | Oracle VirtualBox |
| Programlama dili | Bash |
| Terminal arayüzü | Whiptail |
| Grafiksel arayüz | Zenity |
| Zamanlanmış görevler | Cron |
| Kod denetimi | ShellCheck |
| Sürüm kontrolü | Git ve GitHub |

## Kurulum ve Bağımlılıklar

Proje Pardus 25.2 XFCE üzerinde geliştirilmiş ve test edilmiştir.

**1. Gerekli paketleri yükleyin:**

```bash
sudo apt update
sudo apt install bash procps coreutils grep sed gawk cron zenity whiptail git shellcheck util-linux
```

**2. Projeyi indirin:**

```bash
git clone https://github.com/AlperenNamli8010/Pardus-surec_ve_kontrol_izleyici.git
cd Pardus-surec_ve_kontrol_izleyici
```

## Kullanım

### Arayüzlerin çalıştırılması

| Arayüz | Komut |
| --- | --- |
| CLI – Komut satırı (yardım menüsü) | `bash izleyici.sh --help` |
| TUI – Etkileşimli terminal menüsü | `bash izleyici.sh --tui` |
| GUI – Grafiksel kullanıcı arayüzü | `bash izleyici.sh --gui` |

### Komut satırı seçenekleri

| Komut | Açıklama |
| --- | --- |
| `bash izleyici.sh --cpu` | CPU kullanımına göre süreçleri listeler. |
| `bash izleyici.sh --ram` | RAM kullanımına göre süreçleri listeler. |
| `bash izleyici.sh --kaynak` | Sistem kaynaklarını ve eşik uyarılarını gösterir. |
| `bash izleyici.sh --rapor` | Tarihli kaynak raporu oluşturur. |
| `bash izleyici.sh --sonlandir PID` | Belirtilen süreci sonlandırır. |
| `bash izleyici.sh --duraklat PID` | Belirtilen süreci duraklatır. |
| `bash izleyici.sh --devam PID` | Duraklatılan süreci devam ettirir. |
| `bash izleyici.sh --oncelik PID NICE` | Sürecin nice değerini değiştirir. |
| `bash izleyici.sh --cron-ekle` | 5 dakikalık otomatik raporlama görevini ekler. |
| `bash izleyici.sh --cron-kaldir` | Otomatik raporlama görevini kaldırır. |

`PID` yerine sürecin kimlik numarasını, `NICE` yerine istenen nice değerini yazın. Süreç yönetimi işlemleri kullanıcının yetkilerine bağlıdır. Otomatik raporlama için Cron servisinin çalışıyor olması gerekir.

### Yapılandırma

Kaynak kullanım eşikleri [config.conf](config.conf) dosyasından değiştirilebilir. Varsayılan değerler:

| Kaynak | Eşik |
| --- | --- |
| CPU | %80 |
| RAM | %80 |
| Disk | %85 |

### Proje dosyaları

| Dosya / Klasör | Açıklama |
| --- | --- |
| [izleyici.sh](izleyici.sh) | Ana Bash betiği ve tüm arayüzler |
| [config.conf](config.conf) | Kaynak kullanım eşikleri |
| [ekran_goruntuleri/](ekran_goruntuleri/) | CLI, TUI ve GUI ekran görüntüleri |
| [README.md](README.md) | Proje dokümantasyonu |
| [.gitignore](.gitignore) | Git tarafından izlenmeyen dosyaların tanımları |

Rapor ve log dosyaları çalışma sırasında oluşturulur ve Git deposuna dahil edilmez.

## Ekran Görüntüleri

### CLI – Komut Satırı Arayüzü

![CLI ekran görüntüsü](ekran_goruntuleri/cli.png)

### TUI – Terminal Arayüzü

![TUI ekran görüntüsü](ekran_goruntuleri/tui.png)

### GUI – Grafiksel Kullanıcı Arayüzü

![GUI ekran görüntüsü](ekran_goruntuleri/gui.png)

## Özellikler Tablosu

Aşağıdaki satır numaralarına tıklayarak ilgili kaynak koduna ulaşabilirsiniz.

| No | Özellik | Dosya | Satır numarası |
| --- | --- | --- | --- |
| 1 | CLI, TUI ve GUI kipleri | izleyici.sh | [450–462](izleyici.sh#L450-L462) |
| 2 | Cron ile zamanlama | izleyici.sh | [248–289](izleyici.sh#L248-L289) |
| 3 | Tarihli işlem ve hata logları | izleyici.sh | [211](izleyici.sh#L211), [216](izleyici.sh#L216), [252](izleyici.sh#L252) |
| 4 | En az üç fonksiyon | izleyici.sh | [60](izleyici.sh#L60), [86](izleyici.sh#L86), [187](izleyici.sh#L187), [214](izleyici.sh#L214), [248](izleyici.sh#L248) |
| 5 | Koşullar ve döngüler | izleyici.sh | [138](izleyici.sh#L138), [161](izleyici.sh#L161), [231–235](izleyici.sh#L231-L235) |
| 6 | Bash dizisi | izleyici.sh | [375](izleyici.sh#L375) |
| 7 | En az üç komutlu pipe zinciri | izleyici.sh | [155](izleyici.sh#L155) |
| 8 | Düzenli ifade kullanımı | izleyici.sh | [151](izleyici.sh#L151), [289](izleyici.sh#L289) |
| 9 | Ayar dosyasından veri okuma | izleyici.sh, [config.conf](config.conf) | [231–235](izleyici.sh#L231-L235) |
| 10 | Hata kontrolü | izleyici.sh | [60–110](izleyici.sh#L60-L110), [161](izleyici.sh#L161) |

## Testler ve Kod Denetimi

| Test | Sonuç |
| --- | --- |
| Bash sözdizimi kontrolü | Başarılı |
| ShellCheck kod denetimi | Başarılı |
| CPU ve RAM listeleme | Başarılı |
| Süreç yönetimi | Başarılı |
| Geçersiz PID kontrolü | Başarılı |
| Kaynak kullanım eşikleri | Başarılı |
| Rapor ve tarihli log oluşturma | Başarılı |
| Cron ekleme ve kaldırma | Başarılı |
| Tekrarlanan Cron görevinin engellenmesi | Başarılı |
| CLI, TUI ve GUI arayüzleri | Başarılı |

Kod denetimini tekrar çalıştırmak için:

```bash
bash -n izleyici.sh
shellcheck izleyici.sh
```

## Geliştirme Süreci

### 1. Gün – Kurulum ve Hazırlık

- Pardus, VirtualBox üzerinde kuruldu; sistem güncellemeleri ve Guest Additions kurulumu tamamlandı.
- Gerekli paketler yüklendi, Git kullanıcı ayarları yapıldı ve GitHub deposu Pardus ortamına aktarıldı.

### 2. Gün – Süreç Listeleme

- `izleyici.sh` ana betiği ile `cpu_listele()` ve `ram_listele()` fonksiyonları oluşturuldu.
- CPU ve RAM kullanımına göre ilk 10 sürecin PID, kullanıcı, komut adı, CPU ve RAM bilgileriyle listelenmesi sağlandı.
- Çalıştırma izinleri düzenlendi; Bash, ShellCheck ve Pardus üzerinde işlev testleri başarıyla tamamlandı.

### 3. Gün – Süreç Yönetimi

- GitHub bağlantısı HTTPS'den SSH'ye geçirildi ve kimlik doğrulaması test edildi.
- `pid_kontrol()`, `surec_sonlandir()`, `surec_duraklat()`, `surec_devam()` ve `surec_oncelik()` fonksiyonları eklendi.
- PID ve nice değerleri için düzenli ifade kontrolleri ile PID 1 koruması oluşturuldu.
- Süreç yönetimi testleri, Bash ve ShellCheck kontrolleri ve önceki fonksiyonların testleri tamamlandı. Fonksiyon sayısı 7'ye ulaştı.

### 4. Gün – Sistem Kaynak İzleme ve Eşik Uyarıları

- `cpu_kullanim()`, `ram_kullanim()` ve `disk_kullanim()` fonksiyonları oluşturuldu.
- Ondalık sayı biçimi farklılıkları `LC_ALL=C` ile düzenlendi; CPU ve RAM için %80, disk için %85 eşik belirlendi.
- `esik_kontrol()` ve `kaynak_izle()` ile ölçüm ve uyarılar birleştirildi.
- Normal, yüksek, eşit ve ondalıklı değerler ile geçici eşikler test edildi. Kod denetimleri ve önceki listeleme testleri tamamlandı. Fonksiyon sayısı 12'ye ulaştı.

### 5. Gün – Raporlama, Log, Yapılandırma ve Cron

- Tarihli kaynak raporları ile işlem ve hata logları oluşturuldu; süreç yönetimi ve raporlama işlevlerine entegre edildi.
- `config.conf` dosyası ile eşiklerin otomatik yüklenmesi ve doğrulanması sağlandı. `--rapor` parametresi eklendi.
- 5 dakikalık Cron görevini ekleme, kaldırma ve yinelenen görevleri engelleme özellikleri eklendi.
- `.gitignore` oluşturuldu, CPU ölçümünün sayısal hassasiyeti iyileştirildi; Bash, ShellCheck ve fonksiyon testleri gerçekleştirildi.

### 6. Gün – CLI ve TUI Arayüzleri

- Komut satırı parametreleri ve Whiptail ile etkileşimli terminal menüsü eklendi.
- Kaynak izleme ve süreç yönetimi işlemleri arayüzlerde test edildi.

### 7. Gün – Grafiksel Kullanıcı Arayüzü (GUI)

- Zenity ile grafiksel ana menü, kaynak izleme ve süreç listeleme ekranları oluşturuldu.
- Süreç yönetimi, raporlama ve Cron işlemleri menüye bağlandı.
- Menü seçeneklerinde Bash dizisi kullanıldı; sonuç ekranları Monospace yazı tipi ile hizalandı.

### 8. Gün – Genel Testler ve Kod Denetimi

- Bash sözdizimi, ShellCheck, süreç yönetimi, kaynak eşikleri, raporlama, loglar, Cron görev yönetimi ve üç arayüz test edildi.
- Sonuçlar Testler ve Kod Denetimi tablosunda gösterildi.

### 9. Gün – Son Kontroller ve Dokümantasyon

- Arayüz bağımlılık kontrolleri eklendi ve son testler gerçekleştirildi.
- Kurulum ve kullanım belgeleri düzenlendi; CLI, TUI ve GUI ekran görüntüleri depoya eklendi.

## Tanıtım Videosu

[Pardus Süreç ve Kaynak İzleyici – Tanıtım Videosu (YouTube)](https://youtu.be/Q3WTEGu9Pnw)
