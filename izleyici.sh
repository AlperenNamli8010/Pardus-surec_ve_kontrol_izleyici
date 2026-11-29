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

cpu_listele
echo ""
ram_listele
