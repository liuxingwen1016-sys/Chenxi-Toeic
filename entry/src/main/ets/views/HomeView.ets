/**
 * 乘隙 TOEIC · 首页仪表盘
 * 目标 / 现状 / 差距 / 里程碑 / 当前阶段 / 今日任务 / 守护状态
 */
import { router } from '@kit.ArkUI';
import { GoalInfo, GuardConfig, DEFAULT_GOAL, DEFAULT_GUARD } from '../model/GoalModel';
import {
  Milestone, PhaseInfo, SceneTask, BASELINE_SCORE,
  daysUntil, currentWeek, buildMilestones, currentPhase, todayTasks
} from '../model/PlanEngine';
import { TodayProgress } from '../data/AppStore';
import { AppColors } from '../common/AppTheme';
import { GlowBg } from './GlowBg';

@Component
export struct HomeView {
  @StorageLink('goalInfo') goal: GoalInfo = DEFAULT_GOAL;
  @StorageLink('guardInfo') guard: GuardConfig = DEFAULT_GUARD;
  @StorageLink('todayProgress') progress: TodayProgress = { date: '', doneMinutes: 0 };

  /** 每日任务底线：60 分钟 */
  private dailyTarget(): number {
    return 60;
  }

  /** 里程碑状态：已达成的周数 >= 里程碑周数 */
  private milestoneState(m: Milestone): string {
    const wk: number = currentWeek(this.goal.examDate);
    if (wk >= m.week) {
      return 'done';
    }
    if (wk >= m.week - 6) {
      return 'current';
    }
    return 'todo';
  }

  private guardActive(): boolean {
    const need: number = Math.round(this.dailyTarget() * this.guard.thresholdPercent / 100);
    return this.guard.enabled && this.progress.doneMinutes < need;
  }

