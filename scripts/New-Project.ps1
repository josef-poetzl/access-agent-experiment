<#
.SYNOPSIS
    Sets up a project folder for one run: a configuration, one task, the test database.

.DESCRIPTION
    Everything comes from the given configuration (branch or tag) of this repository, not from the
    working tree:
    1. project/ of the configuration into the project folder, except tools.json (read by this script).
    2. task/ from tasks/<task>/ (ticket.md, environment.md with the paths filled in).
       prompt.md is not copied; it is shown at the end as the start prompt.
    3. Front end into the project folder, back end into the back-end folder; the front end's tables
       are linked to that back end (DAO, no Access window).
    4. Libraries listed in project/tools.json (kind "library") from their repositories into the
       project folder, without git history.
    5. msaccess-vcs export of the front end (<front end>.src) into the project folder; its options
       (vcs-options.json) allow the agent to run VBA code (vcs_run_vba), off by default.
    6. git repository with a start commit naming configuration, task and library states.
    7. Next to the project folder: the MCP configuration for Claude Code (mcp.claude.json) and
       setup-info.json.

    Local commands of the tools (where your MCP servers are installed) come from tools.local.json
    next to this repository's root; see scripts/tools.local.example.json.

.PARAMETER Config
    Branch or tag of this repository, e.g. config/<name> or config/<name>/v<n>. A branch that
    exists only on origin (fresh clone) is found too.

.PARAMETER Task
    Name of the task folder in tasks/, e.g. order-dashboard.

.PARAMETER ProjectFolder
    Project folder to create. Must not exist or must be empty. Must be in a trusted location.

.PARAMETER FrontEnd
    Path of the test database's front end (copied into the project folder, not changed).

.PARAMETER BackEnd
    Path of the test database's back end (copied into the back-end folder, not changed).

.PARAMETER BackEndFolder
    Folder for the back-end copy. Default: the project folder.

.PARAMETER ToolRef
    Branch per library: @{ <library> = '<branch>' }. For a library without an entry the script lists the
    branches of its repository and asks, suggesting the repository's default branch.

.EXAMPLE
    .\scripts\New-Project.ps1 -Config <configuration> -Task <task> -ProjectFolder <project folder> `
        -FrontEnd <path of the test front end> -BackEnd <path of the test back end>
#>
param(
    [Parameter(Mandatory)][string]$Config,
    [Parameter(Mandatory)][string]$Task,
    [Parameter(Mandatory)][string]$ProjectFolder,
    [Parameter(Mandatory)][string]$FrontEnd,
    [Parameter(Mandatory)][string]$BackEnd,
    [string]$BackEndFolder,
    [hashtable]$ToolRef = @{}
)

$ErrorActionPreference = 'Stop'
# Same behaviour whatever strict mode the caller has set (applies to this script only).
Set-StrictMode -Off
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path

function Invoke-Git {
    $out = & git @args 2>&1
    if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed: $out" }
    return $out
}

function Expand-RepoFolder([string]$Path, [string]$Target) {
    # A folder of the configuration (from git, not from the working tree), bytes unchanged.
    New-Item -ItemType Directory -Path $Target -Force | Out-Null
    $tar = Join-Path ([System.IO.Path]::GetTempPath()) "repo-$([guid]::NewGuid().ToString('N')).tar"
    Invoke-Git -C $RepoRoot archive --format=tar -o $tar "${configCommit}:$Path" | Out-Null
    & tar -xf $tar -C $Target
    if ($LASTEXITCODE -ne 0) { throw "Extracting $Path failed." }
    Remove-Item $tar
}

# --- 1. Checks -------------------------------------------------------------------------------
$configCommit = (& git -C $RepoRoot rev-parse --verify --quiet "$Config^{commit}")
# A fresh clone has only main as a local branch: the configuration branches are found on origin.
if (-not $configCommit) { $configCommit = (& git -C $RepoRoot rev-parse --verify --quiet "refs/remotes/origin/$Config^{commit}") }
if (-not $configCommit) { throw "Configuration not found in this repository: $Config" }
$taskTemp = Join-Path ([System.IO.Path]::GetTempPath()) "task-$([guid]::NewGuid().ToString('N'))"
try { Expand-RepoFolder "tasks/$Task" $taskTemp } catch { throw "Task not found in ${Config}: $Task" }
foreach ($f in 'ticket.md', 'environment.md', 'prompt.md') {
    if (-not (Test-Path (Join-Path $taskTemp $f))) { throw "Task '$Task' in $Config has no $f." }
}
$ticket = [System.IO.File]::ReadAllText((Join-Path $taskTemp 'ticket.md'), $Utf8NoBom)
$environment = [System.IO.File]::ReadAllText((Join-Path $taskTemp 'environment.md'), $Utf8NoBom)
$prompt = [System.IO.File]::ReadAllText((Join-Path $taskTemp 'prompt.md'), $Utf8NoBom)
Remove-Item $taskTemp -Recurse -Force
$tools = ((Invoke-Git -C $RepoRoot show "${configCommit}:project/tools.json") -join "`n" | ConvertFrom-Json).tools

