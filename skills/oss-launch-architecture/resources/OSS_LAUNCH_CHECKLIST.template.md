# <PROJECT_NAME> 开源公开发布与洗净核查清单

首次开源上线或将私有孵化仓库转为公开前，逐项核验并全部打勾。

## 1. 定位与可发现性
- [ ] 仓库名称短小好记、命中细分搜索词、未与账号或生态头部项目撞车。
- [ ] 一句话 `Description` 与精选 `6~10` 个 `Topics` 已配置。
- [ ] `README.md` 完成黄金 30 秒转化结构（定位 -> 痛点 -> 矩阵 -> 架构图 -> Quick Start -> 非目标 -> 治理/许可）。
- [ ] 双语文档（如 `README.md` + `README.zh-CN.md`）已双向置顶互链且内容一致。

## 2. 协议、合规与全历史洗净
- [ ] 根目录 `LICENSE`、README 徽章、`CONTRIBUTING.md`、`PULL_REQUEST_TEMPLATE.md` 的协议标识完全一致。
- [ ] 若采用含排除条款的协议（如 MITNC-1.0），已确认文档、安装脚本及生态推荐无自相矛盾表述。
- [ ] 第三方依赖与引用内容已完成许可兼容性确认。
- [ ] 已扫描**全部 Git 历史**（含旧提交/分支/Tag），无私钥、Token、密码、内部域名或真实个人/客户隐私。
- [ ] 若发现历史泄露，已先轮换凭证并彻底清理历史。

## 3. 分支保护与自动合并治理
- [ ] `.github/CODEOWNERS` 已绑定真实维护者账号。
- [ ] `main` 分支保护已开启：禁强推/删分支、强制 PR、CI 必检项严格匹配、1 位 Code Owner 审批、新提交作废旧审批。
- [ ] `auto-merge.yml` 与仓库 `allow_auto_merge` / `allow_squash_merge` / `delete_branch_on_merge` 已配置到位。
- [ ] 提交作者身份规范一致，无违规自动尾注。

## 4. 低噪音社区入口
- [ ] 已配置 `.github/ISSUE_TEMPLATE/config.yml` 关闭空白 Issue，并设置私密安全漏洞反馈入口。
- [ ] 结构化 YAML Issue 表单与 `PULL_REQUEST_TEMPLATE.md` 已就绪。
- [ ] `SECURITY.md`、`CONTRIBUTING.md` 与 `CODE_OF_CONDUCT.md` 已落盘且链接有效。

## 5. 发布物与安装链路
- [ ] 一键安装脚本 / 发布包已在目标平台沙盒环境完成验证。
- [ ] 如有二进制/打包发布物，已附带 `SHA256SUMS.txt`、签名及防降级验证策略。
- [ ] 所有示例与演示产物均已脱敏，不含本机临时缓存或测试配置。
