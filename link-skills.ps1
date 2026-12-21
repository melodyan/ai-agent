$RootDir      = "D:\ai-agent"
$SharedSkills = "$RootDir\skills"
$SharedData   = "$RootDir\data"

New-Item -ItemType Directory -Force -Path $SharedSkills, $SharedData | Out-Null

$ClientSkillPaths = @(
    "$HOME\.codex\skills",              # Codex
    "$HOME\.gemini\config\skills",      # Antigravity (agy / Gemini)
    "$HOME\.workbuddy\skills",          # WorkBuddy
    "$HOME\.config\opencode\skills",    # opencode
    "$HOME\.dsh\skills",                # DeepSeek Harness
    "$HOME\.agents\skills"              # 豆包（共享 agents 根，DeepSeek Harness 也读）
)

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
