"""
Copia todos os dados do MySQL do computador para o PostgreSQL (Supabase).

Antes de rodar:
  1. Crie as tabelas no Supabase com database/studymind-postgres.sql.
  2. No backend/.env, deixe preenchidas a DB_PASSWORD (MySQL) e a DATABASE_URL (Supabase).

Como rodar (na pasta do projeto, com o ambiente virtual ativado):
    python database/migrar_mysql_para_postgres.py

O script só copia para tabelas vazias: se o Supabase já tiver dados, ele para
sem mexer em nada, para não duplicar nem apagar informações.
"""
import os
import sys

import pymysql
import psycopg

PASTA_BACKEND = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "backend")

# Ordem importa: "login" primeiro, porque as outras tabelas apontam para ela
TABELAS = {
    "login": ["id", "nome", "email", "senha"],
    "deveres": ["id", "usuario_id", "obrigacoes", "concluida"],
    "resultados_questoes": ["id", "usuario_id", "materia", "acertou", "data_resposta"],
    "flashcards_revisados": ["id", "usuario_id", "cartao", "materia", "sabia", "data_revisao"],
    "recuperacao_senha": ["id", "usuario_id", "codigo", "expiracao", "usado"],
}

# Colunas que são 0/1 no MySQL e verdadeiro/falso no PostgreSQL
COLUNAS_SIM_NAO = {"concluida", "acertou", "sabia", "usado"}


def ler_env():
    valores = {}
    with open(os.path.join(PASTA_BACKEND, ".env"), encoding="utf-8") as arquivo:
        for linha in arquivo:
            linha = linha.strip()
            if linha and not linha.startswith("#") and "=" in linha:
                nome, valor = linha.split("=", 1)
                valores[nome.strip()] = valor.strip().strip('"').strip("'")
    return valores


def main():
    env = ler_env()
    if not env.get("DATABASE_URL"):
        sys.exit("Preencha a DATABASE_URL (Supabase) no backend/.env antes de rodar.")
    if not env.get("DB_PASSWORD"):
        sys.exit("Preencha a DB_PASSWORD (MySQL) no backend/.env antes de rodar.")

    origem = pymysql.connect(host="localhost", user="root", password=env["DB_PASSWORD"], database="StudyMind")
    destino = psycopg.connect(env["DATABASE_URL"], prepare_threshold=None)

    with origem.cursor() as ler, destino.cursor() as gravar:
        # Segurança: não copia se o Supabase já tiver dados
        for tabela in TABELAS:
            gravar.execute(f"SELECT COUNT(*) FROM {tabela}")
            if gravar.fetchone()[0]:
                sys.exit(f"A tabela {tabela} do Supabase já tem dados. Nada foi copiado.")

        ids_contas = set()
        for tabela, colunas in TABELAS.items():
            ler.execute(f"SELECT {', '.join(colunas)} FROM {tabela} ORDER BY id")
            linhas = ler.fetchall()

            if tabela == "login":
                ids_contas = {linha[0] for linha in linhas}
            else:
                # Linhas de contas que já foram apagadas não podem ir (o Supabase recusaria)
                posicao = colunas.index("usuario_id")
                orfas = [l for l in linhas if l[posicao] is not None and l[posicao] not in ids_contas]
                if orfas:
                    print(f"{tabela}: {len(orfas)} linha(s) de contas apagadas foram puladas")
                linhas = [l for l in linhas if l not in orfas]

            convertidas = [
                tuple(bool(valor) if coluna in COLUNAS_SIM_NAO and valor is not None else valor
                      for coluna, valor in zip(colunas, linha))
                for linha in linhas
            ]

            if convertidas:
                marcadores = ", ".join(["%s"] * len(colunas))
                gravar.executemany(
                    f"INSERT INTO {tabela} ({', '.join(colunas)}) VALUES ({marcadores})",
                    convertidas
                )
                # O próximo id criado no Supabase continua depois do maior id copiado
                gravar.execute(
                    f"SELECT setval(pg_get_serial_sequence('{tabela}', 'id'), (SELECT MAX(id) FROM {tabela}))"
                )

            print(f"{tabela}: {len(convertidas)} linha(s) copiada(s)")

    destino.commit()
    destino.close()
    origem.close()
    print("Pronto! Os dados agora estão no Supabase.")


if __name__ == "__main__":
    main()
