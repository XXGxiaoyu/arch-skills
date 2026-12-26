# arch-skills 阶段演进与设计日志

记录 `arch-skills` 的架构定位、核心取舍与每个版本的基线变更。

## 仓库定位与边界
- **性质与协议**：Public 开源仓库 · `MIT + NO CLAUDE License (MITNC-1.0)`
- **核心定位**：沉淀完全技术栈无关、相互独立、渐进式加载的工程架构级 AI Agent Skills。
- **非目标**：不绑单一语言/前端框架、不预设视觉主题皮肤、不收录零散无边界的巨型 Prompt。

---

## Phase 1：首发三套独立 Skills 与自举治理（`v0.1.0`）
- **决策摘要**：
  - 仓库命名为 `arch-skills`（短小可拼读、直击架构类 Skills 细分赛道）。
  - 3 套 Skill 彻底独立、互不交叉引用，均可单独安装与单独使用：
    1. `project-blueprint`：通用工程架构、双平面安全隔离、0->1 开局 SOP 与 8 段式多 Agent 交接；
    2. `motion-experience-architecture`：不预设风格、不绑框架的物理动效体系、零重渲染管线、语义特效克制与桌面窗口融合；
    3. `oss-launch-architecture`：开源定位增长、协议与 Open-Core 边界、PR 自动合并治理、可信发布与低噪音社区运营。
  - 文档策略：英文主 `README.md` + 完整中文 `README.zh-CN.md` 双向置顶互链；Skill 正文高密度中文 + 英文 Frontmatter 描述。
  - 自举治理：仓库本身严格按 `oss-launch-architecture` 落地 `CODEOWNERS`、CI 双平台验证、`main` 分支保护、Owner 审批后自动 Squash 合并、结构化 YAML Issue 表单与 `MITNC-1.0` 协议一致性。
- **验收**：`scripts/validate_skills.py`、`install.sh` 沙盒安装、`preflight-check.sh` 与 GitHub Actions 双平台 CI 全绿。
