# Security Policy

## 安全边界说明

`arch-skills` 主要由结构化 Markdown 规范、模板与轻量安装/校验脚本组成：

- 安装脚本（`install.sh`、`install.ps1`）仅向用户显式指定的 `.agents/skills/` 目录写入 Skill 文件，不请求管理员提权、不修改系统环境变量、不执行后台驻留进程。
- 合规预检脚本（`skills/project-blueprint/scripts/preflight-check.sh`）与验证脚本（`scripts/validate_skills.py`）均为只读本地检查，不联网、不上传任何仓库内容。

## 报告安全漏洞

如果你在安装脚本、GitHub Workflows 或规范脚本中发现任意命令注入、路径穿越、供应链投毒风险或敏感信息泄露，**请勿直接提交公开 Issue**：

1. 通过本仓库的 **GitHub Security Advisories（私密漏洞报告）** 提交；
2. 附上复现步骤、受影响文件与修复建议；
3. 维护者将在 72 小时内响应确认并协调修复。
