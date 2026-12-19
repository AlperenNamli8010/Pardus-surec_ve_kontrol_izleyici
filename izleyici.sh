#!/bin/bash

# Pardus Surec ve Kaynak Izleyici

# Kaynak kullanim esik degerleri
CPU_ESIK=80
RAM_ESIK=80
DISK_ESIK=85

# Rapor dosyasi
PROJE_DIZINI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RAPOR_DOSYASI="$PROJE_DIZINI/raporlar/kaynak_raporu.txt"
CONFIG_DOSYASI="$PROJE_DIZINI/config.conf"

# Log dosyalari
ISLEM_LOG="$PROJE_DIZINI/loglar/islem.log"
HATA_LOG="$PROJE_DIZINI/loglar/hata.log"

cpu_listele() {
    echo "En fazla CPU kullanan 10 surec:"
    ps -eo pid,user,comm,%cpu,%mem --sort=-%cpu | head -n 11
}

ram_listele() {
    echo "En fazla RAM kullanan 10 surec:"
    ps -eo pid,user,comm,%cpu,%mem --sort=-%mem | head -n 11
}

pid_kontrol() {
    local pid="$1"

    if [[ ! "$pid" =~ ^[1-9][0-9]*$ ]]; then
        echo "Hata: Gecersiz PID."
        return 1
    fi

    if [[ "$pid" == "1" ]]; then
        echo "Hata: Sistem ana surecine mudahale edilemez."
        return 1
    fi

    if ! ps -p "$pid" > /dev/null 2>&1; then
        echo "Hata: Surec bulunamadi."
        return 1
    fi

    return 0
}

surec_sonlandir() {
    local pid="$1"

    if ! pid_kontrol "$pid"; then
        hata_log "Sonlandirma islemi: Gecersiz veya bulunamayan PID: $pid"
        return 1
    fi

    if kill -TERM "$pid"; then
        echo "Surece sonlandirma sinyali gonderildi: $pid"
        islem_log "Surece sonlandirma sinyali gonderildi: $pid"
    else
        echo "Hata: Surec sonlandirilamadi."
        hata_log "Surec sonlandirilamadi: $pid"
        return 1
    fi
}

surec_duraklat() {
    local pid="$1"

    if ! pid_kontrol "$pid"; then
        hata_log "Duraklatma islemi: Gecersiz PID: $pid"
        return 1
    fi

    if kill -STOP "$pid"; then
        echo "Surec duraklatildi: $pid"
        islem_log "Surec duraklatildi: $pid"
    else
        echo "Hata: Surec duraklatilamadi."
        hata_log "Surec duraklatilamadi: $pid"
        return 1
    fi
}

surec_devam() {
    local pid="$1"

    if ! pid_kontrol "$pid"; then
        hata_log "Devam ettirme islemi: Gecersiz PID: $pid"
        return 1
    fi

    if kill -CONT "$pid"; then
        echo "Surec devam ettirildi: $pid"
        islem_log "Surec devam ettirildi: $pid"
    else
        echo "Hata: Surec devam ettirilemedi."
        hata_log "Surec devam ettirilemedi: $pid"
        return 1
    fi
}

surec_oncelik() {
    local pid="$1"
    local nice_degeri="$2"

    if ! pid_kontrol "$pid"; then
        hata_log "Oncelik degistirme: Gecersiz PID: $pid"
        return 1
    fi

    if [[ ! "$nice_degeri" =~ ^-?(0|[1-9][0-9]?)$ ]]; then
        echo "Hata: Gecersiz nice degeri."
        hata_log "Gecersiz nice degeri: $nice_degeri"
        return 1
    fi

    if (( nice_degeri < -20 || nice_degeri > 19 )); then
        echo "Hata: Nice degeri -20 ile 19 arasinda olmali."
        hata_log "Nice degeri aralik disinda: $nice_degeri"
        return 1
    fi

    if renice -n "$nice_degeri" -p "$pid"; then
        echo "Surec onceligi degistirildi: $pid"
        islem_log "Surec onceligi degistirildi: PID=$pid Nice=$nice_degeri"
    else
        echo "Hata: Surec onceligi degistirilemedi."
        hata_log "Surec onceligi degistirilemedi: $pid"
        return 1
    fi
}

