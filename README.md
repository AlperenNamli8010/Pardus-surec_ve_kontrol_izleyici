# Pardus-surec_ve_kontrol_izleyici
Pardus için Bash ile geliştirilen, süreç yönetimi, CPU, RAM ve disk kullanımı takibi, eşik uyarıları ve otomatik raporlama özelliklerine sahip GUI, TUI ve CLI destekli sistem yönetim aracı.

-------------------------------------------------------------------------------------

## Geliştirme Ortamı

- İşletim sistemi: Pardus 25.2 XFCE (64-bit)
- Sanallaştırma ortamı: Oracle VirtualBox
- Programlama dili: Bash
- Grafik arayüz: Zenity
- Terminal arayüzü: Whiptail
- Zamanlanmış görevler: Cron
- Kod denetimi: ShellCheck
- Sürüm kontrolü: Git ve GitHub

## Geliştirme Süreci

### 1. Gün - Kurulum ve Hazırlık

- Pardus sanal makine üzerine kuruldu.
- Sistem güncellemeleri tamamlandı.
- VirtualBox Guest Additions kuruldu.
- Proje için gerekli paketler yüklendi.
- Git kullanıcı ayarları yapıldı.
- GitHub deposu Pardus ortamına aktarıldı.

## 2. Gün – Süreç Listeleme

- `izleyici.sh` isimli ana Bash script dosyası oluşturuldu.
- CPU kullanımına göre en fazla kaynak tüketen 10 sürecin listelenmesi sağlandı.
- RAM kullanımına göre en fazla kaynak tüketen 10 sürecin listelenmesi sağlandı.
- `cpu_listele()` ve `ram_listele()` fonksiyonları oluşturuldu.
- Süreç çıktıları PID, kullanıcı, komut adı, CPU ve RAM bilgileriyle sadeleştirildi.
- Dosya çalıştırma yetkileri düzenlendi.
- Bash ve ShellCheck ile hata kontrolleri gerçekleştirildi.
- Pardus üzerinde başarılı şekilde test edildi.

## 3. Gün – Süreç Yönetimi

- GitHub bağlantısı HTTPS üzerinden SSH bağlantısına dönüştürüldü.
- SSH kimlik doğrulaması başarıyla test edildi.
- `pid_kontrol()` fonksiyonu oluşturuldu.
- `surec_sonlandir()` fonksiyonu ile süreç sonlandırma özelliği eklendi.
- `surec_duraklat()` fonksiyonu ile süreç duraklatma özelliği eklendi.
- `surec_devam()` fonksiyonu ile duraklatılan süreçleri devam ettirme özelliği eklendi.
- `surec_oncelik()` fonksiyonu ile süreç önceliğini değiştirme özelliği eklendi.
- Geçersiz PID ve nice değerleri için regex kontrolleri oluşturuldu.
- PID 1 için koruma eklendi.
- Süreç yönetimi fonksiyonları test süreçleri üzerinde başarıyla denendi.
- Bash ve ShellCheck ile hata kontrolleri gerçekleştirildi.
- Mevcut CPU ve RAM listeleme fonksiyonlarının çalışmaya devam ettiği doğrulandı.
- Toplam fonksiyon sayısı 7'ye ulaştı.

## 4. Gün – Sistem Kaynak İzleme ve Eşik Uyarıları

- `cpu_kullanim()` fonksiyonu ile toplam CPU kullanım yüzdesi hesaplandı.
- `ram_kullanim()` fonksiyonu ile toplam RAM kullanım yüzdesi hesaplandı.
- `disk_kullanim()` fonksiyonu ile kök disk bölümünün kullanım yüzdesi hesaplandı.
- Ondalık sayı biçimindeki dil kaynaklı farklılıklar LC_ALL=C kullanılarak düzenlendi.
- CPU ve RAM için %80, disk için %85 eşik değeri belirlendi.
- `esik_kontrol()` fonksiyonu ile otomatik uyarı sistemi oluşturuldu.
- `kaynak_izle()` fonksiyonu ile kaynak ölçümleri ve eşik kontrolleri birleştirildi.
- Normal, yüksek, eşit ve ondalıklı kullanım değerleri test edildi.
- Geçici eşik değerleri kullanılarak otomatik uyarı sistemi başarıyla test edildi.
- Bash ve ShellCheck kontrolleri gerçekleştirildi.
- Önceki CPU ve RAM listeleme fonksiyonlarının çalışmaya devam ettiği doğrulandı.
- Toplam fonksiyon sayısı 12'ye ulaştı.

## 5. Gun - Raporlama, Log, Config ve Cron

- Tarih ve saat bilgisi iceren kaynak raporlama sistemi eklendi.
- CPU, RAM ve disk kullanim degerlerinin dosyaya kaydedilmesi saglandi.
- Islem ve hata log fonksiyonlari olusturuldu.
- Surec yonetimi fonksiyonlarina log kayitlari eklendi.
- Raporlama islemlerine log destegi eklendi.
- config.conf yapilandirma dosyasi olusturuldu.
- Esik degerlerinin otomatik yuklenmesi ve gecerlilik kontrolu saglandi.
- --rapor komut satiri parametresi eklendi.
- Her 5 dakikada bir otomatik rapor olusturan Cron fonksiyonu eklendi.
- Cron gorevi kaldirma fonksiyonu eklendi.
- Ayni Cron gorevinin tekrar eklenmesi engellendi.
- .gitignore dosyasi olusturuldu.
- CPU olcum fonksiyonunun sayisal hassasiyeti iyilestirildi.
- Bash, ShellCheck ve fonksiyon testleri gerceklestirildi.

### 6. Gün - CLI ve TUI Arayüzleri

- Komut satırı (CLI) parametreleri eklendi.
- Whiptail ile etkileşimli terminal menüsü oluşturuldu.
- CPU, RAM ve disk kullanımı görüntülendi.
- Süreç duraklatma, devam ettirme, sonlandırma ve öncelik
  değiştirme işlemleri başarıyla test edildi.

### 7. Gün - Grafiksel Kullanıcı Arayüzü (GUI)

- Zenity kullanılarak grafiksel ana menü oluşturuldu.
- Kaynak kullanımı ve süreç listeleme ekranları eklendi.
- Süreç yönetimi, raporlama ve cron işlemleri menüye bağlandı.
- Menü seçenekleri Bash dizisi kullanılarak oluşturuldu.
- Sonuç ekranlarında Monospace yazı tipiyle sütun hizalaması
  düzenlendi.

### Arayüzlerin Çalıştırılması

| Arayüz | Komut |
|---|---|
| CLI | `bash izleyici.sh --help` |
| TUI | `bash izleyici.sh --tui` |
| GUI | `bash izleyici.sh --gui` |
