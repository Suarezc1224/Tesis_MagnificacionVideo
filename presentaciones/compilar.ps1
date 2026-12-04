$ErrorActionPreference = 'Stop'
$taskOutput = Join-Path $PSScriptRoot 'build'
New-Item -ItemType Directory -Path $taskOutput -Force | Out-Null

function Find-TeXCommand([string]$taskName) {
    $taskCommand = Get-Command $taskName -ErrorAction SilentlyContinue
    if ($taskCommand) { return $taskCommand.Source }
    $taskCandidate = Join-Path $env:LOCALAPPDATA "Programs\MiKTeX\miktex\bin\x64\$taskName.exe"
    if (Test-Path -LiteralPath $taskCandidate) { return $taskCandidate }
    throw "No se encontró $taskName. Instala o configura MiKTeX/TeX Live en PATH."
}

$taskXeLaTeX = Find-TeXCommand 'xelatex'
$taskBibTeX = Find-TeXCommand 'bibtex'
$taskVersion = (& $taskXeLaTeX --version | Select-Object -First 1)
$taskInstallerArgs = @()
if ($taskVersion -match 'MiKTeX') { $taskInstallerArgs = @('-disable-installer') }
$taskPreviousInputs = $env:TEXINPUTS
$env:TEXINPUTS = "$PSScriptRoot/tex//;$PSScriptRoot/;$taskPreviousInputs;"
Push-Location -LiteralPath $PSScriptRoot
try {
    foreach ($taskPass in 1..3) {
        & $taskXeLaTeX @taskInstallerArgs -interaction=nonstopmode -halt-on-error -file-line-error "-output-directory=$taskOutput" avance_magnificacion.tex
        if ($LASTEXITCODE -ne 0) { throw "XeLaTeX falló en la pasada $taskPass. Revisa build/avance_magnificacion.log." }
        if ($taskPass -eq 1) {
            & $taskBibTeX (Join-Path $taskOutput 'avance_magnificacion')
            if ($LASTEXITCODE -ne 0) { throw 'BibTeX no pudo construir las referencias.' }
        }
    }
    Copy-Item -LiteralPath (Join-Path $taskOutput 'avance_magnificacion.pdf') -Destination (Join-Path $PSScriptRoot 'avance_magnificacion.pdf') -Force
    Write-Output 'Presentación lista: avance_magnificacion.pdf'
}
finally {
    $env:TEXINPUTS = $taskPreviousInputs
    Pop-Location
}
