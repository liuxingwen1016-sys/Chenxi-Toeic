# 技术架构 · 乘隙 TOEIC

面向"继续迭代"的架构说明：每层职责、数据怎么流动、哪些地方是预留的扩展点。

---

## 1. 技术栈

| 层 | 选型 |
|---|---|
| 语言 | ArkTS（TypeScript 严格子集） |
| UI | ArkUI 声明式（`@Component` / `@Builder` / `@BuilderParam`） |
| 导航 | `@ohos.router`（`router.pushUrl` / `router.back`） |
| 持久化 | `@kit.ArkData` Preferences（key-value，JSON 序列化） |
| 状态共享 | `AppStorage` + `@StorageLink` |
| 日志 | `@kit.PerformanceAnalysisKit` hilog |
| 构建 | hvigor（`hvigorw assembleHap`） |

无第三方 UI 库、无网络请求、无后端。数据全部落在设备本地。

---

## 2. 分层

```
entry/src/main/ets/
├── entryability/EntryAbility.ets   应用入口：读本地数据 → 注入 AppStorage → 加载首页
├── common/AppTheme.ets             设计令牌（纯常量，无逻辑）
├── data/AppStore.ets               持久化读写（唯一碰 Preferences 的地方）
├── model/                          纯逻辑层，不引用 UI
│   ├── GoalModel.ets               目标、守护配置、默认值
│   ├── PlanEngine.ets              目标 → 倒计时 / 里程碑 / 阶段 / 场景任务
│   ├── QuizModel.ets               题库、知识点、会话结构
│   ├── DiagnosisEngine.ets         判分 → 画像 → 薄弱排序 → 报告
│   └── AiEngine.ets                讲解与文案生成（模板实现，可替换）
├── views/                          五个 Tab 视图（无路由，由 Index 切换）
└── pages/                          路由页面（Index + 五个二级页）
```

**约束**：`model/` 不 import 任何 `views/`、`pages/`、`@kit.ArkUI`；UI 层不直接调 Preferences，一律走 `AppStore`。这样引擎逻辑可单独测试、可移植。

---

## 3. 启动与数据流

```mermaid
flowchart TD
    A[EntryAbility.onCreate] --> B[AppStore.load*]
    B --> C[Preferences 读取 JSON]
    C --> D[AppStorage.setOrCreate]
    D --> E[页面 @StorageLink 双向绑定]
    E --> F[用户操作 → 修改状态]
    F --> G[AppStore.save* 写回 Preferences]
    G --> D
```

关键点：**Preferences 只负责落盘，AppStorage 是运行时唯一真源**。页面读的是 AppStorage，写的时候同步落盘，避免两套状态不一致。

`EntryAbility.onCreate` 注入的五个全局键：

| 键 | 类型 | 内容 |
|---|---|---|
| `goalInfo` | `GoalInfo` | 目标分数、考试日期、每日时长 |
| `guardInfo` | `GuardConfig` | 自律守护开关与阈值 |
| `scoreHistory` | `ScoreRecord[]` | 历次模考成绩 |
| `learnQueue` | `string[]` | 待学知识点 id 队列 |
| `todayProgress` | `TodayProgress` | 今日完成分钟数 |

---

## 4. 状态管理约定

| 场景 | 用法 |
|---|---|
| 跨页面共享的持久数据 | `@StorageLink('goalInfo')` 等 |
| 单页内 UI 状态 | `@State` |
| 从父组件传入的只读数据 | 普通 `@Prop` / 参数 |
| 需要跨次启动保留 | 落 Preferences |

**保存时机**：用户点"保存/确认"时立即 `save*`，不做延迟批量——减少杀进程丢数据的风险。

---

## 5. 领域模型与引擎

### GoalModel

```ts
interface GoalInfo { targetScore: number; examDate: string; dailyMinutes: number; /* ... */ }
interface GuardConfig { enabled: boolean; thresholdPercent: number; apps: string[]; }
```

`DEFAULT_GOAL` / `DEFAULT_GUARD` 是首次启动的兜底值；`GUARD_CANDIDATES` 是守护页可勾选的应用清单。

### PlanEngine — 目标翻译成每日动作

