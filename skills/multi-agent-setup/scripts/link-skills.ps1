param(
    [string]$RootDir = "D:\ai-agent",
    [string[]]$ClientSkillPaths = @(
        "$HOME\.codex\skills",
        "$HOME\.gemini\config\skills",
        "$HOME\.workbuddy\skills"
    )
)

$SharedSkills = Join-Path $RootDir "skills"
$SharedData   = Join-Path $RootDir "data"

New-Item -ItemType Directory -Force -Path $SharedSkills, $SharedData | Out-Null

foreach ($Target in $ClientSkillPaths) {
    $Parent = Split-Path $Target -Parent
    if (-not (Test-Path $Parent)) {
        New-Item -ItemType Directory -Force -Path $Parent | Out-Null
    }

    if (Test-Path $Target) {
        $Item = Get-Item $Target -Force
        if ($Item.Attributes -match "ReparsePoint") {
            Write-Host "[跳过] 已是联接: $Target" -ForegroundColor Yellow
            continue
        }
        $Backup = "$Target.bak_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
        Move-Item -Path $Target -Destination $Backup
        Write-Host "[备份] 原目录已移至: $Backup" -ForegroundColor Cyan
    }

    New-Item -ItemType Junction -Path $Target -Target $SharedSkills | Out-Null
    Write-Host "[成功] $Target -> $SharedSkills" -ForegroundColor Green
}
