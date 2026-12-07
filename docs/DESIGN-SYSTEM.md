# 设计规范 · 乘隙 TOEIC

本文是跨机器迭代的设计依据。所有数值与实际代码一一对应，改设计时先改这里再改代码，或改完代码同步回来。

代码位置：`entry/src/main/ets/common/AppTheme.ets`（令牌）、`views/GlowBg.ets`（光感背景）、`pages/Index.ets`（底部栏）。

---

## 1. 设计原则

1. **暖而不燥**：底色不用纯白，用暖纸色 `#FAF7F2`，配低透明度彩色光晕，长时间阅读不刺眼。
2. **内容浮于光面**：所有信息装在白卡里，卡片浮在光感背景之上，形成层次而非平铺。
3. **色彩即语义**：橙=品牌动作，青=听力，琥珀=阅读，紫=AI。同一语义永远同色。
4. **一眼读到进度**：目标、差距、里程碑用数字 + 进度条直给，不靠文字描述。

---

## 2. 色彩系统

### 品牌与语义色

| 语义 | 变量 | 色值 | 浅色底 | 用途 |
|---|---|---|---|---|
| 品牌主色 | `brand` | `#E85D2A` | `brandSoft` `#FDEBDD` | 主按钮、选中态、进度条、强调 |
| 品牌深 | `brandDeep` | `#B3470F` | — | 标题强调文字（比主色更沉稳、可读） |
| 听力青 | `teal` | `#0F766E` | `tealSoft` `#DCF2EE` | 听力模块、已完成状态 |
| 阅读琥珀 | `amber` | `#B45309` | `amberSoft` `#FDF0DC` | 阅读模块 |
| AI 紫 | `ai` | `#4F46E5` | `aiSoft` `#EAE8FC` | AI 讲解、智能组卷 |

### 中性色

| 语义 | 变量 | 色值 | 用途 |
|---|---|---|---|
| 页面底 | `bg` | `#FAF7F2` | 全局底色（暖纸） |
| 卡片 | `card` | `#FFFFFF` | 所有卡片 |
| 主文字 | `ink` | `#221C14` | 正文、标题 |
| 辅助文字 | `muted` | `#8A8071` | 说明、时间、次要标签 |
| 描边 | `line` | `#EFE8DB` | 卡片 1px 描边、分割线 |

### 状态色

`success #16A34A` / `warning #D97706` / `danger #DC2626`

### 使用约束

- 大面积底色只用 `bg` 与 `card`，彩色仅用于**小面积**（图标、进度条、标签、选中态）。
- 卡片内文字优先 `ink`；弱化信息用 `muted`；不要用纯黑 `#000`。
- 强调标题用 `brandDeep` 而非 `brand`——主色在浅背景上对比度不足以承载文字。
- 深色渐变卡（Hero）内部文字用白色，次级文字用 `#E8FFFFFF`（91% 白）。

---

## 3. 排版层级

| 字号 | 字重 | 场景 |
|---|---|---|
| 34 | Bold | Hero 主数字（目标分数） |
| 18 | Bold / Medium | 底部 Tab 标签 |
| 17 | Bold | 区块标题、卡片标题 |
| 16 | Bold | 任务图标内的字符 |
| 15 | Bold | 条目标题、数据标签 |
| 15 | Regular | 正文 |
| 14 | Regular | 辅助说明 |
| 13 | Regular | 次要说明、时间、单位 |
| 12 | Bold / Regular | 极小标签（里程碑周数、状态） |

**行高**：不显式设置，靠容器 `space` 控制节奏（`Column({ space: 2/4/6/8 })`）。

**截断**：单行说明统一 `.maxLines(1)` + `.textOverflow({ overflow: TextOverflow.Ellipsis })`。

---

## 4. 间距

固定刻度 `AppSpace`：`4 / 8 / 12 / 16 / 20`

约定：
- 卡片内边距：主卡 `14`，次级卡 / 条目行 `12`
- 元素间距：紧贴 `2`，同组 `4`，分段 `6–8`，区块间 `12–16`
- 页面左右边距：`16`

---

## 5. 圆角与描边

| 圆角 | 用途 |
|---|---|
| `14` | 主内容卡片（PhaseCard 等） |
| `12` | 次级卡片、任务行、里程碑 chip |
| `9` | 小图标底座（40×40 色块） |
| `99` | 胶囊标签、圆形按钮 |

