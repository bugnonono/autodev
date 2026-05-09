# AutoDev — AI 自动化软件需求开发流水线

> 从想法到代码，7 角色 × 7 模型，全流程自动执行。

[![Platform](https://img.shields.io/badge/platform-OpenCode-blue)](https://opencode.ai)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

AutoDev 是一个基于 OpenCode 的 AI 自动化软件开发流水线。输入一个想法，系统驱动 7 个专业 AI 角色依次协作：需求分析 → 原型绘制 → 方案设计 → 代码实现 → 自动测试 → 修复迭代 → 最终审核，全程自动流转，关键节点等待用户确认。

## 流程架构

```
用户提想法
    │
    ▼
┌─────────────────┐
│ 1. 需求分析师    │ ← deepseek-v4-pro   追问澄清 → 产出需求文档
└────────┬────────┘
         ▼
┌─────────────────┐
│ 2. 原型设计师    │ ← deepseek-v4-pro   生成可交互 HTML 原型
└────────┬────────┘
         ▼
    ⛔ 用户确认原型
         │
         ▼
┌─────────────────┐
│ 3. 技术负责人    │ ← deepseek-v4-pro   技术选型 + 任务拆解
└────────┬────────┘
         ▼
┌─────────────────┐
│ 4. 开发者        │ ← deepseek-flash    按任务清单编码
└────────┬────────┘
         ▼
┌─────────────────┐
│ 5. 测试工程师    │ ← deepseek-flash    编写/运行测试
└────────┬────────┘
    │         ▲
    │ (失败)  │
    ▼         │
┌─────────────────┐
│ 6. QA修复       │ ← deepseek-flash    分析失败 → 修复 → 重测(最多3次)
└────────┬────────┘
         ▼
┌─────────────────┐
│ 7. 审核员        │ ← deepseek-v4-pro   全面审查 + 输出审核报告
└────────┬────────┘
         ▼
    ⛔ 用户最终确认
         │
         ▼
    🎉 完成！
```

## 特性

- **7 角色协作**：每个环节由专属 AI 角色执行，分工明确
- **模型独立绑定**：每个角色绑定独立模型（强推理用 V4，高频任务用 Flash），节省成本
- **全自动流转**：流程自动推进，关键门控点（原型确认、最终确认）暂停等待用户输入
- **测试修复循环**：测试失败 → 自动进入修复 → 重测，最多 3 次
- **产物完整**：输出需求文档、HTML 原型、实施方案、源代码、测试报告、审核报告
- **一键安装**：一条命令完成安装

## 安装

### 前提

- 已安装 [OpenCode](https://opencode.ai)
- 配置好模型（推荐 deepseek-v4-pro + deepseek-v4-flash）

### 方法一：一键安装

```bash
curl -fsSL https://raw.githubusercontent.com/bugnonono/autodev/main/install.sh | bash
```

### 方法二：手动安装

```bash
# 1. 克隆仓库
git clone https://github.com/bugnonono/autodev.git
cd autodev

# 2. 安装 Skill
cp -r skill/* ~/.config/opencode/skills/autodev/

# 3. 安装 Subagent 定义
cp -r subagents/* ~/.config/opencode/agents/

# 4. 安装 Slash Command
cp -r command/* ~/.config/opencode/commands/

# 5. 注册 Skill 路径
# 在 ~/.config/opencode/opencode.json 中添加：
# "skills": { "paths": ["~/.config/opencode/skills/autodev"] }

# 6. 验证安装
bash ~/.config/opencode/skills/autodev/scripts/validate.sh
```

### OpenCode 配置修改

编辑 `~/.config/opencode/opencode.json`，确保包含：

```json
{
  "plugin": ["~/.config/opencode/node_modules/superpowers"],
  "skills": {
    "paths": ["~/.config/opencode/skills/autodev"]
  }
}
```

## 使用

重启 OpenCode 后，输入：

```
/autodev 我想做一个 xxx
```

### 启动交互

1. 系统展示当前子 Agent 模型配置
2. 确认后进入需求分析阶段，分析师逐轮追问
3. 需求明确后自动生成原型
4. **门控 1**：查看原型，确认/修改/取消
5. 自动进入方案 → 编码 → 测试 → 修复循环
6. **门控 2**：查看审核报告，最终确认/回退修复

### 产物清单

项目根目录下 `.autodev/` 目录：

| 文件 | 说明 |
|------|------|
| `requirements.md` | 结构化需求文档 |
| `prototype.html` | 可交互 HTML 原型 |
| `plan.md` | 技术方案 + 任务清单 |
| `test-report.md` | 测试报告 |
| `review.md` | 审核报告 |
| `state.json` | 流程状态（支持断点续跑） |

## 自定义模型

每个角色对应一个 Subagent 定义文件，位于 `~/.config/opencode/agents/`。编辑对应文件的 `model:` 字段即可切换模型。

| 角色 | 配置文件 | 默认模型 |
|------|----------|----------|
| 需求分析师 | `autodev-analyst.md` | `deepseek/deepseek-v4-pro` |
| 原型设计师 | `autodev-designer.md` | `deepseek/deepseek-v4-pro` |
| 技术负责人 | `autodev-architect.md` | `deepseek/deepseek-v4-pro` |
| 开发者 | `autodev-developer.md` | `deepseek/deepseek-v4-flash` |
| 测试工程师 | `autodev-tester.md` | `deepseek/deepseek-v4-flash` |
| QA修复 | `autodev-qa-fixer.md` | `deepseek/deepseek-v4-flash` |
| 审核员 | `autodev-reviewer.md` | `deepseek/deepseek-v4-pro` |

**示例：将开发者切换为 GPT-4o**

编辑 `~/.config/opencode/agents/autodev-developer.md`，将 `model:` 改为：

```yaml
model: openai/gpt-4o
```

查看可用模型列表：

```bash
opencode models
```

## 文件结构

```
autodev/
├── README.md
├── install.sh                  # 一键安装脚本
├── skill/                      # OpenCode Skill 定义
│   ├── SKILL.md                # Orchestrator 编排逻辑
│   ├── config/
│   │   └── pipeline.yaml       # 流程配置（阶段/角色/门控）
│   ├── agents/                 # 角色 Prompt 文件
│   │   ├── analyst.md
│   │   ├── designer.md
│   │   ├── architect.md
│   │   ├── developer.md
│   │   ├── tester.md
│   │   ├── qa-fixer.md
│   │   └── reviewer.md
│   └── scripts/
│       └── validate.sh         # 安装验证脚本
├── command/                    # Slash Command 定义
│   └── autodev.md
└── subagents/                  # OpenCode Subagent 定义（含模型绑定）
    ├── autodev-analyst.md
    ├── autodev-designer.md
    ├── autodev-architect.md
    ├── autodev-developer.md
    ├── autodev-tester.md
    ├── autodev-qa-fixer.md
    └── autodev-reviewer.md
```

## 许可

MIT License
