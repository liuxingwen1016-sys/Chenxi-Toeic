# 乘隙 TOEIC

> 把碎片时间，变成托业分数。

鸿蒙（HarmonyOS / ArkTS）托业备考应用。以「碎片时间 × 目标倒计时」为内核，把通勤、午休、睡前的零散时间组织成每天可执行的备考动作，并用量化里程碑把长期目标拆成每周可验证的进度。

---

## 项目概览

| 项 | 值 |
|---|---|
| 应用名 | 乘隙 TOEIC |
| 包名 | `com.chenxi.toeic` |
| 平台 | HarmonyOS（ArkTS / ArkUI 声明式） |
| SDK | compatible / target `26.0.0` |
| 版本 | 1.0.0 (versionCode 1000000) |
| 设备 | phone / tablet / 2in1 |
| 代码规模 | 20 个 `.ets` 文件，约 4,000 行 |
| 仓库 | https://github.com/liuxingwen1016-sys/Chenxi-Toeic |

---

## 功能模块

**五个主 Tab**

| Tab | 视图 | 职责 |
|---|---|---|
| 首页 | `views/HomeView` | 目标仪表盘：目标分 / 倒计时 / 差距条 / 里程碑链 / 当前阶段 / 今日任务 / 守护状态 |
| 学习 | `views/LearnView` | 知识胶囊（规则 + 例句 + 易错点），与薄弱队列联动 |
| 练习 | `views/PracticeView` | 分题型练习 + 智能组卷 |
| 模考 | `views/MockView` | 全真 / 半套 / 限时模考，结束后跳转诊断报告 |
| 我的 | `views/ProfileView` | 个人档案、设置入口 |

**五个二级页面**

| 页面 | 文件 | 职责 |
|---|---|---|
| 答题 | `pages/Quiz` | 练习与模考共用：计时、判分、模板讲解、错题本、知识点入队 |
| 知识胶囊详情 | `pages/LearnDetail` | 讲解内容 → 5 题验证闭环 |
| 模考报告 | `pages/MockReport` | 总分 / 分项 / 知识点画像 / AI 摘要，薄弱点一键加入计划 |
| 目标与资料 | `pages/GoalSettings` | 目标分数、考试日期、每日时长，改动后计划重排 |
| 自律守护 | `pages/Guard` | 任务未达成时的应用限额引导与状态展示 |

---

## 快速开始

### 用 DevEco Studio（推荐）

1. 安装 DevEco Studio（需支持 HarmonyOS SDK API 26），并在 SDK Manager 里装好对应 SDK。
2. `File → Open` 选择本仓库根目录（即 `ToeicApp/`，含 `build-profile.json5` 的那一层）。
3. 等待 Sync 完成（`ohpm` 依赖极少，通常很快）。
4. **先配置签名**，见下方「换电脑后必做」。
5. 选设备后点运行。

### 命令行构建

本机系统未必有独立 JDK，直接用 DevEco 自带的工具链最稳：

```bash
cd ToeicApp

export DEVECO_SDK_HOME="/Applications/DevEco-Studio.app/Contents/sdk"
export JAVA_HOME="/Applications/DevEco-Studio.app/Contents/jbr/Contents/Home"
export PATH="/Applications/DevEco-Studio.app/Contents/tools/node/bin:\
/Applications/DevEco-Studio.app/Contents/tools/ohpm/bin:\
/Applications/DevEco-Studio.app/Contents/tools/hvigor/bin:\
$JAVA_HOME/bin:$PATH"

hvigorw assembleHap --mode module -p product=default -p buildMode=debug --no-daemon
```

产物在 `entry/build/default/outputs/default/`。

---

## 换电脑后必做（重要）

**1. 重新配置签名。**

`build-profile.json5` 的 `signingConfigs` 里记录的是上一台机器的绝对路径和本地调试密钥：

