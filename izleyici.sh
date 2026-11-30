#!/bin/bash

# Pardus Surec ve Kaynak Izleyici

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

cpu_listele
echo ""
ram_listele
