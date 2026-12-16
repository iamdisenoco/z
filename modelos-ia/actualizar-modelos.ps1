# Actualiza la lista "Mis modelos" de index.html leyendo lo que tenés instalado hoy.
# Uso:  powershell -ExecutionPolicy Bypass -File .\actualizar-modelos.ps1
$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$file = Join-Path $here "index.html"

Write-Host "Leyendo modelos desde 'opencode models'..." -ForegroundColor Cyan
$models = & opencode models 2>$null | Where-Object { $_ -match "/" } | ForEach-Object { $_.Trim() } | Where-Object { $_ }
if (-not $models -or $models.Count -eq 0) { throw "No se pudo leer 'opencode models' (¿está en el PATH?)" }

$lines = @()
for ($i = 0; $i -lt $models.Count; $i += 4) {
  $chunk = $models[$i..([Math]::Min($i + 3, $models.Count - 1))] | ForEach-Object { '"' + ($_ -replace '"', '\"') + '"' }
  $lines += "  " + ($chunk -join ", ") + ","
}
$lines[-1] = $lines[-1] -replace ",$", ""
$block = "const MY_MODELS = [`n" + ($lines -join "`n") + "`n];"

# Leer y escribir SIEMPRE en UTF-8 sin BOM (evita romper acentos y símbolos)
$utf8 = New-Object System.Text.UTF8Encoding($false)
$html = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)

$pattern = "(?s)const MY_MODELS = \[.*?\n\];"
if ($html -notmatch $pattern) { throw "No encontré el bloque MY_MODELS en index.html" }

$evaluator = [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $block }
$new = [regex]::Replace($html, $pattern, $evaluator, 1)

[System.IO.File]::WriteAllText($file, $new, $utf8)
Write-Host "OK - $($models.Count) modelos escritos en index.html" -ForegroundColor Green
