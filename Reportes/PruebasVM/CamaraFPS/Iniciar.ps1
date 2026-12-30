param([int]$Relevar=0)
$ErrorActionPreference='Stop'
$base=(Resolve-Path -LiteralPath "$PSScriptRoot\..\..\..").Path
$destino=Join-Path $base 'Data\ComparacionFPS\CamaraPropia'
$python="$env:USERPROFILE\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe"
if (!(Test-Path -LiteralPath $python)) {throw "No se encuentra el Python del proyecto"}
if ($Relevar -gt 0) {
    $estado=Join-Path $destino 'estado.json'
    $marca=Join-Path $destino 'PAUSA'
    $anterior=Get-CimInstance Win32_Process -Filter "ProcessId=$Relevar"
    $actual=Get-Content -LiteralPath $estado -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($actual.pid -ne $Relevar -or $anterior.CommandLine -notlike '*PruebasVM/CamaraFPS/cola.py*') {
        throw 'El proceso indicado no corresponde al controlador actual'
    }
    $testigo="Cambio de hilos $Relevar $(New-Guid)"
    New-Item -Path $marca -ItemType File -Value $testigo -ErrorAction Stop | Out-Null
    Write-Output "Esperando cierre de la salida del controlador $Relevar. $testigo"
    Wait-Process -Id $Relevar
    $actual=Get-Content -LiteralPath $estado -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($actual.pid -ne $Relevar -or $actual.estado -ne 'Pausa solicitada' -or
        [IO.File]::ReadAllText($marca) -ne $testigo) {throw 'Comprobar cierre o marca de pausa antes de continuar'}
    Rename-Item -LiteralPath $marca -NewName "relevo_$Relevar.txt"
}
if (Get-Process -Name MATLAB -ErrorAction SilentlyContinue) {throw "Hay una sesión MATLAB abierta. Comprobar antes de reanudar."}
[void][IO.Directory]::CreateDirectory($destino)
if (Test-Path -LiteralPath "$destino\PAUSA") {throw "Hay una marca PAUSA activa en $destino"}
$log=Join-Path $destino ('cola_'+(Get-Date -Format 'yyyyMMdd_HHmmss'))
Start-Process -FilePath $python -ArgumentList '-X utf8 -B -u Reportes/PruebasVM/CamaraFPS/cola.py' -WorkingDirectory $base -WindowStyle Hidden -RedirectStandardOutput "$log.log" -RedirectStandardError "$log.err" -PassThru | Select-Object Id,ProcessName
Write-Output $log
