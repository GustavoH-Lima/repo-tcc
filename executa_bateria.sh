#!/bin/bash

executa_bench_likwid() {
    local comando="$1"
    local repeticoes="${2:-30}"
    local espera="${3:-60}"

    for ((i=1; i<=repeticoes; i++))
    do
        echo "========================================="
        echo "Execução $i de $repeticoes"
        echo "Início: $(date)"
        echo "========================================="

        eval "$comando"
        sudo -u "$SUDO_USER" python3 extrai_saida_likwid.py
        if [ "$i" -lt "$repeticoes" ]; then
            echo "Aguardando $espera segundos..."
            sleep "$espera"
        fi
    done
}

executa_bench_manual() {
    local comando_exec="$1"
    local repeticoes="${2:-30}"
    local espera="${3:-60}"

    local csv="benchmark_ram_manual.csv"

    # Criar CSV se não existir
    if [ ! -f "$csv" ]; then
        echo "comando,metodo,runtime,pkg_j,pp0_j,pp1_j,dram_j,platform_j" > "$csv"
    fi

    for ((i=1; i<=repeticoes; i++))
    do
        echo "========================================="
        echo "Execução $i de $repeticoes"
        echo "Início: $(date)"
        echo "========================================="

        # Lê metadados
        comando=$(< comando)
        metodo=$(< metodo)

        # Leituras iniciais
        energiapkg=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/energy_uj)
        energiaplt=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:1/energy_uj)
        energiapp0=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/intel-rapl:0:0/energy_uj)
        energiapp1=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/intel-rapl:0:1/energy_uj)
        energiaram=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/intel-rapl:0:2/energy_uj)

        inicio=$(date +%s.%N)

        eval "$comando_exec"

        fim=$(date +%s.%N)

        # Leituras finais
        energiapkg2=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/energy_uj)
        energiaplt2=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:1/energy_uj)
        energiapp02=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/intel-rapl:0:0/energy_uj)
        energiapp12=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/intel-rapl:0:1/energy_uj)
        energiaram2=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/intel-rapl:0:2/energy_uj)

        runtime=$(awk "BEGIN {print $fim - $inicio}")

        # µJ -> J
        pkg=$(awk "BEGIN {print ($energiapkg2-$energiapkg)/1000000}")
        pp0=$(awk "BEGIN {print ($energiapp02-$energiapp0)/1000000}")
        pp1=$(awk "BEGIN {print ($energiapp12-$energiapp1)/1000000}")
        dram=$(awk "BEGIN {print ($energiaram2-$energiaram)/1000000}")
        plt=$(awk "BEGIN {print ($energiaplt2-$energiaplt)/1000000}")

        echo "PKG: $pkg J"
        echo "PP0: $pp0 J"
        echo "PP1: $pp1 J"
        echo "RAM: $dram J"
        echo "PLATFORM: $plt J"

        echo "\"$comando\",\"$metodo\",$runtime,$pkg,$pp0,$pp1,$dram,$plt" >> "$csv"

        if [ "$i" -lt "$repeticoes" ]; then
            echo "Aguardando $espera segundos..."
            sleep "$espera"
        fi
    done
}

executa_matriz_likwid() {
    local comando="$1"
    local repeticoes="${2:-30}"
    local espera="${3:-120}"
    local tamanho=$4
    local versao=$5

    ./gera m1 $tamanho
    ./gera m2 $tamanho
    echo "$tamanho" >tamanho_matriz
    echo "$versao" >versao_algoritmo
    
    for ((i=1; i<=repeticoes; i++))
    do
        echo "========================================="
        echo "Execução $i de $repeticoes"
        echo "Início: $(date)"
        echo "========================================="

        eval "$comando"
        sleep 1
        sudo -u "$SUDO_USER" python3 extrai_saida_likwid.py
        if [ "$i" -lt "$repeticoes" ]; then
            echo "Aguardando $espera segundos..."
            sleep "$espera"
        fi
    done
    rm tamanho_matriz
    rm versao_algoritmo
    rm saida
}

