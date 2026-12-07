/**
 * 乘隙 TOEIC · 模考模块（M3：全真/半套/限时 → 诊断报告联动）
 */
import { Question, QuizSession, QUESTION_BANK } from '../model/QuizModel';
import { ScoreRecord } from '../model/DiagnosisEngine';
import { AppColors } from '../common/AppTheme';
import { GlowBg } from './GlowBg';

interface MockEntry {
  iconText: string;
  iconColor: number;
  name: string;
  desc: string;
  mode: string;
}

@Component
export struct MockView {
  @StorageLink('scoreHistory') history: ScoreRecord[] = [];

  private entries(): MockEntry[] {
    const items: MockEntry[] = [];
    items.push({
      iconText: '全', iconColor: 0xE85D2A, name: '全真模考', desc: '17 题 · 20 分钟 · 到点交卷', mode: 'full'
    });
    items.push({
      iconText: '半', iconColor: 0x0F766E, name: '半套模考', desc: 'Part 5 + Part 2 · 10 分钟', mode: 'half'
    });
    items.push({
      iconText: '限', iconColor: 0xB45309, name: '分题型限时', desc: '每题 45 秒 · 单独练节奏', mode: 'part'
    });
    return items;
  }

  private startMock(mode: string, name: string): void {
    let picked: Question[] = [];
    let seconds: number = 600;
    if (mode === 'full') {
      picked = QUESTION_BANK.slice();
      seconds = 1200;
    } else if (mode === 'half') {
      for (const q of QUESTION_BANK) {
        if (q.part === 2 || q.part === 5) {
          picked.push(q);
        }
      }
      seconds = 600;
    } else {
      for (const q of QUESTION_BANK) {
        if (q.part === 5 || q.part === 7) {
          picked.push(q);
        }
      }
      seconds = picked.length * 45;
    }
    if (picked.length === 0) {
      this.getUIContext().getPromptAction().showToast({ message: '暂无可用题目', duration: 1500 });
      return;
    }
    const session: QuizSession = {
      mode: 'exam',
      title: name,
      totalSeconds: seconds,
      questions: picked
    };
    AppStorage.setOrCreate('quizSession', session);
    this.getUIContext().getRouter().pushUrl({ url: 'pages/Quiz' });
  }

  private lastRecord(): ScoreRecord | null {
    if (this.history.length === 0) {
      return null;
    }
    return this.history[this.history.length - 1];
  }

  private historyText(): string {
    if (this.history.length === 0) {
      return '暂无估分记录 · 完成首次模考后生成曲线';
    }
    const parts: string[] = [];
    for (const r of this.history) {
      parts.push(r.total.toString());
    }
    return '估分曲线：' + parts.join(' → ');
  }

  @Builder
  EntryCard(item: MockEntry) {
    Row({ space: 12 }) {
      Text(item.iconText)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .width(42)
        .height(42)
        .textAlign(TextAlign.Center)
        .borderRadius(12)
        .backgroundColor(item.iconColor)
      Column({ space: 2 }) {
        Text(item.name)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.ink)
        Text(item.desc)
          .fontSize(13)
          .fontColor(AppColors.muted)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text('开始 →')
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.brandDeep)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(AppColors.card)
    .borderRadius(14)
    .border({ width: 1, color: AppColors.line })
    .onClick(() => {
      this.startMock(item.mode, item.name);
    })
  }

  build() {
    GlowBg() {
    Column() {
    Scroll() {
      Column({ space: 12 }) {
        Row() {
          Column({ space: 2 }) {
            Text('模考')
              .fontSize(21)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.ink)
            Text('全真 · 半套 · 限时专项')
              .fontSize(14)
              .fontColor(AppColors.muted)
          }
          .alignItems(HorizontalAlign.Start)
          Blank()
          Text('严格计时 · 到点交卷')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.brandDeep)
            .padding({ left: 9, right: 9, top: 4, bottom: 4 })
            .backgroundColor(AppColors.brandSoft)
            .borderRadius(99)
        }
        .width('100%')

        Text('开始模考')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.muted)

        ForEach(this.entries(), (item: MockEntry) => {
          this.EntryCard(item)
        }, (item: MockEntry) => item.mode)

        Text('最近一次模考')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.muted)

        if (this.lastRecord() !== null) {
          Column({ space: 8 }) {
            Row() {
              Text('模考 · ' + this.lastRecord()!.date)
                .fontSize(13)
                .fontColor(AppColors.muted)
              Blank()
              Text('重新模考 →')
                .fontSize(13)
                .fontColor(AppColors.muted)
            }
            .width('100%')

            Row({ space: 8 }) {
              Text(this.lastRecord()!.total.toString())
                .fontSize(36)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.ink)
              Text('听力 ' + this.lastRecord()!.listening.toString() +
                ' · 阅读 ' + this.lastRecord()!.reading.toString())
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.success)
            }
            .width('100%')
          }
          .alignItems(HorizontalAlign.Start)
          .padding(14)
          .width('100%')
          .backgroundColor(AppColors.card)
          .borderRadius(14)
          .border({ width: 1, color: AppColors.line })
        } else {
          Text('完成首次模考后，这里将显示最新成绩与诊断报告')
            .fontSize(14)
            .fontColor(AppColors.muted)
            .padding(14)
            .width('100%')
            .backgroundColor(AppColors.card)
            .borderRadius(14)
            .border({ width: 1, color: AppColors.line })
        }

        Text(this.historyText())
          .fontSize(13)
          .fontColor(AppColors.muted)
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
