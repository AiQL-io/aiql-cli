# Install the aiql CLI from https://github.com/AiQL-io/aiql-cli/releases
# Usage:
#   irm https://github.com/AiQL-io/aiql-cli/releases/latest/download/install.ps1 | iex
$ErrorActionPreference = "Stop"

$Repo = if ($env:AIQL_UPDATE_REPO) { $env:AIQL_UPDATE_REPO } else { "AiQL-io/aiql-cli" }
$GithubApi = if ($env:AIQL_UPDATE_API_URL) { $env:AIQL_UPDATE_API_URL.TrimEnd("/") } else { "https://api.github.com" }
$GithubDl = if ($env:AIQL_UPDATE_BASE_URL) { $env:AIQL_UPDATE_BASE_URL.TrimEnd("/") } else { "https://github.com" }
$BinDir = if ($env:AIQL_INSTALL_DIR) {
    $env:AIQL_INSTALL_DIR
} elseif ($env:CARGO_HOME) {
    Join-Path $env:CARGO_HOME "bin"
} else {
    Join-Path $env:USERPROFILE ".cargo\bin"
}
$Tag = $env:AIQL_VERSION

if ([System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture -ne [System.Runtime.InteropServices.Architecture]::X64) {
    throw "Unsupported architecture. aiql Windows releases are x86_64 only."
}

$ArchiveName = "aiql-cli-x86_64-pc-windows-msvc.zip"
$ChecksumName = "$ArchiveName.sha256"

if (-not $Tag) {
    $headers = @{
        "Accept" = "application/vnd.github+json"
        "User-Agent" = "aiql-install"
    }
    $latest = Invoke-RestMethod -Headers $headers -Uri "$GithubApi/repos/$Repo/releases/latest"
    $Tag = $latest.tag_name
    if (-not $Tag) { throw "Could not resolve latest release tag." }
}

$Base = "$GithubDl/$Repo/releases/download/$Tag"
$Tmp = New-Item -ItemType Directory -Path ([System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), [guid]::NewGuid().ToString()))

try {
    Write-Host "Downloading aiql $Tag (x86_64-pc-windows-msvc)..."
    $ArchivePath = Join-Path $Tmp $ArchiveName
    $ChecksumPath = Join-Path $Tmp $ChecksumName
    Invoke-WebRequest -Uri "$Base/$ArchiveName" -OutFile $ArchivePath
    Invoke-WebRequest -Uri "$Base/$ChecksumName" -OutFile $ChecksumPath

    $Expected = ((Get-Content -Raw $ChecksumPath) -split "\s+")[0].Trim().ToLowerInvariant()
    if ($Expected.Length -ne 64) { throw "Could not parse SHA-256 from $ChecksumName" }

    $sha = [System.Security.Cryptography.SHA256]::Create()
    $stream = [System.IO.File]::OpenRead($ArchivePath)
    try {
        $Actual = ([BitConverter]::ToString($sha.ComputeHash($stream))).Replace("-", "").ToLowerInvariant()
    } finally {
        $stream.Dispose()
        $sha.Dispose()
    }
    if ($Actual -ne $Expected) {
        throw "SHA-256 mismatch for $ArchiveName (expected $Expected, got $Actual)"
    }

    Expand-Archive -Path $ArchivePath -DestinationPath $Tmp -Force
    # Prefer a root aiql.exe; otherwise accept cargo-dist nested layouts.
    $Binary = Join-Path $Tmp "aiql.exe"
    if (-not (Test-Path $Binary)) {
        $found = Get-ChildItem -Path $Tmp -Recurse -File -Filter aiql.exe | Select-Object -First 1
        if ($null -eq $found) { throw "Archive did not contain aiql.exe" }
        $Binary = $found.FullName
    }

    New-Item -ItemType Directory -Force -Path $BinDir | Out-Null
    Copy-Item -Force $Binary (Join-Path $BinDir "aiql.exe")
    Write-Host "Installed aiql to $(Join-Path $BinDir 'aiql.exe')"
    if (-not (($env:PATH -split ";") -contains $BinDir)) {
        Write-Host "Add $BinDir to your PATH, then run: aiql --help"
    }
    Write-Host "Next: aiql login"
} finally {
    Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
}