executa_matriz_manual() 
{
    local comando_exec="$1"
    local repeticoes="${2:-30}"
    local espera="${3:-120}"
    local tamanho=$4
    local versao=$5

    ./gera m1 $tamanho
    ./gera m2 $tamanho
    local csv="matrizes/matrizes_manual.csv"

    # Criar CSV se não existir
    if [ ! -f "$csv" ]; then
        echo "tamanho,metodo,versao,runtime,pkg_j,pp0_j,pp1_j,dram_j,platform_j" > "$csv"
    fi

    for ((i=1; i<=repeticoes; i++))
    do
        echo "========================================="
        echo "Execução $i de $repeticoes"
        echo "Início: $(date)"
        echo "========================================="

        # Lê metadados
        metodo=$(< metodo)

        # Leituras iniciais
        energiapkg=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/energy_uj)
        energiaplt=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:1/energy_uj)
        energiapp0=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/intel-rapl:0:0/energy_uj)
        energiapp1=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/intel-rapl:0:1/energy_uj)
        energiaram=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/intel-rapl:0:2/energy_uj)

        inicio=$(date +%s.%N)

        eval "$comando_exec"

        fim=$(date +%s.%N)

        # Leituras finais
        energiapkg2=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/energy_uj)
        energiaplt2=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:1/energy_uj)
        energiapp02=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/intel-rapl:0:0/energy_uj)
        energiapp12=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/intel-rapl:0:1/energy_uj)
        energiaram2=$(sudo cat /sys/class/powercap/intel-rapl/intel-rapl:0/intel-rapl:0:2/energy_uj)

        runtime=$(awk "BEGIN {print $fim - $inicio}")

        # µJ -> J
        pkg=$(awk "BEGIN {print ($energiapkg2-$energiapkg)/1000000}")
        pp0=$(awk "BEGIN {print ($energiapp02-$energiapp0)/1000000}")
        pp1=$(awk "BEGIN {print ($energiapp12-$energiapp1)/1000000}")
        dram=$(awk "BEGIN {print ($energiaram2-$energiaram)/1000000}")
        plt=$(awk "BEGIN {print ($energiaplt2-$energiaplt)/1000000}")

        echo "PKG: $pkg J"
        echo "PP0: $pp0 J"
        echo "PP1: $pp1 J"
        echo "RAM: $dram J"
        echo "PLATFORM: $plt J"

        echo "$tamanho,\"$metodo\",$versao,$runtime,$pkg,$pp0,$pp1,$dram,$plt" >> "$csv"

        if [ "$i" -lt "$repeticoes" ]; then
            echo "Aguardando $espera segundos..."
            sleep "$espera"
        fi
    done
}

#Compilando os códigos
gcc -o gera Cria_Matriz.c -Wall
gcc -O0 -o mult matmul.c func.c -Wall -fopenmp

#Benchmark Likwid
sleep 60
echo "likwid">metodo
echo "sleep">comando
executa_bench_likwid "sudo likwid-powermeter -M 0 stress-ng sleep 60 > saida" 30 60
echo "cpu">comando
executa_bench_likwid "sudo likwid-powermeter -M 0 stress-ng --cpu 4 --timeout 60s > saida" 30 60
echo "memrate">comando
executa_bench_likwid "sudo likwid-powermeter -M 0 stress-ng --memrate 4 --timeout 60s > saida" 30 60

#Benchmark manual
sleep 60
echo "manual">metodo
echo "sleep">comando
executa_bench_likwid "sleep 60" 30 60
echo "cpu">comando
executa_bench_likwid "-M 0 stress-ng --cpu 4 --timeout 60s" 30 60
echo "memrate">comando
executa_bench_likwid "stress-ng --memrate 4 --timeout 60s" 30 60


# echo "likwid" > metodo
# executa_matriz_likwid "sudo likwid-powermeter -M 0 ./mult m1 m2 1 > saida" 2 5 512 1
# executa_matriz_likwid "sudo likwid-powermeter -M 0 ./mult m1 m2 6 > saida" 2 5 512 6

# echo "manual" >metodo
# executa_matriz_manual "./mult m1 m2 1" 2 5 512 1
# executa_matriz_manual "./mult m1 m2 6" 2 5 512 6

echo "likwid" > metodo
sleep 60
executa_matriz_likwid "sudo likwid-powermeter -M 0 ./mult m1 m2 1 > saida" 30 120 1024 1
sleep 60
executa_matriz_likwid "sudo likwid-powermeter -M 0 ./mult m1 m2 6 > saida" 30 120 1024 6
sleep 60
executa_matriz_likwid "sudo likwid-powermeter -M 0 ./mult m1 m2 1 > saida" 30 120 2048 1
sleep 60
executa_matriz_likwid "sudo likwid-powermeter -M 0 ./mult m1 m2 6 > saida" 30 120 2048 6


echo "manual" > metodo
sleep 60
executa_matriz_manual "./mult m1 m2 1" 30 120 1024 1
sleep 60
executa_matriz_manual "./mult m1 m2 6" 30 120 1024 6
sleep 60
executa_matriz_manual "./mult m1 m2 1" 30 120 2048 1
sleep 60
executa_matriz_manual "./mult m1 m2 6" 30 120 2048 6