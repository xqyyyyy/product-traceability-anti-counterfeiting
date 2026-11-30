# Build submission zip without secrets or node_modules.
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$stagingName = "21314777_XIE_Qinyan_CSIT5760_FinalProject"
$staging = Join-Path $root $stagingName
$zipPath = Join-Path $root ($stagingName + ".zip")

if (Test-Path $staging) { Remove-Item -Recurse -Force $staging }
if (Test-Path $zipPath) { Remove-Item -Force $zipPath }
New-Item -ItemType Directory -Path $staging | Out-Null

$copyMap = @(
  @{ Src = "CSIT5760_Final_Project_Report.docx"; Dst = "report.docx" },
  @{ Src = "README.md"; Dst = "README.md" },
  @{ Src = "contracts"; Dst = "contracts" },
  @{ Src = "tests"; Dst = "tests" },
  @{ Src = "scripts\deploy.js"; Dst = "deployment\deploy.js" },
  @{ Src = "scripts\compute-metadata-hash.js"; Dst = "deployment\compute-metadata-hash.js" },
  @{ Src = "hardhat.config.js"; Dst = "deployment\hardhat.config.js" },
  @{ Src = "package.json"; Dst = "deployment\package.json" },
  @{ Src = "deployment"; Dst = "deployment\info" },
  @{ Src = "audit"; Dst = "audit" },
  @{ Src = "screenshots"; Dst = "screenshots" },
  @{ Src = "metadata"; Dst = "metadata" },
  @{ Src = ".env.example"; Dst = ".env.example" },
  @{ Src = ".gitignore"; Dst = ".gitignore" }
)

foreach ($item in $copyMap) {
  $src = Join-Path $root $item.Src
  $dst = Join-Path $staging $item.Dst
  $dstParent = Split-Path -Parent $dst
  if (-not (Test-Path $dstParent)) { New-Item -ItemType Directory -Path $dstParent -Force | Out-Null }
  if (Test-Path $src -PathType Container) {
    Copy-Item -Recurse -Force $src $dst
  } elseif (Test-Path $src) {
    Copy-Item -Force $src $dst
  } else {
    Write-Warning "Missing: $($item.Src)"
  }
}

# Prefer PDF if already exported
$pdf = Join-Path $root "report.pdf"
if (Test-Path $pdf) {
  Copy-Item -Force $pdf (Join-Path $staging "report.pdf")
}

Compress-Archive -Path $staging -DestinationPath $zipPath -Force
Write-Host "Created $zipPath"
Write-Host "Remember: export Word report to report.pdf, complete Sepolia deploy/verify, then re-run this script."
