# Trabalho Final de DevOps

Aluno: **Tomas Madruga Flores** - Analise e Desenvolvimento de Sistemas - UniSenac Pelotas
Professor: Augusto da Rosa Muniz

Laboratorio com Vagrant, Git, Ansible, SonarQube e Jenkins.

## Estrutura

| Caminho | Conteudo |
|---|---|
| `Vagrantfile` | cria as VMs control, app01, db01 e ci01 (Rocky Linux 9 / VirtualBox) |
| `ansible/` | inventario, playbooks (`comum`, `app`, `db`, `ci`, `site`) e a role `servidor_web` |
| `app/`, `tests/` | sistema de notas em Python e testes unitarios |
| `sonar-project.properties` | configuracao da analise no SonarQube |
| `ci/` | Docker Compose com SonarQube e Jenkins |
| `Jenkinsfile` | pipeline: Checkout, Build, Testes, SonarQube, Deploy, Verificacao |

## Maquinas

| VM | IP | Funcao | Portas no host |
|---|---|---|---|
| control | 192.168.56.110 | Ansible (control node) | - |
| app01 | 192.168.56.111 | Apache | 8081 -> 80 |
| db01 | 192.168.56.112 | MariaDB | - |
| ci01 | 192.168.56.113 | SonarQube + Jenkins (Docker) | 9000 -> 9000, 8090 -> 8080 |

## Como reproduzir

```bash
vagrant up
vagrant ssh control
git clone https://github.com/tomasmfls/Trabalho-Final-Dev-Ops.git
ssh-keygen -t ed25519 -N "" -f ~/.ssh/id_ed25519
for h in app01 db01 ci01; do sshpass -p vagrant ssh-copy-id -o StrictHostKeyChecking=no vagrant@$h; done
cp Trabalho-Final-Dev-Ops/ansible/segredos.exemplo.yml ~/segredos.yml   # editar as senhas
cd Trabalho-Final-Dev-Ops/ansible
ansible all -m ping
ansible-playbook site.yml -e @~/segredos.yml
```