foreach ($f in $FrontEnd, $BackEnd) { if (-not (Test-Path $f -PathType Leaf)) { throw "File not found: $f" } }
$ProjectFolder = [System.IO.Path]::GetFullPath($ProjectFolder)
if (-not $BackEndFolder) { $BackEndFolder = $ProjectFolder }
$BackEndFolder = [System.IO.Path]::GetFullPath($BackEndFolder)
if ((Test-Path $ProjectFolder) -and (Get-ChildItem $ProjectFolder -Force | Select-Object -First 1)) {
    throw "Project folder is not empty: $ProjectFolder"
}
$outputFolder = Split-Path $ProjectFolder -Parent
$feTarget = Join-Path $ProjectFolder (Split-Path $FrontEnd -Leaf)
$beTarget = Join-Path $BackEndFolder (Split-Path $BackEnd -Leaf)
if (Test-Path $beTarget) { throw "Back end exists already: $beTarget" }

$localFile = Join-Path $RepoRoot 'tools.local.json'
if (-not (Test-Path $localFile)) { throw "tools.local.json missing, see scripts\tools.local.example.json." }
$local = Get-Content $localFile -Raw | ConvertFrom-Json
$vcsCli = if ($local.'msaccess-vcs-cli') { [Environment]::ExpandEnvironmentVariables($local.'msaccess-vcs-cli') } else { 'msaccess-vcs' }
if (-not (Get-Command $vcsCli -ErrorAction SilentlyContinue)) { throw "msaccess-vcs CLI not found: $vcsCli" }

# Libraries: branch given or asked, checked against the remote repository before anything is created.
$libraries = @($tools | Where-Object { $_.kind -eq 'library' })
$libRefs = @{}
foreach ($lib in $libraries) {
    $ref = $ToolRef[$lib.name]
    if (-not $ref) {
        # The repository decides what is current: list its branches, suggest its default branch.
        $branches = @(& git ls-remote --heads $lib.repository | ForEach-Object { ($_ -split '\s+')[1] -replace '^refs/heads/', '' })
        $default = (& git ls-remote --symref $lib.repository HEAD | Where-Object { $_ -like 'ref:*' } |
            ForEach-Object { ($_ -split '\s+')[1] -replace '^refs/heads/', '' }) | Select-Object -First 1
        Write-Host "Branches of $($lib.name) ($($lib.repository)): $($branches -join ', ')"
        $answer = Read-Host "Branch of $($lib.name) [$default]"
        $ref = if ($answer) { $answer } else { $default }
    }
    $heads = & git ls-remote --heads $lib.repository $ref
    if ($LASTEXITCODE -ne 0 -or -not $heads) { throw "Branch '$ref' not found in $($lib.repository)" }
    $libRefs[$lib.name] = $ref
}

# --- 2. Project and task ---------------------------------------------------------------------
New-Item -ItemType Directory -Path $BackEndFolder -Force | Out-Null
Expand-RepoFolder 'project' $ProjectFolder
# tools.json is for this setup only (read above); the agents don't need it.
Remove-Item (Join-Path $ProjectFolder 'tools.json') -ErrorAction SilentlyContinue

