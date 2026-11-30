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
