# Ventana de consulta independiente de los procesos del lote.
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$dir=(Resolve-Path -LiteralPath "$PSScriptRoot\..\..\..\Data\ComparacionFPS\CamaraPropia").Path
$win=New-Object System.Windows.Forms.Form
$win.Text='Tesis | Camara propia - MATLAB'
$win.StartPosition='CenterScreen'
$win.ClientSize=New-Object Drawing.Size(680,370)
$win.FormBorderStyle='FixedDialog'
$win.MaximizeBox=$false
$win.BackColor=[Drawing.Color]::FromArgb(16,34,50)
function New-StatusLabel([int]$y,[int]$alto,[int]$tam,[bool]$resaltar) {
    $l=New-Object Windows.Forms.Label
    $l.SetBounds(24,$y,632,$alto)
    $l.ForeColor=if ($resaltar) {[Drawing.Color]::FromArgb(115,235,204)} else {[Drawing.Color]::White}
    $l.Font=New-Object Drawing.Font('Segoe UI',$tam)
    $win.Controls.Add($l)
    return $l
}
$titulo=New-StatusLabel 17 40 18 $true
$cuenta=New-StatusLabel 61 32 14 $false
$barra=New-Object Windows.Forms.ProgressBar
$barra.SetBounds(24,101,632,11)
$barra.Maximum=243
$win.Controls.Add($barra)
$paso=New-StatusLabel 131 61 11 $false
$mat=New-StatusLabel 198 31 11 $true
$espacio=New-StatusLabel 232 30 11 $false
$pie=New-StatusLabel 269 31 10 $false
$pie.Text='Puedes cerrar esta ventana sin detener el procesamiento.'
$abrir=New-Object Windows.Forms.Button
$abrir.Text='Ver resultados'
$abrir.Font=New-Object Drawing.Font('Segoe UI',11)
$abrir.SetBounds(24,307,164,40)
$abrir.BackColor=[Drawing.Color]::FromArgb(115,235,204)
$abrir.FlatStyle='Flat'
$abrir.Add_Click({Invoke-Item -LiteralPath "$dir\index.html"})
$win.Controls.Add($abrir)
function Read-CamaraSharedText([string]$ruta) {
    $file=[IO.File]::Open($ruta,[IO.FileMode]::Open,[IO.FileAccess]::Read,([IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete))
    try {
        $reader=[IO.StreamReader]::new($file,[Text.Encoding]::UTF8)
        try {return $reader.ReadToEnd()} finally {$reader.Dispose()}
    } finally {$file.Dispose()}
}
function Update-CamaraPanel {
    try {
        $s=Read-CamaraSharedText "$dir\estado.json" | ConvertFrom-Json
        $log=Get-ChildItem -Path "$dir\cola_*.log" | Sort-Object Name | Select-Object -Last 1
        $lineas=Get-Content -LiteralPath $log.FullName -Tail 5 -Encoding UTF8
        $pagina=Read-CamaraSharedText "$dir\index.html"
        $titulo.Text=$s.estado
        if ($pagina -match '(\d+)/243 salidas.+?(\d+)/51 montajes') {
            $cuenta.Text="$($Matches[1]) de 243 salidas       |       $($Matches[2]) de 51 montajes"
            $barra.Value=[int]$Matches[1]
        }
        $paso.Text=[string]($lineas | Select-Object -Last 1)
        $mat.Text='Entre sesiones de MATLAB'
        if (Test-Path -LiteralPath "$dir\PAUSA") {
            $mat.Text='Pausa programada tras la salida actual'
            if ((Read-CamaraSharedText "$dir\PAUSA") -like 'Cambio de hilos*') {
                $mat.Text='Prioridad alta   |   Cambio a 8 hilos tras la salida actual'
            }
        } elseif (Get-Process -Name MATLAB -ErrorAction SilentlyContinue) {
            $m=Get-Process -Name MATLAB -ErrorAction SilentlyContinue | Sort-Object WS -Descending | Select-Object -First 1
            $mat.Text="MATLAB    |    PID $($m.Id)    |    Prioridad $($m.PriorityClass)"
        }
        $espacio.Text=('Disco libre {0:N2} GB    |    RAM libre {1:N2} GB    |    Estado {2}' -f $s.GB[0],$s.GB[1],([datetime]$s.fecha).ToString('HH:mm:ss'))
        if (!(Get-Process -Id $s.pid -ErrorAction SilentlyContinue)) {$mat.Text='Controlador detenido. Consulta el registro del lote.'}
    } catch {$paso.Text='Actualizando el registro del lote...'}
}
$timer=New-Object Windows.Forms.Timer
$timer.Interval=5000
$timer.Add_Tick({Update-CamaraPanel})
$win.Add_Shown({Update-CamaraPanel; $timer.Start(); $win.Activate(); $win.BringToFront()})
[void]$win.ShowDialog()
$timer.Dispose()
$win.Dispose()