**描边**：白色卡片统一 `border({ width: 1, color: AppColors.line })`，不用阴影取代描边；阴影只留给浮起元素（Hero、Tab 栏）。

---

## 6. 阴影

| 元素 | 参数 |
|---|---|
| Hero 渐变卡 | `radius 24, color #40E85D2A, offsetX 0, offsetY 10` |
| 底部 Tab 栏 | `radius 28, color #16000000, offsetX 0, offsetY -8` |
| Tab 选中光晕 | `radius 22, color #40E85D2A, offsetX 0, offsetY 8` |

阴影颜色带品牌色（橙），而非中性黑——这是让界面"发光"的关键细节之一。

---

## 7. 沉浸光感背景 `GlowBg`

所有页面统一用 `GlowBg` 包裹，形成一致的漂浮光感。

**结构**：四层模糊彩色圆 + 顶部柔光渐变 + 底色。

| 层 | 直径 | 位置 (x,y) | 填充 | blur | 呼吸周期 | 位移 |
|---|---|---|---|---|---|---|
| 1 左上品牌橙 | 360 | `-140, -160` | `#12E85D2A`（7%） | 72 | 7000ms | `+28, +16` |
| 2 右上琥珀 | 300 | `278, -78` | `#10F2A93B`（6%） | 62 | 9000ms | `-22, +11` |
| 3 左下青 | 280 | `-120, 610` | `#0C0F766E`（5%） | 54 | 8000ms | `+24, -10` |
| 4 右下 AI 紫 | 260 | `292, 664` | `#0A4F46E5`（4%） | 52 | 6500ms | `-18, -9` |

顶部柔光：`linearGradient({ angle: 180, colors: [[0x00FFFFFF, 0.0], [0x0DFFFFFF, 0.55]] })`，把上方光晕压暗一点，保证顶部标题可读。

**动画机制**：`@State breathe` 在 `onAppear` 置 `true`，每个圆用 `.translate()` 读取该状态，并配 `.animation({ duration, curve: Curve.EaseInOut, iterations: -1, playMode: PlayMode.Alternate })` 实现无限往返漂浮。四层周期互不相同（6.5s–9s），避免同步呼吸造成的机械感。

**为什么用 `translate` 而不是直接改 `position`**：`position` 参与布局计算，动画会触发重排；`translate` 是绘制变换，性能更好。

**关键约束**：`GlowBg` 带 `@BuilderParam`，`@Entry` 页面不能把它当唯一根节点（详见 `CHANGELOG` 的编译问题记录）。正确写法：

```ets
build() {
  Stack() {
    GlowBg() { /* 内容 */ }
  }.width('100%').height('100%')
}
```

Tab 内使用时，再套一层 `Column` 承载 `layoutWeight`：

```ets
Column() {
  GlowBg() { this.TabContent() }
}.width('100%').layoutWeight(1)
```

---

## 8. 底部 Tab 栏

自定义实现（`pages/Index.ets`），不使用系统 `Tabs` 组件，以便完全控制选中光晕。

| 项 | 规格 |
|---|---|
| 栏高 | `74` |
| 背景 | `#EFFFFFFF`（94% 白）+ `backdropBlur(18)` 磨砂玻璃 |
| 顶部高光 | 1px 高，`linearGradient({ angle: 90, colors: [[0x00E85D2A,0], [0x40E85D2A,0.5], [0x00E85D2A,1]] })`，中段 25% 橙 |
| 阴影 | `radius 28, #16000000, offsetY -8` |
| 图标 | `Path` 线性图标，`23×23`，圆头圆角连接 |
| 图标描边 | 选中 `2.2` / 未选中 `1.7` |
| 图标颜色 | 选中 `brand` / 未选中 `muted` |
| 标签字号 | `18` |
| 标签字重 | 选中 `Bold` / 未选中 `Medium` |
| 标签颜色 | 选中 `brandDeep` / 未选中 `muted` |
| 单项高度 | `74`，`layoutWeight(1)` 均分五列 |
| 图标与标签间距 | `3` |

**选中态光晕（双层叠加）**

```ets
Circle({ width: 50, height: 50 })
  .fill('#14E85D2A')
  .shadow({ radius: 22, color: '#40E85D2A', offsetX: 0, offsetY: 8 })
Circle({ width: 40, height: 40 })
  .fill('#1FE85D2A')
```

