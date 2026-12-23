$ErrorActionPreference = "Stop"

$repoUrl = "https://github.com/SofiaRedmond/Bedrock4DGeometryCompat.git"
$sourceDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$workDir = Join-Path $env:TEMP ("Bedrock4DGeometryCompat-publish-" + [guid]::NewGuid().ToString("N"))

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "Git was not found. Install Git for Windows, then run this script again."
}

Write-Host "Cloning the empty target repository..."
git clone $repoUrl $workDir
if ($LASTEXITCODE -ne 0) { throw "git clone failed." }

# The repository is expected to be empty. Create its initial main branch.
git -C $workDir checkout -B main
if ($LASTEXITCODE -ne 0) { throw "Could not prepare the main branch." }

Get-ChildItem -LiteralPath $sourceDir -Force | Where-Object { $_.Name -ne ".git" } | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination $workDir -Recurse -Force
}

git -C $workDir add --all
if ($LASTEXITCODE -ne 0) { throw "git add failed." }
git -C $workDir -c user.name="Bedrock4DGeometryCompat setup" -c user.email="noreply@github.com" commit -m "Add initial Bedrock 4D geometry compatibility prototype"
if ($LASTEXITCODE -ne 0) { throw "git commit failed." }

git -C $workDir push -u origin main
if ($LASTEXITCODE -ne 0) { throw "git push failed. Check GitHub authentication and repository permissions." }

Write-Host "Published. GitHub Actions should start the Windows build automatically:"
Write-Host "https://github.com/SofiaRedmond/Bedrock4DGeometryCompat/actions"
