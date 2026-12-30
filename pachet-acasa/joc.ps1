# Pregateste instalarea sau reinnoirea jocului pe iPhone si Apple Watch.
# Folosire: joc.ps1 instaleaza | reinnoieste
# Verifica PC-ul si cablul, descarca o data WatchBridge (versiune fixa, verificata prin suma), il porneste si spune ce ai de apasat.
# Nu cere, nu citeste si nu salveaza Apple ID sau parola: le scrii numai in WatchBridge.
# Textele sunt fara diacritice, ca sa arate bine in orice consola. JOC_TEST=1: nu porneste programe si nu pune intrebari.
param([ValidateSet('instaleaza', 'reinnoieste')][string]$Actiune = 'instaleaza', [string]$Folder)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$WB = @{
    Url  = 'https://github.com/AdminZachary/WatchBridge/releases/download/v0.1.10/watchbridge-windows.zip'
    Suma = '931E343EF139B33A1BCBC3872C30F1891AD31FFB6CAD402DDF46F6E77661526E'
    Nume = 'WatchBridge 0.1.10'
}
$Test = [bool]$env:JOC_TEST
if (-not $Folder) { $Folder = Split-Path (Split-Path $PSScriptRoot) }      # ...\JocCeas\Proiect\pachet-acasa
$Folder = [IO.Path]::GetFullPath($Folder)
$Ipa = Join-Path $Folder 'JocCeas.ipa'
$Setari = Join-Path $Folder 'Setari'
$Jurnal = Join-Path $Setari 'instalari.txt'

function Scrie($t, $c = 'Gray') { Write-Host "  $t" -ForegroundColor $c }
function Bine($t) { Scrie "[OK] $t" 'Green' }
function Atentie($t) { Scrie "[!]  $t" 'Yellow' }

function Test-Ipa {
    if (-not (Test-Path -LiteralPath $Ipa)) { throw "Lipseste $Ipa. Ruleaza intai comanda de descarcare din CITESTE.txt." }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    try { $z = [IO.Compression.ZipFile]::OpenRead($Ipa) } catch { throw 'JocCeas.ipa este stricat. Ruleaza din nou comanda de descarcare din CITESTE.txt.' }
    try { $n = @($z.Entries | ForEach-Object { $_.FullName }) } finally { $z.Dispose() }
    if (-not ($n -like 'Payload/*.app/Info.plist') -or -not ($n -like 'Payload/*.app/Watch/*.app/Info.plist')) { throw 'JocCeas.ipa nu contine si aplicatia de iPhone, si pe cea de ceas.' }
    Bine 'Jocul este intreg (iPhone + ceas).'
}

function Test-Windows {
    $v = [Environment]::OSVersion.Version
    if ($v.Build -ge 19045) { Bine "Windows este destul de nou ($($v.Build))." } else { Atentie "WatchBridge cere Windows 10 22H2 sau Windows 11. Aici este $($v.Build): actualizeaza Windows." }
}

# Legatura prin cablu o face serviciul Apple, care raspunde pe portul 27015.
function Test-Apple {
    $c = New-Object Net.Sockets.TcpClient
    try { $c.Connect('127.0.0.1', 27015); $da = $true } catch { $da = $false } finally { $c.Close() }
    if ($da) { Bine 'Legatura Apple pentru cablu merge.' } else { Atentie 'Lipseste legatura Apple. Instaleaza "Apple Devices" din Microsoft Store, porneste-l si lasa-l deschis.' }
    $da
}

function Test-Telefon {
    $t = @(Get-CimInstance Win32_PnPEntity -ErrorAction SilentlyContinue | Where-Object { $_.PNPDeviceID -like 'USB\VID_05AC*' -and $_.Name -match 'iPhone|Apple Mobile Device' })
    if ($t.Count) { Bine 'iPhone-ul este legat prin cablu.' } else { Atentie 'Nu vad iPhone-ul. Leaga-l prin cablu, deblocheaza-l si apasa "Ai incredere" (Trust) pe el.' }
    [bool]$t.Count
}

function Get-WatchBridge {
    $loc = Join-Path $Folder 'Unelte\WatchBridge-0.1.10'; $exe = Join-Path $loc 'WatchBridge.exe'
    if (-not (Test-Path -LiteralPath $exe)) {
        Scrie "Descarc $($WB.Nume) (13 MB, o singura data)..."
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        $zip = Join-Path ([IO.Path]::GetTempPath()) "wb-$([Guid]::NewGuid().ToString('N')).zip"; $nou = "$loc.nou"
        try {
            try { Invoke-WebRequest -UseBasicParsing -Uri $WB.Url -OutFile $zip } catch { throw "Nu am putut descarca WatchBridge. Verifica internetul. Detalii: $($_.Exception.Message)" }
            if ((Get-FileHash -Algorithm SHA256 -LiteralPath $zip).Hash -ne $WB.Suma) { throw 'WatchBridge descarcat nu este cel verificat. Nu il pornesc. Spune-i lui Claude.' }
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            if (Test-Path -LiteralPath $nou) { Remove-Item -Recurse -Force -LiteralPath $nou }
            [IO.Compression.ZipFile]::ExtractToDirectory($zip, $nou)
            if (Test-Path -LiteralPath $loc) { Remove-Item -Recurse -Force -LiteralPath $loc }
            Move-Item -LiteralPath $nou -Destination $loc
        } finally { Remove-Item -Force -LiteralPath $zip -ErrorAction SilentlyContinue; Remove-Item -Recurse -Force -LiteralPath $nou -ErrorAction SilentlyContinue }
    }
    Bine "$($WB.Nume) este pregatit."
    $exe
}