  @Builder
  GoalHero() {
    Column({ space: 6 }) {
      Row() {
        Column({ space: 2 }) {
          Text('目标分数')
            .fontSize(14)
            .fontColor('#E8FFFFFF')
          Text(this.goal.targetScore.toString() + ' / 990')
            .fontSize(34)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Column({ space: 6 }) {
          Text('倒计时 ' + daysUntil(this.goal.examDate).toString() + ' 天')
            .fontSize(13)
            .fontColor(Color.White)
            .padding({ left: 10, right: 10, top: 4, bottom: 4 })
            .backgroundColor('#33FFFFFF')
            .borderRadius(99)
          Button('编辑资料')
            .fontSize(13)
            .fontColor(Color.White)
            .backgroundColor('#33FFFFFF')
            .borderRadius(99)
            .height(30)
            .padding({ left: 12, right: 12 })
            .onClick(() => {
              router.pushUrl({ url: 'pages/GoalSettings' });
            })
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')

      Row() {
        Text('最近模考 ' + BASELINE_SCORE.toString() + ' 分')
          .fontSize(14)
          .fontColor('#E8FFFFFF')
        Blank()
        Text('还差 ' + Math.max(0, this.goal.targetScore - BASELINE_SCORE).toString() + ' 分')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
      }
      .width('100%')

      // 差距条：听力 / 阅读（M1 用基线估算，待首次模考校准）
      Column({ space: 4 }) {
        Row() {
          Text('听力')
            .fontSize(13)
            .fontColor('#E8FFFFFF')
            .width(40)
          Progress({ value: 46, total: 100, type: ProgressType.Linear })
            .layoutWeight(1)
            .color(Color.White)
            .backgroundColor('#33FFFFFF')
            .height(6)
          Text('230/400')
            .fontSize(13)
            .fontColor(Color.White)
            .width(64)
            .textAlign(TextAlign.End)
        }
        .width('100%')

        Row() {
          Text('阅读')
            .fontSize(13)
            .fontColor('#E8FFFFFF')
            .width(40)
          Progress({ value: 47, total: 100, type: ProgressType.Linear })
            .layoutWeight(1)
            .color(Color.White)
            .backgroundColor('#33FFFFFF')
            .height(6)
          Text('235/400')
            .fontSize(13)
            .fontColor(Color.White)
            .width(64)
            .textAlign(TextAlign.End)
        }
        .width('100%')
      }
      .width('100%')
      .margin({ top: 4 })
    }
    .alignItems(HorizontalAlign.Start)
    .padding(16)
    .borderRadius(16)
    .linearGradient({
      angle: 135,
      colors: [[0xE85D2A, 0.0], [0xF2A93B, 1.0]]
    })
    .shadow({ radius: 24, color: '#40E85D2A', offsetX: 0, offsetY: 10 })
    .width('100%')
  }

  @Builder
  MilestoneChip(m: Milestone, state: string) {
    Column({ space: 2 }) {
      Text(m.score.toString())
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(state === 'done' ? AppColors.teal : AppColors.ink)
      Text('W' + m.week.toString())
        .fontSize(12)
        .fontColor(AppColors.muted)
      Text(state === 'done' ? '已达成' : (state === 'current' ? '进行中' : '未开始'))
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor(state === 'done' ? AppColors.success : (state === 'current' ? AppColors.brandDeep : AppColors.muted))
    }
    .alignItems(HorizontalAlign.Center)
    .padding({ top: 9, bottom: 9, left: 6, right: 6 })
    .width(84)
    .backgroundColor(state === 'current' ? AppColors.brandSoft : AppColors.card)
    .borderRadius(12)
    .border({ width: 1, color: state === 'current' ? AppColors.brand : AppColors.line })
  }

  @Builder
  PhaseCard(p: PhaseInfo) {
    Column({ space: 8 }) {
      Row() {
        Text(p.name)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.brandDeep)
        Blank()
        Text(p.range + ' · 第 ' + p.doneWeeks.toString() + '/' + p.totalWeeks.toString() + ' 周')
          .fontSize(13)
          .fontColor(AppColors.muted)
      }
      .width('100%')

      Text('本周重点：' + p.focus)
        .fontSize(15)
        .fontColor(AppColors.ink)

      Progress({
        value: Math.round(p.doneWeeks * 100 / Math.max(1, p.totalWeeks)),
        total: 100,
        type: ProgressType.Linear
      })
        .color(AppColors.brand)
        .backgroundColor(AppColors.brandSoft)
        .height(6)
        .width('100%')

      Text('出口条件：' + p.exit)
        .fontSize(13)
        .fontColor(AppColors.muted)
    }
    .alignItems(HorizontalAlign.Start)
    .padding(14)
    .width('100%')
    .backgroundColor(AppColors.card)
    .borderRadius(14)
    .border({ width: 1, color: AppColors.line })
  }

  @Builder
  TaskRow(t: SceneTask) {
    Row({ space: 10 }) {
      Text(t.iconText)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(t.scene === 'listen' ? AppColors.teal : (t.scene === 'noon' ? AppColors.brandDeep : AppColors.ai))
        .width(40)
        .height(40)
        .textAlign(TextAlign.Center)
        .borderRadius(9)
        .backgroundColor(t.scene === 'listen' ? AppColors.tealSoft : (t.scene === 'noon' ? AppColors.brandSoft : AppColors.aiSoft))

      Column({ space: 2 }) {
        Text(t.title)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.ink)
        Text(t.desc)
          .fontSize(13)
          .fontColor(AppColors.muted)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text(t.time)
        .fontSize(13)
        .fontColor(AppColors.muted)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(AppColors.card)
    .borderRadius(12)
    .border({ width: 1, color: AppColors.line })
  }

  build() {
    GlowBg() {
    Column() {
    Scroll() {
      Column({ space: 12 }) {
        // 头部
        Row() {
          Column({ space: 2 }) {
            Text('早上好，' + this.goal.name)
              .fontSize(21)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.ink)
            Text('距考试 ' + daysUntil(this.goal.examDate).toString() + ' 天 · ' + this.goal.examDate)
              .fontSize(14)
              .fontColor(AppColors.muted)
          }
          .alignItems(HorizontalAlign.Start)

          Blank()

          Text(this.goal.name.substring(0, 1))
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.brandDeep)
            .width(42)
            .height(42)
            .textAlign(TextAlign.Center)
            .borderRadius(17)
            .backgroundColor(AppColors.brandSoft)
        }
        .width('100%')

        this.GoalHero()

        // 里程碑
        Text('里程碑')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.muted)

        Scroll() {
          Row({ space: 8 }) {
            ForEach(buildMilestones(this.goal), (m: Milestone) => {
              this.MilestoneChip(m, this.milestoneState(m))
            }, (m: Milestone) => m.week.toString())
          }
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')

        // 当前阶段
        Text('当前阶段')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.muted)

        this.PhaseCard(currentPhase(this.goal))

        // 今日任务
        Text('今日任务 · 按场景编排')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.muted)

        ForEach(todayTasks(this.goal), (t: SceneTask) => {
          this.TaskRow(t)
        }, (t: SceneTask) => t.scene)
      }
      .padding({ left: 16, right: 16, top: 8, bottom: 16 })
    }
    .align(Alignment.TopStart)
    .width('100%')
    .layoutWeight(1)
    .scrollBar(BarState.Off)

    // 状态脚注（固定于底部，不被内容推出视口）
    Column({ space: 6 }) {
      if (this.guardActive()) {
        Row({ space: 6 }) {
          Text('!')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .width(14)
            .height(14)
            .textAlign(TextAlign.Center)
            .borderRadius(7)
            .backgroundColor(AppColors.warning)
          Text('自律守护：今日已学 ' + this.progress.doneMinutes.toString() + '/' +
            this.dailyTarget().toString() + ' 分钟 · 拦截 ' + this.guard.blockedCount.toString() + ' 次')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor('#8A5A10')
            .layoutWeight(1)
          Text('→')
            .fontSize(14)
            .fontColor('#8A5A10')
        }
        .width('100%')
        .padding(8)
        .backgroundColor('#FDF3E3')
        .borderRadius(8)
        .border({ width: 1, color: '#F5DDB4' })
        .onClick(() => {
          router.pushUrl({ url: 'pages/Guard' });
        })
      }
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding({ left: 16, right: 16, top: 4, bottom: 8 })
    }
    .width('100%')
    .height('100%')
    }
  }
}
