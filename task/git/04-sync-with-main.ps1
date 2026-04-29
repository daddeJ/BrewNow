param(
    [string]$TargetBranch = ""
)

$ErrorActionPreference = "Stop"

if (-not (git rev-parse --is-inside-work-tree 2>$null)) {
    Write-Host "Not a git repository."
    exit 1
}

if ([string]::IsNullOrWhiteSpace($TargetBranch)) {
    $TargetBranch = git branch --show-current
}

Write-Host "Fetching latest changes..."
git fetch origin

Write-Host "Updating local main..."
git checkout main
git pull origin main

Write-Host "Switching back to $TargetBranch"
git checkout $TargetBranch

Write-Host "Rebasing $TargetBranch onto main..."
git rebase main

Write-Host "Sync complete. If branch was already pushed, update remote with:"
Write-Host "git push --force-with-lease"
