---
name: auto-upload
description: 使用独立多平台自动上传引擎（auto-uploader）将本地视频、封面与分平台文案一键上传并自动填入抖音、小红书、视频号、公众号（及 B站/YouTube/X 等全部 12 平台）创作后台，严格停在发布前一步由用户亲自点发。触发词："自动上传"/"一键上传"/"多平台发布"/"自动填表"/"传到抖音小红书视频号公众号"/"auto-upload"。
---

# 多平台自动上传（auto-upload）

本 Skill 调用独立部署于 `E:\工作台\auto-uploader\` 的 `auto-upload` CLI，与工作台和日常浏览器**彻底隔离**：
- 可执行文件：`E:\工作台\auto-uploader\.venv\Scripts\auto-upload.exe`
- 独立 Chrome Profile：`D:\ai-agent\data\auto-upload\chrome-profile`（默认端口 `9335`）
- 过程数据、断点与提交前截图：`D:\ai-agent\data\auto-upload\runs\<job_id>\`（**禁止写入 Skill 自身目录**）

## 安全红线
1. **严禁自动点击最终「发布」按钮**：引擎内置 DOM 防误触守卫与人工接管急停，所有平台统一停在提交前一步，由用户亲自核对后点击发布。
2. **禁止跳过预演**：正式运行 `run` 前，必须先执行 `inspect` 向用户核对视频、faststart、封面和各平台文案。
3. **未登录先扫码**：发现平台未登录时调用 `login` 打开独立 Chrome 扫码页并等待用户确认，不要反复重试上传。

## 标准执行步骤（SOP）

### 1. 预演解析素材（零侵入）
支持直接传入任意交付目录（如 `E:\视频剪辑\五个工具评测\纸上实测\交付`）、工作台标准目录、`publish.json` 或纯视频文件：

```powershell
& 'E:\工作台\auto-uploader\.venv\Scripts\auto-upload.exe' inspect "<目标目录或清单>" --json
```
核对并简短向用户确认：主视频路径与 `faststart` 状态、竖/横/16:9 封面、目标平台（默认 `douyin,xhs,channels,wechat`）及各自标题/话题。

### 2. 检查独立 Chrome 登录态
```powershell
& 'E:\工作台\auto-uploader\.venv\Scripts\auto-upload.exe' status -p douyin,xhs,channels,wechat --json
```
若有平台未登录（`state != "ok"`），提示用户扫码并打开对应登录页：
```powershell
& 'E:\工作台\auto-uploader\.venv\Scripts\auto-upload.exe' login <未登录平台...>
```
> 提示：若用户想复用已有浏览器登录态，也可手动导出 Cookie JSON 后运行 `auto-upload cookies import <file>`（兼容 `park-studio/cookies/v1`）。

### 3. 并发上传与自动填表（断点续传）
```powershell
& 'E:\工作台\auto-uploader\.venv\Scripts\auto-upload.exe' run "<目标目录或清单>" -p douyin,xhs,channels,wechat --resume --json
```
- 可选覆盖参数：`--video`、`--title`、`--desc`、`--tags`、`--cover-v`、`--cover-h`、`--cover-169`、`--no-resume`、`--reset-checkpoints`、`--max-concurrent`。
- 运行完成后，逐平台汇报状态（`awaiting_user` / `reused` / `failed`）、原因以及现场截图路径（`D:\ai-agent\data\auto-upload\runs\<job_id>\shots\*.jpg`），提醒用户在独立 Chrome 窗口中核对后亲自点击发布。
