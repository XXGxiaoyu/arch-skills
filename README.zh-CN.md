# arch-skills

[English](./README.md) | 简体中文

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-111111.svg)](./LICENSE)
[![CI](https://github.com/XXGxiaoyu/arch-skills/actions/workflows/ci.yml/badge.svg)](https://github.com/XXGxiaoyu/arch-skills/actions/workflows/ci.yml)
[![Skills](https://img.shields.io/badge/skills-3%20standalone-0f766e.svg)](#收录的-skills)
[![Standard](https://img.shields.io/badge/spec-.agents%2Fskills-334155.svg)](#快速安装)

面向 AI 编码 Agent 的**技术栈无关架构、动效体验与开源治理 Skills 仓库**。用于规范商业与开源项目 0->1 开局、降低长期维护成本、提升迭代效率，并实现多 Agent 跨会话与跨机器零损耗交接。

---

## 为什么需要 `arch-skills`？

普通提示词只关注“把眼下这段代码写出来”，而真实的商业与开源项目通常死在以下问题上：

- 契约缺失、上下游耦合，两周后改一处牵动全局；
- 控制面与数据面混在一起，后期补安全成本极高；
- 动效与特效缺少物理体系和语义约束，既卡顿又显得廉价花哨；
- 切换会话、换机器或换 Agent 后丢失上下文、根因证据与环境现场；
- 开源上线前遗漏全历史洗净、分支保护、可信发布校验或低噪音 Issue 分流。

`arch-skills` 将经过真实项目打磨的工程方法论沉淀为**相互独立、渐进式加载**的 Skill 包，遵循开放的 `.agents/skills/` 规范。Agent 默认只读精简入口，按需加载深层参考手册与模板，兼顾执行精度与上下文开销。

---

## 收录的 Skills

每套 Skill **完全独立**、**技术栈无关**、**支持单独安装与单独使用**：

| Skill | 定位 | 作业模式 | 附带模板 / 脚本 |
| :--- | :--- | :--- | :--- |
| [`project-blueprint`](./skills/project-blueprint/SKILL.md) | 商业与开源通用的工程底座规范 | 0->1 开局、解耦评审、多 Agent 交接、提交前合规预检 | `DESIGN_LOG` 模板、8 段式 `HANDOVER` 模板、`preflight-check.sh` |
| [`motion-experience-architecture`](./skills/motion-experience-architecture/SKILL.md) | 不预设风格、不绑框架的 UI 体验、物理动效与特效架构 | L0/L1/L2 定档、零重渲染管线、语义特效分级、桌面窗口融合 | `MOTION_SPEC` 模板、`UI_REVIEW_CHECKLIST` 模板 |
| [`oss-launch-architecture`](./skills/oss-launch-architecture/SKILL.md) | 开源项目立项、治理、可信发布与社区运营架构 | 命名与 README 增长、协议与私转公洗净、PR 自动合并与可信分发、低噪音运营 | `OSS_LAUNCH_CHECKLIST` 模板、`RELEASE_SPEC` 模板 |

> 说明：Skill 正文采用高密度中文编写，YAML Frontmatter 的 `description` 采用英文，确保中英文提示词下均可被兼容 Agent 精准触发。

---

## 独立协作模型

```mermaid
flowchart LR
  A["arch-skills (.agents/skills/)"] --> B["project-blueprint (架构 / 安全 / 交接)"]
  A --> C["motion-experience-architecture (动效 / 特效 / 窗口融合)"]
  A --> D["oss-launch-architecture (治理 / 协议 / 可信发布)"]
  B --> E["兼容 .agents/skills/ 的 AI 编码 Agent"]
  C --> E
  D --> E
```

兼容所有支持 `.agents/skills/` 开放规范的 AI 编码工具，包括 **Antigravity**、**DeepSeek Harness**、**Codex CLI**、**OpenCode** 及自建工作流。

---

## 快速安装

### macOS / Linux

```bash
# 一键全局安装全部 3 套 Skills（~/.agents/skills/）
curl -fsSL https://raw.githubusercontent.com/XXGxiaoyu/arch-skills/main/install.sh | bash

# 仅将某一套 Skill 安装到指定项目（<dir>/.agents/skills/）
curl -fsSL https://raw.githubusercontent.com/XXGxiaoyu/arch-skills/main/install.sh | bash -s -- --skill project-blueprint --target project --dir .

# 查看可安装列表
curl -fsSL https://raw.githubusercontent.com/XXGxiaoyu/arch-skills/main/install.sh | bash -s -- --list
```

### Windows（PowerShell）

```powershell
# 一键全局安装全部 3 套 Skills（$HOME\.agents\skills\）
irm https://raw.githubusercontent.com/XXGxiaoyu/arch-skills/main/install.ps1 | iex

# 克隆到本地后按需安装指定 Skill 到项目目录
git clone https://github.com/XXGxiaoyu/arch-skills.git
.\arch-skills\install.ps1 -Skill oss-launch-architecture -Target project -Dir .
```

### 本地克隆后验证与安装

```bash
git clone https://github.com/XXGxiaoyu/arch-skills.git
cd arch-skills
./install.sh --all --target global
python3 scripts/validate_skills.py
```

---

## 非目标（Non-Goals）

- 不是绑定单一语言、前端框架或包管理器的代码脚手架。
- 不是预设色板或固定审美风格的视觉主题包。
- 不是动辄数千行塞爆上下文的巨型 Prompt——每套 Skill 坚持精简 `SKILL.md` + 按需 `references/`、`resources/`、`scripts/`。

---

## 仓库结构

```text
arch-skills/
├── skills/
│   ├── project-blueprint/
│   ├── motion-experience-architecture/
│   └── oss-launch-architecture/
├── scripts/
│   └── validate_skills.py     # 零依赖校验器（frontmatter、死链、独立性、敏感扫描）
├── docs/
│   └── DESIGN_LOG.md          # 阶段演进与架构决策日志
├── install.sh                 # macOS / Linux 一键安装脚本
├── install.ps1                # Windows PowerShell 一键安装脚本
├── CONTRIBUTING.md
├── SECURITY.md
├── CODE_OF_CONDUCT.md
└── LICENSE                    # MIT + NO CLAUDE License (MITNC-1.0)
```

---

## 治理与贡献

本仓库自身严格践行 `oss-launch-architecture` 规范：

1. Fork 仓库并创建语义化分支（`feat/...`、`fix/...`、`docs/...`）；
2. 本地执行 `python3 scripts/validate_skills.py` 通过校验；
3. 发起 Pull Request（CI 自动在 Linux 与 Windows 验证结构、死链、独立性、凭据扫描及安装脚本）；
4. 由维护者 `@XXGxiaoyu` 人工审查并 Approve 后，自动执行 Squash 合并并清理分支。

详见 [CONTRIBUTING.md](./CONTRIBUTING.md) 与 [SECURITY.md](./SECURITY.md)。

---

## 许可协议

本项目采用 **[MIT + NO CLAUDE License (MITNC-1.0)](./LICENSE)**（`SPDX-License-Identifier: LicenseRef-MITNC-1.0`）。
Copyright (c) 2026 萧雨 (XXGxiaoyu)。
