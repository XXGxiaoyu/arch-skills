# PR 治理、可复现发布与供应链可信分发

本手册将「多人协作不搞崩主干」与「全球用户可安全下载升级」固化为可自动执行、低心智负担的流水线规范。

---

## 1. 标准 PR 审查与自动合并工作流

所有进入主分支（`main`）的变更统一走单一路径，杜绝口头约定与特例直推：

```text
Fork 仓库 -> 创建语义化分支 -> 本地运行验证与预检 -> 发起 Pull Request
  -> 自动 CI 门禁（构建 + 合规校验 + 安全/链接/语法检查）
  -> CODEOWNERS 维护者人工 Review & Approve
  -> 若有新提交推送：自动作废旧审批并重跑 CI
  -> Auto-Merge 自动执行 Squash 合并并删除源分支
```

### 语义化分支与提交规范
- **分支前缀**：`feat/<name>`、`fix/<name>`、`docs/<name>`、`rules/<version>`、`ops/<name>`。
- **提交信息（Conventional Commits）**：`<type>(<scope>): <subject>`。
- **合并策略**：仅开启 `Squash merge`（保持 `main` 历史线性干净、每个 PR 对应一条可回滚提交），禁用杂乱 Merge Commit 并开启 `delete_branch_on_merge`。

### 主分支保护最小基线
- 强制要求 Pull Request（禁止直接 push 到 `main`）；
- 禁止 Force Push 与删除主分支；
- 启用 `required_status_checks`（`strict: true`），确保合并前基于最新主干且 CI 全绿；
- 启用 `required_pull_request_reviews`：`required_approving_review_count: 1`、`require_code_owner_reviews: true`、`dismiss_stale_reviews: true`；
- 配合 `auto-merge.yml`（仅在 `review.state == 'approved'` 且审批者为 `repository_owner`、非 Draft 时开启 `--auto --squash --delete-branch`），实现「审完点 Approve 即全自动收尾」。

---

## 2. CI 门禁分层设计

将 CI 控制在快速、确定、跨平台可复现的最小集合内：

- **策略与合规检查**：验证目录规范、文档相对链接无死链、配置/元数据 Schema 合法、无敏感凭据泄露、无违规尾注。
- **跨平台核心验证**：面向多平台交付的项目，在主分支目标 OS 上并行运行语法检查、构建与隔离测试（如 Linux + Windows / macOS 沙盒试装或单测）。
- **门禁稳定原则**：必检 Job 名称固定清晰，禁止依赖不稳定的外部实时接口或私有密钥（以免外部 Fork PR 全部误挂）。

---

## 3. 可复现发布与供应链可信分发

适用一切产出二进制包、压缩包、桌面应用或规则清单的开源项目：

1. **语义化版本（SemVer）与 Changelog**：严格区分 `MAJOR`（破坏性变更）、`MINOR`（向后兼容新增）、`PATCH`（兼容修复），每个 Tag 生成可读变更摘要。
2. **Tag 驱动自动化构建**：正式发布物一律由 CI 在不可变版本 Tag 上洁净构建，避免本地手工打包夹带私有文件或脏缓存。
3. **双重完整性校验（Hash + Signature）**：
   - 必须为每个发布产物生成 `SHA256SUMS.txt` 或 `.sha256` 伴随文件；
   - 高安全或带自动更新（OTA）能力的项目，叠加非对称签名（如 Ed25519）签署发布清单，公钥内置于客户端作为唯一信任根。
4. **防降级版本保护**：客户端更新逻辑校验版本单调性，禁止镜像节点伪造低版本清单诱导回滚至存在已知漏洞的历史版本。

---

## 4. 跨地域加速与孤立分发通道

面对跨国或弱网下载困难的用户群，遵循「镜像无信任、校验在本地」原则：

- **多源竞速与 Failover**：允许客户端并行或按延迟探测多个只读分发节点，任意节点超时、返回非 200 或摘要校验失败时自动切换下一节点，最终兜底回源官方发布地址。
- **零信任镜像原则**：CDN、镜像站与社区代理**只负责字节搬运，绝不被授予信任权重**；只要本地 SHA-256 或签名验不过，立即丢弃并切换源。
- **孤立发布通道分支（Orphan Channel）**：若需要托管轻量的版本清单/元信息/规则索引供多源加速抓取，可建立独立的孤立分支（无代码提交历史，仅保留当前清单与签名文件），避免高频清单更新污染主代码分支历史。
