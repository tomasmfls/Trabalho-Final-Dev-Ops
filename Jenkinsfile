// Pipeline do Trabalho Final de DevOps - Tomas Flores
pipeline {
    agent any

    options {
        timestamps()
    }

    environment {
        SONAR_URL = 'http://sonarqube:9000'
    }

    stages {
        stage('Checkout') {
            steps {
                // baixa o codigo do GitHub
                checkout scm
                sh 'git log -1 --oneline'
            }
        }

        stage('Build') {
            steps {
                // confere se os arquivos Python compilam
                sh 'python3 -m py_compile app/notas.py'
            }
        }

        stage('Testes') {
            steps {
                sh 'python3 -m unittest discover -s tests -v'
            }
        }

        stage('SonarQube') {
            steps {
                // o token fica guardado nas credenciais do Jenkins
                withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
                    sh 'sonar-scanner -Dsonar.host.url=$SONAR_URL -Dsonar.token=$SONAR_TOKEN'
                }
            }
        }

        stage('Deploy') {
            steps {
                // o Ansible publica a nova versao no app01
                withCredentials([sshUserPrivateKey(credentialsId: 'chave-ansible', keyFileVariable: 'CHAVE')]) {
                    dir('ansible') {
                        sh '''
                          ansible-playbook app.yml --private-key "$CHAVE" \
                            -e versao=$BUILD_NUMBER -e commit=$(git rev-parse --short HEAD)
                        '''
                    }
                }
            }
        }

        stage('Verificacao') {
            steps {
                sh 'curl -s http://192.168.56.111 | grep "Sistema de Notas"'
            }
        }
    }

    post {
        success { echo 'Pipeline concluido com sucesso' }
        failure { echo 'Pipeline falhou, conferir o log' }
    }
}
