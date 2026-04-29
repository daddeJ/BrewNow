param(
    [string]$Message = "Add developer git task scripts and usage guide",
    [string]$Files = "task/git README.md",
    [switch]$Run
)

$ErrorActionPreference = "Stop"

if (-not (git rev-parse --is-inside-work-tree 2>$null)) {
    Write-Host "Not a git repository."
    exit 1
}

$branch = git branch --show-current
if ([string]::IsNullOrWhiteSpace($branch)) {
    $branch = "main"
}

$commands = @(
    "git status --short",
    "git add $Files",
    "git commit -m \"$Message\"",
    "git push -u origin $branch"
)

Write-Host "Git muscle-memory drill"
Write-Host ""
Write-Host "Type these commands manually to build repetition:"
$commands | ForEach-Object { Write-Host $_ }
Write-Host ""

if (-not $Run) {
    Write-Host "Tip: run with -Run to execute the same sequence automatically."
    exit 0
}

Write-Host "Running drill commands..."

git status --short

if ([string]::IsNullOrWhiteSpace($Files)) {
    git add .
} else {
    git add $Files.Split(' ')
}

$staged = git diff --cached --name-only
if (-not $staged) {
    Write-Host "No staged changes detected. Nothing to commit."
    exit 0
}

git commit -m "$Message"
git push -u origin $branch

Write-Host "Drill complete."
