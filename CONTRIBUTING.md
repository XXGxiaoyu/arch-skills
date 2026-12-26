# Contributing to `arch-skills`

感谢你对 **arch-skills** 的关注与贡献。本仓库的所有变更均严格走 Pull Request 审查与自动合并流程。

## 贡献流程

```text
Fork 仓库 -> 创建语义化分支 -> 本地修改并跑校验 -> 发起 Pull Request
  -> 自动 CI 审查（Linux 校验 + 安装测试 + Windows PowerShell 安装测试）
  -> 仓库维护者 (@XXGxiaoyu) 人工 Review & Approve
  -> 若有新推送：旧审批自动失效并重跑 CI
  -> GitHub Auto-Merge 自动 Squash 合并并删除分支
```

## 分支与提交规范

- **分支命名**：`feat/<name>`、`fix/<name>`、`docs/<name>`、`ops/<name>`
- **提交信息（Conventional Commits）**：`<type>(<scope>): <subject>`（如 `feat(skills): add api-contract-design`、`fix(install): handle spaces in target path`）
- **作者署名**：使用清晰的个人/团队维护者身份，禁止在提交信息中附带任何 AI/Agent `Co-authored-by` 尾注。

## 新增或修改 Skill 的准入标准

1. **完全独立**：每套 Skill 必须可以单独安装、单独生效，不得要求依赖本仓库中的另一套 Skill。
2. **渐进式披露**：主 `SKILL.md` 保持精简清晰（YAML frontmatter 的 `name` 与目录名完全一致），深度内容拆入 `references/`、`resources/` 或 `scripts/`。
3. **技术栈无关优先**：除非提案明确约定，不要在通用架构类 Skill 中硬绑定特定语言、框架或私有商业产品。
4. **双语入口同步**：新增 Skill、修改安装脚本参数或变更顶层结构时，必须在同一 PR 内同步更新 `README.md` 与 `README.zh-CN.md`。
5. **本地必跑验证**：

```bash
python3 scripts/validate_skills.py
```

如修改了 `install.sh` 或 `install.ps1`，请在对应平台运行沙盒安装测试，并在 PR 描述中贴出结果摘要。

## 不接受的 PR

- 未经 Issue 讨论的大规模重构或破坏现有 Skill 边界的混杂提交；
- 含有真实密钥、Token、私有域名、客户数据或未经脱敏日志的提交；
- 与仓库主协议冲突的第三方复制内容。

## 协议与合规声明

向本仓库提交 Pull Request 即表示你同意你的贡献依据本仓库根目录的 **[MIT + NO CLAUDE License (MITNC-1.0)](./LICENSE)** 发布，并确认你并非该协议第 2 条定义的受限主体（Excluded Party）。
