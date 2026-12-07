/**
 * 乘隙 TOEIC · 答题页（M2/M3 核心）
 * 练习与模考共用：计时、判分、端侧模板讲解、错题本、知识点入队、模考联动报告
 */
import { common } from '@kit.AbilityKit';
import {
  Question, QuizSession
} from '../model/QuizModel';
import {
  ExamReport, ScoreRecord, buildReport
} from '../model/DiagnosisEngine';
import { aiEngine } from '../model/AiEngine';
import {
  loadWrong, saveWrong, WrongRecord, loadQueue, saveQueue, appendHistory, addProgress
} from '../data/AppStore';
import { AppColors } from '../common/AppTheme';
import { GlowBg } from '../views/GlowBg';

@Entry
@Component
struct Quiz {
  private session: QuizSession = {
    mode: 'practice', title: '练习', totalSeconds: 900, questions: []
  };
  @State index: number = 0;
  @State selected: number = -1;
  @State reveal: boolean = false;
  @State secondsLeft: number = 900;
  @State finished: boolean = false;
  private answers: number[] = [];
  private timerId: number = -1;

  aboutToAppear(): void {
    const stored = AppStorage.get<QuizSession>('quizSession');
    if (stored) {
      this.session = stored;
    }
    this.secondsLeft = this.session.totalSeconds;
    for (let i = 0; i < this.session.questions.length; i++) {
      this.answers.push(-1);
    }
    this.startTimer();
  }

  aboutToDisappear(): void {
    this.stopTimer();
  }

  private startTimer(): void {
    this.timerId = setInterval(() => {
      if (this.secondsLeft > 0) {
        this.secondsLeft--;
      } else {
        this.finishExam();
      }
    }, 1000);
  }

