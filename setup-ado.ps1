<#
.SYNOPSIS
    Push all ADO demo content to repos using the ADO REST API (no git credentials needed).
    Uses az CLI for auth tokens and REST API for initial pushes and wiki page creation.

.PARAMETER Org
    Azure DevOps organisation name (e.g. 'contoso')
#>
param(
    [Parameter(Mandatory)]
    [string]$Org
)

$ErrorActionPreference = 'Stop'
$scriptDir = $PSScriptRoot
$contentDir = Join-Path $scriptDir "ado-content"
$baseUrl = "https://dev.azure.com/$Org"

# Get an access token from az cli
function Get-AdoToken {
    az account get-access-token --resource "499b84ac-1321-427f-aa17-267ca6975798" --query accessToken -o tsv
}

function Invoke-AdoApi {
    param([string]$Method, [string]$Uri, $Body)
    $token = Get-AdoToken
    $headers = @{ Authorization = "Bearer $token"; "Content-Type" = "application/json" }
    $params = @{ Method = $Method; Uri = $Uri; Headers = $headers }
    if ($Body) { $params.Body = ($Body | ConvertTo-Json -Depth 20) }
    Invoke-RestMethod @params
}

# Recursively collect files from a local folder and return ADO push change objects
function Get-PushChanges {
    param([string]$LocalPath)
    $changes = @()
    Get-ChildItem -Path $LocalPath -Recurse -File | ForEach-Object {
        $relativePath = $_.FullName.Substring($LocalPath.Length).Replace('\', '/')
        $content = [System.IO.File]::ReadAllText($_.FullName)
        $changes += @{
            changeType = "add"
            item       = @{ path = $relativePath }
            newContent = @{ content = $content; contentType = "rawtext" }
        }
    }
    return $changes
}

# Define the project/repo structure
$projects = @(
    @{
        Name  = "platform-stdlib"
        Repos = @(
            @{ Name = "logging-wrapper";  Path = "platform-stdlib/logging-wrapper" },
            @{ Name = "auth-middleware";   Path = "platform-stdlib/auth-middleware" },
            @{ Name = "retry-handler";     Path = "platform-stdlib/retry-handler" }
        )
    },
    @{
        Name  = "infra-modules"
        Repos = @(
            @{ Name = "terraform-aks";         Path = "infra-modules/terraform-aks" },
            @{ Name = "bicep-container-apps";   Path = "infra-modules/bicep-container-apps" }
        )
    },
    @{
        Name  = "security-standards"
        Repos = @(
            @{ Name = "api-security-guidelines"; Path = "security-standards/api-security-guidelines" }
        )
    }
)

# Wiki pages to create in security-standards project
$wikiPages = @(
    @{ Title = "API Security Standards";          File = "api-security-standards.md" },
    @{ Title = "Data Classification Policy";      File = "data-classification-policy.md" },
    @{ Title = "ADR-001 Circuit Breaker Pattern"; File = "adr-001-circuit-breaker.md" }
)

Write-Host ""
Write-Host "  ================================================================" -ForegroundColor Cyan
Write-Host "  ADO Demo Setup — Organisation: $Org" -ForegroundColor Cyan
Write-Host "  ================================================================" -ForegroundColor Cyan
Write-Host ""

foreach ($project in $projects) {
    $projName = $project.Name
    Write-Host "  [$projName]" -ForegroundColor Yellow

    foreach ($repo in $project.Repos) {
        $repoName = $repo.Name
        $sourcePath = Join-Path $contentDir $repo.Path

        Write-Host "    [$repoName] " -NoNewline -ForegroundColor Cyan

        # Create repo if it doesn't exist (ignore 409 conflict)
        try {
            Invoke-AdoApi -Method POST -Uri "$baseUrl/$projName/_apis/git/repositories?api-version=7.1" `
                -Body @{ name = $repoName }
            Write-Host "created " -NoNewline -ForegroundColor Green
        } catch {
            if ($_.Exception.Response.StatusCode -ne 409) {
                Write-Host "repo exists " -NoNewline -ForegroundColor DarkYellow
            }
        }

        # Get repo ID
        $repoInfo = Invoke-AdoApi -Method GET -Uri "$baseUrl/$projName/_apis/git/repositories/${repoName}?api-version=7.1"
        $repoId = $repoInfo.id

        # Check if repo already has commits
        try {
            $refs = Invoke-AdoApi -Method GET -Uri "$baseUrl/$projName/_apis/git/repositories/$repoId/refs?api-version=7.1"
            if ($refs.count -gt 0) {
                Write-Host "— already has content, skipping." -ForegroundColor DarkYellow
                continue
            }
        } catch {}

        # Build the push payload (initial push with all files)
        $changes = Get-PushChanges -LocalPath $sourcePath
        $pushBody = @{
            refUpdates = @(@{
                name        = "refs/heads/main"
                oldObjectId = "0000000000000000000000000000000000000000"
            })
            commits    = @(@{
                comment = "Add demo content"
                changes = $changes
            })
        }

        try {
            Invoke-AdoApi -Method POST -Uri "$baseUrl/$projName/_apis/git/repositories/$repoId/pushes?api-version=7.1" `
                -Body $pushBody
            Write-Host "— content pushed." -ForegroundColor Green
        } catch {
            Write-Host "— push failed: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}

# --- Wiki setup for security-standards ---
Write-Host ""
Write-Host "  [Wiki] Setting up wiki in security-standards..." -ForegroundColor Yellow

$wikiDir = Join-Path $contentDir "wiki"

# Create project wiki
try {
    $wikiResult = Invoke-AdoApi -Method POST -Uri "$baseUrl/security-standards/_apis/wiki/wikis?api-version=7.1" `
        -Body @{ type = "projectWiki"; name = "security-standards.wiki"; projectId = "security-standards" }
    Write-Host "    Wiki created." -ForegroundColor Green
} catch {
    Write-Host "    Wiki may already exist — continuing." -ForegroundColor DarkYellow
}

foreach ($page in $wikiPages) {
    $pagePath = "/$($page.Title)"
    $content = Get-Content -Path (Join-Path $wikiDir $page.File) -Raw
    $encodedPath = [System.Uri]::EscapeDataString($pagePath)

    try {
        $token = Get-AdoToken
        $headers = @{ Authorization = "Bearer $token"; "Content-Type" = "application/json" }
        $body = @{ content = $content } | ConvertTo-Json -Depth 5
        Invoke-RestMethod -Method PUT `
            -Uri "$baseUrl/security-standards/_apis/wiki/wikis/security-standards.wiki/pages?path=$encodedPath&api-version=7.1" `
            -Headers $headers -Body $body
        Write-Host "    Page: $($page.Title) — created." -ForegroundColor Green
    } catch {
        Write-Host "    Page: $($page.Title) — $($_.Exception.Message)" -ForegroundColor DarkYellow
    }
}

Write-Host ""
Write-Host "  ================================================================" -ForegroundColor Green
Write-Host "  Done! All repos and wiki pages set up." -ForegroundColor Green
Write-Host "  ================================================================" -ForegroundColor Green
Write-Host ""