| 常量/函数 | 作用 |
|---|---|
| `PLAN_WEEKS = 32` | 计划总周数（32 周阶段曲线） |
| `BASELINE_SCORE = 465` | 初始基线分（首次模考前用它估差距） |
| `daysUntil(examDate)` | 距考试天数 |
| `currentWeek(examDate)` | 当前处于第几周 |
| `buildMilestones(goal)` | 生成里程碑链（含目标分、周次） |
| `currentPhase(goal)` | 当前阶段信息：名称、周区间、本周重点、出口条件 |
| `todayTasks(goal)` | 今日场景任务（通勤/午休/睡前） |

规则来自 PRD 的「里程碑与阶段规则」「场景与时间规则」。改计划逻辑只动这个文件。

### QuizModel — 题库与知识点

- `Question`：题干、选项、答案、解析、`knowledgeId[]`、`part`（题型分区）
- `KnowledgePoint`：知识点 id、名称、所属域（语法点/词汇域/技能）
- `KNOWLEDGE_BASE` / `QUESTION_BANK` 为内置静态数据

题目预映射知识点，是诊断引擎能做**确定性统计**的前提——不依赖模型判断"这题考什么"。

### DiagnosisEngine — 只做统计，不做生成

| 函数 | 输出 |
|---|---|
| `buildReport(questions, answers, date)` | `ExamReport`：总分、分项分、知识点正确率、强/中/弱画像、薄弱排序 |
| `questionsByKnowledge(id, bank, n)` | 按知识点抽题 |
| `questionsByPart(part, bank, n)` | 按题型抽题 |

**刻意不使用 AI 判分**，保证估分可复现、可解释。

### AiEngine — 唯一预留替换的模块

`TemplateAiEngine` 用确定性模板（规则拼装、固定例句）生成讲解与文案：

| 方法 | 用途 |
|---|---|
| `explain(q, selected)` | 单题讲解 |
| `pickQuestions(knowledgeIds, bank, count)` | 智能组卷（当前为队列优先级抽题） |
| `diagnosisSummary(stats)` | 报告 AI 摘要 |
| `tomorrowPlan(weakNames, phase)` | 明日计划建议 |
| `examplesFor` / `ruleFor` / `pitfallsFor` / `knowledgePoint` | 知识胶囊内容 |

**替换为真实端侧模型的方式**：实现同名同签名的方法（`explain`、`diagnosisSummary`、`tomorrowPlan` 等），把导出单例 `aiEngine` 换成新实现即可，UI 层无需改动。模板实现同时充当模型的降级兜底层。

---

## 6. 页面路由

`resources/base/profile/main_pages.json` 登记：

| 路由 | 说明 |
|---|---|
| `pages/Index` | 主入口，五个 Tab 切换（非路由跳转） |
| `pages/Quiz` | 答题（练习/模考共用，靠参数区分模式） |
| `pages/LearnDetail` | 知识胶囊详情 |
| `pages/MockReport` | 模考报告 |
| `pages/GoalSettings` | 目标与资料编辑 |
| `pages/Guard` | 自律守护 |

**新增页面**：建 `@Entry` 文件 → 根节点用 `Stack` 包 `GlowBg` → 登记 `main_pages.json` → `router.pushUrl({ url: 'pages/Xxx' })`。

---

## 7. 平台边界与已知限制

**自律守护**：第三方应用无法通过公开 API 硬性禁止其他应用运行。V1 的定位是"系统限额引导 + 检测提醒"——引导用户到系统「屏幕时间管理」设限，应用内做状态检测与提醒。这个边界写在 `pages/Guard.ets` 头部注释里，避免后续误以为可以实现强制拦截。

**数据**：全部本地、无账号、无云同步。跨设备不自动同步。

**端侧模型**：当前为模板引擎，未接入 HiAI / MindSpore Lite。

---

## 8. 后续迭代建议

| 优先级 | 方向 | 落点 |
|---|---|---|
| 高 | 接入真实端侧模型 | `model/AiEngine.ets`，保持接口不变 |
| 高 | 题库扩充 + 真题导入 | `model/QuizModel.ets`，考虑拆分为独立数据文件或 JSON 资源 |
| 中 | 云同步 / 多端 | 新增 `data/RemoteStore.ets`，AppStorage 键不变 |
| 中 | 守护功能接系统屏幕时间能力 | `pages/Guard.ets`，需查 HarmonyOS 对应 Kit 权限 |
| 低 | 深色模式 | `AppTheme.ets` 改为双主题，`GlowBg` 光晕强度按主题分档 |
| 低 | 平板 / 2in1 自适应布局 | `module.json5` 已声明设备类型，目前 UI 为手机竖屏单列 |
