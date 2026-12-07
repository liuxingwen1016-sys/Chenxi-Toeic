/**
 * 乘隙 TOEIC · 我的（个人档案 + 设置入口）
 */
import { router } from '@kit.ArkUI';
import { GoalInfo, GuardConfig, DEFAULT_GOAL, DEFAULT_GUARD } from '../model/GoalModel';
import { Milestone, currentWeek, buildMilestones, currentPhase } from '../model/PlanEngine';
import { ScoreRecord } from '../model/DiagnosisEngine';
import { AppColors } from '../common/AppTheme';
import { GlowBg } from './GlowBg';

@Component
export struct ProfileView {
  @StorageLink('goalInfo') goal: GoalInfo = DEFAULT_GOAL;
  @StorageLink('guardInfo') guard: GuardConfig = DEFAULT_GUARD;
  @StorageLink('scoreHistory') history: ScoreRecord[] = [];

  private historyText(): string {
    if (this.history.length === 0) {
      return '暂无记录';
    }
    const parts: string[] = [];
    for (const r of this.history) {
      parts.push(r.total.toString());
    }
    return parts.join(' → ');
  }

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

  @Builder
  SetRow(iconText: string, iconColor: string, title: string, desc: string, pageUrl: string) {
    Row({ space: 10 }) {
      Text(iconText)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .width(36)
        .height(36)
        .textAlign(TextAlign.Center)
        .borderRadius(9)
        .backgroundColor(iconColor)
      Column({ space: 2 }) {
        Text(title)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.ink)
        Text(desc)
          .fontSize(13)
          .fontColor(AppColors.muted)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text('→')
        .fontSize(15)
        .fontColor(AppColors.muted)
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 10, bottom: 10 })
    .onClick(() => {
      router.pushUrl({ url: pageUrl });
    })
  }

  @Builder
  MilestoneRow(m: Milestone, state: string) {
    Row({ space: 10 }) {
      Text(state === 'done' ? '✓' : (state === 'current' ? '●' : '○'))
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor(state === 'done' ? AppColors.teal : (state === 'current' ? Color.White : AppColors.muted))
        .width(30)
        .height(30)
        .textAlign(TextAlign.Center)
        .borderRadius(11)
        .backgroundColor(state === 'done' ? AppColors.tealSoft : (state === 'current' ? AppColors.brand : '#F0EBE1'))
      Text(m.score.toString() + ' 分 · ' + m.label)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.ink)
        .layoutWeight(1)
      Text('W' + m.week.toString())
        .fontSize(13)
        .fontColor(AppColors.muted)
    }
    .width('100%')
  }

  build() {
    GlowBg() {
    Column() {
    Scroll() {
      Column({ space: 12 }) {
        Row() {
          Column({ space: 2 }) {
            Text('我的')
              .fontSize(21)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.ink)
            Text('目标 ' + this.goal.targetScore.toString() + ' · ' + this.goal.examDate +
              ' · 备考第 ' + currentWeek(this.goal.examDate).toString() + ' 周')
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

        // 学习数据
        Row({ space: 8 }) {
          Column({ space: 2 }) {
            Text('146h')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.ink)
            Text('累计学习')
              .fontSize(12)
              .fontColor(AppColors.muted)
          }
          .layoutWeight(1)
          .padding(10)
          .backgroundColor('#FAF6F0')
          .borderRadius(12)

          Column({ space: 2 }) {
            Text('1320')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.ink)
            Text('词汇 / 1500')
              .fontSize(12)
              .fontColor(AppColors.muted)
          }
          .layoutWeight(1)
          .padding(10)
          .backgroundColor('#FAF6F0')
          .borderRadius(12)

          Column({ space: 2 }) {
            Text('88')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.ink)
            Text('错题本')
              .fontSize(12)
              .fontColor(AppColors.muted)
          }
          .layoutWeight(1)
          .padding(10)
          .backgroundColor('#FAF6F0')
          .borderRadius(12)
        }
        .width('100%')

        // 估分历史
        Text('估分历史（最近 12 场）')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.muted)

        Column({ space: 4 }) {
          Text(this.historyText())
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.ink)
          Text('完成模考后自动更新 · 目标 800 分')
            .fontSize(13)
            .fontColor(AppColors.muted)
        }
        .alignItems(HorizontalAlign.Start)
        .padding(14)
        .width('100%')
        .backgroundColor(AppColors.card)
        .borderRadius(14)
        .border({ width: 1, color: AppColors.line })

        // 里程碑
        Text('里程碑')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.muted)

        Column({ space: 8 }) {
          ForEach(buildMilestones(this.goal), (m: Milestone) => {
            this.MilestoneRow(m, this.milestoneState(m))
          }, (m: Milestone) => m.week.toString())
        }
        .alignItems(HorizontalAlign.Start)
        .padding(14)
        .width('100%')
        .backgroundColor(AppColors.card)
        .borderRadius(14)
        .border({ width: 1, color: AppColors.line })

        // 当前阶段摘要
        Text('当前阶段')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.muted)

        Column({ space: 4 }) {
          Text(currentPhase(this.goal).name + ' · ' + currentPhase(this.goal).range)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.brandDeep)
          Text('出口条件：' + currentPhase(this.goal).exit)
            .fontSize(13)
            .fontColor(AppColors.muted)
        }
        .alignItems(HorizontalAlign.Start)
        .padding(14)
        .width('100%')
        .backgroundColor(AppColors.card)
        .borderRadius(14)
        .border({ width: 1, color: AppColors.line })

        // 设置
        Text('设置')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.muted)

        Column() {
          this.SetRow('目', AppColors.brand, '目标与资料',
            '目标分数 · 考试日期 · 个人信息', 'pages/GoalSettings')
          Divider()
            .color(AppColors.line)
          this.SetRow('守', AppColors.amber, '自律守护',
            this.guard.enabled ? ('今日未达成 · 拦截 ' + this.guard.blockedCount.toString() + ' 次') : '已关闭',
            'pages/Guard')
        }
        .alignItems(HorizontalAlign.Start)
        .padding({ top: 4, bottom: 4 })
        .width('100%')
        .backgroundColor(AppColors.card)
        .borderRadius(14)
        .border({ width: 1, color: AppColors.line })
      }
      .padding({ left: 16, right: 16, top: 12, bottom: 24 })
    }
    .align(Alignment.TopStart)
    .width('100%')
    .layoutWeight(1)
    .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    }
  }
}
