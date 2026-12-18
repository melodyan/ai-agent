---
name: multi-agent-setup
description: 从零搭建多 Agent 客户端共享 Skill、过程数据隔离与跨端任务接力（Handoff）的统一环境。用于新电脑初始化、重装系统恢复、或将新安装的 Agent 客户端接入共享体系。
---

# 多 Agent 客户端统一环境初始化 (Multi-Agent Setup)

本 Skill 用于在 Windows 环境下，将多个 AI Agent 客户端（如 Codex、Antigravity、WorkBuddy、Claude Code、Cursor、deepseek-harness 等）的 Skill 目录统一联接到同一个源目录，实现：
1. **Skill 一次安装，全端共享**（基于 Windows Junction 目录联接，无需管理员权限）。
2. **过程数据与代码分离**（统一写入独立 `data` 目录，不污染 Skill 目录）。
3. **跨客户端任务接力**（自动部署 `handoff` Skill 与全局增量交接规范）。

## 目录结构说明

本 Skill 目录内已打包好所需脚本与模板：
- `scripts/link-skills.ps1`：一键创建目录并建立 Junction 联接的 PowerShell 脚本。
- `templates/handoff-SKILL.md`：`handoff` 跨端交接 Skill 模板。
- `templates/GLOBAL_RULES.md`：过程数据防污染与防断额增量交接全局规范模板。
- `templates/skills.gitignore`：Skill 仓库兜底忽略规则模板。

---

## 执行流程

在执行前，先向用户确认以下两项信息（若用户未指定）：
1. **统一根目录位置**（默认推荐 `D:\ai-agent` 或 `$HOME\.agents`）。
2. **执行方式**：由 Agent 直接代为执行，还是分步输出命令由用户手动执行。

确认后按以下 5 步依次推进：

### 第 1 步：建立统一根目录
在目标根目录（以 `<RootDir>` 表示，如 `D:\ai-agent`）下创建 `skills` 和 `data` 两个子目录，并验证目录存在。

### 第 2 步：扫描本机客户端并建立目录联接（Junction）
1. 先运行只读查询，列出 `$HOME` 下 `.` 开头的隐藏配置目录及常见客户端路径（如 `.codex`、`.gemini\config`、`.workbuddy`、`.claude`、`.cursor`、`.dsh` 等），与用户确认本次要接入的客户端列表。
2. 读取本 Skill 内的 `scripts/link-skills.ps1`，将其中的 `$RootDir` 和 `$ClientSkillPaths` 替换为本次确认的路径，写入 `<RootDir>\link-skills.ps1`。
3. 使用 `powershell -ExecutionPolicy Bypass -File "<RootDir>\link-skills.ps1"` 运行脚本（脚本会自动将原非联接目录备份为 `.bak_时间戳`，然后创建 Junction）。
4. 检查各客户端 `skills` 路径的 `ReparsePoint` 属性与 `Target`，确认全部指向 `<RootDir>\skills`。

### 第 3 步：部署 `handoff` 共享 Skill 与 `.gitignore`
1. 将本 Skill 内的 `templates/handoff-SKILL.md` 复制到 `<RootDir>\skills\handoff\SKILL.md`（若模板内数据路径与 `<RootDir>` 不同，替换为 `<RootDir>\data\<skill>\`）。
2. 将 `templates/skills.gitignore` 复制到 `<RootDir>\skills\.gitignore`。
3. 验证各客户端的 `skills\handoff\SKILL.md` 是否均可通过联接路径访问。

### 第 4 步：配置全局规则
1. 读取 `templates/GLOBAL_RULES.md`，将其中的过程数据路径替换为 `<RootDir>\data\<skill-name>\`。
2. 保存母版到 `<RootDir>\GLOBAL_RULES.md`。
3. 写入已知客户端的标准全局规则文件（若已有内容则追加，避免直接覆盖用户原有规则）：
   - Codex：`$HOME\.codex\AGENTS.md`
   - Antigravity：`$HOME\.gemini\GEMINI.md`
   - Claude Code：`$HOME\.claude\CLAUDE.md`
4. 对于通过桌面端 UI 管理全局指令的客户端（如 WorkBuddy），提示用户将 `<RootDir>\GLOBAL_RULES.md` 内容粘贴到其设置中的全局规则/指令栏。

### 第 5 步：验收提示
提示用户：
1. 重启或新开各客户端会话以刷新 Skill 与全局规则。
2. 在任意客户端测试触发 `handoff` Skill，确认可用。
3. （可选）在 `<RootDir>\skills` 初始化 Git 仓库以便多设备备份同步。
