param(
    [Parameter(Mandatory = $true)]
    [string]$Name
)

$ErrorActionPreference = "Stop"

if (-not (git rev-parse --is-inside-work-tree 2>$null)) {
    Write-Host "Not a git repository."
    exit 1
}

$cleanName = $Name.Trim().ToLower().Replace(" ", "-")
$branchName = "feature/$cleanName"

Write-Host "Fetching latest refs..."
git fetch origin

Write-Host "Switching to main and pulling latest..."
git checkout main
git pull origin main

Write-Host "Creating new branch: $branchName"
git checkout -b $branchName

Write-Host "Publishing branch to origin..."
git push -u origin $branchName

Write-Host "Feature branch ready: $branchName"
