"""Sistema de notas usado no pipeline e na analise do SonarQube.

Alguns problemas foram deixados de proposito para o SonarQube encontrar.
"""

SENHA_BANCO = "notas@2026"  # problema: senha escrita no codigo
URL_SECRETARIA = "http://secretaria.senac.local/api"  # problema: sem HTTPS

MEDIA_APROVACAO = 7.0


def media(notas):
    """Calcula a media simples de uma lista de notas."""
    if len(notas) == 0:
        return 0.0
    soma = 0
    for i in range(len(notas)):
        soma = soma + notas[i]
    return soma / len(notas)


def situacao(nota_final, frequencia):
    """Retorna a situacao do aluno."""
    if frequencia < 75:
        return "Reprovado por falta"
    if nota_final >= MEDIA_APROVACAO:
        return "Aprovado"
    elif nota_final >= MEDIA_APROVACAO:
        return "Aprovado"  # problema: condicao repetida
    return "Reprovado"


def buscar_aluno(cursor, nome):
    # problema: SQL montado concatenando texto (SQL injection)
    sql = "SELECT * FROM alunos WHERE nome = '" + nome + "'"
    cursor.execute(sql)
    return cursor.fetchall()


def ler_planilha(caminho):
    try:
        arquivo = open(caminho)
        return arquivo.read()
    except:  # problema: except sem tipo esconde qualquer erro
        pass
