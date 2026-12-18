# multi-agent-setup 使用说明

`multi-agent-setup` 是一个用于**从零搭建与扩展多 Agent 客户端共享环境**的打包 Skill。它自带联接脚本与配置模板，可随身携带到新电脑，或随时用于接入新安装的 Agent 客户端。

---

## 一、三大使用场景与操作方式

### 场景 1：新装了某个 Agent 客户端，想接入现有共享环境
例如你后续启用了 `.dsh`（deepseek-harness），或新安装了 Cursor、Claude Code：

1. 打开任意已接入的客户端（Codex / Antigravity / WorkBuddy）。
2. 直接发送指令：
   > **“使用 `multi-agent-setup` Skill，帮我把新安装的 `<客户端名称>` 接入当前的 `D:\ai-agent` 共享环境。”**
3. Agent 会自动查找该客户端的配置路径，将其加入 `D:\ai-agent\link-skills.ps1` 并完成 Junction 联接。

---

### 场景 2：换新电脑 / 重装系统，从零重建环境
1. 将整个 `multi-agent-setup` 文件夹复制到新电脑的任一已安装客户端的 `skills` 目录下（如果之前有备份 `D:\ai-agent\data`，也一并拷回）。
2. 打开该客户端，发送指令：
   > **“运行 `multi-agent-setup` Skill，在 `D:\ai-agent` 为我初始化多客户端共享环境，我要接入的客户端有：……”**
3. 在提示时确认你的根目录路径和目标客户端列表，Agent 会自动完成：
   * 创建 `D:\ai-agent\skills` 和 `D:\ai-agent\data`
   * 生成并运行联接脚本（自动备份原目录并建立 Junction）
   * 自动部署 `handoff` 交接 Skill 与 `.gitignore`
   * 自动写入全局规则文件（`AGENTS.md`、`GEMINI.md` 等）

---

### 场景 3：不经过 Agent，直接手动运行内置脚本
如果你只想快速把新客户端联接到 `D:\ai-agent\skills`，可以直接在 PowerShell 中调用打包好的参数化脚本：

```powershell
# 示例：使用默认根目录 D:\ai-agent，接入指定客户端
powershell -ExecutionPolicy Bypass -File "D:\ai-agent\skills\multi-agent-setup\scripts\link-skills.ps1" `
  -RootDir "D:\ai-agent" `
  -ClientSkillPaths "$HOME\.codex\skills", "$HOME\.gemini\config\skills", "$HOME\.workbuddy\skills", "$HOME\.dsh\skills"
```

> 脚本具备幂等性：已经联接过的目录会自动 `[跳过]`；未联接的普通目录会先自动重命名为 `.bak_时间戳` 备份，再创建 Junction。

---

## 二、打包目录结构说明

```text
multi-agent-setup\
├── SKILL.md                     # Agent 执行逻辑与 5 步编排指令
├── README.md                    # 本文档（人工使用指南）
├── scripts\
│   └── link-skills.ps1          # 参数化 Windows Junction 联接脚本
└── templates\
    ├── GLOBAL_RULES.md          # 过程数据隔离 & 防断额增量交接规范模板
    ├── handoff-SKILL.md         # 跨客户端接力 handoff Skill 模板
    └── skills.gitignore         # Skill 仓库兜底忽略规则模板
```

---

## 三、日常配合 `handoff` 接力速查

环境搭好后，各客户端已自动共享 `handoff` Skill：
* **旧客户端额度快用完 / 准备切换时**：发送 `使用 handoff 保存当前进度`（进度会写入当前项目的 `.agent/handoffs/<任务代号>.md`）。
* **切到新客户端继续干活时**：发送 `使用 handoff 接手任务`（Agent 会读取交接文件并结合 `git status` / `git diff` 无缝续接）。

---

## 四、常见问题（FAQ）

1. **为什么运行完后，某个客户端列表里还没看到新 Skill？**
   大多客户端只在启动或新建会话时扫描一次 `skills` 目录，**重启客户端或新开一个对话**即可刷新。
2. **原有客户端里的旧 Skill 会被删掉吗？**
   不会。`link-skills.ps1` 在创建联接前会自动把原目录重命名为 `.bak_年月日_时分秒`，有需要随时可以从备份里拷回 `D:\ai-agent\skills`。
3. **WorkBuddy 的全局规则怎么同步？**
   WorkBuddy 通常通过客户端界面读取全局规则，初始化后只需打开 WorkBuddy 的“设置 -> 全局规则 / 指令”，将 `D:\ai-agent\GLOBAL_RULES.md` 的内容粘贴保存一次即可。
4. **以后怎么备份或迁移到别的电脑？**
   * **Skill 代码**：在 `D:\ai-agent\skills` 中执行 `git init` 推送到私有仓库。
   * **过程数据**：定期备份或打包带走 `D:\ai-agent\data` 即可。
