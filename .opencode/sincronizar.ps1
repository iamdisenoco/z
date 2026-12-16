# Copias de usuario para repos hermanos. Z es el origen; no enlazar la
# carpeta global completa al repo publico ni sustituir opencode.json.
[CmdletBinding(SupportsShouldProcess)]
param([switch]$Retirar)
$ErrorActionPreference = 'Stop'

$config = (opencode debug paths config | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or ![IO.Path]::IsPathRooted($config) -or !(Test-Path -LiteralPath $config -PathType Container)) {
    throw 'No se encontro la configuracion de usuario de OpenCode.'
}
$manifest = Join-Path $config 'z-orquestacion.sha256.json'
$prev = @{}
if (Test-Path -LiteralPath $manifest) {
    $saved = Get-Content -LiteralPath $manifest -Raw -Encoding UTF8 | ConvertFrom-Json
    foreach ($item in $saved.PSObject.Properties) { $prev[$item.Name] = $item.Value }
}

$files = @('orquestador','z-desarrollo','z-diseno','z-integracion','z-qa','z-revision','z-seguimiento','z-publico','z-analisis') |
    ForEach-Object { "agents/$_.md" }
$files += 'skills/elegir-modelo/SKILL.md'
$next = @{}
$pending = @()

function HashArchivo([string]$Path) {
    # Get-FileHash de Windows PowerShell 5 no devuelve el hash con -WhatIf.
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        return [BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($Path))).Replace('-', '')
    } finally { $sha.Dispose() }
}

# Comprobar todos los destinos antes de cambiar cualquiera.
foreach ($rel in $files) {
    $from = Join-Path $PSScriptRoot $rel
    $to = Join-Path $config $rel
    if ($Retirar -and !$prev.ContainsKey($rel)) { continue }
    if (!$Retirar) { $next[$rel] = HashArchivo $from }
    if (Test-Path -LiteralPath $to) {
        $actual = HashArchivo $to
        if (!$Retirar -and $actual -eq $next[$rel]) {
            if (!$prev.ContainsKey($rel)) { $next.Remove($rel) }
            continue
        }
        if ($actual -ne $prev[$rel]) { throw "Conflicto local: $to. Revisa la copia antes de sincronizar." }
    } elseif ($Retirar) { continue }
    $pending += $rel
}

if ($Retirar -and !(Test-Path -LiteralPath $manifest)) { return }
if (!$Retirar -and !$pending.Count -and $next.Count -eq $prev.Count) {
    Write-Output 'Z: al dia.'
    return
}
$action = if ($Retirar) { 'Retirar' } else { 'Sincronizar' }
if (!$PSCmdlet.ShouldProcess($config, "$action Z ($($pending.Count) archivos)")) { return }
foreach ($rel in $pending) {
    $to = Join-Path $config $rel
    if ($Retirar) {
        Remove-Item -LiteralPath $to
    } else {
        [void][IO.Directory]::CreateDirectory((Split-Path -Parent $to))
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot $rel) -Destination $to
        if ((HashArchivo $to) -ne $next[$rel]) { throw "Error al verificar $to" }
    }
    Write-Output "$action $rel"
}
if ($Retirar) {
    Remove-Item -LiteralPath $manifest
} else {
    [IO.File]::WriteAllText($manifest, ($next | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
}
