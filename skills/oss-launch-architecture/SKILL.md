---
name: oss-launch-architecture
description: >-
  Technology-agnostic open-source engineering, governance, licensing, trusted release,
  and low-noise community architecture guide. Use when launching a new open-source
  repository, structuring README/discoverability for growth, choosing licenses or
  Open-Core boundaries, configuring PR review + maintainer approval + auto-merge
  governance, designing verifiable multi-platform releases, or converting a private
  incubated repository to public open source.
---

# OSS Launch Architecture

一套完全技术栈无关的开源项目工程架构指南，覆盖定位与可发现性设计、协议合规与 Open-Core 商业边界、PR 治理与可信发布流水线、低噪音社区运营以及「私有孵化 -> 开源发布」洗净切换。

## 核心铁律

1. **价值表达前置**：再硬核的工程也必须通过清晰命名、黄金 30 秒 README 结构与可复制的 Quick Start 让访客一眼看懂定位、边界与用法。
2. **协议与生态逻辑自洽**：协议条款、贡献者声明、第三方依赖与文档示例必须完全一致，绝不出现自相矛盾的授权表述。
3. **默认受控合并与可验证发布**：主分支永不直接裸推，所有变更经过 CI 门禁 + Code Owner 人工审批 + 自动 Squash 合并；发布物必须附带内容摘要或非对称签名。
4. **信任根在客户端**：加速镜像、CDN 与第三方分发节点仅作为无信任搬运层，客户端必须本地验证哈希与签名并拒绝静默降级。
5. **保护维护者精力边界**：用结构化 Issue 表单、明确的非目标声明与私有漏洞提交通道前置过滤低信噪比请求。

## 按场景路由（渐进式加载）

仅按当前任务需要读取对应参考手册与模板：

| 作业模式 | 触发场景 | 必读手册 / 模板 |
| :--- | :--- | :--- |
| **Mode A：立项命名、可发现性与 README 增长** | 起仓库名、配置 Topics / 简介、设计双语 README 转化结构 | [positioning-and-growth.md](./references/positioning-and-growth.md) |
| **Mode B：协议选型、Open-Core 边界与私转公** | 选择开源协议、核验贡献者声明、切分开源核心与商业增值、历史洗净 | [license-and-commercial-boundary.md](./references/license-and-commercial-boundary.md)<br>[OSS_LAUNCH_CHECKLIST.template.md](./resources/OSS_LAUNCH_CHECKLIST.template.md) |
| **Mode C：PR 治理、CI 门禁与可信发布分发** | 配主分支保护、自动合并、SemVer 发布、Ed25519/SHA-256 校验、多镜像加速 | [governance-and-trusted-release.md](./references/governance-and-trusted-release.md)<br>[RELEASE_SPEC.template.md](./resources/RELEASE_SPEC.template.md) |
| **Mode D：低噪音社区运营与贡献引导** | 设计 YAML Issue 表单、分流 Discussions/Security、定义 PR 接收/拒绝标准 | [low-noise-community-ops.md](./references/low-noise-community-ops.md)<br>[OSS_LAUNCH_CHECKLIST.template.md](./resources/OSS_LAUNCH_CHECKLIST.template.md) |

## 全局红线

- **私有转公开前必须扫全历史**：绝不可只扫描当前工作区 `HEAD`；命中私钥、Token、真实个人/客户数据时必须清理历史并轮换凭证。
- **公开仓库禁用宽松无审查合并**：`main` 必须启用强分支保护（禁止强推/删除、强制 PR、CI 必检、Code Owner 审批、新推提交自动作废旧审批）。
- **禁止明文泄露安全漏洞**：公开 Issue 模板与 `SECURITY.md` 必须将漏洞报告引导至私密通道，而非公开讨论区。
- **禁止无校验安装/升级链路**：任何一键安装脚本或在线更新机制均须遵循最小权限、可审阅与可验证原则。
- **拒绝含 AI/Agent 尾注的未经审核署名**：遵循仓库指定的作者署名规范与贡献者协议声明。

## 交付验收标准

- **Mode A**：仓库名称满足 4 准则；简介与 6~10 个 Topics 精准命中搜索词；README 完成黄金 30 秒转化结构并包含双语切换策略（如需）。
- **Mode B**：已确定唯一主协议并核查文档/工具生态自洽；PR 模板含贡献者协议同意声明；如为私转公，完成全部 6 步洗净核验。
- **Mode C**：`CODEOWNERS`、CI 必检项、主分支保护与人工审批后自动 Squash 合并已就绪；发布规约包含校验摘要、签名与防降级策略。
- **Mode D**：关闭空白 Issue；结构化 YAML 表单与安全私密通道生效；维护者精力边界与 PR 准入标准写入 `CONTRIBUTING.md`。
