# Cria um job no Jenkins a partir de um arquivo config.xml e dispara o primeiro build.
# Uso: .\ci\criar-job.ps1 -Nome primeiro-job -Xml ci\jenkins\jobs\primeiro-job.xml -Senha <senha>
param([string]$Nome, [string]$Xml, [string]$Senha, [string]$Jenkins = 'http://localhost:8090')
$ErrorActionPreference = 'Stop'
$h = @{ Authorization = 'Basic ' + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("tomas:$Senha")) }
$c = Invoke-RestMethod "$Jenkins/crumbIssuer/api/json" -Headers $h -SessionVariable s
$h[$c.crumbRequestField] = $c.crumb

$corpo = [IO.File]::ReadAllBytes((Resolve-Path $Xml))
Invoke-WebRequest -Method Post "$Jenkins/createItem?name=$Nome" -Headers $h -WebSession $s -UseBasicParsing `
    -ContentType 'application/xml; charset=utf-8' -Body $corpo | Out-Null
"job criado: $Jenkins/job/$Nome/"

Invoke-WebRequest -Method Post "$Jenkins/job/$Nome/build" -Headers $h -WebSession $s -UseBasicParsing | Out-Null
"build disparado, aguardando..."
do { Start-Sleep 3; try { $b = Invoke-RestMethod "$Jenkins/job/$Nome/lastBuild/api/json" } catch { $b = $null } } until ($b -and -not $b.building)
"build #$($b.number): $($b.result)"
