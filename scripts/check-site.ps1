$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$requiredPages = @(
    'index.html',
    'support/index.html',
    'privacy/index.html',
    'products/font-coverage/index.html',
    'products/hidden-characters/index.html',
    'products/word-review-ledger/index.html',
    'products/excel-review-ledger/index.html',
    'products/presentation-review-ledger/index.html',
    'privacy/font-coverage/index.html',
    'privacy/hidden-characters/index.html',
    'privacy/word-review-ledger/index.html',
    'privacy/excel-review-ledger/index.html',
    'privacy/presentation-review-ledger/index.html'
)

$errors = [System.Collections.Generic.List[string]]::new()

foreach ($relativePath in $requiredPages) {
    $path = Join-Path $root $relativePath
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        $errors.Add("Missing required page: $relativePath")
        continue
    }

    $html = Get-Content -LiteralPath $path -Raw
    if ($html -notmatch '<title>[^<]+</title>') {
        $errors.Add("Missing title: $relativePath")
    }
    if ($html -notmatch '<meta name="viewport"') {
        $errors.Add("Missing viewport meta: $relativePath")
    }
    if ($html -match '<script\b') {
        $errors.Add("Unexpected script tag: $relativePath")
    }

    $links = [regex]::Matches($html, '(?:href|src)="(/[^"]*)"')
    foreach ($match in $links) {
        $urlPath = $match.Groups[1].Value.Split('#')[0].Split('?')[0]
        if ([string]::IsNullOrWhiteSpace($urlPath) -or $urlPath -eq '/') {
            continue
        }

        $localRelative = $urlPath.TrimStart('/')
        $candidate = Join-Path $root $localRelative
        if ($urlPath.EndsWith('/')) {
            $candidate = Join-Path $candidate 'index.html'
        }
        if (-not (Test-Path -LiteralPath $candidate)) {
            $errors.Add("Broken local link in ${relativePath}: $urlPath")
        }
    }
}

$allHtml = Get-ChildItem -LiteralPath $root -Recurse -Filter '*.html' | Get-Content -Raw
$joinedHtml = $allHtml -join "`n"
foreach ($forbidden in @('google-analytics', 'googletagmanager', 'clarity.ms', 'facebook.net', '<script')) {
    if ($joinedHtml -match [regex]::Escape($forbidden)) {
        $errors.Add("Forbidden tracking or script marker found: $forbidden")
    }
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Error $_ }
    exit 1
}

Write-Host "Site check passed: $($requiredPages.Count) required pages, local links, and no scripts or tracking markers."
