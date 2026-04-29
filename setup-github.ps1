<#
.SYNOPSIS
    Create GitHub repos and push demo content using gh CLI + GitHub API.
.PARAMETER Owner
    GitHub username or org (e.g. 'owainow')
.PARAMETER Visibility
    Repo visibility: public or private. Default: public.
#>
param(
    [Parameter(Mandatory)]
    [string]$Owner,

    [ValidateSet("public", "private")]
    [string]$Visibility = "public"
)

$ErrorActionPreference = 'Stop'
$contentDir = Join-Path $PSScriptRoot "github-content"

$repos = @(
    @{ Name = "api-design-standards";  Desc = "Organisation API design conventions - versioning, error handling, naming" },
    @{ Name = "terraform-modules";     Desc = "Shared Terraform modules - naming, monitoring, ACR" },
    @{ Name = "onboarding-guide";      Desc = "New developer onboarding checklist and guides" }
)

Write-Host ""
Write-Host "  ================================================================" -ForegroundColor Cyan
Write-Host "  GitHub Demo Setup — Owner: $Owner" -ForegroundColor Cyan
Write-Host "  ================================================================" -ForegroundColor Cyan
Write-Host ""

foreach ($repo in $repos) {
    $repoName = $repo.Name
    $sourceDir = Join-Path $contentDir $repoName

    Write-Host "  [$repoName] " -NoNewline -ForegroundColor Cyan

    # Create repo if it doesn't exist
    $existing = gh repo view "$Owner/$repoName" --json name 2>$null
    if (-not $existing) {
        gh repo create "$Owner/$repoName" --"$Visibility" --description $repo.Desc 2>$null
        Write-Host "created " -NoNewline -ForegroundColor Green
    } else {
        Write-Host "exists " -NoNewline -ForegroundColor DarkYellow
    }

    # Collect all files to push via the Git Trees/Commits API
    $blobs = @()
    Get-ChildItem -Path $sourceDir -Recurse -File | ForEach-Object {
        $relativePath = $_.FullName.Substring($sourceDir.Length + 1).Replace('\', '/')
        $content = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($_.FullName))
        # Create blob
        $blobJson = @{ content = $content; encoding = "base64" } | ConvertTo-Json
        $blob = $blobJson | gh api "repos/$Owner/$repoName/git/blobs" --method POST --input - 2>$null | ConvertFrom-Json
        $blobs += @{ path = $relativePath; mode = "100644"; type = "blob"; sha = $blob.sha }
    }

    # Check if repo has any commits
    $mainRef = gh api "repos/$Owner/$repoName/git/ref/heads/main" 2>$null | ConvertFrom-Json
    
    if ($mainRef.object) {
        Write-Host "— already has content, skipping." -ForegroundColor DarkYellow
        continue
    }

    # Create tree
    $treeJson = @{ tree = $blobs } | ConvertTo-Json -Depth 10
    $tree = $treeJson | gh api "repos/$Owner/$repoName/git/trees" --method POST --input - 2>$null | ConvertFrom-Json

    # Create commit
    $commitJson = @{ message = "Add demo content"; tree = $tree.sha; parents = @() } | ConvertTo-Json
    $commit = $commitJson | gh api "repos/$Owner/$repoName/git/commits" --method POST --input - 2>$null | ConvertFrom-Json

    # Create main ref
    $refJson = @{ ref = "refs/heads/main"; sha = $commit.sha } | ConvertTo-Json
    $null = $refJson | gh api "repos/$Owner/$repoName/git/refs" --method POST --input - 2>$null

    Write-Host "— content pushed." -ForegroundColor Green
}

Write-Host ""
Write-Host "  ================================================================" -ForegroundColor Green
Write-Host "  Done! All GitHub repos set up." -ForegroundColor Green
Write-Host "  ================================================================" -ForegroundColor Green
Write-Host ""