# task/ of project/ holds placeholders; the task's own files replace them.
$taskFolder = Join-Path $ProjectFolder 'task'
Get-ChildItem $taskFolder -File | Remove-Item
$environment = $environment.Replace('{{FRONTEND_FILE}}', $feTarget).Replace('{{BACKEND_FILE}}', $beTarget)
$left = [regex]::Matches($environment, '\{\{\w+\}\}') | ForEach-Object Value
if ($left) { throw "Placeholder without value in environment.md: $($left -join ', ')" }
[System.IO.File]::WriteAllText((Join-Path $taskFolder 'ticket.md'), $ticket, $Utf8NoBom)
[System.IO.File]::WriteAllText((Join-Path $taskFolder 'environment.md'), $environment, $Utf8NoBom)

# --- 3. Test database ------------------------------------------------------------------------
Copy-Item $FrontEnd $feTarget
Copy-Item $BackEnd $beTarget
Set-ItemProperty -Path $feTarget, $beTarget -Name IsReadOnly -Value $false
$engine = New-Object -ComObject DAO.DBEngine.120
$db = $engine.OpenDatabase($feTarget)
$linked = 0
try {
    foreach ($t in @($db.TableDefs)) {
        if ($t.Connect -like ';DATABASE=*') { $t.Connect = ";DATABASE=$beTarget"; $t.RefreshLink(); $linked++ }
    }
}
finally { $db.Close(); [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($engine) }

# --- 4. Libraries ----------------------------------------------------------------------------
$libStates = [ordered]@{}
foreach ($lib in $libraries) {
    $ref = $libRefs[$lib.name]
    $clone = Join-Path ([System.IO.Path]::GetTempPath()) "lib-$($lib.name)-$([guid]::NewGuid().ToString('N'))"
    Invoke-Git clone --quiet --depth 1 --branch $ref $lib.repository $clone | Out-Null
    $commit = (Invoke-Git -C $clone rev-parse HEAD) | Select-Object -First 1
    $target = Join-Path $ProjectFolder $lib.target
    New-Item -ItemType Directory -Path $target -Force | Out-Null
    $libTar = "$clone.tar"
    Invoke-Git -C $clone archive --format=tar -o $libTar HEAD | Out-Null
    & tar -xf $libTar -C $target
    if ($LASTEXITCODE -ne 0) { throw "Extracting $($lib.name) failed." }
    Remove-Item $libTar
    Remove-Item $clone -Recurse -Force
    $libStates[$lib.name] = [ordered]@{ Repository = $lib.repository; Branch = $ref; Commit = $commit }
}

# --- 5. Source export of the front end -------------------------------------------------------
# msaccess-vcs writes <front end>.src next to the front end and leaves the Access instance it
# started open: close only that one (Access instances that ran before are left alone).
$accessBefore = @(Get-Process MSACCESS -ErrorAction SilentlyContinue | ForEach-Object Id)
$log = & $vcsCli export --full $feTarget $ProjectFolder 2>&1 | Out-String
$exportOk = ($LASTEXITCODE -eq 0) -and ($log -match 'Export complete')
foreach ($p in @(Get-Process MSACCESS -ErrorAction SilentlyContinue | Where-Object { $accessBefore -notcontains $_.Id })) {
    [void]$p.CloseMainWindow()
    for ($i = 0; $i -lt 60 -and -not $p.HasExited; $i++) { Start-Sleep -Milliseconds 500; $p.Refresh() }
    if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force }
}
if (-not $exportOk -or -not (Test-Path "$feTarget.src")) { throw "Export failed:`n$log" }
# Allow vcs_run_vba in this project (off by default in msaccess-vcs).
$vcsOptions = "$feTarget.src\vcs-options.json"
$optionsText = [System.IO.File]::ReadAllText($vcsOptions)
$optionsNew = $optionsText -replace '("McpAllowRunVBA"\s*:\s*)false', '${1}true'
if ($optionsNew -notmatch '"McpAllowRunVBA"\s*:\s*true') { throw "McpAllowRunVBA not found in $vcsOptions" }
[System.IO.File]::WriteAllText($vcsOptions, $optionsNew, (New-Object System.Text.UTF8Encoding($true)))

