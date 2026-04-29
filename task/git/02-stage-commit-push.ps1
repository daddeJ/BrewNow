param(
    [Parameter(Mandatory = $true)]
    [string]$Message,

    [string]$Branch = "",

    [switch]$All
)

$ErrorActionPreference = "Stop"

if (-not (git rev-parse --is-inside-work-tree 2>$null)) {
    Write-Host "Not a git repository."
    exit 1
}

if ([string]::IsNullOrWhiteSpace($Branch)) {
    $Branch = git branch --show-current
}

Write-Host "Using branch: $Branch"

if ($All) {
    Write-Host "Staging all changes..."
    git add -A
} else {
    Write-Host "Staging tracked and untracked changes in current directory..."
    git add .
}

$staged = git diff --cached --name-only
if (-not $staged) {
    Write-Host "No staged changes detected. Nothing to commit."
    exit 0
}

Write-Host "Committing staged files..."
git commit -m "$Message"

Write-Host "Pushing to origin/$Branch..."
git push -u origin $Branch

Write-Host "Done."
