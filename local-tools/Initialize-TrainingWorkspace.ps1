# Creates local PowerShell training folders and moves Desktop\Powershell if present
$SourcePath = Join-Path -Path $env:USERPROFILE -ChildPath "OneDrive\Desktop\Powershell"
$TargetRoot = "C:\Training"

New-Item -Path $TargetRoot -ItemType Directory -Force -WhatIf

if (Test-Path -Path $SourcePath) {
    Move-Item -Path $SourcePath -Destination $TargetRoot -Force -WhatIf
}
else {
    Write-Host "Source folder not found. Creating a fresh folder instead..." -ForegroundColor Yellow
    New-Item -Path (Join-Path -Path $TargetRoot -ChildPath "Powershell") -ItemType Directory -Force -WhatIf
}

New-Item -Path (Join-Path -Path $TargetRoot -ChildPath "VSscripts") -ItemType Directory -Force -WhatIf
