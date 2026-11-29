# Regénère le build Angular (dans ../../dotnet_api/wwwroot, voir outputPath dans angular.json)
# puis le build de l'API .NET.
# Usage: .\build.ps1 [-Configuration Release|Staging] [-SkipAngular] [-SkipDotnet]
param(
    [ValidateSet('Release', 'Staging')][string]$Configuration = 'Release',
    [switch]$SkipAngular,
    [switch]$SkipDotnet
)

$ErrorActionPreference = 'Stop'
$frontend = $PSScriptRoot
$api = Join-Path $frontend '..\..\dotnet_api' | Resolve-Path

function Invoke-Step($dir, $label, [scriptblock]$command) {
    Write-Host "==> $label" -ForegroundColor Cyan
    Push-Location $dir
    try {
        & $command
        if ($LASTEXITCODE -ne 0) { throw "$label a échoué (code $LASTEXITCODE)" }
    }
    finally { Pop-Location }
}

if (-not $SkipAngular) {
    if ($Configuration -eq 'Release') 
	{ 
		#'production' 
		Invoke-Step $frontend "Build Angular (production)" { npm run build -- --configuration 'production' }
	} else 
	{ 
		#'staging' 
		Invoke-Step $frontend "Build Angular (staging)" { ng build --configuration=staging --output-path=C:\dev\liste_course\staging --output-hashing=all }
	}
}

if (-not $SkipDotnet) {
    #Invoke-Step $api "Build .NET ($Configuration)" { dotnet build -c $Configuration --nologo }
	$Configuration = 'Release'
    Invoke-Step $api "Build .NET ($Configuration)" { dotnet publish -p:PublishProfile=FolderProfile -c $Configuration --nologo }
}

Write-Host 'Build terminé.' -ForegroundColor Green