cpu_kullanim() {
    LC_ALL=C top -bn2 -d 1 | grep "%Cpu" | tail -n 1 |
        LC_ALL=C awk -F',' '{
            for (i=1; i<=NF; i++) {
                if ($i ~ /id/) {
                    printf "%.2f\n", 100-$i
                    bulundu=1
                }
            }
        }
        END {
            if (!bulundu) exit 1
        }'
}

ram_kullanim() {
    LC_ALL=C free -m | grep "^Mem:" | LC_ALL=C awk '{printf "%.2f\n", $3/$2*100}'
}

disk_kullanim() {
    LC_ALL=C df -h / | tail -n 1 | awk '{print $5}' | tr -d '%'
}

esik_kontrol() {
    local kaynak="$1"
    local kullanim="$2"
    local esik="$3"

    if LC_ALL=C awk -v k="$kullanim" -v e="$esik" 'BEGIN {exit !(k >= e)}'; then
        echo "UYARI: $kaynak kullanimi %$kullanim. Esik: %$esik"
    else
        echo "$kaynak kullanimi normal: %$kullanim"
    fi
}

kaynak_izle() {
    local cpu
    local ram
    local disk

    cpu=$(cpu_kullanim)
    ram=$(ram_kullanim)
    disk=$(disk_kullanim)

    echo "Sistem Kaynak Kullanimi"
    echo "----------------------"

    esik_kontrol "CPU" "$cpu" "$CPU_ESIK"
    esik_kontrol "RAM" "$ram" "$RAM_ESIK"
    esik_kontrol "Disk" "$disk" "$DISK_ESIK"
}

rapor_olustur() {
    if ! mkdir -p "$PROJE_DIZINI/raporlar"; then
        hata_log "Rapor klasoru olusturulamadi."
        return 1
    fi

    if {
        echo "================================" &&
        date '+%d.%m.%Y %H:%M:%S' &&
        kaynak_izle &&
        echo "================================" &&
        echo ""
    } >> "$RAPOR_DOSYASI"; then
        echo "Rapor basariyla kaydedildi."
        islem_log "Kaynak raporu olusturuldu."
    else
        echo "Hata: Rapor kaydedilemedi."
        hata_log "Kaynak raporu kaydedilemedi."
        return 1
    fi
}

islem_log() {
    mkdir -p "$PROJE_DIZINI/loglar" || return 1
    echo "$(date '+%d.%m.%Y %H:%M:%S') - ISLEM: $*" >> "$ISLEM_LOG"
}

hata_log() {
    mkdir -p "$PROJE_DIZINI/loglar" || return 1
    echo "$(date '+%d.%m.%Y %H:%M:%S') - HATA: $*" 2>> "$HATA_LOG" >&2
}

config_yukle() {
    local anahtar deger

    CPU_ESIK=80
    RAM_ESIK=80
    DISK_ESIK=85

    if [[ ! -f "$CONFIG_DOSYASI" ]]; then
        hata_log "Config dosyasi bulunamadi. Varsayilan degerler kullaniliyor."
        return 0
    fi

    while IFS='=' read -r anahtar deger; do
        case "$anahtar" in
            CPU_ESIK|RAM_ESIK|DISK_ESIK)
                if [[ "$deger" =~ ^(0|[1-9][0-9]?|100)$ ]]; then
                    case "$anahtar" in
                        CPU_ESIK) CPU_ESIK="$deger" ;;
                        RAM_ESIK) RAM_ESIK="$deger" ;;
                        DISK_ESIK) DISK_ESIK="$deger" ;;
                    esac
                else
                    hata_log "Gecersiz config degeri: $anahtar=$deger"
                fi
                ;;
        esac
    done < "$CONFIG_DOSYASI"
}