```json5
"certpath": "/Users/<原机器>/.ohos/config/default_ToeicApp_xxx.cer",
"storeFile": "/Users/<原机器>/.ohos/config/default_ToeicApp_xxx.p12"
```

换机器后这些文件不存在，构建会直接失败。在新机器上：

- DevEco Studio → `File → Project Structure → Signing Configs`
- 勾选 **Automatically generate signature**（需登录华为账号），IDE 会重新生成一套指向本机的配置
- 或用你自己的 `.p12` / `.cer` / `.p7b` 手动填写

> 这套配置只是本地调试签名，不含业务密钥；但提交前如涉及他人机器路径，建议随手清掉再提交。

**2. 确认 SDK 版本。** `compatibleSdkVersion` / `targetSdkVersion` 为 `26.0.0`，新机器 SDK 版本不一致时改这里。

**3. 重新装依赖（如需要）。** 仓库未提交 `oh_modules/`，DevEco 打开后会自动 sync；命令行可执行 `ohpm install`。

---

## 目录结构

```
ToeicApp/
├── AppScope/
│   ├── app.json5                 应用级配置（bundleName、图标、版本）
│   └── resources/base/media/      分层图标（1024 背景/前景）+ app_icon / default_icon
├── entry/
│   └── src/main/
│       ├── ets/
│       │   ├── common/AppTheme.ets        设计令牌：配色、间距
│       │   ├── data/AppStore.ets          本地持久化（preferences）
│       │   ├── model/                     领域模型与引擎
│       │   │   ├── GoalModel.ets          目标、守护配置
│       │   │   ├── PlanEngine.ets         目标 → 倒计时 / 里程碑 / 阶段 / 任务
│       │   │   ├── QuizModel.ets          题库与知识点
│       │   │   ├── DiagnosisEngine.ets    判分 / 画像 / 薄弱排序
│       │   │   └── AiEngine.ets           讲解引擎（确定性模板，可换成端侧模型）
│       │   ├── views/                     五个 Tab 视图 + GlowBg 光感背景
│       │   ├── pages/                     主容器与五个二级页
│       │   └── entryability/
│       ├── resources/base/media/          运行时图标资源（288 分层 + 144 启动图）
│       └── module.json5
├── docs/                          设计与技术文档（见下）
├── tools/icon/                    图标生成脚本与参考图
├── build-profile.json5
└── hvigorfile.ts
```

---

## 文档索引

| 文档 | 内容 |
|---|---|
| [docs/DESIGN-SYSTEM.md](docs/DESIGN-SYSTEM.md) | 设计规范：配色、字号、圆角、阴影、光感背景、底部 Tab 栏、图标参数 |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | 技术架构：分层、数据流、状态管理、各引擎职责、扩展点 |
| [docs/CHANGELOG.md](docs/CHANGELOG.md) | 迭代记录 |
| [docs/prd/chenxi-toeic-prd.html](docs/prd/chenxi-toeic-prd.html) | 产品方案与高保真原型（含信息架构、里程碑规则、场景规则） |
| [tools/icon/README.md](tools/icon/README.md) | 图标如何重新生成 |

> PRD 是单文件 HTML，`.html` 与 `assets/`、`_shared/` 需保持相对位置，用浏览器直接打开即可阅读。

---

## 设计要点速览

- **暖纸底色** `#FAF7F2` + 四色光晕漂浮，避免大面积纯白造成的刺眼感。
- **品牌橙** `#E85D2A` 主行动色，**青** 表示听力、**琥珀** 表示阅读、**紫** 表示 AI——四个语义色贯穿全应用。
- **卡片化** 内容全部承载于白卡（圆角 12–14，1px 描边），浮在光感背景之上。
- 底部 Tab 栏为自定义实现：磨砂玻璃 + 选中态双层光晕，标签 18pt。

详细参数见 [docs/DESIGN-SYSTEM.md](docs/DESIGN-SYSTEM.md)。
