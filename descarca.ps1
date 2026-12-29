# Descarca ultimul build (iPhone + Apple Watch) si proiectul, verifica fisierele si le pune intr-un folder de pe PC.
# Rulare in Windows PowerShell:
#   irm https://raw.githubusercontent.com/seba212021-max/joc-Run-ceas/verificare/descarca.ps1 | iex
# Alt folder: scrie intai  $env:JOC_FOLDER = 'D:\Jocuri\JocCeas'
# Rulat din nou, actualizeaza jocul si proiectul. Subfolderele "Setari" si "Unelte" nu sunt atinse niciodata.
# Nu cere Apple ID sau parola si nu instaleaza programe. Textele sunt fara diacritice, ca sa arate bine in orice consola.
# Pentru teste: JOC_SURSA schimba adresa, JOC_TEST=1 nu deschide folderul si lasa erorile sa se vada.

function Get-JocCeas {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'   # altfel descarcarea e foarte lenta in PowerShell 5.1
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    Add-Type -AssemblyName System.IO.Compression.FileSystem

    $sursa = if ($env:JOC_SURSA) { $env:JOC_SURSA } else { 'https://github.com/seba212021-max/joc-Run-ceas/releases/latest/download' }
    $folder = if ($env:JOC_FOLDER) { $env:JOC_FOLDER } else { Join-Path ([Environment]::GetFolderPath('Desktop')) 'JocCeas' }
    $folder = [IO.Path]::GetFullPath($folder)
    $nou = Join-Path $folder '.nou'      # pe acelasi disc, ca inlocuirea de la final sa fie doar o redenumire
    $fisiere = 'JocCeas.ipa', 'Proiect.zip'
    New-Item -ItemType Directory -Force -Path $folder | Out-Null
    if (Test-Path -LiteralPath $nou) { Remove-Item -Recurse -Force -LiteralPath $nou }
    New-Item -ItemType Directory -Path $nou | Out-Null
    try {
        Write-Host "`n  Jocul pentru ceas -> $folder" -ForegroundColor DarkYellow
        Write-Host '  1/3 Descarc...'
        try {
            foreach ($f in @('SHA256SUMS.txt') + $fisiere) {
                Invoke-WebRequest -UseBasicParsing -Uri "$sursa/$f" -OutFile (Join-Path $nou $f)
            }
        } catch { throw "Nu am putut descarca. Verifica internetul si ruleaza din nou comanda. Detalii: $($_.Exception.Message)" }

        Write-Host '  2/3 Verific fisierele...'
        $sume = @{}
        foreach ($linie in Get-Content -LiteralPath (Join-Path $nou 'SHA256SUMS.txt')) {
            if ($linie -match '^([0-9a-fA-F]{64})\s+\*?(.+)$') { $sume[$Matches[2].Trim()] = $Matches[1] }
        }
        foreach ($f in $fisiere) {
            $gasit = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $nou $f)).Hash
            if (-not $sume[$f] -or $sume[$f] -ne $gasit) { throw "Fisierul $f este incomplet sau modificat. Ruleaza din nou comanda." }
        }
        $zip = [IO.Compression.ZipFile]::OpenRead((Join-Path $nou 'JocCeas.ipa'))
        try { $nume = @($zip.Entries | ForEach-Object { $_.FullName }) } finally { $zip.Dispose() }
        if (-not ($nume -like 'Payload/*.app/Info.plist') -or -not ($nume -like 'Payload/*.app/Watch/*.app/Info.plist')) {
            throw 'Pachetul nu contine si aplicatia de iPhone, si pe cea de ceas.'
        }
        [IO.Compression.ZipFile]::ExtractToDirectory((Join-Path $nou 'Proiect.zip'), (Join-Path $nou 'Proiect'))

        Write-Host '  3/3 Pun totul in folder...'
        $vechi = Join-Path $folder 'Proiect'
        if (Test-Path -LiteralPath $vechi) { Remove-Item -Recurse -Force -LiteralPath $vechi }
        Move-Item -LiteralPath (Join-Path $nou 'Proiect') -Destination $vechi
        Move-Item -Force -LiteralPath (Join-Path $nou 'JocCeas.ipa') -Destination (Join-Path $folder 'JocCeas.ipa')
        New-Item -ItemType Directory -Force -Path (Join-Path $folder 'Setari') | Out-Null
        foreach ($f in 'Instaleaza.cmd', 'Reinnoieste.cmd', 'CITESTE.txt') {
            $de = Join-Path $vechi "pachet-acasa\$f"
            if (Test-Path -LiteralPath $de) { Copy-Item -Force -LiteralPath $de -Destination (Join-Path $folder $f) }
        }

        Write-Host "`n  Gata, fisierele sunt verificate." -ForegroundColor Green
        Write-Host '  Acum da dublu-click pe Instaleaza (sau pe Reinnoieste, daca jocul e deja pe ceas).'
        Write-Host ''
    } finally { Remove-Item -Recurse -Force -LiteralPath $nou -ErrorAction SilentlyContinue }
    if (-not $env:JOC_TEST) { Invoke-Item -LiteralPath $folder }
}

try { Get-JocCeas } catch {
    Write-Host "`n  $($_.Exception.Message)`n" -ForegroundColor Red
    if ($env:JOC_TEST) { throw }
}
