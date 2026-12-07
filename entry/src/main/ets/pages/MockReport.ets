/**
 * 乘隙 TOEIC · 模考报告（M3 联动闭环）
 * 总分/分项/知识点画像/AI 摘要 → 薄弱点一键加入学习计划
 */
import { common } from '@kit.AbilityKit';
import { ExamReport, KnowledgeStat, ScoreRecord } from '../model/DiagnosisEngine';
import { loadQueue, saveQueue } from '../data/AppStore';
import { AppColors } from '../common/AppTheme';
import { GlowBg } from '../views/GlowBg';

@Entry
@Component
struct MockReport {
  @State report: ExamReport = {
    date: '', totalScore: 0, listening: 0, reading: 0,
    listeningTotal: 0, readingTotal: 0, correctCount: 0, totalCount: 0,
    stats: [], weakIds: [], summary: ''
  };
  @State history: ScoreRecord[] = [];

  aboutToAppear(): void {
    const r = AppStorage.get<ExamReport>('lastReport');
    if (r) {
      this.report = r;
    }
    const h = AppStorage.get<ScoreRecord[]>('scoreHistory');
    if (h) {
      this.history = h;
    }
  }

  private levelName(level: string): string {
    if (level === 'strong') {
      return '强（≥85%）';
    }
    if (level === 'weak') {
      return '弱（<70%）';
    }
    return '中（70–84%）';
  }

  private levelColor(level: string): string {
    if (level === 'strong') {
      return AppColors.teal;
    }
    if (level === 'weak') {
      return AppColors.brandDeep;
    }
    return AppColors.amber;
  }

  private levelBg(level: string): string {
    if (level === 'strong') {
      return AppColors.tealSoft;
    }
    if (level === 'weak') {
      return AppColors.brandSoft;
    }
    return AppColors.amberSoft;
  }

  private statsByLevel(level: string): string[] {
    const names: string[] = [];
    for (const s of this.report.stats) {
      if (s.level === level) {
        names.push(s.name);
      }
    }
    return names;
  }

  /** 联动①：薄弱点写入学习队列并重排 */
  private addWeakToPlan(): void {
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const queue: string[] = loadQueue(ctx);
      let added: number = 0;
      for (const kid of this.report.weakIds) {
        if (queue.indexOf(kid) < 0) {
          queue.push(kid);
          added++;
        }
      }
      saveQueue(ctx, queue);
      AppStorage.setOrCreate('learnQueue', queue);
      AppStorage.setOrCreate('learnQueueVersion', Date.now());
      this.getUIContext().getPromptAction().showToast({
        message: added > 0 ?
          added.toString() + ' 个薄弱点已加入学习队列，本周计划已重排' :
          '薄弱点已在队列中',
        duration: 2200
      });
    } catch (e) {
      console.error('chenxi: addWeakToPlan failed');
    }
  }

  build() {
    Stack() {
    GlowBg() {
    Column() {
      Row({ space: 10 }) {
        Text('‹')
          .fontSize(24)
          .fontColor(AppColors.ink)
          .width(38)
          .height(38)
          .textAlign(TextAlign.Center)
          .borderRadius(15)
          .backgroundColor(AppColors.card)
          .border({ width: 1, color: AppColors.line })
          .onClick(() => {
            this.getUIContext().getRouter().back();
          })
        Column({ space: 2 }) {
          Text('模考报告')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.ink)
          Text(this.report.date + ' · 端侧 AI 诊断')
            .fontSize(14)
            .fontColor(AppColors.muted)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .padding(12)

      Scroll() {
        Column({ space: 12 }) {
          // 总分
          Column({ space: 4 }) {
            Text(this.report.totalScore.toString() + ' / 990')
              .fontSize(40)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.ink)
            Text('答对 ' + this.report.correctCount.toString() + '/' + this.report.totalCount.toString() +
              ' 题 · 听力 ' + this.report.listening.toString() + ' · 阅读 ' + this.report.reading.toString())
              .fontSize(14)
              .fontColor(AppColors.muted)
            Text('估分曲线已更新（最近 12 场）')
              .fontSize(13)
              .fontColor(AppColors.muted)
          }
          .alignItems(HorizontalAlign.Center)
          .padding(16)
          .width('100%')
          .backgroundColor(AppColors.card)
          .borderRadius(16)
          .border({ width: 1, color: AppColors.line })

          // 知识点画像
          Text('知识点画像')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.muted)

          Row({ space: 8 }) {
            Column({ space: 4 }) {
              Text(this.levelName('strong'))
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.levelColor('strong'))
              Text(this.statsByLevel('strong').length === 0 ? '—' : this.statsByLevel('strong').join(' · '))
                .fontSize(13)
                .fontColor(AppColors.ink)
                .lineHeight(20)
            }
            .alignItems(HorizontalAlign.Start)
            .padding(10)
            .layoutWeight(1)
            .height(96)
            .backgroundColor(this.levelBg('strong'))
            .borderRadius(12)

            Column({ space: 4 }) {
              Text(this.levelName('mid'))
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.levelColor('mid'))
              Text(this.statsByLevel('mid').length === 0 ? '—' : this.statsByLevel('mid').join(' · '))
                .fontSize(13)
                .fontColor(AppColors.ink)
                .lineHeight(20)
            }
            .alignItems(HorizontalAlign.Start)
            .padding(10)
            .layoutWeight(1)
            .height(96)
            .backgroundColor(this.levelBg('mid'))
            .borderRadius(12)

            Column({ space: 4 }) {
              Text(this.levelName('weak'))
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.levelColor('weak'))
              Text(this.statsByLevel('weak').length === 0 ? '—' : this.statsByLevel('weak').join(' · '))
                .fontSize(13)
                .fontColor(AppColors.ink)
                .lineHeight(20)
            }
            .alignItems(HorizontalAlign.Start)
            .padding(10)
            .layoutWeight(1)
            .height(96)
            .backgroundColor(this.levelBg('weak'))
            .borderRadius(12)
          }
          .width('100%')

          // AI 诊断摘要
          Text('端侧 AI 诊断摘要')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.muted)

          Column({ space: 6 }) {
            Row({ space: 6 }) {
              Text('AI')
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.ai)
                .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                .backgroundColor(AppColors.aiSoft)
                .borderRadius(99)
              Text('本地生成 · 离线可用')
                .fontSize(13)
                .fontColor(AppColors.success)
            }
            Text(this.report.summary)
              .fontSize(14)
              .fontColor(AppColors.ink)
              .lineHeight(24)
          }
          .alignItems(HorizontalAlign.Start)
          .padding(12)
          .width('100%')
          .borderRadius(12)
          .backgroundColor('#FBFBFF')
          .border({ width: 1, color: '#DCD9F8' })

          // 联动按钮（固定底部）
        }
        .padding({ left: 16, right: 16, top: 4, bottom: 12 })
      }
      .layoutWeight(1)
      .align(Alignment.TopStart)
      .scrollBar(BarState.Off)

      Column({ space: 10 }) {
        Button('将薄弱点加入学习计划 →')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .backgroundColor(AppColors.ai)
          .width('100%')
          .height(48)
          .borderRadius(12)
          .onClick(() => {
            this.addWeakToPlan();
          })

        Button('返回模考')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.ink)
          .backgroundColor(AppColors.card)
          .border({ width: 1, color: AppColors.line })
          .width('100%')
          .height(44)
          .borderRadius(12)
          .onClick(() => {
            this.getUIContext().getRouter().back();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 16 })
    }
    .width('100%')
    .height('100%')
    }
    }
    .width('100%')
    .height('100%')
  }
}