cron_ekle() {
    local cron_kaydi
    local mevcut_cron

    cron_kaydi="*/5 * * * * /bin/bash \"$PROJE_DIZINI/izleyici.sh\" --rapor >> \"$ISLEM_LOG\" 2>> \"$HATA_LOG\" # PARDUS_IZLEYICI"

    mevcut_cron=$(crontab -l 2>/dev/null)

    if grep -Fq '# PARDUS_IZLEYICI' <<< "$mevcut_cron"; then
        echo "Cron gorevi zaten mevcut."
        return 0
    fi

    mkdir -p "$PROJE_DIZINI/loglar" || return 1

    if {
        printf '%s\n' "$mevcut_cron"
        printf '%s\n' "$cron_kaydi"
    } | crontab -; then
        echo "Cron gorevi eklendi."
        islem_log "Otomatik raporlama gorevi eklendi."
    else
        echo "Hata: Cron gorevi eklenemedi."
        hata_log "Cron gorevi eklenemedi."
        return 1
    fi
}

cron_kaldir() {
    local mevcut_cron

    if ! mevcut_cron=$(crontab -l 2>/dev/null); then
        echo "Cron gorevi bulunamadi veya liste okunamadi."
        return 1
    fi

    if ! grep -Fq '# PARDUS_IZLEYICI' <<< "$mevcut_cron"; then
        echo "Cron gorevi zaten mevcut degil."
        return 0
    fi

    if sed '/# PARDUS_IZLEYICI$/d' <<< "$mevcut_cron" | crontab -; then
        echo "Cron gorevi kaldirildi."
        islem_log "Otomatik raporlama gorevi kaldirildi."
    else
        echo "Hata: Cron gorevi kaldirilamadi."
        hata_log "Cron gorevi kaldirilamadi."
        return 1
    fi
}

config_yukle

tui_goster() {
    local sonuc
    sonuc=$("$@" 2>&1)
    whiptail --title "Islem Sonucu" \
        --scrolltext --msgbox "$sonuc" 20 75
}

tui_menu() {
    if ! command -v whiptail >/dev/null 2>&1; then
    echo "Hata: Whiptail kurulu degil." >&2
    return 1
    fi

    local secim

    while true; do
        secim=$(whiptail --title "Pardus Surec ve Kaynak Izleyici" \
            --menu "Yapmak istediginiz islemi seciniz:" 20 70 10 \
            1 "CPU sureclerini listele" \
            2 "RAM sureclerini listele" \
            3 "Sistem kaynak kullanimi" \
            4 "Rapor olustur" \
            5 "Sureci sonlandir" \
            6 "Sureci duraklat" \
            7 "Sureci devam ettir" \
            8 "Surec onceligini degistir" \
            0 "Cikis" 3>&1 1>&2 2>&3) || break

        case "$secim" in
            1) tui_goster cpu_listele ;;
            2) tui_goster ram_listele ;;
            3) tui_goster kaynak_izle ;;
            4) tui_goster rapor_olustur ;;
            5|6|7|8)
                pid=$(whiptail --inputbox "PID giriniz:" \
                    10 50 3>&1 1>&2 2>&3) || continue

                case "$secim" in
                    5)
                        whiptail --yesno "Surec sonlandirilsin mi?" 10 50 &&
                            tui_goster surec_sonlandir "$pid"
                        ;;
                    6) tui_goster surec_duraklat "$pid" ;;
                    7) tui_goster surec_devam "$pid" ;;
                    8)
                        nice=$(whiptail --inputbox "Nice degeri (-20/19):" \
                            10 50 3>&1 1>&2 2>&3) || continue
                        tui_goster surec_oncelik "$pid" "$nice"
                        ;;
                esac
                ;;
            0) break ;;
        esac
    done
}

