# Claude Code ToolBox

<div align="center">

**Claude Code 项目配置工具箱**

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE.txt)
![Version](https://img.shields.io/badge/version-1.0.1-green.svg)

一套面向 Claude Code 的项目级配置集合，包含 rules、skills、agents、hooks、MCP 服务器配置、`DESIGN.md` 设计规范，以及用于同步配置的安装脚本。

[English](#english) | [中文](#中文)

</div>

---

## 中文

### 这是什么

这个仓库提供一套可以直接复用到业务项目里的 Claude Code 基础配置，主要包含：

- 项目级 `.claude/` 配置
- Spec Kit 安装与初始化说明
- Headroom 可选接入说明：压缩上下文与工具输出
- 常用 MCP 服务器配置模板
- `DESIGN.md` 设计系统文档（项目级 `design.md` 约定）
- 用于同步这些配置的 `install.sh`

适合的使用方式是：把这个仓库作为你的 Claude Code 配置源，然后同步到具体项目里使用。

### 快速安装

#### 方式一：克隆仓库

```bash
git clone https://github.com/mark452300/claude_code_toolbox.git
```

#### 方式二：同步到当前项目

> **先备份目标项目的配置。** [install.sh](install.sh) 会删除当前目录下已有的 `.claude/`（包括 `settings.local.json`），再放入新目录，并覆盖 `.mcp.json`。脚本不会合并本地修改。
>
> **启动 Claude Code 前请检查权限。** [项目设置](.claude/settings.json) 将 `permissions.defaultMode` 设为 `bypassPermissions`，会跳过大多数权限确认。仅在隔离环境中使用该模式；在日常开发环境中，请先调整权限模式和 `allow` 列表。

安装脚本需要 Git、Bash 和 GitHub 网络访问权限。请在**目标项目根目录**执行：

```bash
cd /path/to/your-project
bash /path/to/claude_code_toolbox/install.sh
```

脚本从 GitHub 拉取最新版本，只同步 `.claude/` 和 `.mcp.json`，不复制 `DESIGN.md` 或 `front/`，也不安装插件和外部命令。同步后请按[配置说明](#配置说明)替换 MCP 占位值，并确认文件保护 Hook 所需的 `jq` 和 Serena Hook 所需的 `serena-hooks` 在本机可用。

### 当前包含的内容

#### 1. `.claude/`

- [rules/](.claude/rules/)：`code-for-humans-v13.md`（代码可读性与维护）、`mcp-tools.md`（工具选择与验证）、`ponytail.md`（最小改动与复用）、`structured-llm-output.md`（LLM 结构化输出与校验）。
- [skills/](.claude/skills/)：`frontend-design` 和 `karpathy-guidelines`。
- [agents/](.claude/agents/)：`engineering-software-architect.md`，用于架构设计与方案权衡。
- [hooks/](.claude/hooks/)：Shell 命令检查脚本及[文件保护清单](.claude/hooks/protected-files.conf)。
- [settings.json](.claude/settings.json)：权限、MCP、Hook 和插件开关。

#### 2. MCP 服务器配置

[.mcp.json](.mcp.json) 配置了 6 个 MCP 服务器：

- `toolbox-mysql`：MySQL 数据库访问
- `context7`：文档检索与示例查询
- `playwright`：浏览器自动化
- `serena`：语义级代码分析与记忆
- `codegraph`：代码图谱与索引查询
- `prompts.chat`：提示词搜索与 MCP 接入

#### 3. `DESIGN.md` 设计规范

仓库根目录的 `DESIGN.md` 是本项目采用的设计系统文档，用适合人类和 AI 工具读取的 Markdown 格式集中记录颜色、字体、间距、圆角、组件、响应式行为以及设计约束，使 Claude Code 等编码工具在生成或修改界面时能够遵循一致的视觉语言。

本仓库的 `DESIGN.md` 当前定义了 Runwai 风格的单色编辑设计系统，并作为 `front/` 示例页面的设计依据。这里的 `design.md` 是项目约定的文档格式，不应表述为 Google 官方标准、浏览器标准或 W3C 标准。仓库目前没有绑定 Google 官方的 `design.md` 规范或校验器；如需引入外部设计规范，应在确认其官方来源后再补充链接和校验命令。

### Spec Kit 安装与初始化

需要使用 Spec Kit 时，请先安装 `uv`，然后在自己的项目根目录执行以下命令，按项目需要自行设置：

```bash
uv tool install specify-cli
specify init --here --force --integration claude
```

Spec Kit 生成的配置和工作流由目标项目自行维护，不随本工具箱分发。

### Headroom 上下文压缩（可选）

[Headroom](https://github.com/headroomlabs-ai/headroom) 可在内容送入模型前，本地压缩工具输出、日志、文件和检索结果，并通过 CCR 缓存原文以供按需取回。它提供代理、库和 MCP 接入方式。压缩效果取决于输入内容，应以实际会话统计为准。

本工具箱目前提供接入说明；`install.sh` 不会安装 Headroom，`.mcp.json` 也未预置 Headroom 服务。

#### 在 Claude Code 中使用

已安装 `uv` 和 Claude Code 后，在终端安装 Headroom CLI：

```powershell
uv tool install --python 3.13 "headroom-ai[all]"
```

在目标项目根目录启动会话。本仓库已经配置 Serena，示例跳过 Headroom 自动安装 Serena 的步骤：

```powershell
headroom wrap claude --code-memory none
```

每次需要通过 Headroom 使用 Claude Code 时，都通过上述命令启动。启动后可在另一终端检查路由及统计：

```powershell
headroom doctor
headroom perf
```

如需撤销持久化的接入配置：

```powershell
headroom unwrap claude
```

#### 与 Spec Kit 配合

在目标项目中初始化 Spec Kit 后，可通过 Headroom 启动 Claude Code，使用初始化生成的 Spec Kit 命令。Spec Kit 负责需求、方案和任务组织，Headroom 负责模型请求中的上下文压缩，`DESIGN.md` 继续作为界面设计依据。

安装与命令说明见 [Headroom 官方 README](https://github.com/headroomlabs-ai/headroom#get-started-60-seconds) 和 [官方文档](https://docs.headroomlabs.ai/)。

### 配置说明

同步后，需要按你的本地环境修改 `.mcp.json` 中的占位值。

#### `toolbox-mysql`

```json
{
 "mcpServers": {
 "toolbox-mysql": {
 "env": {
 "MYSQL_HOST": "localhost",
 "MYSQL_PORT": "3306",
 "MYSQL_USER": "root",
 "MYSQL_PASSWORD": "your password",
 "MYSQL_DATABASE": "your database name"
 }
 }
 }
}
```

至少需要替换：

- `MYSQL_PASSWORD`
- `MYSQL_DATABASE`

#### `context7`

```json
{
 "mcpServers": {
 "context7": {
 "args": [
 "-y",
 "@upstash/context7-mcp",
 "--api-key",
 "your-api-key"
 ]
 }
 }
}
```

将占位值替换为你自己的 Context7 API Key。

获取地址：<https://context7.com/dashboard>

#### `serena`

```json
{
 "mcpServers": {
 "serena": {
 "args": [
 "start-mcp-server",
 "--context",
 "claude-code",
 "--project",
 "D:\\code\\GitHub\\your-project"
 ]
 }
 }
}
```

将 `--project` 对应的路径替换为你的项目绝对路径。

#### `codegraph`

```json
{
 "mcpServers": {
 "codegraph": {
 "type": "stdio",
 "command": "codegraph",
 "args": ["serve", "--mcp"]
 }
 }
}
```

要求本机已安装 `codegraph` 命令，并在目标项目里建立索引。

#### `playwright`

默认配置如下：

```json
{
 "mcpServers": {
 "playwright": {
 "command": "npx",
 "args": ["@playwright/mcp@latest"]
 }
 }
}
```

首次使用需要本机具备 Node.js / npm 环境。

#### `prompts.chat`

```json
{
 "mcpServers": {
 "prompts.chat": {
 "command": "npx",
 "args": ["-y", "prompts.chat", "mcp"]
 }
 }
}
```

用于在 Claude Code里搜索和使用外部提示词。

#### `.claude/settings.json`

- **权限**：模板设置了 `bypassPermissions` 和 `enableAllProjectMcpServers: true`。`allow` 列出了 `mcp__codegraph__*`、`mcp__serena__*`、`Bash(*)` 和 `WebFetch(*)`。`deny` 单独列出了对 `.env`、`credentials.json`、项目设置和 Hook 目录的部分文件操作限制。
- **插件**：`enabledPlugins` 中只有 `claude-mem@thedotmack` 和 `context-mode@context-mode` 设为 `true`。其余插件（包括 `drawio@drawio`）均设为 `false`。完整列表见 [settings.json](.claude/settings.json)。
- **Serena**：`SessionStart`、`PreToolUse` 和 `Stop` 会调用外部命令 `serena-hooks`。不使用 Serena 时，请移除对应的 Hook 条目，保留下面的文件保护配置。

#### Shell 文件保护

`PreToolUse` 和 `PreSkillShellCommand` 为 `Bash` 和 `PowerShell` 配置了 [block-env.sh](.claude/hooks/block-env.sh)。脚本依赖 Bash、`jq`、`sed` 和 `grep`。命令文本命中保护清单、`jq` 解析失败或清单缺失时，脚本以退出码 `2` 阻止命令。

在 [protected-files.conf](.claude/hooks/protected-files.conf) 中每行写一个文件名或路径，不使用通配符。空行和以 `#` 开头的注释行会被忽略。默认清单包括：

- `.env` 和 `credentials.json`
- `.claude/settings.json`
- `.claude/hooks/block-env.sh` 和 `.claude/hooks/protected-files.conf`

例如，`git diff -- .env` 会被拦截，`git diff -- .env.example` 不会命中 `.env` 规则。脚本只检查命令文本，不检查命令实际访问的文件，不能替代文件系统权限或隔离环境。

### 项目结构

```text
claude_code_toolbox/
├── .claude/
│   ├── agents/
│   │   └── engineering-software-architect.md
│   ├── hooks/
│   │   ├── block-env.sh
│   │   └── protected-files.conf
│   ├── rules/
│   ├── skills/
│   └── settings.json
├── .mcp.json
├── front/
├── DESIGN.md
├── install.sh
└── README.md
```

### 使用示例

#### 使用 skill

```text
使用 karpathy-guidelines skill 帮我重构这段代码
使用 frontend-design skill 帮我调整这个页面
```

#### 使用 rule

```text
请按 code-for-humans规则整理这个模块
在这次操作里遵循 mcp-tools规则
```

#### 使用 MCP

```text
查询 users 表中的所有活跃用户
用 context7 查一下 React Router 最新文档
用 playwright 打开登录页并检查报错
用 serena 分析这个仓库的模块关系
用 codegraph 查找谁调用了这个函数
用 prompts.chat 搜一个适合前端调试的 prompt
```

### 维护说明

#### 添加新的 Skill

1. 在 `.claude/skills/` 下创建新目录并新增 `SKILL.md`

#### 添加新的 Rule

1. 在 `.claude/rules/` 下新增 `.md` 文件
2. 如果需要，使用 frontmatter 指定适用路径

示例：

```markdown
---
paths:
 - "src/**/*.ts"
---

规则内容...
```

---

## English

### Overview

This repository provides a reusable Claude Code project configuration bundle, including:

- project-level `.claude/` rules, skills, agents, hooks, and settings
- instructions for installing and initializing Spec Kit in your own project
- a ready-to-edit `.mcp.json` template
- `install.sh` for syncing the configuration into another project

### Quick Start

#### Clone the repository

```bash
git clone https://github.com/mark452300/claude_code_toolbox.git
```

#### Sync into another project

> **Back up the target project’s configuration first.** [install.sh](install.sh) deletes the existing `.claude/` directory, including `settings.local.json`, and overwrites `.mcp.json`. It does not merge local changes.
>
> **Review permissions before starting Claude Code.** The template sets `permissions.defaultMode` to `bypassPermissions`, which skips most permission prompts. Use this mode only in isolated environments. For everyday development, change the mode and review the `allow` list in [settings.json](.claude/settings.json).

With Git, Bash, and network access to GitHub, run the script from the target project root:

```bash
cd /path/to/your-project
bash /path/to/claude_code_toolbox/install.sh
```

The script fetches the latest version from GitHub and copies only `.claude/` and `.mcp.json`. It does not install plugins or external commands.

This repository also includes `DESIGN.md`, a project-level design-system document for the `front/` example. It records the visual language in a human- and AI-readable Markdown format, including colors, typography, spacing, radii, components, responsive behavior, and design constraints.

`DESIGN.md` is a project convention in this repository. It should not be described as an official Google, browser, or W3C standard. This repository does not currently depend on an officially published Google `design.md` specification or validator. Any external specification or validation command should be added only after its official source has been verified.

### Project configuration

- [rules/](.claude/rules/): `code-for-humans-v13.md`, `mcp-tools.md`, `ponytail.md`, and `structured-llm-output.md`.
- [skills/](.claude/skills/): `frontend-design` and `karpathy-guidelines`.
- [agents/](.claude/agents/): `engineering-software-architect.md` for architecture decisions.
- [settings.json](.claude/settings.json): `enableAllProjectMcpServers` is `true`. Only `claude-mem@thedotmack` and `context-mode@context-mode` are enabled in `enabledPlugins`. The Serena hooks require the external `serena-hooks` command.

#### Shell file protection

`PreToolUse` and `PreSkillShellCommand` invoke [block-env.sh](.claude/hooks/block-env.sh) for Bash and PowerShell. The script requires Bash, `jq`, `sed`, and `grep`. It exits with code `2` to block a command if the command text matches a protected entry, `jq` cannot parse the input, or the list is missing.

Edit [protected-files.conf](.claude/hooks/protected-files.conf) to change the list. Use one literal filename or path per line. Blank lines and `#` comments are ignored. The defaults are `.env`, `credentials.json`, `.claude/settings.json`, `.claude/hooks/block-env.sh`, and `.claude/hooks/protected-files.conf`.

For example, `git diff -- .env` is blocked, but `git diff -- .env.example` does not match the `.env` rule. The hook checks command text, not actual file access. It does not replace filesystem permissions or isolation.

#### MCP servers in `.mcp.json`

- `toolbox-mysql`
- `context7`
- `playwright`
- `serena`
- `codegraph`
- `prompts.chat`

### Spec Kit

With `uv` installed, run these commands from your own project root, then configure Spec Kit for that project:

```bash
uv tool install specify-cli
specify init --here --force --integration claude
```

Generated Spec Kit configuration and workflows are maintained by the target project and are not distributed with this toolbox.

### Headroom (optional)

[Headroom](https://github.com/headroomlabs-ai/headroom) compresses context locally before it reaches the model. This toolbox documents the integration; the installer does not install Headroom or configure its MCP server.

With uv and Claude Code available, install and launch from your project directory:

```powershell
uv tool install --python 3.13 "headroom-ai[all]"
headroom wrap claude --code-memory none
```

The flag skips automatic Serena setup because this toolbox already configures Serena. Launch each wrapped session this way, then use the Spec Kit commands generated by initialization in your project. Run `headroom doctor` and `headroom perf` in another terminal to check routing and statistics; use `headroom unwrap claude` to undo persistent wrapping configuration. See the [official documentation](https://docs.headroomlabs.ai/) for details.

### Notes

After syncing, update placeholder values in `.mcp.json`, especially:

- MySQL credentials
- Context7 API key
- Serena `--project` path

You may also need to adjust `.claude/settings.json` if your local environment does not use the same plugins or hooks.

---

## License

This project is licensed under [Apache-2.0](LICENSE.txt).

## Contributing

Issue and Pull Request are welcome.

## Repository

- GitHub: <https://github.com/mark452300/claude_code_toolbox>
- Issues: <https://github.com/mark452300/claude_code_toolbox/issues>
