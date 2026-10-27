param(
    [Parameter(Mandatory = $true)]
    [string]$Image
)

Set-Location $PSScriptRoot
docker build -t $Image .
docker push $Image
