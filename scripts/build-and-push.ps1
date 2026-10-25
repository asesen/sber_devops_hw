# Build the application image and push it to a container registry.
# Usage:
#   docker login ghcr.io
#   .\scripts\build-and-push.ps1 ghcr.io/<user>/sber-devops-app 1.0.0

param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Image,

    [Parameter(Position = 1)]
    [string]$Tag = "1.0.0"
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)

docker build --target runtime -t "${Image}:${Tag}" $Root
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

docker push "${Image}:${Tag}"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Output "Pushed ${Image}:${Tag}"