外层 50px 淡光 + 投影营造"发光的底座"，内层 40px 稍浓作为亮芯，图标叠在最上。

**五个图标的路径语义**

| Tab | 图形 |
|---|---|
| 首页 | 房屋（屋顶折线 + 屋身） |
| 学习 | 摊开的书（双页 + 中缝） |
| 练习 | 铅笔（笔身斜线 + 笔尖三角） |
| 模考 | 圆形表盘 + 指针（限时） |
| 我的 | 头像（圆头 + 肩线） |

---

## 9. 应用图标

分层图标，位于 `AppScope/resources/base/media/`（1024）与 `entry/src/main/resources/base/media/`（288 / 启动图 144）。由 `tools/icon/generate_icon.py` 生成，**不要手动改 PNG**。

**视觉**：橙红→琥珀对角渐变（上红下黄）+ 白色字母 T + 开口圆环 + 圆点。寓意"碎片时间的持续积累"。

**几何参数（1024×1024 画布）**

| 元素 | 参数 |
|---|---|
| T 横杠 | `x 306–718, y 268–373`（270×105） |
| T 竖杆 | `x 457–567, y 268–786`（110×518） |
| 圆环圆心 | `(512, 511.5)` |
| 圆环中线半径 / 线宽 | `392.5` / `23.5` |
| 圆环弧起止角 | `38.2° → 343.2°`（0°=右，顺时针），带圆头端帽 |
| 圆点圆心 / 半径 | `(858.5, 694.5)` / `35.5` |
| 前景整体缩放 | `0.95`（居中，四周留呼吸空间） |
| 圆角半径比 | `250/1024 ≈ 24.4%` |

**分层策略**

- **背景层**：对参考图干净区域做二次多项式拟合（8 项基函数）重建平滑渐变，避免直接抠图带来的残留与色带。
- **前景层**：按上表参数矢量重绘，4× 超采样后降采样，边缘锐利无锯齿。
- 前景内容控制在半径 512 的内切圆内，任意遮罩形状下都不会被裁。

**替换图标步骤**：改 `tools/icon/generate_icon.py` 里的几何常量或换 `tools/icon/source/icon-reference-1024.png`，然后执行脚本（见 `tools/icon/README.md`）。

---

## 10. 页面清单

| 页面/视图 | 是否套 GlowBg | 备注 |
|---|---|---|
| `pages/Index`（Tab 容器） | ✅ 仅内容区，底部栏不套 | 底部栏需要独立磨砂层 |
| `views/HomeView` | ✅ | Hero 渐变卡 + 多个白卡 |
| `views/LearnView` | ✅ | |
| `views/PracticeView` | ✅ | |
| `views/MockView` | ✅ | |
| `views/ProfileView` | ✅ | |
| `pages/Quiz` | ✅ | 根节点包 `Stack` |
| `pages/LearnDetail` | ✅ | 同上 |
| `pages/MockReport` | ✅ | 同上 |
| `pages/GoalSettings` | ✅ | 同上 |
| `pages/Guard` | ✅ | 同上 |

---

## 11. 常见改动指引

**改主色**：只改 `AppTheme.ets` 的 `brand / brandDeep / brandSoft`，光晕与 Tab 高光里的硬编码色值需同步（`GlowBg.ets` 第 19、22 行附近的 `#12E85D2A`，`Index.ets` 的 `#40E85D2A` 系列、`#14/#1F`）。

**改 Tab 标签字号**：`Index.ets` → `TabItem` 里 `Text(label).fontSize(18)`；同时注意栏高 `74` 是否仍容纳（图标 50 + 间距 3 + 文字约 24）。

**加一级 Tab**：`TabItem` 调用处加一行、补一个 `@Builder IconXxx`、`TabContent` 加一个分支、`main_pages.json` 无需改（Tab 是视图切换而非路由）。

**加二级页面**：新建 `pages/Xxx.ets`（`@Entry` + 根节点 `Stack` 包 `GlowBg`），在 `resources/base/profile/main_pages.json` 的 `src` 数组登记，用 `router.pushUrl({ url: 'pages/Xxx' })` 跳转。

**降低光晕强度**（觉得太花）：把四层 `fill` 的 alpha 前缀统一降一档，如 `#12` → `#0E`、`#10` → `#0C`。
