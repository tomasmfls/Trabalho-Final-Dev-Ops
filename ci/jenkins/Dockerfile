# Imagem do Jenkins com as ferramentas usadas no pipeline
FROM jenkins/jenkins:lts-jdk17

USER root
# python (testes), ansible (deploy), ssh e o sonar-scanner (analise)
RUN apt-get update \
 && apt-get install -y --no-install-recommends python3 ansible openssh-client unzip curl \
 && curl -sSL -o /tmp/scanner.zip https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-6.2.1.4610-linux-x64.zip \
 && unzip -q /tmp/scanner.zip -d /opt \
 && mv /opt/sonar-scanner-6.2.1.4610-linux-x64 /opt/sonar-scanner \
 && ln -s /opt/sonar-scanner/bin/sonar-scanner /usr/local/bin/sonar-scanner \
 && rm -rf /tmp/scanner.zip /var/lib/apt/lists/*

USER jenkins
RUN jenkins-plugin-cli --plugins workflow-aggregator git pipeline-stage-view credentials-binding ssh-credentials plain-credentials timestamper

# pula o assistente inicial; o usuario admin e criado pelo script groovy
ENV JAVA_OPTS=-Djenkins.install.runSetupWizard=false
COPY init.groovy.d/ /usr/share/jenkins/ref/init.groovy.d/
