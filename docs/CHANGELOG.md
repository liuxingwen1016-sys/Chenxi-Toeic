# 迭代记录

按时间倒序。记录「做了什么 + 为什么 + 踩了什么坑」，方便换机器续接时快速对齐上下文。

---

## 2026-12-07

### 归档 · 设计与技术文档

- 新增 `README.md`、`docs/DESIGN-SYSTEM.md`、`docs/ARCHITECTURE.md`、`docs/CHANGELOG.md`。
- 归档产品方案 `docs/prd/chenxi-toeic-prd.html`（含 `_shared/` 依赖，离线可直接打开）。
- 图标生成脚本落库 `tools/icon/generate_icon.py`，附带参考图，可在任意机器重跑复现。
- 目的：换电脑续接时不用重新摸一遍设计参数与架构。

### 新增 · 应用图标

**设计**：橙红→琥珀对角渐变 + 白色字母 T + 开口圆环 + 圆点，寓意"碎片时间的持续积累"。

**实现**：拆成 HarmonyOS 分层图标（背景层 + 前景层），而非直接使用一张 PNG。

- 背景层：对参考图的干净橙色区域做二次多项式拟合（8 项基函数，最小二乘）重建渐变，残差 RMS < 0.5。
- 前景层：按测量得到的几何参数矢量重绘，4× 超采样后降采样。
- 导出：`app_icon 41` / `default_icon 114` / `background+foreground 1024`（AppScope）、`background+foreground 288` / `startIcon 144`（entry）。

**踩坑记录（重要）**

1. **不要直接从 AI 生成图抠前景**。原图白色图形边缘带一圈红色描边像素，用软阈值 alpha 提取会产生毛刺条纹，缩放后更明显。矢量重绘才是干净解。
2. **不要用行/列插值补背景层里的图形区域**。圆环是环状结构，水平插值要在环顶部跨越 400+px 的空白，会沿环产生一条横向色带。必须是二维插值。
3. **不要用 Jacobi 迭代扩散做填充**。收敛时间是 O(N²)：T 内部最大空白约 205px，跑 1200 轮后中心像素仍是近白色。可用的替代是"最近邻 BFS 填充 + 大半径高斯平滑"，或直接多项式拟合。
4. 分层图标前景内容控制在半径 512 的内切圆内，任意遮罩形状下都不会被裁。

### 重构 · 底部 Tab 栏

原为系统 `Tabs`，标签 15pt、栏高 66、选中态只有一个淡橙色圆底，字号偏小、选中感偏弱。

改为自定义实现（`pages/Index.ets`）：

- 标签字号 **15 → 18**，未选中 Medium、选中 Bold
- 栏高 **66 → 74**，点击区域同步加大
- 选中态升级为**双层光晕底座**（50px 淡光 + 投影、40px 亮芯），配品牌色图标
- 栏背景改为**磨砂玻璃**（`backdropBlur(18)` + 94% 白），顶部加 1px 品牌橙渐变高光，形成"上沿受光"的立体感
- 图标统一为 23×23 线性 Path，选中描边 2.2 / 未选中 1.7

### 优化 · 沉浸光感覆盖全部页面

`views/GlowBg.ets` 升级：

- 光晕由 3 层增至 4 层，新增**右下 AI 紫**，与语义色体系对齐
- 四层以**互不相同的周期**（6.5s–9s）缓慢漂浮，`PlayMode.Alternate` 往返，避免同步呼吸的机械感
- 动画走 `translate`（绘制变换）而非 `position`（参与布局），避免重排
- 顶部叠加柔光渐变，压暗上方光晕保证标题可读
- 覆盖全部 11 个页面/视图

### 修复 · 编译失败（9 个 ArkTS 错误）

接手时构建是红的：13:06 之前的构建全部 `BUILD SUCCESSFUL`，14:10 起 `BUILD FAILED`。

三处根因与对应改法：

| 现象 | 原因 | 改法 |
|---|---|---|
| `@Entry` 页面编译报错 | 把带 `@BuilderParam` 尾随闭包的 `GlowBg` 当作唯一根节点 | 外面包一层 `Stack`，`GlowBg` 作为其中子节点 |
| `Declaration or statement expected` | `GlowBg() { if/else }.layoutWeight(1)` —— 尾随闭包之后不能再链式接属性 | if/else 抽成 `@Builder TabContent()`，外层再套 `Column` 承载 `layoutWeight` |
| `onAppear` 调用报错 | 误把它当生命周期**方法**调用 | 它是**属性**，写成 `.onAppear(() => { ... })` |

修复后 `hvigorw assembleHap` → `BUILD SUCCESSFUL`。

> 命令行构建需用 DevEco 自带工具链（本机无独立 JDK），命令见 `README.md`。

---

## 接手时的基线状态

- 五个 Tab + 五个二级页面的骨架已完成，页面结构与交互逻辑可用。
- 数据层（Preferences + AppStorage）、四个引擎（Plan / Diagnosis / Ai / Quiz）齐备。
- AI 为确定性模板引擎，未接端侧模型。
