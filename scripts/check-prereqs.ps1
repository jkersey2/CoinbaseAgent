Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Test-Command {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name
    )

    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

function Write-Status {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Label,
        [Parameter(Mandatory = $true)]
        [bool]$Installed,
        [string]$Detail = ""
    )

    $state = if ($Installed) { "OK" } else { "MISSING" }
    if ($Detail) {
        Write-Host ("{0,-18} {1,-8} {2}" -f $Label, $state, $Detail)
    }
    else {
        Write-Host ("{0,-18} {1}" -f $Label, $state)
    }
}

$gitInstalled = Test-Command -Name "git"
$dockerInstalled = Test-Command -Name "docker"
$dockerDesktopExe = "C:\Program Files\Docker\Docker\Docker Desktop.exe"
$dockerCliExe = "C:\Program Files\Docker\Docker\resources\bin\docker.exe"
if (-not $dockerInstalled) {
    $dockerInstalled = (Test-Path $dockerDesktopExe) -or (Test-Path $dockerCliExe)
}
$wslInstalled = Test-Command -Name "wsl.exe"
$ubuntuInstalled = $false
$ubuntuPackageInstalled = $false
$ubuntuDetail = "Hummingbot docs say to run commands inside Ubuntu"
$virtualizationEnabled = $false
$rebootPending = $false

if ($wslInstalled) {
    try {
        $listOutput = & wsl.exe --list --verbose 2>$null | Out-String
        $listOutput = $listOutput -replace "`0", ""
        if ($listOutput -match "Ubuntu") {
            $ubuntuInstalled = $true
        }
    }
    catch {
        $ubuntuInstalled = $false
    }
}

try {
    $ubuntuPackage = Get-AppxPackage *Ubuntu* -ErrorAction SilentlyContinue | Select-Object -First 1
    $ubuntuPackageInstalled = $null -ne $ubuntuPackage
}
catch {
    $ubuntuPackageInstalled = $false
}

try {
    $cpu = Get-CimInstance -ClassName Win32_Processor | Select-Object -First 1
    if ($null -ne $cpu) {
        $virtualizationEnabled = [bool]$cpu.VirtualizationFirmwareEnabled
    }
}
catch {
    $virtualizationEnabled = $false
}

try {
    $rebootKey = Get-ChildItem "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\" -ErrorAction Stop |
        Where-Object { $_.PSChildName -eq "RebootPending" }
    $rebootPending = $null -ne $rebootKey
}
catch {
    $rebootPending = $false
}

if (-not $ubuntuInstalled -and $ubuntuPackageInstalled -and $rebootPending) {
    $ubuntuInstalled = $true
    $ubuntuDetail = "Ubuntu package is installed; reboot required before WSL can use it"
}

Write-Host ""
Write-Host "Hummingbot Windows prerequisite check"
Write-Host "Workspace: C:\proj\CoinbaseAgent"
Write-Host ""

Write-Status -Label "Git" -Installed $gitInstalled -Detail "Required for cloning Hummingbot"
Write-Status -Label "Docker Desktop" -Installed $dockerInstalled -Detail "Required for Hummingbot Client on Windows"
Write-Status -Label "WSL" -Installed $wslInstalled -Detail "Needed for the supported Ubuntu workflow"
Write-Status -Label "Ubuntu distro" -Installed $ubuntuInstalled -Detail $ubuntuDetail
Write-Status -Label "CPU virtualization" -Installed $virtualizationEnabled -Detail "Docker Desktop needs virtualization enabled in BIOS/UEFI"
Write-Status -Label "Reboot pending" -Installed (-not $rebootPending) -Detail "WSL changes do not apply until after reboot"

Write-Host ""
Write-Host "Recommended next actions:"

if (-not $dockerInstalled) {
    Write-Host "- Install Docker Desktop and enable WSL2 integration."
}

if (-not $wslInstalled) {
    Write-Host "- Install WSL2."
}
elseif (-not $ubuntuInstalled) {
    Write-Host "- Install Ubuntu in WSL. Example: wsl --install -d Ubuntu"
}

if (-not $virtualizationEnabled) {
    Write-Host "- Reboot into BIOS/UEFI and enable AMD-V/SVM virtualization."
}

if ($rebootPending) {
    Write-Host "- Reboot Windows before trying to start WSL or Docker Desktop."
}

if (-not $gitInstalled) {
    Write-Host "- Install Git for Windows."
}

if ($gitInstalled -and $dockerInstalled -and $wslInstalled -and $ubuntuInstalled -and $virtualizationEnabled -and -not $rebootPending) {
    Write-Host "- Open the Ubuntu terminal and follow docs/hummingbot-windows-mvp.md"
}
else {
    Write-Host "- After installing the missing items, re-run this script."
}

Write-Host ""
Write-Host "Important note:"
Write-Host "- Start with kraken_paper_trade. The Hummingbot Coinbase connector does not currently support paper trading."
