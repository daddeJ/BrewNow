# Developer Git Task Guide

This folder contains practical scripts to guide a developer through common Git activities in this repository.

## What is included

- 01-initialize-and-check.ps1: verifies git setup and remote
- 02-stage-commit-push.ps1: stages files, commits, and pushes
- 03-create-feature-branch.ps1: creates and pushes a feature branch
- 04-sync-with-main.ps1: updates local branch from main safely
- 05-muscle-memory-drills.ps1: prints and optionally runs repeatable command drills

## Usage

Run scripts from the repository root in PowerShell.

Example:

powershell -ExecutionPolicy Bypass -File .\task\git\02-stage-commit-push.ps1 -Message "Add monthly task checklist"

## Suggested daily workflow

1. Create a feature branch
2. Work on files
3. Stage only intended files
4. Commit with a clear message
5. Push branch and open PR
6. Sync with main regularly

## Muscle memory command drill

Use this exact sequence until it becomes automatic:

git status --short
git add task/git README.md
git commit -m "Add developer git task scripts and usage guide"
git push -u origin main

Practice variants:

git add .
git commit -m "Update task folder git guide"
git push

git add task/git/05-muscle-memory-drills.ps1
git commit -m "Add git command drills"
git push

Scripted drill helper:

powershell -ExecutionPolicy Bypass -File .\\task\\git\\05-muscle-memory-drills.ps1 -Message "Add developer git task scripts and usage guide"

## Notes

- These scripts avoid destructive commands.
- If there are no staged changes, commit and push are skipped with a helpful message.
- Use short and specific commit messages.
