"""Sistema de notas usado no pipeline e na analise do SonarQube."""

import os

# a senha vem de uma variavel de ambiente, nunca do codigo
SENHA_BANCO = os.environ.get("NOTAS_DB_SENHA", "")
URL_SECRETARIA = "https://secretaria.senac.local/api"

MEDIA_APROVACAO = 7.0


def media(notas):
    """Calcula a media simples de uma lista de notas."""
    if not notas:
        return 0.0
    return sum(notas) / len(notas)


def situacao(nota_final, frequencia):
    """Retorna a situacao do aluno."""
    if frequencia < 75:
        return "Reprovado por falta"
    if nota_final >= MEDIA_APROVACAO:
        return "Aprovado"
    return "Reprovado"


def buscar_aluno(cursor, nome):
    # consulta parametrizada: o banco trata o valor, evitando SQL injection
    cursor.execute("SELECT * FROM alunos WHERE nome = %s", (nome,))
    return cursor.fetchall()


def ler_planilha(caminho):
    try:
        with open(caminho, encoding="utf-8") as arquivo:
            return arquivo.read()
    except OSError:
        return ""