gui_goster() {
    local sonuc
    sonuc=$("$@" 2>&1)

    echo "$sonuc" | zenity --text-info \
        --title="Islem Sonucu" \
        --font="Monospace 12" \
        --width=750 --height=450
}

gui_menu() {
    if ! command -v zenity >/dev/null 2>&1; then
    echo "Hata: Zenity kurulu degil." >&2
    return 1
    fi

    local secim pid nice

    local -a menu=(
        1 "CPU sureclerini listele"
        2 "RAM sureclerini listele"
        3 "Sistem kaynak kullanimi"
        4 "Rapor olustur"
        5 "Sureci sonlandir"
        6 "Sureci duraklat"
        7 "Sureci devam ettir"
        8 "Surec onceligini degistir"
        9 "Cron gorevi ekle"
        10 "Cron gorevi kaldir"
        0 "Cikis"
    )

    while true; do
        secim=$(zenity --list \
            --title="Pardus Surec ve Kaynak Izleyici" \
            --text="Yapmak istediginiz islemi seciniz:" \
            --column="No" --column="Islem" \
            --print-column=1 \
            --width=550 --height=500 \
            "${menu[@]}") || break

        case "$secim" in
            1) gui_goster cpu_listele ;;
            2) gui_goster ram_listele ;;
            3) gui_goster kaynak_izle ;;
            4) gui_goster rapor_olustur ;;
            5|6|7|8)
                pid=$(zenity --entry \
                    --title="Surec Secimi" \
                    --text="PID giriniz:") || continue

                case "$secim" in
                    5)
                        zenity --question \
                            --text="Surec sonlandirilsin mi?" &&
                            gui_goster surec_sonlandir "$pid"
                        ;;
                    6) gui_goster surec_duraklat "$pid" ;;
                    7) gui_goster surec_devam "$pid" ;;
                    8)
                        nice=$(zenity --entry \
                            --text="Nice degeri (-20 ile 19):") ||
                            continue
                        gui_goster surec_oncelik "$pid" "$nice"
                        ;;
                esac
                ;;
            9) gui_goster cron_ekle ;;
            10) gui_goster cron_kaldir ;;
            0) break ;;
        esac
    done
}

yardim() {
    echo "Pardus Surec ve Kaynak Izleyici"
    echo "Kullanim: bash izleyici.sh [secenek]"
    echo "--cpu              CPU surecleri"
    echo "--ram              RAM surecleri"
    echo "--kaynak           Kaynak kullanimi"
    echo "--rapor            Rapor olustur"
    echo "--sonlandir PID    Sureci sonlandir"
    echo "--duraklat PID     Sureci duraklat"
    echo "--devam PID        Sureci devam ettir"
    echo "--oncelik PID NICE Oncelik degistir"
    echo "--cron-ekle        Cron gorevi ekle"
    echo "--cron-kaldir      Cron gorevi kaldir"
    echo "--help             Yardim"
    echo "--tui              Terminal arayuzu"
    echo "--gui              Grafiksel arayuz"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    case "${1:-}" in
        --cpu) cpu_listele ;;
        --ram) ram_listele ;;
        --kaynak) kaynak_izle ;;
        --rapor) rapor_olustur ;;
        --sonlandir) surec_sonlandir "$2" ;;
        --duraklat) surec_duraklat "$2" ;;
        --devam) surec_devam "$2" ;;
        --oncelik) surec_oncelik "$2" "$3" ;;
	--cron-ekle) cron_ekle ;;
	--cron-kaldir) cron_kaldir ;;
	--tui) tui_menu ;;
	--gui) gui_menu ;;
	--help|-h) yardim ;;
        "")
            cpu_listele
            echo ""
            ram_listele
            ;;
        *)
            echo "Hata: Bilinmeyen parametre."
            yardim
            exit 1
            ;;
    esac
fi