  private stopTimer(): void {
    if (this.timerId >= 0) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  private fmt(sec: number): string {
    const m: number = Math.floor(sec / 60);
    const s: number = sec % 60;
    const pad = (n: number): string => n < 10 ? '0' + n.toString() : n.toString();
    return pad(m) + ':' + pad(s);
  }

  private q(): Question {
    return this.session.questions[this.index];
  }

  private choose(i: number): void {
    if (this.reveal) {
      return;
    }
    this.selected = i;
    this.answers[this.index] = i;
    this.reveal = true;
    // 错题即时记录
    if (i !== this.q().answer) {
      this.recordWrong(this.q(), i);
    }
  }

  private recordWrong(q: Question, selected: number): void {
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const records: WrongRecord[] = loadWrong(ctx);
      const d: Date = new Date();
      const pad = (n: number): string => n < 10 ? '0' + n.toString() : n.toString();
      const dateStr: string = d.getFullYear().toString() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate());
      records.push({ qid: q.id, date: dateStr, selected: selected });
      saveWrong(ctx, records);
    } catch (e) {
      console.error('chenxi: recordWrong failed');
    }
  }

  /** 关联知识点 → 加入学习队列（联动②） */
  private addToQueue(): void {
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const queue: string[] = loadQueue(ctx);
      for (const kid of this.q().knowledge) {
        if (queue.indexOf(kid) < 0) {
          queue.push(kid);
        }
      }
      saveQueue(ctx, queue);
      AppStorage.setOrCreate('learnQueue', queue);
      this.getUIContext().getPromptAction().showToast({
        message: '知识点已加入学习队列', duration: 1600
      });
    } catch (e) {
      console.error('chenxi: addToQueue failed');
    }
  }

  private next(): void {
    if (this.index < this.session.questions.length - 1) {
      this.index++;
      this.selected = this.answers[this.index] >= 0 ? this.answers[this.index] : -1;
      this.reveal = this.answers[this.index] >= 0;
    } else {
      this.finishExam();
    }
  }

  private prev(): void {
    if (this.index > 0) {
      this.index--;
      this.selected = this.answers[this.index] >= 0 ? this.answers[this.index] : -1;
      this.reveal = this.answers[this.index] >= 0;
    }
  }

  /** 交卷：判分 + 历史 + 进度；模考模式联动诊断报告 */
  private finishExam(): void {
    if (this.finished) {
      return;
    }
    this.finished = true;
    this.stopTimer();
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const spentMin: number = Math.max(1, Math.round((this.session.totalSeconds - this.secondsLeft) / 60));
      const p = addProgress(ctx, spentMin);

      const d: Date = new Date();
      const pad = (n: number): string => n < 10 ? '0' + n.toString() : n.toString();
      const dateStr: string = d.getFullYear().toString() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate());

      if (this.session.mode === 'exam') {
        const report: ExamReport = buildReport(this.session.questions, this.answers, dateStr);
        report.summary = aiEngine.diagnosisSummary(report.stats);
        const record: ScoreRecord = {
          date: dateStr,
          total: report.totalScore,
          listening: report.listening,
          reading: report.reading
        };
        const history: ScoreRecord[] = appendHistory(ctx, record);
        AppStorage.setOrCreate('scoreHistory', history);
        AppStorage.setOrCreate('lastReport', report);
        AppStorage.setOrCreate('todayProgress', p);
        this.getUIContext().getRouter().replaceUrl({ url: 'pages/MockReport' });
        return;
      }

      // 练习模式：直接结束
      let correct: number = 0;
      for (let i = 0; i < this.session.questions.length; i++) {
        if (this.answers[i] === this.session.questions[i].answer) {
          correct++;
        }
      }
      AppStorage.setOrCreate('todayProgress', p);
      this.getUIContext().getPromptAction().showToast({
        message: '完成 ' + correct.toString() + '/' + this.session.questions.length.toString() +
          ' 题 · 用时 ' + spentMin.toString() + ' 分钟',
        duration: 2000
      });
      this.getUIContext().getRouter().back();
    } catch (e) {
      console.error('chenxi: finishExam failed');
      this.getUIContext().getRouter().back();
    }
  }

  @Builder
  OptionRow(label: string, text: string, i: number) {
    Row({ space: 10 }) {
      Text(label)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.reveal && i === this.q().answer ? Color.White :
          (this.reveal && i === this.selected && i !== this.q().answer ? Color.White : AppColors.muted))
        .width(30)
        .height(30)
        .textAlign(TextAlign.Center)
        .borderRadius(11)
        .backgroundColor(this.reveal && i === this.q().answer ? AppColors.success :
          (this.reveal && i === this.selected && i !== this.q().answer ? AppColors.danger : AppColors.card))
        .border({ width: 1, color: this.reveal && i === this.q().answer ? AppColors.success :
          (this.reveal && i === this.selected && i !== this.q().answer ? AppColors.danger : AppColors.line) })
      Text(text)
        .fontSize(15)
        .fontColor(AppColors.ink)
        .layoutWeight(1)
    }
    .width('100%')
    .padding(11)
    .backgroundColor(this.reveal && i === this.q().answer ? '#F2FBF5' :
      (this.reveal && i === this.selected && i !== this.q().answer ? '#FDF2F0' : AppColors.card))
    .borderRadius(10)
    .border({ width: 1, color: this.reveal && i === this.q().answer ? AppColors.success :
      (this.reveal && i === this.selected && i !== this.q().answer ? AppColors.danger : AppColors.line) })
    .onClick(() => {
      this.choose(i);
    })
  }

  build() {
    Stack() {
    GlowBg() {
    Column() {
      // 顶栏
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
          Text(this.session.title)
            .fontSize(19)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.ink)
          Text('第 ' + (this.index + 1).toString() + ' / ' + this.session.questions.length.toString() + ' 题')
            .fontSize(14)
            .fontColor(AppColors.muted)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text(this.fmt(this.secondsLeft))
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.secondsLeft < 60 ? AppColors.danger : AppColors.brandDeep)
      }
      .width('100%')
      .padding(12)

      Scroll() {
        Column({ space: 12 }) {
          // 题干
          Text(this.q().stem)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.ink)
            .lineHeight(29)
            .padding(14)
            .width('100%')
            .backgroundColor(AppColors.card)
            .borderRadius(12)
            .border({ width: 1, color: AppColors.line })

          // 选项
          ForEach(this.q().options, (text: string, i: number) => {
            this.OptionRow(String.fromCharCode(65 + i), text, i)
          }, (text: string, i: number) => this.index.toString() + '-' + i.toString())

          // 端侧 AI 讲解
          if (this.reveal) {
            Column({ space: 8 }) {
              Row({ space: 6 }) {
                Text('端侧 AI · 本题讲解')
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppColors.ai)
              }
              Text(aiEngine.explain(this.q(), this.selected))
                .fontSize(14)
                .fontColor(AppColors.ink)
                .lineHeight(24)
              Row({ space: 8 }) {
                Button('加入错题本（自动）')
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppColors.muted)
                  .backgroundColor(AppColors.card)
                  .border({ width: 1, color: AppColors.line })
                  .height(38)
                  .layoutWeight(1)
                Button('关联知识点 → 加入学习')
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppColors.ai)
                  .backgroundColor(AppColors.aiSoft)
                  .border({ width: 1, color: '#C9C4F2' })
                  .height(38)
                  .layoutWeight(1)
                  .onClick(() => {
                    this.addToQueue();
                  })
              }
              .width('100%')
            }
            .alignItems(HorizontalAlign.Start)
            .padding(12)
            .width('100%')
            .borderRadius(12)
            .backgroundColor('#FBFBFF')
            .border({ width: 1, color: '#DCD9F8' })
          }

          // 底部操作（移到 Scroll 外，固定底部）
        }
        .padding({ left: 16, right: 16, top: 4, bottom: 12 })
      }
      .layoutWeight(1)
      .align(Alignment.TopStart)
      .scrollBar(BarState.Off)

      Row({ space: 10 }) {
        Button('上一题')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.ink)
          .backgroundColor(AppColors.card)
          .border({ width: 1, color: AppColors.line })
          .height(46)
          .layoutWeight(1)
          .enabled(this.index > 0)
          .opacity(this.index > 0 ? 1 : 0.4)
          .onClick(() => {
            this.prev();
          })
        Button(this.index === this.session.questions.length - 1 ? '交卷' : '下一题')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .backgroundColor(AppColors.brand)
          .height(46)
          .layoutWeight(1)
          .onClick(() => {
            this.next();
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
