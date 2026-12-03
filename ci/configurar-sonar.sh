#!/bin/bash
# Configuracao inicial do SonarQube pela API REST (roda no ci01)
# A nova senha do admin e lida de /opt/ci/.sonar-senha (fora do Git)
set -e
SONAR=http://localhost:9000
NOVA_SENHA=$(sudo cat /opt/ci/.sonar-senha)

echo "Aguardando o SonarQube ficar UP..."
until curl -s $SONAR/api/system/status | grep -q '"status":"UP"'; do sleep 5; done
curl -s $SONAR/api/system/status; echo

# 1) troca a senha padrao admin/admin
curl -s -o /dev/null -w "trocar senha do admin: HTTP %{http_code}\n" -u admin:admin -X POST \
  "$SONAR/api/users/change_password" -d "login=admin&previousPassword=admin&password=$NOVA_SENHA"

# 2) laboratorio: paineis visiveis sem login (somente leitura)
curl -s -o /dev/null -w "leitura sem login: HTTP %{http_code}\n" -u "admin:$NOVA_SENHA" -X POST \
  "$SONAR/api/settings/set" -d "key=sonar.forceAuthentication&value=false"

# 3) cria o projeto
curl -s -u "admin:$NOVA_SENHA" -X POST "$SONAR/api/projects/create" \
  -d "project=sistema-notas&name=Sistema de Notas - Tomas Flores&mainBranch=main"; echo

# 4) gera o token de analise (guardado em ~/sonar.token, nunca no Git)
curl -s -u "admin:$NOVA_SENHA" -X POST "$SONAR/api/user_tokens/generate" \
  -d "name=token-jenkins&type=PROJECT_ANALYSIS_TOKEN&projectKey=sistema-notas" > ~/sonar.json
grep -o '"token":"[^"]*"' ~/sonar.json | cut -d'"' -f4 > ~/sonar.token
chmod 600 ~/sonar.token; rm ~/sonar.json
echo "token gerado: $(cut -c1-6 ~/sonar.token)****************** (salvo em ~/sonar.token)"
