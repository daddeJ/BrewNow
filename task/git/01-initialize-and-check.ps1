param(
    [string]$RemoteName = "origin"
)

$ErrorActionPreference = "Stop"

Write-Host "[1/4] Checking if current folder is a git repository..."
$insideRepo = git rev-parse --is-inside-work-tree 2>$null
if (-not $insideRepo) {
    Write-Host "Not a git repository. Run: git init"
    exit 1
}

Write-Host "[2/4] Showing current branch..."
$branch = git branch --show-current
Write-Host "Current branch: $branch"

Write-Host "[3/4] Checking remote '$RemoteName'..."
$remotes = git remote
if ($remotes -notcontains $RemoteName) {
    Write-Host "Remote '$RemoteName' not found."
    Write-Host "Add it with: git remote add $RemoteName <repo-url>"
    exit 1
}

git remote -v

Write-Host "[4/4] Checking working tree status..."
git status --short

Write-Host "Git setup check complete."
