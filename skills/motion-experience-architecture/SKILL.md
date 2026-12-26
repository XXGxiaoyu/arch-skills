---
name: motion-experience-architecture
description: >-
  Framework-agnostic and style-agnostic architecture guide for UI interaction experience,
  physics-based motion systems, zero-rerender effect pipelines, semantic visual effects,
  desktop window/WebView integration, and staged UI alignment workflows. Use when designing
  motion architecture, auditing animation smoothness or effect restraint, building tactile
  interactive controls, integrating frameless/native desktop windows, or establishing
  a staged UI review workflow for a new project.
---

# Motion & Experience Architecture

一套完全技术栈无关、完全不预设视觉风格的 UI / 体验 / 动效 / 特效架构指南，适用于 Web、桌面 WebView / 原生应用及移动端。将视觉皮肤（配色、字体、圆角、材质）视为外部可替换层，仅聚焦于「物理动效体系、零重渲染管线、语义化特效克制、桌面窗口融合、分阶段对齐留底」。

## 核心铁律

1. **动效服务于空间连续性与状态认知**：动画用来回答“从哪来、到哪去、是否响应、是否在运行”，绝不阻塞主操作流程。
2. **物理参数收敛与全链路可打断**：全局只允许使用少数命名物理原语，禁止随手硬编码时长与缓动；进行中的动画必须支持中途无缝重定向。
3. **渲染通道分离（零重渲染）**：高频交互与指针特效直通渲染合成层，严禁在每帧输入中触发应用状态树 Diff 或布局重排。
4. **无语义不特效（No Ornament Without Signal）**：每一个光效、流动、磁吸或震荡都必须承载真实状态含义，严格控制并发特效上限与性能预算。
5. **先定档对齐、先验手感、再铺开留底**：新项目或大改版先锁定动效档位与规约文档，先落地 1 个最小原语/核心页确认手感，再分阶段扩展并留存基线。

## 按场景路由（渐进式加载）

仅按当前任务需要读取对应的参考手册与模板：

| 作业模式 | 触发场景 | 必读手册 / 模板 |
| :--- | :--- | :--- |
| **Mode A：新项目体验与动效定档** | 0->1 定义动效强度、零冲突组件分层、防返工确认流程 | [ui-alignment-and-staging-workflow.md](./references/ui-alignment-and-staging-workflow.md)<br>[motion-physics-and-pipeline.md](./references/motion-physics-and-pipeline.md)<br>[MOTION_SPEC.template.md](./resources/MOTION_SPEC.template.md) |
| **Mode B：动效引擎与零重渲染管线** | 设计统一物理原语、触觉控件、状态防回弹、卡顿优化与降级 | [motion-physics-and-pipeline.md](./references/motion-physics-and-pipeline.md) |
| **Mode C：特效选型与反廉价感审查** | 评估流光/聚光/磁吸/扫光/蓄力特效边界，开展阶段体验审查 | [semantic-effects-taxonomy.md](./references/semantic-effects-taxonomy.md)<br>[UI_REVIEW_CHECKLIST.template.md](./resources/UI_REVIEW_CHECKLIST.template.md) |
| **Mode D：桌面端窗口 / WebView 融合** | 自绘/扩展标题栏、拖拽热区防冲突、跨平台 DPI/图标/首帧防闪 | [desktop-window-integration.md](./references/desktop-window-integration.md) |

## 全局红线

- **严禁动画化布局重排属性**：高频动效仅限合成器属性（几何变换、透明度、裁剪路径、矢量描边偏移、着色器参数）。
- **严禁空转“假活跃”特效**：离线、空闲、静态展示态必须保持静止，仅在真实运行或交互瞬间激活特效。
- **严禁后台轮询打断用户操作**：控件处于拖拽、输入或异步保存期时，必须隔离外部快照刷新，杜绝数值“自动回弹”。
- **强制支持减少动态效果偏好**：响应系统无障碍降级设置，关闭位移弹跳与持续循环特效，保留清晰的状态切换反馈。
- **集中管理层级与原语**：禁止组件内散落魔法时长与随意超高浮层层级（如硬编码 `99999`）。

## 交付验收标准

- **Mode A**：已对齐动效强度档位（L0/L1/L2）与 5 个确认维度；落盘项目级 `MOTION_SPEC.md`；锁定单一动画内核与浮层层级表；先给出最小原语/核心页验证方案。
- **Mode B**：全链路参数归入 4 组命名物理原语；明确高频输入直通渲染层方案、防回弹状态锁、并发性能预算及降级阶梯。
- **Mode C**：每个保留的特效均通过「移除感知测试」与 T1~T4 语义分类；无反廉价感清单中的违规项；完成 `UI_REVIEW_CHECKLIST.md` 核查。
- **Mode D**：明确窗口铬层模式、可拖拽与非拖拽安全区划分、Windows/macOS 跨平台适配项（缩放/图标/安全区/越界钳制）及首帧零闪烁冷启动方案。