# --- 6. Start commit -------------------------------------------------------------------------
$configName = if ((& git -C $RepoRoot rev-parse --verify --quiet "refs/tags/$Config")) { "tag $Config" } else { $Config }
$message = @("Start: $configName ($($configCommit.Substring(0, 7))), task $Task")
if ($libStates.Count) { $message += ''; foreach ($k in $libStates.Keys) { $message += "${k}: $($libStates[$k].Branch) ($($libStates[$k].Commit.Substring(0, 7)))" } }
$env:GIT_AUTHOR_NAME = 'Setup'; $env:GIT_AUTHOR_EMAIL = 'setup@example.invalid'
$env:GIT_COMMITTER_NAME = 'Setup'; $env:GIT_COMMITTER_EMAIL = 'setup@example.invalid'
try {
    Invoke-Git -C $ProjectFolder -c init.defaultBranch=main init --quiet | Out-Null
    Invoke-Git -C $ProjectFolder config core.autocrlf false | Out-Null
    Invoke-Git -C $ProjectFolder add --all | Out-Null
    Invoke-Git -C $ProjectFolder -c commit.gpgsign=false commit --quiet -m ($message -join "`n") | Out-Null
}
finally {
    foreach ($v in 'GIT_AUTHOR_NAME', 'GIT_AUTHOR_EMAIL', 'GIT_COMMITTER_NAME', 'GIT_COMMITTER_EMAIL') { Remove-Item "env:$v" -ErrorAction SilentlyContinue }
}
$startCommit = (Invoke-Git -C $ProjectFolder rev-parse HEAD) | Select-Object -First 1

# --- 7. MCP configuration and setup info -----------------------------------------------------
# tools.json: what a configuration uses; tools.local.json: how your installation starts it.
$servers = [ordered]@{}
foreach ($tool in $tools) {
    $defs = if ($tool.kind -eq 'mcp-server') { @([pscustomobject]@{ name = $tool.name }) } else { @($tool.mcpServers) }
    foreach ($def in $defs | Where-Object { $_ }) {
        $override = $local.servers.($def.name)
        $command = if ($override.command) { $override.command } else { $def.command }
        if (-not $command) { throw "No command for MCP server '$($def.name)' in tools.local.json." }
        $argList = if ($override.args) { @($override.args) } else { @($def.args) }
        # Relative paths in tools.json are relative to the project folder.
        $argList = @($argList | Where-Object { $_ } | ForEach-Object {
            $a = [Environment]::ExpandEnvironmentVariables($_)
            if ($a -match '^[\w.-]+[\\/]' -and -not [System.IO.Path]::IsPathRooted($a)) { Join-Path $ProjectFolder $a } else { $a } })
        $servers[$def.name] = [ordered]@{ type = 'stdio'; command = [Environment]::ExpandEnvironmentVariables($command); args = $argList }
    }
}
$mcpFile = Join-Path $outputFolder 'mcp.claude.json'
[System.IO.File]::WriteAllText($mcpFile, ([ordered]@{ mcpServers = $servers } | ConvertTo-Json -Depth 5), $Utf8NoBom)

$info = [ordered]@{
    Config = $Config; ConfigCommit = $configCommit; Task = $Task
    ProjectFolder = $ProjectFolder; FrontEnd = $feTarget; BackEnd = $beTarget; LinkedTables = $linked
    Libraries = $libStates; StartCommit = $startCommit; McpConfig = $mcpFile
    Created = (Get-Date).ToString('s')
}
[System.IO.File]::WriteAllText((Join-Path $outputFolder 'setup-info.json'), ($info | ConvertTo-Json -Depth 5), $Utf8NoBom)

Write-Host "Project ready: $ProjectFolder (start commit $($startCommit.Substring(0, 7)), $linked tables linked)"
Write-Host ''
Write-Host 'Start the agent in the project folder, e.g. Claude Code:'
Write-Host "  claude --strict-mcp-config --mcp-config `"$mcpFile`""
Write-Host ''
Write-Host 'Start prompt:'
Write-Host $prompt
