# Cadastra no Jenkins as credenciais e o job do pipeline usando a API REST.
# Uso: .\ci\configurar-jenkins.ps1 -Senha <senha do usuario tomas> -TokenSonar <token> -ChaveSsh <arquivo da chave>
param([string]$Senha, [string]$TokenSonar, [string]$ChaveSsh, [string]$Jenkins = 'http://localhost:8090')
$ErrorActionPreference = 'Stop'
$auth = @{ Authorization = 'Basic ' + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("tomas:$Senha")) }

# o Jenkins exige um "crumb" (protecao CSRF) nas requisicoes POST
$c = Invoke-RestMethod "$Jenkins/crumbIssuer/api/json" -Headers $auth -SessionVariable s
$auth[$c.crumbRequestField] = $c.crumb

function Send-Xml($url, $xml) {
    Invoke-WebRequest -Method Post "$Jenkins$url" -Headers $auth -WebSession $s -UseBasicParsing `
        -ContentType 'application/xml; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($xml)) | Out-Null
    "OK  POST $url"
}
function Get-Escape($t) { [Security.SecurityElement]::Escape($t) }

# 1) token do SonarQube (Secret text)
Send-Xml '/credentials/store/system/domain/_/createCredentials' @"
<org.jenkinsci.plugins.plaincredentials.impl.StringCredentialsImpl>
  <scope>GLOBAL</scope><id>sonar-token</id><description>Token de analise do SonarQube</description>
  <secret>$(Get-Escape $TokenSonar)</secret>
</org.jenkinsci.plugins.plaincredentials.impl.StringCredentialsImpl>
"@

# 2) chave SSH usada pelo Ansible no deploy (SSH Username with private key)
$chave = Get-Escape ((Get-Content $ChaveSsh -Raw).Trim())
Send-Xml '/credentials/store/system/domain/_/createCredentials' @"
<com.cloudbees.jenkins.plugins.sshcredentials.impl.BasicSSHUserPrivateKey>
  <scope>GLOBAL</scope><id>chave-ansible</id><description>Chave SSH do Ansible (usuario vagrant)</description>
  <username>vagrant</username>
  <privateKeySource class="com.cloudbees.jenkins.plugins.sshcredentials.impl.BasicSSHUserPrivateKey`$DirectEntryPrivateKeySource">
    <privateKey>$chave</privateKey>
  </privateKeySource>
</com.cloudbees.jenkins.plugins.sshcredentials.impl.BasicSSHUserPrivateKey>
"@

# 3) job do tipo Pipeline que le o Jenkinsfile do GitHub e verifica o repositorio a cada 2 minutos
Send-Xml '/createItem?name=pipeline-sistema-notas' @"
<flow-definition plugin="workflow-job">
  <description>Pipeline do Trabalho Final: GitHub, testes, SonarQube e deploy com Ansible</description>
  <properties>
    <org.jenkinsci.plugins.workflow.job.properties.PipelineTriggersJobProperty>
      <triggers><hudson.triggers.SCMTrigger><spec>H/2 * * * *</spec></hudson.triggers.SCMTrigger></triggers>
    </org.jenkinsci.plugins.workflow.job.properties.PipelineTriggersJobProperty>
  </properties>
  <definition class="org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition" plugin="workflow-cps">
    <scm class="hudson.plugins.git.GitSCM" plugin="git">
      <configVersion>2</configVersion>
      <userRemoteConfigs><hudson.plugins.git.UserRemoteConfig>
        <url>https://github.com/tomasmfls/Trabalho-Final-Dev-Ops.git</url>
      </hudson.plugins.git.UserRemoteConfig></userRemoteConfigs>
      <branches><hudson.plugins.git.BranchSpec><name>*/main</name></hudson.plugins.git.BranchSpec></branches>
    </scm>
    <scriptPath>Jenkinsfile</scriptPath>
    <lightweight>true</lightweight>
  </definition>
</flow-definition>
"@
