param([string]$User, [string]$Repo = "mapa-baixao-sifontes")
$ErrorActionPreference = "Stop"
$tok = $env:GH_TOKEN
if (-not $tok) { throw "Defina a variavel GH_TOKEN" }
$hdr = @{ Authorization = "token $tok"; Accept = "application/vnd.github+json"; "User-Agent" = "manus" }
$api = "https://api.github.com"
$body = @{ name = $Repo; description = "Mapa do baixao do garimpo de ouro aluvionar - Sifontes, Venezuela"; private = $true; has_issues = $false; has_wiki = $false } | ConvertTo-Json
try {
  Invoke-RestMethod -Uri "$api/user/repos" -Method Post -Headers $hdr -Body $body -ContentType "application/json" | Out-Null
  "repo criado"
} catch {
  $c = $_.Exception.Response.StatusCode.value__
  if ($c -eq 422) { "repo ja existe (reaproveitando)" } else { throw }
}
cd "D:\IA's\Produção VNZLA\Garimpo_Baixao\github_pages"
git remote remove origin 2>$null
git remote add origin "https://github.com/$User/$Repo.git"
$env:GIT_ASKPASS = ""; $env:GIT_TERMINAL_PROMPT = "0"
git -c credential.helper= -c http.extraheader="Authorization: basic " + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("$($User):$tok")) push -u origin main --force
# ativar Pages (branch main, pasta raiz)
try {
  Invoke-RestMethod -Uri "$api/repos/$User/$Repo/pages" -Method Post -Headers $hdr -Body '{"source":{"branch":"main","path":"/"}}' -ContentType "application/json" | Out-Null
  "pages ativado"
} catch {
  $c = $_.Exception.Response.StatusCode.value__
  if ($c -eq 409) { "pages ja ativado" } else { "aviso pages: $c" }
}
"LINK: https://$User.github.io/$Repo/"
