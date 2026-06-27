import re
import os
import pandas as pd

def salva_likwid_csv(
    arquivo_saida="saida",
    arquivo_comando="comando",
    arquivo_metodo="metodo",
    arquivo_csv="benchmark_ram_likwid.csv"
):

    # Ler saída do LIKWID
    with open(arquivo_saida, "r", encoding="utf-8") as f:
        texto = f.read()

    # Ler comando
    with open(arquivo_comando, "r", encoding="utf-8") as f:
        comando = f.read().strip()

    # Ler método
    with open(arquivo_metodo, "r", encoding="utf-8") as f:
        metodo = f.read().strip()

    def energia_dominio(nome):
        padrao = (
            rf"Domain {nome}:.*?"
            rf"Energy consumed:\s*([0-9]+(?:\.[0-9]+)?)\s*Joules"
        )

        match = re.search(padrao, texto, re.DOTALL)

        return float(match.group(1)) if match else None

    # Runtime
    runtime_match = re.search(
        r"Runtime:\s*([0-9]+(?:\.[0-9]+)?)\s*s",
        texto
    )

    runtime = (
        float(runtime_match.group(1))
        if runtime_match else None
    )

    nova_linha = {
        "comando": comando,
        "metodo": metodo,
        "runtime": runtime,
        "pkg_j": energia_dominio("PKG"),
        "pp0_j": energia_dominio("PP0"),
        "pp1_j": energia_dominio("PP1"),
        "dram_j": energia_dominio("DRAM"),
        "platform_j": energia_dominio("PLATFORM")
    }

    # Criar ou carregar CSV
    if os.path.exists(arquivo_csv):
        df = pd.read_csv(arquivo_csv)
    else:
        df = pd.DataFrame(columns=nova_linha.keys())

    df.loc[len(df)] = nova_linha

    df.to_csv(arquivo_csv, index=False)

    return nova_linha


def salva_likwid_csv_matriz(
    arquivo_saida="saida",
    arquivo_tamanho="tamanho_matriz",
    arquivo_versao="versao_algoritmo",
    arquivo_csv="matrizes/matrizes_likwid.csv"
):

    # Ler saída do LIKWID
    with open(arquivo_saida, "r", encoding="utf-8") as f:
        texto = f.read()

    # Ler tamanho
    with open(arquivo_tamanho, "r", encoding="utf-8") as f:
        tamanho = f.read().strip()

    # Ler versao
    with open(arquivo_versao, "r", encoding="utf-8") as f:
        versao = f.read().strip()

    def energia_dominio(nome):
        padrao = (
            rf"Domain {nome}:.*?"
            rf"Energy consumed:\s*([0-9]+(?:\.[0-9]+)?)\s*Joules"
        )

        match = re.search(padrao, texto, re.DOTALL)

        return float(match.group(1)) if match else None

    # Runtime
    runtime_match = re.search(
        r"Runtime:\s*([0-9]+(?:\.[0-9]+)?)\s*s",
        texto
    )

    runtime = (
        float(runtime_match.group(1))
        if runtime_match else None
    )

    nova_linha = {
        "tamanho": tamanho,
        "runtime": runtime,
        "versao":versao,
        "pkg_j": energia_dominio("PKG"),
        "pp0_j": energia_dominio("PP0"),
        "pp1_j": energia_dominio("PP1"),
        "dram_j": energia_dominio("DRAM"),
        "platform_j": energia_dominio("PLATFORM")
    }

    # Criar ou carregar CSV
    if os.path.exists(arquivo_csv):
        df = pd.read_csv(arquivo_csv)
    else:
        df = pd.DataFrame(columns=nova_linha.keys())

    df.loc[len(df)] = nova_linha

    df.to_csv(arquivo_csv, index=False)

    return nova_linha
salva_likwid_csv()