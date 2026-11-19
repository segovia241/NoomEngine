# Instala la extensión de los .pks en VS Code (Windows): copia esta carpeta a
# %USERPROFILE%\.vscode\extensions. Después, reinicia VS Code.
#   powershell -ExecutionPolicy Bypass -File install.ps1
$dest = Join-Path $env:USERPROFILE ".vscode\extensions\nova.pks-language-0.1.0"
$src = $PSScriptRoot
if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
New-Item -ItemType Directory -Force $dest | Out-Null
Copy-Item (Join-Path $src "package.json"), (Join-Path $src "language-configuration.json") $dest
Copy-Item -Recurse (Join-Path $src "syntaxes"), (Join-Path $src "snippets") $dest
Write-Host "Instalada en $dest. Reinicia VS Code."
