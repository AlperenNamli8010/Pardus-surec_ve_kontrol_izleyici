#!/bin/bash

# Pardus Surec ve Kaynak Izleyici

# Kaynak kullanim esik degerleri
CPU_ESIK=80
RAM_ESIK=80
DISK_ESIK=85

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
        return 1
    fi

    if kill -TERM "$pid"; then
        echo "Surece sonlandirma sinyali gonderildi: $pid"
    else
        echo "Hata: Surec sonlandirilamadi."
        return 1
    fi
}

surec_duraklat() {
    local pid="$1"

    if ! pid_kontrol "$pid"; then
        return 1
    fi

    if kill -STOP "$pid"; then
        echo "Surec duraklatildi: $pid"
    else
        echo "Hata: Surec duraklatilamadi."
        return 1
    fi
}

surec_devam() {
    local pid="$1"

    if ! pid_kontrol "$pid"; then
        return 1
    fi

    if kill -CONT "$pid"; then
        echo "Surec devam ettirildi: $pid"
    else
        echo "Hata: Surec devam ettirilemedi."
        return 1
    fi
}

surec_oncelik() {
    local pid="$1"
    local nice="$2"

    if ! pid_kontrol "$pid"; then
        return 1
    fi

    if [[ ! "$nice" =~ ^(-[1-9]|-1[0-9]|-20|[0-9]|1[0-9])$ ]]; then
        echo "Hata: Nice degeri -20 ile 19 arasinda olmali."
        return 1
    fi

    if renice -n "$nice" -p "$pid"; then
        echo "Surec onceligi degistirildi: $pid"
    else
        echo "Hata: Surec onceligi degistirilemedi."
        return 1
    fi
}

cpu_kullanim() {
    LC_ALL=C top -bn2 -d 1 | grep "%Cpu" | tail -n 1 | awk '{for(i=1;i<=NF;i++) if($i=="id,") print 100-$(i-1)}'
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

cpu_listele
echo ""
ram_listele