function Show-Pasi {
    Write-Host ''
    if ($Actiune -eq 'instaleaza') {
        Scrie 'CE FACI IN WATCHBRIDGE (prima data):' 'Cyan'
        Scrie '1. Daca Windows avertizeaza: More info > Run anyway. Programul nu e semnat, dar l-am verificat.'
        Scrie '2. Alege iPhone-ul. Asociaza ceasul si confirma pe ceas ca ai incredere.'
        Scrie '3. Cere Developer Mode. Pe ceas: Settings > Privacy & Security > Developer Mode, porneste-l,'
        Scrie '   lasa ceasul sa reporneasca si confirma. Apoi in program: Check again.'
        Scrie '4. Intra cu Apple ID-ul tau, direct in program. Foloseste mereu acelasi.'
        Scrie '5. Alege JocCeas.ipa (calea e deja copiata: Ctrl+V) si porneste semnarea si instalarea.'
        Scrie '6. Pe iPhone: Settings > General > VPN & Device Management > Apple ID-ul tau > Trust.'
        Scrie '   Porneste si aici Developer Mode, din Settings > Privacy & Security.'
        Scrie '7. Deschide Zori pe iPhone, apoi pe ceas.'
    } else {
        Scrie 'REINNOIRE. NU sterge jocul de pe ceas sau telefon: progresul sta in el.' 'Cyan'
        Scrie '1. In WatchBridge alege iPhone-ul. Intra cu ACELASI Apple ID, daca ti-l cere.'
        Scrie '2. Alege JocCeas.ipa (calea e deja copiata: Ctrl+V) si porneste instalarea, peste cea veche.'
        Scrie '3. Deschide Zori pe ceas. In Settings trebuie sa scrie "6 days left" sau "7 days left".'
    }
    Write-Host ''
}

function Save-Data {
    New-Item -ItemType Directory -Force -Path $Setari | Out-Null
    $d = Get-Date; Add-Content -LiteralPath $Jurnal -Value ("{0:yyyy-MM-dd HH:mm} {1}" -f $d, $Actiune)
    Bine ("Gata. Jocul merge pana pe {0:dd.MM.yyyy, HH:mm}. Pana atunci porneste Reinnoieste." -f $d.AddDays(7))
}

try {
    Write-Host "`n  ZORI - $Actiune`n" -ForegroundColor DarkYellow
    if ($Actiune -eq 'reinnoieste' -and (Test-Path -LiteralPath $Jurnal)) {
        $u = Get-Content -LiteralPath $Jurnal | Where-Object { $_ -match '^\d{4}-\d\d-\d\d \d\d:\d\d' } | Select-Object -Last 1
        if ($u) { $e = [DateTime]::ParseExact($u.Substring(0, 16), 'yyyy-MM-dd HH:mm', [Globalization.CultureInfo]::InvariantCulture).AddDays(7); Scrie ("Ultima semnatura tine pana pe {0:dd.MM.yyyy, HH:mm}." -f $e) }
    }
    Test-Windows; Test-Ipa; $apple = Test-Apple; $tel = Test-Telefon; $exe = Get-WatchBridge
    if (-not $Test) {
        while (-not ($apple -and $tel)) {
            Write-Host ''
            if ((Read-Host '  Rezolva ce e cu galben, apoi apasa Enter (sau scrie S ca sa sari peste verificare)') -match '^[sS]') { break }
            $apple = Test-Apple; $tel = Test-Telefon
        }
    }
    Show-Pasi
    if ($Test) { exit 0 }
    try { Set-Clipboard -Value $Ipa } catch { Scrie "Fisierul: $Ipa" }
    Start-Process -FilePath $exe
    if ((Read-Host '  Dupa ce ai terminat: a pornit jocul pe ceas? (D/N)') -match '^[dDyY]') { Save-Data }
    else { Atentie 'Nu e nimic pierdut. Scrie-i lui Claude ce mesaj ai vazut in WatchBridge (Settings and logs > View logs), fara Apple ID si fara parola.' }
} catch {
    Write-Host "`n  $($_.Exception.Message)`n" -ForegroundColor Red
    if ($Test) { exit 1 }
}
if (-not $Test) { Read-Host '  Apasa Enter ca sa inchizi' | Out-Null }
