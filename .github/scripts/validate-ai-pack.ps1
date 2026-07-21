$ErrorActionPreference = "Stop"

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
$errors = [System.Collections.Generic.List[string]]::new()

function Add-ValidationError {
    param([string]$Message)
    $errors.Add($Message)
}

function Get-RelativeDisplayPath {
    param([string]$Path)
    return [System.IO.Path]::GetRelativePath($projectRoot, $Path).Replace("\", "/")
}

$requiredFiles = @(
    "README.md",
    "AGENTS.md",
    "project.godot",
    ".github/copilot-instructions.md",
    ".github/specs/PRODUCT.md",
    ".github/specs/GAMEPLAY.md",
    ".github/specs/MVP_SCOPE.md",
    ".github/architecture/OVERVIEW.md",
    ".github/rules/DEFINITION_OF_DONE.md"
)

foreach ($relativePath in $requiredFiles) {
    if (-not (Test-Path -LiteralPath (Join-Path $projectRoot $relativePath))) {
        Add-ValidationError "Missing required file: $relativePath"
    }
}

$instructionFiles = Get-ChildItem -LiteralPath (Join-Path $projectRoot ".github/instructions") -Filter "*.instructions.md" -File -Recurse
foreach ($file in $instructionFiles) {
    $content = Get-Content -LiteralPath $file.FullName -Raw
    if ($content -notmatch '(?ms)\A---\s*.*?^applyTo:\s*"[^\"]+"\s*$.*?^---\s*$') {
        Add-ValidationError "Instruction is missing valid applyTo frontmatter: $(Get-RelativeDisplayPath $file.FullName)"
    }
}

$skillDirectories = Get-ChildItem -LiteralPath (Join-Path $projectRoot ".github/skills") -Directory
foreach ($directory in $skillDirectories) {
    $skillPath = Join-Path $directory.FullName "SKILL.md"
    $metadataPath = Join-Path $directory.FullName "agents/openai.yaml"
    if (-not (Test-Path -LiteralPath $skillPath)) {
        Add-ValidationError "Skill is missing SKILL.md: $($directory.Name)"
        continue
    }
    if (-not (Test-Path -LiteralPath $metadataPath)) {
        Add-ValidationError "Skill is missing agents/openai.yaml: $($directory.Name)"
    }
    $content = Get-Content -LiteralPath $skillPath -Raw
    $escapedName = [regex]::Escape($directory.Name)
    if ($content -notmatch "(?ms)\A---\s*.*?^name:\s*$escapedName\s*$.*?^description:\s*\S.+$.*?^---\s*$") {
        Add-ValidationError "Skill frontmatter is invalid or name differs from directory: $($directory.Name)"
    }
    if ($content -match '\[TODO') {
        Add-ValidationError "Skill still contains a TODO placeholder: $($directory.Name)"
    }
}

$agentFiles = Get-ChildItem -LiteralPath (Join-Path $projectRoot ".github/agents") -Filter "*.agent.md" -File
foreach ($file in $agentFiles) {
    $content = Get-Content -LiteralPath $file.FullName -Raw
    if ($content -notmatch '(?ms)\A---\s*.*?^description:\s*\S.+$.*?^tools:\s*\[[^\]]+\]\s*$.*?^---\s*$') {
        Add-ValidationError "Agent frontmatter requires description and tools: $(Get-RelativeDisplayPath $file.FullName)"
    }
}

$promptFiles = Get-ChildItem -LiteralPath (Join-Path $projectRoot ".github/prompts") -Filter "*.prompt.md" -File
foreach ($file in $promptFiles) {
    $content = Get-Content -LiteralPath $file.FullName -Raw
    if ($content -notmatch '(?ms)\A---\s*.*?^description:\s*\S.+$.*?^agent:\s*\S.+$.*?^---\s*$') {
        Add-ValidationError "Prompt frontmatter requires description and agent: $(Get-RelativeDisplayPath $file.FullName)"
    }
}

$jsonFiles = Get-ChildItem -LiteralPath $projectRoot -Filter "*.json" -File -Recurse |
    Where-Object { $_.FullName -notmatch '[\\/]\.godot[\\/]' }
foreach ($file in $jsonFiles) {
    try {
        $null = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json
    }
    catch {
        Add-ValidationError "Invalid JSON in $(Get-RelativeDisplayPath $file.FullName): $($_.Exception.Message)"
    }
}

$english = Get-Content -LiteralPath (Join-Path $projectRoot "localization/en.json") -Raw | ConvertFrom-Json
$french = Get-Content -LiteralPath (Join-Path $projectRoot "localization/fr.json") -Raw | ConvertFrom-Json
$englishKeys = @($english.PSObject.Properties.Name | Sort-Object)
$frenchKeys = @($french.PSObject.Properties.Name | Sort-Object)
$localeDifference = Compare-Object -ReferenceObject $englishKeys -DifferenceObject $frenchKeys
if ($localeDifference) {
    Add-ValidationError "Localization catalogs do not contain the same keys."
}

$markdownFiles = Get-ChildItem -LiteralPath $projectRoot -Filter "*.md" -File -Recurse |
    Where-Object { $_.FullName -notmatch '[\\/]\.godot[\\/]' }
foreach ($file in $markdownFiles) {
    $content = Get-Content -LiteralPath $file.FullName -Raw
    $matches = [regex]::Matches($content, '\[[^\]]+\]\(([^)]+)\)')
    foreach ($match in $matches) {
        $target = $match.Groups[1].Value.Trim('<', '>')
        if ($target -match '^(https?:|mailto:|#)') {
            continue
        }
        $pathWithoutAnchor = $target.Split('#')[0]
        if ([string]::IsNullOrWhiteSpace($pathWithoutAnchor)) {
            continue
        }
        $resolvedTarget = Join-Path $file.DirectoryName $pathWithoutAnchor
        if (-not (Test-Path -LiteralPath $resolvedTarget)) {
            Add-ValidationError "Broken Markdown link in $(Get-RelativeDisplayPath $file.FullName): $target"
        }
    }
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Error $_ }
    throw "AI pack validation failed with $($errors.Count) error(s)."
}

Write-Host "AI development pack validation passed."
Write-Host "Validated $($instructionFiles.Count) instructions, $($skillDirectories.Count) skills, $($agentFiles.Count) agents, and $($promptFiles.Count) prompts."

