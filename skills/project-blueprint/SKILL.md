---
name: project-blueprint
description: >-
  Technology-agnostic architecture, security, governance, and multi-agent handover
  blueprint for commercial and open-source projects. Use when starting a new project
  (0-to-1 bootstrap), reviewing or refactoring system architecture, establishing
  control-plane/data-plane security isolation, preparing a multi-agent task dispatch
  or cross-machine handover document, or running pre-commit/release compliance checks.
---

# Project Blueprint

一套完全技术栈无关的工程蓝图，用于规范商业与开源项目从 0 到 1 的开局、架构解耦、默认安全隔离、仓库治理、快速迭代留底及多 Agent 跨会话/跨机器零损耗交接。

## 核心原则

1. **契约先行（Contract-First SSOT）**：跨模块/跨边界的数据结构、错误码、权限 Scope 与事件 Schema 统一收口于单一契约层，各端派生使用，禁止重复手写。
2. **默认安全与物理隔离**：将私有控制面与开放数据面硬隔离；所有带真实副作用的写操作默认走双层白名单硬锁；安全门禁从首期即以单命令自动化回归守护。
3. **易变策略外置**：代码骨架保持稳定，将高频变化的版本映射、路由规则、外部适配配置抽离为独立声明式清单，支持校验与热更新。
4. **阶段留底、反过度工程**：按垂直切片（Thin Vertical Slice）小步闭环推进，每阶段固化到演进日志（`DESIGN_LOG.md`），不为未验证的远期假设预造重型抽象。
5. **证据优先与无损交接**：一切状态判断、排障根因与交接文档必须以实测命令输出、精确文件行号和实时核验结果为依据，严禁凭记忆推测。

## 按场景路由（渐进式加载）

执行任务前，仅按需读取对应参考手册与模板，避免一次性加载无关文档：

| 作业模式 | 触发场景 | 必读手册 / 模板 / 脚本 |
| :--- | :--- | :--- |
| **Mode A：0 -> 1 新项目开局** | 新建项目、重搭骨架、初始化商业/开源仓库与治理 | [project-bootstrap-sop.md](./references/project-bootstrap-sop.md)<br>[architecture-and-decoupling.md](./references/architecture-and-decoupling.md)<br>[DESIGN_LOG.template.md](./resources/DESIGN_LOG.template.md) |
| **Mode B：架构设计与解耦评审** | 划分上下游边界、评估模块耦合、设计离线/热更新/日志/分发 | [architecture-and-decoupling.md](./references/architecture-and-decoupling.md)<br>[security-and-governance.md](./references/security-and-governance.md) |
| **Mode C：多 Agent 协作与交接** | 任务派发、跨机器/跨会话无缝接棒、编写 `HANDOVER.md` | [multi-agent-handover.md](./references/multi-agent-handover.md)<br>[HANDOVER.template.md](./resources/HANDOVER.template.md) |
| **Mode D：合规检查与发布切换** | 提交前审查、安全门禁校验、私有孵化转开源发布 | [security-and-governance.md](./references/security-and-governance.md)<br>[preflight-check.sh](./scripts/preflight-check.sh) |

## 全局硬红线

- **控制面与数据面不可混用**：管理配置、凭证签发、白名单、日志导出与运维操作严禁暴露给外部数据面 API Key。
- **高危写操作必须可拦截**：生产或实机联调环境下，默认启用严格白名单（空即全拒），先负向验证拦截生效再做正向写入。
- **真实环境联调四步闭环**：任何触及真实环境/设备的验证必须遵循「备份原状 -> 限定范围 -> 标记测试数据并回读清理 -> 原样还原现场」。
- **单一规范作者与零 Agent 署名**：提交记录使用项目指定的个人/团队维护者身份，默认禁止添加任何 AI/Agent `Co-authored-by` 尾注。
- **零凭据与隐私入库**：禁止将真实密钥、Token、密码哈希、内部域名、真实用户标识或未脱敏日志写入仓库、提交信息或交接文档。
- **交接前先核验再落盘**：编写交接文档前必须实际核验 Git 状态（分支/未提交/stash/远端同步）与目标宿主机现场（进程/临时配置/备份/工具路径）。

## 交付验收清单

- **Mode A**：完成 Phase 0 六项定界确认；契约层与单向依赖目录落盘；`docs/DESIGN_LOG.md` 与仓库治理骨架就绪；首条安全守门回归脚本可单命令运行；产出首个端到端最小闭环与零侵入示例。
- **Mode B**：上下游职责边界清晰无反向依赖；易变策略已与核心代码解耦；控制面/数据面隔离、离线降级策略与分层脱敏日志方案明确；每个关键结论附具体文件/接口依据。
- **Mode C**：已核验代码库与目标环境现场状态；交接文档完整包含 8 大标准章节（含精确文件行号与已锁定根因）；第 8 节附可直接复制启动的「一键接棒提示词」；文档已脱敏。
- **Mode D**：`preflight-check.sh` 退出码为 `0`；安全守门测试全部通过；双轨治理清单（开源许可/模板/CI 或商业数据边界/离线依赖）逐项确认；无遗留敏感信息与未说明的工作区改动。
