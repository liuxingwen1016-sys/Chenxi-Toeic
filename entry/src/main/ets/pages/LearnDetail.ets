/**
 * 乘隙 TOEIC · 知识胶囊详情（M2）
 * 规则 + 例句 + 易错点（端侧模板引擎生成）→ 5 题验证闭环
 */
import { Question, QuizSession } from '../model/QuizModel';
import { questionsByKnowledge } from '../model/DiagnosisEngine';
import { QUESTION_BANK } from '../model/QuizModel';
import { aiEngine } from '../model/AiEngine';
import { AppColors } from '../common/AppTheme';
import { GlowBg } from '../views/GlowBg';

@Entry
@Component
struct LearnDetail {
  @State knowledgeId: string = 'passive';

  aboutToAppear(): void {
    const stored = AppStorage.get<string>('learnDetailId');
    if (stored) {
      this.knowledgeId = stored;
    }
  }

  private title(): string {
    const kp = aiEngine.knowledgePoint(this.knowledgeId);
    return kp ? kp.name : this.knowledgeId;
  }

  private startPractice(): void {
    let picked: Question[] = questionsByKnowledge(this.knowledgeId, QUESTION_BANK, 5);
    if (picked.length < 5) {
      // 关联题不足时补足余量，保证练习量
      picked = aiEngine.pickQuestions([this.knowledgeId], QUESTION_BANK, 5);
    }
    const session: QuizSession = {
      mode: 'practice',
      title: this.title() + ' · ' + picked.length.toString() + ' 题验证',
      totalSeconds: picked.length * 60,
      questions: picked
    };
    AppStorage.setOrCreate('quizSession', session);
    this.getUIContext().getRouter().pushUrl({ url: 'pages/Quiz' });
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
          Text(this.title())
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.ink)
          Text('知识胶囊 · 预计 15 分钟')
            .fontSize(14)
            .fontColor(AppColors.muted)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text('端侧 AI')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.ai)
          .padding({ left: 9, right: 9, top: 4, bottom: 4 })
          .backgroundColor(AppColors.aiSoft)
          .borderRadius(99)
      }
      .width('100%')
      .padding(12)

      Scroll() {
        Column({ space: 12 }) {
          // 核心规则
          Column({ space: 6 }) {
            Text('核心规则')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.ink)
            Text(aiEngine.ruleFor(this.knowledgeId))
              .fontSize(14)
              .fontColor(AppColors.ink)
              .lineHeight(24)
          }
          .alignItems(HorizontalAlign.Start)
          .padding(14)
          .width('100%')
          .backgroundColor(AppColors.card)
          .borderRadius(14)
          .border({ width: 1, color: AppColors.line })

          // 例句
          Column({ space: 6 }) {
            Text('例句')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.ink)
            ForEach(aiEngine.examplesFor(this.knowledgeId), (ex: string) => {
              Text(ex)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.ink)
                .padding(10)
                .width('100%')
                .backgroundColor('#FAF6F0')
                .borderRadius(8)
            }, (ex: string) => ex)
          }
          .alignItems(HorizontalAlign.Start)
          .padding(14)
          .width('100%')
          .backgroundColor(AppColors.card)
          .borderRadius(14)
          .border({ width: 1, color: AppColors.line })

          // 易错点
          Column({ space: 6 }) {
            Text('易错点')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.ink)
            ForEach(aiEngine.pitfallsFor(this.knowledgeId), (p: string) => {
              Row({ space: 6 }) {
                Text('!')
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppColors.warning)
                Text(p)
                  .fontSize(14)
                  .fontColor(AppColors.ink)
                  .layoutWeight(1)
              }
              .width('100%')
            }, (p: string) => p)
          }
          .alignItems(HorizontalAlign.Start)
          .padding(14)
          .width('100%')
          .backgroundColor(AppColors.card)
          .borderRadius(14)
          .border({ width: 1, color: '#F5DDB4' })
        }
        .padding({ left: 16, right: 16, top: 4, bottom: 16 })
      }
      .layoutWeight(1)
      .align(Alignment.TopStart)
      .scrollBar(BarState.Off)

      // 底部固定 CTA
      Button('完成学习 → 做 5 题验证')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .backgroundColor(AppColors.brand)
        .width('100%')
        .height(48)
        .borderRadius(12)
        .margin({ left: 16, right: 16, bottom: 16 })
        .onClick(() => {
          this.startPractice();
        })
    }
    .width('100%')
    .height('100%')
    }
    }
    .width('100%')
    .height('100%')
  }
}
